import 'package:zoe_remind/ai/parser/text_normalizer.dart';

/// ZoeHope H5d — anong klaseng kasunod ang sinabi ng user pagkatapos ng
/// listen / advice / lighten (o ng linya ng Mood matrix).
///
/// Ang [key] ay ang pangalan sa assets_src/hope/phrases/follow_h5c.json
/// (`follow.<key>`).
enum HopeFollow {
  /// Nagkukuwento pa → more_1 / more_2 / more_3.
  more('more'),

  /// "paano kung hindi ko kaya?" → what_if.
  whatIf('what_if'),

  /// "ganun pa rin", "di gumana" → didnt_help + ibang pagpipilian.
  didntHelp('didnt_help'),

  /// "okay na ako", "gumaan na" → masayang close.
  better('better'),

  /// "lalo akong nalungkot" → worse (malumanay, walang plano).
  worse('worse'),

  /// "ano sa tingin mo?" → advice muna kung wala pa, saka ask_opinion.
  askOpinion('ask_opinion'),

  /// "salamat Zoe" → thanks (close).
  thanks('thanks'),

  /// "yung kanina, ganun pa rin" (wala nang usapan, ≤ 6 oras) → reopen.
  reopen('reopen');

  const HopeFollow(this.key);
  final String key;
}

/// PURE (walang database, walang model). Keywords + regex lang.
///
/// [of] → ang uri, o null kapag hindi sigurado. Sa HopeFlow, ang null ay
/// itinuturing na [HopeFollow.more] — pakikinig ang ligtas na default.
///
/// Ginagamit LANG habang may usapan (o ≤ 6 oras pagkatapos, para sa
/// [isReopen]). Kaya pwedeng maluwag: ang "okay na ako" ay walang ibig sabihin
/// kapag walang pinag-uusapan.
///
/// Pagkakasunod: what_if → worse → didnt_help → better → ask_opinion → thanks
/// → more. Kaya "what if things get worse?" ay what_if, at "thanks, better" ay
/// better.
///
/// Bench: flutter test test/hope/follow_up_rules_test.dart
///   dev  = 480 pariralang inaprubahan sa H5c (follow_h5c.json)
///   hold = isinulat bago ang rules (test/hope/follow_bench_data.dart)
class FollowUpRules {
  FollowUpRules._();

  static final _emoji = RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true);
  static final _punct = RegExp(r'[!?.,~…;:"“”()\[\]{}*_/\\|]+');
  static final _space = RegExp(r'\s+');

  /// `'yon` → yon, `'to` → to (ang kudlit sa loob ng salita ay naiiwan: i'm).
  static final _leadQuote = RegExp(r"(^|\s)'+(?=[a-z])");
  static final _tailQuote = RegExp(r"'+(?=\s|$)");

  /// Iisang baybay: hindi → di, iyon / yon → yun, iyan → yan, ito → to.
  static const _same = {
    'hindi': 'di', 'hinde': 'di', 'iyon': 'yun', 'yon': 'yun', "'yon": 'yun', "'yun": 'yun',
    'iyan': 'yan', 'nyan': 'niyan', 'ito': 'to', 'parin': 'pa rin', 'ganon': 'ganun', 'nalang': 'na lang',
    "ano'ng": 'anong', 'kuwento': 'kwento', 'din': 'rin',
  };

  /// Maliit na titik, walang bantas / emoji, iisang baybay. Ito ang binabasa ng
  /// lahat ng rules dito at ng MoodMatrix.
  static String clean(String text) {
    final t = TextNormalizer.normalize(text)
        .toLowerCase()
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll(_emoji, ' ')
        .replaceAll(_punct, ' ')
        .replaceAllMapped(_leadQuote, (m) => m[1]!)
        .replaceAll(_tailQuote, '')
        .replaceAll(_space, ' ')
        .trim();
    if (t.isEmpty) return '';
    return t.split(' ').map((w) => _same[w] ?? w).join(' ');
  }

  /// Mas mahaba rito → kuwento na (more), hindi maikling tugon.
  static const maxWords = 16;

  // ── what_if ──
  static final _whatIf = RegExp(
    r"^(?:(?:and|but|eh|e|so|ok|okay|zoe|pero|tapos|kaso|kasi|hmm)\s+)*"
    r"(?:what if|paano (?:naman )?(?:kung|kapag|pag)|suppose|kunwari|sakaling"
    r"|what (?:happens|will happen|would happen) if"
    r"|(?:ano|anong) (?:ang )?mangyayari (?:kung|pag|kapag))\b"
    r"|^(?:eh|e) (?:kung|pag|kapag)\b|^(?:and|but) if\b"
    r"|\b(?:pero|but|kaso|kasi) (?:what if|paano kung)\b"
    r"|\bi'?m (?:so |really )?(?:scared|afraid|worried) (?:that )?(?:it|i|they|we|he|she)"
    r"(?:'?ll| will| won'?t| might| can'?t)\b"
    r"|\b(?:takot|natatakot) ako(?:ng)? (?:na )?(?:baka |di |mag-?\w+ )",
  );

  // ── worse ──
  static const _downWords = r"stressed|tired|scared|upset|sad|anxious|confused|worried|nervous|overwhelmed|down|angry|mad";
  static final _worse = RegExp(
    r"\blalo(?:ng)?\b(?! na\b(?! ako))"
    r"|\blum(?:al)?ala\b|\bmas malala\b|\bworse\b|\bfrom bad to\b|\bmula masama\b"
    r"|\bmas na-?(?:stress|scare|confuse|sad|worry|down|inis|badtrip|upset|anxious|tired|drain)\w*"
    r"|\bmas (?:nalito|nalungkot|natakot|napagod|kinabahan|bumigat|nainis|naguluhan)\b"
    r"|\bmas naging (?!okay|ok|magaan|light|better|calm|masaya|happy)\w+"
    r"|\bmas (?:mabigat|masakit|heavy|malungkot|pagod|tired|sad|worried|kabado|anxious|stressed) (?:na |pa (?!siya|sila|kaysa))(?!sila|kaysa)"
    r"|\bmas (?:mabigat|masakit|heavy|malungkot) na$"
    r"|\b(?:even )?more (?:"
        '$_downWords'
        r")\b(?! than (?:him|her|them|everyone|anyone))"
    r"|\beven (?:sadder|heavier|worse|angrier)\b|\b(?:it'?s|feels?) (?:only |just )?(?:getting )?heavier\b|\bheavier now\b"
    r"|\bi feel smaller\b|\bhurts even more\b|\bweighs on me\b"
    r"|\bnow i'?m (?:really |even |so )?(?:"
        '$_downWords'
        r"|crying)\b|\bi'?m crying now\b"
    r"|\b(?:umiiyak|naiyak|naiiyak) na (?:tuloy )?ako\b"
    r"|\bngayon (?:galit|badtrip|inis|malungkot) na\b"
    r"|\bi regret\b|\bi shouldn'?t have (?:thought|said|brought|opened|told)\b"
    r"|\bsana di ko na (?:lang )?(?:binanggit|sinabi|inisip|na-?open|kinwento|nabanggit)\b"
    r"|\b(?:everything is )?too much now\b|\b(?:sobra|too much) na lahat\b"
    r"|\bsumama (?:lalo )?ang (?:loob|pakiramdam)\b",
  );

  // ── didnt_help ──
  static const _fillW = r"(?:siya|yan|yun|to|naman|talaga|pa|rin|na|man|eh|really|actually|it|that|this|masyado|gaano|lang|ganun) ";
  static final _didntHelp = RegExp(
    // "di (naman yan) nakatulong / gumana / nag-work"
    r"\b(?:di|wala|walang|wala ring?|didn'?t|doesn'?t|don'?t|did not|does not|isn'?t|not|no|won'?t|will not) (?:"
        '$_fillW'
        r"){0,4}"
    r"(?:nakatulong|nakakatulong|nakahelp|naka-?help|nag-?help|help|helped|helping|helpful|gumana|gumagana|work|worked|working"
    r"|nag-?work|nagwo-?work|mag-?wo-?work|umubra|uubra|umuubra|effective|tulong|epekto|effect|difference|nagbago"
    r"|changed|nakakatawa|make a difference|do anything|did anything)\b(?! (?:me yesterday|ako kahapon))"
    r"|\bwala (?:pa )?(?:ring|rin|namang|naman) (?:nangyari|nangyayari|nagbago|epekto|effect|difference|tulong|silbi)\b"
    r"|\bwalang (?:nangyari|nangyayari)\b|\bnothing (?:changed|happened|works)\b|\bit failed\b"
    // "ganun pa rin", "same pa rin", "still the same", "stressed pa rin ako"
    r"|\bstill (?:the same|heavy|stressed|sad|tired|anxious|worried|nervous|upset|can'?t|feel|feels|not)\b|\bsame feeling\b"
    r"|\b(?:ganun|same|pareho|parehas|mabigat|heavy|stressed|malungkot|kabado|kinakabahan|inis|sad|anxious|worried|pagod) pa rin\b"
    r"|\bdi pa rin (?:ako |siya )?(?:makapagsimula|makasimula|maka-?start|makagalaw|gumagaan|mawala|nawawala|okay|ok)\b"
    // "na-try ko na yan", "sinubukan ko, walang nagbago"
    r"|\b(?:na-?try|nagawa|nasubukan|sinubukan|ginawa) ko na (?:yan|yun|to|pero|kaso|eh)\b"
    r"|\b(?:na-?try|sinubukan|ginawa) ko (?:na )?(?:pero |kaso )?(?:wala|waley|di)\b"
    r"|\bi(?:'ve| have)? already (?:tried|did|done) (?:that|it|this)\b|\bi tried (?:(?:it|that) )?(?:and |but )?(?:nothing|it (?:failed|didn'?t))"
    // "may iba pa ba?", "something else please", "iba naman"
    r"|\b(?:may|meron)(?: ka)? (?:iba|ibang)(?: \S+){0,3}(?: ba| idea| paraan| pa)\b|\bmay iba ka pa\b"
    r"|\bany other (?:idea|way|ideas|option)\b|\bsomething else\b|\banother (?:idea|way|one)\b"
    r"|\biba naman\b|\bibang (?:idea|ideya|paraan|way)\b"
    // ayaw sa idea
    r"|\b(?:ayoko|ayaw ko|i don'?t like|di ko (?:gusto|bet|type|trip)) (?:ng |ang |yung |na |that |the |your )?"
    r"(?:idea|ideya|ideyang|suggestion|payo|advice|yan|niyan|that)\b"
    r"|\bdi (?:naman )?yan (?:ang |yung )?(?:kailangan|gusto|need|hanap)\b|\bnot what i (?:need|want)\b"
    r"|\b(?:that|it|this) won'?t (?:work|help)\b"
    r"|\b(?:ang hirap|mahirap|di ko kaya|di ko magagawa|di ko kayang) (?:na )?gawin (?:yan|niyan|yun|nun|to|nito)\b|\bhard to do\b"
    r"|\bwaley\b|\bjoke didn'?t land\b"
    r"|^(?:i don'?t think so|parang di|parang di naman|nope still .*|nope heavy .*|di mabigat pa rin)$",
  );

  // ── better ──
  static const _okNa = r"(?:okay|ok|oks|ayos|maayos|fine|good|goods|kalmado|calm|better|relaxed|masaya|happy)";
  static final _better = RegExp(
    r"\b"
        '$_okNa'
        r" na (?:rin |ulit |talaga |nga |yata |siguro )*(?:ako|ko)\b"
    r"|\bmas (?:okay|ok|light|calm|kalmado|magaan|clear|better|maayos|masaya|mabuti|relaxed) (?:na|ako)\b"
    r"|\bmedyo (?:okay|ok|better|gumaan|magaan|kumalma|masaya) na\b"
    r"|\bgumaan (?:na|rin|talaga|nga|ang|yung|kahit)\b|^gumaan$|\bkumalma na\b|\bnabawasan na\b"
    r"|\b(?:nakatulong|nakahelp|naka-?help|nag-?work|gumana) (?:yun|yan|siya|ka|to|nga|talaga|rin|naman|yung)\b"
    r"|^(?:gumana|nag-?work|nakatulong|nakahelp|it worked|it helped)$"
    r"|\bthat (?:really |actually |kinda )?(?:helped|helps|worked)\b|\bit (?:really |actually )?(?:worked|helped)\b"
    r"|\bi (?:really )?needed that\b|\b(?:need|kailangan) ko (?:talaga )?(?:yun|yan)\b"
    r"|\bi(?:'?m| am) (?:feeling )?(?:a lot |much |a bit |so much |way )?(?:better|lighter|calmer|relieved)\b"
    r"|\bi(?:'?m| am) (?:fine|good|okay|ok|all right|alright) (?:now|really|na)\b"
    r"|\b(?:i )?feel (?:a lot |much |a bit |so much |way |a little )?(?:better|lighter|calmer|relieved)\b|^(?:a bit|much|a lot|a little) better$"
    r"|\b(?:chest|head|mind) (?:is |feels )?(?:lighter|clearer)\b|\bit'?s (?:lighter|better) now\b"
    r"|\bnot (?:as|so|that) bad (?:anymore|now)\b|\bno longer (?:"
        '$_downWords'
        r")\b"
    r"|\bdi na (?:ako |siya |yun )?(?:gaano(?:ng)? |masyado(?:ng)? )?(?:ganun )?(?:ka-?)?(?:ganun )?(?:kinakabahan|nervous|mabigat|kabigat|bigat|heavy|masakit|malungkot|"
        '$_downWords'
        r")\b"
    r"|\bi can breathe\b|\bnakahinga na\b|\bna-?relieve(?:d)?\b|\bnaginhawahan\b"
    r"|\bi think i can (?:do it|do this)\b|\bkaya ko na\b"
    r"|\b(?:natapos ko na|tapos na|done na|natapos na) (?:ang |yung )?(?:isa|una)\b|\bi (?:finished|did) one\b"
    r"|^i(?:'ve)? (?:already )?started(?: already)?$|\b(?:nakapagsimula|naka-?start|nakasimula) na\b"
    r"|\bnapa-?(?:ngiti|smile|tawa)\b|\bmade me (?:smile|laugh)\b|\bsmiling again\b|\b(?:naka-?smile|nakangiti) na\b"
    r"|\b(?:mas )?(?:malinaw|clear) na (?:ang |yung )?(?:isip|utak)\b|\b(?:good|great) idea\b|\bang (?:ganda|galing) ng idea?(?:ya)?\b"
    r"|^(?:ha){2,}h?$|^(?:he){2,}h?$",
  );

  /// May kontra ("okay na ako pero pagod"), hiling ("sana gumaan na"), o tungkol
  /// sa iba ("okay na yung kapatid ko") → hindi better.
  static final _notBetter = RegExp(
    r"\b(?:pero|but|kaso|although|kahit)\b|\b(?:sana|wish|want to|gusto ko(?:ng)?|hope|used to|kailan)\b"
    r"|\b(?:di|not|isn'?t|didn'?t) (?:pa |naman |really |talaga )?(?:ako )?(?:okay|ok|fine|good|better|gumaan)\b"
    r"|\b(?:than me|kaysa sa akin|sakin)\b|\b(?:he|she|they|siya|sila|niya|nila) (?:is|are|was|said|feels?)\b",
  );

  static final _but = RegExp(r"\b(?:pero|but|kaso)\b");

  // ── ask_opinion ──
  static final _ask = RegExp(
    r"\bwhat do you think\b|\bwhat(?:'s| is) your (?:opinion|take|advice|thoughts?)\b|\bwhat should i do\b|\bwhat do i do\b"
    r"|\bwhat would you (?:do|suggest|say)\b|\bwhat can you suggest\b|\bany (?:advice|tips?|suggestions?|thoughts)\b"
    r"|\bgive me (?:a |some |your )?(?:suggestion|advice|tip|opinion)s?\b|\bbe honest\b|\bshould i (?:do it|go for it|just)\b"
    r"|\bam i (?:wrong|right|overreacting|being|the problem|too)\b|\bdo you think i\b|\bis (?:this|it|that) (?:normal|okay|ok|right|wrong)\b"
    r"|\bhow do i (?:fix|handle|solve|deal with) (?:this|it)\b|\bwhere do i (?:even )?(?:begin|start)\b|\bwhat(?:'s| is) the first step\b"
    r"|\bdecide for me\b|\btell me what to do\b|\bdo i have a point\b|\bhelp me (?:think|decide)\b"
    r"|\bwhich (?:one )?(?:is better|should i (?:pick|choose|do))\b|\bwhat to do ba\b"
    r"|\b(?:ano|anong|alin|anu)\b(?: \S+){0,4} (?:tingin|opinyon|opinion|payo|maipapayo|masasabi|suggestion|masusuggest|ma-?suggest|suggest|advice) mo\b"
    r"|\b(?:sa )?tingin mo\b|\b(?:ano|anong) (?:ba |kaya |na |ang )*(?:dapat )?(?:kong )?gagawin(?: ko| mo)?\b|\bdapat (?:ba |ko bang )?kong gawin\b"
    r"|\b(?:may )?(?:payo|advice|tips?|suggestion) ka(?: ba)?\b|\bpayo naman\b|\b(?:alin|ano|anong) (?:ang |ba |kaya |ba ang )*mas (?:maganda|mabuti|okay|ok|tama)\b"
    r"|\b(?:kung|if) ikaw\b|\b(?:magsabi|sabihin) (?:ka|mo) (?:ng |ang |sa akin ang )?totoo\b|\bgagawin ko ba\b|\bitutuloy ko ba\b"
    r"|\b(?:mali|tama) (?:lang )?ba\b|\b(?:magmungkahi|mag-?suggest|suggest) ka\b|\bnormal (?:lang )?ba\b|\bokay lang ba (?:na|to|yun|ako)\b"
    r"|\bpaano ko (?:ba )?(?:to|yun|siya|ito) ?(?:ba )?(?:aayusin|i-?fi-?fix|i-?fix|gagawin|sosolusyunan|haharapin|iha-?handle)?\b"
    r"|\bsaan (?:ba )?ako (?:magsisimula|mag-?start|magsimula|mag-?uumpisa)\b|\b(?:ano|anong) (?:ang )?(?:first step|unang hakbang)\b"
    r"|\bsobra ba\b|\boa ba ako\b|\bikaw na (?:ang )?(?:pumili|mag-?decide|magdesisyon)\b|\bsabihin mo (?:kung )?(?:anong|ano|what) (?:ang )?(?:gagawin|dapat|to do)\b"
    r"|\bmay (?:punto|point) ba\b|\b(?:tulungan|help) mo (?:ako|ko|akong)?(?:ng)? ?mag-?(?:isip|decide)\b",
  );

  /// May araw → listahan / schedule ang tanong ("ano gagawin ko bukas?").
  static final _askDay = RegExp(
    r"\b(?:today|tonight|tomorrow|bukas|mamaya|mamayang|this week|next week|sa (?:lunes|martes|miyerkules|huwebes|biyernes"
    r"|sabado|linggo)|on (?:monday|tuesday|wednesday|thursday|friday|saturday|sunday)|schedule|sched)\b",
  );

  // ── thanks ──
  static final _thanks = RegExp(
    r"(?<![-\w])(?:thanks|thank you|salamat|appreciate|nagpapasalamat|grateful|thankful|thank u)\b"
    r"|^(?:zoe )?(?:ang|napaka) ?(?:bait|galing|sweet|kind|thoughtful) mo\b|^(?:the )?best ka\b|\byou'?re (?:so |really |very )?(?:kind|the best|sweet|great)\b"
    r"|\bnice of you\b|^ang (?:bait|sweet|kind|galing) naman(?: zoe)?$|\bmalaking bagay to\b",
  );

  /// "she said thank you", "sabi niya salamat" → kuwento, hindi pasasalamat.
  static final _notThanks = RegExp(r"\b(?:said|say|says|saying|told|sabi|sinabi|sinabihan|nagsabi|no|without|ni)\b(?: \S+){0,3} (?:thanks|thank you|salamat)\b");

  // ── more (malinaw na tuloy ng kuwento) ──
  static final _more = RegExp(
    r"^(?:and|then|tapos|tas|tsaka|saka|kasi|because|cause|kaya nga|that'?s why|so yeah|so ayun|ayun|also|plus|pati)\b(?! (?:okay|ok)\b)"
    r"|^(?:it'?s not just|di lang yun|di lang yan|may isa pa|meron pa|another thing|the worst part|ang worst part|ang masakit)\b",
  );

  /// Uri ng kasunod, o null (hindi sigurado → more sa HopeFlow).
  static HopeFollow? of(String text) {
    final t = clean(text);
    if (t.isEmpty) return null;
    final words = t.split(' ').length;
    if (_whatIf.hasMatch(t)) return HopeFollow.whatIf;
    if (words > maxWords) return _more.hasMatch(t) ? HopeFollow.more : null;
    if (_worse.hasMatch(t)) return HopeFollow.worse;
    final more = _more.hasMatch(t);
    if (!more) {
      // "okay na ako pero pagod pa rin" → halo; makinig muna.
      if (_better.hasMatch(t) && _but.hasMatch(t)) return null;
      // Better muna kapag walang "hindi" ("di na ako kinakabahan" ay better).
      if (_didntHelp.hasMatch(t) && !_di.hasMatch(t)) return HopeFollow.didntHelp;
      if (_better.hasMatch(t) && !_notBetter.hasMatch(t)) return HopeFollow.better;
      if (_ask.hasMatch(t) && !_askDay.hasMatch(t)) return HopeFollow.askOpinion;
      if (_thanks.hasMatch(t) && !_notThanks.hasMatch(t)) return HopeFollow.thanks;
      return null;
    }
    return HopeFollow.more;
  }

  /// "di na ako kinakabahan", "no longer nervous" → better, hindi didnt_help.
  static final _di = RegExp(r"\bdi na (?:ako|ganun|gaano|siya|yun)\b|\bno longer\b");

  // ── reopen ──
  static const _past = r"(?:kanina|kaninang (?:umaga|tanghali|hapon|gabi)|earlier|this morning|before)";
  static final _reopen = RegExp(
    r"\b(?:ganun|same|still|pareho|parehas)\b(?: \S+){0,4} "
        '$_past'
        r"\b"
    r"|\b(?:tungkol|about|yung|update|balita|regarding)\b(?: \S+){0,4} (?:sinabi|kinwento|kinukwento|usapan|issue|problem|problema"
    r"|topic|told you|said|talked about|thing|pinag-?usapan)\b(?: \S+){0,4}(?: "
        '$_past'
        r")?$"
    r"|\b(?:yung|dun sa|update ko|balita ko)\b(?: \S+){0,3} kanina(?: na topic| ko)?$|\bearlier'?s (?:issue|problem|thing)\b|\bupdate on earlier\b"
    r"|\b(?:ituloy|tuloy|continue|itutuloy|balikan|balik) (?:na |muna )?(?:natin|tayo)\b|\blet'?s continue\b|\bgoing back to (?:that|it|earlier)\b"
    r"|\bgo back to (?:that|it|earlier)\b|\btalk about (?:that|it|this) again\b|\bpag-?usapan (?:natin )?ulit\b|\bbalikan yun\b"
    r"|^(?:it|yung feeling|yung kanina) (?:came back|bumalik)\b|^bumalik (?:na naman|yung (?:feeling|kanina))\b|^yun (?:na naman|ulit)\b|\bthat thing again\b"
    r"|\bnasa isip ko (?:na naman|ulit|pa rin)\b|\bon my mind again\b|\bdi ko (?:maalis sa isip|ma-?shake off)\b|\bcouldn'?t shake it off\b"
    r"|\biniisip ko pa rin\b|\bstill (?:thinking about|not over)\b|\bwhere were we\b|\b(?:nasaan|asan|nasan) na nga (?:ba )?tayo\b"
    r"|\bnapaisip ako sa sinabi mo\b|\bthought about what you said\b|\b(?:di|not|i'?m not) pa (?:ako )?(?:tapos|done) (?:doon|dun|roon|yung kanina|yung issue)\b"
    r"|\bdi pa tapos yung (?:kanina|issue kanina|usapan)\b|\bnot done talking\b|\bthe one from before\b|\bisn'?t over\b"
    r"|\b(?:remember|tanda|naaalala|natatandaan)(?: mo)?(?: pa)? (?:ba )?(?:what i (?:told|said)|yung (?:kanina|sinabi|kinwento))\b"
    r"|\bstill haven'?t started\b|\bdi pa rin ako (?:nag-?start|nagsimula|nagsisimula)\b|\b(?:same|parehong) (?:problem|problema|issue)\b"
    r"|\b(?:pagod|tired|sad|malungkot|stressed) (?:na naman |ulit )(?:ako )?(?:like|gaya|as) (?:ng )?"
        '$_past'
        r"\b|\btired again like earlier\b"
    r"|\b(?:pagod|tired|stressed|malungkot) ulit ako (?:like|gaya) (?:ng )?kanina\b"
    r"|\bnangyari (?:na naman|ulit) yung\b|\bhappened again\b.*\bearlier\b|\bdi pa rin (?:okay|naaayos|tapos|maayos) yung kanina\b",
  );

  /// Bumabalik ba sa naunang usapan? (Ginagamit lang kapag may usapan sa loob
  /// ng HopeFlow.reopenFor.)
  static bool isReopen(String text) {
    final t = clean(text);
    return t.isNotEmpty && t.split(' ').length <= maxWords && _reopen.hasMatch(t);
  }
}