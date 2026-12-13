import 'package:zoe_remind/ai/hope/hope_action.dart';

/// Uri ng sagot sa alok ni Zoe.
enum OfferKind {
  /// "sige", "oo", "game", "g" → ang unang alok.
  yes,

  /// "wag na", "hindi na", "okay lang", "no thanks" → skip.
  no,

  /// "mamaya na", "saka na", "later" → skip din (hindi muna).
  later,

  /// "task na lang", "hatiin natin", "remind me" → ang action na iyon.
  action,
}

class OfferAnswer {
  const OfferAnswer(this.kind, [this.action]);

  static const yes = OfferAnswer(OfferKind.yes);
  static const no = OfferAnswer(OfferKind.no);
  static const later = OfferAnswer(OfferKind.later);

  final OfferKind kind;
  final HopeAction? action;

  /// no / later → action_skip.
  bool get skips => kind == OfferKind.no || kind == OfferKind.later;

  @override
  String toString() => action == null ? kind.name : '${kind.name}:${action!.tag}';
}

/// ZoeHope H3b — OfferReply: maikling type ng user habang may alok, pagpili
/// sa mga task, o "bago".
///
/// PURE. Buong maikling mensahe lang (≤ 8 salita) — ang mahabang kuwento ay
/// hindi sagot sa alok. Data ng bench: assets_src/hope/answers/h3.json (intents, picks).
///
/// Pagkakasunod: action (steps → break → rest → save_win → reminder → note →
/// task) → later → no → yes. Kaya "remind me later" ay reminder, "break it
/// down" ay steps (hindi break), "okay lang, go" ay yes pero "okay lang" ay no.
///
/// H4b: note ("note it", "pros and cons", "isusulat ko muna") — data sa
/// assets_src/hope/answers/h4.json. Ang "isulat / ilista / list" ay task pa rin
/// dito; ang HopeFlow ang nagpapalit sa note kapag walang task ang topic
/// ([TopicActions.fit]).
class OfferReply {
  OfferReply._();

  static const maxWords = 8;

  static final _punct = RegExp(r'[!?.,~…;:"“”()\[\]{}*_/\\|]+');
  static final _emoji = RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true);

  static String clean(String text) => text
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll(_emoji, ' ')
      .replaceAll(_punct, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // ── action (unahin ang mas tiyak) ──
  static final _steps = RegExp(
      r'\b(?:steps?|hatiin|hati-?hatiin|hakbang|break (?:it )?down|breakdown|split|i-?split|paliitin'
      r'|pira-?piraso|smaller|tiny)\b');
  static final _break = RegExp(
      r'\b(?:break|mag-?break|coffee|stretch|mag-?stretch|unat|mag-?unat|tumayo|sandali)\b');
  static final _rest = RegExp(
      r'\b(?:rest|mag-?rest|magpahinga|pahinga|sleep|matulog|mag-?sleep|bedtime|huminto|stop working'
      r'|mag-?stop|tulog)\b');
  static final _win = RegExp(r'\b(?:win|wins|panalo|itabi|keep it|keep mo)\b');
  static final _remind = RegExp(
      r'\b(?:remind|reminder|i-?remind|pa-?remind|paremind|paalala|ipaalala|paalalahanan|pakipaalala'
      r'|nudge|ping)\b');
  /// H4b: 📝 note (bago ang task: "save it as a note", "put it in my notes").
  static final _note = RegExp(
      r"\b(?:note|notes|i-?note|pros|cons|write|written|writing|i-?write|itala|draft|isusulat|sulat)\b");

  /// "ilista mo ang mabuti at hindi" — hindi ito "hindi" (tanggi).
  static final _prosCons = RegExp(r'\bmabuti at (?:hindi|di)(?: maganda| mabuti)?\b');

  static final _task = RegExp(
      r'\b(?:task|tasks|i-?task|gawain|listahan|list|to-?do|todo|save|i-?save|isulat|ilista|lista)\b');

  // ── no / later / yes ──
  static final _neg = RegExp(r"\b(?:no|nope|nah|hindi|wag|huwag|ayaw|ayoko|di|don'?t|dont|never|skip|pass)\b");

  /// May action + may "hindi" pero itinatama lang ("hindi, task na lang").
  static final _override = RegExp(r'\b(?:na lang|nalang|lang|instead|just|please)\b');

  static final _later = RegExp(
      r"\b(?:later|mamaya|bukas|tomorrow|saka|next time|not yet|not right now|in a bit|let me think"
      r"|pag-?iisipan|teka|susunod|some other time|hindi pa)\b");

  static final _softNo = RegExp(
      r"\b(?:okay lang|ok lang|ayos lang|i'?m okay|i'?m good|i'?m fine|it'?s fine|its fine|never ?mind"
      r"|not now|no need|not really|maybe not|kwento lang|just listen|just want to talk|chill lang"
      r"|no thanks|no thank you)\b");

  /// "okay lang, GO" → yes pa rin.
  static final _go = RegExp(r"\b(?:go|game|sige|tara|gawin|do it|let'?s|g)\b");

  static final _yes = RegExp(
      r"\b(?:oo|opo|sige|game|g|go|tara|yes|yeah|yep|yup|sure|ok|okay|okey|alright|gawin|pwede|ayos"
      r"|definitely|why not|sounds good|let'?s|do it|that would help|that helps|push|keri|goods|gusto ko"
      r"|please)\b");

  /// Ang action na binanggit (walang tingin sa oo / hindi).
  static HopeAction? actionIn(String cleaned) {
    if (_steps.hasMatch(cleaned)) return HopeAction.steps;
    if (_break.hasMatch(cleaned)) return HopeAction.takeBreak;
    if (_rest.hasMatch(cleaned)) return HopeAction.rest;
    if (_win.hasMatch(cleaned)) return HopeAction.saveWin;
    if (_remind.hasMatch(cleaned)) return HopeAction.reminder;
    if (_note.hasMatch(cleaned)) return HopeAction.note;
    if (_task.hasMatch(cleaned)) return HopeAction.task;
    return null;
  }

  /// Sagot sa alok, o null (hindi sagot — mahaba / ibang usapan).
  /// Tanong ("pwede ba?") → action lang ang binabasa, hindi oo / hindi.
  static OfferAnswer? of(String text) {
    final t = clean(text).replaceAll(_prosCons, 'pros cons');
    if (t.isEmpty || t.split(' ').length > maxWords) return null;
    final question = text.contains('?');
    final action = actionIn(t);
    final neg = _neg.hasMatch(t);
    if (action != null) {
      if (neg && !_override.hasMatch(t)) return OfferAnswer.no; // "ayaw ko ng task"
      return OfferAnswer(OfferKind.action, action);
    }
    if (question) return null;
    if (_later.hasMatch(t)) return OfferAnswer.later;
    if (neg) return OfferAnswer.no;
    if (_softNo.hasMatch(t) && !_go.hasMatch(t)) return OfferAnswer.no;
    if (_yes.hasMatch(t)) return OfferAnswer.yes;
    return null;
  }

  // ───────────────────────── Pagpili sa mga task ─────────────────────────

  static final _ordinal = RegExp(
      r"^(?:(?:yung|'yung|ung|ang|the|sa)\s+)?"
      r'(?:(?:number|no|#)\s*(1|2|3|one|two|three)'
      r'|(first|una|unang|1st|1|second|pangalawa|ikalawa|2nd|2|third|pangatlo|ikatlo|3rd|3|last|huli|huling))'
      r'(?:\s+(?:one|na lang|nalang|lang|muna|po|please|task|siguro|na))*$');

  /// "yung una" → 1, "second one" → 2, "number 3" → 3, "yung huli" → -1.
  /// null = hindi pagpili ayon sa ayos.
  static int? pick(String text) {
    final m = _ordinal.firstMatch(clean(text));
    if (m == null) return null;
    final w = m[1] ?? m[2]!;
    return switch (w) {
      '1' || 'one' || 'first' || 'una' || 'unang' || '1st' => 1,
      '2' || 'two' || 'second' || 'pangalawa' || 'ikalawa' || '2nd' => 2,
      '3' || 'three' || 'third' || 'pangatlo' || 'ikatlo' || '3rd' => 3,
      _ => -1, // last / huli / huling
    };
  }

  static final _new = RegExp(
      r'^(?:(?:yung|ang|a|an)\s+)?(?:bago|bagong task|bagong gawain|new|new one|new task|iba|ibang task'
      r'|ibang gawain|something else|add new|other|iba na lang)(?:\s+(?:na lang|nalang|lang|po|please))*$');

  /// "bago", "new one", "iba" → bagong item (hindi sa mga nakalista).
  static bool isNew(String text) => _new.hasMatch(clean(text));

  /// Ang pinili sa [titles] ayon sa ayos ([pick]) o sa pangalan (kasama sa
  /// mensahe ang pamagat, o kabaligtaran). null = wala / dalawa ang tumama.
  static String? pickFrom(String text, List<String> titles) {
    if (titles.isEmpty) return null;
    final n = pick(text);
    if (n != null) {
      if (n == -1) return titles.last;
      return n <= titles.length ? titles[n - 1] : null;
    }
    final t = clean(text);
    if (t.length < 3) return null;
    final hits = [
      for (final title in titles)
        if (t.contains(clean(title)) || clean(title).contains(t)) title,
    ];
    return hits.length == 1 ? hits.first : null;
  }
}