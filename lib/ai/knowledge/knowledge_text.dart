/// Polish 2 — Text ng Zoe Knowledge na ipinapakita sa chat. PURE.
///
/// Walang source sa sagot (pasya ni AC, Dec 28). May mga entry na nasa MISMONG
/// text ang source, kaya tinatanggal dito bago ipakita:
///   "According to the PSGC (June 2026), Rizal has 1 city…" → "Rizal has 1 city…"
///   "…14.4 million people, according to World Bank estimates." → "…14.4 million people."
///   "Ayon sa census noong 2024 (Hulyo 1, 2024), 120,533 ang…" → "Noong 2024, 120,533 ang…"
///
/// Hindi ginagalaw ang batas ("ayon sa RA 10173") at paniniwala ("ayon sa
/// tradisyon") — bahagi iyon ng sagot, hindi source. Nasa db pa rin ang source
/// ng bawat entry (Developer › 23 at report).
class KnowledgeText {
  KnowledgeText._();

  static const _org = r'(?:PSGC|PSA|NAMRIA|IMF|UN|WHO|OpenStax|Wikipedia|Wikidata|World Bank)';

  // Sa simula: "According to the PSGC (June 2026), " / "Ayon sa tantiya ng UN, ".
  static final _lead = RegExp(
    '^(?:According to|Based on|Ayon sa|Batay sa) (?:the |mga )?(?:tantiya ng |estimates of )?(?:the )?'
    '$_org(?: estimates| data)?(?: \\([^)]*\\))?,\\s*',
  );

  // Sa gitna o dulo: ", according to World Bank estimates".
  static final _tail = RegExp(
    ',?\\s*(?:according to|based on|ayon sa|batay sa) (?:the |mga )?(?:tantiya ng |estimates of )?(?:the )?'
    '$_org(?: estimates| data)?(?: \\([^)]*\\))?(?=[.,;]|\$)',
  );

  static final _censusEn = RegExp(r'^In the (\d{4}) census \([^)]*\), ');
  static final _censusTl = RegExp(r'^Ayon sa census noong (\d{4}) \([^)]*\), ');

  // "82 provinces (PSGC, 2024)" → "82 provinces (2024)" · "census (PSA)" → "census".
  static final _tag = RegExp(r'\s*\((?:PSGC|PSA)(?:, (\d{4}))?\)');

  /// [text] na walang source.
  static String clean(String text) {
    var t = text
        .replaceFirstMapped(_censusEn, (m) => 'In ${m[1]}, ')
        .replaceFirstMapped(_censusTl, (m) => 'Noong ${m[1]}, ')
        .replaceFirst(_lead, '')
        .replaceAll(_tail, '')
        .replaceAllMapped(_tag, (m) => m[1] == null ? '' : ' (${m[1]})')
        .trim();
    if (t.isEmpty) return text;
    if (t != text) t = t[0].toUpperCase() + t.substring(1);
    return t;
  }
}
