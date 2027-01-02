/// chat-1 — Mga tanong na HINDI kayang hanapin ng FTS dahil stopword mismo ang
/// paksa ("ng o nang?", "din vs rin") → diretso sa entry. PURE.
///
/// Dalawa lang ang laman. Ang iba pang kulang na tanong ay sa mismong data
/// (assets_src/knowledge) idinadagdag, hindi rito.
class KnowledgeAlias {
  KnowledgeAlias._();

  static const _join = r"[\s\W]+(?:(?:at|or|o|vs|versus|and|ba|kaysa|sa|from|saka|tsaka|ang|yung)[\s\W]+)+";

  static final _pairs = <(String, RegExp)>[
    ('la2.ng_nang.compare', RegExp('\\b(?:ng$_join(?:ang )?nang|nang$_join(?:ang )?ng)\\b')),
    (
      'la2.din_rin.compare',
      RegExp('\\b(?:din${_join}rin|rin${_join}din|daw${_join}raw|raw${_join}daw|dito${_join}rito|rito${_join}dito|doon${_join}roon|roon${_join}doon)\\b')
    ),
  ];

  /// Uid ng entry, o null. Maikling mensahe lang (≤ 14 salita).
  static String? uidOf(String text) {
    final t = text.toLowerCase();
    if (t.split(RegExp(r'\s+')).length > 14) return null;
    for (final (uid, rx) in _pairs) {
      if (rx.hasMatch(t)) return uid;
    }
    return null;
  }
}
