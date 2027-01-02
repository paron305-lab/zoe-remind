/// chat-1 — May salita bang nagsasabi ng damdamin o hirap ang mensahe? PURE.
///
/// Ang e5 (kahulugan) ay nagbibigay ng mataas na iskor kahit sa karaniwang
/// usapan ("I just got home" → big_day_tomorrow 0.86), kaya hindi na sapat ang
/// e5 lang para magsimula ng comfort. Kailangan ding may isa sa mga ito (o sa
/// keywords ng TopicRules, o tono ng ToneDetector).
///
/// Mas malawak ito kaysa sa ToneDetector: hindi nito sinasabi kung ANO ang
/// nararamdaman, kundi kung may nararamdaman ba.
class FeelingWords {
  FeelingWords._();

  static final _words = RegExp(
    r"\b(?:"
    // English
    r"feel|feels|feeling|felt|tired|exhaust\w*|drain\w*|burn(?:ed|t) out|burnout|stress\w*|overwhelm\w*|pressur\w*|panic\w*|anxi\w*|nervous|worr(?:y|ied|ying)"
    r"|scared|afraid|fear\w*|terrified|sad|lonely|alone|empty|numb|hurt|hurts|cry\w*|cried|upset|angry|mad|annoy\w*|frustrat\w*|hate|jealous|envious|envy"
    r"|guilt\w*|asham\w*|embarrass\w*|regret\w*|disappoint\w*|insecure|worthless|useless|hopeless|helpless|unmotivated|motivation|lazy|procrastinat\w*"
    r"|struggl\w*|hard|tough|difficult|suffer\w*|stuck|i'?m (?:so |totally |completely )?lost|confus\w*|fail\w*|failure|not (?:good|smart|pretty) enough|behind|left out|ignored|nobody|no one|give up|giving up|quit"
    r"|can'?t (?!wait)(?:\w+ ){0,3}(?:focus|sleep|do (?:this|it)|start|stop|decide|choose|handle|cope|concentrate|keep up|take|breathe|think)|cannot (?:sleep|focus|decide|cope)|cant (?:focus|sleep|decide|start)"
    r"|(?:it'?s|this is|that'?s|everything is) too much|(?:too|so) (?:much|many) (?:work|to do|homework|stress|pressure|tasks?|things to|problems?|on my (?:plate|mind)|going on|deadlines?|responsibilit\w*)|deadline|overthink\w*|exam|interview|presentation|defense|burden|unfair|yelled|scolded|shouted|toxic|miss (?:my|him|her|them|you)"
    // Hirap na walang pangalan ng damdamin ("I keep putting it off")
    r"|doubt\w*|good enough|(?:zero|no|not enough) (?:time|energy)|hours in the day|(?:hours?|oras) (?:lang )?(?:lagi )?(?:of sleep|ng tulog|ang tulog|(?:lang )?tulog)|(?:night|full night) of sleep|took all my|aches?|aching"
    r"|i keep|i always|i never|here i am still|still (?:in bed|haven'?t|not)|instead of|postpon\w*|put(?:ting)? (?:it|things|this) off|another chance|(?:lost|losing) interest|don'?t care|dont care|should i\b.*\bor\b"
    r"|the only one|doesn'?t get it|better than me|can'?t get my|out of control"
    r"|proud|happy|excited|grateful|finally|passed|promoted|hired|won|accomplish\w*|don'?t (?:want|feel like|know what to do)|dont (?:want|feel like|know what to do)"
    // Tagalog / Taglish
    r"|pagod|napapagod|nakakapagod|antok|puyat|hirap|mahirap|nahihirapan|kaya ko|di ko kaya|hindi ko kaya|kinakaya|stressed|nai-?stress|na-?stress|kabado|kinakabahan|kaba|takot|natatakot"
    r"|nag-?aalala|bahala|malungkot|nalulungkot|lungkot|iyak|umiiyak|naiiyak|umiyak|nag-?iisa|mag-?isa|walang (?:gana|kausap|kasama|kwenta|silbi|energy|lakas|motivation|nagmamahal|nakakaintindi)"
    r"|wala akong (?:gana|kausap|kasama|kaibigan|kwenta|silbi|natapos|energy|lakas|motivation)|tinatamad|tamad|nakakatamad|galit|nagagalit|inis|naiinis|nakakainis|badtrip|bwisit|inggit|naiinggit"
    r"|hiya|nahihiya|napahiya|pinahiya|pinagalitan|sinigawan|nasaktan|masakit|sakit|sawa|sawang|suko|susuko|ayoko|ayaw ko|naguguluhan|nalilito|gulong|bigat|mabigat|loob|dibdib|problema"
    r"|sabay-?sabay|inurong|ipinagpaliban|pinagpaliban|(?:di|hindi) ko (?:pa rin )?(?:alam (?:kung|if)|nagagawa|magawa|matapos|masimulan)|wala man lang|(?:mas )?(?:magaling|maganda|matalino)(?: pa)? (?:sa akin|kaysa sa akin|kesa sa akin)|nawalan (?:na )?ako ng (?:interest|gana)|nakatulala"
    r"|naiiwan|naiwan|napag-?iiwanan|huli na|bobo|tanga|pangit ko|palpak|bagsak|bumagsak|sablay|pagkukulang|kulang|tambak|dami|daming|(?:hindi|di) pa tapos|not done yet|unfinished|pressure|sobra|sobrang|hindi (?:makatulog|makapag-?\w+|makafocus|ako sapat)|di makatulog"
    r"|mag-?move on|iniwan|niloko|tampo|nagtatampo|saya|masaya|natutuwa|proud|sa wakas|nakapasa|pumasa|na-?promote|natanggap|nakakatuwa|salamat|sana|miss ko|namimiss"
    r")\b",
  );

  /// Karaniwang gamit na hindi damdamin.
  static final _plain = RegExp(
    r"\bfeel free\b|\bfeel like (?:eating|watching|having)\b|\bhard ?(?:drive|copy|disk|ware)\b|\blost and found\b|\bso much (?:better|fun)\b|\bno problema\b|\bwalang problema\b|\bbahala na si batman\b"
    r"|\bmag-?isa lang\b(?!.*\b(?:lungkot|malungkot)\b)|\bso many (?:cats|dogs|people here)\b",
  );

  /// true = may damdamin o hirap sa [lower] (maliit na titik).
  static bool any(String lower) =>
      _words.hasMatch(lower.replaceAll(RegExp('[’‘`´]'), "'").replaceAll(_plain, ' '));
}
