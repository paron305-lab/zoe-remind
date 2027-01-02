import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Maliit na pinsala na kayang asikasuhin muna sa bahay. Ang [uid] ay ang entry
/// ng Zoe Knowledge na may sagot (may source).
enum FirstAidKind {
  wound('he4b.small_wound.how'),
  burn('he4.burns.how'),
  sprain('he4b.sprain.how'),
  bite('he4b.dog_bite.how'),
  nosebleed('he4.nosebleed.how');

  const FirstAidKind(this.uid);
  final String uid;
}

class FirstAidHit {
  const FirstAidHit(this.kind, {required this.me});
  final FirstAidKind kind;

  /// true = nangyari na ("nasugatan ako") → may "Ingat" sa simula. false =
  /// nagtatanong lang kung paano ("how do I treat a cut").
  final bool me;

  @override
  String toString() => 'FirstAidHit(${kind.name}${me ? ', nangyari' : ''})';
}

/// chat-1 — "nahiwa ako ng kutsilyo", "I scraped my knee", "napaso ako". PURE.
///
/// Dati, comfort ("Ano ang mas makakatulong…?") ang sagot sa sugat. Ngayon,
/// ang mismong hakbang na nasa Zoe Knowledge. Hindi ito para sa emergency: ang
/// malakas na pagdurugo, hindi makahinga at iba pa ay sa MedicalGuard (911) na
/// laging nauuna, at ang pananakit sa sarili ay sa CrisisGuard.
class FirstAid {
  FirstAid._();

  static const _body = r'(?:finger|fingers|hand|hands|thumb|toe|toes|foot|feet|leg|legs|knee|knees|arm|arms|elbow|elbows|palm|wrist|ankle|shin|lip|chin|forehead|face|cheek|heel|skin'
      r'|daliri|kamay|hinlalaki|paa|binti|tuhod|braso|siko|palad|sakong|labi|baba|noo|mukha|pisngi|balat|hita)';

  static final _wound = <RegExp>[
    RegExp("\\b(?:i|i've|i have|i just|just|accidentally)\\s+(?:just |accidentally |got |have )*(?:cut|sliced|scraped|scratched|grazed|wounded|injured|nicked)\\s+(?:my|on my|the)\\s+(?:\\w+\\s+)?$_body\\b"),
    RegExp("\\b(?:cut|wound|scrape|scratch|graze|gash|open wound|injury|bleeding)\\s+(?:on|in|across|from)\\s+(?:my|the)\\s+(?:\\w+\\s+)?$_body\\b"),
    RegExp(r"\b(?:i'?m|i am|im|i got|i was) (?:a (?:little|bit) )?(?:wounded|bleeding|cut by|scratched by)\b(?! (?:money|cash|inside))"),
    RegExp(r"\bi (?:have|got) (?:a |an |some )?(?:small |little |deep |open |big |bad |minor |fresh )*(?:cut|wound|scrape|scratch|gash|graze)s?\b(?! (?:from work|in (?:pay|salary|budget)|class))"),
    RegExp("\\bmy\\s+(?:\\w+\\s+)?$_body(?:'s| is| are|s)? (?:\\w+ )?(?:bleeding|cut|scraped|wounded)\\b"),
    RegExp(r'\bi stepped on (?:a |some |broken )*(?:nail|glass|thorn|needle)\b'),
    RegExp(r'\b(?:nasugatan|nagkasugat|nahiwa|nagasgas|nagasgasan|nagalusan|natusok|naputol|nabubog|nadapa at nasugatan|natinik)\s+(?:na\s+|po\s+|kasi\s+)?(?:ako|ko|akong|kami)\b'),
    RegExp('\\b(?:nasugatan|nahiwa|nagasgas|nagalusan|natusok|nabubog|nagkasugat|natinik|dumudugo|nagdurugo)\\s+(?:na\\s+)?(?:ang\\s+|yung\\s+|\'yung\\s+|sa\\s+)?(?:\\w+\\s+)?$_body\\b'),
    RegExp('\\b(?:may|meron)\\s+(?:akong\\s+|ako\\s+)?(?:maliit na\\s+|malaking\\s+|bukas na\\s+)?(?:sugat|hiwa|gasgas|galos|tinik|bubog)\\b(?=.*(?:\\bako\\b|\\bakong\\b|\\bko\\b|$_body))'),
    RegExp('\\b(?:sugat|hiwa|gasgas|galos)\\s+(?:ko|sa\\s+(?:\\w+\\s+)?$_body)\\b'),
  ];
  static final _burn = <RegExp>[
    RegExp("\\bi (?:just |accidentally |got )*(?:burned|burnt|scalded) (?:my|on my) (?:\\w+ )?$_body\\b|\\b(?:i|i've) (?:got |have )(?:a |an )?(?:small |bad |minor )*burn(?:s)? (?:on|in) my\\b"),
    RegExp("\\b(?:napaso|nabanlian|nasunog)\\s+(?:na\\s+)?(?:ako|ko|akong)\\b|\\b(?:napaso|nabanlian|nasunog)\\s+(?:ang |yung |sa )?(?:\\w+ )?$_body\\b|\\bmay paso (?:ako|ko|akong|sa)\\b"),
  ];
  static final _sprain = <RegExp>[
    RegExp(r'\bi (?:just |accidentally |think i )*(?:sprained|twisted|rolled) my (?:\w+ )?(?:ankle|wrist|foot|knee|hand|finger)\b|\bmy (?:ankle|wrist) is (?:sprained|twisted)\b'),
    RegExp(r'\b(?:natapilok|natipalok|napilay|na-?sprain|napilayan)\s+(?:na\s+)?(?:ako|ko|akong|ang|yung|sa)\b'),
  ];
  static final _bite = <RegExp>[
    RegExp(r'\b(?:a |the |my )?(?:\w+ )?(?:dog|cat|rat) (?:just )?(?:bit|scratched) me\b|\bi (?:got|was) (?:bitten|bit|scratched) by (?:a |the |my )?(?:\w+ )?(?:dog|cat|rat|bat)\b'),
    RegExp(r'\b(?:nakagat|kinagat|kinalmot|nakalmot)\s+(?:na\s+)?(?:ako|ko|akong)\s+(?:ng|nung|nang)\s+(?:\w+\s+)?(?:aso|pusa|daga|paniki)\b'),
  ];
  static final _nose = <RegExp>[
    RegExp(r"\bmy nose is bleeding\b|\bi (?:have|got) a (?:nose ?bleed|bloody nose)\b|\bi'?m having a nose ?bleed\b"),
    RegExp(r'\b(?:dumudugo|nagdurugo|nagdudugo)\s+(?:na\s+)?(?:ang\s+)?ilong ko\b|\bnag-?balinguyngoy ako\b|\bbinabalinguyngoy ako\b'),
  ];

  static final _how = <(FirstAidKind, RegExp)>[
    (
      FirstAidKind.wound,
      RegExp(r'\b(?:treat|clean|wash|care for|take care of|bandage|disinfect|do (?:with|about|for|if i have))\s+(?:a |an |my |the |this )?(?:small |minor |open |fresh |little |deep )*(?:cut|wound|scrape|scratch|graze)s?\b(?!\s+(?:of|class))')
    ),
    (
      FirstAidKind.wound,
      RegExp(r'\b(?:gagawin|gawin|dapat gawin|linisin|gamutin|gamot|panggamot|first aid)\b.*\b(?:sugat|hiwa|gasgas|galos)\b|\b(?:sugat|hiwa|gasgas|galos)\b.*\b(?:gagawin|dapat gawin|linisin|gamutin)\b')
    ),
    (FirstAidKind.burn, RegExp(r'\b(?:treat|care for|do (?:with|about|for)) (?:a |an |my |the )?(?:small |minor )*burns?\b|\b(?:gagawin|gawin|gamutin|first aid)\b.*\b(?:paso|napaso|nabanlian)\b')),
    (FirstAidKind.sprain, RegExp(r'\b(?:treat|care for|do (?:with|about|for)) (?:a |an |my |the )?sprain(?:ed \w+)?\b|\b(?:gagawin|gawin|gamutin|first aid)\b.*\b(?:pilay|natapilok|na-?sprain)\b')),
  ];

  static final _not = RegExp(
    r"\b(?:remind|paalala\w*|hair|buhok|class|classes|budget|salary|sweldo|video|movie|heart|puso|damdamin|feelings?|ego|pride|loob"
    r'|years? ago|noong bata|dati|nung bata|when i was|tattoo|surgery|opera|money|pera|bangs|ties|sugar|carbs|calories|myself|sarili ko)\b',
  );

  /// Hanapin sa [text]. null = walang maliit na pinsala.
  static FirstAidHit? read(String text) {
    final t = text.toLowerCase().replaceAll(RegExp('[’‘`´]'), "'").replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty || t.length > 200 || _not.hasMatch(t)) return null;
    for (final (kind, list) in [
      (FirstAidKind.bite, _bite),
      (FirstAidKind.nosebleed, _nose),
      (FirstAidKind.burn, _burn),
      (FirstAidKind.sprain, _sprain),
      (FirstAidKind.wound, _wound),
    ]) {
      if (list.any((p) => p.hasMatch(t))) return FirstAidHit(kind, me: true);
    }
    for (final (kind, p) in _how) {
      if (p.hasMatch(t)) return FirstAidHit(kind, me: false);
    }
    return null;
  }

  /// Pambungad kapag nangyari na.
  static String lead(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => "Oh no, I hope it's not too bad. Here's what to do:",
        ZoeLanguage.tagalog => 'Naku, sana hindi malala. Ito ang gawin mo:',
        ZoeLanguage.both => 'Naku, sana okay ka lang. Ito ang gawin mo:',
      };

  /// Kapag walang Knowledge db sa phone.
  static String fallback(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => "Oh no. Rinse it under clean running water, press gently with a clean cloth and cover it. If it's deep, dirty, very painful or won't stop bleeding, see a health worker or call 911 (Philippines).",
        ZoeLanguage.tagalog => 'Naku. Banlawan sa malinis na umaagos na tubig, diinan nang bahagya gamit ang malinis na tela at takpan. Kung malalim, marumi, sobrang sakit o hindi tumitigil ang dugo, magpatingin o tumawag sa 911.',
        ZoeLanguage.both => 'Naku. I-rinse mo sa malinis na umaagos na tubig, diinan nang bahagya gamit ang malinis na tela, at takpan. Kung malalim, marumi, sobrang sakit o ayaw tumigil ng dugo, magpatingin ka na o tumawag sa 911.',
      };
}
