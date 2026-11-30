import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';
import 'package:zoe_remind/rag/semantic_search.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Takbuhin:  flutter test test/rag/semantic_search_test.dart
///
/// Z1b: SemanticSearch (vector ng tanong → pinakamalalapit na doc) at ang
/// Retriever na may kahulugan. Walang model / database: pekeng vectors.
class _FakeSearch extends SearchRepository {
  _FakeSearch(this.docs);
  final List<RetrievalDoc> docs;

  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async {
    final words = terms.expand((t) => t.alts).map((a) => a.replaceAll('=', '')).toList();
    return docs.where((d) {
      if (!includeMemories && d.isMemory) return false;
      final text = '${d.title} ${d.text}'.toLowerCase();
      return words.any(text.contains);
    }).toList();
  }
}

void main() {
  final now = DateTime(2026, 11, 30, 9);

  RetrievalDoc doc(int id, String title, {String text = '', RetrievalSource source = RetrievalSource.note}) =>
      RetrievalDoc(source: source, id: id, title: title, text: text.isEmpty ? title : text, updatedAt: now);

  final docs = [
    doc(1, 'Wifi bahay', text: 'ZoeHome / password: zoe2026'),
    doc(2, 'Gym', text: 'locker code 4521'),
    doc(3, 'Passport', text: 'nasa drawer'),
    doc(4, 'Meralco', text: 'Paid Nov 15'),
    doc(5, 'Adobo', text: 'toyo suka bawang'),
    doc(6, 'Dentist', source: RetrievalSource.reminder),
    doc(7, 'Allergic ako sa hipon', source: RetrievalSource.memory),
    doc(8, 'Bike', text: 'lock 1234'),
  ];
  final byKey = {for (final d in docs) VectorStore.keyOf(d.source, d.id): d};

  /// Vector: 8 dims — bawat doc ay sariling direksyon (+ kaunting karaniwan),
  /// kaya ~0.70 ang sim ng lahat at 1.0 ang sa sarili (namumukod-tangi).
  Float32List axis(int i, {double main = 1.0}) {
    final v = Float32List(8)..fillRange(0, 8, 0.3);
    v[i] = main;
    var s = 0.0;
    for (final x in v) {
      s += x * x;
    }
    final n = 1 / math.sqrt(s);
    for (var k = 0; k < v.length; k++) {
      v[k] *= n;
    }
    return v;
  }

  final entries = [for (final d in docs) VectorEntry(d.source, d.id, axis(d.id - 1))];

  SemanticSearch semantic({Float32List? query, List<String>? asked}) => SemanticSearch(
        queryVector: (_) async => query,
        vectors: () async => entries,
        docs: (keys) async {
          asked?.addAll(keys);
          return [for (final k in keys) if (byKey[k] != null) byKey[k]!];
        },
      );

  group('SemanticSearch.lookup', () {
    test('pinakamalapit muna; ang namumukod-tangi ay mataas ang z', () async {
      final hits = await semantic(query: axis(0)).lookup('pang-connect sa internet');
      expect(hits, isNotNull);
      expect(hits!.first.doc.id, 1);
      expect(hits.first.z, greaterThan(HybridConfig.chosen.zMaybe));
      expect(hits[1].z, lessThan(HybridConfig.chosen.zMaybe));
    });

    test('walang vector ng tanong (walang model / kulang RAM) → null', () async {
      expect(await semantic(query: null).lookup('kahit ano'), isNull);
    });

    test('memory OFF → walang memory sa hinahanap', () async {
      final asked = <String>[];
      final hits = await semantic(query: axis(6), asked: asked).lookup('hipon', includeMemories: false);
      expect(asked.any((k) => k.startsWith('memory#')), isFalse);
      expect(hits!.any((h) => h.doc.isMemory), isFalse);
    });

    test('kaunti ang vectors (< minDocs) → null', () async {
      final few = SemanticSearch(
        queryVector: (_) async => axis(0),
        vectors: () async => entries.take(3).toList(),
        docs: (keys) async => [for (final k in keys) byKey[k]!],
      );
      expect(await few.lookup('wifi'), isNull);
    });

    test('pumalya ang pagbasa → null (hindi nagta-throw)', () async {
      final broken = SemanticSearch(
        queryVector: (_) async => axis(0),
        vectors: () async => throw StateError('db'),
        docs: (keys) async => const [],
      );
      expect(await broken.lookup('wifi'), isNull);
    });
  });

  group('Retriever + kahulugan', () {
    Retriever retriever(SemanticLookup? lookup) =>
        Retriever(repo: _FakeSearch(docs), clock: () => now, semantic: lookup);

    test('walang salitang tumama → "Baka ito?" galing sa kahulugan', () async {
      // "internet" ay synonym ng wifi (keyword) — kaya "pang-connect" lang.
      final hits = await retriever(semantic(query: axis(0)).lookup).search('pang-connect ko');
      expect(hits, isNotEmpty);
      expect(hits.first.doc.id, 1);
      expect(hits.first.isSure, isFalse);
      expect(hits.first.matched, 0);
    });

    test('walang kahulugan (null) → keyword lang, gaya ng dati', () async {
      final hits = await retriever((q, {bool includeMemories = true}) async => null)
          .search('pang-connect ko');
      expect(hits, isEmpty);
    });

    test('sigurado ang keyword → hindi na tinatawag ang kahulugan', () async {
      var called = false;
      final hits = await retriever((q, {bool includeMemories = true}) async {
        called = true;
        return null;
      }).search('locker code gym');
      expect(hits.first.doc.id, 2);
      expect(hits.first.isSure, isTrue);
      expect(called, isFalse);
    });

    test('hindi kailanman ginagawang sigurado ng kahulugan (zStrong = ∞)', () async {
      // keyword: "wifi" lang ang tumama → "Baka ito?"; kahulugan: wifi rin ang #1.
      final hits = await retriever(semantic(query: axis(0, main: 3)).lookup).search('wifi ng opisina');
      expect(hits, isNotEmpty);
      expect(hits.first.doc.id, 1);
      expect(hits.every((h) => !h.isSure), isTrue);
    });
  });
}