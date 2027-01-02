/// Anong klaseng "hindi tayo nagkaintindihan" ang sinabi ng user.
enum RepairKind {
  /// "what do you mean?", "huh?", "di ko gets", "ano daw?" → hindi malinaw.
  explain,

  /// "not that", "wrong answer", "hindi yan ang tanong ko" → mali ang sagot.
  wrong,

  /// "say that again", "paki ulit" → ulitin ang huling sinabi.
  repeat,
}

/// chat-1 — Tungkol sa HULING SAGOT ni Zoe ang mensahe. PURE (walang Qwen).
///
/// Dati, ang "what do you mean" ay napupunta sa comfort ("Tungkol ba ito
/// sa…?") o sa Knowledge. Ngayon, bumabalik si Zoe sa huli niyang sinabi.
///
/// BUONG MENSAHE lang ang binabasa:
///   "what do you mean?"               → explain
///   "what do you mean by inflation?"  → null (bagong tanong)
///   "hindi ko maintindihan"           → explain
///   "hindi ko maintindihan ang math"  → null (kuwento)
class RepairRules {
  RepairRules._();

  static const _tail = r"(?:\s+(?:po|ba|nga|naman|kasi|eh|e|zoe|again|ulit|uli|talaga|lang|na|pa|please|pls|bro|beh|mo|ka|sir|maam|ha|you|there|hm+|huh|haha|hehe))*";
  static const _lead = r"^(?:(?:zoe|uy|oy|hey|hi|wait|teka|teka lang|sorry|sori|ah|eh|oh|um+|uh+|hmm*|so|and|but|pero|no|nope|hala|ay|luh|ok|okay|e|lol|wtf|omg|anu ba|ano ba)\s+)*";

  static RegExp _all(String body) => RegExp('$_lead(?:$body)$_tail\$');

  static const _that = r'(?:that|this|it|these|those|u|you|ur|your (?:answer|reply|message))';

  static final _rules = <(RepairKind, RegExp)>[
    (
      RepairKind.repeat,
      _all(r'(?:can you |could you |please )?(?:say|repeat) (?:that|it|yourself|what you said)(?: again)?|come again|one more time|excuse me|pardon(?: me)?|(?:say|one more) (?:again|time)'
          r'|paki[\s-]?ulit(?: mo)?(?: (?:nga|ang sinabi mo))?|ulitin mo(?: (?:nga|yun|yan|ang sinabi mo))?|ano ulit(?: (?:yun|yon|sinabi mo))?'
          r'|what did you (?:just )?say')
    ),
    (
      RepairKind.explain,
      _all('h+u+h+|hu|ha|hah|what|wut|wat|ano|anu|eh\\?'
          '|what do (?:you|u) mean(?: by)?(?: (?:that|this|it))?|what did (?:you|u) mean(?: by)?(?: (?:that|this|it))?|(?:you|u) mean what'
          '|what does (?:that|this|it) (?:even )?mean|what(?:\'?s| is| was) (?:that|this|it)(?: (?:mean|supposed to mean|about))?'
          '|what (?:are|r) (?:you|u) (?:even )?(?:talking about|saying|on about)|(?:i\'?m )?not sure what (?:are you|you are|you\'?re|you) (?:talking about|saying|mean)'
          "|i (?:really |still )?(?:don'?t|dont|do not|didn'?t|didnt|did not|can'?t|cant) (?:get|understand|follow|catch)(?: $_that)?(?: at all)?(?: what (?:you|u) (?:said|mean|meant|are saying))?"
          '|(?:that|it|you|this|your (?:answer|reply)) (?:doesn\'?t|does not|didn\'?t|did not|don\'?t|dont|makes?|make|made) (?:make )?(?:no |any )?sense|makes? no sense|you lost me|you\'?re not making (?:any )?sense|excuse me what|say what|what now|meaning'
          '|(?:i\'?m |i am |im )(?:a bit |so |really |still |a little )*(?:confused|lost)(?: (?:by|with|about|at))? (?:your (?:answer|reply|message)|that|this|it|you|what you (?:said|mean))'
          '|(?:hindi|di) kita (?:ma-?gets|gets|maintindihan|naiintindihan|naintindihan|na-?gets)|ang hirap mong (?:intindihin|maintindihan)|ano(?:ng)? (?:ang )?(?:meaning|kahulugan) (?:nyan|niyan|nun|niyon|noon|nito|ng sinabi mo)'
          '|(?:you\'?re|you are|that\'?s|that is|it\'?s) (?:so )?(?:confusing(?: me)?|unclear|not (?:clear|making sense))'
          '|(?:can you |could you |please |tell me )?(?:explain|clarify)(?: (?:that|this|it|what (?:you|u) (?:mean|meant|said)|yourself))?(?: again| better| more simply)?|tell me what (?:is that|that is|that means|you mean)'
          '|(?:ano|anu)(?:ng)?(?: ang)? ibig (?:mong |mo |mo ng )?sabihin(?: (?:mo|nyan|niyan|nun|niyon|nito|yan|yun))?|(?:ano|anu) (?:daw|raw|yun|yon|yan|iyan|iyon|to|ito|yung sinasabi mo|sinasabi mo|sinabi mo)'
          '|(?:ano|anu)? ?(?:ang |yung )?(?:pinagsasabi|sinasabi) mo|(?:hindi|di|diko|hnd) ?(?:ko )?(?:pa |rin |din |na |po |talaga )*(?:gets|ma-?gets|na-?gets|maintindihan|naintindihan|naiintindihan|maunawaan|makuha|nakuha|masundan|nasundan|mainitindihan)(?: (?:yan|yun|yon|iyon|ka|ikaw|(?:ang |yung )?(?:sagot|sinabi|sinasabi) mo))?'
          '|ang (?:labo|gulo)(?: mo| naman| nyan| niyan| ng (?:sagot|sinabi|sinasabi) mo)?|(?:malabo|magulo)(?: yan| yun| sagot mo)?|linawin mo(?: (?:yan|yun))?|(?:i-?explain|ipaliwanag|paliwanag|paki-?\\s?explain|paki-?\\s?linaw)(?: mo)?(?: (?:yan|yun|ulit|nga))?')
    ),
    (
      RepairKind.wrong,
      _all("not (?:that|this)(?: one)?|(?:that'?s|thats|that is|this is|it'?s) (?:not (?:it|right|correct|true|what i (?:asked|meant|mean|said|want|wanted|needed|was asking|am asking)(?: (?:for|about|you))?|(?:the|my) (?:answer|question))|wrong|incorrect)"
          "|(?:wrong|incorrect)(?: (?:answer|one|reply))?|(?:you'?re|you are|ur|your answer is|that answer is) (?:wrong|mistaken|incorrect)|you (?:got (?:it|that|me) wrong|misunderstood(?: me| it)?|didn'?t (?:answer|understand)(?: (?:me|my question|that|the question))?)"
          "|i (?:didn'?t|did not|never) (?:ask|say|mean) (?:for )?(?:that|you that|this)|i(?:'?m| am|'?m| was)? not asking (?:for |about )?(?:that|this|you that)"
          '|(?:hindi|di|hnd)(?: (?:naman|kasi|po))* (?:yan|yun|yon|iyan|iyon|ito|to|ganyan|ganun|ganon|tama)(?: (?:ang |yung )?(?:tanong|tinatanong|tinanong|sinasabi|sinabi|gusto|hinahanap|sagot|ibig)(?: ko(?:ng)?| kong| mo)?(?: (?:sabihin|itanong|malaman|sa tanong ko))?)?'
          '|(?:hindi|di) mo (?:naman )?(?:sinagot|nasagot|naintindihan|na-?gets|gets)(?: (?:ang )?(?:tanong ko|sinabi ko|ako))?'
          '|(?:still )?(?:not (?:right|correct|related|it)|wrong again)|(?:that\'?s |that is |it\'?s )?(?:irrelevant|unrelated|off topic|not related)(?: to (?:my question|what i (?:asked|said|meant)))?|(?:no )?i mean(?:t)? something else|iba (?:ang|yung) (?:ibig kong sabihin|tanong ko|tinatanong ko)|try again|answer (?:my question|properly|me properly)'
          '|ang layo (?:naman )?(?:ng|nang) (?:sagot|sinabi) mo|(?:wala|walang) (?:namang |naman )?kinalaman(?: (?:yan|yun|ang sagot mo|sa tanong ko))*|(?:sagutin|ayusin) mo (?:nga |naman )?(?:ang |yung |nang |ng )?(?:tanong ko|sagot mo|maayos)'
          '|mali(?: (?:yata|ata|talaga|pa|rin|din|yan|yun|iyan|iyon|ka|to|ito|naman))*(?: (?:ang |yung )?(?:sagot|intindi|pagkaintindi|pagkakaintindi)(?: mo)?)?|iba (?:naman )?(?:ang |yung )?(?:sinagot|sagot|sinabi) mo')
    ),
  ];

  static final _junk = RegExp(r"[^a-z0-9' -]+");

  /// Tungkol ba sa huling sagot ang buong [text]? null = hindi.
  static RepairKind? read(String text) {
    final t = text
        .toLowerCase()
        .replaceAll(RegExp('[’‘`´]'), "'")
        .replaceAll(_junk, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (t.isEmpty) return RegExp(r'^\s*\?+\s*$').hasMatch(text) ? RepairKind.explain : null;
    if (t.length > 60) return null;
    for (final (kind, rx) in _rules) {
      if (rx.hasMatch(t)) return kind;
    }
    return null;
  }
}