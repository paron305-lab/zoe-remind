/// H6b — Maikling follow-up pagkatapos ng sagot ng Zoe Knowledge. PURE.
///
///   "dagdag pa" / "tell me more" / "ano pa?"   → more
///   "bakit?" / "why?"                          → why
///   "paano?" / "how?"                          → how
///   "kailan?" / "kelan yun?" / "when?"         → when
///   "sino?" / "sino yun?" / "who?"             → who
///   "saan?" / "where?"                         → where
///
/// Buong mensahe lang (maikli) — ang "bakit asul ang langit?" ay bagong tanong,
/// hindi follow-up.
enum KnowledgeFollowKind { more, why, how, when, who, where }

class KnowledgeFollow {
  KnowledgeFollow._();

  /// Gaano katagal bukas ang follow-up pagkatapos ng sagot.
  static const window = Duration(minutes: 10);

  static const _tail = r"(?: (?:po|ba|nga|naman|yun|yon|iyon|ito|yan|siya|it|that|this|zoe))*";

  static final _rules = <(KnowledgeFollowKind, RegExp)>[
    (
      KnowledgeFollowKind.more,
      RegExp(r"^(?:dagdag pa|dagdagan mo|more|tell me more|ano pa|tapos|explain more|ipaliwanag pa"
          r"|i-?explain pa|elaborate|go on|continue|ituloy mo|sige pa|more info|more details|detalye)"
          '$_tail\$'),
    ),
    (KnowledgeFollowKind.why, RegExp('^(?:bakit|why|how come|bat|ba\'t)$_tail\$')),
    (KnowledgeFollowKind.how, RegExp('^(?:paano|pano|papaano|how)$_tail\$')),
    (KnowledgeFollowKind.when, RegExp('^(?:kailan|kelan|when|anong taon|what year)$_tail\$')),
    (KnowledgeFollowKind.who, RegExp('^(?:sino|who)$_tail\$')),
    (KnowledgeFollowKind.where, RegExp('^(?:saan|where|nasaan)$_tail\$')),
  ];

  /// Follow-up ba ang [text]? null = hindi.
  static KnowledgeFollowKind? read(String text) {
    final t = text
        .toLowerCase()
        .replaceAll(RegExp(r"[?!.,…]+"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (t.isEmpty || t.length > 40) return null;
    for (final (kind, rx) in _rules) {
      if (rx.hasMatch(t)) return kind;
    }
    return null;
  }

  // chat-1: "how about korea?", "eh ang korea?", "si bonifacio naman?"
  static final _about = RegExp(
    r"^(?:(?:how|what) about|(?:paano|pano|kumusta)(?: naman)?|eh?(?: kung)?|and|at|tapos|yung|ung)\s+(?:(?:naman|kung|sa|ang|yung|si|sina|kay|in|of|the|an?)\s+)*(.+?)(?:\s+(?:naman|ba|po|nga|then|zoe))*$");
  static final _aboutTail = RegExp(r"^(?:(?:sa|ang|yung|si|sina)\s+)(.+?)\s+naman(?:\s+(?:ba|po|zoe))*$");
  static final _notTopic = RegExp(
      r'^(?:today|tomorrow|yesterday|tonight|bukas|ngayon|mamaya|kahapon|me|you|u|us|him|her|them|ako|ikaw|ka|akin|sakin|siya|sila|tayo|kami|it|that|this|yan|yun|ito|now|later|next|my|mo|ko)\b|\b(?:my|ko|mo|mag\w+|nag\w+|to|if|i|we|you)\b');

  /// Bagong paksa, parehong tanong: "how about korea?" → 'korea'. null = hindi.
  static String? about(String text) {
    final t = text.toLowerCase().replaceAll(RegExp(r"[?!.,…]+"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty || t.length > 45) return null;
    final x = (_about.firstMatch(t) ?? _aboutTail.firstMatch(t))?[1]?.trim();
    if (x == null || x.split(' ').length > 4 || _notTopic.hasMatch(x)) return null;
    return x;
  }

  static final _slot = RegExp(
      r"^(.*\b(?:ng|nang|of|in|sa|si|sina|ang|is|are|was|were|the|does|do|did|ni|about|for)\s+)([^?!.]+?)([?!. ]*)$",
      caseSensitive: false);
  static const _wider = {'bonifacio': 'andres bonifacio', 'rizal': 'jose rizal', 'mabini': 'apolinario mabini', 'aguinaldo': 'emilio aguinaldo', 'quezon': 'manuel quezon', 'einstein': 'albert einstein', 'newton': 'isaac newton', 'korea': 'south korea', 'america': 'united states', 'amerika': 'united states', 'england': 'united kingdom', 'uk': 'united kingdom', 'us': 'united states', 'usa': 'united states', 'uae': 'united arab emirates'};

  /// Ang naunang tanong na [topic] na ang paksa: "ano ang capital ng japan" +
  /// 'korea' → ["ano ang capital ng korea", "ano ang capital ng south korea"].
  static List<String> swap(String question, String topic) {
    final m = _slot.firstMatch(question.trim());
    if (m == null) return const [];
    // "kailan namatay si rizal" → buntot = paksa. "how does wifi work" → may pandiwa sa dulo.
    final tail = m[2]!.trim().split(' ');
    final verb = tail.length > 1 && RegExp(r'^(?:work|works|happen|mean|die|start|end|erupt)$').hasMatch(tail.last.toLowerCase()) ? ' ${tail.last}' : '';
    return [
      '${m[1]}$topic$verb',
      if (_wider[topic] case final w?) '${m[1]}$w$verb',
    ];
  }

  /// Type ng entry na hahanapin sa parehong topic ("kailan?" → when).
  static String? typeFor(KnowledgeFollowKind kind) => switch (kind) {
        KnowledgeFollowKind.more => null,
        KnowledgeFollowKind.why => 'why',
        KnowledgeFollowKind.how => 'how',
        KnowledgeFollowKind.when => 'when',
        KnowledgeFollowKind.who => 'who',
        KnowledgeFollowKind.where => 'where',
      };
}