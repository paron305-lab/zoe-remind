import 'package:zoe_remind/ai/parser/repeat_parser.dart';
import 'package:zoe_remind/ai/parser/text_normalizer.dart';
import 'package:zoe_remind/ai/parser/when_parser.dart';

/// Pamagat ng reminder / task mula sa mensahe: tinatanggal ang utos, oras,
/// araw at ulit. PURE (walang database, walang Qwen).
///
///   "Zoe, remind me tomorrow at 7 PM to review my thesis" → "Review my thesis"
///   "paalala mo ako uminom ng gamot bukas ng 8 ng umaga"  → "Uminom ng gamot"
///   "remind me to take vitamins every day at 8 am"        → "Take vitamins"
///   "remind me in 10 minutes to check the oven"           → "Check the oven"
///
/// chat-1: inilipat dito mula sa ChatPreviewBrain para may sariling test
/// (`flutter test test/ai/title_cleaner_test.dart`).
class TitleCleaner {
  TitleCleaner._();

  static String clean(String text) {
    // "pls rmnd me 2mrw" → "please remind me tomorrow" bago tanggalin ang mga utos.
    var s = TextNormalizer.normalize(text, forDisplay: true)
        .replaceAll(RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]|[:;]-?[)(DP]', unicode: true), ' ');
    // chat-1: ulit ("every day", "tuwing Lunes") at "in 10 minutes".
    s = s
        .replaceAll(RegExp(WhenParser.fromNowPattern, caseSensitive: false), ' ')
        // "every morning at 6", "tuwing umaga ng 7", "tonight at 9"
        .replaceAll(
            RegExp(
                r'\b((every|each|tuwing|kada|bawat|ngayong|mamayang|this|in\s+the|sa)\s+)?(morning|afternoon|evening|tonight|night|umaga|tanghali|hapon|gabi)\s+(at|ng|nang|sa|mga|bandang|around)\s+(mga\s+)?\d{1,2}(:\d{2})?\b(?!\s*(minut|min\b|mins\b|hour|hr|oras|araw|day|na\s+(piraso|kilo|tao|beses)))',
                caseSensitive: false),
            ' ');
    s = RepeatParser.strip(s);
    for (final p in [
      r'\bzoe\b[,:!]?',
      // Bago ang "^paalala": "paalala mo ako uminom" ay hindi "mo ako uminom".
      r'\b(pa)?paalala(han|hanan)?\s+mo(\s+(naman|nga|po))*\s+(ako|ko|kami|sakin|sa\s+akin)(\s+(na|ng))?\b',
      r'\b(paki[\s-]?)?tandaan\s+mo\b[,:]?',
      // Pambungad: "uy", "hey", "can you", "pwede mo bang", "i want you to"…
      r'^\s*((hey|hi|hello|uy|oy|yo|beh|ok|okay|sige|please)[\s,!.]+)+',
      r'\b(can|could|would|will)\s+(you|u)(\s+please)?\b',
      r'\b(pwede|puwede)\s+(mo|ka)\s+ba(ng)?(\s+(akong|ako))?\b',
      r"\b(i\s+(want|need)\s+you\s+to|need\s+you\s+to)\b",
      r'\b(paki[\s-]?|ipa[\s-]?|pa[\s-]?|i[\s-]?)?remind(\s+(mo|naman|nga|nmn|po))*\s+(me|ako|ko|us|kami)\b',
      r'\bremind\s+mo\b',
      r'\bparemind(\s+(naman|nga|po))*(\s+(ako|me|kami))?\b',
      r'\b(make|create|add|new|gumawa|gawa)(\s+(ka|mo|nga|naman))*(\s+(an?|the|ng))?\s+(reminder|alarm|paalala)\b',
      r'\b(set|mag-?set|i-?set|pa-?set|paki[\s-]?set)(\s+(ka|mo|naman|po|nga))*(\s+(ng|an?|the|my))?\s+(alarm|reminder|paalala)\b',
      r'\b(mag|i)-?alarm(\s+ka)?\b',
      r'\b(magtakda|itakda)\s+(ng|ang)\s+(pampagising|hudyat|alarm|paalala)(\s+para\s+sa)?\b',
      r'\b(paki[\s-]?)?gising(in)?\s+mo\s+(ako|ko|kami)\b',
      r'\b(alert)\s+me\b',
      r'^\s*(paalala|reminder|remind)\b[:]?',
      r'\b(please\s+)?wake\s+me(\s+up)?\b',
      r'\b(paki[\s-]?)?gisingin\s+mo\s+(ako|ko)\b',
      r'\b(paki[\s-]?)?(sabihan|abisuhan|i-?alert)\s+mo\s+(ako|ko)\b',
      r"\bdon'?t\s+let\s+me\s+forget\b",
      r'\b(huwag|wag)\s+mo(ng)?\s+(ko(ng)?\s+|akong\s+)?kalimutan(g)?'
          r'(\s+(sabihan|paalalahanan|ipaalala|i-?remind))?(\s+(ako|ko))?\b',
      r"\b(i\s+need\s+to|i\s+have\s+to|i\s+got\s+to|i'?ve\s+got\s+to|i\s+must|i\s+should|i\s+gotta)\b",
      r'\b(kailangan|kelangan|need)\s+ko(ng)?\b',
      r'\bdapat\s+(ko(ng)?|akong)\b',
      r'\b(pa)?gawan\s+mo\s+(ako|ko)(\s+ng)?\b',
      r'\b(ang\s+)?title\s*(ay|is|:)?',
      r'\b(time|oras)\s*(ay|is|:)?\s*(?=\d)',
      '\\b(on|sa|ng|noong)?\\s*${WhenParser.monthDatePattern}',
      // "ngayong gabi", "mamayang hapon" (bago ang "ngayon" / "mamaya")
      r'\b(ngayong|mamayang|nitong)\s+(gabi|umaga|hapon|tanghali)\b',
      r'\bipaalala\s+mo(\s+sa\s+akin)?\b',
      r'\bset\s+(an?\s+)?(alarm|reminder)\b',
      r'\b(add|create|new)\s+(an?\s+)?(task|todo|to-do)\b',
      // "add X to my tasks", "lagay mo sa tasks ko: X", "pakilagay sa gawain ko na X"
      r'\b(to|in|on)\s+(my|the)\s+(tasks?|to-?dos?|to-?do\s+list|list)\b',
      r'\b(sa|ng)\s+(listahan\s+ng\s+)?(tasks?|to-?dos?|gawain|listahan)(\s+(ko|natin))?\b',
      r'\b(add|i-?add|pa-?add|paki-?add|isama|(paki-?)?lagay|ilagay|(paki-?)?dagdag|idagdag)'
          r'(\s+(mo|nga|naman|po|this|it))*\b',
      r'\b(task|tasks|todo|to-do|gawain)\b[:]?',
      // "\b" pagkatapos ng am/pm: ang "5 ampalaya" ay hindi oras.
      r'\b((at|by|sa|ng|mga)\s+)*\d{1,2}(:\d{2})?\s*(am\b|pm\b|a\.m\.|p\.m\.)',
      // "5 ng hapon", "alas 3 ng madaling araw"
      r'\b((at|sa|ng|nang|mga)\s+)*(alas[\s-]*)?\d{1,2}(:\d{2})?\s+(ng|sa)\s+(umaga|tanghali|hapon|gabi|madaling[\s-]?araw)\b',
      r'\bat\s+\d{1,2}(:\d{2})?\s+(in\s+the\s+|sa\s+|ng\s+)?(morning|afternoon|evening|night|umaga|hapon|gabi)\b',
      r'\b(at|sa|ng)?\s*alas[\s-]*\d{1,2}(:\d{2})?',
      r'\b(at|by)?\s*([01]?\d|2[0-3]):[0-5]\d\b',
      r'\bng\s+(umaga|gabi|hapon|tanghali|madaling[\s-]?araw)\b',
      r'\b(at\s+)?(midnight|hatinggabi|hating-gabi)\b',
      r'\b(at\s+)?(noon|tanghali)\b',
      // "sa susunod na linggo" / "next week" — linggo = week, hindi Sunday
      r'\b(sa\s+)?(susunod|sunod|darating)\s+na\s+linggo\b',
      r'\b(ngayong|nitong)\s+linggo\b',
      r'\b(next|this)\s+week\b',
      r'\b(tomorrow|bukas|kinabukasan|today|ngayon|ngayong|mamaya|mamayang|tonight|later)\b',
      r'\b(on|by|sa|this|next)?\s*(monday|tuesday|wednesday|thursday|friday|saturday|sunday|lunes|martes|miyerkules|huwebes|biyernes|sabado|linggo)\b',
    ]) {
      s = s.replaceAll(RegExp(p, caseSensitive: false), ' ');
    }
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    // pampalambot sa hulihan: "please", "po", "naman", "ha", "thanks", "asap"…
    final tail = RegExp(
        r'[\s,]*\b(please|po|naman|nga|ha|lang|thanks|thank you|salamat|asap|for me|sa akin|sakin)\b[\s.!?]*$',
        caseSensitive: false);
    while (tail.hasMatch(s)) {
      s = s.replaceFirst(tail, '');
    }
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    // chat-1: naiwang pang-ugnay sa hulihan ("uminom ng gamot ng" → "uminom ng gamot")
    final loose = RegExp(r'\s+(ng|nang|sa|at|and|on|by|ang|the|every|tuwing|kada|around|bandang|mga)[\s.,!?]*$', caseSensitive: false);
    while (loose.hasMatch(s)) {
      s = s.replaceFirst(loose, '');
    }
    // "about the monthly report" → "monthly report"
    s = s.replaceFirst(RegExp(r'^[\s,.:;!?-]*about\s+(the\s+)?', caseSensitive: false), '');
    // tanggalin ang "to", "na", "ng", "mga", "para", bantas sa unahan / hulihan
    s = s.replaceFirst(
        RegExp(r'^[\s,.:;!?-]*((to|na|ng|mga|para|that|about|yung|ang|sa|for|po|naman|nga|please|ako|me)\s+)+',
            caseSensitive: false),
        '');
    s = s.replaceAll(RegExp(r'^[\s,.:;!?-]+|[\s,.:;!?-]+$'), '');
    if (s.isEmpty) return '';
    final title = s[0].toUpperCase() + s.substring(1);
    return title.length > 100 ? title.substring(0, 100) : title;
  }
}
