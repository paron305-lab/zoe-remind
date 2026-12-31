import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';
import 'package:path/path.dart' as p;
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/prompt_cache.dart';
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
///   QwenEngine.instance.generate([...], stable: 1);      // chat-0: ang unang 1 mensahe
///                                                        // ay laging pareho → hindi na babasahin ulit
///   await QwenEngine.instance.prepare([...]);            // chat-0: ihanda iyon sa background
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

  // ───────────── chat-0: naaalalang simula ng prompt ─────────────
  //
  // `generate(stable: n)`: ang unang n mensahe (system + static na halimbawa)
  // ay laging pareho. Unang gamit → babasahin, saka ise-save ang memory ni Qwen
  // sa file ([PromptCache]). Susunod → ilo-load ang file, at ang bagong mensahe
  // na lang ang babasahin. Pumalya → gaya ng dati (buong prompt), walang error
  // sa user; dalawang palya → patay hanggang i-load ulit ang model.

  /// Ano ang nangyari sa huling sagot (Developer › 14), hal.
  /// "na-load 131 tok · 24 ms", "ginawa 131 tok · 6.9 s · 20.1 MB", "wala".
  String lastPrefix = 'wala';

  /// Bersyon ng llama.cpp na nasa app (Developer › 14).
  String? runtimeBuild;

  /// Threads na talagang ginagamit ng runtime (Developer › 14).
  int? runtimeThreads;

  final _cache = PromptCache.instance;
  String? _identity;
  int _prefixTokens = 0;
  int _prefixFails = 0;
  bool _stopped = false;
  ({String id, Future<void> done})? _preparing;

  /// Simulang naputol bago na-save (inabot ng limit ang sagot). Itutuloy sa
  /// background, para mabilis na ang susunod kahit mabagal ang phone.
  ({List<BrainMessage> head, bool voice})? _unfinished;
  static const _resumeDelay = Duration(seconds: 1);

  /// Inihahanda ba ngayon ang simula ng prompt ([prepare])?
  bool get isPreparing => _preparing != null;

  final _settings = SettingsRepository();
  LlamaEngine? _engine;
  Future<void>? _loading;
  String? _loadedPath;

  /// May nagbago sa Settings habang sumasagot → i-check pagkatapos.
  bool _stale = false;

  bool get isLoaded => _engine != null;
  /// May ginagawa si Qwen: sumasagot, o inihahanda ang simula ng prompt.
  bool get isGenerating => state.value == BrainState.generating || _preparing != null;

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
      await _readRuntime(engine);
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

  /// chat-0: bersyon ng runtime + mga setting na nakakaapekto sa naka-save na
  /// memory. Hindi suportado → walang prefix (gaya ng dati). Hindi nagta-throw.
  Future<void> _readRuntime(LlamaEngine engine) async {
    _identity = null;
    _prefixFails = 0;
    runtimeBuild = null;
    runtimeThreads = null;
    try {
      runtimeThreads = (await engine.getLoadReport())?.threads;
    } catch (e) {
      debugPrint('Brain load report failed: $e');
    }
    try {
      final id = await engine.stateIdentity();
      runtimeBuild = id.runtimeBuild;
      _identity = '${id.runtimeBuild}|${id.sessionFormatVersion}|${id.contextSize}|${id.contextConfigDigest}';
    } catch (e) {
      debugPrint('Brain state identity failed: $e — walang prefix');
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
  /// [stable] (chat-0) = ilang mensahe sa SIMULA ang laging pareho (hal. 1 =
  /// ang system prompt). Hindi na ito babasahin ulit bawat mensahe. 0 = wala.
  /// Isang generation lang sa isang pagkakataon.
  Stream<String> generate(
    List<BrainMessage> messages, {
    int? maxTokens,
    bool json = false,
    bool voice = false,
    int stable = 0,
  }) async* {
    await load();
    final engine = _engine;
    if (engine == null) throw const BrainException('Zoe is Loading.');
    // Inihahanda pa ang simula ng prompt? Iyon din ang kailangan → hintayin
    // (babasahin din naman). Iba ang kailangan → ihinto, mas mahalaga ang sagot.
    final preparing = _preparing;
    if (preparing != null) {
      if (stable > 0 && preparing.id == _headId(messages, stable, voice)) {
        await preparing.done;
      } else {
        await stopAndWait();
      }
    }
    if (isGenerating) throw const BrainException('ZOE is Generating.');

    _stopped = false;
    _prefixTokens = 0;
    lastPrefix = 'wala';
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
      _unfinished = null;
      if (!await _useHead(engine, messages, stable)) {
        _unfinished = (head: messages.sublist(0, stable), voice: voice);
      }
      if (_engine != engine) throw const BrainException('Zoe is Loading.');
      if (_stopped) return; // na-Stop habang binabasa ang simula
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
      _checkHead();
    } finally {
      lastElapsed = watch.elapsed;
      if (_engine != null) state.value = BrainState.ready;
      if (_stale) {
        _stale = false;
        _onSettingsChanged();
      }
      _resumeHead();
    }
  }

  // ───────────── chat-0: simula ng prompt ─────────────

  void _resumeHead() {
    final todo = _unfinished;
    if (todo == null) return;
    _unfinished = null;
    Timer(_resumeDelay, () {
      // Na-unload na, o may bagong mensahe → huwag na.
      if (_engine != null && !isGenerating) unawaited(prepare(todo.head, voice: todo.voice));
    });
  }

  static String _headId(List<BrainMessage> messages, int stable, bool voice) => PromptCache.keyOf([
        voice,
        for (final m in messages.take(stable)) ...[m.role.name, m.text],
      ]);

  bool get _headOn => InferenceConfig.promptCache && _identity != null && _prefixFails < 2;

  /// File ng naka-save na memory para sa simula na ito. Kasama sa pangalan ang
  /// model, runtime, at boses (LoRA): iba ang isa → ibang file.
  Future<File> _headFile(List<BrainMessage> messages, int stable) {
    final lora = _loraPath;
    return _cache.fileFor(PromptCache.keyOf([
      loadedModelName,
      _identity,
      lora == null ? 'base' : '${p.basename(lora)}@$_loraScale',
      for (final m in messages.take(stable)) ...[m.role.name, m.text],
    ]));
  }

  /// Ilagay sa memory ni Qwen ang unang [stable] mensahe: i-load kung naka-save
  /// na; kung hindi, basahin at i-save. Hindi nagta-throw: pumalya → babasahin
  /// na lang ang buong prompt, gaya ng dati.
  /// false = naputol ng [stop] habang binabasa (hindi na-save).
  Future<bool> _useHead(LlamaEngine engine, List<BrainMessage> messages, int stable) async {
    if (!InferenceConfig.promptCache) {
      lastPrefix = 'OFF';
      return true;
    }
    if (!_headOn || stable <= 0 || stable >= messages.length) return true;
    final watch = Stopwatch()..start();
    try {
      final file = await _headFile(messages, stable);
      if (await file.exists()) {
        try {
          final saved = await engine.stateLoadFile(file.path, tokenCapacity: InferenceConfig.contextSize);
          _prefixTokens = saved.tokens.length;
          lastPrefix = 'na-load $_prefixTokens tok · ${watch.elapsedMilliseconds} ms';
          unawaited(_cache.touch(file));
          return true;
        } catch (e) {
          debugPrint('Brain prefix load failed: $e — gagawin ulit');
          await file.delete();
        }
      }
      final tokens = await _headTokens(engine, messages, stable);
      if (tokens.length < InferenceConfig.promptCacheMin) return true;
      // maxTokens 0 = basahin lang, walang sagot. Napipigil ng [stop].
      await engine.generateFromTokens(tokens, params: const GenerationParams(maxTokens: 0)).drain<void>();
      if (_stopped || _engine != engine) {
        lastPrefix = 'naputol · ${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s';
        return false; // kulang ang nabasa → huwag i-save
      }
      final temp = File('${file.path}.tmp');
      if (!await engine.stateSaveFile(temp.path, tokens: tokens)) {
        throw const BrainException('hindi na-save');
      }
      await temp.rename(file.path);
      _prefixTokens = tokens.length;
      final mb = (await file.length() / (1024 * 1024)).toStringAsFixed(1);
      lastPrefix = 'ginawa $_prefixTokens tok · ${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s · $mb MB';
      unawaited(_cache.prune(keep: file));
      return true;
    } catch (e) {
      if (_stopped) return false;
      _prefixFails++;
      _prefixTokens = 0;
      lastPrefix = 'pumalya: $e';
      debugPrint('Brain prefix failed: $e');
      return true;
    }
  }

  /// Mga token ng unang [stable] mensahe, eksaktong gaya ng magiging simula ng
  /// totoong prompt. Dalawang prompt na magkaiba lang ang huling mensahe ang
  /// pinagkukumpara, dahil ayaw ng template ng Qwen3.5 ng walang mensahe ng user.
  Future<List<int>> _headTokens(LlamaEngine engine, List<BrainMessage> messages, int stable) async {
    Future<String> render(String last) async {
      final t = await engine.chatTemplate(
        [for (final m in messages.take(stable)) m.toLlama(), BrainMessage.user(last).toLlama()],
        enableThinking: false,
      );
      return t.prompt;
    }

    final head = PromptCache.sharedHead(await render('A'), await render('0'));
    return head.isEmpty ? const [] : engine.tokenize(head);
  }

  /// Nagamit ba talaga? Kapag hindi (cache 0 pa rin), sayang ang pag-load →
  /// dalawang beses na ganito → patay.
  void _checkHead() {
    final cached = lastUsage?.cachedPromptTokens;
    if (_prefixTokens == 0 || cached == null || cached >= _prefixTokens) return;
    _prefixFails++;
    lastPrefix = '$lastPrefix · hindi nagamit (cache $cached)';
  }

  /// chat-0: ihanda sa background ang [head] (hal. ang system prompt) para ang
  /// unang mensahe ay mabilis na rin. Naka-save na → walang gagawin. May
  /// ginagawa si Qwen → hindi na itutuloy. Hindi nagta-throw.
  Future<void> prepare(List<BrainMessage> head, {bool voice = false}) async {
    if (head.isEmpty) return;
    try {
      await load();
    } catch (_) {
      return; // walang model
    }
    final engine = _engine;
    if (engine == null || isGenerating || !_headOn) return;
    final done = Completer<void>();
    _preparing = (id: _headId(head, head.length, voice), done: done.future);
    _stopped = false;
    try {
      await _syncVoice(voice: voice, json: false);
      if (_engine != engine || await (await _headFile(head, head.length)).exists()) return;
      await _useHead(engine, [...head, const BrainMessage.user('A')], head.length);
    } catch (e) {
      debugPrint('Brain prepare failed: $e');
    } finally {
      _preparing = null;
      done.complete();
      if (_stale) {
        _stale = false;
        unawaited(_onSettingsChanged());
      }
    }
  }

  /// Bago sumagot sa user: ihinto ang lumang ginagawa (nag-timeout na sagot,
  /// buod…). Hindi inihihinto ang [prepare]; ang [generate] ang magpapasya.
  Future<void> makeWay() async {
    if (isPreparing) return;
    await stopAndWait();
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
  void stop() {
    _stopped = true;
    _engine?.cancelGeneration();
  }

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
        final gone = _loadedPath;
        await unload();
        // Nabura ang model → wala nang silbi ang mga naka-save na simula.
        if (gone != null && !await File(gone).exists()) await _cache.clear();
      }
    } catch (e) {
      debugPrint('Brain sync failed: $e');
    }
  }
}