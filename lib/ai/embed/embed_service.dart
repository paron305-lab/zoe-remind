import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/embed/embed_model_store.dart';
import 'package:zoe_remind/ai/embed/embed_models.dart';
import 'package:zoe_remind/ai/embed/embedder.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/core/device/brain_profile.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/rag/embed_indexer.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Snapshot para sa Settings / Developer.
class EmbedStatus {
  const EmbedStatus({
    this.profile,
    this.modelReady = false,
    this.loaded = false,
    this.syncing = false,
    this.vectors = 0,
    this.items = 0,
    this.lastSync,
    this.lastError,
  });

  final BrainProfile? profile;
  final bool modelReady;
  final bool loaded;
  final bool syncing;

  /// Ilan ang may vector / ilan lahat ang item (huling sync).
  final int vectors;
  final int items;
  final String? lastSync;
  final String? lastError;

  bool get active => (profile?.usesEmbeddings ?? false) && modelReady;

  EmbedStatus copyWith({
    BrainProfile? profile,
    bool? modelReady,
    bool? loaded,
    bool? syncing,
    int? vectors,
    int? items,
    String? lastSync,
    String? lastError,
    bool clearError = false,
  }) =>
      EmbedStatus(
        profile: profile ?? this.profile,
        modelReady: modelReady ?? this.modelReady,
        loaded: loaded ?? this.loaded,
        syncing: syncing ?? this.syncing,
        vectors: vectors ?? this.vectors,
        items: items ?? this.items,
        lastSync: lastSync ?? this.lastSync,
        lastError: clearError ? null : (lastError ?? this.lastError),
      );
}

/// Z1b — ang "pag-unawa sa kahulugan" ni Zoe habang tumatakbo ang app.
///
///   [queryVector]  → vector ng tanong (para sa SemanticSearch). null =
///                    keyword lang (walang model, kulang RAM, Developer OFF…)
///   [syncSoon]     → kusang gumagawa ng vector ng bago / nabagong item
///   [autoDownload] → kasama ng download ng Zoe Lite / Plus
///
/// Patakaran sa RAM (spike, Nov 30: e5-small = +286 MB sa app):
///   • nilo-load lang kapag kailangan, at kapag sapat ang libreng RAM NGAYON
///     ([BrainProfile.canLoadNow]); kulang → keyword ang sagot, walang crash
///   • tinatanggal sa RAM pagkalipas ng [idleUnload] na walang gamit
///   • isang trabaho lang sa isang pagkakataon (tanong o batch ng sync)
///   • pumalya ang load [BrainProfile.maxFailures]× → keyword lang na
///   • hindi nag-i-index habang nagsasalita si Qwen
///
/// Lahat sa phone. Walang vector o text na umaalis.
class EmbedService {
  EmbedService._() {
    SettingsRepository.changes.addListener(_onSettings);
  }
  static final instance = EmbedService._();

  final status = ValueNotifier<EmbedStatus>(const EmbedStatus());

  EmbedModelSpec get spec => EmbedModels.e5Small;

  static const idleUnload = Duration(minutes: 3);
  static const profileTtl = Duration(minutes: 5);

  final _settings = SettingsRepository();
  final _store = EmbedModelStore.instance;

  BrainProfile? _profile;
  DateTime? _profileAt;
  LlamaEmbedder? _embedder;
  Future<LlamaEmbedder?>? _loading;
  Future<void> _lock = Future.value();
  Timer? _idle;
  Timer? _syncTimer;
  bool _syncing = false;

  /// Z3: huling mga vector ng tanong (text → vector, oras). Maliit lang.
  final Map<String, (Float32List, DateTime)> _recent = {};
  static const _recentMax = 8;
  static const _recentTtl = Duration(minutes: 2);

  bool get isLoaded => _embedder != null;

  // ───────────────────────── Estado ─────────────────────────

  Future<BrainProfile> profile({bool refresh = false}) async {
    final p = _profile;
    final at = _profileAt;
    if (!refresh && p != null && at != null && DateTime.now().difference(at) < profileTtl) return p;
    final fresh = await BrainProfile.detect(_settings.getValue);
    _profile = fresh;
    _profileAt = DateTime.now();
    return fresh;
  }

  Future<bool> modelReady() async {
    try {
      return await _store.isReady(spec);
    } catch (_) {
      return false;
    }
  }

  /// Gumagamit ba ng kahulugan ngayon (kaya ng phone + naka-download).
  Future<bool> enabled() async => (await profile()).usesEmbeddings && await modelReady();

  /// Basahin ulit ang lahat para sa Settings / Developer.
  Future<EmbedStatus> refreshStatus() async {
    final p = await profile(refresh: true);
    final ready = await modelReady();
    var vectors = status.value.vectors;
    try {
      vectors = await VectorStore.instance.count(model: spec.id);
    } catch (_) {
      // hindi pa bukas ang database — ang dating bilang muna
    }
    status.value = status.value.copyWith(
      profile: p,
      modelReady: ready,
      loaded: isLoaded,
      syncing: _syncing,
      vectors: vectors,
    );
    return status.value;
  }

  // ───────────────────────── Para sa search ─────────────────────────

  /// Vector ng tanong. null = keyword lang. Hindi nagta-throw.
  /// Ang unang tanong ay may load (~1.2 s sa spike); kapag lumampas sa
  /// [timeout], keyword muna — tuloy ang load para sa susunod.
  ///
  /// Z3: ang huling [_recentMax] na vector ay naka-cache nang [_recentTtl] —
  /// ang Retriever (Context Pack) at ang ExampleBank ay parehong humihingi ng
  /// vector ng parehong mensahe; isang beses lang ito ginagawa.
  Future<Float32List?> queryVector(String text, {Duration timeout = const Duration(seconds: 3)}) async {
    try {
      final key = '${spec.id}|$text';
      final hit = _recent[key];
      if (hit != null && DateTime.now().difference(hit.$2) < _recentTtl) return hit.$1;
      if (!await enabled()) return null;
      final v = await _run((e) => e.embedQuery(text)).timeout(timeout);
      _recent.remove(key);
      _recent[key] = (v, DateTime.now());
      while (_recent.length > _recentMax) {
        _recent.remove(_recent.keys.first);
      }
      syncSoon();
      return v;
    } catch (e) {
      debugPrint('[EmbedService] query → keyword lang: $e');
      return null;
    }
  }

  /// H2a: vector ng maraming maikling text (phrase bank ng ZoeHope), gamit ang
  /// "query: " — pareho ng mensahe ng user, kaya magkatulad ang kinukumpara.
  /// Isang batch = isang [_run] (maikli lang, para hindi maipit ang search).
  /// null = hindi kaya ngayon (Lite na walang e5, pumalya). Hindi nagta-throw.
  Future<List<Float32List>?> queryVectors(List<String> texts) async {
    try {
      if (texts.isEmpty) return const [];
      if (!await enabled()) return null;
      return await _run((e) async => [for (final t in texts) await e.embedQuery(t)]);
    } catch (e) {
      debugPrint('[EmbedService] queryVectors → wala: $e');
      return null;
    }
  }

  /// Lahat ng vector ng kasalukuyang model.
  Future<List<VectorEntry>> vectors() => VectorStore.instance.all(spec.id);

  // ───────────────────────── Sync (background) ─────────────────────────

  /// Mag-sync pagkalipas ng [delay] (isang beses lang kahit ilang tawag).
  /// Tinatawag pagbukas ng chat at pagkatapos ng bawat tanong.
  void syncSoon({Duration delay = const Duration(seconds: 4)}) {
    if (_syncTimer?.isActive ?? false) return;
    _syncTimer = Timer(delay, () => unawaited(sync()));
  }

  /// Gawin ang vector ng bago / nabago; burahin ang wala na.
  Future<int> sync() async {
    if (_syncing) return 0;
    if (!await enabled()) return 0;
    _syncing = true;
    status.value = status.value.copyWith(syncing: true);
    var done = 0;
    var paused = false;
    try {
      final indexer = EmbedIndexer();
      done = await indexer.run(
        model: spec.id,
        embed: (texts) => _run((e) => e.embedPassages(texts)),
        shouldPause: () {
          paused = QwenEngine.instance.isGenerating;
          return paused;
        },
      );
      final p = await indexer.plan(spec.id);
      status.value = status.value.copyWith(
        vectors: p.total - p.toEmbed.length,
        items: p.total,
        lastSync: '${_hhmm(DateTime.now())} · +$done',
        clearError: true,
      );
    } catch (e) {
      debugPrint('[EmbedService] sync failed: $e');
      status.value = status.value.copyWith(lastError: 'Sync: $e');
    } finally {
      _syncing = false;
      status.value = status.value.copyWith(syncing: false, loaded: isLoaded);
    }
    if (paused) syncSoon(delay: const Duration(seconds: 30));
    return done;
  }

  // ───────────────────────── Download / delete ─────────────────────────

  /// Kasama ng download ng Zoe Lite / Plus: kapag kaya ng phone at wala pa
  /// ang e5-small, i-download din. Hindi nagta-throw.
  Future<void> autoDownload() async {
    try {
      final p = await profile(refresh: true);
      if (!p.usesEmbeddings || await modelReady() || _store.isRunning) return;
      final err = await _store.download(spec);
      if (err != null) status.value = status.value.copyWith(lastError: err);
      await refreshStatus();
      syncSoon();
    } catch (e) {
      debugPrint('[EmbedService] autoDownload failed: $e');
    }
  }

  /// Settings › Download.
  Future<String?> download() async {
    final err = await _store.download(spec);
    await refreshStatus();
    if (err == null) syncSoon(delay: const Duration(seconds: 1));
    return err;
  }

  /// Settings › Delete: tanggal sa RAM + burahin ang file. Naiiwan ang
  /// vectors (maliit; magagamit ulit kapag na-download ulit ang parehong model).
  Future<void> deleteModel() async {
    _recent.clear();
    await unload();
    await _store.delete(spec);
    await refreshStatus();
  }

  /// Developer override (Auto / ON / OFF).
  Future<void> setOverride(UnderstandingOverride o) async {
    await _settings.setValue(BrainProfile.overrideKey, o.name);
    if (o == UnderstandingOverride.on) {
      await _settings.setValue(BrainProfile.failKey, '0');
    }
    if (o == UnderstandingOverride.off) await unload();
    await refreshStatus();
  }

  Future<UnderstandingOverride> getOverride() async =>
      UnderstandingOverride.parse(await _settings.getValue(BrainProfile.overrideKey));

  // ───────────────────────── Load / unload ─────────────────────────

  /// Isang trabaho lang sa isang pagkakataon (llama context = hindi sabay).
  Future<T> _run<T>(Future<T> Function(Embedder e) job) async {
    final previous = _lock;
    final done = Completer<void>();
    _lock = done.future;
    try {
      await previous;
      final e = await _ensureLoaded();
      if (e == null) throw StateError('hindi ma-load ang embedder');
      return await job(e);
    } finally {
      done.complete();
      _touch();
    }
  }

  Future<LlamaEmbedder?> _ensureLoaded() {
    final e = _embedder;
    if (e != null) return Future.value(e);
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  Future<LlamaEmbedder?> _load() async {
    final avail = await DeviceMemory.availRamMb();
    final low = await DeviceMemory.lowMemory();
    if (!BrainProfile.canLoadNow(availRamMb: avail, lowMemory: low)) {
      status.value = status.value.copyWith(
          lastError: 'Kulang ang libreng RAM ngayon (${avail ?? '-'} MB) — keyword muna');
      return null;
    }
    try {
      final path = await EmbedModelStore.pathOf(spec);
      final e = await LlamaEmbedder.load(spec, path);
      _embedder = e;
      await _settings.setValue(BrainProfile.failKey, '0');
      status.value = status.value.copyWith(loaded: true, clearError: true);
      return e;
    } catch (err) {
      debugPrint('[EmbedService] load failed: $err');
      final fails = (int.tryParse(await _settings.getValue(BrainProfile.failKey) ?? '') ?? 0) + 1;
      await _settings.setValue(BrainProfile.failKey, '$fails');
      await profile(refresh: true);
      status.value = status.value.copyWith(lastError: 'Load: $err (pumalya $fails×)');
      return null;
    }
  }

  void _touch() {
    _idle?.cancel();
    if (_embedder != null) _idle = Timer(idleUnload, () => unawaited(unload()));
  }

  /// Alisin sa RAM (hinihintay matapos ang kasalukuyang trabaho).
  Future<void> unload() async {
    _idle?.cancel();
    final previous = _lock;
    final done = Completer<void>();
    _lock = done.future;
    try {
      await previous;
      final e = _embedder;
      _embedder = null;
      await e?.dispose();
    } finally {
      done.complete();
      status.value = status.value.copyWith(loaded: false);
    }
  }

  /// May nagbago sa Settings (hal. override) → basahin ulit ang profile.
  void _onSettings() {
    _profileAt = null;
  }

  static String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}