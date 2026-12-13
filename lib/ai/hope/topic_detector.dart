import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';

/// Isang phrase ng user mula sa `phrases` ng zoe_hope.db.
class PhraseHit {
  const PhraseHit(this.id, this.topic, this.text);
  final int id;
  final String topic;
  final String text;
}

/// FTS4 sa phrase bank (sa app: [HopeRepo]; sa tests: kahit anong pekeng source).
abstract class PhraseSource {
  /// Mga phrase na may kahit isa sa [tokens] (FTS4 MATCH "a" OR "b"…).
  Future<List<PhraseHit>> match(List<String> tokens);
}

/// e5 (kahulugan): pinakamataas na cosine bawat topic. null = walang e5
/// ngayon (Lite na walang model, hindi pa handa ang vectors, timeout).
abstract class PhraseNeighbors {
  Future<Map<String, double>?> nearest(String text);
}

/// Aling layer ang nagpasya.
enum TopicLayer { keyword, fts, e5, unsure }

/// Resulta ng [TopicDetector.detect].
class TopicResult {
  const TopicResult({
    required this.topic,
    required this.layer,
    this.keyword = const {},
    this.fts = const {},
    this.e5,
    this.hits = const {},
    this.candidates = const [],
  });

  /// Ang topic (hal. 'overwhelmed'), o null kapag hindi sigurado / wala.
  final String? topic;
  final TopicLayer layer;

  /// Iskor ng keywords (TopicRules.score).
  final Map<String, int> keyword;

  /// Pinakamataas na Dice ng FTS phrase bawat topic (0–1).
  final Map<String, double> fts;

  /// Pinakamataas na cosine ng e5 bawat topic. null = hindi ginamit.
  final Map<String, double>? e5;

  /// Mga tumamang keyword (debug / Developer card).
  final Map<String, List<String>> hits;

  /// Kapag hindi sigurado: hanggang 2 topic na may pahiwatig (para sa tanong
  /// na "Tungkol ba 'to sa … o sa …?"). Walang laman = walang pahiwatig.
  final List<String> candidates;

  bool get sure => topic != null;

  @override
  String toString() => 'TopicResult(${topic ?? '-'}, ${layer.name}, kw $keyword, '
      'fts ${_fmt(fts)}, e5 ${e5 == null ? '-' : _fmt(e5!)}, cand $candidates)';

  static String _fmt(Map<String, double> m) =>
      '{${m.entries.map((e) => '${e.key} ${e.value.toStringAsFixed(2)}').join(', ')}}';
}

/// ZoeHope H2a + H4b — ano ang topic ng mensahe (14 topics: Wave 1 overwhelmed,
/// procrastination, work_tired, self_doubt, comeback + Wave 2 focus_study,
/// sleep_habits, decision, motivation_low, big_day_tomorrow, comparison, lonely,
/// boss_coworker, small_win).
///
/// Mga layer, titigil sa unang sigurado:
///   1. keywords ([TopicRules], may tie-break ng magkalapit na topic) — pure, mabilis
///   2. FTS4 sa phrase bank (2,280 phrases) + keywords bilang pahiwatig
///   3. e5: pinakamalapit na phrase (kapag may e5 ang phone)
///   4. hindi sigurado → topic null + [TopicResult.candidates]
///
/// H4b: tungkol sa ibang tao lang ("may exam bukas yung kapatid ko") → laging
/// hindi sigurado (may kandidato pa rin); hindi rin nagsisimula ang HopeFlow.
///
/// Bench (PC, walang e5), H4b: dev 842/843 · hold1 141/142 · hold2 (tapat)
/// 114/140 (Wave 2: 86/91), 0 mali-sigurado. Ang e5 ang inaasahang magpapaakyat
/// ng held-out → sinusukat sa phone (Developer › 20).
///
/// Laging nauuna ang CrisisGuard / HarmGuard bago ito (sa chat, H2b).
class TopicDetector {
  TopicDetector({this.phrases, this.neighbors});

  final PhraseSource? phrases;
  final PhraseNeighbors? neighbors;

  // ── Mga hangganan (Developer › 20 ang sumusukat; huwag basta palitan) ──

  /// Keywords: sigurado kapag ≥ ito at lamang ng ≥ [keywordMargin].
  static const keywordSure = 3;
  static const keywordMargin = 2;

  /// FTS (+ keywords ÷ 4): sigurado kapag ≥ ito at lamang ng ≥ [ftsMargin].
  static const ftsSure = 0.8;
  static const ftsMargin = 0.25;

  /// e5: sigurado kapag cosine ≥ [e5Sure] at lamang ng ≥ [e5Margin].
  /// Hindi const — binabago ng threshold sweep sa Developer › 20.
  static double e5Sure = 0.88;
  static double e5Margin = 0.015;

  /// e5 na tugma sa pinakamataas na keyword/FTS: mas mababang hangganan.
  static double e5Agree = 0.85;

  /// Pinakamababang cosine para maging kandidato sa tanong.
  static double e5Hint = 0.82;

  /// Para sa mabilis na pagkukumpara ng phrase (id → mga salita).
  final _phraseTokens = <int, Set<String>>{};

  Future<TopicResult> detect(String text, {bool useE5 = true}) async {
    final t = TopicRules.normalize(text);
    final hits = <String, List<String>>{};
    final kw = TopicRules.score(t, hits: hits);
    // H4b: tungkol sa ibang tao lang → hindi kailanman sigurado.
    final other = TopicRules.aboutOther(t);

    // 1. Keywords
    final kwRank = _rank(kw.map((k, v) => MapEntry(k, v.toDouble())));
    final k1 = kwRank.isEmpty ? 0.0 : kwRank[0].value;
    final k2 = kwRank.length > 1 ? kwRank[1].value : 0.0;
    if (!other && k1 >= keywordSure && k1 - k2 >= keywordMargin) {
      return TopicResult(topic: kwRank[0].key, layer: TopicLayer.keyword, keyword: kw, hits: hits);
    }

    // 2. FTS4 (+ keywords bilang pahiwatig)
    final fts = await _fts(t);
    final comb = <String, double>{
      for (final k in {...kw.keys, ...fts.keys}) k: (kw[k] ?? 0) / 4 + (fts[k] ?? 0),
    };
    final cRank = _rank(comb);
    if (cRank.isNotEmpty) {
      final c1 = cRank[0].value;
      final c2 = cRank.length > 1 ? cRank[1].value : 0.0;
      if (!other && c1 >= ftsSure && c1 - c2 >= ftsMargin) {
        return TopicResult(topic: cRank[0].key, layer: TopicLayer.fts, keyword: kw, fts: fts, hits: hits);
      }
    }

    // 3. e5
    Map<String, double>? e5;
    final n = neighbors;
    if (useE5 && n != null) {
      try {
        e5 = await n.nearest(text);
      } catch (e) {
        debugPrint('TopicDetector e5 → wala: $e');
        e5 = null;
      }
    }
    if (e5 != null && !other) {
      final best = pickE5(e5, cRank.isEmpty ? null : cRank[0].key);
      if (best != null) {
        return TopicResult(
            topic: best, layer: TopicLayer.e5, keyword: kw, fts: fts, e5: e5, hits: hits);
      }
    }

    // 4. Hindi sigurado → mga kandidato (may pahiwatig lang)
    final cand = <String>[];
    void add(String k) {
      if (cand.length < 2 && !cand.contains(k)) cand.add(k);
    }

    if (e5 != null) {
      for (final e in _rank(e5)) {
        if (e.value >= e5Hint) add(e.key);
      }
    }
    for (final e in cRank) {
      if (e.value > 0) add(e.key);
    }
    return TopicResult(
      topic: null,
      layer: TopicLayer.unsure,
      keyword: kw,
      fts: fts,
      e5: e5,
      hits: hits,
      candidates: cand,
    );
  }

  /// Desisyon ng e5 layer. [hint] = pinakamataas na topic ng keywords + FTS
  /// (null = wala). Hiwalay para magamit ng threshold sweep sa bench.
  static String? pickE5(Map<String, double> e5, String? hint,
      {double? sure, double? margin, double? agree}) {
    if (e5.isEmpty) return null;
    final eRank = _rank(e5);
    if (eRank.isEmpty) return null;
    final e1 = eRank[0].value;
    final e2 = eRank.length > 1 ? eRank[1].value : 0.0;
    final best = eRank[0].key;
    if (e1 >= (sure ?? e5Sure) && e1 - e2 >= (margin ?? e5Margin)) return best;
    if (hint == best && e1 >= (agree ?? e5Agree)) return best;
    return null;
  }

  /// Pinakamataas na topic ng keywords (÷ 4) + FTS — ang "hint" ng [pickE5].
  static String? combinedTop(Map<String, int> keyword, Map<String, double> fts) {
    final comb = <String, double>{
      for (final k in {...keyword.keys, ...fts.keys}) k: (keyword[k] ?? 0) / 4 + (fts[k] ?? 0),
    };
    final r = _rank(comb);
    return r.isEmpty ? null : r[0].key;
  }

  /// FTS: bawat topic → pinakamataas na Dice (≥ 2 parehong salita lang).
  Future<Map<String, double>> _fts(String normalized) async {
    final src = phrases;
    if (src == null) return const {};
    final toks = TopicRules.tokens(normalized).toSet();
    if (toks.isEmpty) return const {};
    List<PhraseHit> found;
    try {
      found = await src.match(toks.toList()..sort());
    } catch (e) {
      debugPrint('TopicDetector FTS → wala: $e');
      return const {};
    }
    final best = <String, double>{};
    for (final p in found) {
      final pt = _phraseTokens.putIfAbsent(
          p.id, () => TopicRules.tokens(TopicRules.normalize(p.text)).toSet());
      if (pt.isEmpty) continue;
      final inter = pt.intersection(toks).length;
      if (inter < 2) continue;
      final dice = 2 * inter / (toks.length + pt.length);
      if (dice > (best[p.topic] ?? 0)) best[p.topic] = dice;
    }
    return best;
  }

  /// Pinakamataas muna; kapag pantay, ayon sa pagkakasunod ng TopicRules.topics.
  static List<MapEntry<String, double>> _rank(Map<String, double> m) {
    final list = m.entries.where((e) => e.value > 0).toList();
    list.sort((a, b) {
      final c = b.value.compareTo(a.value);
      if (c != 0) return c;
      return _order(a.key).compareTo(_order(b.key));
    });
    return list;
  }

  static int _order(String topic) {
    final i = TopicRules.topics.indexOf(topic);
    return i < 0 ? 99 : i;
  }
}