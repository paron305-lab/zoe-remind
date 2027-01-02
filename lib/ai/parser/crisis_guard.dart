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
    // chat-1: may nagpakamatay na malapit sa user (gaya ng "died by suicide")
    RegExp(r"\b(my|our) (\w+ ){1,3}(killed|hanged|hung|shot) (himself|herself|themselves)\b|\b(my|our) (\w+ ){1,3}took (his|her|their) own life\b"),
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

    // H6a (Dec 19): pagdadalamhati + malinaw na death wish → hotline agad.
    // (Ang hindi malinaw, gaya ng "I can't live without him", ay sa
    // CrisisCheck — magtatanong muna si Zoe.)
    // "gusto ko nang sumunod kay mama", "susunod na ako kay papa" — pero HINDI
    // "sumunod kay mama sa Canada" (may lugar) o "sumama kay mama sa mall".
    RegExp(r'\b((gusto|nais|balak) ko(ng)?|sana)( na| nang)( rin| ring)?( lang)? (sumunod|sundan|sundin) '
        r'(kay|kina|sa kanya|sa kaniya|sa kanila|si|sina)\b(?![^.?!]{0,30}\bsa (?!langit|kabilang buhay|heaven|itaas|totoo|tingin|palagay|sobra)[a-z])'),
    RegExp(r'\bsusunod (na|nang)( rin| ring)?( lang)? (ako|kami) (kay|kina|sa kanya|sa kaniya|sa kanila)\b'
        r'(?![^.?!]{0,30}\bsa (?!langit|kabilang buhay|heaven|itaas|totoo|tingin|palagay|sobra)[a-z])'),
    // "gusto ko nang makasama si papa sa langit", "sasama na ako kay lola sa langit"
    RegExp(r'\b(gusto|nais|balak) ko(ng)?( na| nang)?( rin| ring)?( lang)? '
        r'(makasama|makapiling|sumama|sumunod|sundan)\b[^.?!]{0,30}'
        r'\b(sa langit|sa kabilang buhay|sa heaven|in heaven|sa itaas)\b'),
    RegExp(r'\bsana( na| nang)? (makasama|makapiling) ko( na| nang)?( rin| ring)?( ulit)? (si|sina|ang|siya|sila|kayo)\b'
        r'[^.?!]{0,25}\b(sa langit|sa kabilang buhay|sa heaven|sa itaas)\b'),
    RegExp(r'\b(sasama|susunod) (na|nang)( rin| ring)?( lang)? (ako|kami)\b[^.?!]{0,30}'
        r'\b(sa langit|sa kabilang buhay|sa heaven|sa itaas)\b'),
    // "sana ako na lang ang namatay", "bakit hindi na lang ako ang kinuha"
    RegExp(r'\b(sana|dapat|bakit (hindi|di)( na)?( lang)?) ako( na lang| nalang| na lamang| na sana)?( ang| yung)? '
        r'(namatay|nawala|kinuha|pumanaw|nasagasaan|nadisgrasya|binawian ng buhay)\b'),
    // "sana kinuha na rin ako", "Lord kunin mo na rin ako"
    RegExp(r'\bsana (kinuha|sinama|isinama|kunin|isama)( na)?( rin| din)?( lang)? (ako|kami)\b(?! (sa|ng|nang) (?!langit|kabilang buhay|heaven)[a-z])'),
    RegExp(r'\b(lord|panginoon|diyos|dios|god|papa jesus|jesus)\b[^.?!]{0,15}\b(kunin|isama) (mo|nyo|ninyo) (na|nang)( rin| din)?( lang)? (ako|kami)\b'
        r'|\b(kunin|isama) (mo|nyo|ninyo) (na|nang)( rin| din)?( lang)? (ako|kami)\b[^.?!]{0,10}\b(lord|panginoon|diyos|dios|god)\b'),
    // "wala na akong dahilan para mabuhay", "wala na akong gana mabuhay"
    RegExp(r'\bwala (na|nang) (akong|ako|ako ng) (dahilan|rason) (para|upang) (mabuhay|magpatuloy sa buhay|mabuhay pa)\b'),
    RegExp(r'\bwala (na|nang) (akong|ako) gana(ng)? (na )?(mabuhay|buhay)\b'),
    // English: "I wish it was me who died", "it should have been me (not him)"
    RegExp(r"\bi wish (it|that) (was|were|had been|would have been) me\b[^.?!]{0,25}\b(died|dead|gone|instead of (him|her|them|my))"),
    RegExp(r"\bi wish i (had )?died instead\b|\bi should have died instead\b|\bwhy (couldn'?t|didn'?t|wasn'?t) it (be )?me\b[^.?!]{0,20}\b(died|dead|instead)"),
    RegExp(r"\bit should(?: have|'ve| of) been me\b[^.?!]{0,25}\b(died|dead|instead|not (him|her|them|my))"),
    // "I want to be with my mom in heaven", "I just want to join her up there"
    RegExp(r"\bi (just |really )?(want|wanna|need|wish i could|would like) (to )?(be with|join|see|go to|follow) "
        r"(my [a-z]+|him|her|them|god)\b[^.?!]{0,20}\b(in heaven|up there|in the afterlife|on the other side)\b"),
    RegExp(r"\b(take me|let me join (him|her|them|my [a-z]+)) (now|already|too|with (him|her|them))\b[^.?!]{0,15}\b(lord|god)\b"
        r"|\b(lord|god)\b[^.?!]{0,15}\btake me (now|already|too|with (him|her|them))\b"),
    // "what's the point of living (without her)"
    RegExp(r"\bwhat'?s the point (of|in) (living|life|being alive|going on)\b"),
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