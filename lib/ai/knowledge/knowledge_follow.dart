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