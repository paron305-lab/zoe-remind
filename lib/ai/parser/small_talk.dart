/// Small talk — kuwentuhan na hindi utos: "wassup", "kumusta ka?", "sino ka?",
/// "tao ka ba?", "good night", "bye", "ang galing mo", "bored ako"…
/// H4c (Small talk 2.0): + 20 kinds — "may joke ka?", "ilang taon ka na?",
/// "sino gumawa sa'yo?", "girlfriend na lang kita", "useless ka"…
/// Pure (walang database, walang model). Nate-test sa
/// `flutter test test/ai/small_talk_test.dart`.
///
/// Patakaran: small talk LANG kapag ang buong mensahe ay small talk.
/// Kapag may natira pang ibang salita ("hi zoe, ano gagawin ko today?",
/// "kumusta ka? pagod na ako", "what's up for tomorrow?") → HINDI small talk;
/// ang ibang patakaran (utos, tanong, nararamdaman) ang masusunod.
///
/// Tungkol kay Zoe LANG: "nalulungkot ka ba?" ay small talk, pero ang
/// "nalulungkot ako" ay nararamdaman ng user (HopeFlow lonely). Pareho sa
/// "useless ka" (insulto kay Zoe) at "useless ako" (self_doubt).
///
/// H4d (Daily companion): + rainy / hot — "umuulan dito", "ang init ngayon"
/// → linya ng panahon (zoe_hope.db section "daily", [SmallTalk.dailySlot]).
/// Buong mensahe pa rin: "remind me magdala ng payong kung umuulan" ay utos,
/// "ang init ng ulo ko" ay hindi panahon.
enum SmallTalk {
  /// "wassup", "hello", "anong ganap", "good morning" — karaniwang bati.
  hello,

  /// "kumusta ka?", "how are you?", "ok ka lang?"
  howAreYou,

  /// "ano ginagawa mo?", "wyd", "busy ka ba?"
  whatDoing,

  /// "sino ka?", "what's your name?", "pakilala ka"
  whoAreYou,

  /// "tao ka ba?", "are you real?", "robot ka ba?" → tapat: AI si Zoe.
  areYouAi,

  /// "good night", "tulog na ako"
  goodNight,

  /// "bye", "see you", "alis na ako"
  bye,

  /// "ang galing mo", "you're the best"
  compliment,

  /// "love you zoe", "mahal kita" → mainit pero hindi romantic.
  affection,

  /// "bored ako", "wala akong magawa"
  bored,

  /// "kumain ka na?", "have you eaten?" — Pinoy na pangangamusta.
  haveYouEaten,

  /// "kwentuhan tayo", "tara chika", "wanna chat?", "what's the tea?"
  letsChat,

  // ── H4c: Small talk 2.0 (mga linya sa zoe_hope.db, section "smalltalk") ──

  /// "may joke ka?", "tell me a joke", "patawanin mo ako"
  joke,

  /// "fun fact naman", "tell me something interesting"
  funFact,

  /// "ano gusto mo?", "what do you like?"
  likes,

  /// "ano ayaw mo?", "what do you hate?"
  dislikes,

  /// "ano paborito mo?", "favorite food mo?"
  favorite,

  /// "favorite color mo?"
  favColor,

  /// "ilang taon ka na?", "kailan birthday mo?"
  age,

  /// "sino gumawa sa'yo?" → Brixen AI (script lang).
  whoMadeYou,

  /// "ano kaya mong gawin?", "what can you do?"
  whatCanYouDo,

  /// "natutulog ka ba?", "do you sleep?"
  sleep,

  /// "saan ka nakatira?", "taga-saan ka?"
  whereLive,

  /// "babae ka ba?", "are you a girl?"
  gender,

  /// "may sikreto ka ba?", "can you keep a secret?"
  secret,

  /// "friends ba tayo?", "kaibigan ba kita?"
  friend,

  /// "nalulungkot ka ba?", "do you get lonely?" (tungkol kay Zoe)
  lonelyZoe,

  /// "na-miss mo ba ako?", "did you miss me?"
  missMe,

  /// "ano motto mo?" → "Isa-isa lang. ✨"
  catchphrase,

  /// "sorry zoe", "pasensya na nasigawan kita"
  sorryZoe,

  /// "girlfriend na lang kita", "be my gf" → mabait pero malinaw na hindi (script lang).
  beMyGf,

  /// "useless ka", "ang bobo mo" → kalmado, nag-aalok ayusin (script lang).
  useless,

  // ── H4d: panahon (sinabi ng user — offline si Zoe, walang weather API) ──

  /// "umuulan dito", "ang lakas ng ulan", "it's raining" → rainy_day.
  rainy,

  /// "ang init ngayon", "grabe ang init", "it's so hot" → hot_day.
  hot;

  /// H4c: slot sa zoe_hope.db (section "smalltalk"), o null para sa 12 lumang
  /// kinds (companion_lines.json pa rin ang gamit nila).
  String? get hopeSlot => switch (this) {
        joke => 'joke',
        funFact => 'fun_fact',
        likes => 'likes',
        dislikes => 'dislikes',
        favorite => 'favorite',
        favColor => 'fav_color',
        age => 'age',
        whoMadeYou => 'who_made_you',
        whatCanYouDo => 'what_can_you_do',
        sleep => 'sleep',
        whereLive => 'where_live',
        gender => 'gender',
        secret => 'secret',
        friend => 'friend',
        lonelyZoe => 'lonely_zoe',
        missMe => 'miss_me',
        catchphrase => 'catchphrase',
        sorryZoe => 'sorry_zoe',
        beMyGf => 'be_my_gf',
        useless => 'useless',
        _ => null,
      };

  /// H4d: slot sa zoe_hope.db (section "daily") para sa panahon, o null.
  String? get dailySlot => switch (this) {
        rainy => 'rainy_day',
        hot => 'hot_day',
        _ => null,
      };

  /// Script lang sa Zoe Plus (walang Qwen remix): pagkakakilanlan + hangganan
  /// (H4 plan §4, Character Bible §7). Dapat tugma sa SCRIPT_ONLY ng
  /// tool/hope/gen_smalltalk.py (+ ang lumang areYouAi / affection).
  bool get scriptOnly =>
      this == whoMadeYou || this == beMyGf || this == useless || this == areYouAi || this == affection;
}

class SmallTalkRules {
  SmallTalkRules._();

  // Pagkakasunod = priority kapag dalawa ang tumama ("hi zoe kumusta ka" → howAreYou).
  // H4c: ang 20 bagong kinds ay NAUNA sa luma, para ang "what are you for" ay
  // whatCanYouDo (hindi whoAreYou) at ang "don't you get bored alone" ay
  // lonelyZoe (hindi bored). Ang "hello" ay laging huli.
  static final _rules = <SmallTalk, RegExp>{
    SmallTalk.beMyGf: RegExp(
      r'\b(?:will|would|can|could)\s+(?:you|ya)\s+be\s+my\s+(?:girlfriend|gf|wife|jowa|syota|partner)\b'
      r'|\bbe\s+my\s+(?:girlfriend|gf|wife)\b|\b(?:will|would|can)\s+(?:you|ya)\s+(?:date|marry)\s+me\b'
      r'|\bmarry\s+me\b|\bdate\s+tayo\b'
      r'|\b(?:girlfriend|gf|jowa|syota|asawa)\s+(?:na\s+lang\s+)?kita\b'
      r'|\b(?:pwede|puwede)\s+ba\s+kitang\s+(?:maging\s+(?:girlfriend|gf|jowa|syota|asawa)|ligawan)\b'
      r'|\bliligawan\s+kita\b|\bpakasalan\s+mo\s+(?:ako|ko)\b',
    ),
    SmallTalk.useless: RegExp(
      r"\b(?:you'?re|you\s+are|your)\s+(?:so\s+|really\s+|such\s+an?\s+|the\s+)?(?:useless|dumb|stupid|worst|trash|annoying|idiot|bobo)\b"
      r'|\byou\s+suck\b|\b(?:stupid|dumb|useless)\s+(?:bot|ai|app)\b'
      r'|\bwala\s+kang\s+(?:silbi|kwenta|kuwenta|utak)\b|\bwalang\s+(?:kwenta|kuwenta|silbi)\s+ka\b'
      r'|\b(?:useless|bobo|tanga|engot|inutil)\s+ka\b'
      r'|\bang\s+pangit\s+mo\s+kausap\b'
      r'|\bang\s+(?:bobo|tanga|hina|engot|pangit|inutil|useless|bagal)\s+mo\b',
    ),
    SmallTalk.sorryZoe: RegExp(
      r"\b(?:i'?m\s+|i\s+am\s+)?(?:so\s+|really\s+)?sorry"
      r"(?:\s+(?:for\s+being\s+(?:rude|mean)|i\s+yelled\s+at\s+you|for\s+yelling|sa\s+sinabi\s+ko"
      r"|nasungitan\s+kita|nasigawan\s+kita|nainis\s+ako\s+(?:sayo|sa'yo|sa\s+iyo)))?(?!\w)"
      r'|\bmy\s+bad\b|\bpasensya(?:\s+ka)?(?:\s+na)?(?:\s+(?:nasigawan|nasungitan)\s+kita)?\b'
      r'|\bpatawad\b|\bpatawarin\s+mo\s+(?:ako|ko)\b|\bforgive\s+me\b',
    ),
    SmallTalk.missMe: RegExp(
      r'\b(?:did\s+(?:you|ya)\s+)?miss(?:ed)?\s+me\b|\bna-?miss\s+mo\s+(?:ba\s+)?(?:ako|ko)\b'
      r'|\bmiss\s+mo\s+(?:na\s+)?(?:ba\s+)?(?:ako|ko)\b|\bhinintay\s+mo\s+(?:ba\s+)?(?:ako|ko)\b'
      r'|\bnangulila\s+ka\s+(?:ba\s+)?(?:sa\s+akin|sakin)\b|\b(?:were|was)\s+(?:you|u)\s+waiting\s+for\s+me\b',
    ),
    SmallTalk.lonelyZoe: RegExp(
      r"\b(?:do|don't|dont)\s+(?:you|u)\s+(?:ever\s+)?(?:get|feel)\s+(?:lonely|sad|alone|bored\s+alone)\b"
      r'|\b(?:are|r)\s+(?:you|u)\s+(?:lonely|sad|alone)\b'
      r'|\b(?:nalulungkot|malungkot|nalo-?lonely|lonely|sad)\s+ka\s+(?:ba|rin)(?:\s+diyan)?\b'
      r'|\bhindi\s+ka\s+ba\s+(?:nalulungkot|nalo-?lonely|lonely)\b|\bmag-?isa\s+ka\s+(?:ba\s+)?lagi\b',
    ),
    SmallTalk.friend: RegExp(
      r'\b(?:are|r)\s+we\s+friends\b|\b(?:are|r)\s+(?:you|u)\s+my\s+(?:best\s+)?friend\b'
      r'|\b(?:will|would)\s+(?:you|u)\s+be\s+my\s+(?:best\s+)?friend\b|\bbe\s+my\s+(?:best\s+)?friend\b'
      r"|\byou'?re\s+my\s+(?:best\s+)?friend\b"
      r'|\bmagkaibigan\s+(?:ba\s+)?tayo\b|\bkaibigan\s+(?:ba\s+)?kita\b|\bkaibigan\s+mo\s+(?:ba\s+)?(?:ako|ko)\b'
      r'|\b(?:pwede|puwede)\s+ba\s+tayong\s+magkaibigan\b'
      r'|\b(?:friends|bff|best\s+friends?|besties)\s+(?:ba\s+)?tayo\b'
      r'|\b(?:friend|best\s+friend|bestfriend|bff|bestie)\s+(?:ba\s+)?kita\b',
    ),
    SmallTalk.secret: RegExp(
      r'\bcan\s+(?:you|u)\s+keep\s+a\s+secret\b|\bdo\s+(?:you|u)\s+have\s+(?:a\s+)?secrets?\b'
      r'|\btell\s+me\s+(?:a|your)\s+secret\b|\bwill\s+(?:you|u)\s+tell\s+(?:anyone|anybody)\b'
      r'|\bis\s+(?:this|it)\s+private\b'
      r'|\b(?:kaya\s+mo\s+bang|marunong\s+ka\s+bang)\s+(?:magtago|mag-?keep)\s+ng\s+(?:sikreto|secret)\b'
      r'|\bmay\s+(?:sikreto|secret)\s+ka(?:\s+ba)?\b|\b(?:sabihin|share)\s+mo\s+(?:ang\s+)?(?:sikreto|secret)\s+mo\b'
      r"|\b(?:wag|huwag)\s+mong\s+ipagsasabi\b|\bmay\s+pagsasabihan\s+ka\s+ba\b"
      r"|\bsecret\s+lang\s+natin\s+(?:ito|'to|to)\b|\bprivate\s+ba\s+(?:ito|'to|to)\b",
    ),
    SmallTalk.catchphrase: RegExp(
      r"\b(?:do\s+(?:you|u)\s+have\s+a|what'?s\s+your|what\s+is\s+your)\s+"
      r'(?:motto|catchphrase|tagline|favou?rite\s+(?:saying|line)|signature\s+line)\b'
      r'|\bwhat\s+do\s+(?:you|u)\s+always\s+say\b|\bfavou?rite\s+saying\b'
      r'|\b(?:may|ano)\s+(?:ang\s+)?(?:motto|catchphrase|tagline|kasabihan|linya|signature\s+line|favou?rite\s+line)'
      r'\s+(?:mo|ka(?:\s+ba)?)\b|\bano\s+(?:ang\s+)?lagi\s+mong\s+sinasabi\b',
    ),
    SmallTalk.funFact: RegExp(
      r'\b(?:tell\s+me|give\s+me|share)\s+(?:a\s+)?(?:fun|space|random|cool)\s+facts?\b'
      r'|\b(?:fun|space)\s+facts?(?:\s+naman)?(?:\s+diyan)?\b'
      r'|\btell\s+me\s+something\s+(?:interesting|cool|new)\b|\bteach\s+me\s+something\s+(?:new|cool)\b'
      r'|\bbigyan\s+mo\s+(?:ako|ko)\s+ng\s+(?:fun|space)\s+facts?\b'
      r'|\bmay\s+alam\s+(?:ka\s+bang|kang)\s+(?:kakaiba|interesting)\b'
      r'|\bmay\s+(?:interesting|kakaiba)\s+ka\s+bang\s+alam\b|\bmagkwento\s+ka\s+ng\s+kakaiba\b'
      r'|\bturuan\s+mo\s+(?:ako|ko)\s+ng\s+bago\b|\bmay\s+(?:space|fun)\s+facts?\s+ka(?:\s+ba)?\b'
      r'|\bshare\s+ka\s+ng\s+fun\s+facts?\b',
    ),
    SmallTalk.joke: RegExp(
      r'\btell\s+me\s+a\s+joke\b|\b(?:do\s+(?:you|u)\s+know|got|have\s+you\s+got)\s+(?:any\s+)?jokes?\b'
      r'|\bmake\s+me\s+laugh\b|\bsay\s+something\s+funny\b'
      r'|\bjoke\s+(?:naman(?:\s+diyan)?|ka\s+nga|please)\b|\bmay\s+(?:joke|biro|banat)\s+ka(?:\s+ba)?\b'
      r'|\bmagbiro\s+ka\s+(?:nga|naman)\b|\b(?:patawanin|patawahin)\s+mo\s+(?:ako|ko)\b'
      r'|\bpatawa\s+ka\s+(?:naman|nga)\b|\bbigyan\s+mo\s+(?:ako|ko)\s+ng\s+(?:biro|joke)\b'
      r'|\bbanat\s+ka\s+(?:nga|naman)\b',
    ),
    SmallTalk.whoMadeYou: RegExp(
      r"\bsino\s+(?:ang\s+)?(?:gumawa|lumikha|nag-?create|nag-?build|nag-?program)\s+(?:sa\s+iyo|sa'?yo|sayo)(?!\w)"
      r'|\bsino\s+(?:ang\s+)?developer\s+mo\b'
      r"|\bsino\s+(?:ang\s+)?may-?ari\s+(?:sa\s+iyo|sa'?yo|sayo)(?!\w)"
      r'|\bwho\s+(?:made|created|built|programmed|owns)\s+(?:you|u)\b'
      r'|\bwho\s+is\s+your\s+(?:creator|maker|developer|owner)\b',
    ),
    SmallTalk.whatCanYouDo: RegExp(
      r'\bwhat\s+(?:can|do)\s+(?:you|u)\s+do\b|\bhow\s+can\s+(?:you|u)\s+help(?:\s+me)?\b'
      r'|\bwhat\s+are\s+(?:you|u)\s+for\b|\bwhat\s+can\s+(?:you|u)\s+help\s+(?:me\s+)?with\b'
      r'|\bano\s+(?:ang\s+)?(?:mga\s+)?kaya\s+mo(?:ng\s+gawin)?\b|\bano\s+(?:ang\s+)?(?:pwede|puwede)\s+mong\s+gawin\b'
      r'|\bpaano\s+mo\s+(?:ako|ko)\s+(?:matutulungan|matulungan|ma-?help)\b|\bano\s+(?:ang\s+)?silbi\s+mo\b'
      r'|\bano\s+(?:ang\s+)?(?:mga\s+)?features?\s+mo\b',
    ),
    SmallTalk.sleep: RegExp(
      r'\bdo\s+(?:you|u)\s+(?:ever\s+)?(?:sleep|need\s+sleep|get\s+tired)\b'
      r"|\b(?:don't|dont)\s+(?:you|u)\s+(?:ever\s+)?(?:get\s+tired|sleep)\b"
      r'|\b(?:are|r)\s+(?:you|u)\s+(?:sleepy|tired)\b'
      r'|\b(?:natutulog|napapagod|inaantok|nag-?sleep|nagsi-?sleep)\s+ka\s+(?:na\s+)?(?:ba|rin)\b'
      r'|\bhindi\s+ka\s+ba\s+(?:natutulog|napapagod|nagsi-?sleep|inaantok)\b'
      r'|\bkailan\s+ka\s+natutulog\b|\b(?:sleepy|antok|tired)\s+ka\s+na\s+ba\b',
    ),
    SmallTalk.whereLive: RegExp(
      r'\bwhere\s+do\s+(?:you|u)\s+(?:live|stay)\b|\bwhere\s+(?:are|r)\s+(?:you|u)\s+from\b'
      r'|\bwhere\s+(?:are|r)\s+(?:you|u)\b(?!\s+(?:going|now|at))|\bwhere\s+is\s+your\s+home\b'
      r'|\bsaan\s+ka\s+(?:nakatira|naka-?stay|galing)\b|\bwhere\s+ka\s+nakatira\b'
      r'|\btaga[-\s]?saan\s+ka\b|\bnasaan\s+ka\b|\bsaan\s+(?:ang\s+)?(?:bahay|home)\s+mo\b',
    ),
    SmallTalk.gender: RegExp(
      r'\b(?:are|r)\s+(?:you|u)\s+(?:a\s+)?(?:girl|boy|woman|man|female|male|guy|lady)'
      r'(?:\s+or\s+(?:a\s+)?(?:girl|boy|woman|man|female|male))?\b'
      r"|\bwhat(?:'s|\s+is)\s+your\s+gender\b"
      r'|\b(?:babae|lalaki|girl|boy|female|male)\s+ka\s+ba\b'
      r'|\b(?:babae|girl)\s+(?:o|or)\s+(?:lalaki|boy)\s+ka\b|\bano\s+(?:ang\s+)?(?:kasarian|gender)\s+mo\b',
    ),
    SmallTalk.age: RegExp(
      r"\bhow\s+old\s+(?:are|r)\s+(?:you|u)\b|\bwhat(?:'s|\s+is)\s+your\s+age\b"
      r"|\bwhen(?:'s|\s+is)\s+your\s+(?:birthday|bday)\b|\bwhen\s+were\s+(?:you|u)\s+born\b"
      r'|\bilang\s+(?:taon|years?\s+old)\s+ka(?:\s+na)?\b|\bano\s+(?:ang\s+)?(?:edad|age)\s+mo\b'
      r'|\bkailan\s+(?:ang\s+)?(?:birthday|bday|kaarawan)\s+mo\b|\bkailan\s+ka\s+(?:ipinanganak|pinanganak|ginawa)\b'
      r'|\b(?:birthday|bday)\s+mo\s+kailan\b',
    ),
    SmallTalk.favColor: RegExp(
      r"\bwhat(?:'s|\s+is)\s+your\s+favou?rite\s+colou?r\b|\bdo\s+(?:you|u)\s+have\s+a\s+favou?rite\s+colou?r\b"
      r'|\bwhat\s+colou?r\s+do\s+(?:you|u)\s+like\b|\bfavou?rite\s+colou?r(?:\s+mo)?\b'
      r"|\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?(?:favou?rite\s+colou?r\s+mo|paborito\s+mong\s+kulay"
      r'|kulay\s+(?:ang\s+)?(?:gusto|paborito)\s+mo|kulay\s+mo|colou?r\s+(?:gusto\s+)?mo)\b'
      r'|\bpaboritong\s+kulay\s+mo\b',
    ),
    SmallTalk.favorite: RegExp(
      r"\bwhat(?:'s|\s+is)\s+your\s+favou?rite(?:\s+(?:thing|food|movie|song|animal|place|planet))?\b"
      r'|\bdo\s+(?:you|u)\s+have\s+a\s+favou?rite\b|\bfavou?rite\s+thing\b'
      r"|\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?(?:paborito|favou?rite)\s+mo\b"
      r"|\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?paborito\s+mong\s+(?:pagkain|bagay)\b"
      r'|\bmay\s+(?:paborito|favou?rite)\s+ka(?:\s+ba)?\b|\bpaborito\s+mong\s+(?:bagay|pagkain)\b'
      r'|\bfavou?rite\s+(?:food|thing)\s+mo\b|\bfavou?rite\s+mo\b',
    ),
    SmallTalk.dislikes: RegExp(
      r"\bwhat\s+(?:don't|dont|do\s+not)\s+(?:you|u)\s+like\b|\bwhat\s+do\s+(?:you|u)\s+(?:hate|dislike|not\s+like)\b"
      r'|\bwhat\s+annoys\s+(?:you|u)\b|\banything\s+(?:you|u)\s+dislike\b'
      r"|\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?(?:mga\s+)?(?:ayaw|hate|hates|kinaiinisan|pet\s+peeve)\s+mo(?:\s+talaga)?\b"
      r'|\bmay\s+(?:ayaw|hate)\s+ka(?:\s+ba)?\b'
      r"|\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?nakakainis\s+(?:sa\s+iyo|sa'?yo|sayo)(?!\w)",
    ),
    // H4d: panahon — bago ang "hello" ("good morning, umuulan dito" → rainy).
    SmallTalk.rainy: RegExp(
      r"\b(?:it'?s|it\s+is)\s+(?:still\s+|so\s+)?(?:raining|pouring)(?:\s+(?:here|outside|again|hard|dito))?\b"
      r'|\braining(?:\s+(?:again|here|dito|outside|hard))?\b|\brainy\s+day\b|\bheavy\s+rain(?:\s+here)?\b'
      r'|\bpouring\s+outside\b|\bumuulan(?:\s+(?:dito|here|diyan|nanaman|ulit))?\b|\bmaulan(?:\s+(?:dito|diyan))?\b'
      r'|\b(?:ang\s+lakas\s+ng|grabe\s+ang|grabeng)\s+(?:ulan|rain)\b|\bulan\s+(?:na\s+naman|nanaman)\b'
      r'|\bbumubuhos\s+(?:ang\s+)?ulan\b',
    ),
    SmallTalk.hot: RegExp(
      r"\b(?:it'?s|it\s+is)\s+(?:so\s+|really\s+|super\s+|too\s+|very\s+)?hot(?:\s+(?:here|outside|out\s+there))?\b"
      r'|\b(?:so|too|very)\s+hot(?:\s+(?:here|outside))?\b|\bthe\s+heat\s+is\s+(?:crazy|insane|unreal|too\s+much)\b'
      r'|\b(?:ang|sobrang|super|grabe\s+ang|grabeng)\s+init(?:\s+(?:dito|diyan|sa\s+labas))?\b'
      r'|\bmainit(?:\s+(?:dito|diyan|sa\s+labas))?\b|\b(?:sobrang|super)\s+hot\b|\bhot\s+na\s+hot\b'
      r'|\bnakakapaso\s+(?:ang\s+)?(?:init|araw)\b',
    ),
    SmallTalk.likes: RegExp(
      r'\bwhat\s+do\s+(?:you|u)\s+(?:like|enjoy)\b|\bwhat\s+are\s+(?:you|u)\s+into\b'
      r'|\bwhat\s+things\s+do\s+(?:you|u)\s+like\b'
      r"|\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?(?:mga\s+)?(?:gusto|hilig|like|likes)\s+mo(?:\s+talaga)?\b"
      r"|\bano\s+(?:yung|'yung)\s+mga\s+gusto\s+mo\b",
    ),

    // ── Ang 12 lumang kinds ──
    SmallTalk.areYouAi: RegExp(
      r'\btao\s+ka\s+(?:ba|ba\s+talaga)\b|\btotoo(?:ng\s+tao)?\s+ka\s+ba\b|\btotoong\s+tao\s+ka\b'
      r'|\b(?:are|r)\s+(?:you|u)\s+(?:a\s+)?(?:real\s+person|human|real|person|robot|bot|ai)\b'
      r'|\b(?:robot|bot|ai)\s+ka\s+(?:ba|lang)\b|\bai\s+ka\b|\bchatbot\s+ka\b'
      r'|\b(?:are|r)\s+(?:you|u)\s+(?:chatgpt|gpt|siri|alexa)\b|\bbuhay\s+ka\s+ba\b|\bmay\s+feelings?\s+ka\s+ba\b'
      r'|\bdo\s+(?:you|u)\s+have\s+feelings\b',
    ),
    // H4c: "sino gumawa sa'yo" → whoMadeYou, "what can you do" → whatCanYouDo.
    SmallTalk.whoAreYou: RegExp(
      r'\bsino\s+ka\b|\bwho\s+(?:are|r)\s+(?:you|u)\b|\bano\s+ka\s+ba\b'
      r"|\bwhat\s+are\s+you\b(?!\s+(?:doing|up))|\bano(?:ng|'ng)?\s+(?:ang\s+)?pangalan\s+mo\b"
      r"|\bwhat'?s\s+your\s+name\b|\bwhat\s+is\s+your\s+name\b"
      r'|\bintroduce\s+yourself\b|\bpakilala(?:la)?\s+(?:ka|mo\s+(?:ang\s+)?sarili\s+mo)\b',
    ),
    SmallTalk.affection: RegExp(
      r'\b(?:i\s+)?love\s+(?:you|ya)\b|\bmahal\s+(?:na\s+)?kita\b|\bily\b|\bi\s+like\s+you\b'
      r'|\bcrush\s+kita\b|\blabyu\b|\blab\s+(?:you|ya)\b|\bluv\s+(?:you|ya)\b|\bilysm\b|\bily2\b'
      r'|\blove\s+(?:you|ya)\s+(?:so\s+much|bestie|zoe)\b|\bmwa+h+\b|\bmua+h+\b|\bmwah\s*mwah\b|\bhugs?\b',
    ),
    SmallTalk.compliment: RegExp(
      r'\bang\s+(?:galing|talino|bait|cute|husay|astig)\s+mo(?:\s+talaga)?\b|\bgaling\s+mo\b'
      r"|\b(?:you'?re|you\s+are|your)\s+(?:so\s+|really\s+|the\s+)?(?:smart|great|amazing|awesome|helpful|best|cute|cool|nice|the\s+best)\b"
      r'|\bgood\s+job(?:\s+zoe)?\b|\bbest\s+ka\b|\bidol\s+kita\b|\bgood\s+bot\b'
      r'|\bthe\s+best\s+ka\b|\bang\s+astig\s+mo\b|\bslay\b|\bperiod+t?\b|\bgoat\b|\blodi\b|\bidol\b'
      r'|\byou\s+rock\b|\bang\s+(?:ganda|cute|sweet|galing)\s+mo\s+naman\b|\bgaling\s+galing\b'
      r'|\b(?:so|super|sobrang)\s+(?:helpful|smart|cool)\b|\bang\s+helpful\s+mo\b|\bnaks\b|\bnice\s+(?:zoe|bot)\b'
      r'|\bang\s+(?:ganda|cute|sweet)\s+mo\b|\byou\s+slay\b|\byou\s+ate\b(?!\s+(?:na|already)\b)|\bate\s+(?:that|mo\s+yun)\b',
    ),
    SmallTalk.bored: RegExp(
      r"\bbored\s+(?:na\s+)?ako\b|\bi'?m\s+(?:so\s+)?bored\b|\bi\s+am\s+(?:so\s+)?bored\b|\bnakakabagot\b"
      r'|\bnababagot\s+(?:na\s+)?ako\b|\bwala\s+akong\s+(?:magawa|ginagawa)\b|\bnothing\s+to\s+do\b'
      r'|\bboring\b|\bbored\b|\bnakakaboring\b|\bbagot\s+na\s+bagot\b|\bwala\s+magawa\b|\bboredom\b'
      r'|\bso\s+bored\b|\bbored\s+af\b|\bnaiinip\s+(?:na\s+)?ako\b|\bnakakainip\b',
    ),
    SmallTalk.goodNight: RegExp(
      r'\bgood\s*night\b|\bg\x27?night\b|\bnighty?\s*night\b|\bgn\b'
      r'|\b(?:tulog|matutulog|matulog|sleep)\s+na\s+(?:ako|me|muna\s+ako|muna)\b'
      r"|\bi'?m\s+(?:going\s+to\s+)?(?:sleep|bed)\b|\bgoing\s+to\s+(?:sleep|bed)\b|\bsleep\s+well\b"
      r'|\bpahinga\s+na\s+ako\b|\bnyt\b|\bgnyt\b|\bgoodnyt\b|\bnight\s+night\b|\bnite\b|\bgood\s*nite\b'
      r'|\b(?:sleepy|antok|inaantok)\s+na\s+(?:ako|me)\b|\bi\x27?m\s+sleepy\b|\bsweet\s+dreams\b'
      r'|\btutulog\s+na\s+ako\b|\bhihiga\s+na\s+ako\b|\bbedtime\b',
    ),
    SmallTalk.bye: RegExp(
      r'\bby+e+(?:\s*by+e+)?\b|\bbabye\b|\bsee\s+(?:you|ya)(?:\s+(?:later|tomorrow|soon|bukas|mamaya|around|again))?\b'
      r'|\bpaalam\b|\b(?:alis|aalis)\s+na\s+(?:ako|muna\s+ako|muna)\b|\bttyl\b'
      r'|\btalk\s+(?:to\s+you\s+)?later\b|\blater\s+zoe\b|\bsige\s+na\s+zoe\b|\bingat\b|\btake\s+care\b'
      r'|\bcatch\s+you\s+later\b|\bhanggang\s+sa\s+muli\b|\bgtg\b|\bg2g\b|\bgotta\s+go\b|\bbrb\b'
      r'|\blaters?\b|\bpeace\s+out\b|\bciao\b|\bbye\s+na\b|\buna\s+na\s+(?:ako|ko)\b|\balis\s+na\s+ko\b'
      r'|\bsee\s+(?:you|ya)\s+around\b|\bbalik\s+(?:ako|ko)\s+(?:later|mamaya)\b|\bbabalik\s+ako\b',
    ),
    SmallTalk.whatDoing: RegExp(
      r"\b(?:ano|anong|ano'ng)\s+(?:ang\s+)?ginagawa\s+mo\b|\bwhat\s+(?:are\s+)?(?:you|u)\s+doing\b"
      r"|\bwhat\s+(?:are\s+)?(?:you|u)\s+up\s+to\b|\bwhat'?re\s+you\s+(?:doing|up\s+to)\b|\bwyd\b"
      r'|\bbusy\s+ka\s+ba\b|\bano\s+(?:ang\s+)?pinagkakaabalahan\s+mo\b|\bnag-?aano\s+ka\b'
      r'|\bwhat(?:\x27?s|\s+is)\s+(?:you|u)\s+doing\b|\bwhatcha\s+doing\b|\bwhat\s+u\s+up\s+to\b'
      r'|\bano\s+(?:ang\s+)?trip\s+mo\b|\bbusy\s+(?:you|u)\b|\bare\s+(?:you|u)\s+busy\b',
    ),
    SmallTalk.howAreYou: RegExp(
      r'\b(?:kumusta|kamusta|musta)\s+(?:ka|ikaw|ang\s+araw\s+mo|day\s+mo)\b'
      r'|\bhow\s+(?:are\s+|r\s+)?(?:you\s+|u\s+|ya\s+)?doin(?:g)?\b'
      r'|\bhow\s+(?:are|r)\s+(?:you|u|ya)\b|\bhow\x27?s\s+(?:it\s+going|your\s+day|life|everything|things)\b'
      r'|\bhow\s+have\s+you\s+been\b|\bhru\b'
      r'|\b(?:ok|okay|ayos)\s+ka\s+(?:lang|ba)\b|\bare\s+you\s+(?:ok|okay|good|fine|alright)\b'
      r'|\bmabuti\s+ka\s+ba\b|\bpagod\s+ka\s+(?:na\s+)?ba\b|\bhbu\b|\bwbu\b|\bikaw\s+(?:ba|naman)\b'
      r'|\b(?:you|u)\s+(?:good|ok|okay|alright)\b|\bhow\x27?s\s+(?:you|u)\b|\bhow\s+(?:was|is)\s+(?:your|ur)\s+day\b'
      r'|\b(?:oks|g)\s+ka\s+(?:lang|ba)\b|\bmusta\s+na\b|\bkumusta\s+na\b|\bkamusta\s+na\b'
      r'|\bhow\x27?s\s+(?:the\s+)?(?:vibes?|life)\b|\bwhat\x27?s\s+good\b|\bhow\s+(?:you|u)\s+been\b'
      r'|\bokay\s+ka\s+lang\s+ba\b|\bayos\s+ka\s+lang\s+ba\b|\bmasaya\s+ka\s+ba\b|\bhappy\s+ka\s+ba\b',
    ),
    SmallTalk.haveYouEaten: RegExp(
      r'\b(?:kumain|nag[\s-]?lunch|nag[\s-]?dinner|nag[\s-]?breakfast|nag[\s-]?almusal|nag[\s-]?hapunan|nagtanghalian)\s+ka\s+(?:na|ba)\b'
      r'|\bkain\s+ka\s+na\b|\bkain\s+na\s+tayo\b|\bhave\s+(?:you|u)\s+eaten\b|\bdid\s+(?:you|u)\s+eat\b'
      r'|\b(?:you|u)\s+ate\s+(?:na|already)\b|\bate\s+(?:you|u)\s+(?:na|already)\b|\bnakakain\s+ka\s+na\b'
      r'|\bkumain\s+ka\s+na\s+ba\b|\bnagkape\s+ka\s+na\b',
    ),
    SmallTalk.letsChat: RegExp(
      r'\bkwentuhan\s+(?:tayo|naman)\b|\bkuwentuhan\s+(?:tayo|naman)\b|\btara\s+(?:chika|kwentuhan|usap)\b'
      r'|\busap\s+tayo\b|\b(?:wanna|want\s+to)\s+(?:chat|talk)\b|\blet\x27?s\s+(?:chat|talk)\b'
      r'|\bwhat\x27?s\s+the\s+tea\b|\bspill\s+(?:the\s+)?tea\b|\bmay\s+chika\s+ka\b|\bchika\s+mo\s+naman\b'
      r'|\btalk\s+to\s+me\b|\bkausapin\s+mo\s+(?:ako|ko)\b|\bsamahan\s+mo\s+(?:ako|ko)\b'
      r'|\bkwento\s+ka\s+naman\b|\bentertain\s+me\b|\bchat\s+tayo\b',
    ),
    SmallTalk.hello: RegExp(
      r"\bwa+s+u+p+\b|\bwa+z+u+p+\b|\bwas+ap\b|\bwhat'?s\s*up\b|\bwhats\s*up\b|\bsup\b|\bwazzap\b"
      r"|\b(?:ano|anong|ano'ng|anu|anung)\s+(?:ang\s+)?(?:ganap|balita|chika|kwento|news)\b|\bchika\s+naman\b"
      r'|\b(?:kumusta|kamusta|musta)\b|\bhe?l+o+\b|\bhi+\b|\bhe+y+\b|\byo+\b|\bhowdy\b|\bhiya\b|\bheya\b'
      r'|\bey+\b|\buy+\b|\boy+\b|\bhoy+\b|\bhai\b|\bgood\s+(?:morning|afternoon|evening|day|am|pm)\b'
      r'|\bmagandang\s+(?:umaga|tanghali|hapon|gabi|araw)\b|\bgm\b|\bgood\s+eve\b'
      r"|\bw+(?:a|u)+(?:s+|d+|z+)+u+p+\b|\bwh?a+d+u+p+\b|\bwhaddup\b|\bwsup\b|\bwhat\x27?s\s+(?:poppin|popping|crackin|new)\b"
      r'|\bwhat\s+is\s+up\b|\bheyy+o+\b|\bhey\s+hey\b|\byo+w+\b|\bhellurr*\b|\bhelloo+\b|\bhallo+\b|\bhola\b'
      r'|\bhey\s+(?:bestie|besh|bes|sis|bro|girl|dude)\b|\bhi\s+(?:bestie|besh|bes|sis|bro)\b|\bbestie\b|\bbeshie\b'
      r'|\bomg\s+hi\b|\bi\x27?m\s+back\b|\bback\s+na\s+(?:ako|ko)\b|\b(?:andito|nandito|nandito)\s+na\s+(?:ako|ko)\b'
      r'|\banong\s+meron\b|\bano\s+(?:ang\s+)?(?:bago|latest)\b|\bmusta\s+(?:mga\s+)?(?:bes|beh)\b|\bkamustasa\b'
      r'|\bgood\s+vibes\b|\bwagwan\b|\bayo+\b',
    ),
  };

  /// Mga salitang hindi nagbabago ng ibig sabihin ("zoe", "po", "naman"…).
  static final _filler = RegExp(
    r'\b(?:zoe|zoey|po|ba|na|naman|nga|ha|lang|din|rin|ulit|again|too|also|there|beh|bes|besh|sis|bro|pre'
    r"|dude|ate|kuya|friend|bff|lods|haha\w*|hehe\w*|hihi\w*|lol|ok|okay|sige|ah|eh|oh|so|well|hm+|uhm+|um+"
    r"|ikaw|you|ya|u|kita|today|ngayon|tonight|mamaya|pala|talaga|really|ngayong|araw|day|now|my|dear"
    r"|again|and|at|tapos|then|kaya|ano|anu|is|it|ate|muna|please|pls|sana|baby|babe|like|literally"
    r"|omg|omgg+|grabe|mga|much|af|huy|uyy+|bestie|besh|beshie|girl|guys|fam|bruh|bro|sis|men|pare|tol|par|dzai"
    r"|rn|right|kasi|eh|diba|db|noh|no|yah|yeah|yes|yup|oo|aww+|ayy+|ey+|hmp|heh|xd|lmao|lmfao|ugh)\b",
  );

  static final _nonWord = RegExp(r"[^a-z0-9'\s-]");

  /// "wassup zoe" → hello; "kumusta ka?" → howAreYou; "hi zoe, ano ganap ko?" → null.
  /// [lower] = ChatRouter.clean(text) (maliit na titik, text-speak na naayos).
  static SmallTalk? read(String lower) {
    SmallTalk? found;
    var rest = lower.replaceAll(_nonWord, ' ');
    for (final e in _rules.entries) {
      if (!e.value.hasMatch(rest)) continue;
      found ??= e.key;
      rest = rest.replaceAll(e.value, ' ');
    }
    if (found == null) return null;
    rest = rest.replaceAll(_filler, ' ').replaceAll(RegExp(r"[\s'-]+"), ' ').trim();
    return rest.isEmpty ? found : null;
  }
}