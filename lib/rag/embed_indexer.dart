  import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Isang item na kailangang may vector.
class EmbedItem {
  const EmbedItem(this.kind, this.id, this.text, this.hash);

  final RetrievalSource kind;
  final int id;

  /// Ang ini-embed (HybridFusion.passageOf).
  final String text;

  /// md5 ng [text] — nabago ang note → iba ang hash → gagawin ulit.
  final String hash;

  String get key => VectorStore.keyOf(kind, id);
}

/// Ano ang gagawin sa isang sync.
class IndexPlan {
  const IndexPlan({required this.toEmbed, required this.toDelete, required this.total});

  /// Bago o nabago (o ibang model ang dati).
  final List<EmbedItem> toEmbed;

  /// May vector pero wala na ang item (binura).
  final List<String> toDelete;

  /// Ilan lahat ang item na dapat may vector.
  final int total;

  bool get isEmpty => toEmbed.isEmpty && toDelete.isEmpty;
}

/// Z1b — kusang ginagawang vector ang bawat note / memory / reminder / task.
///
/// Hindi kailangang galawin ang bawat repository: tuwing sync, binabasa ang
/// lahat ng item ([SearchRepository.allDocs]), kinukuwenta ang md5 ng text,
/// at ikinukumpara sa naka-save:
///   • wala pang vector / nabago ang text / ibang model → i-embed
///   • may vector pero wala na ang item → burahin
///
/// Batch na [batchSize]; humihinto kapag [run]'s `shouldPause` ay true
/// (hal. nagsasalita si Qwen) — itutuloy sa susunod na sync.
/// Walang model dito: ang `embed` ay ibinibigay (EmbedService o pekeng
/// embedder sa test) → test/rag/embed_indexer_test.dart.
class EmbedIndexer {
  EmbedIndexer({SearchRepository? repo, VectorStore? store})
      : _repo = repo ?? SearchRepository(),
        _store = store ?? VectorStore.instance;

  final SearchRepository _repo;
  final VectorStore _store;

  static const batchSize = 8;

  static String hashOf(String text) => md5.convert(utf8.encode(text)).toString();

  /// Mga item mula sa docs (walang laman = hindi kasama).
  static List<EmbedItem> itemsOf(Iterable<RetrievalDoc> docs) => [
        for (final d in docs)
          if (HybridFusion.passageOf(d).trim().isNotEmpty)
            EmbedItem(d.source, d.id, HybridFusion.passageOf(d), hashOf(HybridFusion.passageOf(d))),
      ];

  /// Pure: ano ang gagawin. [saved] = key → hash ng [model] lang.
  /// [savedKeys] = lahat ng key (kahit anong model).
  static IndexPlan planFor(List<EmbedItem> items, Map<String, String> saved, Set<String> savedKeys) {
    final want = {for (final it in items) it.key};
    return IndexPlan(
      toEmbed: [for (final it in items) if (saved[it.key] != it.hash) it],
      toDelete: [for (final k in savedKeys) if (!want.contains(k)) k],
      total: items.length,
    );
  }

  Future<IndexPlan> plan(String model) async {
    final items = itemsOf(await _repo.allDocs());
    return planFor(items, await _store.hashes(model), await _store.keys());
  }

  /// I-sync. Ibinabalik kung ilan ang na-embed.
  Future<int> run({
    required String model,
    required Future<List<Float32List>> Function(List<String> texts) embed,
    bool Function()? shouldPause,
    void Function(int done, int total)? onProgress,
  }) async {
    final p = await plan(model);
    await _store.deleteKeys(p.toDelete);
    var done = 0;
    for (var i = 0; i < p.toEmbed.length; i += batchSize) {
      if (shouldPause?.call() ?? false) break;
      final end = i + batchSize < p.toEmbed.length ? i + batchSize : p.toEmbed.length;
      final chunk = p.toEmbed.sublist(i, end);
      final vectors = await embed([for (final it in chunk) it.text]);
      if (vectors.length != chunk.length) break;
      await _store.upsertAll(model, [
        for (var j = 0; j < chunk.length; j++) (chunk[j].kind, chunk[j].id, vectors[j], chunk[j].hash),
      ]);
      done += chunk.length;
      onProgress?.call(done, p.toEmbed.length);
    }
    return done;
  }
}