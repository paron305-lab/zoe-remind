import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/bank_example.dart';
import 'package:zoe_remind/database/repositories/example_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';

/// Z3 — Natututong magsalita si Zoe (example bank). Plus 2B lang.
///
/// Mga sagot ni Qwen na nagustuhan ng user → sine-save. Sa susunod na
/// feeling / unknown na mensahe, ang 2 pinakakahawig ang inilalagay sa prompt
/// bilang halimbawa → unti-unting tumutugma ang pananalita ni Zoe sa gusto
/// ng user (haba, Taglish, emoji). Estilo lang ang natututunan — ang Sandbox
/// pa rin ang huling salita sa bawat sagot.
///
///   👍                         → [like]     (+1.0)
///   "salamat" / "haha" / ❤️    → [implicit] (+0.3, isang beses bawat sagot)
///   👎                         → [dislike]  (−1.0; ≤ 0 → bura)
///   "hindi yan" / "mali"       → [forget]   (bura agad)
///
/// Pagpili ([pick] → [choose]):
///   mensahe → e5 vector → cosine sa seeds + naka-save → ≥ [minSim]
///   → top [poolSize] → MMR (iba-iba, hindi halos pareho) → [maxExamples]
///   → ayos: hindi gaanong kahawig muna, PINAKAKAHAWIG SA HULI (recency).
///
/// Mga bantay:
///   • OFF ang long-term memory → walang save; seeds lang ang halimbawa.
///   • Crisis / HarmGuard / pera / health / legal / mahabang numero → hindi
///     nase-save ([canLearn]).
///   • Ang 👎 ay HINDI inilalagay sa prompt (mahirap sa 2B ang "huwag ganito").
///   • Sa phone lang; kasama sa "Burahin lahat" (example_bank table).
///   • Hindi nagta-throw.
class ExampleBank {
  ExampleBank({
    ExampleRepository? repo,
    Future<Float32List?> Function(String text)? embed,
    String Function()? model,
    Future<bool> Function()? memoryOn,
    List<BankExample>? seeds,
  })  : _repo = repo ?? ExampleRepository(),
        _embed = embed ?? _e5,
        _model = model ?? (() => EmbedService.instance.spec.id),
        _memoryOn = memoryOn ?? SettingsRepository().isLongTermMemoryOn,
        _seedList = seeds ?? ExampleSeeds.all;

  static final instance = ExampleBank();

  // ───────────────────────── Settings ─────────────────────────

  /// Ilang halimbawa sa prompt. Bawat isa ≈ 40–80 tokens na binabasa ni Qwen
  /// bago sumagot → ayusin ayon sa Developer › 14 (may / walang halimbawa).
  /// Z4c-fix (Dec 2): 2 → 1. Sa › 14, nag-timeout (8 s) na may 2, at ang
  /// pangalawa ay madalas hindi bagay (hal. "uniform" para sa "ang saya ko").
  /// Ang 1 = ang pinakakahawig lang.
  static const maxExamples = 1;

  /// Pinakamababang cosine (e5) para maging halimbawa. Ang e5 ay mataas
  /// kahit hindi magkaugnay (~0.75), kaya 0.80. Tingnan sa Developer › 16.
  static const minSim = 0.80;

  /// Ilan ang kandidato bago ang MMR.
  static const poolSize = 8;

  /// MMR: 1.0 = puro kahawig, 0.0 = puro iba-iba.
  static const lambda = 0.7;

  /// Halos pareho na (cosine) → hindi na isasama ang pangalawa.
  static const duplicateSim = 0.97;

  /// Gaano katagal hihintayin ang vector ng mensahe.
  static const embedTimeout = Duration(milliseconds: 1200);

  static const likeScore = 1.0;
  static const implicitScore = 0.3;
  static const seedScore = 0.5;

  /// Ilang 👍 bago magkaroon ng style line.
  static const minLikesForStyle = 3;

  /// Pinakamahabang itatabi (letra).
  static const maxUser = 300;
  static const maxReply = 280;
  static const maxFacts = 600;

  final ExampleRepository _repo;
  final Future<Float32List?> Function(String text) _embed;
  final String Function() _model;
  final Future<bool> Function() _memoryOn;
  final List<BankExample> _seedList;

  /// Seeds na may vector na (ginagawa sa [warmUp] / unti-unti sa [pick]).
  final Map<int, BankExample> _seedVecs = {};
  String? _seedModel;

  String? _style;
  String? _styleAt;

  /// Huling pagpili (para sa Developer › 16 / 14).
  static PickResult lastPick = const PickResult([], 'wala pa');

  // ───────────────────────── Pagpili ─────────────────────────

  /// Mga halimbawa para sa [message], nakaayos na para sa prompt
  /// (pinakakahawig sa huli). Walang tugma / walang e5 → [].
  Future<List<BankExample>> pick(String message, {required ZoeLanguage language}) async {
    final r = await explain(message, language: language);
    return [for (final s in r.picked) s.example];
  }

  /// Gaya ng [pick] pero kasama ang cosine at dahilan (Developer › 16).
  Future<PickResult> explain(String message, {required ZoeLanguage language}) async {
    try {
      final q = await _embed(message).timeout(embedTimeout, onTimeout: () => null);
      if (q == null) return lastPick = const PickResult([], 'walang e5 — static na halimbawa');
      final model = _model();
      final candidates = <BankExample>[
        ...await _seedsWithVec(model, budget: 4),
        if (await _memoryOn()) ...await _savedWithVec(model, budget: 4),
      ];
      final picked = choose(q, candidates, langOf(language));
      return lastPick = PickResult(
        picked,
        picked.isEmpty ? 'walang ≥ $minSim (${candidates.length} kandidato)' : '${candidates.length} kandidato',
      );
    } catch (e) {
      debugPrint('[ExampleBank] pick failed: $e');
      return lastPick = PickResult(const [], 'error: $e');
    }
  }

  /// PURE: pumili mula sa [candidates] (may vector) para sa [q].
  /// Parehong wika muna; kulang → kahit anong wika. Seeds: walang boost;
  /// naka-save: +0.01 bawat score (hanggang 3) para manalo ang gusto ng user
  /// kapag halos pareho ang lapit.
  static List<ScoredExample> choose(
    Float32List q,
    List<BankExample> candidates,
    String lang, {
    int k = maxExamples,
    double threshold = minSim,
  }) {
    if (k <= 0) return const [];
    final scored = <ScoredExample>[];
    for (final c in candidates) {
      final v = c.vec;
      if (v == null || v.length != q.length) continue;
      final sim = HybridFusion.cosine(q, v);
      if (sim < threshold) continue;
      final boost = c.isSeed ? 0.0 : 0.01 * min3(c.score);
      scored.add(ScoredExample(c, sim, sim + boost));
    }
    if (scored.isEmpty) return const [];
    scored.sort((a, b) => b.rank.compareTo(a.rank));

    final same = [for (final s in scored) if (s.example.lang == lang) s];
    final pool = same.length >= k ? same : [...same, for (final s in scored) if (s.example.lang != lang) s];
    final top = pool.take(poolSize).toList();

    final chosen = mmr(
      [for (final s in top) s.rank],
      (i, j) => HybridFusion.cosine(top[i].example.vec!, top[j].example.vec!),
      k,
    );
    final out = [for (final i in chosen) top[i]];
    // Pinakakahawig sa HULI (pinakamalapit sa mensahe ng user sa prompt).
    out.sort((a, b) => a.rank.compareTo(b.rank));
    return out;
  }

  static double min3(double score) => score.clamp(0, 3).toDouble();

  /// PURE: Maximal Marginal Relevance. [relevance] = lapit sa mensahe (mataas
  /// muna); [pair] = cosine ng dalawang kandidato. Ibinabalik ang index ng
  /// napili, sa pagkakasunod ng pagpili. Halos pareho (≥ [duplicateSim]) sa
  /// napili na → laktaw.
  static List<int> mmr(
    List<double> relevance,
    double Function(int i, int j) pair,
    int k, {
    double lambda = ExampleBank.lambda,
  }) {
    final n = relevance.length;
    if (n == 0 || k <= 0) return const [];
    final picked = <int>[];
    final left = List<int>.generate(n, (i) => i);
    while (picked.length < k && left.isNotEmpty) {
      int? best;
      var bestScore = double.negativeInfinity;
      final skip = <int>[];
      for (final i in left) {
        var maxSim = 0.0;
        for (final j in picked) {
          maxSim = max(maxSim, pair(i, j));
        }
        if (picked.isNotEmpty && maxSim >= duplicateSim) {
          skip.add(i);
          continue;
        }
        final score = lambda * relevance[i] - (1 - lambda) * maxSim;
        if (score > bestScore) {
          bestScore = score;
          best = i;
        }
      }
      left.removeWhere(skip.contains);
      if (best == null) break;
      picked.add(best);
      left.remove(best);
    }
    return picked;
  }

  /// Ihanda ang vector ng seeds (pagbukas ng chat, Plus). Hindi nagta-throw.
  Future<void> warmUp() async {
    try {
      await _seedsWithVec(_model(), budget: _seedList.length);
    } catch (e) {
      debugPrint('[ExampleBank] warm-up failed: $e');
    }
  }

  Future<List<BankExample>> _seedsWithVec(String model, {required int budget}) async {
    if (_seedModel != model) {
      _seedVecs.clear();
      _seedModel = model;
    }
    var left = budget;
    for (var i = 0; i < _seedList.length && left > 0; i++) {
      if (_seedVecs.containsKey(i)) continue;
      final v = await _embed(_seedList[i].userText);
      left--;
      if (v == null) break;
      _seedVecs[i] = _seedList[i].copyWith(vec: v, model: model);
    }
    return _seedVecs.values.toList();
  }

  /// Naka-save na may vector ng kasalukuyang model. Wala pa / ibang model →
  /// gagawin (hanggang [budget] bawat tawag).
  Future<List<BankExample>> _savedWithVec(String model, {required int budget}) async {
    final out = <BankExample>[];
    var left = budget;
    for (final e in await _repo.all()) {
      if (e.vec != null && e.model == model) {
        out.add(e);
        continue;
      }
      if (left <= 0 || e.id == null) continue;
      left--;
      final v = await _embed(e.userText);
      if (v == null) continue;
      await _repo.setVector(e.id!, v, model);
      out.add(e.copyWith(vec: v, model: model));
    }
    return out;
  }

  // ───────────────────────── Feedback ─────────────────────────

  /// 👍 sa sagot ni Qwen. Parehong sagot na naka-save → +1 lang.
  Future<RateResult> like({
    required String userText,
    required String reply,
    String facts = '',
    String lang = 'taglish',
  }) =>
      _add(userText, reply, facts, lang, likeScore, BankSource.like);

  /// "salamat" / "haha" / ❤️ pagkatapos ng sagot (mahina).
  Future<RateResult> implicit({
    required String userText,
    required String reply,
    String facts = '',
    String lang = 'taglish',
  }) =>
      _add(userText, reply, facts, lang, implicitScore, BankSource.implicit);

  /// 👎: −1 sa naka-save (≤ 0 → bura). Hindi naka-save → walang gagawin
  /// (hindi tinatabi ang ayaw).
  Future<RateResult> dislike(String reply) async {
    try {
      final e = await _repo.byReply(reply);
      if (e == null || e.id == null) return RateResult.removed;
      final score = e.score - likeScore;
      if (score <= 0.0001) {
        await _repo.delete(e.id!);
      } else {
        await _repo.setScore(e.id!, score);
      }
      return RateResult.removed;
    } catch (e) {
      debugPrint('[ExampleBank] dislike failed: $e');
      return RateResult.failed;
    }
  }

  /// Pagkorek ("hindi yan", "mali") / report → bura agad.
  Future<void> forget(String reply) async {
    try {
      final e = await _repo.byReply(reply);
      if (e?.id != null) await _repo.delete(e!.id!);
    } catch (e) {
      debugPrint('[ExampleBank] forget failed: $e');
    }
  }

  /// Bawiin ang 👍 (pinindot ulit).
  Future<void> unlike(String reply) => dislike(reply);

  Future<RateResult> _add(
    String userText,
    String reply,
    String facts,
    String lang,
    double delta,
    BankSource source,
  ) async {
    try {
      if (!await _memoryOn()) return RateResult.off;
      if (!canLearn(userText, reply)) return RateResult.skipped;
      final existing = await _repo.byReply(reply);
      if (existing?.id != null) {
        final e = existing!;
        // 👍 sa dating "salamat" lang → nagiging like.
        final newSource = source == BankSource.like ? BankSource.like : null;
        await _repo.setScore(e.id!, e.score + delta, source: newSource);
        return RateResult.saved;
      }
      final vec = await _embed(userText).timeout(embedTimeout, onTimeout: () => null);
      await _repo.insert(BankExample(
        userText: _cut(userText.trim(), maxUser),
        reply: _cut(reply.trim(), maxReply),
        facts: _cut(facts.trim(), maxFacts),
        lang: lang,
        source: source,
        score: delta,
        vec: vec,
        model: vec == null ? null : _model(),
      ));
      return RateResult.saved;
    } catch (e) {
      debugPrint('[ExampleBank] save failed: $e');
      return RateResult.failed;
    }
  }

  static String _cut(String s, int n) => s.length <= n ? s : s.substring(0, n);

  // ───────────────────────── Bantay ─────────────────────────

  static final _sensitive = RegExp(
    r'(₱|\b(php|piso|pesos?|pera|money|utang|loan|bayad|sweldo|salary|'
    r'gamot|medicine|meds|doctor|doktor|dosis|dose|ospital|hospital|'
    r'abogado|lawyer|kaso|demanda|pulis|police|hotline)\b)',
    caseSensitive: false,
  );

  /// Pwede bang gawing halimbawa ang [reply] sa [userText]?
  /// Hindi: walang laman / sobrang haba · crisis · HarmGuard (mensahe o
  /// sagot) · pera / health / legal · numerong ≥ 3 digit (telepono, account).
  static bool canLearn(String userText, String reply) {
    final u = userText.trim();
    final r = reply.trim();
    if (u.isEmpty || r.isEmpty || r.length > maxReply) return false;
    if (CrisisGuard.matches(u) || CrisisGuard.matches(r)) return false;
    if (HarmGuard.check(u) != null || HarmGuard.check(r) != null) return false;
    if (_sensitive.hasMatch(r)) return false;
    if (RegExp(r'\d{3,}').hasMatch(r)) return false;
    return true;
  }

  static final _negative = RegExp(
    r"\b(hindi (yan|ganun|ganon|ganyan|naman)|di (yan|ganun)|mali|wrong|huh|ano daw|"
    r"weird|di ko gets|hindi ko gets|that'?s not|not what i|ayoko nyan|ayoko niyan|"
    r"ewan|cringe|corny|bad reply)\b",
    caseSensitive: false,
  );

  static final _positive = RegExp(
    r'(\b(salamat|thank you|thanks|thank u|thx|ty|(ha){2,}h?|(he){2,}h?|(hi){2,}h?|lol|oo nga|'
    r'true|totoo|galing|nice|love it|love you|ang sweet|sweet|aww+|naks|'
    r'nakakatuwa|nakakagaan)\b|❤️|💜|🥰|😊|🤗|🫶|☺️|😄|😆)',
    caseSensitive: false,
  );

  /// Sagot ng user pagkatapos ng sagot ni Zoe: +1 (nagustuhan), −1 (mali /
  /// hindi nagustuhan), 0 (hindi malinaw). Maikli lang (≤ 6 salita) at walang
  /// tanong — ang "salamat, pero paano…" ay bagong usapan, hindi feedback.
  static int ackOf(String text) {
    final t = text.trim().toLowerCase();
    if (t.isEmpty || t.contains('?')) return 0;
    if (t.split(RegExp(r'\s+')).length > 6) return 0;
    if (_negative.hasMatch(t)) return -1;
    if (_positive.hasMatch(t)) return 1;
    return 0;
  }

  // ───────────────────────── Style line ─────────────────────────

  /// Isang linya para sa system prompt mula sa mga 👍 (code, hindi Qwen).
  /// null = kulang pa sa [minLikesForStyle] o OFF ang memory.
  /// Naka-cache hanggang may magbago sa bank o sa memory ON/OFF (para pareho
  /// ang prefix ng prompt).
  Future<String?> styleLine() async {
    try {
      final on = await _memoryOn();
      final at = '${ExampleRepository.changes.value}|$on';
      if (at == _styleAt) return _style;
      final likes = on
          ? [for (final e in await _repo.all()) if (e.source == BankSource.like) e.reply]
          : const <String>[];
      _style = styleOf(likes.take(20).toList());
      _styleAt = at;
      return _style;
    } catch (e) {
      debugPrint('[ExampleBank] style failed: $e');
      return null;
    }
  }

  static final _emoji = RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true);

  /// PURE: "Style the user likes: very short (about 8 words), one emoji."
  static String? styleOf(List<String> replies) {
    if (replies.length < minLikesForStyle) return null;
    final words = [for (final r in replies) r.trim().split(RegExp(r'\s+')).length];
    final avg = (words.reduce((a, b) => a + b) / words.length).round();
    final emoji = replies.where(_emoji.hasMatch).length / replies.length;
    final po = replies.where((r) => RegExp(r'\b(po|opo)\b', caseSensitive: false).hasMatch(r)).length /
        replies.length;
    final length = avg <= 10
        ? 'very short (about $avg words)'
        : avg <= 20
            ? 'short (about $avg words)'
            : 'a bit longer (about $avg words)';
    final parts = [
      length,
      emoji >= 0.5 ? 'one emoji' : 'no emoji',
      if (po >= 0.5) 'says "po"',
    ];
    return 'Style the user likes: ${parts.join(', ')}.';
  }

  // ───────────────────────── Tulong ─────────────────────────

  /// 'en' / 'tl' / 'taglish' — pareho ng AiReply.lang.
  static String langOf(ZoeLanguage language) => switch (language) {
        ZoeLanguage.english => 'en',
        ZoeLanguage.tagalog => 'tl',
        ZoeLanguage.both => 'taglish',
      };

  static Future<Float32List?> _e5(String text) =>
      EmbedService.instance.queryVector(text, timeout: embedTimeout);
}

/// Isang napiling halimbawa + cosine.
class ScoredExample {
  const ScoredExample(this.example, this.sim, this.rank);
  final BankExample example;

  /// Cosine sa mensahe.
  final double sim;

  /// [sim] + maliit na boost ng score (naka-save lang).
  final double rank;

  @override
  String toString() => '${sim.toStringAsFixed(3)} $example';
}

/// Resulta ng [ExampleBank.explain].
class PickResult {
  const PickResult(this.picked, this.note);
  final List<ScoredExample> picked;
  final String note;

  @override
  String toString() => picked.isEmpty ? note : '${picked.length} halimbawa · $note';
}

/// Resulta ng 👍 / 👎 / "salamat".
enum RateResult {
  /// Naka-save / nadagdagan ang score.
  saved,

  /// Inalis / ibinaba.
  removed,

  /// OFF ang long-term memory — walang na-save.
  off,

  /// Hindi pwedeng halimbawa (crisis, pera, health…).
  skipped,

  /// Pumalya (database).
  failed,
}

/// Z3 seeds: sariling linya ni Zoe (hindi galing sa user) para may halimbawa
/// sa unang araw. Pekeng FACTS lang (walang totoong data). Bawat sagot ay
/// gumagamit LANG ng facts nito — para ito ang matutunan ni Qwen.
class ExampleSeeds {
  ExampleSeeds._();

  static BankExample _s(String lang, String facts, String user, String reply) => BankExample(
        userText: user,
        reply: reply,
        facts: facts,
        lang: lang,
        source: BankSource.seed,
        score: ExampleBank.seedScore,
      );

  static final all = <BankExample>[
    // ── Taglish ──
    _s('taglish', '[mood] user: tired 1 · zoe: gentle\n[s1] task · Labhan ang uniform · today',
        'ang dami kong gagawin today', 'Isa-isa lang tayo, okay? Unahin mo muna yung labada ng uniform mo today 💜'),
    _s('taglish', '[mood] user: tired 2 · zoe: gentle', 'pagod na pagod na ako',
        'Pahinga ka muna ha, deserve mo yan. Nandito lang ako 💜'),
    _s('taglish', '[mood] user: happy 1 · zoe: happy', 'ang saya ko today!',
        'Yay, ang saya naman! Ano nangyari? 😊'),
    _s('taglish', '[mood] user: stressed 1 · zoe: gentle\n[s1] reminder · Exam sa Math · tomorrow 08:00',
        'kinakabahan ako sa exam bukas', 'Kaya mo yan! Konting review lang today, tapos tulog nang maaga para sa exam mo bukas 💜'),
    _s('taglish', '[mood] user: sad 1 · zoe: gentle', 'nalulungkot ako ngayon',
        'Okay lang malungkot minsan. Gusto mo bang ikwento? Nakikinig ako 💜'),
    _s('taglish', '(none)', 'bored ako', 'Hmm, gusto mo bang mag-plano tayo ng gagawin mamaya? 😊'),
    // ── Tagalog ──
    _s('tl', '[mood] user: tired 1 · zoe: gentle\n[s1] task · Labhan ang uniform · today',
        'ang dami kong gagawin ngayon', 'Isa-isa lang tayo, ha? Unahin mo muna ang paglalaba ng uniform mo ngayon 💜'),
    _s('tl', '[mood] user: tired 2 · zoe: gentle', 'pagod na pagod na ako',
        'Magpahinga ka muna, karapat-dapat ka roon. Nandito lang ako 💜'),
    _s('tl', '[mood] user: happy 1 · zoe: happy', 'ang saya ko ngayon!',
        'Ang saya naman! Ano ang nangyari? 😊'),
    _s('tl', '[mood] user: sad 1 · zoe: gentle', 'nalulungkot ako ngayon',
        'Ayos lang malungkot paminsan-minsan. Gusto mo bang ikuwento? Nakikinig ako 💜'),
    // ── English ──
    _s('en', '[mood] user: tired 1 · zoe: gentle\n[s1] task · Labhan ang uniform · today',
        'so much to do today', 'One thing at a time, okay? Washing your uniform today is a good first step 💜'),
    _s('en', '[mood] user: tired 2 · zoe: gentle', "I'm so tired",
        "Rest a little, okay? You've earned it. I'm here 💜"),
    _s('en', '[mood] user: happy 1 · zoe: happy', "I'm so happy today!",
        "Yay, that's great! What happened? 😊"),
    _s('en', '[mood] user: sad 1 · zoe: gentle', 'I feel sad today',
        "It's okay to feel sad sometimes. Want to tell me about it? I'm listening 💜"),
  ];
}