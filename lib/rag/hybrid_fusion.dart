import 'dart:math' as math;
import 'dart:typed_data';

import 'package:zoe_remind/rag/rag_models.dart';

/// Isang doc + gaano kalapit ang kahulugan nito sa tanong.
class SemanticHit {
  const SemanticHit(this.doc, this.sim, this.z);

  final RetrievalDoc doc;

  /// Cosine similarity (−1…1; sa e5 karaniwang 0.70–0.95).
  final double sim;

  /// Gaano kalayo sa karaniwan ng lahat ng docs (robust z-score). Ito ang
  /// tinitingnan, hindi ang [sim] — sa multilingual-e5 kahit walang
  /// kinalaman ay ~0.74 pa rin.
  final double z;

  @override
  String toString() => '${doc.source.name}#${doc.id} "${doc.title}" '
      'sim ${sim.toStringAsFixed(3)} · z ${z.toStringAsFixed(1)}';
}

/// Mga numero ng hybrid. Z1a: hinahanap ang pinakamaganda sa spike (grid);
/// Z1b: ang napili ang magiging default.
class HybridConfig {
  const HybridConfig({
    this.zMaybe = 3.0,
    this.zStrong = 4.5,
    this.gapStrong = 0.02,
    this.semWeight = 0.5,
    this.minKwForUpgrade = 0.4,
    this.maxSemOnly = 2,
    this.minDocs = 5,
  });

  /// z ≥ ito → pwedeng ipakita kahit walang salitang tumama ("Baka ito?").
  final double zMaybe;

  /// z ≥ ito (+ #1 sa keyword at sa kahulugan + [gapStrong]) → ang
  /// "Baka ito?" ng keyword ay pwedeng maging sigurado.
  /// [double.infinity] = hindi kailanman nag-a-upgrade.
  final double zStrong;

  /// Agwat ng sim ng #1 at #2 (kahulugan) para sa upgrade.
  final double gapStrong;

  /// 0–1: bigat ng kahulugan kapag pinagsasama sa keyword (sa mga "Baka" lang).
  final double semWeight;

  /// Hindi ina-upgrade kapag kulang sa ganitong coverage ang keyword.
  final double minKwForUpgrade;

  /// Hanggang ilan ang idinadagdag na galing sa kahulugan lang.
  final int maxSemOnly;

  /// Kulang dito ang docs → hindi maaasahan ang z → keyword lang.
  final int minDocs;

  /// Z1b — ang ginagamit sa chat. Galing sa spike sa phone ni AC (Nov 30,
  /// multilingual-e5-small): hit@1 138 → 141, hit@3 142 → 148, paraphrase
  /// 5 → 11 / 18, honest 9, sureWrong 1 (pareho ng keyword lang).
  /// zStrong = ∞: hindi kailanman ginagawang sigurado ng kahulugan ang sagot.
  static const chosen = HybridConfig(zMaybe: 3.0, zStrong: double.infinity, semWeight: 0.3);

  bool get upgrades => zStrong.isFinite;

  String get label => 'zM ${zMaybe.toStringAsFixed(1)} · '
      'zS ${upgrades ? zStrong.toStringAsFixed(1) : '∞'} · w ${semWeight.toStringAsFixed(1)}';

  @override
  String toString() => label;
}

/// Z1 — pinagsasama ang KEYWORD (R1–R6: salita, ugat, synonyms, BM25) at ang
/// KAHULUGAN (embeddings). Pure: walang database, walang model → nate-test sa
/// PC gamit ang pekeng vectors.
///
/// Mga patakaran (ligtas muna):
///   1. Keyword "sigurado" → hindi ginagalaw. Ang tamang sagot ngayon ay
///      hindi pwedeng masira ng embeddings.
///   2. Keyword "Baka ito?" → inaayos ulit ang pagkakasunod gamit ang
///      kahulugan. Nagiging sigurado lang kapag #1 sa pareho, z ≥ zStrong,
///      may agwat, at may sapat na keyword coverage.
///   3. Kahulugan lang ang nakahanap (walang salitang tumama) → "Baka ito?"
///      lang, at kapag z ≥ zMaybe (malayo sa karaniwan).
///   4. Walang tumama sa dalawa → walang sagot (tapat na "wala").
///   5. May binanggit na uri ("reminder", "task") → sa uring iyon lang ang
///      galing sa kahulugan.
class HybridFusion {
  HybridFusion._();

  /// Ang text na ini-embed para sa isang doc (pareho sa spike at sa Z1b).
  /// Note: "Title. laman" · memory: laman · reminder / task: "Reminder: title".
  static String passageOf(RetrievalDoc d) {
    final title = d.title.trim();
    final text = d.text.trim();
    switch (d.source) {
      case RetrievalSource.note:
        if (text.isEmpty || text == title) return title;
        if (title.isEmpty) return text;
        return '$title. $text';
      case RetrievalSource.memory:
        return text.isEmpty ? title : text;
      case RetrievalSource.reminder:
        return text.isEmpty ? 'Reminder: $title' : 'Reminder: $title. $text';
      case RetrievalSource.task:
        return text.isEmpty ? 'Task: $title' : 'Task: $title. $text';
    }
  }

  /// Dot product (normalized na ang mga vector → cosine).
  static double cosine(Float32List a, Float32List b) {
    final n = math.min(a.length, b.length);
    var s = 0.0;
    for (var i = 0; i < n; i++) {
      s += a[i] * b[i];
    }
    return s;
  }

  /// Lahat ng [docs] + sim sa [query], pinakamalapit muna, may z.
  /// [vectors] = kapareho ng order ng [docs].
  static List<SemanticHit> score(Float32List query, List<RetrievalDoc> docs, List<Float32List> vectors) {
    final sims = [for (var i = 0; i < docs.length; i++) cosine(query, vectors[i])];
    return rankSims(docs, sims);
  }

  /// Z1b: z ng bawat sim (median + MAD ng LAHAT) — para sa SemanticSearch,
  /// na kumukuha lang ng doc ng pinakamalalapit.
  static List<double> zScores(List<double> sims) {
    final stats = _Stats.of(sims);
    return [for (final s in sims) stats.z(s)];
  }

  /// Pareho ng [score] pero galing na sa sims (tests / spike).
  static List<SemanticHit> rankSims(List<RetrievalDoc> docs, List<double> sims) {
    if (docs.isEmpty) return const [];
    final z = zScores(sims);
    final hits = [for (var i = 0; i < docs.length; i++) SemanticHit(docs[i], sims[i], z[i])];
    hits.sort((a, b) {
      final c = b.sim.compareTo(a.sim);
      return c != 0 ? c : a.doc.id.compareTo(b.doc.id);
    });
    return hits;
  }

  /// Kahulugan lang (para sa spike, pangkumpara): top [limit] na may z ≥
  /// zMaybe; sigurado kapag z ≥ zStrong at may agwat.
  static List<RetrievalHit> semanticOnly(
    List<SemanticHit> sem, {
    HybridConfig config = const HybridConfig(),
    Set<RetrievalSource>? kinds,
    int limit = 3,
  }) {
    final list = _inKinds(sem, kinds);
    if (sem.length < config.minDocs) return const [];
    final kept = list.where((h) => h.z >= config.zMaybe).take(limit).toList();
    if (kept.isEmpty) return const [];
    final gap = list.length >= 2 ? list[0].sim - list[1].sim : 1.0;
    return [
      for (var i = 0; i < kept.length; i++)
        _semHit(
          kept[i],
          sure: i == 0 && config.upgrades && kept[0].z >= config.zStrong && gap >= config.gapStrong,
        ),
    ];
  }

  /// Hybrid: keyword ([keyword], buong listahan ng Retriever, pinakamataas
  /// muna) + kahulugan ([sem], galing sa [score]). [kinds] = SearchScope.kinds
  /// (null = lahat).
  static List<RetrievalHit> fuse(
    List<RetrievalHit> keyword,
    List<SemanticHit> sem, {
    HybridConfig config = const HybridConfig(),
    Set<RetrievalSource>? kinds,
    int limit = 3,
  }) {
    // 1. Sigurado na ang keyword → ganoon pa rin.
    if (keyword.isNotEmpty && keyword.first.isSure) return keyword.take(limit).toList();
    // Kulang ang docs → hindi maaasahan ang z.
    if (sem.length < config.minDocs) return keyword.take(limit).toList();

    final semList = _inKinds(sem, kinds);
    final semByKey = <String, (int, SemanticHit)>{
      for (var i = 0; i < semList.length; i++) _key(semList[i].doc): (i, semList[i]),
    };
    final kwKeys = {for (final h in keyword) _key(h.doc)};

    // 2. Mga kandidato: lahat ng "Baka" ng keyword + hanggang [maxSemOnly]
    //    na galing sa kahulugan lang (z ≥ zMaybe).
    final candidates = <_Candidate>[
      for (var i = 0; i < keyword.length; i++)
        _Candidate(keyword[i].doc, kw: keyword[i], kwRank: i, sem: semByKey[_key(keyword[i].doc)]?.$2),
    ];
    var added = 0;
    for (final s in semList) {
      if (added >= config.maxSemOnly) break;
      if (s.z < config.zMaybe) break; // naka-sort ayon sa sim → wala nang susunod
      if (kwKeys.contains(_key(s.doc))) continue;
      candidates.add(_Candidate(s.doc, sem: s, kwRank: 1 << 20));
      added++;
    }
    if (candidates.isEmpty) return const [];

    // 3. Pinagsamang score.
    const zFloor = 1.0;
    final zTop = math.max(config.zMaybe + 0.5, config.upgrades ? config.zStrong : config.zMaybe + 2);
    for (final c in candidates) {
      final kwPart = c.kw?.coverage ?? 0.0;
      final z = c.sem?.z ?? 0.0;
      final semPart = ((z - zFloor) / (zTop - zFloor)).clamp(0.0, 1.0).toDouble();
      c.combined = (1 - config.semWeight) * kwPart + config.semWeight * semPart;
    }
    candidates.sort((a, b) {
      final c = b.combined.compareTo(a.combined);
      return c != 0 ? c : a.kwRank.compareTo(b.kwRank);
    });

    // 4. Kumpiyansa: lahat "Baka", maliban kung pumasa sa upgrade ang #1.
    final top = candidates.first;
    var sureTop = false;
    if (config.upgrades && top.kw != null && top.sem != null) {
      final semRank = semByKey[_key(top.doc)]?.$1 ?? 99;
      final gap = semList.length >= 2 ? semList[0].sim - semList[1].sim : 1.0;
      sureTop = semRank == 0 &&
          top.sem!.z >= config.zStrong &&
          gap >= config.gapStrong &&
          top.kw!.coverage >= config.minKwForUpgrade;
    }

    final out = <RetrievalHit>[];
    for (var i = 0; i < candidates.length && out.length < limit; i++) {
      final c = candidates[i];
      final conf = (i == 0 && sureTop) ? RetrievalConfidence.strong : RetrievalConfidence.maybe;
      final kw = c.kw;
      out.add(kw != null
          ? RetrievalHit(
              doc: kw.doc,
              score: kw.score,
              matched: kw.matched,
              matchedInTitle: kw.matchedInTitle,
              coverage: kw.coverage,
              confidence: conf,
            )
          : _semHit(c.sem!, sure: false));
    }
    return out;
  }

  static List<SemanticHit> _inKinds(List<SemanticHit> sem, Set<RetrievalSource>? kinds) {
    if (kinds == null) return sem;
    final sub = [for (final s in sem) if (kinds.contains(s.doc.source)) s];
    return sub.isEmpty ? sem : sub;
  }

  static RetrievalHit _semHit(SemanticHit s, {required bool sure}) => RetrievalHit(
        doc: s.doc,
        score: s.sim,
        matched: 0,
        matchedInTitle: 0,
        coverage: 0,
        confidence: sure ? RetrievalConfidence.strong : RetrievalConfidence.maybe,
      );

  static String _key(RetrievalDoc d) => '${d.source.name}#${d.id}';
}

class _Candidate {
  _Candidate(this.doc, {this.kw, this.sem, required this.kwRank});
  final RetrievalDoc doc;
  final RetrievalHit? kw;
  final SemanticHit? sem;
  final int kwRank;
  double combined = 0;
}

/// Median + MAD (robust): hindi nadadala ng iisang napakalapit na doc.
class _Stats {
  _Stats(this.median, this.spread);

  final double median;
  final double spread;

  /// Pinakamaliit na spread — para hindi sumabog ang z kapag halos pareho
  /// ang lahat ng sim (o kaunti ang docs).
  static const minSpread = 0.01;

  factory _Stats.of(List<double> sims) {
    if (sims.isEmpty) return _Stats(0, minSpread);
    final sorted = [...sims]..sort();
    final med = _median(sorted);
    final dev = [for (final s in sorted) (s - med).abs()]..sort();
    final mad = _median(dev) * 1.4826;
    return _Stats(med, math.max(mad, minSpread));
  }

  double z(double s) => (s - median) / spread;

  static double _median(List<double> sorted) {
    final n = sorted.length;
    if (n == 0) return 0;
    return n.isOdd ? sorted[n ~/ 2] : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
  }
}