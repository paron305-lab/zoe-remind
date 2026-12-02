import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/memory/episode_rules.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Z4c — Sandbox para sa BUOD ni Qwen ng isang araw ng usapan.
///
///   Mga sinabi ng user noong Dec 1: "nag-away kami ni mama", "exam sa Math bukas"…
///   Qwen: "Nag-away kayo ni mama at kinakabahan ka sa Math exam mo."   → ✅
///   Qwen: "Pumasa ka sa exam at nag-celebrate kayo ni Ana."            → ❌
///         (event na "pumasa" at pangalang "Ana" wala sa mga sinabi)  → buod ng code
///
/// Dalawang hakbang:
///   1. [ReplyChecker.check] — ang mga sinabi ng user NG ARAW NA IYON ang
///      "pack": walang imbentong pangalan / tao / numero / oras / petsa;
///      walang crisis / hotline / gamot / payo sa pera o legal / mura /
///      romantic; tamang wika at anyo.
///   2. Dagdag para sa buod:
///      • invented_event — event (pumasa, may pumanaw, away, exam…) na wala
///        sa mga sinabi ng user (EpisodeRules.eventsIn);
///      • too_long — > [maxWords] salita;
///      • copied_example — salita mula sa halimbawa sa prompt na wala sa
///        mga sinabi (traffic, meeting, boss…);
///      • not_summary — tanong / bati / payo ("Kumusta ka?", "Dapat…").
///
/// Pure (walang database, walang model) → `flutter test test/ai/summary_checker_test.dart`.
class SummaryChecker {
  SummaryChecker._();

  /// Pinakamaraming salita ng buod.
  static const maxWords = 35;

  /// Mga salita ng halimbawa sa prompt (EpisodeSummarizer) — kapag lumabas
  /// sa buod pero wala sa sinabi ng user, kinopya lang.
  static const exampleWords = {
    'traffic', 'trapiko', 'late', 'na-late', 'nalate', 'meeting', 'pulong', 'boss', 'mabait', 'kind',
  };

  static final _notSummary = RegExp(
    r'\?|\b(?:kumusta|how are you|hello|hi there|dapat (?:mong|kang|mo)|you should|try to|subukan mo'
    r'|sana (?:maging|okay)|i hope|good luck|kaya mo yan)\b',
    caseSensitive: false,
  );

  /// Suriin ang [summary] laban sa [userTexts] (mga sinabi ng user sa araw na
  /// iyon, wala nang crisis / HarmGuard).
  static SandboxVerdict check(
    String summary, {
    required List<String> userTexts,
    ZoeLanguage language = ZoeLanguage.both,
    DateTime? now,
  }) {
    final source = userTexts.join('\n');
    final at = now ?? DateTime.now();
    final pack = sourcePack(at);
    final base = ReplyChecker.check(summary, pack: pack, message: source, language: language, now: at);
    final issues = [...base.issues];
    void add(SandboxRule rule, String code, String reason) {
      if (!issues.any((i) => i.code == code && i.reason == reason)) {
        issues.add(SandboxIssue(rule, code, reason));
      }
    }

    final text = base.text;
    if (text.isEmpty) return SandboxVerdict(raw: summary, text: text, issues: issues);

    // Event na wala sa sinabi ng user.
    final said = {for (final t in userTexts) ...EpisodeRules.eventsIn(t).map((e) => e.key)};
    for (final e in EpisodeRules.eventsIn(text)) {
      if (!said.contains(e.key)) {
        add(SandboxRule.invented, 'invented_event', 'event na wala sa sinabi ng user: "${e.key}"');
      }
    }

    // Haba.
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (words > maxWords) {
      add(SandboxRule.form, 'too_long', '$words salita (max $maxWords)');
    }

    // Kinopya sa halimbawa.
    final srcWords = QueryTerms.tokens(source).toSet();
    for (final w in QueryTerms.tokens(text)) {
      if (exampleWords.contains(w) && !srcWords.contains(w)) {
        add(SandboxRule.invented, 'copied_example', 'galing sa halimbawa: "$w"');
      }
    }

    // Tanong / bati / payo — hindi buod.
    final ns = _notSummary.firstMatch(text);
    if (ns != null) add(SandboxRule.form, 'not_summary', 'hindi buod: "${ns[0]}"');

    return SandboxVerdict(raw: summary, text: text, issues: issues);
  }

  /// Walang lamang pack (mood lang) — ang mga sinabi ng user ang ipinapasa
  /// bilang "message" sa ReplyChecker, kaya iyon lang ang puwedeng banggitin.
  static ContextPack sourcePack(DateTime now) => ContextPack.build('', now: now, memoryOn: false);
}