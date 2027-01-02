import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_shorthand.dart';

/// Isang bahagi ng mensahe na may sariling tanong.
class KnowledgePart {
  const KnowledgePart(this.text, this.shown, {this.refersBack = false, this.fromList = false, this.derived = false, this.orElse});

  /// Ang hahanapin (napalitan na ang "siya" / "ito" ng paksa ng nauna).
  final String text;

  /// Ang mismong salita ng user ("kailan siya namatay") — para sa
  /// "Hindi ko pa alam ang bahaging ito: …".
  final String shown;

  /// "siya / ito / it / they…" ang paksa → galing sa naunang bahagi.
  final bool refersBack;

  /// Kapag walang sagot ang [text] ("bakit nangyari ang inflation"), ito naman
  /// ("ano ang inflation").
  final String? orElse;

  /// Binuo mula sa kuwento o sa "hindi ko alam kung ano ang X" — hindi ito ang
  /// mismong mensahe.
  final bool derived;

  /// Galing sa listahan ("capital ng france, germany at italy").
  final bool fromList;

  @override
  String toString() => fromList ? '$text (list)' : text;
}

/// Polish 2 — Hinahati ang halo-halong mensahe sa magkakahiwalay na tanong.
/// PURE (walang database, walang Qwen).
///
///   "sino si rizal at kailan siya namatay?"  → "sino si rizal" · "kailan rizal namatay"
///   "ano ang api? paano ito ginagamit?"       → "ano ang api" · "paano api ginagamit"
///   "may exam kami bukas, ano ang dna?"       → "ano ang dna" (inaalis ang kuwento)
///   "ano ang capital ng france at italy?"     → [lists]: "…ng france" · "…ng italy"
///
/// Ang "at / and" ay hinahati LANG kapag tanong na salita ang kasunod —
/// "pagkakaiba ng virus at bacteria" ay iisang tanong.
class KnowledgeParts {
  KnowledgeParts._();

  /// Pinakamaraming tanong na sinasagot sa isang mensahe.
  static const maxParts = 5;

  /// Mas mahabang mensahe kaysa sa [KnowledgeDetector.maxLength] ang kaya rito
  /// (kuwento + tanong); ang bawat bahagi ang dapat pasok sa limit.
  static const maxLength = 400;

  static const _q = r"(?:ano(?:ng)?|anu(?:ng)?|sino(?:ng)?|kailan|kelan|saan(?:g)?|nasaan|bakit|bat|paano|pano|papaano"
      r"|ilan(?:g)?|gaano|alin(?:g)?|magkano|what(?:'s|s)?|who(?:'s|s)?|when|where|why|how|which"
      r"|explain|define|describe|ipaliwanag|i-?explain|tell me about|compare|ikumpara|can|does|is|are)";

  // " at kailan…", ", tapos paano…", "tsaka ano…", " and why…"
  static final _join = RegExp(
    '(?:\\s*,)?\\s+(?:at|and|tsaka|saka|chaka|tapos|then|also|pati|plus|&)(?:\\s+(?:also|din|rin|yung))?\\s+(?=$_q\\b)'
    '|\\s*,\\s*(?=(?:ano(?:ng)?|sino(?:ng)?|kailan|kelan|saan|nasaan|bakit|paano|pano|magkano|gaano|what|who|when|where|why|how|(?:paki)?explain|i-?explain|ipaliwanag|tell me)\\b)',
    caseSensitive: false,
  );

  static final _sentence = RegExp(r'(?<=[?!])\s*|(?<=[a-z\)]{2}\.)\s+|\n+', caseSensitive: false);

  static final _ask = RegExp(
    r"\b(?:ano|anong|anu|anung|sino|sinong|kailan|kelan|saan|saang|nasaan|bakit|paano|pano|papaano|ilan|ilang|gaano|alin|aling"
    r"|magkano|what|what's|whats|who|who's|whos|when|where|why|how|which|explain|define|describe|ipaliwanag|tell me about|compare|ikumpara)\b",
    caseSensitive: false,
  );

  // Tanong na salita na totoong simula ng tanong pagkatapos ng kuwento:
  // "nacurious ako sino ba si lapu-lapu". Hindi ang "when i was…" / "kapag".
  static final _story = RegExp(
    r"\b(?:ako|kami|ko|namin|i|i'm|im|we|my|me|kanina|kahapon|bukas|exam|quiz|assignment|homework|curious|nacurious|napaisip"
    r"|nabasa|narinig|pinag-?aaralan|teacher|prof)\b",
    caseSensitive: false,
  );
  static final _storyAsk = RegExp(
    r"\b(?:(?:ano|sino)(?:ng)? (?:ba |nga |po )*(?:ang|si|sina|yung|ibig)|(?:kailan|kelan|saan|nasaan|bakit|paano|pano) (?:ba |nga |po )*\w+"
    r"|what(?:'s| is| are| was| were| causes| does)|who(?:'s| is| was| were| discovered| invented)|how (?:does|do|did|is|are)|why (?:is|are|do|does|did|was)"
    r"|when (?:is|was|did|were)|where (?:is|was|are))\b",
    caseSensitive: false,
  );

  static final _back = RegExp(
    r"\b(?:siya|sya|niya|nya|ito|iyon|iyan|yun|yan|yon|dito|nito|niyan|niyon|sila|nila|kanya|it|its|they|them|their|he|she|his|her|him|this|that|these|those|there|doon|roon)\b",
    caseSensitive: false,
  );

  static final _person = RegExp(
    r'\b(?:siya|sya|niya|nya|sila|nila|kanya|he|she|they|his|her|him|them|their)\b',
    caseSensitive: false,
  );

  static final _compare = RegExp(
    r'\b(?:pagkakaiba|pinagkaiba|pinagkakaiba|difference|differences|compare|versus|vs|between|kumpara|relasyon|relationship|ugnayan)\b',
    caseSensitive: false,
  );

  // "kasi di ko gets", "hindi ko maintindihan", "i don't get it" — hindi personal na data.
  static final _noise = RegExp(
    r"(?:,?\s*\b(?:kasi|because|kc)\s+)?\b(?:di|hindi|diko|i (?:don'?t|dont|can'?t|cant))\s*(?:ko\s+)?(?:pa\s+)?(?:ma)?"
    r"(?:gets|get|intindihan|understand)\b(?:\s+(?:it|eh|po|talaga|yan|yun)\b)*|^(?:zoe[\s,]+)?pa-?\s?(?=explain)",
    caseSensitive: false,
  );

  // "hindi ko na alam saan magsisimula", "nalilito ako kung ano ang pipiliin" —
  // damdamin ito, hindi tanong ng kaalaman (ZoeHope ang sasagot).
  static final _unsure = RegExp(
    r"\b(?:hindi|di|diko|ewan) (?:ko )?(?:na |pa |po )*(?:alam|malaman|sure)\b|\b(?:nalilito|naguguluhan|gulong-?gulo)\b"
    r"|\bi (?:don'?t|dont|do not) (?:even |really )?know (?:what|how|where|why|who|if)\b|\bi'?m (?:lost|confused)\b",
    caseSensitive: false,
  );

  // …pero may PAKSA ang mga ito: "hindi ko alam kung ano ang dna", "i don't know
  // what photosynthesis is". Hindi ang "kung ano ang pipiliin / gagawin" (inuulit
  // na pantig = gagawin pa lang) o "what to do / what this is".
  static final _unsureTl = RegExp(
    r"\b(?:hindi|di|diko) (?:ko )?(?:na |pa |po |talaga )*alam (?:kung )?(?:ano|sino) (?:ba |nga )?(?:ang|yung|si|ibig sabihin ng)\s+"
    r"(?!(?:([b-df-hj-np-tv-z]?[aeiou])\1|mali|tama|problema|mangyayari|nangyayari|nararamdaman|gusto|dapat|kailangan|una|susunod|meron|laman|halaga|silbi)[a-z]*)([^,.?!]{2,40})",
    caseSensitive: false,
  );
  static final _unsureEn = RegExp(
    r"\bi (?:don'?t|dont|do not) (?:even |really )?(?:know|understand|get) what\s+(?:(?:an?|the)\s+)?"
    r"(?!(?:to|i|you|he|she|we|they|it|this|that|is|was|happened|love|life|else|my|his|her)\b)([^,.?!]{2,40}?)\s+(?:is|are|means|was|were)\b",
    caseSensitive: false,
  );

  // Paksa sa kuwento: "may assignment ako tungkol sa inflation", "reading about black
  // holes", "nagturo ng recursion", "may black hole daw".
  static final _topic = RegExp(
    r"\b(?:tungkol sa|about|regarding|patungkol sa|nagturo (?:kami |siya |sila )?(?:ng|about)|pinag-?aaralan (?:namin |ko )?(?:ang|yung|ay)"
    r"|(?:nag-?aaral|nagbabasa) (?:ako|kami) (?:ng|tungkol sa|about)|narinig ko(?: sa \w+)?(?: yung| ang| na may)?|nabasa ko(?: yung| ang| na may)?"
    r"|(?:sabi|kwento|kuwento)(?: \w+){1,4} may|(?:asked|asking|learned|reading|read|heard) about)\s+(?:(?:mga|the|an?|ang|yung)\s+)*"
    r"([\p{L}\p{N}][\p{L}\p{N} '’-]{1,40}?)(?=\s+(?:daw|raw|dati|kanina|kahapon|bukas|pero|tapos|kaso|kasi|eh|sa school|sa balita|sa klase|yesterday|today|but|in class|in school)\b|\s*[,.?!]|\s*\$)",
    caseSensitive: false,
    unicode: true,
  );

  // "di ko gets yung algebra, ano ba yun" (natanggal na ang "di ko gets").
  static final _onlyThing = RegExp(r"^(?:yung|ang|sa) ([\p{L}][\p{L}\p{N} '’-]{1,30})$", caseSensitive: false, unicode: true);

  // Tanong na walang sariling paksa: "ano ba yun", "explain mo nga", "what are they".
  static final _bare = RegExp(
    r"^(?:(?:so|eh|ano|zoe|pls|please|pwede|paki)[\s,]+)*(?:(?:ano|anong|bakit|paano|kailan|saan|sino)(?: (?:ba|nga|po|ulit|talaga|kaya|naman))*(?: (?:ang ibig sabihin (?:nun|nito|niyan|non)|yun|yon|iyon|yan|iyan|ito|siya|sila|nangyayari yun|nangyari yun|nangyari|nagsimula|gumagana))*(?: (?:yun|yon|yan|ito))?"
    r"|(?:what|who|how|why|when|where)(?:'s| is| are| was| were| does| do| did)?(?: (?:it|that|this|they|he|she|those|these))?(?: (?:mean|work|happen|start|about))?"
    r"|(?:i-?)?explain(?: (?:mo|nga|naman|pls|please|po|it|that|to me|sakin|sa akin))*|ipaliwanag(?: (?:mo|nga|naman|po|sakin|sa akin))*|tell me(?: more)?(?: about it)?)$",
    caseSensitive: false,
  );

  // Tanong na may sarili nang paksa: "ano ang rna", "sino si rizal", "what is tesla",
  // "paano mag-budget". Ang "sino ang nanalo" / "paano maiiwasan" ay sa naunang paksa.
  static final _own = RegExp(
    r"^(?:(?:e|eh|so)\s+)?(?:(?:ano|anong|sino|nasaan|saan)\s+(?:(?:ba|nga|po|naman)\s+)*(?:(?:si|sina|ibig sabihin ng)\s+|(?:ang|yung)\s+(?!(?:na|nag|um|mag|naka|pinaka|ma)[a-z]{3,}$))"
    r"|(?:paano|pano|kailan|saan|nasaan|bakit)\b.*\b(?:ang|yung|si|kung)\s+(?!(?:na|nag|um|mag|naka)[a-z]{3,}$)"
    r"|(?:what|who|where)(?:'s|\s+is|\s+are|\s+was|\s+were|\s+does|\s+do)\s+(?!(?:it|that|this|he|she|they)\b)|how\s+(?:does|do|did|is|are)\s+(?!(?:it|that|this|he|she|they)\b)|sino\s+(?:ang\s+)?(?:gumawa|nag-?imbento|nakatuklas|nagtatag)\s+(?:ng|sa|ni)\s+|(?:paano|pano)\s+(?:ba\s+)?(?:mag|gumawa|i-|gamitin ang)|(?:explain|define|ipaliwanag|tell me about|how to)\s+)",
    caseSensitive: false,
  );

  // Katangian, hindi paksa: "capital of japan … how many people live there" → japan.
  static const _attribute = {
    'capital', 'kabisera', 'population', 'populasyon', 'president', 'presidente', 'pangulo', 'leader', 'flag', 'watawat',
    'currency', 'pera', 'language', 'wika', 'area', 'presyo', 'price', 'meaning',
  };

  static bool _en(String s) =>
      RegExp(r"\b(?:what|who|how|why|when|where|is|are|the|don'?t|explain it)\b", caseSensitive: false).hasMatch(s) &&
      !RegExp(r'\b(?:ano|ba|ang|yung|kung|ako|mo|nga|yun)\b', caseSensitive: false).hasMatch(s);

  // "ipaliwanag sakin yung X", "explain mo nga sakin kung paano…", "ano ulit yung X".
  static final _filler = RegExp(
    r"(?<=\b(?:ipaliwanag|explain|ituro|sabihin|turuan)\b(?: \w+){0,2}) (?:sa akin|sakin|sa'?kin|to me|for me)\b|(?<=\b(?:ano|sino|kailan|saan)\b(?: nga)?) (?:ulit|uli)\b",
    caseSensitive: false,
  );

  static String _tidy(String text) => KnowledgeShorthand.expand(text).replaceAll(_filler, '').replaceAll(_noise, ' ').trim();

  static String _trim(String s) => s
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[\s,;:.\-–]+|[\s,;:.!?\-–]+$'), '')
      .trim();

  /// Mga tanong sa [text], sunod sa pagkakasabi (hanggang [maxParts]).
  /// Walang tanong → walang laman. Iisa lang → isang bahagi.
  static List<KnowledgePart> split(String text) {
    final raw = _tidy(text);
    if (raw.isEmpty || raw.length > maxLength) return const [];
    final whole = KnowledgeShorthand.expand(text);
    final known = _unsureEn.firstMatch(whole)?[1] ?? _unsureTl.firstMatch(whole)?[2];
    if (known != null) {
      final x = _trim(known);
      return [KnowledgePart(_en(whole) ? 'what is $x' : 'ano ang $x', x, derived: true)];
    }
    if (_unsure.hasMatch(raw)) return const [];
    final clauses = <String>[
      for (final s in raw.split(_sentence))
        for (final c in s.split(_join))
          if (_trim(c) case final x when x.isNotEmpty) x,
    ];
    final asks = <String>[
      for (final c in clauses)
        if (_ask.hasMatch(c)) _dropStory(c),
    ];
    // Kuwento + tanong na walang paksa ("…tungkol sa inflation, ano ba yun?") →
    // ang paksa ay kinukuha sa kuwento.
    if (asks.isNotEmpty && _bare.hasMatch(asks.first)) {
      final told = _trim(raw.substring(0, raw.toLowerCase().indexOf(asks.first.toLowerCase()).clamp(0, raw.length)));
      final topic = _topic.firstMatch('$told,')?[1] ?? _onlyThing.firstMatch(told)?[1];
      if (topic == null) return const [];
      final x = _trim(topic);
      final first = asks.first.toLowerCase();
      final word = RegExp(r'\b(bakit|paano|kailan|saan|why|how|when|where)\b').firstMatch(first)?[1];
      final q = word == null
          ? (_en(first) ? 'what is $x' : 'ano ang $x')
          : _trim('$word ${first.contains('nagsimula') ? 'nagsimula ang ' : first.contains('nangyari') || first.contains('nangyayari') ? 'nangyari ang ' : first.contains('happen') ? 'did ' : ''}$x');
      return [
        KnowledgePart(q, asks.first, refersBack: true, derived: true, orElse: _en(first) ? 'what is $x' : 'ano ang $x'),
        for (final a in asks.skip(1).take(maxParts - 1))
          if (KnowledgeDetector.read(a) != null && !_back.hasMatch(a)) KnowledgePart(a, a),
      ];
    }
    final out = <KnowledgePart>[];
    List<String> subject = const [];
    for (final a in asks) {
      if (out.length == maxParts) break;
      final own = KnowledgeDetector.read(a);
      final back = subject.isNotEmpty &&
          (_back.hasMatch(a) || own == null || (own.terms.length == 1 && !_own.hasMatch(a)));
      if (back) {
        // "kailan siya namatay" → "kailan jose rizal namatay" ·
        // "how many people live there" → "how many people live in japan".
        final about = subject.join(' ');
        final m = _back.firstMatch(a);
        final word = switch (m?[0]?.toLowerCase()) {
          'there' => 'in $about',
          'doon' || 'dito' || 'roon' => 'sa $about',
          _ => about,
        };
        final resolved = _trim(m == null ? '$a $about' : a.replaceRange(m.start, m.end, word).replaceAll(_back, ' '));
        out.add(KnowledgePart(resolved, a, refersBack: true));
        continue; // ang paksa ay sa nauna pa rin
      }
      if (own == null) continue;
      // "bakit siya umalis…" — ibang tao sa buhay ng user, walang naunang paksa.
      if (_person.hasMatch(a)) return const [];
      out.add(KnowledgePart(a, a));
      final main = [for (final t in own.terms) if (!_attribute.contains(t)) t];
      // chat-1: "when did ww2 start and who won" → "who won world war ii".
      final war = KnowledgeShorthand.war(a);
      subject = war != null ? [war] : (main.isEmpty ? own.terms : main).take(4).toList();
    }
    return out;
  }

  /// Inaalis ang kuwento sa unahan ("nacurious ako sino ba si lapu-lapu").
  static String _dropStory(String clause) {
    final m = _storyAsk.firstMatch(clause);
    if (m == null || m.start == 0) return clause;
    final before = clause.substring(0, m.start);
    return _story.hasMatch(before) ? _trim(clause.substring(m.start)) : clause;
  }

  static final _list = RegExp(
    r"^(.*\b(?:ng|of|sa|ang|is|are|si|sina|about|in)\s+)([^,]+?(?:\s*,\s*[^,]+?)*)\s*,?\s+(?:at|and|&|tsaka|saka|pati)\s+(?:(?:ng|of|sa|ang|si|the)\s+)?(.+)$",
    caseSensitive: false,
  );

  static final _pairOf = RegExp(
    r"^(.*?)([\p{L}-]+)\s+(?:at|and|&|tsaka|saka)\s+([\p{L}-]+)\s+(ng|of|sa|in)\s+(?!.*\b(?:at|and)\b)(.+)$",
    caseSensitive: false,
    unicode: true,
  );

  /// "ano ang capital ng france, germany at italy" → isang tanong bawat isa.
  /// null = walang listahan. Ang tumatawag ang titingin kung may sagot ang
  /// BAWAT isa; kung wala, buong tanong ang gagamitin.
  static List<KnowledgePart>? lists(String text) {
    final t = _trim(_tidy(text));
    if (_compare.hasMatch(t)) return null;
    // "capital and population of canada" → "capital of canada" · "population of canada".
    if (_pairOf.firstMatch(t) case final p?) {
      final lead = p[1]!.trim().isEmpty ? (p[4]!.toLowerCase() == 'ng' ? 'ano ang ' : 'what is the ') : p[1]!;
      return [
        for (final x in [p[2]!, p[3]!])
          KnowledgePart('$lead$x ${p[4]} ${p[5]}', '$x ${p[4]} ${p[5]}', fromList: true),
      ];
    }
    final m = _list.firstMatch(t);
    if (m == null) return null;
    final items = [
      for (final x in '${m[2]},${m[3]}'.split(','))
        if (_trim(x) case final i when i.isNotEmpty) i,
    ];
    if (items.length < 2 || items.length > maxParts || items.any((i) => i.split(' ').length > 4)) return null;
    return [for (final i in items) KnowledgePart('${m[1]}$i', '${m[1]}$i', fromList: true)];
  }
}