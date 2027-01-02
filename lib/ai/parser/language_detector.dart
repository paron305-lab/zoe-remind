import 'package:zoe_remind/ai/knowledge/knowledge_shorthand.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Polish 3b — anong wika ang mensahe ng user? Code lang (walang Qwen), wala
/// pang isang millisecond, at gumagana offline.
///
///   "What do I have today?"      → English
///   "Ano ang gagawin ko ngayon?" → Tagalog
///   "Remind me bukas ng 7 PM"    → Taglish ([ZoeLanguage.both])
///   "ok" · "7 PM" · "haha"       → null (hindi tiyak → ituloy ang huling wika)
///
/// Kapalit ito ng language picker (onboarding, Settings, globe sa chat). Ang
/// controller ang nagse-save ng huling wika, kaya tama rin ang wika ng mga
/// linyang si Zoe ang nauuna (bati, nudge, check-in).
///
/// Paano gumagana: binibilang ang mga salitang siguradong Tagalog at siguradong
/// English. Ang mga salitang ginagamit sa dalawa ("may", "ate", "sorry",
/// "good morning") ay hindi binibilang mag-isa.
/// Test: test/ai/language_detector_test.dart
class LanguageDetector {
  LanguageDetector._();

  static ZoeLanguage? detect(String text) {
    final s = _prepare(text);
    final words = [for (final m in _word.allMatches(s)) m[0]!];
    if (words.isEmpty) return null;

    var tlFn = 0, tl = 0, enFn = 0, en = 0;
    for (final w in words) {
      if (_neutral.contains(w)) continue;
      if (_tlFunction.contains(w)) {
        tlFn++;
      } else if (_tlWords.contains(w) || _isTagalogForm(w)) {
        tl++;
        // "mag-focus", "na-late", "nag-exam": Tagalog na unlapi + salitang English.
        final root = w.contains('-') ? w.split('-').last : '';
        if (_enWords.contains(root) || _enFunction.contains(root)) en++;
      } else if (_enFunction.contains(w)) {
        enFn++;
      } else if (w.contains('-') && _tlPrefix.hasMatch(w)) {
        tlFn++; // "i-remind", "na-miss", "pa-save"
        en++;
      } else if (_enWords.contains(w) || _enForm.hasMatch(w)) {
        en++;
      }
    }

    // "may": Tagalog ("may lakad") maliban sa "I may", "May 5", "may be".
    if (_tlMay.hasMatch(s)) tlFn++;
    // "to" = "ito" sa "ano to?", "kanino to".
    if (tlFn + tl > 0 && _tlTo.hasMatch(s) && enFn > 0) enFn--;

    final tagalog = tlFn + tl;
    final english = enFn + en;
    if (tagalog == 0 && english == 0) return null;

    // Maikli at walang salitang pang-ugnay ("gym", "buy milk") → hindi tiyak.
    if (words.length <= 2 && tlFn == 0 && enFn == 0 && tagalog + english < 2) return null;

    if (tagalog == 0) return ZoeLanguage.english;
    if (english == 0) return ZoeLanguage.tagalog;
    // Isang salitang Tagalog lang sa buong English na pangungusap:
    // "What does mahal mean?", "I cooked sinigang for my family".
    if (tlFn == 0 && enFn >= 2 && english >= tagalog * 3) return ZoeLanguage.english;
    return ZoeLanguage.both;
  }

  // ───────────────────────── Paghahanda ─────────────────────────

  static final _word = RegExp(r"[a-z]+(?:-[a-z]+)*");
  static final _apostrophe = RegExp("['’‘`´]");

  /// Mga pariralang ginagamit sa parehong wika, at mga pangalan na mukhang Tagalog.
  static final _drop = RegExp(
      r'\b(?:thank you(?: so much| very much)?|thanks|good (?:morning|afternoon|evening|night|noon|day)|'
      r'happy (?:birthday|new year)|merry christmas|hong kong|kung fu|kung pao|king kong|new york|'
      r'\d[\d.,]*\s*% (?:of|ng)|\d+(?::\d+)?\s*(?:am|pm)?|(?:https?|www)\S+)\b');

  static String _prepare(String text) => KnowledgeShorthand.expand(text.replaceAll(_apostrophe, "'"))
      .toLowerCase()
      .replaceAll("'", '')
      .replaceAll('ñ', 'n')
      .replaceAll(_drop, ' , ');

  static final _tlMay = RegExp(
      r'(?:^|[,.!?] ?|\b(?:ako|ka|siya|tayo|kami|sila|kasi|pero|kung|na|ba|at|si \w+) )may (?!i\b|be\b|not\b|have\b|need\b|the\b|it\b|you\b|\d)(?=[a-z]{2,})');
  static final _tlTo = RegExp(
      r'\b(?:ano|sino|saan|kanino|bakit|paano|magkano|na|ba|ko|mo|yan|yun|nga|lang|kaya|gawin|kunin|ilagay|i-?save|i-?note|tandaan) to\b|\bto (?:ba|nga|na|po|ang|yung|pala|lang)\b');

  /// Mga anyo ng pandiwang Tagalog ("nakakapagod", "magluluto", "pinag-usapan",
  /// "ireremind", "nag-exam"). Haba ≥ 6 para hindi tumama sa maiikling English.
  static final _tlAffix = RegExp(
      r'^(?:nakaka|nakikipag|nakipag|nagka|nagpa|nagsi|nag|naka|napaka|napag|naki|pinag|pinaka|pina|ipag|ipa|ipin|paki|pakiki|makaka|makiki|maka|magka|magpa|mag|mang|nang|kaka|tinata|sinasa|ginaga|binibi|kinaka|ire|iu-|i-|mai|nai)[a-z-]{3,}$');
  static final _enLookalike = RegExp(
      r'^(?:magaz|magic|magnet|magni|magma|maggi|magent|magist|nagg|naked|mango|manga|manger|mangl|pakistan|image|mail|main|maint|maiz|mai$|irel|iron|irri|ipad|iphone|ipod|kaka|maiden|nail|naive|ireland|makeup|makeover|makers|making|manage|mangrove|magdal|ipsw|ire$|ires)');

  static final _tlPrefix = RegExp(r'^(?:i|na|pa|ma|mag|nag|maka|naka|ni|pag|naka|nakaka|pinag|um)-');

  static bool _isTagalogForm(String w) =>
      w.length >= 6 && _tlAffix.hasMatch(w) && !_enLookalike.hasMatch(w);

  /// English na dulo ng salita ("feeling", "finished", "really").
  static final _enForm = RegExp(r"^(?!hiling|piling|giting|butihing|panauhing|baling|daraing)[a-z]{3,}(?:ing|tion|ness|ment|ful|less|ought|ould)$");

  // ───────────────────────── Mga salita ─────────────────────────

  /// Ginagamit sa dalawang wika, o hiram na walang sinasabi tungkol sa wika.
  static const _neutral = {
    'ok', 'okay', 'oks', 'hi', 'hello', 'hey', 'helo', 'yo', 'zoe', 'bye', 'babye', 'sorry', 'wow', 'omg', 'lol',
    'haha', 'hahaha', 'hehe', 'hihi', 'huhu', 'hmm', 'hm', 'ah', 'oh', 'ay', 'at', 'ate', 'kuya', 'mama', 'papa', 'mommy',
    'daddy', 'lolo', 'lola', 'tita', 'tito', 'may', 'pala', 'halo', 'am', 'pm', 'wifi', 'wi-fi', 'app', 'facebook',
    'messenger', 'tiktok', 'youtube', 'google', 'jollibee', 'manila', 'makati', 'pasay', 'cebu', 'davao', 'philippines',
    // chat-1: pangalan na mukhang pandiwa ("pina-", "mag-", "nag-").
    'pinatubo', 'magellan', 'magallanes', 'magsaysay', 'maguindanao', 'mandaluyong', 'mangyan', 'manobo', 'nagasaki', 'nagoya', 'nakamura', 'pangasinan',
    'pinoy', 'tagalog', 'taglish', 'english', 'adobo', 'sinigang', 'lumpia', 'pancit', 'barangay', 'gcash', 'e',
  };

  static const _tlFunction = {
    'ang', 'ng', 'mga', 'ko', 'mo', 'ka', 'ako', 'ikaw', 'siya', 'sya', 'tayo', 'natin', 'namin', 'kami', 'kita', 'sa', 'na', 'nang',
    'ba', 'po', 'opo', 'yung', 'yong', 'iyong', 'yun', 'iyon', 'yon', 'yan', 'iyan', 'ito', 'dito', 'diyan', 'dyan', 'doon', 'dun', 'lang',
    'lamang', 'naman', 'nman', 'kasi', 'hindi', 'di', 'wala', 'walang', 'meron', 'mayroon', 'merong', 'para', 'kung', 'pag', 'kapag', 'pero',
    'din', 'rin', 'nga', 'pa', 'niya', 'nya', 'nila', 'kayo', 'nyo', 'niyo', 'ninyo', 'sila', 'si', 'sina', 'ni', 'nina', 'kay', 'kina', 'ano',
    'anong', 'bakit', 'paano', 'saan', 'nasaan', 'sino', 'sinong', 'kailan', 'ilan', 'ilang', 'magkano', 'alin', 'kanino', 'gaano', 'kaya', 'diba',
    'dapat', 'huwag', 'wag', 'akin', 'aking', 'iyo', 'sayo', 'amin', 'atin', 'kanila', 'kanya', 'akong', 'kang', 'kong', 'mong',
    'siyang', 'tayong', 'kaming', 'silang', 'nating', 'naming', 'niyang', 'nilang', 'itong', 'yang', 'iyang', 'nasa', 'mula', 'hanggang', 'habang',
    'dahil', 'kahit', 'saka', 'tsaka', 'tapos', 'bago', 'pati', 'pang', 'kaysa', 'gaya', 'parang', 'eh', 'daw', 'raw', 'yata', 'ata', 'sana',
    'baka', 'siguro', 'muna', 'ulit', 'nalang', 'nlang', 'nandito', 'andito', 'nandiyan', 'andyan', 'oo', 'oonga', 'ganito', 'ganyan', 'ganun', 'ganon',
    'edi', 'kundi', 'imbes', 'basta', 'mismo', 'tungkol', 'ukol', 'tuwing', 'bawat', 'ha',
  };

  static const _tlWords = {
    // Oras
    'ngayon', 'bukas', 'kahapon', 'mamaya', 'kanina', 'umaga', 'tanghali', 'hapon', 'gabi', 'gabing', 'araw', 'araw-araw', 'linggo', 'buwan', 'taon',
    'oras', 'minuto', 'lunes', 'martes', 'miyerkules', 'huwebes', 'biyernes', 'sabado', 'agad', 'lagi', 'palagi', 'minsan', 'noon', 'nung', 'noong',
    'kagabi', 'kamakalawa', 'alas', 'alasais', 'alasdos', 'matagal', 'maaga', 'huli',
    // Damdamin
    'gusto', 'gustong', 'ayaw', 'ayoko', 'ayokong', 'pagod', 'antok', 'gutom', 'busog', 'masaya', 'malungkot', 'lungkot', 'galit', 'inis',
    'takot', 'kabado', 'mahal', 'sakit', 'masakit', 'hirap', 'mahirap', 'madali', 'saya', 'tuwa', 'iyak', 'umiyak', 'umiiyak', 'nalulungkot',
    'nahihiya', 'hiya', 'awa', 'sawa', 'suko', 'pagsubok', 'problema', 'loob', 'isip', 'puso', 'natatakot', 'natutuwa', 'kinakabahan',
    // Gawa
    'gagawin', 'ginawa', 'gawin', 'gawa', 'ginagawa', 'gumawa', 'gawain', 'kumain', 'kakain', 'kain', 'kumakain', 'uminom', 'inom', 'iinom', 'tulog',
    'matulog', 'natulog', 'natutulog', 'gising', 'gumising', 'bumili', 'bibili', 'bili', 'bilhin', 'binili', 'bayad', 'magbayad', 'bayaran', 'punta',
    'pumunta', 'pupunta', 'pupuntahan', 'puntahan', 'uwi', 'umuwi', 'uuwi', 'alis', 'aalis', 'umalis', 'dating', 'dumating', 'darating', 'tawag',
    'tawagan', 'tumawag', 'tatawag', 'sabi', 'sabihin', 'sinabi', 'sinasabi', 'tanong', 'sagot', 'tulong', 'tulungan', 'turuan', 'ituro', 'basahin', 'basa', 'sulat',
    'isulat', 'linis', 'maglinis', 'linisin', 'laba', 'luto', 'lutuin', 'kunin', 'kuha', 'kumuha', 'dalhin', 'dala', 'hanap', 'hanapin', 'hinahanap',
    'tandaan', 'paalala', 'ipaalala', 'paalalahanan', 'alalahanin', 'naaalala', 'nakalimutan', 'kalimutan', 'nakalimot', 'alam', 'malaman', 'nalaman', 'tignan',
    'tingnan', 'tingin', 'ayusin', 'ayos', 'inayos', 'tapusin', 'natapos', 'simula', 'simulan', 'umpisa', 'sumakay', 'sakay', 'lakad', 'lakarin',
    'pasok', 'pumasok', 'papasok', 'pumapasok', 'labas', 'lumabas', 'lalabas', 'bigay', 'ibigay', 'binigay', 'bigyan', 'hiram', 'utang', 'bayarin', 'ipon', 'trabaho', 'aral',
    'kwento', 'ikwento', 'usap', 'kausap', 'kausapin', 'burahin', 'bura', 'dagdag', 'dagdagan', 'palitan', 'bawasan', 'buksan', 'isara', 'patayin', 'ilagay', 'itago', 'hintay',
    'hintayin', 'antay', 'nangyari', 'nangyayari', 'mangyayari', 'magkita', 'kikitain', 'pahinga', 'sumama', 'sama', 'kasama', 'iwan', 'iniwan', 'nawala', 'mawala', 'sumasakit',
    // Paglalarawan
    'maganda', 'pangit', 'mabuti', 'masama', 'malaki', 'maliit', 'mainit', 'malamig', 'init', 'lamig', 'ulan', 'umuulan', 'umulan', 'mabilis', 'mabagal',
    'marami', 'maraming', 'madami', 'madaming', 'konti', 'kaunti', 'sobra', 'sobrang', 'grabe', 'medyo', 'talaga', 'talagang', 'tunay', 'totoo', 'mura', 'libre',
    'pwede', 'puwede', 'pwedeng', 'puwedeng', 'kailangan', 'kailangang', 'kelangan', 'lahat', 'iba', 'ibang', 'isa', 'isang', 'dalawa', 'dalawang', 'tatlo', 'tatlong', 'apat', 'lima', 'limang', 'anim', 'pito', 'walo', 'siyam', 'sampu', 'uno', 'dos', 'tres', 'singko', 'sais', 'siyete', 'otso', 'nuwebe',
    'unang', 'susunod', 'bagong', 'luma', 'buong', 'mas', 'pinaka', 'masarap', 'sarap', 'ganda', 'galing', 'magaling', 'ayan', 'sige', 'salamat', 'kumusta', 'kamusta', 'musta',
    'magandang', 'pasensya', 'pakiusap', 'paki', 'pakisabi', 'hoy', 'uy', 'naku', 'hay', 'sayang', 'bahala',
    // Tao at bagay
    'tao', 'bata', 'anak', 'nanay', 'tatay', 'kapatid', 'asawa', 'jowa', 'kaibigan', 'tropa', 'pamilya', 'bahay', 'kwarto', 'kusina', 'pagkain', 'ulam', 'kanin',
    'tubig', 'gamot', 'pera', 'sweldo', 'sahod', 'damit', 'sapatos', 'sasakyan', 'kotse', 'jeep', 'daan', 'palengke', 'tindahan', 'simbahan', 'eskwela', 'eskwelahan', 'paaralan', 'opisina',
    'balak', 'plano', 'handaan', 'kaarawan', 'kasal', 'libro', 'aso', 'pusa', 'ulo', 'katawan', 'mata', 'buhay', 'mundo', 'bayan', 'bansa', 'pangalan', 'bagay', 'gatas', 'bigas', 'itlog',
    'ibig', 'salita', 'halimbawa', 'dahilan', 'pinagkaiba', 'pagkakaiba', 'kapitbahay', 'boses', 'tunog', 'kulay',
  };

  static const _enFunction = {
    'the', 'a', 'an', 'i', 'is', 'are', 'was', 'were', 'be', 'been', 'being', 'you', 'your', 'yours', 'youre', 'im', 'ive', 'ill', 'id', 'my', 'mine', 'me', 'we',
    'our', 'ours', 'us', 'he', 'she', 'his', 'her', 'him', 'they', 'them', 'their', 'it', 'its', 'and', 'or', 'but', 'of', 'to', 'in', 'on', 'for', 'from', 'with', 'without',
    'by', 'as', 'about', 'into', 'over', 'under', 'after', 'before', 'until', 'than', 'then', 'that', 'thats', 'this', 'these', 'those', 'there', 'theres', 'here', 'if',
    'because', 'so', 'when', 'where', 'who', 'whos', 'what', 'whats', 'which', 'why', 'how', 'hows', 'do', 'does', 'did', 'dont', 'doesnt', 'didnt', 'not', 'no', 'cant', 'cannot', 'can',
    'could', 'would', 'should', 'will', 'wont', 'wouldnt', 'shouldnt', 'have', 'has', 'had', 'havent', 'hasnt', 'isnt', 'arent', 'wasnt', 'just', 'any', 'some', 'all', 'every',
    'also', 'too', 'very', 'really', 'yes', 'yeah', 'yep', 'nope', 'lets', 'let', 'shes', 'hes', 'theyre', 'youve', 'youll', 'up', 'out', 'off', 'again', 'still',
  };

  static const _enWords = {
    'today', 'tomorrow', 'yesterday', 'tonight', 'morning', 'afternoon', 'evening', 'night', 'week', 'weekend', 'month', 'year', 'day', 'days', 'time', 'hour', 'hours', 'minutes', 'now', 'later', 'soon', 'next',
    'last', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday', 'always', 'never', 'everyday',
    'remind', 'reminder', 'reminders', 'task', 'tasks', 'note', 'notes', 'save', 'add', 'create', 'delete', 'remove', 'edit', 'change', 'move', 'cancel', 'list', 'show', 'find', 'search', 'open', 'schedule', 'plan', 'plans',
    'please', 'help', 'need', 'want', 'like', 'love', 'hate', 'feel', 'think', 'know', 'remember', 'forget', 'forgot', 'make', 'made', 'get', 'got', 'give', 'take', 'took', 'go', 'going', 'went', 'come', 'came', 'see', 'saw', 'look',
    'tell', 'told', 'say', 'said', 'talk', 'ask', 'work', 'study', 'read', 'write', 'eat', 'drink', 'sleep', 'wake', 'buy', 'bought', 'pay', 'paid', 'call', 'text', 'send', 'meet', 'finish', 'finished', 'start', 'started', 'done',
    'tired', 'sad', 'happy', 'angry', 'mad', 'stressed', 'anxious', 'worried', 'lonely', 'bored', 'sick', 'scared', 'excited', 'busy', 'hungry', 'sleepy', 'fine', 'good', 'great', 'bad', 'better', 'best', 'worst', 'hard', 'easy', 'nice', 'right', 'wrong',
    'new', 'old', 'big', 'small', 'long', 'short', 'first', 'second', 'more', 'less', 'much', 'many', 'only', 'maybe', 'enough', 'other', 'another', 'same', 'different', 'free',
    'meeting', 'project', 'report', 'homework', 'assignment', 'exam', 'class', 'school', 'office', 'boss', 'friend', 'friends', 'family', 'mom', 'dad', 'mother', 'father', 'brother', 'sister', 'baby', 'house', 'home', 'room', 'food', 'dinner', 'lunch', 'breakfast', 'water', 'coffee',
    'money', 'bill', 'bills', 'rent', 'groceries', 'medicine', 'vitamins', 'doctor', 'dentist', 'gym', 'party', 'birthday', 'trip', 'flight', 'car', 'phone', 'laptop', 'password', 'number', 'address', 'name', 'thing', 'things', 'something', 'anything', 'nothing', 'everything', 'someone', 'people', 'life', 'world',
    'joke', 'story', 'question', 'answer', 'mean', 'means', 'meaning', 'difference', 'between', 'explain', 'define', 'example', 'capital', 'country', 'percent', 'calculate', 'convert', 'solve', 'translate', 'weather', 'rain', 'news', 'music', 'movie', 'book', 'game',
    'happened', 'happen', 'missed', 'complete', 'completed', 'left', 'coming', 'overdue', 'pending', 'due', 'deadline', 'alarm', 'snooze', 'watch', 'play', 'clean', 'wash', 'cook', 'walk', 'run', 'rest', 'relax', 'break', 'breathe', 'try', 'stop', 'keep', 'wait', 'leave', 'stay', 'live', 'die', 'win', 'won', 'lost', 'passed', 'failed', 'pass', 'fail',
    'awesome', 'amazing', 'cool', 'sure', 'whatever', 'nevermind', 'mind', 'idea', 'advice', 'proud', 'alone', 'guilty', 'overwhelmed', 'lazy', 'motivated', 'focus', 'hope', 'wish',
  };
}