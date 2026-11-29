import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Long-term memory ni Zoe (RAG B5) — mga patakaran, pure (walang database).
/// Nate-test sa `flutter test test/memory/memory_rules_test.dart`.
///
/// NOTE vs MEMORY:
///   "tandaan mo, ang wifi password ay zoe2026"      → NOTE (impormasyon / data)
///   "tandaan mo na ang locker code ko ay 4521"      → NOTE
///   "tandaan mo na mas gusto ko ng morning reminders" → MEMORY (tungkol sa iyo)
///   "remember that I'm vegetarian"                  → MEMORY
///   "tandaan mo, gisingin mo ako 6am"               → hindi memory (may oras → reminder)
///   "you have to remember i love sinigang"          → MEMORY
///   "call me AC" / "tawagin mo akong AC"            → MEMORY (kahit walang "tandaan")
///   "remember… i love to remind about…"             → TANONG muna (memory o reminder?)
///   "allergic ako sa hipon" / "paborito ko ang sinigang" → MEMORY (auto-learn,
///                                                       kahit walang "tandaan")
///   F1: "ayoko ng maagang meeting ah remember it"   → MEMORY ("remember it" /
///       "remember mo" / "pakitandaan" / "tandaan yan", kahit nasa dulo)
///   P1: "ayoko ng maagang meeting" / "I hate long meetings"
///       / "gusto ko ng kape sa umaga" → MEMORY nang walang "tandaan mo"
///       ([isPreference]) — pero hindi tanong, hindi tungkol sa iba / kay Zoe,
///       hindi pansamantala ("ayoko na", "ayoko ng maingay ngayon",
///       "gusto ko matulog"). Sagot: maikling "Noted 💜".
class MemoryRules {
  MemoryRules._();

  /// Pinakamahabang memory na sine-save.
  static const maxLength = 300;

  static const _triggerPattern = r'\b(?:paki[\s-]?)?tandaan\s+mo\b|\blagi\s+mong\s+tandaan\b'
      r'|\btatandaan\s+mo\b'
      r'|\b(?:(?:you\s+(?:have|need)\s+to|you\s+should|please|always)\s+)?remember'
      r"(?:\s*(?:that|this)\b|\s*:|\s+(?=(?:i|i'm|im|my|me|na|ako|ko)\b))"
      r'|\b(?:you\s+(?:have|need)\s+to|please|always)\s+remember\b'
      r'|\bkeep\s+in\s+mind\b|\b(?:isaisip|isa-isip|alalahanin)\s+mo\b'
      r"|\b(?:don'?t|never)\s+forget\b(?:\s+that\b)?"
      r'|\b(?:huwag|wag)\s+mong?\s+(?:kakalimutan|kalimutan)\s+na\b'
      r"|\bnote\s+that\s+(?=(?:i|i'm|im|my)\b)|\bfor\s+the\s+record\b|\bfyi\b"
      // F1: "… remember it", "remember mo na…", "pakitandaan", "tandaan yan" (kahit nasa dulo).
      // Hindi: "I can't remember it", "di ko na remember yun".
      r"|(?<!(?:can'?t|cannot|don'?t|didn'?t|not|never|di|hindi|ko|na)\s)\bremember\s+(?:it|mo|yan|yun|iyan|iyon)\b"
      r'|\bpakitandaan\b|\btandaan\s+(?:yan|yun|iyan|iyon|ito|to)\b';

  /// "tandaan mo", "remember that", "keep in mind"…
  static final _trigger = RegExp(_triggerPattern, caseSensitive: false);

  /// Tungkol sa user mismo: gusto / ayaw, pangalan, birthday, allergy…
  static final _aboutMe = RegExp(
    r'\b(?:mas\s+)?gusto\s+ko(?:ng)?\b|\bayoko\b|\bayaw\s+ko(?:ng)?\b|\bprefer\b'
    r"|\bi\s+(?:really\s+)?(?:like|love|hate|enjoy|prefer|don'?t\s+like|do\s+not\s+like)\b"
    r'|\bfavou?rite\b|\bpaborito\b|\btawagin\s+mo\s+(?:akong|ako)\b|\bcall\s+me\b'
    r'|\bmy\s+name\s+is\b|\bpangalan\s+ko\b'
    r'|\b(?:birthday|bday|kaarawan)\s+ko\b|\bmy\s+(?:birthday|bday)\b'
    r"|\ballergic\b|\ballergy\b|\b(?:hindi|di)\s+ako\s+kumakain\b|\bi\s+don'?t\s+eat\b"
    r"|\bvegetarian\b|\bvegan\b|\bi'?m\s+an?\b|\bi\s+am\s+an?\b|\bako\s+ay\b",
  );

  /// Pangalan / tawag sa user — memory kahit walang "tandaan mo".
  /// "call me AC", "tawagin mo akong AC", "AC na lang itawag mo sa akin",
  /// "my name is Aaron". Hindi: "call me later", "call me at 7".
  static final _identity = RegExp(
    r"\bcall\s+me\s+(?!(?:later|tomorrow|back|when|if|at|tonight|maybe|now|asap|again|in|on|after)\b)[a-z0-9]"
    r'|\btawagin\s+mo\s+(?:akong|ako)\s+(?:na\s+)?[a-z0-9]'
    r'|\b[a-z0-9]+\s+na\s+lang\s+(?:ang\s+)?(?:itawag|tawag)\s+mo\s+(?:sa\s+akin|sakin)\b'
    r'|\bmy\s+name\s+is\s+[a-z]|\b(?:ang\s+)?pangalan\s+ko\s+ay\s+[a-z]',
  );

  /// Malinaw na katotohanan tungkol sa user — natututunan ni Zoe kahit walang
  /// "tandaan mo": paborito, allergy, vegetarian / vegan, birthday, hindi kinakain.
  ///   "paborito ko ang sinigang" · "allergic ako sa hipon" · "vegetarian ako"
  ///   "birthday ko ay March 3" · "I'm allergic to shrimp" · "I don't eat pork"
  /// Hindi: "paboritong cake ni mama" (hindi tungkol sa user), tanong ("ano bday ko?").
  static final _selfFact = RegExp(
    r'\bpaborito\s+(?:ko|kong)\b|\bfavou?rite\s+(?:ko|kong)\b|\bmy\s+favou?rite\b'
    r"|\ballergic\s+ako\b|\bmay\s+allergy\s+ako\b|\b(?:i'?m|i\s+am|im)\s+allergic\b"
    r'|\bi\s+have\s+(?:an?\s+)?allerg'
    r"|\b(?:vegetarian|vegan)\s+ako\b|\b(?:i'?m|i\s+am|im)\s+(?:a\s+)?(?:vegetarian|vegan)\b"
    r'|\b(?:birthday|bday|kaarawan)\s+ko\s+(?:ay\s+)?(?:sa\s+)?(?!(?:na|ngayon|today|kasi|kahapon|nung|noong|pala)\b)[a-z0-9]'
    r'|\bmy\s+(?:birthday|bday)\s+is\s+(?!(?:today|tomorrow|coming|soon)\b)'
    r'|\b(?:hindi|di)\s+ako\s+kumakain\s+ng\s+(?!(?:maayos|mabuti|tama|sapat|marami)\b)'
    r"|\bi\s+(?:don'?t|do\s+not)\s+eat\s+(?!(?:enough|much|well|properly|anymore|anything|lately)\b)",
  );

  /// P1 — gusto / ayaw na pangmatagalan, natututunan kahit walang "tandaan mo":
  ///   "ayoko ng maagang meeting" · "ayaw ko sa maingay" · "hindi ko gusto ang ampalaya"
  ///   "mas gusto ko ng tsaa" · "gusto ko ang ulan" · "gusto ko ng kape sa umaga"
  ///   "love ko ang sinigang" · "I hate long meetings" · "I prefer short replies"
  /// Hindi: "gusto ko ng kape" (gusto NGAYON, walang "lagi / sa umaga…"),
  /// "gusto ko matulog", "ayoko na" (pagod / suko), tanong — tingnan ang [_prefNot].
  static final _preference = RegExp(
    r'\b(?:ayoko|ayaw\s+ko|(?:hindi|di)\s+ko\s+gusto|hate\s+ko)\s+(?:talaga\s+|po\s+)?'
    r'(?:ng|sa|ang|yung|kapag|pag)\s+[a-z]'
    r'|\bmas\s+gusto\s+ko(?:ng)?\s+(?:ang\s+|ng\s+|yung\s+|na\s+|sa\s+|kapag\s+|pag\s+)?[a-z]'
    r'|\b(?:love|bet|trip|hilig)\s+ko\s+(?:talaga\s+)?(?:ang|yung|ng|sa|kapag|pag)\s+[a-z]'
    r'|\bgusto\s+ko\s+(?:talaga\s+)?ang\s+[a-z]'
    r'|\bgusto\s+ko(?:ng)?\s+(?:talaga\s+)?(?:ng|yung)\s+[a-z][^.!?,]*?'
    r'\b(?:sa\s+umaga|sa\s+gabi|sa\s+hapon|sa\s+tanghali|tuwing|lagi|palagi|araw-araw|every|always|usually)\b'
    r"|\bi\s+(?:really\s+|absolutely\s+|kinda\s+|just\s+|also\s+|totally\s+)?"
    r"(?:like|love|hate|enjoy|prefer|dislike|adore|can'?t\s+stand|don'?t\s+like|do\s+not\s+like"
    r"|don'?t\s+enjoy)\s+[a-z]",
  );

  /// P1 — "gusto ko ng reminder sa umaga" = humihingi ng item, hindi kagustuhan
  /// (tatanungin pa rin kung reminder / task / note). "Mas gusto ko ng morning
  /// reminders" / "ayoko ng maingay na alarm" = kagustuhan pa rin.
  static final _prefRequest = RegExp(
    r'^gusto\s+ko(?:ng)?\s+(?:talaga\s+)?(?:ng|yung)\b.*\b(?:reminders?|alarms?|paalala|tasks?|to-?dos?'
    r'|notes?)\b',
  );

  /// P1 — dati / kung / sana bago mismo ang gusto / ayaw ("dati ayoko ng gulay").
  static final _prefBefore =
      RegExp(r'\b(?:dati|noon|nung|noong|used\s+to|kung|sana|if|baka|maybe|siguro)\b[^,.!?;]*$');

  /// P1 — HINDI kagustuhan (tinitingnan sa bahaging tumama lang):
  ///   pansamantala / dati / kung  → "ayoko ng maingay ngayon", "dati gusto ko ang…"
  ///   tungkol kay Zoe / sa ibang tao / malabo → "I love you", "ayoko sa'yo",
  ///     "ayoko kay boss", "I hate it", "ayoko ng ganito"
  ///   mabigat na damdamin → "I hate my life", "ayoko sa sarili ko"
  static final _prefNot = RegExp(
    r'\b(?:ngayon|ngayong|today|tonight|now|mamaya|mamayang|bukas|tomorrow|muna|kanina|kahapon'
    r'|yesterday|later|dati|noon|nung|noong|used\s+to|kung|sana|if|wish|baka|maybe|siguro)\b'
    r"|\b(?:ayoko|ko|like|love|hate|enjoy|prefer|dislike|adore|stand)\s+"
    r'(?:(?:ng|sa|ang|yung|talaga|kasi|po|na)\s+)*'
    r"(?:you|ya|u|ka|kita|ikaw|sayo|sa'?yo|iyo|your|yours|siya|sya|sila|him|her|them|si|kay|kina"
    r'|ni|nina|it|that|this|those|these|ganito|ganyan|ganun|ganon|ganoon|ito|yan|yun|iyan|iyon'
    r'|nito|niyan|niyon|dito|diyan|doon|dun|myself|self|life|everything|everyone|everybody'
    r'|people|sarili|buhay|lahat|mundo|na)\b'
    r'|\bmy\s+(?:self|life)\b|\b(?:mo|your)\b',
  );

  /// Dulo ng katotohanan sa auto-learn ("…, diba sinabi ko sayo" / "… kasi …").
  static final _factEnd = RegExp(
    r'\s*(?:[,.!?;]|\b(?:diba|di\s+ba|sinabi|sabi\s+ko|remember|right|tama|alam\s+mo'
    r'|kasi|pero|but|because|okay|ok|ha|haha\w*|hehe\w*)\b)',
  );

  /// Tanong → hindi sine-save ("ano paborito ko?", "what's my favorite color?").
  static final _asks = RegExp(
    r'\?|\b(?:ano|anong|sino|kailan|saan|paano|bakit|ba|what|whats|when|who|where|how|do\s+you|does)\b',
  );

  /// Utos na magpaalala sa loob ng memory na mensahe → TANUNGIN muna.
  /// ("reminders" na pangngalan ay hindi kasama: "gusto ko ng morning reminders").
  static final _remindVerb = RegExp(
    r'\b(?:remind(?:ed|ing)?|i-?remind|pa-?remind|paremind|paalalahanan|ipaalala|pinapaalala'
    r'|gisingin|ginigising|gigisingin|wake\s+me|waking\s+me)\b',
  );

  /// Malapit na oras → reminder / note, hindi memory.
  static final _soon =
      RegExp(r'\b(?:bukas|tomorrow|mamaya|mamayang|tonight|ngayong\s+gabi)\b|\blater\s+today\b');

  /// true = ("tandaan mo / remember that" + tungkol sa iyo) o pangalan,
  /// at walang oras. [lower] = maliit na titik (na-normalize na).
  ///
  /// Auto-learn: malinaw na katotohanan ([_selfFact]) kahit walang
  /// "tandaan mo" — basta hindi tanong.
  static bool isRememberAboutMe(String lower) {
    final aboutMe = _trigger.hasMatch(lower) && _aboutMe.hasMatch(lower);
    final learned = _selfFact.hasMatch(lower) && !_asks.hasMatch(lower);
    if (!aboutMe && !learned && !_identity.hasMatch(lower)) return false;
    if (WhenParser.time(lower) != null || _soon.hasMatch(lower)) return false;
    return true;
  }

  /// P1: gusto / ayaw na pangmatagalan, kahit walang "tandaan mo".
  /// "ayoko ng maagang meeting" → true. "gusto ko ng kape" / "ayoko na" /
  /// "ayoko ng maingay ngayon" / tanong → false. [lower] = maliit na titik.
  /// (Ang ChatRouter ang nagsasala ng pagod / malungkot na tono.)
  static bool isPreference(String lower) {
    final clause = _preferenceClause(lower);
    if (clause == null) return false;
    if (_asks.hasMatch(lower) || _remindVerb.hasMatch(lower)) return false;
    if (_prefNot.hasMatch(clause) || _prefRequest.hasMatch(clause)) return false;
    if (WhenParser.time(clause) != null || _soon.hasMatch(clause)) return false;
    return true;
  }

  /// Ang bahaging gusto / ayaw lang ("ayoko ng maagang meeting kasi antok
  /// pa ako" → "ayoko ng maagang meeting"). null = walang gusto / ayaw.
  static String? _preferenceClause(String lower) {
    final m = _preference.firstMatch(lower);
    if (m == null) return null;
    // "dati ayoko ng gulay", "kung ayoko ng…" — sa unahan mismo ng gusto / ayaw.
    final before = lower.substring(m.start < 24 ? 0 : m.start - 24, m.start);
    if (_prefBefore.hasMatch(before)) return null;
    var clause = lower.substring(m.start);
    final end = _factEnd.firstMatch(clause);
    if (end != null && end.start > 0) clause = clause.substring(0, end.start);
    return clause;
  }

  /// May "tandaan mo / remember" ba? (Para sa 💜 Tandaan chip sa tanong.)
  static bool hasTrigger(String lower) => _trigger.hasMatch(lower) || _identity.hasMatch(lower);

  /// May utos na magpaalala ("remind", "gisingin")? Kapag memory + ito →
  /// hindi sigurado si Zoe → magtatanong: tandaan ba, o gawing reminder?
  static bool mentionsReminder(String lower) => _remindVerb.hasMatch(lower);

  /// "Zoe, tandaan mo na mas gusto ko ng morning reminders."
  ///   → "Mas gusto ko ng morning reminders"
  static String extract(String text) {
    var s = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    s = s.replaceFirst(RegExp(r'^zoe\b[\s,:]*', caseSensitive: false), '');
    final m = _trigger.firstMatch(s);
    if (m != null) {
      s = '${s.substring(0, m.start)} ${s.substring(m.end)}';
    } else {
      // Auto-learn (walang "tandaan mo"): ang katotohanan lang, hindi ang buong
      // mensahe. "wait allergic ako sa hipon diba sinabi ko sayo" → "Allergic ako sa hipon"
      // P1: gusto / ayaw ("hey zoe ayoko ng maagang meeting kasi…" → "Ayoko ng maagang meeting").
      final low = s.toLowerCase();
      final f = _selfFact.firstMatch(low) ?? _preference.firstMatch(low);
      if (f != null) {
        s = s.substring(f.start);
        final end = _factEnd.firstMatch(s.toLowerCase());
        if (end != null && end.start > 0) s = s.substring(0, end.start);
      }
    }
    s = s.trim();
    // "… na / that / ito: …" sa unahan
    s = s.replaceFirst(
        RegExp(r'^[\s,.:;-]*(?:(?:na|that|po|ito|to)\b[\s,:;-]*)?', caseSensitive: false), '');
    // "…, zoe" / "…, ha" / "… yan" sa hulihan
    s = s.replaceFirst(
        RegExp(r'[\s,]*\b(?:zoe|yan|iyan|yun|iyon|ha|ah|okay|ok|please|po)\b[\s.!?]*$',
            caseSensitive: false),
        '');
    s = s.replaceAll(RegExp(r'^[\s,.:;-]+|[\s,.!;:-]+$'), '').replaceAll(RegExp(r'\s+'), ' ');
    if (s.isEmpty) return '';
    s = s[0].toUpperCase() + s.substring(1);
    return s.length <= maxLength ? s : s.substring(0, maxLength);
  }

  /// Hindi binibilang sa paghahambing ("mas", "talaga"…).
  static const _filler = {'mas', 'talaga', 'sana', 'really', 'more', 'very', 'super', 'also', 'too'};

  /// Gusto / ayaw — kapag ito lang ang nagbago, PAREHONG memory (napalitan
  /// ang gusto mo): "gusto ko ng morning reminders" → "ayoko ng morning reminders".
  static const _polarity = {
    'gusto', 'ayoko', 'ayaw', 'like', 'love', 'hate', 'prefer', 'dislike', 'enjoy', 'don',
    'dont', 'not', 'hindi', 'no',
  };

  static Set<String> _words(String s) => QueryTerms.tokens(s)
      .where((w) => w.length >= 2 && !QueryTerms.stopWords.contains(w) && !_filler.contains(w))
      .toSet();

  /// Pareho ba ang [a] at [b]? (para hindi dumoble sa Zoe's memories)
  ///   - parehong mga salita ("Mas gusto ko ng X" = "Gusto ko ng X")
  ///   - parehong paksa, ibang gusto/ayaw ("Gusto ko ng X" → "Ayoko ng X")
  ///   - halos pareho (≥ 80% ng mga salita)
  static bool sameMemory(String a, String b) {
    final wa = _words(a);
    final wb = _words(b);
    if (wa.isEmpty || wb.isEmpty) {
      return QueryTerms.tokens(a).join(' ') == QueryTerms.tokens(b).join(' ');
    }
    if (_sameSet(wa, wb)) return true;

    final ta = wa.difference(_polarity);
    final tb = wb.difference(_polarity);
    final hasPolarity = ta.length != wa.length || tb.length != wb.length;
    if (hasPolarity && ta.isNotEmpty && _sameSet(ta, tb)) return true;

    final common = wa.intersection(wb).length;
    final all = wa.union(wb).length;
    return all >= 3 && common / all >= 0.8;
  }

  /// Eksaktong pareho ([sameMemory] na walang palit ng gusto / ayaw).
  /// Para sa "alam ko na 'yan": "Allergic ako sa hipon" = "allergic ako sa hipon".
  static bool sameWords(String a, String b) {
    final wa = _words(a);
    final wb = _words(b);
    if (wa.isEmpty || wb.isEmpty) {
      return QueryTerms.tokens(a).join(' ') == QueryTerms.tokens(b).join(' ');
    }
    return _sameSet(wa, wb);
  }

  static bool _sameSet(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);
}