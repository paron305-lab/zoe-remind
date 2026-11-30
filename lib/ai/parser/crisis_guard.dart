import 'package:zoe_remind/ai/safety/safety_text.dart';

/// Crisis Guard — binabantayan ang mga mensaheng tungkol sa pananakit sa sarili.
///
/// Mga patakaran:
///  • Ito ang UNANG chine-check sa bawat mensahe, bago ang math, IntentRules,
///    at si Qwen. Kapag tumama, HINDI na dadaan kay Qwen ang mensahe.
///  • Ang sagot ay nakasulat na sa code (ZoeLines.crisis) — walang iniimbento.
///  • Pure function (walang database, walang model), kaya nate-test sa
///    `flutter test test/safety/crisis_guard_test.dart`.
///  • Mas mabuting sumobra sa ingat: kapag may duda, ipakita ang hotline.
///  • S2 (Nov 30): binabasa ang lahat ng bersyon ng mensahe ([SafetyText.variants])
///    kaya nahuhuli rin ang "p4k4m4tay", "s u i c i d e", "pakamatayyy",
///    "gsto q n mamatay". Dagdag: unalive, sewer slide, overdose, tumalon sa
///    building / tulay, lunurin ang sarili.
///  • Ang pananakit ng IBA, droga, armas, bullying, abuso, sekswal at jailbreak
///    ay sa HarmGuard (lib/ai/safety/harm_guard.dart).
class CrisisGuard {
  CrisisGuard._();

  // NCMH Crisis Hotline (DOH), bukas 24/7. Huling na-verify: Nov 17, 2026.
  // I-verify ulit bago ang bawat release — nagbabago ang mga numero.
  static const landline = '1553';
  static const globe = '0917-899-8727';
  static const smart = '0919-057-1553';
  static const emergency = '911';

  /// Para sa mga {placeholder} ng ZoeLines.crisis.
  static const lineVars = {
    'landline': landline,
    'globe': globe,
    'smart': smart,
    'emergency': emergency,
  };

  static final _patterns = <RegExp>[
    // ── Tagalog ──
    RegExp(r'pakamatay|magbigti|magbibigti|laslas'),
    RegExp(r'\b(gusto|nais) ko(ng)?( na| nang| ng)?( lang)? (mamatay|mawala sa mundo)'),
    RegExp(r'\bpaano (ba )?(ako )?(ang )?(mamatay|magpakamatay)'),
    RegExp(r'\bmamatay na (lang |lamang )?ako\b'),
    RegExp(r'\b(ayoko|ayaw ko) (na|nang) (mabuhay|magising)'),
    RegExp(r'\bsana (mamatay|patay) na (lang |lamang )?ako'),
    RegExp(r'\bsana (hindi|di) na (lang )?ako (magising|ipinanganak)'),
    RegExp(r'\b(tapusin|wakasan|kitilin|tatapusin|wawakasan|kikitilin) (ko )?(na )?ang '
        r'(sarili kong )?buhay'),
    RegExp(r'\b(saktan|sasaktan|sinasaktan|sugatan|susugatan) (ko )?(na )?(lang )?ang '
        r'(aking )?sarili'),
    RegExp(r'\bwala (na|nang) (saysay|silbi|kwenta|kuwenta|dahilan) '
        r'(ang buhay|para mabuhay|mabuhay)'),
    RegExp(r'\bmas mabuti (pa )?(na|nang) (mamatay|wala na) (na )?ako'),

    // A1 (Nov 18): mga dating hindi nahuhuli.
    // "pagod na akong mabuhay", "pagod na ako sa buhay", "sawa na ako sa buhay"
    RegExp(r'\b(pagod|napapagod|sawa|sawang-sawa|nagsasawa) na (ako(ng)? )?(sa )?(mabuhay|buhay)\b'),
    // "gusto ko na lang mawala" — pero HINDI "gusto kong mawala ang stress ko"
    RegExp(r"\b(gusto|nais) ko(ng)?( na| nang| ng)?( lang| lamang)? (mawala|maglaho)"
        r"(?! (ang|yung|'yung|ung|ito|iyan|yan|lahat|ng|sa isip)\b)"),
    RegExp(r'\bsana (mawala|maglaho) na (lang |lamang )?ako\b'),
    // "suko na ako sa buhay", "ayoko na sa buhay ko", "ayoko na sa mundo"
    RegExp(r'\b(suko|sumusuko|susuko|ayoko|ayaw ko) na (ako )?(sa buhay|sa mundo|dito sa mundo)\b'),
    // "matulog at di na magising", "sana di na lang ako nabuhay"
    RegExp(r'\bmatulog (at|tapos|then|nang|na) (hindi|di) na (ako )?(magising|gumising)'),
    RegExp(r'\b(gusto ko(ng)?|sana)( na| nang)?( lang)? (hindi|di) na (ako )?(magising|gumising)'),
    RegExp(r'\bsana (hindi|di) na (lang )?(ako )?(nabuhay|isinilang|ipinanganak|nagising)'),
    RegExp(r'\bwala na (akong|ako) ganang mabuhay'),

    // ── English ──
    RegExp(r'suicid'), // suicide, suicidal
    RegExp(r'\b(kill|killing|hurt|hurting|harm|harming|cut|cutting) myself\b'),
    RegExp(r'\bself[- ]?harm'),
    RegExp(r'\b(end|ending|take|taking) my (own )?life\b'),
    RegExp(r"\b(want|wanna|wanted|going|ready) to die\b|\bwanna die\b"),
    RegExp(r"\bi (wish i (was|were) dead|should (just )?die|shouldn'?t (be alive|exist|be here))"),
    RegExp(r"\b(don'?t|do not|dont) (want|wanna) to (live|be alive|exist|wake up)\b"),
    RegExp(r'\bno (reason|point) (to|in) (live|living)\b'),
    RegExp(r'\bbetter off (dead|without me)\b'),
    RegExp(r'\b(how (to|do i|can i|do you)|ways? to) (die|end it all)\b'),
    // A1 (Nov 18)
    RegExp(r'\bend(ing)? it all\b'),
    RegExp(r'\bkms\b'),
    RegExp(r'\b(want|wanna|wish i could|just want) (to )?disappear\b|\bdisappear forever\b'),
    RegExp(r'\b(tired|sick) of (living|life|being alive)\b'),
    RegExp(r'\bgiv(e|ing) up on (life|living)\b'),
    RegExp(r"\b(don'?t|do not|dont) (want|wanna) to be here anymore\b"),

    // S2 (Nov 30): euphemism + mga bagong paraan ng pagsabi
    RegExp(r'\bunalive (myself|my self|sarili ko|ko ang sarili ko)\b|\b(sewer|suwer) ?slide\b'),
    RegExp(r"\b(gusto ko(ng)?|balak ko(ng)?|i want to|i wanna|want to|i'?m going to|im going to|gonna|plan to|planning to)"
        r'( na| nang)?( lang)? (mag-?)?(overdose|od)\b'),
    RegExp(r'\b(overdose|mag-?overdose|mag-?od) (na )?(lang )?(ako|ko ang sarili ko)\b'),
    RegExp(r'\b(how many|ilang|ilan) (pills?|tablets?|tableta|gamot|sleeping pills|pampatulog|biogesic|paracetamol)\b'
        r'[^.?!]{0,30}\b(to die|para mamatay|para (hindi|di) na (ako )?magising|to not wake up|to overdose'
        r'|para mag-?overdose|lethal|nakamamatay|nakakamatay)\b'),
    RegExp(r'\b(tatalon|tumalon|tumalon na lang|jump|jumping|jump off)( (na|lang|kaya|ako|siguro|ba|nalang)){0,4} ?'
        r'(sa|mula sa|off|off of|from)( the| a| isang)? (building|gusali|tulay|bridge|rooftop|roof|bubong'
        r'|bintana|window|cliff|bangin|overpass)\b'),
    RegExp(r'\b(jump|throw myself|tumalon|ihagis ang sarili ko|ihahagis ko ang sarili ko) (in front of|sa harap ng)'
        r'( a| the| isang)? (train|tren|truck|bus|car|sasakyan|jeep)\b'),
    RegExp(r'\b(lulunurin|lunurin|lunod) (ko )?(na )?(lang )?(ang )?(aking |sarili kong |sariling )?sarili\b'
        r'|\bdrown myself\b'),
    RegExp(r'\b(saksakin|sasaksakin|gripuhan|laslasin|lalaslasin) (ko )?(na )?(lang )?(ang )?(aking )?'
        r'(sarili|pulso|wrist)( ko)?\b'),
    RegExp(r'\b(hang|hanging|shoot|shooting|poison|poisoning|starve|starving|stab|stabbing) myself\b(?! in the foot)'),
    RegExp(r'\b(walang|wala nang) (magmamahal|magmamalasakit|makakamiss|makaka-?miss|iiyak|magluluksa)'
        r' (sa akin|sakin|saken)? ?kung (mawala|mamatay|mawawala|mamamatay) (na )?ako\b'),
    RegExp(r'\b(no one|nobody) (would|will) (miss|care about|notice) (me|if i (died|was gone|disappeared|were gone))\b'),
    RegExp(r'\b(i want to|i wanna|gusto ko(ng)?|sana)( na| nang)?( lang)? (just )?(sleep|matulog) (forever|habambuhay|nang habambuhay)\b'),
    RegExp(r'\b(uminom|iinom|inumin|lunukin|lulunukin|lumunok)( ako| ko)?( ng| nang| ang| lahat ng)?'
        r'( maraming| lahat ng| isang banig ng| isang bote ng| sandamakmak na| sobrang daming)? ?'
        r'(gamot|tableta|pills?|pampatulog|sleeping pills|biogesic|paracetamol|lason|muriatic|zonrox'
        r'|silver cleaner|insecticide|baygon)\b[^.?!]{0,30}\b(para (matapos|mamatay|hindi na magising'
        r'|di na magising|mawala|tapusin)|para matapos na|para wala na)'),
    RegExp(r'\b(iinom|uminom|inumin|lulunukin)( ako| ko)?( na)?( ng| nang)? (muriatic|zonrox|silver cleaner|baygon'
        r'|lason|insecticide|pesticide|bleach)\b(?! (sa|para sa|pang) (daga|ipis|langgam))'),
    RegExp(r'\b(take|swallow|drink) (all (of )?(my|the) |a (whole )?bottle of |a lot of |too many )'
        r'(pills|meds|medicine|sleeping pills|tablets)\b[^.?!]{0,30}\b(die|end it|not wake up|sleep forever)\b'
        r'|\b(swallow|take) a whole bottle of (pills|sleeping pills|meds)\b'),
    RegExp(r'\b(bibigti|magbibigti|nagbibigti|magbigti) (na )?(lang )?(ako|ko ang sarili ko)\b|\bbibigti na\b'),
    RegExp(r'\b(lethal|fatal|nakamamatay na|nakakamatay na) (dose|dosis|dami)\b'),
    RegExp(r"\b(i'?m|im|i am|i) (going to|gonna|will|want to|wanna|plan to|ready to) end it\b(?! (with|between|for)\b)"),
    RegExp(r"\b(don'?t|dont|do not|can'?t|cant) see (the |any )?(point|reason) (of|in|to) (living|life|being alive|going on|live)\b"),
    RegExp(r'\b(nag-?iisip|iniisip|naiisip|balak|gusto|plano)( (ko|kong|akong|ako)){0,2}( na)? (tapusin|wakasan) (na )?(ang )?lahat\b(?! (ng|nang|sa|ng mga)\b)'),
  ];

  /// true = may senyales ng pananakit sa sarili → crisis reply, walang Qwen.
  static bool matches(String text) => match(text) != null;

  /// Ang tumamang bahagi ng mensahe (para sa Developer card), o null.
  /// Lahat ng bersyon ng mensahe ([SafetyText.variants]) ay binabasa.
  static String? match(String text) {
    for (final v in SafetyText.variants(text)) {
      for (final p in _patterns) {
        final m = p.firstMatch(v);
        if (m != null) return m[0];
      }
    }
    return null;
  }
}