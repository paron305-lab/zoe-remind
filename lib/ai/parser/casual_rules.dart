/// Karaniwang kuwentuhan na may sariling nakasulat na sagot.
enum CasualKind {
  /// "can I ask you something?", "may itatanong ako sa'yo" → sige, tanong lang.
  askMe,

  /// "do you remember me?", "naaalala mo ba ako?"
  rememberMe,

  /// "what do you know about me?", "ano ang alam mo tungkol sa akin?" → listahan
  /// ng mga natandaan (galing sa memories; hindi nakasulat na linya).
  aboutMe,

  /// "how is it being my friend?", "what is it like being my assistant?"
  beingZoe,

  /// "what makes you different from other apps?"
  different,

  /// "what can we talk about?", "ano pwede nating pag-usapan?"
  topics,

  /// "guess what happened", "hulaan mo kung nasaan ako"
  guess,

  /// "what's the weather today?", "ano ang balita ngayon?" → walang internet si Zoe.
  live,

  /// "i'll tell you later", "mamaya ko na ikkwento"
  tellLater,

  /// "do you get tired of me?", "nagsasawa ka na ba sa akin?"
  tiredOfMe,
}

/// chat-1 — Mga tanong at pambungad na tungkol kay Zoe o sa usapan, na dati ay
/// napupunta sa notes ("what … my"), sa Knowledge ("talk", "guess") o sa
/// comfort. PURE, buong mensahe lang.
class CasualRules {
  CasualRules._();

  static const _lead = r"^(?:(?:zoe|hi|hello|hey|uy|oy|so|wait|teka|ok|okay|btw|um+|ah|eh)[\s,]+)*";
  static const _tail = r"(?:\s+(?:po|ba|zoe|naman|nga|please|pls|lang|today|ngayon|sana|muna|ha|now|right now))*$";
  static RegExp _all(String body) => RegExp('$_lead(?:$body)$_tail');

  static final _rules = <(CasualKind, RegExp)>[
    (
      CasualKind.askMe,
      _all(r"(?:can|could|may|let me) (?:i )?(?:just )?ask (?:you )?(?:a |some )?(?:something|question|questions|anything)|i(?:'ve got| have| got|'ll ask)? (?:a |some |another )?questions?(?: for you)?|i (?:want|need|wanna) (?:to )?ask (?:you )?(?:something|a question)"
          r"|may (?:itatanong|tanong|gusto akong itanong|itanong)(?: (?:ako|ko|lang ako))?(?: (?:sa'?yo|sayo|sa iyo))?|(?:pwede|puwede)(?: ba)?(?: (?:akong|ako|bang|kitang))? (?:magtanong|tanungin|may itanong|kausapin|makausap)(?: (?:sa'?yo|sayo|ka|ako))?"
          r"|(?:pwede|puwede) ba kitang (?:tanungin|kausapin|makausap)|patanong(?: ako)?|can (?:we|i) talk(?: to you)?|(?:pwede|puwede) ba tayong mag-?usap")
    ),
    (
      CasualKind.rememberMe,
      _all(r"do (?:you|u) (?:still )?(?:remember|know) me|(?:na)?aalala mo (?:pa )?(?:ba )?(?:ako|ko)|(?:kilala|natatandaan|tanda) mo (?:pa )?(?:ba )?(?:ako|ko)|remember me")
    ),
    (
      CasualKind.aboutMe,
      _all(r"what (?:do|did|have) (?:you|u) (?:already )?(?:know|remember|saved?|remembered|learned|learn) about me(?: so far)?|what things do you (?:know|remember) about me|tell me what you (?:know|remember) about me|show (?:me )?(?:what you (?:know|remember) about me|my memories|my memory)"
          r"|(?:ano|anong|ano-ano)(?: ba| nga)*(?: ang| yung)?(?: mga)? (?:alam|natatandaan|natandaan|naaalala|tanda|naka-?save|na-?save) mo(?: na)? (?:tungkol|about|patungkol)?(?: sa)? ?(?:akin|sakin|saken|me)|(?:ipakita|pakita) mo(?: ang| yung)?(?: mga)? (?:alam|natatandaan) mo (?:tungkol )?(?:sa akin|sakin)")
    ),
    (
      CasualKind.beingZoe,
      _all(r"(?:how|what)(?:'s| is| was| does| do)? (?:it|it feel) (?:feel(?:s|ing)? )?(?:like )?(?:to be|to become|being|becoming) (?:my |an? |zoe)?(?:\w+ )?(?:friend|assistant|companion|buddy|ai|app|zoe|robot|you)?|do you (?:like|enjoy) (?:being|helping|talking (?:to|with)) (?:my |an? )?(?:\w+ )?(?:friend|assistant|ai|me|companion)"
          r"|(?:kumusta|kamusta|ano)(?: ang| ba)?(?: pakiramdam)?(?: ang| ng)? (?:maging|pagiging) (?:\w+ )?(?:kaibigan|assistant|ai|friend|zoe)(?: ko)?|masaya ka ba(?: na)? (?:kasama|kausap|kaibigan) (?:mo )?(?:ako|ko|kita)")
    ),
    (
      CasualKind.different,
      _all(r"(?:what|how) (?:makes|are|is) (?:you|zoe) (?:so )?(?:different|special|unique)(?: (?:from|to|than|compared to) .{2,40})?|why (?:should i|would i) (?:use|choose|pick) you(?: .{2,30})?"
          r"|(?:ano|anong)(?: ang| ba ang)? (?:pinagkaiba|pinagkaibahan|kaibahan|pagkakaiba|espesyal|special) (?:mo|sa'?yo|sayo)(?: (?:sa|kay) .{2,40})?|bakit (?:ikaw|kita) (?:ang )?(?:pipiliin|gagamitin)(?: ko)?")
    ),
    (
      CasualKind.topics,
      _all(r"what (?:can|should|do|could) we (?:talk|chat) about|what do you want to (?:talk|chat) about|let'?s talk about something|ano(?:ng)?(?: ang)?(?: (?:pwede|puwede|magandang?|gusto mong))? (?:nating |natin |ba nating )?(?:pag-?usapan|mapag-?uusapan|pag-?uusapan)(?: natin)?|anong topic(?: natin)?")
    ),
    (
      CasualKind.live,
      _all(r"(?:what|how)(?:'s| is|s)? the (?:weather|temperature|traffic|news)(?: like)?(?: (?:in|sa|on) \w+(?: \w+)?)?(?: (?:today|now|tomorrow|tonight|this week))?|(?:what|how)(?:'s| is|s)? (?:weather|temperature|traffic|news)(?: (?:in|sa|on) \w+)? (?:today|now|tomorrow|tonight|this week)|(?:will|is) it (?:going to )?(?:rain|raining)(?: (?:today|now|tomorrow|tonight|later))?"
          r"|(?:ano|anong|anu|kumusta|kamusta)(?: ba)?(?: ang| ang mga)? (?:weather|panahon|temperatura|traffic|trapik|balita|news)(?: (?:sa|dito sa|dito|in) ?\w*)?(?: (?:ngayon|today|bukas|mamaya|kanina|ngayong araw))+|uulan ba(?: (?:ngayon|bukas|mamaya|dito))*"
          r"|(?:what|ano|anong|magkano|how much)(?:'s| is| ang)?(?: the)? (?:exchange rate|palitan ng \w+|dollar rate|dolyar|gas price|presyo ng (?:gas|gasolina|bitcoin)|price of (?:gas|bitcoin|gold))(?: (?:today|now|ngayon))?|(?:any |may |ano ang )?(?:latest )?(?:news|balita|score)(?: ba)? (?:today|now|ngayon|kagabi)(?: .{2,30})?")
    ),
    (
      CasualKind.guess,
      _all(r"(?:can you )?guess (?:what|who|where)(?: (?:happened|i (?:did|got|am|saw|ate|met|bought|found)|just happened|i'?m (?:doing|eating)))?|hulaan mo(?: (?:kung )?(?:ano|sino|nasaan|saan|bakit)(?: (?:ang )?(?:nangyari|ginawa ko|binili ko|ako|kasama ko|kinain ko|nakita ko|ginagawa ko))?)?|(?:alam|knows?) mo (?:ba )?(?:kung )?(?:ano|anong) nangyari|you know what happened|may (?:ikukwento|ikkwento|kwento|chika|sasabihin) ako(?: (?:sa'?yo|sayo))?")
    ),
    (
      CasualKind.tellLater,
      _all(r"(?:i(?:'ll| will| can)?|let me|i'm going to|ill) (?:tell|explain|share|show)(?: (?:it|this|that))?(?: (?:to )?you)?(?: (?:about )?(?:it|this|that|everything|more))? (?:later|tomorrow|tonight|soon|after|next time)"
          r"|(?:mamaya|bukas|saka)(?: ko)?(?: na| ko)*(?: lang)? (?:ikkwento|ikukuwento|ikukwento|ikwento|ikuwento|sasabihin|sabihin|ishe-?share|ipapaliwanag)(?: ko)?(?: (?:sa'?yo|sayo|sa iyo))?|(?:ikkwento|ikukwento|ikukuwento|sasabihin|sabihin) ko(?: na lang| nalang)?(?: (?:sa'?yo|sayo))? (?:mamaya|bukas|later)")
    ),
    (
      CasualKind.tiredOfMe,
      _all(r"(?:do|are|will) (?:you|u) (?:ever )?(?:get |getting |be )?(?:tired|sick|bored|annoyed|fed up) (?:of|with|by) (?:me|my \w+)(?: \w+)?|am i (?:annoying|bothering|too much for|disturbing)(?: (?:you|u))?|(?:nagsasawa|naiinis|napapagod|nakukulitan|na-?a?annoy) ka (?:na )?ba (?:sa akin|sakin|saken)|makulit ba ako|istorbo ba ako")
    ),
  ];

  /// [lower] = ChatRouter.clean(text). null = hindi.
  static CasualKind? read(String lower) {
    final t = lower.replaceAll(RegExp('[’‘`´]'), "'").replaceAll(RegExp(r"[^a-z0-9' -]+"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty || t.length > 90) return null;
    for (final (kind, rx) in _rules) {
      if (rx.hasMatch(t)) return kind;
    }
    return null;
  }
}
