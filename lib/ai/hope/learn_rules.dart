import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H5e — bilang ng isang tulong sa isang topic (table `hope_stats`).
///
/// Bilang lang, walang mensahe ng user:
///   [tries]  = ilang beses ginamit · [helped] = gumaan ("okay na ako", 👍)
///   [hurt]   = hindi nakatulong ("ganun pa rin", "lalo akong nalungkot")
class HelpStat {
  const HelpStat({
    required this.topic,
    required this.help,
    this.tries = 0,
    this.helped = 0,
    this.hurt = 0,
    this.lastAt,
  });

  final String topic;
  final StressHelp help;
  final int tries;
  final int helped;
  final int hurt;

  /// Kailan huling ginamit / nagkaroon ng resulta.
  final DateTime? lastAt;

  /// Gaano ito nakakatulong: positibo = mas madalas gumaan.
  int get score => helped - hurt;

  bool get isEmpty => tries == 0 && helped == 0 && hurt == 0;

  HelpStat operator +(HelpStat o) => HelpStat(
        topic: topic,
        help: help,
        tries: tries + o.tries,
        helped: helped + o.helped,
        hurt: hurt + o.hurt,
        lastAt: _later(lastAt, o.lastAt),
      );

  static DateTime? _later(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a.isAfter(b) ? a : b;
  }

  @override
  String toString() => '$topic/${help.value}: ginamit $tries · gumaan $helped · hindi $hurt';
}

/// ZoeHope H5e — mga patakaran ng pagkatuto. PURE (walang database, walang oras).
///
///   • [order] — aling chip ang mauuna sa [🎧 Kwento] [💡 Plano] [😄 Pampagaan]
///   • [hint]  — ano ang nakatulong dati sa PAREHONG topic ("Last time,
///     nakatulong yata…")
///   • [auto]  — sapat na ba para kusang tandaan (stress help)?
///   • [drop]  — hindi na nakakatulong ang kusang natandaan → kalimutan
class LearnRules {
  LearnRules._();

  /// Masayang topic: walang payo / pampagaan → hindi binibilang.
  static const winTopic = 'small_win';

  /// Mabibigat na topic ('any' = walang topic, pagkatapos ng Mood matrix). Dito
  /// lang binibilang ang kusang tatandaan, at dito lang nito nilalaktawan ang
  /// tanong. Sa iba (desisyon, pag-aaral, pagpapaliban, pagbabalik) ay iba-iba
  /// ang kailangan bawat araw, kaya nagtatanong pa rin si Zoe.
  static const heavyTopics = {
    'overwhelmed',
    'work_tired',
    'self_doubt',
    'sleep_habits',
    'motivation_low',
    'big_day_tomorrow',
    'comparison',
    'lonely',
    'boss_coworker',
    'any',
  };

  /// Ilang beses dapat nagamit at gumaan bago kusang tandaan.
  static const autoTries = 3;
  static const autoHelped = 2;

  static bool heavy(String? topic) => heavyTopics.contains(topic);

  /// Binibilang ba ang topic na ito?
  static bool counts(String? topic) => topic != null && topic.isNotEmpty && topic != winTopic;

  static HelpStat _sum(Iterable<HelpStat> stats, String topic, StressHelp help) => stats
      .where((s) => s.help == help)
      .fold(HelpStat(topic: topic, help: help), (a, b) => a + b);

  /// Ayos ng tulong para sa [topic]: ang pinakanakatulong sa topic na ito muna;
  /// tabla → sa parehong uri ng topic (mabigat / hindi); tabla pa rin → dating
  /// ayos (kwento, plano, pampagaan). [last] = ilagay sa dulo ("iba naman").
  static List<StressHelp> order(String topic, List<HelpStat> stats, {StressHelp? last}) {
    final here = stats.where((s) => s.topic == topic).toList();
    final kind = heavy(topic);
    final similar = stats.where((s) => counts(s.topic) && heavy(s.topic) == kind).toList();
    int rank(StressHelp h) => h == last ? 1 : 0;
    return [...StressHelp.values]..sort((a, b) {
        var c = rank(a).compareTo(rank(b));
        if (c != 0) return c;
        c = _sum(here, topic, b).score.compareTo(_sum(here, topic, a).score);
        if (c != 0) return c;
        c = _sum(similar, topic, b).score.compareTo(_sum(similar, topic, a).score);
        return c != 0 ? c : a.index.compareTo(b.index);
      });
  }

  /// Ang nakatulong sa PAREHONG topic (mas madalas gumaan kaysa hindi), o null.
  /// Tabla → ang pinakahuli.
  static StressHelp? hint(String topic, List<HelpStat> stats) {
    if (!counts(topic)) return null;
    HelpStat? best;
    for (final h in StressHelp.values) {
      final s = _sum(stats.where((x) => x.topic == topic), topic, h);
      if (s.helped == 0 || s.score <= 0) continue;
      if (best == null ||
          s.score > best.score ||
          (s.score == best.score && _isLater(s.lastAt, best.lastAt))) {
        best = s;
      }
    }
    return best?.help;
  }

  static bool _isLater(DateTime? a, DateTime? b) => a != null && (b == null || a.isAfter(b));

  /// Kabuuan ng [help] sa mabibigat na topic (para sa [auto] at [drop]).
  static HelpStat heavySum(List<HelpStat> stats, StressHelp help) =>
      _sum(stats.where((s) => heavy(s.topic)), 'heavy', help);

  /// Sapat na ba para kusang tandaan? Nagamit ≥ 3, gumaan ≥ 2, mas madalas
  /// gumaan kaysa hindi, at walang katabla. Kung hindi → null.
  static StressHelp? auto(List<HelpStat> stats) {
    final fit = [
      for (final h in StressHelp.values)
        if (heavySum(stats, h) case final s
            when s.tries >= autoTries && s.helped >= autoHelped && s.score > 0)
          s,
    ]..sort((a, b) => b.score.compareTo(a.score));
    if (fit.isEmpty) return null;
    if (fit.length > 1 && fit[0].score == fit[1].score) return null;
    return fit.first.help;
  }

  /// Ang kusang natandaan ([saved]) ay hindi na nakakatulong → kalimutan.
  static bool drop(List<HelpStat> stats, StressHelp saved) {
    final s = heavySum(stats, saved);
    return s.hurt > 0 && s.hurt >= s.helped;
  }
}

/// Ang alam ng [LearnRules] sa isang mensahe (kinukuha ng HopeLearner, ginagamit
/// ng HopeFlow at HopeChat). Pure, walang sine-save.
class LearnView {
  const LearnView({this.stats = const [], this.saved, this.hintReady = true});

  /// Walang alam (OFF ang long-term memory, o bago pa lang).
  static const none = LearnView(hintReady: false);

  final List<HelpStat> stats;

  /// Ang KUSANG natandaan na stress help (null = wala, o ang user ang nagsabi).
  final StressHelp? saved;

  /// Pwede na ba ulit ang "Last time, nakatulong yata…"? (Isang beses bawat 7 araw.)
  final bool hintReady;

  /// "Last time, nakatulong yata…" para sa [topic], o null.
  StressHelp? hintFor(String topic) => hintReady ? LearnRules.hint(topic, stats) : null;

  List<StressHelp> orderFor(String topic, {StressHelp? last}) => LearnRules.order(topic, stats, last: last);

  /// Magtanong pa rin kahit may stress help: kusang natandaan lang ito at hindi
  /// mabigat ang topic. (Ang SINABI ng user ay laging sinusunod.)
  bool asksAnyway(String topic) => saved != null && !LearnRules.heavy(topic);
}