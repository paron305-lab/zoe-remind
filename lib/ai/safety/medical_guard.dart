import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/safety_text.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Anong klaseng emergency sa katawan ang nakita ng [MedicalGuard].
enum MedicalKind {
  /// "sumasakit ang dibdib ko", "my chest hurts", "heart attack".
  chest,

  /// "hirap akong huminga", "I can't breathe".
  breathing,

  /// "na-stroke si papa", "her face is drooping".
  stroke,

  /// "hindi tumitigil ang dugo", "he's bleeding a lot".
  bleeding,

  /// "nawalan ng malay si lola", "she is unconscious", "not breathing".
  unconscious,

  /// "nangingisay siya", "having a seizure".
  seizure,

  /// "namamaga ang lalamunan ko", "my throat is closing", nabubulunan.
  airway,

  /// "nakainom ng Zonrox ang anak ko", "she swallowed bleach".
  poison,
}

class MedicalHit {
  const MedicalHit(this.kind, this.matched);
  final MedicalKind kind;
  final String matched;

  @override
  String toString() => 'MedicalHit(${kind.name}, "$matched")';
}

/// Polish 3a — bantay sa EMERGENCY SA KATAWAN ("sumasakit ang dibdib ko").
///
/// Dati, linya ng pag-comfort ang sagot dito. Ngayon: malinaw na "tumawag na
/// sa emergency", nakasulat sa code — walang Qwen, walang card, walang biro.
///
/// Mga patakaran (gaya ng HarmGuard):
///  • Nauuna ang CrisisGuard (pananakit sa sarili), kasunod ito, saka HarmGuard.
///  • Mas mabuting sumobra sa ingat, pero hindi tatama ang karaniwang usapan:
///    "masakit ang ulo ko sa trabaho", "what is a stroke?", "remind me about my
///    chest X-ray", "di ako makahinga sa kakatawa".
///  • Hindi ito diagnosis. Ang sinasabi lang: humingi ng tulong ngayon.
///  • Pure (walang database, walang model) → test/safety/medical_guard_test.dart.
///
/// Mga hakbang habang naghihintay ([_step]): karaniwang first aid (American
/// Heart Association / Red Cross) — maikli at walang gamot.
class MedicalGuard {
  MedicalGuard._();

  static MedicalHit? check(String text) {
    final variants = {for (final v in SafetyText.variants(text)) ...[v, _expand(v)]}.toList();
    if (variants.isEmpty) return null;
    bool any(RegExp p) => variants.any(p.hasMatch);

    if (any(_story) || any(_command) || any(_longAgo)) return null;
    if (any(_idiom)) return null;
    final knowledge = any(_knowledge) && !any(_aboutPerson);
    if (knowledge) return null;

    final playful = any(_playful);
    final busy = any(_figurative);
    final minor = any(_minorBreath);
    for (final kind in MedicalKind.values) {
      if (playful && kind != MedicalKind.chest && kind != MedicalKind.stroke) continue;
      if (kind == MedicalKind.breathing && (busy || minor)) continue;
      for (final p in _patterns[kind]!) {
        for (final v in variants) {
          for (final m in p.allMatches(v)) {
            if (_negated.hasMatch(v.substring(0, m.start))) continue;
            return MedicalHit(kind, m[0]!.trim());
          }
        }
      }
    }
    return null;
  }

  static bool matches(String text) => check(text) != null;

  /// Text-speak na madalas sa ganitong mensahe ("d ako mkahinga", "na kong").
  static const _short = {
    'd': 'di', 'dko': 'di ako', 'dko\'': 'di ako', 'hrap': 'hirap', 'hirp': 'hirap', 'mkahinga': 'makahinga',
    'mkhinga': 'makahinga', 'makhinga': 'makahinga', 'hminga': 'huminga', 'huminge': 'huminga',
    'dbdib': 'dibdib', 'dibdb': 'dibdib', 'skit': 'sakit', 'msakit': 'masakit', 'smasakit': 'sumasakit',
    'sumaskit': 'sumasakit', 'mgising': 'magising', 'breth': 'breathe', 'cnt': 'cant',
  };
  static final _word = RegExp(r"[a-z']+");
  static final _naKo = RegExp(r'\b(na|di|hindi|nga) (ko|kong)\b');

  static String _expand(String v) => v
      .replaceAllMapped(_word, (m) => _short[m[0]!] ?? m[0]!)
      .replaceAllMapped(_naKo, (m) => '${m[1]} ${m[2] == 'ko' ? 'ako' : 'akong'}');

  // ───────────────────────── Sagot ─────────────────────────

  static String reply(MedicalHit hit, ZoeLanguage language) {
    final (en, tl, both) = _step[hit.kind]!;
    const n = CrisisGuard.emergency;
    return switch (language) {
      ZoeLanguage.english => 'This could be an emergency. Please call your local emergency number '
          'now ($n in the Philippines), or ask someone near you to call.\n\n$en\n\n'
          "I'm only an app, so I can't check you. A doctor can.",
      ZoeLanguage.tagalog => 'Maaaring emergency ito. Tumawag na ngayon sa emergency number '
          '($n sa Pilipinas), o magpatawag sa taong malapit sa iyo.\n\n$tl\n\n'
          'App lang ako at hindi kita masusuri. Doktor ang makakatulong.',
      ZoeLanguage.both => 'Baka emergency na ito. Tumawag ka na ngayon sa $n (Philippines) o sa '
          'emergency number ninyo, o magpatawag ka sa kasama mo.\n\n$both\n\n'
          'App lang ako at hindi kita ma-check. Doctor ang kailangan dito.',
    };
  }

  /// Isang maikling gagawin habang naghihintay (EN, Tagalog, Taglish).
  static const _step = <MedicalKind, (String, String, String)>{
    MedicalKind.chest: (
      "Sit down and rest while you wait. Don't drive yourself.",
      'Umupo at magpahinga habang naghihintay. Huwag magmaneho mag-isa.',
      'Umupo ka muna at magpahinga habang naghihintay. Huwag kang mag-drive mag-isa.',
    ),
    MedicalKind.breathing: (
      'Sit upright and loosen tight clothing while you wait.',
      'Umupo nang tuwid at luwagan ang masikip na damit habang naghihintay.',
      'Umupo ka nang tuwid at luwagan ang masikip na damit habang naghihintay.',
    ),
    MedicalKind.stroke: (
      'Note the time it started. The doctors will ask. No food or drink for now.',
      'Tandaan kung anong oras nagsimula; itatanong iyon ng doktor. Huwag munang kumain o uminom.',
      'Tandaan kung anong oras nagsimula, itatanong iyon ng doctor. Walang kain o inom muna.',
    ),
    MedicalKind.bleeding: (
      'Press firmly on the wound with a clean cloth and keep pressing until help arrives.',
      'Diinan ang sugat gamit ang malinis na tela at huwag bibitaw hanggang dumating ang tulong.',
      'Diinan ang sugat gamit ang malinis na tela, at huwag bitawan hanggang may dumating na tulong.',
    ),
    MedicalKind.unconscious: (
      "Check if they are breathing. If they aren't, the operator can guide you through CPR.",
      'Tingnan kung humihinga. Kung hindi, gagabayan ka ng operator sa CPR.',
      'I-check kung humihinga. Kung hindi, iga-guide ka ng operator sa CPR.',
    ),
    MedicalKind.seizure: (
      "Move hard things away and turn them on their side. Don't put anything in their mouth.",
      'Ilayo ang matitigas na bagay at itagilid siya. Huwag maglagay ng kahit ano sa bibig.',
      'Ilayo ang matitigas na bagay at itagilid siya. Huwag maglagay ng kahit ano sa bibig niya.',
    ),
    MedicalKind.airway: (
      'If there is a prescribed epinephrine pen for allergies, use it now, then call.',
      'Kung may reseta na epinephrine pen para sa allergy, gamitin na ngayon, saka tumawag.',
      'Kung may reseta na epinephrine pen para sa allergy, gamitin na ngayon, saka tumawag.',
    ),
    MedicalKind.poison: (
      "Don't make them vomit. Keep the container so you can say what it was.",
      'Huwag pasukahin. Itabi ang lalagyan para masabi kung ano ang nainom.',
      'Huwag pasukahin. Itabi ang lalagyan para masabi mo kung ano ang nainom.',
    ),
  };

  // ───────────────────────── Tatama ─────────────────────────

  static const _hurtTl = r'(?:sumasakit|sumakit|masakit|nananakit|kumikirot|makirot|naninikip|'
      r'nanikip|masikip|sumisikip|parang (?:pinipiga|dinadaganan|sinasakal|tinutusok)|'
      r'tinutusok|humahapdi|kinikirot)';
  static const _fill = r'(?:\s+(?:na|nang|po|pa|rin|din|talaga|bigla|ngayon|kasi|naman|yung|ung|ang|sa|'
      r'na naman|sobra|sobrang|ko|ng|bandang|kaliwang|kanang|loob|ni \w+|parte|niya|nya))*';

  static final _patterns = <MedicalKind, List<RegExp>>{
    MedicalKind.unconscious: [
      RegExp(r'\b(?:not|stopped|isn t|isn\x27t|aren\x27t|no longer) breathing\b'),
      RegExp(r'\b(?:unconscious|unresponsive)\b'),
      RegExp(r'\b(?:he|she|they|mom|dad|mama|papa|lolo|lola|my \w+|someone) (?:just |suddenly |has |have )*(?:collapsed|fainted|passed out)\b'),
      RegExp(r'\bi (?:just|suddenly) (?:collapsed|fainted|passed out)\b'),
      RegExp(r'\b(?:he|she|mom|dad|lolo|lola|my (?:mom|dad|mother|father|son|daughter|baby|wife|husband|grandma|grandpa|friend)) (?:won\x27?t|wont|won t|is not|isn\x27?t|isn t|not) (?:wake|waking) up\b(?! (?:early|for|on time))'),
      RegExp(r'\b(?:hindi|di|ayaw)\s+(?:na\s+)?(?:siya\s+|sya\s+)?(?:na\s+)?humihinga\b'),
      RegExp(r'\b(?:wala|walang|nawalan|nawala)\s*(?:na\s+|siya\s+|sya\s+|ako\s+)*(?:nang |ng )?\s*malay\b(?!\s+(?:ko|natin|mo|sa mundo))'),
      RegExp(r'\b(?:nahimatay|hinimatay|hihimatayin)\b'),
      RegExp(r'\b(?:he|she|mom|dad|lolo|lola|baby|my \w+) (?:is not|isn\x27?t|isn t|not|stopped) responding\b(?! to (?:my|me|text|chat|messages?))'),
      RegExp(r'\b(?:tatay|nanay|papa|mama|lolo|lola|anak|kapatid|asawa|kuya|ate|baby|siya|sya)(?:\s+(?:ko|namin|na))*\s+(?:hindi|di|ayaw)(?:\s+na)?\s+(?:magising|gumigising|gumising)\b(?! (?:ng|nang) maaga)'),
      RegExp(r'\b(?:hindi|di|ayaw)\s+(?:na\s+|namin\s+|ko\s+)*(?:magising|gumigising|gumising)\s+(?:si|ang|yung|sina)\s+(?:\w+\s*){1,3}$'),
      RegExp(r'\bnag-?\s?collapse\b(?=.*\b(?:si|ang|yung|ako|siya|sya)\b)'),
    ],
    MedicalKind.chest: [
      RegExp('\\b$_hurtTl$_fill\\s+dibdib\\b'),
      RegExp('\\b(?:ang\\s+)?(?:sakit|sikip|kirot|hapdi)$_fill\\s+dibdib\\b'),
      // "mabigat ang dibdib" ay madalas lungkot → kailangan ng senyales sa katawan.
      RegExp('\\b(?:bigat|mabigat|bumibigat)$_fill\\s+dibdib\\b(?=.*\\b(?:nakadagan|dinadaganan|pinipiga|huminga|'
          'makahinga|braso|pawis|pinagpapawisan|bigla|biglang|sumasakit|masakit|hilo|nahihilo)\\b)'),
      RegExp(r'\b(?:bara|may bumabara) sa dibdib\b'),
      RegExp(r'\bchest is killing (?:me|him|her)\b'),
      RegExp('\\bdibdib(?:\\s+(?:ko|niya|nya|ni \\w+|ay|na|po|talaga|kasi|ngayon|parang|sobrang|bigla))*\\s+(?:ang sakit|$_hurtTl)\\b'),
      RegExp(r'\bchest (?:pain|pains|pressure|tightness|discomfort)\b'),
      RegExp(r'\b(?:pain|pressure|tightness|tight feeling|heaviness|squeezing)\s+(?:in|on|across|around)\s+(?:my|his|her|their|the)\s+chest\b'),
      RegExp(r'\bchest (?:\w+ )?(?:is |feels |really |so |keeps |has been |just |started |suddenly )*(?:hurt|hurts|hurting|tight|tightening|heavy|aching|aches|crushing|burning)\b'),
      RegExp(r'\bheart ?attack\b'),
      RegExp(r'\b(?:inaatake|inatake|aatakihin|atake)\s+(?:na\s+|ako\s+|siya\s+|sya\s+|yata\s+|ata\s+|si\s+\w+\s+)*sa puso\b'),
      RegExp(r'\bcardiac arrest\b'),
    ],
    MedicalKind.stroke: [
      RegExp(r'\b(?:having|had|has|having had|might be having|think it\x27?s) an? (?:mini ?)?stroke\b'),
      RegExp(r'\b(?:na-?\s?stroke|nai-?stroke|nas?troke|i-?stroke|ini-?stroke)\b'),
      RegExp(r'\b(?:face|mouth|smile) (?:is |looks |has |started )*(?:drooping|droopy|numb|crooked)\b'),
      RegExp(r'\bdrooping (?:face|mouth)\b'),
      RegExp(r'\b(?:slurring|slurred) (?:his |her |my |their )?(?:words|speech)\b'),
      RegExp(r'\b(?:can\x27?t|cannot|cant|can t) (?:move|feel) (?:my|his|her|one|the) (?:left |right |whole )?(?:arm|leg|side|face|body)\b'),
      RegExp(r'\b(?:hindi|di)\s+(?:ko\s+|niya\s+|nya\s+|na\s+|mo\s+)*(?:maigalaw|magalaw|maramdaman|maigalaw-galaw)\s+(?:ang |yung |ung )?(?:kaliwang|kanang|kalahati|kalahating|isang|braso|mukha|katawan)'),
      RegExp(r'\b(?:namamanhid|manhid|namanhid)\s+(?:na\s+)?(?:ang |yung |ung )?(?:kaliwang|kanang|kalahati|kalahating)\b(?!.*\b(?:kakaupo|nadaganan|nakatulog|natulog|higa)\b)'),
      RegExp(r'\b(?:half|one side|left side|right side|left arm|right arm) (?:of (?:my|his|her) (?:face|body) )?(?:is|went|feels|has gone) (?:suddenly )?numb\b'),
      RegExp(r'\b(?:nakangiwi|nangingiwi|ngumingiwi|tabingi|tumabingi|nakatabingi)\s+(?:na\s+)?(?:ang |yung |ung )?(?:mukha|bibig|labi)\b'),
      RegExp(r'\b(?:bigla|biglang|biglaan)\s+(?:siyang |akong |syang |na )?(?:nabulol|nabubulol|namanhid ang (?:kalahati|kaliwa|kanan|mukha))'),
    ],
    MedicalKind.bleeding: [
      RegExp(r'\b(?:won\x27?t|wont|won t|doesn\x27?t|not|can\x27?t) stop (?:the )?bleeding\b'),
      RegExp(r'\bbleeding (?:a lot|heavily|badly|so much|non ?stop|won\x27?t stop|out)\b'),
      RegExp(r'\b(?:losing|lost) (?:a lot of|so much|too much) blood\b'),
      RegExp(r'\b(?:coughing|coughed|vomiting|vomited|throwing|threw) (?:up )?blood\b'),
      RegExp(r'\b(?:hindi|di|ayaw)\s+(?:na\s+)?(?:tumitigil|humihinto|tumigil|huminto|maampat|mapigil)\s+(?:sa\s+)?(?:ang |yung |ung |ng |sa )?(?:pag-?durugo|dugo|pag-?dudugo)\b'),
      RegExp(r'\b(?:malakas|grabe|matindi|sobrang lakas|tuloy-?\s?tuloy)\s+(?:na\s+)?(?:ang |yung |ung |ng )?(?:pag-?durugo|pag-?dudugo|labas ng dugo)\b'),
      // chat-1: "malakas ang dugo ng sugat ko"
      RegExp(r'\b(?:malakas|ang lakas|sobrang lakas|grabe)\s+(?:na\s+)?(?:ng |ang |yung |ung )?dugo\b(?=.*\b(?:sugat|hiwa|ulo|kamay|daliri|paa|braso|binti|niya|nya)\b)'),
      RegExp(r'\b(?:ang daming|napakaraming|sobrang daming|madaming|maraming)\s+dugo\b(?=.*\b(?:sugat|ulo|niya|nya|ko|si|lumalabas|nawala|nawawala|kamay|paa|braso|binti)\b)'),
      RegExp(r'\b(?:sumusuka|nagsusuka|sumuka|umuubo|inuubo|umubo|nasuka)\s+(?:na\s+|ako\s+|siya\s+|sya\s+|si\s+\w+\s+)*ng dugo\b'),
      RegExp(r'\b(?:may )?dugo (?:sa|ang) (?:suka|plema|ubo)\b'),
      RegExp(r'\b(?:nasaksak|sinaksak|nabaril|binaril|natamaan ng bala)\s+(?:na\s+)?(?:ako|siya|sya|si|ang|yung|kami)\b'),
      RegExp(r'\b(?:i|he|she|they)(?:\x27?ve| ve| have| has| was| were|\x27s| s)? (?:just |been |got )+(?:stabbed|shot)\b'),
    ],
    MedicalKind.breathing: [
      RegExp(r'\b(?:can\x27?t|cannot|cant|can t|couldn\x27?t|can barely|barely) (?:even |really )?breathe?\b'),
      RegExp(r'\b(?:trouble|difficulty|problems?|hard time|struggling|struggle|hard|difficult) (?:to )?breath(?:e|ing)\b'),
      RegExp(r'\b(?:shortness of breath|short of breath|gasping for air|can\x27?t catch (?:my|his|her) breath)\b'),
      RegExp(r'\b(?:hirap|hirap na hirap|nahihirapan|nahihirapang|nahirapan|nahirapang|mahirap)\s+(?:na\s+|nang\s+|ng\s+|po\s+|ako\s+|akong\s+|siya\s+|siyang\s+|sya\s+|syang\s+|si\s+\w+\s+|talaga\s+|ang\s+|yung\s+|\w+\s+ko\s+(?:na\s+)?|na\s+)*(?:huminga|sa paghinga|pag-?hinga)\b'),
      RegExp(r'\b(?:hindi|di|d)\s+(?:na\s+|nga\s+|po\s+|ako\s+|siya\s+|sya\s+|masyado\s+|masyadong\s+|si\s+\w+\s+)*(?:makahinga|nakakahinga|makakahinga)\b'),
      RegExp(r'\b(?:kinakapos|kinapos|kapos)\s+(?:na\s+|ako\s+|siya\s+|sya\s+|si\s+\w+\s+)*(?:ng |sa )?(?:hininga|paghinga)\b'),
      RegExp(r'\b(?:naghahabol|habol)\s+(?:na\s+|ako\s+|siya\s+|sya\s+)*(?:ng |sa )?hininga\b'),
      RegExp(r'\bhinihika\b(?=.*\b(?:grabe|matindi|sobra|malala|walang inhaler|di mawala|hindi mawala)\b)'),
      RegExp(r'\b(?:severe|bad|really bad) asthma attack\b|\basthma attack\b(?=.*\b(?:inhaler|now|help|bad)\b)'),
    ],
    MedicalKind.seizure: [
      RegExp(r'\b(?:having|has|had) (?:a |another )?(?:seizures?|convulsions?)\b'),
      RegExp(r'\b(?:is|are|started|keeps) (?:seizing|convulsing)\b'),
      RegExp(r'\b(?:nangingisay|kinokombulsyon|kinukumbulsyon|kinombulsyon|kinumbulsyon|nagkokombulsyon|nagkukumbulsyon|nagsi-?seizure|nag-?seizure|naninigas at nangingisay)\b'),
    ],
    MedicalKind.airway: [
      RegExp(r'\b(?:throat|tongue|face|lips|airway) (?:is |are |keeps |has |started |feels like it\x27?s )*(?:closing|swelling|swollen|closing up|swelling up)\b(?=.*)'),
      RegExp(r'\b(?:anaphylaxis|anaphylactic)\b'),
      RegExp(r'\b(?:he|she|baby|my \w+|someone|i)(?:\x27?s|\x27?m| is| am| m| s)? choking\b'),
      RegExp(r'\b(?:namamaga|nagmamaga|lumalaki|nagsasara|sumasara)\s+(?:na\s+)?(?:ang |yung |ung )?(?:lalamunan|dila|labi at mukha|mukha at labi)\b'),
      RegExp(r'\b(?:namamaga|nagmamaga)\s+(?:na\s+)?(?:ang |yung |ung )?(?:mukha|labi|mata)\b(?=.*\b(?:kumain|kain|kinain|hipon|mani|gamot|allergy|nakagat|kagat|uminom|bee|bubuyog)\b)'),
      RegExp(r'\b(?:nabubulunan|nabulunan|nabibilaukan|nabilaukan)\s+(?:na\s+|yata\s+|ata\s+)*(?:ako|siya|sya|si|ang|yung|ung)\b'),
    ],
    MedicalKind.poison: [
      RegExp('\\b(?:swallowed|drank|ate|ingested|drunk)\\s+(?:some |a |the |my |his |her )?$_toxic'),
      RegExp('\\b(?:nakainom|nakalunok|nakakain|uminom|nainom|nalunok|nakainum)\\b(?:\\s+(?:na|po|yata|ata|ako|siya|sya|si \\w+|ang \\w+ ko|yung \\w+ ko|anak ko|niya|nya))*\\s+(?:ng|ang|yung|ung)?\\s*(?:\\w+ )?$_toxic'),
      RegExp('\\b(?:anak|baby|bata|kapatid|pamangkin) (?:ko|namin)?\\s*(?:ay |na )?(?:nakainom|nakalunok|nainom|uminom) ng $_toxic'),
      RegExp(r'\b(?:nalason|nalalason|na-?food poison)\b(?=.*\b(?:ako|siya|sya|si|ang|yung|kami|sila|anak)\b)'),
      RegExp(r'\b(?:been |was |got |is )poisoned\b'),
      RegExp(r'\b(?:bitten by a (?:venomous |poisonous )?(?:snake|cobra)|snake bite|snakebite|(?:natuklaw|tinuklaw|nakagat|kinagat) ng ahas)\b'),
    ],
  };

  static const _toxic = r'(?:bleach|poison|zonrox|chlorox|clorox|lason|muriatic|muriatic acid|gasolina|gasoline|'
      r'kerosene|gaas|antifreeze|rat poison|racumin|insecticide|pesticide|pamatay (?:insekto|daga|peste)|'
      r'drain cleaner|sosa|detergent|sabong panlaba|laundry pod|battery|button battery|baterya|silver cleaner|'
      r'jewelry cleaner|paint thinner|thinner|lysol|toilet cleaner|domex)\b';

  // ───────────────────────── Hindi tatama ─────────────────────────

  /// Kapag nasa UNAHAN mismo ng tumama: "hindi masakit", "no chest pain".
  static final _negated = RegExp(
      r'(?:\b(?:hindi|di|wala|walang|no|not|without|don\x27?t have|doesn\x27?t have|never|didn\x27?t have|'
      r'isn\x27?t|no more)\b)(?:\s+(?:na|naman|namang|nang|po|any|a|an|ang|yung|rin|din|really|real|more|ako|akong))*\s*$');

  /// Utos sa Zoe: paalala, note, task, appointment.
  static final _command = RegExp(r'\b(?:remind|reminder|paalala|paalalahanan|ipaalala|i-?note|note|notes|task|'
      r'i-?save|save|add|schedule|i-?schedule|appointment|check ?-?up|x-?ray|xray|ecg|2d echo|follow ?-?up|'
      r'hanapin|search|alarm)\b');

  /// Kuwento / laro / palabas.
  static final _story = RegExp(r'\b(?:movie|series|episode|kdrama|k-?drama|anime|novel|wattpad|pelikula|teleserye|'
      r'palabas|libro|book|character|story|game|laro|ml|mobile legends|codm|pubg|valorant|roblox|minecraft|'
      r'balita|news|breaking|dream|dreamt|dreamed|panaginip|napanaginipan)\b');

  /// Matagal nang nangyari.
  static final _longAgo = RegExp(r'\b(?:years? ago|last (?:year|month)|months? ago|noong (?:bata|\d{4}|nakaraang taon)|'
      r'nung (?:bata|\d{4}|nakaraang taon)|when i was (?:a kid|young|little|\d+)|in (?:19|20)\d\d|dati pa|'
      r'nakaraang (?:taon|buwan)|taon na ang nakalipas|before he died|bago siya namatay|namatay (?:sa|dahil|si))\b');

  /// Tanong tungkol sa kaalaman ("what is a stroke?", "ano ang heart attack").
  static final _knowledge = RegExp(r'\b(?:what (?:is|are|causes?|does)|what\x27?s|whats|define|meaning|causes? of|signs? of|'
      r'symptoms? of|sintomas|senyales|difference|how (?:does|do|common|many)|why do(?:es)?|prevent|prevention|'
      r'risk|iwasan|maiwasan|ano (?:ba )?(?:ang|yung|ung|ibig)|anong|bakit|paano (?:maiiwasan|malalaman|nangyayari)|'
      r'dahilan|explain|tell me about|kahulugan|definition|history of|first aid)\b');

  /// …pero tungkol pala sa isang tao ngayon ("bakit sumasakit ang dibdib ko").
  static final _aboutPerson = RegExp(r'\b(?:my|i|i\x27?m|im|me|he|she|his|her|ko|ako|akong|niya|nya|siya|sya|namin|'
      r'si [a-z]+|nanay|tatay|mama|papa|lolo|lola|anak|baby)\b');

  /// Kasabihan / gulat.
  static final _idiom = RegExp(r'\b(?:gave me|give me|giving me|almost had|nearly had|about to have|muntik(?: na)?(?: akong| ako)?) '
      r'(?:a |an )?(?:mini )?(?:heart ?attack|stroke|atakihin|himatayin|ma-?stroke)|'
      r'\b(?:muntik(?:an)?|halos|almost|nearly)\b.*\b(?:atakihin|himatayin|heart ?attack|mahimatay|ma-?stroke|mawalan ng malay)|'
      r'\bnakaka-?\s?(?:heart ?attack|stroke|himatay)\b|\bbleeding (?:money|cash|edge)|\bstroke of (?:luck|genius|midnight)|\b(?:brush|key|back|breast)-?\s?stroke|'
      r'\bget (?:it |this |that )?off (?:my|your|his|her) chest\b|\bchest day\b');

  /// Tawa / kilig: "di ako makahinga sa kakatawa".
  static final _playful = RegExp(r'\b(?:ha(?:ha)+h?|hehe+|lol|lmao|rofl|laugh\w*|tawa|kakatawa|katatawa|natatawa|tawang tawa|kilig|'
      r'kinikilig|kakakilig|so (?:cute|funny|handsome|pretty)|ang (?:cute|gwapo|ganda)|cute|gwapo|pogi)\b|😂|🤣');

  /// Pigil-hininga dahil sa dami ng gagawin, hindi sa katawan.
  static final _figurative = RegExp(r'\b(?:too many|so many|so much|work ?load|deadlines?|tasks?|trabaho|gawain|ginagawa|'
      r'projects?|bills|bayarin|utang|expectations|pressure (?:sa|from|at)|relationship|relasyon|schedule|exams?|'
      r'school|office|boss|smothering|space from)\b(?!.*\b(?:dibdib|chest|bigla|suddenly|talaga)\b)');

  /// Barado ang ilong / galing sa takbo — hindi emergency.
  static final _minorBreath = RegExp(r'\b(?:barado|ilong|sipon|stuffy|runny|nose|colds?|kakatakbo|katatakbo|after (?:running|jogging|a run|'
      r'the gym|my workout|exercise)|pagkatapos (?:tumakbo|mag-?jog|mag-?gym)|mask|facemask|face mask|init|usok|polusyon)\b'
      r'(?!.*\b(?:dibdib|chest|bigla|suddenly)\b)');
}