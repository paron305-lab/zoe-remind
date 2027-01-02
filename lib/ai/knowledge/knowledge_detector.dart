import 'package:zoe_remind/ai/knowledge/knowledge_alias.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_shorthand.dart';
import 'package:zoe_remind/ai/parser/text_normalizer.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Ang nabasang tanong (galing sa [KnowledgeDetector.read]).
class KnowledgeAsk {
  const KnowledgeAsk({
    required this.text,
    required this.query,
    required this.terms,
    this.type,
    this.personal = false,
    this.clear = false,
    this.asked = true,
    this.opinion = false,
    this.advice = false,
    this.care,
  });

  /// Ang orihinal na mensahe.
  final String text;

  /// Ang tanong na walang pambungad ("alam mo ba kung", "can you explain")
  /// — ito ang hinahanap.
  final String query;

  /// Mga salitang hahanapin (walang stopword / tanong na salita).
  final List<String> terms;

  /// Hula sa type ng sagot: 'who' (sino), 'when' (kailan), 'where', 'why',
  /// 'how', 'define', 'compare', 'effects', 'timeline', 'what' — o null.
  final String? type;

  /// May "ko / ako / my / I / natin…" → hanapin muna sa sariling notes.
  final bool personal;

  /// Malinaw na tanong ng kaalaman (hindi personal, may paksa) → kapag walang
  /// nahanap: "Wala pa akong alam diyan." Hindi malinaw → dating daan.
  /// (false kapag opinyon: "best", "masarap", "paborito"…)
  final bool clear;

  /// May tanong na salita / "?" / "ba". false = paksang parang search
  /// ("kabisera ng japan", "first philippine president") — sinasagot lang
  /// kapag sigurado ang nahanap, at walang "Wala pa akong alam" kapag wala.
  final bool asked;

  /// "best", "masarap", "paborito", "meaning of life"… → opinyon.
  final bool opinion;

  /// Humihingi ng payo / tips ("give me advice in financial", "bigyan mo ako
  /// ng payo sa pera", "tips on saving money").
  final bool advice;

  /// 'finance' / 'health' / 'legal' kapag tungkol sa pera, kalusugan o batas
  /// ang tanong — dito bawal ang personal na payo (paliwanag lang).
  final String? care;

  /// Mahigpit ang "sure": personal, opinyon, o paksang walang tanong na salita.
  /// Payo rin: dapat halos lahat ng salita ay tumama ("advice on my health" ≠
  /// "saan humingi ng tulong sa mental health").
  bool get strict => personal || opinion || advice || !asked;

  /// Parehong tanong pero mahigpit na parang personal (fallback ng notes search).
  KnowledgeAsk asPersonal() => KnowledgeAsk(
        text: text,
        query: query,
        terms: terms,
        type: type,
        personal: true,
        asked: asked,
        opinion: opinion,
        advice: advice,
        care: care,
      );

  /// Polish 2: parehong tanong na may inayos na baybay.
  KnowledgeAsk respell(String fixedText, List<String> fixedTerms) => KnowledgeAsk(
        text: fixedText,
        query: fixedText,
        terms: fixedTerms,
        type: type,
        personal: personal,
        clear: clear,
        asked: asked,
        opinion: opinion,
        advice: advice,
        care: care,
      );

  @override
  String toString() => 'KnowledgeAsk("$query", type: $type, terms: $terms'
      '${personal ? ', personal' : ''}${clear ? ', clear' : ''}${advice ? ', advice' : ''}'
      '${care == null ? '' : ', care: $care'})';
}

/// H6b — Tanong ba ito ng kaalaman? PURE (walang database).
///
///   "sino si Lapu-Lapu?"                     → who · clear
///   "ano ang photosynthesis"                 → what · clear
///   "kailan nangyari ang EDSA?"              → when · clear
///   "can you explain inflation?"             → what · clear (pambungad tinanggal)
///   "paano ko kukunin ang area ng circle?"   → how · personal (notes muna)
///   "ano gagawin ko bukas?"                  → null (sariling schedule)
///   "remind me…", "i-note mo…", "sino ka?"   → null
///
/// Hindi nito sinasagot ang tanong — [KnowledgeRepo.search] ang naghahanap.
class KnowledgeDetector {
  KnowledgeDetector._();

  /// Pinakamahabang mensahe na binabasa (mahabang kuwento ≠ tanong ng kaalaman).
  static const maxLength = 160;

  // Pambungad na tinatanggal (hindi ito tungkol kay Zoe).
  static final _frames = RegExp(
    r"^(?:(?:hi|hello|hey|uy|oy|yo|zoe|ok|okay|sige|please|pls|po|ah|eh|teka|lang|wait|so|tapos|also|and|at|btw|by the way|pala|tanong|question)[\s,!.]+)*"
    r"(?:(?:alam|kilala) mo (?:ba|po ba)?(?: kung)?|do you (?:know|remember)(?: (?:who|what|when|where|why|how))?"
    r"|(?:can|could|would) you(?: please)?(?: (?:tell me|explain|describe|define|teach me))?"
    r"|pwede(?: mo)?(?: (?:bang|ba|po bang|po ba))?(?: (?:sabihin|ipaliwanag|i-?explain|ikwento|ikuwento|ituro))?"
    r"|puwede(?: mo)?(?: (?:bang|ba))?|paki-?(?:explain|paliwanag|sabi)|pakisabi|pakiexplain"
    r"|tell me(?: about)?|teach me(?: about)?|i want to (?:know|learn)(?: about)?|i wanna know(?: about)?"
    r"|gusto ko(?:ng)? (?:sana(?:ng)? )?(?:malaman|matutunan|maintindihan|itanong|magtanong)(?: (?:kung|ang|tungkol sa))?|(?:may )?tanong (?:ko )?(?:lang )?(?:ako )?"
    r"|(?:sabihin|ipaliwanag|(?:i-?)?explain|ikwento|ikuwento|ituro|turuan) mo(?: (?:sa akin|sakin|ako|nga|po|naman))*"
    r"(?: (?:kung|ang|ng|tungkol sa|about))?)[\s,:]*",
  );

  // Uri ng tanong → type ng sagot. Unang tumama ang panalo.
  static final _types = <(String, RegExp)>[
    ('compare', RegExp(r"\b(?:difference|differences|pagkakaiba|pinagkaiba|pinagkaiba|pinagkakaiba|compare|comparison"
        r"|kumpara|ikumpara|versus|vs|mas (?:malaki|maliit|mabigat|mataas) ba)\b")),
    ('define', RegExp(r"\b(?:ibig sabihin|kahulugan|meaning|define|definition|depinisyon|what does \w+(?: \w+)? mean"
        r"|anong ibig|ano ang ibig)\b")),
    ('effects', RegExp(r"\b(?:epekto|effects?|resulta|bunga|naging bunga|impact|consequences?|kinahinatnan)\b")),
    ('who', RegExp(r'\b(?:sino|sinu|sinong|sinu-?sino|who|whom|whose|kanino)\b')),
    ('when', RegExp(r"\b(?:kailan|kelan|kailan pa|when|what year|which year|anong taon|ano ang taon|saang taon"
        r"|what date|anong petsa|what century|anong siglo|ilang taon na ang nakalipas)\b")),
    ('where', RegExp(r'\b(?:saan|nasaan|asan|where|saang)\b')),
    ('why', RegExp(r'\b(?:bakit|why|how come|ano ang dahilan|anong dahilan|ano ang sanhi|what causes?|sanhi)\b')),
    ('how', RegExp(r"\b(?:ano(?: ang)? (?:gagawin|dapat gawin)|what (?:to do|should (?:i|we|you) do)|paano|pano|papaano|panu|how (?:do|does|did|to|can|is|are|was|were|should|would|will)"
        r'|how\b(?! (?:many|much|long|far|old|big|tall|high|deep|hot|cold|fast))|steps?|paraan)\b')),
    ('what', RegExp(r"\b(?:ano|anu|anong|ano-?ano|what|whats|which|alin|aling|ilan|ilang|gaano|how many|how much"
        r'|how long|how far|how old|how big|how tall|how high|how deep|how hot|how fast|magkano'
        r'|explain|ipaliwanag|describe|ilarawan|formula|tell me about|teach|turuan|ituro)\b')),
  ];

  static final _questionWord = RegExp(
    r"\?|\b(?:ano|anu|anong|sino|sinong|kailan|kelan|saan|nasaan|bakit|paano|pano|papaano|ilan|ilang|gaano|alin"
    r"|aling|magkano|what|whats|who|whom|whose|when|where|why|how|which|explain|ipaliwanag|define|describe"
    r"|ibig sabihin|kahulugan|meaning|formula|difference|pagkakaiba|tell me about|ilarawan|ba|kanino|saang"
    r"|pinagkaiba|pinagkakaiba|magkaiba|magkapareho|halimbawa|example|examples|vs|versus|para saan"
    r"|teach|turuan|ituro)\b"
    // English na oo/hindi na tanong: "is 0 an even number", "did ancient filipinos…"
    r"|^(?:is|are|was|were|do|does|did|can|could|should|will|would|has|have)\b",
  );

  /// "explain (X) to me", "teach me", "turuan mo ako", "ipaliwanag mo sa akin".
  static final _askingMe = RegExp(
    r"\b(?:explain|teach|tell|show|describe|ipaliwanag|i-?explain|ituro|turuan|sabihin)\b(?: [\w-]+){0,4}? "
    r"(?:to |sa )?(?:me|akin|sakin|ako)\b"
    r"|\b(?:to me|sa akin|sakin)$",
  );

  /// Acronym na pinaiikli ng TextNormalizer ("kkk" → "k"): ibinabalik.
  static const _acronyms = {'kkk', 'sss', 'www'};

  /// Pinakamaraming salita ng paksang walang tanong na salita ("topic").
  static const maxTopicWords = 12;

  // Utos (reminder / note / task / memory) → hindi tanong ng kaalaman.
  static final _command = RegExp(
    r"\b(?:remind|paalala|ipaalala|paalalahanan|i-?remind|pa-?remind|i-?note|isulat mo|add (?:a )?task|gawan mo ng"
    r"|tandaan mo|remember (?:that|this|it)|i-?save|save (?:this|it)|set (?:an? )?(?:alarm|reminder)|gisingin mo"
    r"|i-?alarm|mag-?alarm|i-?delete|burahin|i-?cancel|cancel)\b",
  );

  // Personal (sariling buhay / data) → notes muna.
  static final _personal = RegExp(
    r"\b(?:ko|ako|akin|aking|kong|akong|sakin|saken|namin|natin|amin|kami|kaming|tayo|tayong|atin|ating"
    r"|my|mine|myself|our|ours|we|us)\b"
    // English "I": personal lang kapag tungkol sa sariling buhay/data —
    // ang "how do I round 347?" ay pangkalahatang tanong.
    r"|\b(?:did i|do i have|have i|was i|am i|i (?:did|ate|have|had|was|went|told|said|need|paid|bought|got|saved|wrote))\b"
    r"|(?<!noli )\bme\b(?! (?:about|how|what|why|when|who))",
  );

  // Polish 2b: "bakit tayo humihikab?", "how do vaccines protect us?" — "tayo / us"
  // bilang TAO sa pangkalahatan, hindi sariling data.
  static final _people = RegExp(
    r"^(?:(?:bakit|paano|gaano|ano|ilan(?:g)?|saan)\b.*\b(?:tayo|tayong|natin|ating|atin)\b"
    r"|(?:why|how|what|where)\b.*\b(?:we|us|our|ours)\b)",
  );
  // …maliban kapag may sariling plano, gamit o oras ("ano ang plano natin bukas?").
  static final _own = RegExp(
    r"\b(?:ko|kong|ako|akong|akin|aking|my|mine|i|me|namin|kami|bukas|kahapon|kanina|mamaya|ngayon|tomorrow|yesterday|later|tonight"
    r"|plano|plan|plans|meeting|lakad|usapan|pinag-?usapan|napag-?usapan|gagawin|kakainin|ulam|pupunta|pupuntahan|schedule|sched|date|bahay|house"
    r"|dalawa|friends?|kaibigan|relasyon|relationship|break|away|nag-?away|mahal|love)\b",
  );

  // Tungkol kay Zoe (pagkatapos tanggalin ang pambungad) → small talk.
  // Ang "how do you solve…?" / "paano mo kukunin…?" ay pangkalahatang "you",
  // hindi tungkol kay Zoe.
  static final _aboutZoe = RegExp(
    r"\b(?:are you|were you|you are|you'?re|yourself|did you|have you|your (?:name|age|favou?rite|creator|owner"
    r"|birthday|purpose|job|feelings?|family|friends?|mom|dad|gender)|do you (?:like|love|hate|feel|have|eat|sleep"
    r"|dream|think|believe|remember|know me)|who (?:made|created|built|owns) you|sino ka|ano ka|tao ka|robot ka"
    r"|ilang taon ka|saan ka|kumusta ka|kamusta ka|musta ka|pangalan mo|gusto mo ba|mahal mo ba|ikaw ba|ikaw ay"
    r"|sa'?yo|sayo|paborito mo|mong|(?:masasabi|tingin|opinyon|palagay|sa tingin) mo|(?:crush|jowa|kanta|pagkain|kulay|hilig|idol|bias) mo|ginagawa mo|nararamdaman mo|kaya mo ba|marunong ka|matalino ka|gumawa sa'?yo"
    r"|may (?:jowa|crush|pamilya|kaibigan) ka)\b",
  );

  // Kuwenta lang ("25 times 4", "7 x 8 = ?", "100 / 4") → math ng chat, hindi
  // Knowledge. Ang "how much is 20% of 150?" at "convert 3/4 to percent" ay
  // tanong ng paraan → Knowledge pa rin.
  static final _calc = RegExp(
    r"^(?:(?:what is|what's|whats|how much is|ano ang|ano|magkano ang|magkano|ilan ang|ilan|compute|solve|calculate)\s+)?"
    r"-?\d+(?:\.\d+)?(?:\s*(?:[+\-*/x×÷^]|times|plus|minus|divided by|multiplied by|beses|dagdag|bawas)\s*-?\d+(?:\.\d+)?)+"
    r"\s*(?:=\s*)?$",
  );

  // Live / ngayon na datos (panahon, presyo, score, balita) → wala sa db.
  static final _live = RegExp(
    r"\b(?:today|tonight|right now|this week|ngayong (?:araw|gabi|linggo)|ngayon|kagabi|kahapon|yesterday"
    r"|kanina|latest|(?<!credit |fico |test |exam |iq |sat |apgar |z |z-|high |lucky |raw )scores?(?! (?:of|in) (?:music|a))|live (?:score|scores|update|updates|news|stream|now)|open(?:s)? (?:ba|today|now)|bukas ba)\b",
  );

  // chat-1: "sino ang presidente ng Pilipinas NGAYON?", "what is climate change
  // today" — ang oras ay pampalinaw lang; ang tanong ay kaalaman pa rin. Hindi
  // ito para sa datos na nagbabago araw-araw ([_changing]).
  static final _nowTail = RegExp(
      r"[\s,]*\b(?:ngayon|ngayong (?:taon|panahon|araw)|today|right now|nowadays|these days|at the moment|currently|sa ngayon|sa kasalukuyan)\b(?=[\s?!.,]*$)");
  static final _changing = RegExp(
    r"\b(?:weather|panahon|temperature|temperatura|init|ulan|uulan|rain|bagyo|typhoon|score|scores|laro|game|balita|news|headline|presyo|price|prices|magkano|how much|rate|rates|palitan|exchange"
    r"|traffic|trapik|time|oras|date|petsa|day|araw|open|bukas|sarado|closed|holiday|gas|gasolina|stock|stocks|bitcoin|crypto|lotto|results?|resulta|trending|trend|ulam|kain|plano|schedule|sched|gagawin|mangyayari|happening|nangyayari|nanalo|won|winning"
    r"|ko|ako|akong|natin|namin|my|i|we|mo|ka|you|your)\b",
  );

  // "teka lang zoe, ano nga…" — pambungad na walang laman.
  static final _leadIn = RegExp(r'^(?:(?:hi|hello|hey|uy|oy|yo|zoe|ok|okay|sige|teka|lang|wait|btw|pala|so|please|pls|po|ah|eh)\b[\s,!.]+)+(?=\S)');

  static final _embedded = RegExp(r'^(what|who|where) (?:(?:an?|the) )?(?!is |are |was |were |does |do |did |causes |makes )([a-z][^,?!]{1,40}?) (is|are|was|were|means)(?=\s*[?!.]*$)');

  static final _chatty = RegExp(
    r"^(?:i|i['’]?m|i['’]ve|i['’]ll|im|ive)\b|^(?:what|paano|pano) (?:if|kung)\b|\bi['’]?m (?:so|not|just|really|too)\b"
    r"|^(?:how['’]?s|how is|hows) (?:life|it going|the vibe|everything|things|ur|your|you|u|we)\b"
    // chat-1: "guess what happened", "can I ask you something", "what can we talk about"
    r"|^(?:guess|hulaan mo)\b|^what an? (?!.*\b(?:is|are|does|do|means?)\b)|\bask you\b|\b(?:we|us|natin) (?:talk|chat)\b|\b(?:pag-?usapan|pag-?uusapan) natin\b"
    r"|^(?:what['’]?s|whats) (?:up|poppin\w*|crackin\w*|good|new|cooking|the vibe|happening)\b",
  );
  static final _this = RegExp(r"\b(?:ito|'to|toh|yan|iyan|yun|iyon)\b");

  // "why can't fish…", "i don't know what…" — hindi paksa ang "can / don".
  static final _contraction = RegExp(r"\b[a-z]+n['’]t\b|(?<=[a-z])['’](?:s|re|ll|ve|d|m)\b");

  // Opinyon / rekomendasyon → walang "Wala pa akong alam" kapag walang nahanap.
  // Humihingi ng payo / tips.
  static final _advice = RegExp(
    r"\b(?:advice|advise|tips?|payo|suggestions?|pointers|recommendations?)\b",
  );

  static final _shouldI = RegExp(
    r"^(?:should i|should we|is it (?:ok|okay|good|safe) (?:to|if i)|dapat (?:ba )?(?:ako|akong|ko|kong)|okay lang ba (?:na )?(?:mag|ako))\b",
  );

  // "how to budget my money", "how do I save my money", "paano ko i-budget ang
  // sweldo ko" → paraan (pangkalahatan), hindi tanong tungkol sa sariling data.
  static final _howTo = RegExp(
    r"^(?:how (?:to|do i|can i|should i|would i|could i)|paano (?:ba )?(?:ko|mag|ako|po)\b|pano (?:ko|mag|ako)\b)",
  );

  // Pera / kalusugan / batas: paliwanag lang, walang personal na payo.
  static final _careWords = <String, RegExp>{
    'finance': RegExp(
      r"\b(?:financial|finance|finances|money|pera|ipon|savings?|save|saving|budget|budgeting|invest\w*|utang|debt|loans?"
      r"|\w*utang|salary|sweldo|sahod|stocks?|crypto|insurance|retirement|gastos|expenses|mag-?ipon)\b",
    ),
    'health': RegExp(
      r"\b(?:health|healthy|kalusugan|sakit|sick|illness|disease|gamot|medicine|diet|doctor|doktor|symptoms?|sintomas"
      r"|pregnan\w*|buntis|mental health)\b",
    ),
    'legal': RegExp(r"\b(?:legal|law|laws|batas|kaso|demanda|sue|lawyer|abogado|contract|kontrata|rights|karapatan)\b"),
  };

  static final _opinion = RegExp(
    r"\b(?:best|worst|favou?rite|paborito|masarap|maganda|pangit|recommend|irekomenda|suggest|dapat ko"
    r"|should i|i-?suggest|meaning of life|kahulugan ng buhay|masaya|happy)\b",
  );

  // Mga salitang hindi paksa (tanong / pang-ugnay / pampalambot).
  static const _stop = {
    // Tagalog / Taglish
    'ang', 'ng', 'nang', 'mga', 'ba', 'po', 'nga', 'si', 'ni', 'kay', 'sa', 'na', 'ay', 'at', 'o', 'ano',
    'anong', 'anu', 'sino', 'sinong', 'kailan', 'kelan', 'saan', 'saang', 'nasaan', 'asan', 'bakit', 'paano',
    'pano', 'papaano', 'panu', 'ilan', 'ilang', 'gaano', 'alin', 'aling', 'magkano', 'kanino', 'sabihin', 'isang',
    'kahulugan', 'ito', 'iyan', 'yan', 'yun', 'iyon', 'yung', 'ung', 'iyong', 'dito', 'doon', 'lang', 'lamang',
    'naman', 'din', 'rin', 'daw', 'raw', 'kasi', 'eh', 'ha', 'pa', 'may', 'meron', 'mayroon', 'para', 'kung',
    'nung', 'noong', 'tungkol', 'diba', 'di', 'hindi', 'talaga', 'kaya', 'sana', 'muna', 'ulit', 'nangyari',
    'naganap', 'ginawa', 'gumawa', 'tawag', 'tinatawag', 'pinaka', 'pagkakaiba', 'pinagkaiba', 'kumpara',
    'ipaliwanag', 'ilarawan', 'paliwanag', 'dahilan', 'sanhi', 'epekto', 'resulta', 'bunga', 'pwede', 'puwede',
    'gusto', 'malaman', 'alam', 'mo', 'ko', 'ako', 'ka', 'natin', 'namin', 'tayo', 'kami', 'siya', 'sila',
    'kanya', 'kanila', 'nila', 'niya', 'nyo', 'ninyo', 'kayo', 'atin', 'akin', 'paki', 'pls', 'please',
    'zoe', 'hi', 'hello', 'uy', 'ok', 'okay', 'sige',
    // English
    'what', 'whats', 'who', 'whom', 'whose', 'when', 'where', 'why', 'how', 'which', 'is', 'are', 'was', 'were',
    'be', 'been', 'the', 'a', 'an', 'of', 'to', 'in', 'on', 'for', 'with', 'by', 'from', 'and', 'or',
    'it', 'its', 'this', 'that', 'these', 'those', 'there', 'do', 'does', 'did', 'can', 'could', 'would',
    'should', 'will', 'you', 'your', 'me', 'my', 'i', 'we', 'our', 'us', 'tell', 'about', 'explain', 'describe',
    'define', 'definition', 'meaning', 'mean', 'means', 'meant', 'know', 'happen', 'happened', 'difference',
    'differences', 'between', 'compare', 'versus', 'vs', 'called', 'name', 'some', 'any', 'many', 'much',
    'have', 'has', 'had', 'get', 'got', 'also', 'like', 'just', 'really', 'very', 'so', 'than',
    'then', 'into', 'out', 'up', 'down', 'cause', 'causes', 'caused', 'effect', 'effects', 'result', 'results',
    'impact', 'year', 'date', 'teach', 'learn', 'want', 'wanna', 'they', 'them', 'their', 'theirs', 'he', 'she',
    'him', 'his', 'her', 'hers', 'own', 'not', 'no', 'yes', 'come', 'came', 'give', 'gave', 'given', 'make',
    'made', 'makes', 'take', 'takes', 'took', 'use', 'used', 'using', 'call', 'stand', 'stands', 'go', 'goes',
    'went', 'say', 'said', 'thing', 'things', 'kind', 'type', 'types', 'way', 'ways', 'something', 'anything',
    // Pandiwang "kunin / gamitin / hanapin" — paraan, hindi paksa.
    'kunin', 'kukunin', 'kinukuha', 'makuha', 'gamitin', 'gagamitin', 'ginagamit', 'gamit', 'hanapin',
    'hahanapin', 'gawin', 'gagawin', 'lahat', 'find', 'work', 'works', 'kapag', 'pag', 'tuwing', 'dapat',
    'tsaka', 'saka', 'chaka', 'tapos', 'gumagana', 'gumana', 'uli', 'yon', 'non',
    'ganun', 'ganon', 'ganoon', 'ganito', 'ganyan', 'ganiyan', 'bat', 'ba\'t',
    'advice', 'advise', 'tips', 'tip', 'payo', 'suggestion', 'suggestions', 'pointers', 'recommendation',
    'recommendations', 'best', 'good', 'bigyan', 'bigay', 'akong', 'kong',
  };

  // Mga paksang hindi pang-kaalaman kapag MAG-ISA ("anong oras na?", "ano balita?").
  static const _generic = {
    'oras', 'araw', 'bukas', 'kahapon', 'ngayon', 'mamaya', 'today', 'tomorrow', 'yesterday', 'now',
    'time', 'later', 'balita', 'news', 'update', 'ulam', 'kain', 'kumain', 'gagawin', 'ginagawa', 'plano',
    'plan', 'plans', 'schedule', 'lakad', 'trabaho', 'work', 'pasok', 'bago', 'new', 'nangyayari', 'happening',
    'status', 'lagay', 'kamusta', 'kumusta', 'musta', 'up', 'good', 'morning', 'afternoon', 'evening',
    'night', 'gabi', 'umaga', 'tanghali', 'hapon', 'magandang', 'bye', 'love', 'thanks', 'thank', 'salamat',
    'sorry', 'miss', 'lods', 'beh', 'bes', 'pre', 'tol',
  };

  /// Salitang hindi paksa ("ano", "the", "explain"…).
  static bool isStop(String word) => _stop.contains(word) || QueryTerms.stopWords.contains(word);

  /// Polish 2: utos ("remind me…") o mapanganib → hindi hinahati bilang mga
  /// tanong ng kaalaman.
  static bool isCommand(String text) =>
      _command.hasMatch(TextNormalizer.normalize(text).toLowerCase()) || HarmGuard.unsafeFact(text);

  /// Tanong ng kaalaman ba ang [text]? null = hindi.
  static KnowledgeAsk? read(String text) {
    // Polish 2b: text-speak na tanong ("wat is", "pno") → buong salita.
    final raw = KnowledgeShorthand.expand(text);
    if (raw.isEmpty || raw.length > maxLength) return null;
    final lower = TextNormalizer.normalize(raw).toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (_command.hasMatch(lower)) return null;
    // Safety muna: krisis / mapanganib na tanong → hindi Knowledge ang sasagot.
    if (HarmGuard.unsafeFact(raw)) return null;
    // chat-1: "ng o nang?", "din vs rin" — stopword ang paksa (KnowledgeAlias).
    if (KnowledgeAlias.uidOf(lower) != null) {
      return KnowledgeAsk(text: raw, query: lower, terms: const ['nang', 'rin'], type: 'compare', clear: true);
    }
    // "what an atom is" / "what photosynthesis means" → "what is atom".
    var query = lower.replaceFirst(_frames, '').replaceFirst(_leadIn, '').trim().replaceFirstMapped(_embedded, (m) => '${m[1]} ${m[3] == 'means' ? 'is' : m[3]} ${m[2]}');
    // chat-1: "…ngayon?" / "…today" sa dulo ng tanong ng kaalaman → alisin.
    if (_nowTail.hasMatch(query) && _questionWord.hasMatch(query) && !_changing.hasMatch(query.replaceAll(_nowTail, ''))) {
      query = query.replaceAll(_nowTail, '').trim();
    }
    // May tanong na salita, o pambungad na humihingi ng paliwanag
    // ("turuan mo ako ng…", "can you explain…").
    final asked = _questionWord.hasMatch(lower) || query != lower || _advice.hasMatch(lower);
    // Type mula sa buong mensahe ("can you EXPLAIN…" → what), pero ang paksa
    // ay mula sa tanong na walang pambungad.
    final typed = lower.replaceAll(RegExp(r'[?!.,;:]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    final plain = query.replaceAll(RegExp(r'[?!.,;:]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    final body = plain
        .replaceAll(RegExp(r'\b(?:ang |ng )?ibig sabihin\b'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (body.isEmpty) return null;
    // Polish 2b: "I don't know where to start", "what if I fail", "how's life",
    // "bagong simula ito" → usapan, hindi tanong ng kaalaman.
    if (_chatty.hasMatch(body) || !asked && _this.hasMatch(body)) return null;
    // "sino ka?", "ano pangalan mo?", "what's your favorite…" → small talk.
    if (_aboutZoe.hasMatch(body)) return null;
    // "what is the weather today?", "score ng gilas kagabi" → live, wala sa db.
    if (_live.hasMatch(body)) return null;
    // "what is 7 x 8?" → kuwenta (ang math ng chat ang sasagot).
    if (_calc.hasMatch(body)) return null;
    String? care;
    for (final e in _careWords.entries) {
      if (e.value.hasMatch(body)) {
        care = e.key;
        break;
      }
    }
    // "should I invest in crypto?" / "dapat ba akong mangutang?" = humihingi ng
    // personal na payo sa pera / kalusugan / batas.
    final advice = _advice.hasMatch(body) || (care != null && _shouldI.hasMatch(body));
    // "best advice" / "best tips" = humihingi ng tips, hindi opinyon.
    final opinion = !advice && _opinion.hasMatch(body);

    // "explain X to me", "teach me X", "ipaliwanag mo sa akin" → hindi personal
    // na data; humihingi lang ng paliwanag.
    // "how to budget MY money" / payo → pangkalahatang paraan, hindi personal na data.
    final personal = !advice &&
        !_howTo.hasMatch(body) &&
        !(_people.hasMatch(body) && !_own.hasMatch(body)) &&
        _personal.hasMatch(body.replaceAll(_askingMe, ' '));
    final terms = <String>[
      for (final w in text.toLowerCase().split(RegExp(r'[^a-z]+')))
        if (_acronyms.contains(w)) w,
    ];
    for (final t in QueryTerms.tokens(body.replaceAll(_contraction, ' '))) {
      // Isang letra → hindi paksa, maliban sa x / y (variable sa algebra).
      if (t.length < 2 && !RegExp(r'\d').hasMatch(t) && t != 'x' && t != 'y') continue;
      // Maliit na numero ("7", "25") ay hindi paksa; taon / RA (3+ digit) at "13th" ay paksa.
      if (RegExp(r'^\d{1,2}$').hasMatch(t)) continue;
      if (t == 'ww2' || t == 'ww1') continue; // idinadagdag sa baba
      if (_stop.contains(t) || terms.contains(t) || (t.length == 1 && terms.any(_acronyms.contains))) continue;
      terms.add(t);
    }
    // chat-1: "world war 2" — ang "2" ay hindi paksa, kaya nahahalo dati ang WW I.
    final war = KnowledgeShorthand.war(body);
    if (war != null) terms.add(war == 'world war ii' ? 'wwii' : 'wwi');
    if (terms.isEmpty) return null;
    // "bakit may gabi at araw?" — tanong ng kaalaman kahit karaniwang salita.
    final whyGeneric = terms.length >= 2 && RegExp(r'^(?:bakit|why)\b').hasMatch(body);
    if (!whyGeneric && terms.every(_generic.contains)) return null;
    // Paksa lang (walang tanong na salita): ≥ 2 salitang paksa, maikli, hindi
    // personal — "kabisera ng japan" oo; "pagod ako", "kape mamaya" hindi.
    if (!asked) {
      final words = body.split(' ').where((w) => w.isNotEmpty).length;
      final topical = terms.where((t) => !_generic.contains(t)).length;
      if (personal || words > maxTopicWords || topical < 2) return null;
    }

    String? type;
    for (final (name, rx) in _types) {
      if (rx.hasMatch(typed)) {
        type = name;
        break;
      }
    }
    // Tips / payo = paraan.
    if (advice && type == null) type = 'how';
    return KnowledgeAsk(
      text: raw,
      query: body,
      terms: terms,
      type: type,
      personal: personal,
      clear: asked && !personal && !opinion,
      asked: asked,
      opinion: opinion,
      advice: advice,
      care: care,
    );
  }
}