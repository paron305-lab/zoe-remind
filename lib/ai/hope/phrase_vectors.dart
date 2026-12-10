import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';

/// Kalagayan ng e5 vectors ng phrase bank (Developer › 20).
class PhraseVectorStatus {
  const PhraseVectorStatus({
    this.state = 'wala pa',
    this.done = 0,
    this.total = 0,
    this.ms = 0,
    this.note = '',
  });

  /// 'wala pa' / 'ginagawa' / 'handa' / 'walang e5' / 'error'.
  final String state;
  final int done;
  final int total;

  /// Gaano katagal ginawa (ms), o 0 kung galing sa cache.
  final int ms;
  final String note;

  bool get ready => state == 'handa';

  @override
  String toString() => state == 'ginagawa' ? '$state $done/$total' : '$state${note.isEmpty ? '' : ' · $note'}';
}

/// ZoeHope H2a — e5 vector ng bawat phrase sa zoe_hope.db, para sa layer 3
/// ng TopicDetector ("pinakamalapit na phrase").
///
///   • Ginagawa isang beses sa phone (background, paunti-unti), saka sine-save
///     sa `hope_phrase_vectors.bin` + `.json` (katabi ng zoe.db).
///   • Gagawin ulit kapag iba na ang version ng zoe_hope.db o ang e5 model.
///   • Habang hindi pa handa → [nearest] = null (keywords + FTS lang muna).
///   • Walang e5 ang phone (Lite / hindi pa download) → laging null.
///
/// Hindi ito user data (galing lang sa assets) kaya hindi kasama sa
/// "Burahin lahat"; pwedeng burahin anumang oras — gagawin lang ulit.
class HopePhraseVectors implements PhraseNeighbors {
  HopePhraseVectors._();
  static final instance = HopePhraseVectors._();

  static const fileName = 'hope_phrase_vectors';

  /// Ilang phrase bawat batch (isang _run ng EmbedService bawat batch).
  static const batch = 24;

  final status = ValueNotifier<PhraseVectorStatus>(const PhraseVectorStatus());

  final _repo = HopeRepo.instance;
  final _embed = EmbedService.instance;

  List<String> _topics = const [];
  Float32List? _flat;
  int _dims = 0;
  Future<void>? _building;

  bool get ready => _flat != null;

  @override
  Future<Map<String, double>?> nearest(String text) async {
    final flat = _flat;
    if (flat == null) {
      unawaited(ensureBuilt());
      return null;
    }
    final q = await _embed.queryVector(text);
    if (q == null || q.length != _dims) return null;
    final best = <String, double>{};
    for (var i = 0; i < _topics.length; i++) {
      var dot = 0.0;
      final off = i * _dims;
      for (var d = 0; d < _dims; d++) {
        dot += q[d] * flat[off + d];
      }
      final t = _topics[i];
      if (dot > (best[t] ?? -1)) best[t] = dot;
    }
    return best;
  }

  /// Gawin (o basahin mula sa cache) ang vectors. Isang beses lang sabay.
  Future<void> ensureBuilt() => _building ??= _build().whenComplete(() => _building = null);

  /// Burahin ang cache at gawin ulit (Developer › 20).
  Future<void> rebuild() async {
    await _building;
    _flat = null;
    try {
      final base = await _basePath();
      for (final ext in ['.bin', '.json']) {
        final f = File('$base$ext');
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
    await ensureBuilt();
  }

  Future<String> _basePath() async => join(await getDatabasesPath(), fileName);

  Future<void> _build() async {
    try {
      final version = await _repo.version();
      final model = _embed.spec.id;
      final phrases = await _repo.allPhrases();
      if (await _loadCache(version, model, phrases)) return;

      if (!await _embed.enabled()) {
        status.value = const PhraseVectorStatus(state: 'walang e5', note: 'Lite / hindi pa download');
        return;
      }
      final watch = Stopwatch()..start();
      final vectors = <Float32List>[];
      status.value = PhraseVectorStatus(state: 'ginagawa', total: phrases.length);
      for (var i = 0; i < phrases.length; i += batch) {
        final chunk = phrases.sublist(i, i + batch > phrases.length ? phrases.length : i + batch);
        final v = await _embed.queryVectors([for (final p in chunk) p.text]);
        if (v == null || v.length != chunk.length) {
          status.value = PhraseVectorStatus(
              state: 'error', note: 'pumalya sa ${vectors.length}/${phrases.length}');
          return;
        }
        vectors.addAll(v);
        status.value = PhraseVectorStatus(state: 'ginagawa', done: vectors.length, total: phrases.length);
        await Future<void>.delayed(const Duration(milliseconds: 20)); // pahinga para sa UI / search
      }
      final dims = vectors.first.length;
      final flat = Float32List(vectors.length * dims);
      for (var i = 0; i < vectors.length; i++) {
        flat.setRange(i * dims, (i + 1) * dims, vectors[i]);
      }
      _set(phrases, flat, dims);
      await _saveCache(version, model, phrases, flat, dims);
      status.value = PhraseVectorStatus(
          state: 'handa', done: phrases.length, total: phrases.length, ms: watch.elapsedMilliseconds,
          note: 'ginawa ${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s');
    } catch (e) {
      debugPrint('HopePhraseVectors build failed: $e');
      status.value = PhraseVectorStatus(state: 'error', note: '$e');
    }
  }

  void _set(List<PhraseHit> phrases, Float32List flat, int dims) {
    _topics = [for (final p in phrases) p.topic];
    _dims = dims;
    _flat = flat;
  }

  Future<bool> _loadCache(String version, String model, List<PhraseHit> phrases) async {
    try {
      final base = await _basePath();
      final metaFile = File('$base.json');
      final binFile = File('$base.bin');
      if (!await metaFile.exists() || !await binFile.exists()) return false;
      final meta = jsonDecode(await metaFile.readAsString()) as Map<String, dynamic>;
      final ids = (meta['ids'] as List).cast<int>();
      if (meta['version'] != version || meta['model'] != model) return false;
      if (ids.length != phrases.length) return false;
      for (var i = 0; i < ids.length; i++) {
        if (ids[i] != phrases[i].id) return false;
      }
      final dims = meta['dims'] as int;
      final bytes = await binFile.readAsBytes();
      if (bytes.lengthInBytes != ids.length * dims * 4) return false;
      // Kopya para siguradong naka-align sa 4 bytes.
      final flat = Float32List.view(Uint8List.fromList(bytes).buffer, 0, ids.length * dims);
      _set(phrases, flat, dims);
      status.value = PhraseVectorStatus(
          state: 'handa', done: ids.length, total: ids.length, note: 'cache v$version');
      return true;
    } catch (e) {
      debugPrint('HopePhraseVectors cache → gagawin ulit: $e');
      return false;
    }
  }

  Future<void> _saveCache(
      String version, String model, List<PhraseHit> phrases, Float32List flat, int dims) async {
    try {
      final base = await _basePath();
      await File('$base.bin').writeAsBytes(flat.buffer.asUint8List(), flush: true);
      await File('$base.json').writeAsString(jsonEncode({
        'version': version,
        'model': model,
        'dims': dims,
        'ids': [for (final p in phrases) p.id],
      }));
    } catch (e) {
      debugPrint('HopePhraseVectors save failed: $e');
    }
  }
}