/// Sino ang nawala.
enum LossKind { pet, person, other }

/// Nabasang pagkawala. [whoEn] / [whoTl] = "your grandmother" / "lola mo"
/// (null = hindi sinabi kung sino).
class LossHit {
  const LossHit(this.kind, {this.whoEn, this.whoTl});

  final LossKind kind;
  final String? whoEn;
  final String? whoTl;

  @override
  String toString() => 'LossHit(${kind.name}${whoEn == null ? '' : ', $whoEn / $whoTl'})';
}

/// chat-1 — May namatay (tao o alaga) sa buhay ng user. PURE (walang Qwen).
///
/// Dati: "my cat passed away" → "Congratulations!" (nabasa ang "passed" bilang
/// nakapasa) at "namatay ang aso ko kahapon" → listahan ng natapos kahapon.
/// Ngayon: maikling pakikiramay, nakasulat na linya, walang biro.
///
/// HINDI pagkawala:
///   "my phone died", "namatay ang wifi", "patay ang ilaw"  (gamit)
///   "kailan namatay si Bonifacio?"                          (tanong)
///   "wala na si boss sa office", "wala na si papa sa bahay" (umalis lang)
///   "patay ako kay boss", "I'm dead tired"                  (biro / idiom)
class LossRules {
  LossRules._();

  static const _pets = <String, (String, String)>{
    'dog': ('your dog', 'aso mo'), 'puppy': ('your puppy', 'tuta mo'), 'cat': ('your cat', 'pusa mo'),
    'kitten': ('your kitten', 'kuting mo'), 'pet': ('your pet', 'alaga mo'), 'bird': ('your bird', 'ibon mo'),
    'rabbit': ('your rabbit', 'rabbit mo'), 'hamster': ('your hamster', 'hamster mo'), 'fish': ('your fish', 'isda mo'),
    'parrot': ('your parrot', 'parrot mo'), 'turtle': ('your turtle', 'pagong mo'), 'doggo': ('your dog', 'aso mo'),
    'aso': ('your dog', 'aso mo'), 'tuta': ('your puppy', 'tuta mo'), 'pusa': ('your cat', 'pusa mo'),
    'kuting': ('your kitten', 'kuting mo'), 'alaga': ('your pet', 'alaga mo'), 'alagang': ('your pet', 'alaga mo'),
    'ibon': ('your bird', 'ibon mo'),
  };

  static const _people = <String, (String, String)>{
    'mom': ('your mom', 'mama mo'), 'mommy': ('your mom', 'mommy mo'), 'mother': ('your mother', 'nanay mo'),
    'mama': ('your mom', 'mama mo'), 'nanay': ('your mother', 'nanay mo'), 'inay': ('your mother', 'nanay mo'),
    'dad': ('your dad', 'papa mo'), 'daddy': ('your dad', 'daddy mo'), 'father': ('your father', 'tatay mo'),
    'papa': ('your dad', 'papa mo'), 'tatay': ('your father', 'tatay mo'), 'itay': ('your father', 'tatay mo'),
    'grandmother': ('your grandmother', 'lola mo'), 'grandma': ('your grandma', 'lola mo'), 'lola': ('your lola', 'lola mo'),
    'grandfather': ('your grandfather', 'lolo mo'), 'grandpa': ('your grandpa', 'lolo mo'), 'lolo': ('your lolo', 'lolo mo'),
    'brother': ('your brother', 'kapatid mo'), 'sister': ('your sister', 'kapatid mo'), 'sibling': ('your sibling', 'kapatid mo'),
    'kapatid': ('your sibling', 'kapatid mo'), 'kuya': ('your kuya', 'kuya mo'), 'ate': ('your ate', 'ate mo'),
    'son': ('your son', 'anak mo'), 'daughter': ('your daughter', 'anak mo'), 'child': ('your child', 'anak mo'),
    'anak': ('your child', 'anak mo'), 'baby': ('your baby', 'baby mo'),
    'husband': ('your husband', 'asawa mo'), 'wife': ('your wife', 'asawa mo'), 'asawa': ('your spouse', 'asawa mo'),
    'partner': ('your partner', 'partner mo'), 'boyfriend': ('your boyfriend', 'boyfriend mo'),
    'girlfriend': ('your girlfriend', 'girlfriend mo'), 'fiance': ('your fiance', 'fiance mo'),
    'uncle': ('your uncle', 'tito mo'), 'aunt': ('your aunt', 'tita mo'), 'auntie': ('your auntie', 'tita mo'),
    'tito': ('your tito', 'tito mo'), 'tita': ('your tita', 'tita mo'), 'cousin': ('your cousin', 'pinsan mo'),
    'pinsan': ('your cousin', 'pinsan mo'), 'nephew': ('your nephew', 'pamangkin mo'), 'niece': ('your niece', 'pamangkin mo'),
    'pamangkin': ('your pamangkin', 'pamangkin mo'), 'ninong': ('your ninong', 'ninong mo'), 'ninang': ('your ninang', 'ninang mo'),
    'friend': ('your friend', 'kaibigan mo'), 'bestfriend': ('your best friend', 'best friend mo'),
    'kaibigan': ('your friend', 'kaibigan mo'), 'tropa': ('your friend', 'kaibigan mo'), 'classmate': ('your classmate', 'kaklase mo'),
    'kaklase': ('your classmate', 'kaklase mo'), 'coworker': ('your coworker', 'katrabaho mo'), 'boss': ('your boss', 'boss mo'),
    'katrabaho': ('your coworker', 'katrabaho mo'), 'teacher': ('your teacher', 'teacher mo'),
    'neighbor': ('your neighbor', 'kapitbahay mo'), 'kapitbahay': ('your neighbor', 'kapitbahay mo'),
  };

  static final _pet = _pets.keys.join('|');
  static final _person = _people.keys.join('|');
  static final _who = '(?:$_pet|$_person)';

  static const _mine = r"(?:my|our|ang|yung|'yung|iyong|si|sina)";
  static const _adj = r'(?:\s+(?:best|old|older|younger|little|big|dear|late|step|great|pet|only|first|mahal|matalik|na|kong|kaming|aming|bunso(?:ng)?))*';
  static const _gone = r"(?:just |recently |suddenly |already |has |have |had |is |'s |was )*(?:died|passed away|passed on|passed last \w+|dead|gone forever|put down|put to sleep|no longer with us|did(?: not|n'?t) make it)";
  static const _goneTl = r'(?:namatay|mamatayan|pumanaw|yumao|patay|nasawi|sumakabilang[\s-]?buhay|binawian ng buhay|namayapa)';

  static final _patterns = <RegExp>[
    // "my dog died yesterday", "our lola passed away last night"
    RegExp("\\b$_mine$_adj\\s+($_who)(?:\\s+(?:ko|namin|\\w+))?\\s+$_gone\\b"),
    // "namatay ang aso ko", "patay na yung pusa ko", "pumanaw na si lola", "namatayan ako ng aso"
    RegExp('\\b$_goneTl(?:\\s+(?:na|po|kasi|bigla|kahapon|kanina|kagabi|kaninang \\w+))*\\s+(?:ang|yung|\'yung|si|iyong|ung)$_adj\\s+(?:\\w+\\s+)?($_who)\\b'),
    RegExp('\\b(?:ang|yung|si)$_adj\\s+($_who)(?:\\s+(?:ko|namin|na|ay|kong))*\\s+$_goneTl\\b'),
    RegExp('\\b(?:kamamatay|kakamatay|kapapanaw)\\s+(?:lang\\s+|pa lang\\s+)?(?:ng|ni|nina)$_adj\\s+($_who)\\b'),
    RegExp('\\bnawala na (?:po )?sa (?:amin|akin|atin|buhay ko|buhay namin)\\s+(?:si|ang|yung)$_adj\\s+($_who)\\b'),
    RegExp('\\bnamatayan\\s+(?:na\\s+|po\\s+)?(?:ako|kami)(?:\\s+ng)?(?:\\s+($_who))?\\b'),
    // "i lost my dad last year" (tao lang; ang "lost my dog" ay baka nawawala)
    RegExp("\\b(?:i|we)(?:'ve| have)?\\s+(?:just\\s+|recently\\s+)?lost\\s+(?:my|our)$_adj\\s+($_person)\\b(?!\\s*(?:'s|at|in the (?:mall|crowd|market)))"),
    RegExp("\\b(?:i|we)(?:'ve| have)?\\s+(?:just\\s+|recently\\s+)?lost\\s+(?:my|our)$_adj\\s+($_pet)\\s+(?:to|last (?:week|month|year))\\b"),
    // "death of my uncle", "my uncle's funeral", "burol ng tito ko", "libing ni lola"
    RegExp("\\b(?:death|passing|loss|funeral|wake|burial) of (?:my|our)$_adj\\s+($_who)\\b"),
    RegExp("\\b(?:my|our)$_adj\\s+($_who)'?s (?:death|passing|funeral|wake|burial)\\b"),
    RegExp('\\b(?:burol|lamay|libing|pagkamatay|pagpanaw)\\s+(?:ng|ni|nina|sa)$_adj\\s+($_who)\\b'),
  ];

  /// "wala na si lolo" — sa DULO lang ng mensahe ("wala na si papa sa bahay" = umalis).
  static final _goneSoft = RegExp('\\bwala na (?:po )?(?:si|ang|yung)$_adj\\s+($_pet|mama|mommy|nanay|inay|papa|daddy|tatay|itay|lola|lolo|kuya|ate|tito|tita|asawa|anak|kapatid|baby|ninong|ninang|bestfriend|best friend)'
      r'(?:\s+(?:ko|namin|naming|eh|po|zoe|kahapon|kanina|kagabi|noong \w+|last (?:week|month|year)|huhu))*[\s.!…😭😢💔🥺]*$');

  /// Walang sinabing sino, pero malinaw na may namatay.
  static final _someone = RegExp(r'\b(?:he|she|they|someone (?:close to me|i (?:love|know))) (?:just |recently |suddenly )*(?:passed away|died)\b'
      r'|\b(?:pumanaw|yumao|sumakabilang[\s-]?buhay|binawian ng buhay)\b(?!\s+(?:si|ang|noong) (?:dr|gat|pangulo|president|presidente))'
      r"|\bi'?m grieving\b|\bnagluluksa ako\b|\b(?:passed away|namatay) (?:kahapon|kanina|kagabi|yesterday|last night|this morning) (?:siya|sya)\b"
      r'|\bnamatay (?:na )?(?:siya|sya)(?: (?:kahapon|kanina|kagabi))?$');

  static final _notLoss = RegExp(
    r'\b(?:remember when|movie|film|pelikula|palabas|episode|series|anime|game|laro|character|bida|sa ml|mobile legends|novel|libro|book|kdrama|teleserye'
    r'|almost died|muntik(?:an)?|death anniversary|babang luksa|dead tired|dead battery|joke|haha\w*|lol|patay (?:ako|tayo|ka|kami)|kakatawa|laughing)\b',
  );

  static final _question = RegExp(
    r"\?\s*$|^(?:zoe\s+)?(?:when|who|how|why|what|where|did|does|do|is|are|kailan|kelan|sino|paano|pano|bakit|ano|anong|saan|ilang)\b",
  );

  /// May sinabi bang pagkawala? [lower] = maliit na titik.
  static LossHit? read(String text) {
    final t = text.toLowerCase().replaceAll(RegExp('[’‘`´]'), "'").replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty || _notLoss.hasMatch(t) || _question.hasMatch(t)) return null;
    for (final rx in [..._patterns, _goneSoft]) {
      final m = rx.firstMatch(t);
      if (m == null) continue;
      return _of(m.groupCount == 0 ? null : m.group(1));
    }
    return _someone.hasMatch(t) ? const LossHit(LossKind.other) : null;
  }

  static LossHit _of(String? word) {
    final w = word?.replaceAll(' ', '');
    final pet = _pets[w];
    if (pet != null) return LossHit(LossKind.pet, whoEn: pet.$1, whoTl: pet.$2);
    final person = _people[w];
    if (person != null) return LossHit(LossKind.person, whoEn: person.$1, whoTl: person.$2);
    return const LossHit(LossKind.other);
  }
}
