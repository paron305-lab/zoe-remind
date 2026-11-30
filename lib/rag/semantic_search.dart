import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Hinahanap ng Retriever ang kahulugan dito. null = walang kahulugan
/// (walang model, kulang RAM, hindi pa handa, pumalya) → keyword lang.
typedef SemanticLookup = Future<List<SemanticHit>?> Function(
  String question, {
  bool includeMemories,
});

/// Z1b — paghahanap ayon sa KAHULUGAN.
///
///   tanong → vector (EmbedService, e5-small)
///   → cosine sa LAHAT ng naka-save na vector (VectorStore, nasa RAM)
///   → z ng bawat isa (laban sa lahat) → [topN] na pinakamalapit
///   → kinukuha ang doc nila (SearchRepository.docsByKeys)
///
/// Ang Retriever ang nagsasama sa keyword (HybridFusion.fuse). Hindi
/// nagta-throw: anumang problema → null → keyword lang, gaya ng dati.
class SemanticSearch {
  SemanticSearch({
    Future<Float32List?> Function(String text)? queryVector,
    Future<List<VectorEntry>> Function()? vectors,
    Future<List<RetrievalDoc>> Function(List<String> keys)? docs,
  })  : _queryVector = queryVector ?? EmbedService.instance.queryVector,
        _vectors = vectors ?? EmbedService.instance.vectors,
        _docs = docs ?? SearchRepository().docsByKeys;

  static final instance = SemanticSearch();

  final Future<Float32List?> Function(String text) _queryVector;
  final Future<List<VectorEntry>> Function() _vectors;
  final Future<List<RetrievalDoc>> Function(List<String> keys) _docs;

  /// Ilan ang kinukuhang doc (sapat sa HybridFusion: #1, #2, hanggang
  /// maxSemOnly na bago, at ang minDocs check).
  static const topN = 10;

  Future<List<SemanticHit>?> lookup(String question, {bool includeMemories = true}) async {
    try {
      final q = await _queryVector(question);
      if (q == null) return null;
      var entries = await _vectors();
      if (!includeMemories) {
        entries = [for (final e in entries) if (e.kind != RetrievalSource.memory) e];
      }
      if (entries.length < HybridConfig.chosen.minDocs) return null;

      final sims = [for (final e in entries) HybridFusion.cosine(q, e.vec)];
      final z = HybridFusion.zScores(sims);
      final order = List<int>.generate(entries.length, (i) => i)
        ..sort((a, b) => sims[b].compareTo(sims[a]));
      final top = order.take(topN).toList();

      final docs = await _docs([for (final i in top) entries[i].key]);
      final byKey = {for (final d in docs) VectorStore.keyOf(d.source, d.id): d};
      return [
        for (final i in top)
          if (byKey[entries[i].key] case final d?) SemanticHit(d, sims[i], z[i]),
      ];
    } catch (e) {
      debugPrint('[SemanticSearch] keyword lang: $e');
      return null;
    }
  }
}