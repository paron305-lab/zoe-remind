import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/embed/embedder.dart';
import 'package:zoe_remind/rag/bench/rag_bench.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';
import 'package:zoe_remind/rag/rag_models.dart';

/// Takbuhin:  flutter test test/rag/hybrid_fusion_test.dart
///
/// Z1a: HybridFusion — pinagsasama ang keyword (Retriever) at kahulugan
/// (embeddings). Walang model sa PC: ang "kahulugan" ay pekeng sims /
/// pekeng vectors. Ang totoong model ay sinusukat sa phone
/// (Developer › 13. Z1 Spike).

/// Pekeng embedder: bawat salita → isang direksyon (hash), pinagsama at
/// normalized. Para lang masubok ang daloy (score / cosine), hindi ang galing.
class _FakeEmbedder implements Embedder {
  @override
  String get modelId => 'fake';
  @override
  int get dims => 64;

  Float32List _vec(String text) {
    final v = Float32List(dims);
    for (final w in text.toLowerCase().split(RegExp(r'[^a-z0-9ñ]+'))) {
      if (w.isEmpty) continue;
      v[w.hashCode.abs() % dims] += 1;
    }
    var s = 0.0;
    for (final x in v) {
      s += x * x;
    }
    if (s > 0) {
      final n = 1 / math.sqrt(s);
      for (var i = 0; i < v.length; i++) {
        v[i] *= n;
      }
    }
    return v;
  }

  @override
  Future<Float32List> embedQuery(String text) async => _vec(text);
  @override
  Future<List<Float32List>> embedPassages(List<String> texts) async => [for (final t in texts) _vec(t)];
  @override
  Future<void> dispose() async {}
}

void main() {
  final now = DateTime(2026, 11, 30, 9, 0);

  RetrievalDoc doc(int id, String title, {String text = '', RetrievalSource source = RetrievalSource.note}) =>
      RetrievalDoc(source: source, id: id, title: title, text: text, updatedAt: now);

  /// 10 docs: id 1–10.
  final docs = [
    doc(1, 'Wifi bahay', text: 'ZoeHome / password: zoe2026'),
    doc(2, 'Gym', text: 'locker code 4521'),
    doc(3, 'Passport', text: 'nasa drawer'),
    doc(4, 'Meralco', text: 'Paid Nov 15'),
    doc(5, 'Adobo', text: 'toyo, suka, bawang'),
    doc(6, 'Dentist appointment', source: RetrievalSource.reminder),
    doc(7, 'Ayusin ang resume', source: RetrievalSource.task),
    doc(8, '', text: 'Allergic ako sa hipon', source: RetrievalSource.memory),
    doc(9, 'Bike', text: 'lock code 1234'),
    doc(10, 'Netflix', text: 'pass: nflx'),
  ];

  /// Karaniwang ~0.75 lahat; [high] = id → mas mataas na sim.
  List<SemanticHit> sims(Map<int, double> high) {
    const base = [0.75, 0.76, 0.74, 0.75, 0.77, 0.73, 0.75, 0.76, 0.74, 0.75];
    return HybridFusion.rankSims(docs, [for (var i = 0; i < docs.length; i++) high[i + 1] ?? base[i]]);
  }

  RetrievalHit kw(int id, {double coverage = 0.5, bool sure = false, double score = 1}) => RetrievalHit(
        doc: docs[id - 1],
        score: score,
        matched: 1,
        matchedInTitle: 0,
        coverage: coverage,
        confidence: sure ? RetrievalConfidence.strong : RetrievalConfidence.maybe,
      );

  group('passageOf', () {
    test('note = "Title. laman"; walang laman → title lang', () {
      expect(HybridFusion.passageOf(docs[0]), 'Wifi bahay. ZoeHome / password: zoe2026');
      expect(HybridFusion.passageOf(doc(20, 'Grocery')), 'Grocery');
    });
    test('memory = laman; reminder / task = may label', () {
      expect(HybridFusion.passageOf(docs[7]), 'Allergic ako sa hipon');
      expect(HybridFusion.passageOf(docs[5]), 'Reminder: Dentist appointment');
      expect(HybridFusion.passageOf(docs[6]), 'Task: Ayusin ang resume');
    });
  });

  group('cosine / rankSims', () {
    test('parehong normalized na vector = 1, magkaiba < 1', () async {
      final e = _FakeEmbedder();
      final a = await e.embedQuery('wifi password bahay');
      final b = await e.embedQuery('resume ayusin');
      expect(HybridFusion.cosine(a, a), closeTo(1, 1e-6));
      expect(HybridFusion.cosine(a, b), lessThan(0.9));
    });

    test('pinakamalapit muna; ang namumukod-tangi ay mataas ang z', () {
      final s = sims({1: 0.90});
      expect(s.first.doc.id, 1);
      expect(s.first.z, greaterThan(5));
      expect(s[1].z, lessThan(3));
    });

    test('score() gamit ang pekeng embedder: tamang doc sa #1', () async {
      final e = _FakeEmbedder();
      final vectors = await e.embedPassages([for (final d in docs) HybridFusion.passageOf(d)]);
      final q = await e.embedQuery('zoehome password');
      final s = HybridFusion.score(q, docs, vectors);
      expect(s.first.doc.id, 1);
    });
  });

  group('fuse — ligtas muna', () {
    test('sigurado ang keyword → hindi ginagalaw kahit iba ang kahulugan', () {
      final out = HybridFusion.fuse([kw(4, coverage: 0.9, sure: true), kw(1)], sims({5: 0.95}));
      expect(out.first.doc.id, 4);
      expect(out.first.isSure, isTrue);
      expect(out.length, 2);
    });

    test('walang keyword + namumukod-tangi ang kahulugan → "Baka ito?" lang', () {
      final out = HybridFusion.fuse(const [], sims({1: 0.90}));
      expect(out, hasLength(1));
      expect(out.first.doc.id, 1);
      expect(out.first.isSure, isFalse);
      expect(out.first.coverage, 0);
    });

    test('walang keyword + walang namumukod-tangi → walang sagot (tapat)', () {
      final out = HybridFusion.fuse(const [], sims({}));
      expect(out, isEmpty);
    });

    test('keyword "Baka" + #1 din sa kahulugan, malayo → nagiging sigurado', () {
      final out = HybridFusion.fuse([kw(1, coverage: 0.5), kw(10, coverage: 0.5)], sims({1: 0.90}));
      expect(out.first.doc.id, 1);
      expect(out.first.isSure, isTrue);
    });

    test('zStrong = ∞ → hindi kailanman nag-a-upgrade', () {
      final out = HybridFusion.fuse(
        [kw(1, coverage: 0.5), kw(10, coverage: 0.5)],
        sims({1: 0.90}),
        config: const HybridConfig(zStrong: double.infinity),
      );
      expect(out.first.doc.id, 1);
      expect(out.first.isSure, isFalse);
    });

    test('kulang ang keyword coverage → hindi nag-a-upgrade', () {
      final out = HybridFusion.fuse([kw(1, coverage: 0.25)], sims({1: 0.90}));
      expect(out.first.doc.id, 1);
      expect(out.first.isSure, isFalse);
    });

    test('magkapantay sa keyword → ang mas malapit sa kahulugan ang nauuna', () {
      final out = HybridFusion.fuse([kw(1, coverage: 0.5), kw(10, coverage: 0.5)], sims({10: 0.90}));
      expect(out.first.doc.id, 10);
    });

    test('dagdag mula sa kahulugan lang: hanggang maxSemOnly, laging "Baka"', () {
      final out = HybridFusion.fuse([kw(2, coverage: 0.3)], sims({5: 0.92, 3: 0.91, 9: 0.90}), limit: 5);
      final semOnly = out.where((h) => h.coverage == 0).toList();
      expect(semOnly.length, lessThanOrEqualTo(const HybridConfig().maxSemOnly));
      expect(out.every((h) => !h.isSure || h.coverage > 0), isTrue);
    });

    test('may binanggit na uri (reminder) → reminder lang ang galing sa kahulugan', () {
      final out = HybridFusion.fuse(
        const [],
        sims({1: 0.95, 6: 0.90}),
        kinds: {RetrievalSource.reminder},
      );
      expect(out.map((h) => h.doc.source).toSet(), {RetrievalSource.reminder});
    });

    test('kaunti ang docs (< minDocs) → keyword lang', () {
      final few = HybridFusion.rankSims(docs.take(3).toList(), const [0.9, 0.7, 0.7]);
      final out = HybridFusion.fuse([kw(2)], few);
      expect(out.map((h) => h.doc.id).toList(), [2]);
    });
  });

  group('semanticOnly', () {
    test('top na may z ≥ zMaybe; sigurado lang kapag z ≥ zStrong + agwat', () {
      final out = HybridFusion.semanticOnly(sims({1: 0.90}));
      expect(out.first.doc.id, 1);
      expect(out.first.isSure, isTrue);
      final none = HybridFusion.semanticOnly(sims({}));
      expect(none, isEmpty);
    });
  });

  group('Z1b', () {
    test('zScores = pareho ng z sa rankSims', () {
      const base = [0.75, 0.76, 0.74, 0.75, 0.77, 0.73, 0.75, 0.76, 0.74, 0.90];
      final z = HybridFusion.zScores(base);
      final ranked = HybridFusion.rankSims(docs, base);
      for (final h in ranked) {
        expect(h.z, closeTo(z[h.doc.id - 1], 1e-9));
      }
    });

    test('HybridConfig.chosen (galing sa spike): zM 3.0 · zS ∞ · w 0.3', () {
      const c = HybridConfig.chosen;
      expect(c.zMaybe, 3.0);
      expect(c.upgrades, isFalse);
      expect(c.semWeight, 0.3);
    });

    test('chosen: hindi kailanman nagiging sigurado ang galing sa keyword "Baka"', () {
      final out = HybridFusion.fuse([kw(1, coverage: 0.6), kw(10, coverage: 0.5)], sims({1: 0.95}),
          config: HybridConfig.chosen);
      expect(out.first.doc.id, 1);
      expect(out.every((h) => !h.isSure), isTrue);
    });
  });

  test('bench: walang vectors (walang model) → eksaktong pareho ng keyword', () {
    final bdocs = RagBench.retrievalDocs();
    final keyword = RagBench.run((c) => RagBench.keywordAnswer(c.question, bdocs));
    final hybrid = RagBench.run((c) => HybridFusion.fuse(RagBench.keywordAll(c.question, bdocs), const []));
    expect(hybrid.all.raw, keyword.all.raw);
  });
}