/// ZoeHope H3b — ItemGuess: ang "bagay" na gagawin (pangalan ng task /
/// reminder) mula sa sinabi ng user.
///
/// PURE (walang database). Dalawang gamit:
///   • [fromTexts] — HULA mula sa kuwento ng user (maingat):
///       "di ko pa nasisimulan yung report"   → "report"
///       "stressed ako sa thesis ko"          → "thesis"
///       "I keep putting off my math homework" → "math homework"
///       "ang dami kong gagawin"              → null (walang bagay → magtatanong)
///       "pagod na pagod ako sa trabaho"      → null (pangkalahatan, hindi task)
///   • [answer] — SAGOT sa "Ano 'yung uunahin mo?" (maluwag):
///       "yung thesis"                        → "thesis"
///       "siguro yung email kay boss"         → "email kay boss"
///       "the email to my boss I keep putting off" → "email to my boss"
///
/// Ang orihinal na titik ng user ang ibinabalik (hindi lowercase), ≤ 40 letra.
/// Data ng bench: assets_src/hope/answers/h3.json (items).
class ItemGuess {
  ItemGuess._();

  /// Pinakamahabang item (plan H3 §2).
  static const maxChars = 40;

  /// Pinakamaraming salita ng hula mula sa kuwento.
  static const _maxGuessWords = 3;

  /// Bantas at emoji → space (pinapanatili ang ' at -).
  static final _punct = RegExp(r'[!?.,~…;:"“”()\[\]{}*_/\\|]+');
  static final _emoji = RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true);

  static String _clean(String text) => text
      .replaceAll(_emoji, ' ')
      .replaceAll(_punct, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // ───────────────────────── Hula (kuwento) ─────────────────────────

  /// Mga salitang sinusundan ng bagay ("yung report", "my thesis", "sa labada").
  static const _markers = {'yung', "'yung", 'ung', 'iyong', 'ang', 'the', 'my', 'sa'};

  /// Katapusan ng bagay ("yung report KO", "my thesis YET").
  static const _stops = {
    'ko', 'mo', 'niya', 'nila', 'natin', 'namin', 'ninyo', 'pa', 'na', 'ngayon', 'today', 'tonight',
    'tomorrow', 'bukas', 'mamaya', 'kanina', 'kahapon', 'kasi', 'pero', 'at', 'and', 'but', 'tapos',
    'eh', 'e', 'lang', 'naman', 'talaga', 'sana', 'para', 'dahil', 'because', 'so', 'yet', 'still',
    'again', 'ulit', 'din', 'rin', 'nga', 'ba', 'kaya', 'is', 'was', 'are', 'am', 'it', 'that',
    'this', 'i', 'im', "i'm", 'ako', 'ka', 'siya', 'to', 'for', 'on', 'in', 'by', 'ng', 'kay',
    'with', 'of', 'ay', 'anymore', 'already', 'pala', 'po', 'please', 'anyway', 'huhu', 'hays',
    'haay', 'grabe', 'sobra', 'sobrang', 'kahit', 'kung', 'if', 'when', 'pag', 'kapag', 'due',
  };

  /// Hindi bagay na gagawin: nararamdaman, dami, oras, tao, pangkalahatan.
  static const _notItem = {
    'dami', 'daming', 'marami', 'bigat', 'hirap', 'sakit', 'pagod', 'gulo', 'saya', 'lungkot',
    'stress', 'stressed', 'init', 'lamig', 'tamad', 'bagal', 'bilis', 'ganda', 'pangit', 'sobra',
    'sobrang', 'galing', 'buong', 'araw', 'gabi', 'umaga', 'hapon', 'linggo', 'week', 'day', 'days',
    'time', 'oras', 'lahat', 'everything', 'things', 'thing', 'stuff', 'bagay', 'gawain', 'gagawin',
    'tasks', 'task', 'work', 'trabaho', 'office', 'opisina', 'school', 'eskwela', 'bahay', 'home',
    'buhay', 'life', 'sarili', 'myself', 'deadline', 'deadlines', 'boss', 'manager', 'teacher',
    'prof', 'mama', 'papa', 'nanay', 'tatay', 'kapatid', 'kuya', 'ate', 'friend', 'friends',
    'partner', 'jowa', 'mom', 'dad', 'way', 'same', 'one', 'first', 'last', 'worst', 'best',
    'pinaka', 'pinakamahirap', 'ibang', 'isang', 'kong', 'akong', 'aking', 'iyong', 'mong', 'head',
    'ulo', 'katawan', 'body', 'feeling', 'pakiramdam', 'mood', 'isip', 'mind', 'utak', 'puso',
    'heart', 'tao', 'people', 'kanila', 'amin', 'akin', 'iyo', 'start', 'simula', 'end', 'dulo',
    'moment', 'point', 'list', 'listahan',
  };

  /// Hula ng item mula sa mga mensahe ng usapan — [newestFirst]: ang
  /// pinakabagong mensahe muna. null = walang malinaw na bagay.
  static String? fromTexts(Iterable<String> newestFirst) {
    for (final t in newestFirst) {
      final g = guess(t);
      if (g != null) return g;
    }
    return null;
  }

  /// Hula mula sa isang mensahe.
  static String? guess(String text) {
    final words = _clean(text).split(' ').where((w) => w.isNotEmpty).toList();
    for (var i = 0; i < words.length - 1; i++) {
      if (!_markers.contains(words[i].toLowerCase())) continue;
      var j = i + 1;
      // "yung mga reports ko" → laktaw ang "mga".
      if (j < words.length && words[j].toLowerCase() == 'mga') j++;
      if (j >= words.length) continue;
      if (_notItem.contains(words[j].toLowerCase())) continue;
      final out = <String>[];
      for (var k = j; k < words.length && out.length < _maxGuessWords; k++) {
        final w = words[k].toLowerCase();
        if (_stops.contains(w) || _markers.contains(w)) break;
        out.add(words[k]);
      }
      if (out.isEmpty) continue;
      // Huling salita ay pangkalahatan ("yung report sa work") → putulin.
      while (out.length > 1 && _notItem.contains(out.last.toLowerCase())) {
        out.removeLast();
      }
      final item = _fit(out.join(' '));
      if (item != null && !_junk.contains(item.toLowerCase())) return item;
    }
    return null;
  }

  // ───────────────────────── Sagot (tanong ni Zoe) ─────────────────────────

  /// Pambungad bago ang bagay ("siguro", "uunahin ko", "di ko pa nasisimulan"…).
  static final _lead = RegExp(
    r"^(?:i guess|i think|maybe|probably|siguro|baka|parang|ahm|uhm|hmm+|ah|eh|well|okay|ok|sige|oo|yes"
    r"|start (?:with|tayo sa|sa|natin sa|ko sa)|let'?s start with|uunahin ko(?: na)?|unahin ko|unahin natin"
    r"|unahin|uunahin|di ko pa (?:na-?start|nasisimulan|nasimulan|nagagawa|natatapos|natapos)"
    r"|hindi ko pa (?:na-?start|nasisimulan|nasimulan|nagagawa|natatapos|natapos)"
    r"|i haven'?t (?:started|finished|done)|i need to (?:finish|do|start)|i have to (?:finish|do|start)"
    r"|need ko(?:ng)? (?:tapusin|gawin|simulan)|kailangan ko(?:ng)? (?:tapusin|gawin|simulan)"
    r"|tapusin ko|gagawin ko|gawin ko|simulan ko|i'?ll do|i'?ll start with|let'?s do"
    r"|it'?s about|it is about|tungkol sa|about sa|about)\s+",
    caseSensitive: false,
  );

  /// Pantukoy sa unahan ("yung", "the", "my"…) — isang beses lang tinatanggal
  /// ("my email to my boss" → "email to my boss").
  static final _article = RegExp(r"^(?:yung|'yung|ung|iyong|ang|the|my|sa|a|an)\s+", caseSensitive: false);

  /// Pampalambot sa dulo ("muna", "na lang", "first", "I keep putting off"…).
  static final _tail = RegExp(
    r"\s+(?:muna|na lang|nalang|lang|first|po|siguro|please|pls|na|i keep putting off|i keep delaying"
    r"|today|ngayon|ngayong araw|na yan|yan|yun|ko|ko na|natin|now|right now|for now)$",
    caseSensitive: false,
  );

  /// Hindi item kahit maikli ("sige", "ewan", "lahat").
  static const _junk = {
    'sige', 'oo', 'ok', 'okay', 'yes', 'yeah', 'game', 'go', 'wala', 'none', 'ewan', 'idk',
    'hindi ko alam', 'di ko alam', "i don't know", 'i dont know', 'lahat', 'everything', 'kahit ano',
    'anything', 'basta', 'all', 'lahat sila', 'all of them', 'ikaw na', 'ikaw bahala', 'you choose',
    'hmm', 'ha', 'huh', 'wait', 'teka',
  };

  /// Sagot sa "Ano 'yung uunahin mo?" → item, o null (tanong, mahaba, walang laman).
  static String? answer(String text) {
    if (text.contains('?')) return null;
    var t = _clean(text);
    if (t.isEmpty || t.split(' ').length > 10) return null;
    for (var n = 0; n < 4; n++) {
      final next = t.replaceFirst(_lead, '');
      if (next == t) break;
      t = next;
    }
    t = t.replaceFirst(_article, '');
    for (var n = 0; n < 4; n++) {
      final next = t.replaceFirst(_tail, '');
      if (next == t) break;
      t = next;
    }
    t = t.trim();
    if (t.isEmpty || _junk.contains(t.toLowerCase())) return null;
    return _fit(t);
  }

  /// ≤ [maxChars] (putol sa salita). null kapag walang natira.
  static String? _fit(String s) {
    var t = s.trim();
    if (t.isEmpty) return null;
    if (t.length > maxChars) {
      final cut = t.substring(0, maxChars);
      final sp = cut.lastIndexOf(' ');
      t = (sp > 10 ? cut.substring(0, sp) : cut).trim();
    }
    return t.isEmpty ? null : t;
  }

  // ───────────────────────── H4b: tao (lonely) ─────────────────────────

  /// "si / kay / sina / kina / to / with" sa unahan ng pangalan.
  static final _personLead =
      RegExp(r"^(?:si|kay|sina|kina|to|with|call|text|message|i-?message|tawagan|kumustahin)\s+", caseSensitive: false);

  /// H4b: sagot sa "Sino'ng kukumustahin mo?" → ang tao lang ("si mama" →
  /// "mama", "kay Ana siguro" → "Ana"), dahil ang pamagat ay "Kumustahin si
  /// {item}". null = walang tao (tanong, "wala", mahaba).
  static String? person(String text) {
    final a = answer(text);
    if (a == null) return null;
    var t = a;
    for (var n = 0; n < 2; n++) {
      final next = t.replaceFirst(_personLead, '').trim();
      if (next == t) break;
      t = next;
    }
    if (t.isEmpty || _junk.contains(t.toLowerCase())) return null;
    return _fit(t);
  }

  /// "report" → "Report" (pamagat ng task / simula ng linyang `{item} muna`).
  static String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}