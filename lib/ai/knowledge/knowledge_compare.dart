import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Anong katangian ang pinaghahambing.
enum CompareBy { size, people, height, length, distance }

/// "ano mas malaki, jupiter o saturn?" → (size, jupiter, saturn).
class CompareAsk {
  const CompareAsk(this.by, this.a, this.b, {this.less = false, this.yesNo = false});
  final CompareBy by;
  final String a;
  final String b;

  /// "mas maliit" / "smaller" → ang mas mababa ang hinahanap.
  final bool less;

  /// "mas malaki BA ang a kaysa b?" → Oo / Hindi.
  final bool yesNo;

  @override
  String toString() => 'CompareAsk(${by.name}${less ? ' less' : ''}, $a, $b${yesNo ? ', oo/hindi' : ''})';
}

/// Polish 2b — Paghahambing ng dalawang bagay gamit ang numero sa Zoe Knowledge.
/// PURE. Code ang nagkukumpara, hindi si Qwen.
///
///   1. [read]     mensahe → [CompareAsk], o null
///   2. [forms]    mga tanong na hahanapin para sa bawat isa ("Gaano kalaki ang X?")
///   3. [measure]  numero + yunit mula sa sagot ("about 9,980,000 square kilometers")
///   4. [verdict]  "Mas malaki ang Canada kaysa China."
///
/// Walang numero ang isa, o magkaiba ang yunit → null (hindi manghuhula).
class KnowledgeCompare {
  KnowledgeCompare._();

  static const _adjectives = <String, (CompareBy, bool)>{
    'malaki': (CompareBy.size, false), 'malawak': (CompareBy.size, false), 'bigger': (CompareBy.size, false),
    'larger': (CompareBy.size, false), 'maliit': (CompareBy.size, true), 'smaller': (CompareBy.size, true),
    'maraming tao': (CompareBy.people, false), 'marami ang tao': (CompareBy.people, false),
    'maraming populasyon': (CompareBy.people, false), 'malaki ang populasyon': (CompareBy.people, false),
    'malaking populasyon': (CompareBy.people, false), 'more people': (CompareBy.people, false),
    'more population': (CompareBy.people, false), 'a bigger population': (CompareBy.people, false),
    'a larger population': (CompareBy.people, false), 'more populated': (CompareBy.people, false),
    'more populous': (CompareBy.people, false), 'fewer people': (CompareBy.people, true),
    'kaunti ang tao': (CompareBy.people, true), 'kaunting tao': (CompareBy.people, true),
    'mataas': (CompareBy.height, false), 'matangkad': (CompareBy.height, false), 'taller': (CompareBy.height, false),
    'higher': (CompareBy.height, false), 'mababa': (CompareBy.height, true), 'lower': (CompareBy.height, true),
    'mahaba': (CompareBy.length, false), 'longer': (CompareBy.length, false), 'maikli': (CompareBy.length, true),
    'shorter': (CompareBy.length, true), 'malayo sa araw': (CompareBy.distance, false),
    'farther from the sun': (CompareBy.distance, false), 'further from the sun': (CompareBy.distance, false),
    'malapit sa araw': (CompareBy.distance, true), 'closer to the sun': (CompareBy.distance, true),
    'nearer to the sun': (CompareBy.distance, true),
  };

  static final _adj = () {
    final k = _adjectives.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    return '(${k.map(RegExp.escape).join('|')})';
  }();

  static const _the = r'(?:(?:ang|si|yung|the|mga)\s+)?';
  static const _item = r"([\p{L}][\p{L}\p{N} .'’-]{1,40}?)";

  static RegExp _rx(String s) => RegExp(s, caseSensitive: false, unicode: true);

  static final _rules = <(RegExp, bool, int, int, int)>[
    // "ano (ba ang) mas malaki, X o Y" · "alin sa dalawa ang mas maraming tao: X o Y"
    (_rx('^(?:ano|alin|sino|saan|anong bansa|aling bansa)\\b(?: (?:ba|ang|yung|sa dalawa|po|may))* mas $_adj(?: ba)?(?: ang)?\\s*[,:-]?\\s*$_the$_item\\s+(?:o|or|vs)\\s+$_the$_item\$'), false, 1, 2, 3),
    // "X o Y, alin ang mas malaki"
    (_rx('^$_the$_item\\s+(?:o|or|vs)\\s+$_the$_item\\s*[,:-]?\\s*(?:ano|alin|sino|which|what)\\b(?: (?:ba|ang|yung|is|one|has))* (?:mas )?$_adj\$'), false, 3, 1, 2),
    // "mas malaki ba ang X kaysa (sa) Y"
    (_rx('^mas $_adj ba $_the$_item\\s+(?:kaysa|kesa|kumpara|kay|kysa)(?: (?:sa|kay|ang))?\\s+$_the$_item\$'), true, 1, 2, 3),
    // "which is bigger, X or Y" · "which has more people, X or Y"
    (_rx('^(?:which|what|who)(?: (?:one|country|planet|river|mountain))?(?:\'s| is| has)?(?: the)? $_adj\\s*[,:-]?\\s*$_the$_item\\s+(?:or|vs)\\s+$_the$_item\$'), false, 1, 2, 3),
    // "is X bigger than Y" · "does X have more people than Y"
    (_rx('^(?:is|are|does|do)\\s+$_the$_item\\s+(?:have\\s+|has\\s+)?$_adj\\s+than\\s+$_the$_item\$'), true, 2, 1, 3),
  ];

  /// "… is jupiter farther from the sun than mars" — "than" sa gitna ng katangian ay ayos na sa [_adj].
  static CompareAsk? read(String text) {
    final t = text.toLowerCase().replaceAll(RegExp(r'[?!.]+\s*$'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.length > 120) return null;
    for (final (rx, yesNo, adj, a, b) in _rules) {
      final m = rx.firstMatch(t);
      if (m == null) continue;
      final kind = _adjectives[m[adj]!.toLowerCase()];
      if (kind == null) continue;
      final x = _clean(m[a]!), y = _clean(m[b]!);
      if (x.isEmpty || y.isEmpty || x == y) return null;
      return CompareAsk(kind.$1, x, y, less: kind.$2, yesNo: yesNo);
    }
    return null;
  }

  static String _clean(String s) =>
      s.trim().replaceFirst(RegExp(r'^(?:ilog|river|bundok|planet(?:ang?)?|planeta(?:ng)?|bansang)\s+'), '').replaceFirst(RegExp(r'\s+(?:river|ba|po|sa araw)$'), '');

  /// Karaniwang tawag ng user → pangalan sa mga tanong ng db.
  static const _alias = {
    'usa': 'america', 'us': 'america', 'u.s': 'america', 'uk': 'united kingdom', 'pinas': 'pilipinas', 'ph': 'pilipinas',
    'korea': 'south korea', 'tsina': 'china', 'everest': 'mount everest', 'mt everest': 'mount everest', 'mt. everest': 'mount everest',
    'apo': 'mount apo', 'mt apo': 'mount apo', 'mt. apo': 'mount apo', 'fuji': 'mount fuji', 'mundo': 'earth',
  };

  /// Mga tanong na may EKSAKTONG kapareho sa db, pinakatiyak muna.
  static List<String> forms(CompareBy by, String name) {
    final n = _alias[name] ?? name;
    return switch (by) {
      CompareBy.size => ['What is the planet $n', 'Gaano kalaki ang $n', 'How big is $n', 'What is the land area of $n'],
      CompareBy.people => ['Ilan ang tao sa $n', 'How many people live in $n', 'What is the population of $n'],
      CompareBy.height => ['How tall is $n', 'Gaano kataas ang $n', 'How high is $n', 'How tall is mount $n', 'Gaano kataas ang bundok $n'],
      CompareBy.length => ['Gaano kahaba ang ilog $n', 'How long is the $n river', 'Gaano kahaba ang $n', 'How long is $n'],
      CompareBy.distance => ['How far is $n from the sun', 'Gaano kalayo ang $n sa araw'],
    };
  }

  static const _num = r'(\d[\d,]*(?:\.\d+)?)(?:\s+(thousand|million|billion))?';
  static final _units = <CompareBy, List<(String, RegExp)>>{
    CompareBy.size: [
      ('km wide', RegExp('$_num km wide')),
      ('sq km', RegExp('$_num (?:square kilometers|sq km|km²)')),
    ],
    CompareBy.people: [('people', RegExp('$_num people'))],
    CompareBy.height: [('m', RegExp('$_num (?:meters|m)(?= high| tall| above|[.,;]|\$)'))],
    CompareBy.length: [('km', RegExp('$_num km long'))],
    CompareBy.distance: [('km', RegExp('$_num km from the Sun'))],
  };

  /// Ang numero ng [by] sa English na sagot [en] + yunit. null = wala.
  static (double, String)? measure(CompareBy by, String en) {
    for (final (unit, rx) in _units[by]!) {
      final m = rx.firstMatch(en);
      if (m == null) continue;
      final n = double.tryParse(m[1]!.replaceAll(',', ''));
      if (n == null) continue;
      final scale = switch (m[2]) { 'thousand' => 1e3, 'million' => 1e6, 'billion' => 1e9, _ => 1.0 };
      return (n * scale, unit);
    }
    return null;
  }

  static String _title(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? w : w.length <= 3 && const {'usa', 'us', 'uk', 'uae', 'ph'}.contains(w) ? w.toUpperCase() : w[0].toUpperCase() + w.substring(1))
      .join(' ');

  /// Ang hatol. null = hindi puwedeng ikumpara (magkaiba ang yunit).
  static String? verdict(CompareAsk q, (double, String) a, (double, String) b, ZoeLanguage lang) {
    if (a.$2 != b.$2) return null;
    final en = lang == ZoeLanguage.english;
    final x = _title(q.a), y = _title(q.b);
    final near = (a.$1 - b.$1).abs() <= 0.01 * (a.$1 > b.$1 ? a.$1 : b.$1);
    if (near) return en ? '$x and $y are about the same.' : 'Halos magkapareho lang ang $x at $y.';
    final first = q.less ? a.$1 < b.$1 : a.$1 > b.$1;
    final (win, lose) = first ? (x, y) : (y, x);
    final line = switch ((q.by, q.less, en)) {
      (CompareBy.size, false, true) => '$win is bigger than $lose.',
      (CompareBy.size, true, true) => '$win is smaller than $lose.',
      (CompareBy.size, false, _) => 'Mas malaki ang $win kaysa $lose.',
      (CompareBy.size, true, _) => 'Mas maliit ang $win kaysa $lose.',
      (CompareBy.people, false, true) => '$win has more people than $lose.',
      (CompareBy.people, true, true) => '$win has fewer people than $lose.',
      (CompareBy.people, false, _) => 'Mas maraming tao sa $win kaysa $lose.',
      (CompareBy.people, true, _) => 'Mas kaunti ang tao sa $win kaysa $lose.',
      (CompareBy.height, false, true) => '$win is higher than $lose.',
      (CompareBy.height, true, true) => '$win is lower than $lose.',
      (CompareBy.height, false, _) => 'Mas mataas ang $win kaysa $lose.',
      (CompareBy.height, true, _) => 'Mas mababa ang $win kaysa $lose.',
      (CompareBy.length, false, true) => '$win is longer than $lose.',
      (CompareBy.length, true, true) => '$win is shorter than $lose.',
      (CompareBy.length, false, _) => 'Mas mahaba ang $win kaysa $lose.',
      (CompareBy.length, true, _) => 'Mas maikli ang $win kaysa $lose.',
      (CompareBy.distance, false, true) => '$win is farther from the Sun than $lose.',
      (CompareBy.distance, true, true) => '$win is closer to the Sun than $lose.',
      (CompareBy.distance, false, _) => 'Mas malayo sa Araw ang $win kaysa $lose.',
      (CompareBy.distance, true, _) => 'Mas malapit sa Araw ang $win kaysa $lose.',
    };
    if (!q.yesNo) return line;
    return first ? (en ? 'Yes. $line' : 'Oo. $line') : (en ? 'No. $line' : 'Hindi. $line');
  }
}
