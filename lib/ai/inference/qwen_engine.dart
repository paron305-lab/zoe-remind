import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/lora/zoe_voice.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/database/models/model_info.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';

/// Estado ng Zoe's Brain habang tumatakbo ang app.
enum BrainState { unloaded, loading, ready, generating, error }

/// Sino ang nagsalita sa isang mensahe papunta kay Qwen.
enum BrainRole { system, user, assistant }

/// Isang mensahe papunta kay Qwen. Sariling class natin para
/// hindi kumalat ang llamadart sa buong app (madaling palitan ang package).
class BrainMessage {
  const BrainMessage(this.role, this.text);
  const BrainMessage.system(this.text) : role = BrainRole.system;
  const BrainMessage.user(this.text) : role = BrainRole.user;
  const BrainMessage.assistant(this.text) : role = BrainRole.assistant;

  final BrainRole role;
  final String text;

  LlamaChatMessage toLlama() => LlamaChatMessage.fromText(
        role: switch (role) {
          BrainRole.system => LlamaChatRole.system,
          BrainRole.user => LlamaChatRole.user,
          BrainRole.assistant => LlamaChatRole.assistant,
        },
        text: text,
      );
}

/// Error na pwedeng ipakita sa user (Taglish).
class BrainException implements Exception {
  const BrainException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Si Qwen (Zoe's Brain) sa loob ng phone — llama.cpp sa pamamagitan ng llamadart.
///
/// Gamit:
///   await QwenEngine.instance.load();            // isang beses (ilang segundo)
///   await for (final t in QwenEngine.instance.generate([...])) { ... }
///   QwenEngine.instance.stop();                  // Stop button
///   await QwenEngine.instance.unload();          // para ma-free ang RAM
///   await QwenEngine.instance.switchTo(tier);    // lumipat ng Lite / Plus
///   QwenEngine.instance.generate([...], voice: true);   // Z5d: boses ni Zoe (Plus)
///   await QwenEngine.instance.setLora(path, scale: 0.5, fits: spec.fitsModel); // Developer › 18
///   await QwenEngine.instance.clearLora();               // Developer › 18: base
///   QwenEngine.instance.releaseLora();                   // Developer › 18 tapos → auto ulit
///
/// Dalawang model (Zoe Lite / Zoe Plus) pero isa lang ang naka-load.
/// Parehong engine, parehong prompts — ang GGUF file lang ang iba.
///
/// Golden rule: Qwen interprets lang. Hindi siya nagsusulat sa DB,
/// walang network, walang file access — ang code ang nagde-decide.
class QwenEngine {
  QwenEngine._() {
    // "Gamitin" o "Delete" sa Settings → i-unload kung iba na ang dapat gamitin.
    SettingsRepository.changes.addListener(_onSettingsChanged);
  }
  static final instance = QwenEngine._();

  final state = ValueNotifier<BrainState>(BrainState.unloaded);

  /// Huling error (para sa Developer › Brain Test).
  String? lastError;

  /// Gaano katagal nag-load ang model (para sa perf test).
  Duration? lastLoadTime;

  /// Hal. "llama.cpp (CPU)" — galing sa runtime.
  String? backendName;

  /// Aling model ang naka-load ngayon. null = wala.
  ModelTier? loadedTier;

  /// Pangalan ng file ng naka-load na model (hal. Qwen3.5-2B-Q4_K_M).
  String? loadedModelName;

  /// Sukat ng huling sagot (galing sa llama.cpp): ilang token ang prompt,
  /// ilan ang galing sa cache, oras bago ang unang salita, ilang token ang
  /// sagot. Kasama kahit na-Stop / nag-timeout. Para sa Developer › 14.
  LlamaGenerationUsage? lastUsage;

  /// Sariling sukat (kapag walang [lastUsage] — hal. na-cancel ang sagot
  /// bago dumating ang huling chunk): oras bago ang unang salita, ilang
  /// piraso ng sagot, kabuuang oras.
  Duration? lastFirstText;
  int lastChunks = 0;
  Duration? lastElapsed;

  // ───────────── Z5a/Z5d: LoRA adapter (boses ni Zoe) ─────────────
  //
  // Z5d (auto): bago ang bawat sagot, tinitingnan ng [generate] kung dapat
  // naka-apply ang boses ni Zoe ([ZoeVoice.decide]): `voice: true` + hindi
  // JSON + Zoe Plus + nasa phone ang adapter → scale 0.5; kung hindi → base.
  // Mabilis ang palit (0–7 ms sa phone); nililinis ni llamadart ang prompt
  // cache sa bawat palit, kaya walang halong base/LoRA na cache.
  //
  // Developer › 18 (manual): [setLora] / [clearLora] → hawak ng Developer
  // ang adapter (hindi gagalawin ng auto) hanggang [releaseLora] o unload.

  /// File ng adapter na naka-apply ngayon. null = base model lang.
  String? get loraPath => _loraPath;

  /// Lakas ng adapter na naka-apply (0 kapag wala).
  double get loraScale => _loraPath == null ? 0 : _loraScale;

  /// May naka-apply bang adapter ngayon?
  bool get hasLora => _loraPath != null && _engine != null;

  /// Gaano katagal na-apply ang huling adapter (para sa Developer › 18).
  Duration? lastLoraApply;

  /// Huling error ng LoRA (hindi ito nagpapabagsak sa base model).
  String? loraError;

  /// true = hawak ng Developer › 18 ang adapter (hindi ginagalaw ng auto).
  bool get loraManual => _loraManual;

  String? _loraPath;
  double _loraScale = 0;
  bool _loraManual = false;

  final _settings = SettingsRepository();
  LlamaEngine? _engine;
  Future<void>? _loading;
  String? _loadedPath;

  /// May nagbago sa Settings habang sumasagot → i-check pagkatapos.
  bool _stale = false;

  bool get isLoaded => _engine != null;
  bool get isGenerating => state.value == BrainState.generating;

  /// I-load ang model na gamit ni Zoe (ang pinili sa Settings).
  /// Ligtas tawagin nang paulit-ulit: isang load lang ang tatakbo.
  Future<void> load() {
    if (_engine != null) return Future.value();
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  /// Ang model na ilo-load: ang pinili kung ready at may file;
  /// kung hindi, ang isa pa. null = walang magagamit.
  Future<ModelInfo?> _pickModel() async {
    final chosen = await _settings.getActiveTier();
    for (final tier in [chosen, chosen.other]) {
      final info = await _settings.getModelInfo(tier);
      final path = info.filePath;
      if (info.isReady && path != null && await File(path).exists()) return info;
    }
    return null;
  }

  Future<void> _load() async {
    state.value = BrainState.loading;
    lastError = null;
    final watch = Stopwatch()..start();
    try {
      final info = await _pickModel();
      if (info == null) {
        throw const BrainException(
            "Wala pang model. I-download muna sa Settings › Zoe's Brain.");
      }
      final path = info.filePath!;

      final engine = await LlamaEngine.load(
        LlamaModel(ModelSource.path(path)),
        params: InferenceConfig.modelParams,
      );
      _engine = engine;
      _loadedPath = path;
      loadedTier = info.tier;
      loadedModelName = info.modelName;
      backendName = await engine.getBackendName();
      lastLoadTime = watch.elapsed;
      state.value = BrainState.ready;
    } catch (e) {
      lastError = '$e';
      _engine = null;
      _loadedPath = null;
      loadedTier = null;
      loadedModelName = null;
      state.value = BrainState.error;
      rethrow;
    }
  }

  /// Lumipat ng model: stop → unload → i-save ang pili → load.
  /// Pareho ito ng "Gamitin" sa Settings, pero nilo-load agad.
  Future<void> switchTo(ModelTier tier) async {
    final loading = _loading;
    if (loading != null) {
      try {
        await loading;
      } catch (_) {
        // Pumalya ang naunang load; itutuloy pa rin ang paglipat.
      }
    }
    stop();
    await unload();
    await _settings.setActiveTier(tier);
    await load();
  }

  /// Z5a: i-apply ang LoRA adapter sa [path] na may [scale] sa naka-load na
  /// model (nilo-load muna kung wala pa). Parehong file → scale lang ang
  /// nagbabago. Iba na file → inaalis muna ang luma.
  ///
  /// [fits] (hal. `LoraSpec.fitsModel`): kapag hindi tugma ang naka-load na
  /// model (hal. Zoe Lite), hindi ia-apply — iba ang laki ng mga layer at
  /// puwedeng mag-crash si llama.cpp.
  ///
  /// Pumalya → [BrainException]; base model pa rin (walang crash).
  Future<void> setLora(
    String path, {
    required double scale,
    required bool Function(String? loadedModelName) fits,
  }) async {
    await load();
    final engine = _engine;
    if (engine == null) throw const BrainException('Zoe is Loading.');
    if (!fits(loadedModelName)) {
      throw BrainException(
          'Hindi tugma ang adapter sa ${loadedModelName ?? 'model'} — Zoe Plus (Qwen3.5-2B) lang. '
          "Gamitin muna ang Zoe Plus sa Settings › Zoe's Brain.");
    }
    if (isGenerating) throw const BrainException('ZOE is Generating.');
    if (!await File(path).exists()) {
      throw const BrainException('Wala ang adapter file. I-download muna.');
    }
    _loraManual = true;
    final watch = Stopwatch()..start();
    try {
      final old = _loraPath;
      if (old != null && old != path) {
        await engine.removeLoraSource(ModelSource.path(old));
        _loraPath = null;
      }
      await engine.setLoraSource(ModelSource.path(path), scale: scale);
      _loraPath = path;
      _loraScale = scale;
      loraError = null;
      lastLoraApply = watch.elapsed;
    } catch (e) {
      loraError = '$e';
      // Linisin para siguradong base model ang susunod na sagot.
      try {
        await engine.clearLoras();
      } catch (_) {
        // Walang maaalis / hindi suportado — base pa rin.
      }
      _loraPath = null;
      _loraScale = 0;
      throw BrainException('Hindi na-apply ang LoRA: $e');
    }
  }

  /// Z5a: alisin ang lahat ng adapter → base model ulit. Ligtas kahit wala.
  /// Kapag sumasagot pa si Qwen, hinihintay munang tumigil (stopAndWait).
  ///
  /// Z5d: hawak na ng Developer (base kahit `voice: true`) hanggang
  /// [releaseLora] o unload — para tunay na base ang "base" na takbo sa A/B.
  Future<void> clearLora() async {
    final engine = _engine;
    final had = _loraPath != null;
    _loraPath = null;
    _loraScale = 0;
    _loraManual = true; // kahit hindi pa naka-load (hal. A/B: clear → load → base)
    if (engine == null || !had) return;
    if (isGenerating) await stopAndWait();
    try {
      await engine.clearLoras();
    } catch (e) {
      loraError = '$e';
      // Hindi maalis → i-unload para siguradong base ang susunod na load.
      debugPrint('Brain clearLora failed: $e — unloading');
      await unload();
    }
  }

  /// Z5d: tapos na ang Developer › 18 → ibalik sa auto. Sa susunod na sagot
  /// ni Zoe (`voice: true`) kusang ia-apply ulit ang boses ni Zoe.
  void releaseLora() => _loraManual = false;

  /// Z5d: itugma ang adapter sa sagot na gagawin. Hindi nagtatapon ng
  /// error — pumalya → base model, [loraError], at pahinga ([ZoeVoice.brokenFor]).
  Future<void> _syncVoice({required bool voice, required bool json}) async {
    final engine = _engine;
    if (engine == null || _loraManual) return;
    final wantVoice = voice && !json && ZoeVoice.fits(loadedModelName);
    final action = ZoeVoice.decide(
      voice: voice,
      json: json,
      modelName: loadedModelName,
      // Hindi na tinitingnan ang file kapag hindi rin naman kailangan.
      fileReady: wantVoice && await ZoeVoice.isReady(),
      broken: ZoeVoice.isBroken(),
      canDownload: ZoeVoice.canDownload(),
    );
    if (action == VoiceAction.download) ZoeVoice.ensureDownloaded();

    final String? want = action == VoiceAction.apply ? await ZoeVoice.path() : null;
    if (want == _loraPath && (want == null || _loraScale == ZoeVoice.scale)) return;

    try {
      if (want == null) {
        await engine.clearLoras();
        _loraPath = null;
        _loraScale = 0;
        return;
      }
      final watch = Stopwatch()..start();
      final old = _loraPath;
      if (old != null && old != want) {
        await engine.removeLoraSource(ModelSource.path(old));
        _loraPath = null;
      }
      await engine.setLoraSource(ModelSource.path(want), scale: ZoeVoice.scale);
      _loraPath = want;
      _loraScale = ZoeVoice.scale;
      lastLoraApply = watch.elapsed;
      loraError = null;
    } catch (e) {
      loraError = '$e';
      debugPrint('Brain voice failed: $e — base muna');
      if (want != null) ZoeVoice.markBroken();
      try {
        await engine.clearLoras();
      } catch (_) {
        // Walang maaalis — base pa rin.
      }
      _loraPath = null;
      _loraScale = 0;
    }
  }

  /// Magpadala ng messages kay Qwen; lumalabas ang sagot nang paunti-unti.
  /// [json] = true → mas mababang temperature (para sa intent extraction).
  /// [voice] = true → sagot ni Zoe sa chat: boses ni Zoe (LoRA) kapag Zoe Plus
  /// (Z5d). false (default) → base model (intent, buod, Developer tests).
  /// Isang generation lang sa isang pagkakataon.
  Stream<String> generate(
    List<BrainMessage> messages, {
    int? maxTokens,
    bool json = false,
    bool voice = false,
  }) async* {
    await load();
    final engine = _engine;
    if (engine == null) throw const BrainException('Zoe is Loading.');
    if (isGenerating) throw const BrainException('ZOE is Generating.');

    state.value = BrainState.generating;
    lastUsage = null;
    lastFirstText = null;
    lastChunks = 0;
    lastElapsed = null;
    final watch = Stopwatch()..start();
    try {
      // Z5d: boses ni Zoe o base — habang "generating" na, para walang
      // ibang sagot na makasingit habang pinapalitan ang adapter.
      await _syncVoice(voice: voice, json: json);
      if (_engine != engine) throw const BrainException('Zoe is Loading.');
      final stream = engine.create(
        messages.map((m) => m.toLlama()).toList(),
        params: json
            ? InferenceConfig.json(maxTokens: maxTokens)
            : InferenceConfig.chat(maxTokens: maxTokens),
        enableThinking: false, // walang <think>, diretso sagot (mas mabilis)
      );
      await for (final chunk in stream) {
        final usage = chunk.usage;
        if (usage != null) lastUsage = usage;
        final text = chunk.text;
        if (text.isNotEmpty) {
          lastFirstText ??= watch.elapsed;
          lastChunks++;
          yield text;
        }
      }
    } finally {
      lastElapsed = watch.elapsed;
      if (_engine != null) state.value = BrainState.ready;
      if (_stale) {
        _stale = false;
        _onSettingsChanged();
      }
    }
  }

  /// Isang linya para sa Developer › 14, hal.
  /// "prompt 431 tok (cache 0) · 1st 6.2s (69 tok/s) · sagot 18 tok · 2.1s (8.6 tok/s) · total 8.3s".
  static String usageLine(LlamaGenerationUsage? u) {
    if (u == null) return 'sukat: wala';
    String s(Duration? d) => d == null ? '?' : '${(d.inMilliseconds / 1000).toStringAsFixed(1)}s';
    String rate(int n, Duration? d) =>
        d == null || d.inMilliseconds <= 0 ? '' : ' (${(n * 1000 / d.inMilliseconds).toStringAsFixed(1)} tok/s)';
    final cached = u.cachedPromptTokens;
    final fresh = u.promptTokens - (cached ?? 0);
    final first = u.timeToFirstToken;
    final total = u.duration;
    final gen = first != null && total != null ? total - first : null;
    if (first == null) {
      // Na-Stop habang binabasa pa ang prompt: ilan ang nabasa sa loob ng total.
      return 'prompt ${u.promptTokens} tok nabasa (cache ${cached ?? '?'}) · hindi pa tapos basahin'
          ' · ${s(total)}${rate(fresh, total)} · sagot ${u.completionTokens} tok';
    }
    return 'prompt ${u.promptTokens} tok (cache ${cached ?? '?'})'
        ' · 1st ${s(first)}${rate(fresh, first)}'
        ' · sagot ${u.completionTokens} tok · ${s(gen)}${rate(u.completionTokens, gen)}'
        ' · total ${s(total)}';
  }

  /// Sukat ng huling sagot: galing sa llama.cpp kung meron; kung wala
  /// (na-cancel bago ang huling chunk) → sariling sukat ng app.
  String get lastUsageLine {
    final u = lastUsage;
    if (u != null) return usageLine(u);
    final total = lastElapsed;
    if (total == null) return 'sukat: wala';
    String s(Duration d) => '${(d.inMilliseconds / 1000).toStringAsFixed(1)}s';
    final first = lastFirstText;
    return 'na-cancel · ${first == null ? 'walang sagot pa (binabasa pa ang prompt)' : '1st ${s(first)}'}'
        ' · ~$lastChunks tok · total ${s(total)}';
  }

  /// Dec 5: i-load ulit si Qwen gamit ang bagong [InferenceConfig.threadsOverride]
  /// / [InferenceConfig.chunkOverride] (Developer › 14). Ang LoRA ay naaalis
  /// gaya ng sa [unload]; ia-apply ulit ng auto (Z5d) sa susunod na sagot.
  Future<void> reload() async {
    await stopAndWait();
    await unload();
    await load();
  }

  /// Ihinto ang kasalukuyang sagot (Stop button).
  void stop() => _engine?.cancelGeneration();

  /// Z4c-fix: ihinto ang kasalukuyang sagot AT hintaying tumigil talaga si
  /// Qwen (hanggang [max]). true = libre na. Walang tumatakbo → true agad.
  /// Gamit: bago tumawag ulit kay Qwen pagkatapos ng timeout, para hindi
  /// "ZOE is Generating." ang susunod.
  Future<bool> stopAndWait({Duration max = InferenceConfig.stopWait}) async {
    if (!isGenerating) return true;
    stop();
    final until = DateTime.now().add(max);
    while (isGenerating && DateTime.now().isBefore(until)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return !isGenerating;
  }

  /// Alisin ang model sa RAM (hal. kapag matagal hindi ginagamit o na-delete).
  Future<void> unload() async {
    final engine = _engine;
    _engine = null;
    _loadedPath = null;
    loadedTier = null;
    loadedModelName = null;
    // Kasama ng model na nawawala ang adapter. Z5d: ia-apply ulit ng auto
    // sa susunod na `generate(voice: true)`; tapos na rin ang hawak ng Developer.
    _loraPath = null;
    _loraScale = 0;
    _loraManual = false;
    if (engine != null) {
      engine.cancelGeneration();
      try {
        await engine.dispose();
      } catch (e) {
        debugPrint('Brain unload failed: $e');
      }
    }
    state.value = BrainState.unloaded;
  }

  /// May nagbago sa Settings (pinili, na-delete, o na-update ang model).
  /// Kapag iba na ang dapat gamitin kaysa sa naka-load, i-unload.
  /// Ang tamang model ay kusang ilo-load sa susunod na generate().
  Future<void> _onSettingsChanged() async {
    if (_engine == null || state.value == BrainState.loading) return;
    if (isGenerating) {
      _stale = true; // huwag putulin ang sagot; i-check pagkatapos
      return;
    }
    try {
      final want = await _pickModel();
      if (_engine == null) return;
      if (isGenerating) {
        _stale = true;
        return;
      }
      if (want == null || want.tier != loadedTier || want.filePath != _loadedPath) {
        await unload();
      }
    } catch (e) {
      debugPrint('Brain sync failed: $e');
    }
  }
}