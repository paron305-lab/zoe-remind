import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/feeling_words.dart';
import 'package:zoe_remind/ai/hope/follow_up_rules.dart';
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/item_guess.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/ai/hope/offer_reply.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/controllers/context_replies.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/memory/memory_rules.dart';

/// Mga step ng HopeFlow. Ang [slot] ang dulo ng slot sa zoe_hope.db
/// (`overwhelmed.ack`, `overwhelmed.action_offer`…).
///
/// H3b: pagkatapos ng advice → [actionOffer] (alok) → [actionPick] /
/// [actionItem] / [actionFocus] / [actionTime] → [card] → [actionDone] o
/// [actionSkip]. Ang [actionTime] at [card] ay paghihintay lang (walang linya
/// sa DB).
///
/// H5d: mga kasunod (follow-ups) pagkatapos ng pinili o ng linya ng Mood
/// matrix: [more1] → [more2] → [more3], [whatIf], [didntHelp], [better],
/// [worse], [askOpinion], [thanks], [reopen]. Ang [mood] ay ang linya ng Mood
/// matrix mismo (section "mood", hindi slot ng topic).
enum HopeStep {
  ack,
  ask,
  listen,
  advice,
  lighten,
  actionOffer,
  actionPick,
  actionFocus,
  actionItem,
  actionDone,
  actionSkip,
  actionTime,
  card,
  more1,
  more2,
  more3,
  whatIf,
  didntHelp,
  better,
  worse,
  askOpinion,
  thanks,
  reopen,
  mood,
  close;

  /// listen / advice / lighten — ang pinili ng user.
  bool get isChoice => this == listen || this == advice || this == lighten;

  /// Naghihintay ng sagot sa action (alok, pili, item, focus, oras, card).
  bool get isActionWait =>
      this == actionOffer ||
      this == actionPick ||
      this == actionItem ||
      this == actionFocus ||
      this == actionTime ||
      this == card;

  /// H5d: linya ng kasunod (walang tanong ng pagpili maliban sa more3 / didntHelp).
  bool get isFollow =>
      this == more1 ||
      this == more2 ||
      this == more3 ||
      this == whatIf ||
      this == didntHelp ||
      this == better ||
      this == worse ||
      this == askOpinion ||
      this == thanks ||
      this == reopen;

  /// H5d: nakapagsalita na si Zoe at hinihintay ang SUSUNOD na sasabihin ng
  /// user → [FollowUpRules]. (Ang better / thanks ay tapos na.)
  bool get isTalk => isChoice || this == mood || (isFollow && this != better && this != thanks);

  /// H5d: anong klaseng linya ito para kay Qwen (remix) at sa Sandbox:
  /// 'listen' = walang payo, 'close' = walang bagong tanong.
  String get remixSlot => switch (this) {
        more1 || more2 || whatIf => 'listen',
        better || thanks => 'close',
        ack => 'ack', // chat-2: aliw lang, walang payo at walang tanong
        _ => slot,
      };

  /// Dulo ng slot sa zoe_hope.db.
  String get slot => switch (this) {
        actionOffer => 'action_offer',
        actionPick => 'action_pick',
        actionFocus => 'action_focus',
        actionItem => 'action_item',
        actionDone => 'action_done',
        actionSkip => 'action_skip',
        actionTime => 'action_time',
        more1 => 'more_1',
        more2 => 'more_2',
        more3 => 'more_3',
        whatIf => 'what_if',
        didntHelp => 'didnt_help',
        askOpinion => 'ask_opinion',
        _ => name,
      };

  static HopeStep of(StressHelp help) => switch (help) {
        StressHelp.listen => listen,
        StressHelp.advice => advice,
        StressHelp.lighten => lighten,
      };
}

/// H5d: ang huling pinag-usapan — para sa "yung kanina, ganun pa rin" o parehong
/// topic sa loob ng [HopeFlow.reopenFor]. Topic + pinili lang, walang mensahe ng
/// user. Sine-save ng [HopeChat] sa settings (`hope_last`) kapag ON ang
/// long-term memory; binubura ng "Burahin lahat".
class HopeLast {
  const HopeLast({required this.topic, required this.at, this.choice});

  final String topic;
  final StressHelp? choice;
  final DateTime at;

  String encode() => '$topic|${choice?.value ?? ''}|${at.toIso8601String()}';

  /// Sira / hindi kilalang topic → null.
  static HopeLast? parse(String? raw) {
    final p = (raw ?? '').split('|');
    if (p.length != 3) return null;
    final at = DateTime.tryParse(p[2]);
    if (at == null || !(TopicRules.topics.contains(p[0]) || p[0] == HopeFlow.anyTopic)) return null;
    return HopeLast(topic: p[0], choice: StressHelp.fromValue(p[1]), at: at);
  }

  @override
  String toString() => 'HopeLast(${encode()})';
}

/// Isang usapan ng ZoeHope (RAM lang, hindi sine-save).
///
/// [topic] == null → hinihintay pa ang sagot sa "Tungkol ba 'to sa [X] o sa [Y]?"
/// ([candidates]).
class HopeSession {
  const HopeSession({
    required this.topic,
    required this.step,
    required this.lang,
    required this.startedAt,
    required this.lastAt,
    this.choice,
    this.style,
    this.tone = ToneResult.neutral,
    this.source = '',
    this.candidates = const [],
    this.offered = false,
    this.actions = const [],
    this.allowed = const {},
    this.action,
    this.item,
    this.picks = const [],
    this.texts = const [],
    this.depth = 0,
    this.tried = const {},
    this.situation,
    this.hint,
    this.avoid,
  });

  /// Ang topic; [HopeFlow.anyTopic] = walang topic (galing sa Mood matrix).
  final String? topic;
  final HopeStep step;

  /// Pinili sa ask (o ang naka-save na stressHelp).
  final StressHelp? choice;
  final ZoeLanguage lang;
  final TalkStyle? style;
  final DateTime startedAt;

  /// Huling galaw sa usapang ito (para sa 10 min na idle).
  final DateTime lastAt;

  /// Tono ng unang mensahe — ginagamit kapag neutral ang mga kasunod
  /// ("kwento na lang", chip).
  final ToneResult tone;

  /// Ang unang mensahe (para sa "Iba pa" → lumang script).
  final String source;
  final List<String> candidates;

  /// H3b: nakapag-alok na sa usapang ito (isang alok lang bawat usapan).
  final bool offered;

  /// H3b: ang mga inalok (galing sa tag ng linya ng action_offer), ayon sa ayos.
  final List<HopeAction> actions;

  /// H3b: mga pwedeng piliin (topic + long-term memory para sa save_win).
  final Set<HopeAction> allowed;

  /// H3b: ang napiling action.
  final HopeAction? action;

  /// H3b: ang item ("report"), ang hula para sa [➕], o ang pamagat ng paalala
  /// habang [HopeStep.actionTime].
  final String? item;

  /// H3b: mga bukas na task na pinagpipilian ([HopeStep.actionPick]).
  final List<String> picks;

  /// H3b: mga mensahe ng user sa usapang ito, pinakabago muna (≤ 5) — para sa
  /// ItemGuess.
  final List<String> texts;

  /// H5d: ilang beses nang nagkuwento pa ang user (more_1 → more_2 → more_3).
  final int depth;

  /// H5d: mga nasubukan na sa usapang ito (para sa "hindi nakatulong" → iba naman).
  final Set<StressHelp> tried;

  /// H5d: slot ng sitwasyon ng Mood matrix ('crying'…) kapag doon nagsimula.
  final String? situation;

  /// H5e: ang nakatulong dati sa topic na ito — itinatanong ni Zoe kung ganoon
  /// ulit ("Last time, nakatulong yata…"). null = karaniwang tanong.
  final StressHelp? hint;

  /// H5e: tinanggihan ang [hint] ("iba naman") → nasa dulo ng chips.
  final StressHelp? avoid;

  bool get askingTopic => topic == null;

  bool expired(DateTime now) => now.difference(lastAt) >= HopeFlow.idle;

  static const _keep = Object();

  HopeSession copyWith({
    String? topic,
    HopeStep? step,
    StressHelp? choice,
    ZoeLanguage? lang,
    DateTime? lastAt,
    bool? offered,
    List<HopeAction>? actions,
    Set<HopeAction>? allowed,
    Object? action = _keep,
    Object? item = _keep,
    List<String>? picks,
    List<String>? texts,
    int? depth,
    Set<StressHelp>? tried,
    Object? hint = _keep,
    StressHelp? avoid,
  }) =>
      HopeSession(
        topic: topic ?? this.topic,
        step: step ?? this.step,
        choice: choice ?? this.choice,
        lang: lang ?? this.lang,
        style: style,
        startedAt: startedAt,
        lastAt: lastAt ?? this.lastAt,
        tone: tone,
        source: source,
        candidates: candidates,
        offered: offered ?? this.offered,
        actions: actions ?? this.actions,
        allowed: allowed ?? this.allowed,
        action: identical(action, _keep) ? this.action : action as HopeAction?,
        item: identical(item, _keep) ? this.item : item as String?,
        picks: picks ?? this.picks,
        texts: texts ?? this.texts,
        depth: depth ?? this.depth,
        tried: tried ?? this.tried,
        situation: situation,
        hint: identical(hint, _keep) ? this.hint : hint as StressHelp?,
        avoid: avoid ?? this.avoid,
      );

  @override
  String toString() => 'HopeSession(${topic ?? '?${candidates.join('/')}'} · ${step.name}'
      '${choice == null ? '' : ' · ${choice!.value}'}${depth == 0 ? '' : ' · lalim $depth'}'
      '${action == null ? '' : ' · ${action!.tag}'}${item == null ? '' : ' · "$item"'} · ${lang.name})';
}

/// Ano ang gagawin sa mensahe / chip.
enum HopeMove {
  /// Hindi para sa HopeFlow → dating daan ng chat (card, sagot, script…).
  pass,

  /// Bagong usapan: ack + ask (o ack + listen/advice/lighten kapag alam na ang stressHelp).
  start,

  /// Hindi sigurado ang topic → "Tungkol ba 'to sa [X] o sa [Y]?"
  askTopic,

  /// Sagot sa ask → listen / advice / lighten.
  choose,

  /// Tapos na → close line, wala nang session.
  close,

  /// "Iba pa" → lumang feeling script para sa [HopeTurn.source].
  other,

  /// H3b: may napiling action (o item / task / oras) → ActionBridge ([HopeTurn.act]).
  act,

  /// H3b: "wag na" sa alok / tanong ng action → action_skip, tapos ang usapan.
  skip,

  /// H5d: kasunod (more / what_if / didnt_help / worse / ask_opinion / reopen) —
  /// tuloy pa ang usapan. (better / thanks → [close].)
  follow,

  /// H5d: linya ng Mood matrix ([HopeChat.onMood]).
  mood,
}

/// Desisyon ng [HopeFlow] para sa isang mensahe / chip.
class HopeTurn {
  const HopeTurn(this.move, {this.steps = const [], this.session, this.source, this.act, this.picked});

  static const pass = HopeTurn(HopeMove.pass);

  final HopeMove move;

  /// Mga sasabihin, ayon sa pagkakasunod (hal. [ack, ask], [listen], [close]).
  final List<HopeStep> steps;

  /// Ang usapan na pinagmulan ng mga step (topic, tono, pinili…). Sa [HopeMove.close]
  /// ito ang session bago natapos.
  final HopeSession? session;

  /// [HopeMove.other]: ang orihinal na mensahe.
  final String? source;

  /// [HopeMove.act]: ano ang gagawin ng ActionBridge.
  final HopeAct? act;

  /// H5e: ang tulong na PINILI sa galaw na ito (chip, salita, "oo" sa hint, o
  /// ang naka-save na stress help). null = walang pinili — pati ang basta
  /// pagkukuwento sa tanong. Binibilang ng HopeLearner.
  final StressHelp? picked;

  bool get passes => move == HopeMove.pass;

  @override
  String toString() => 'HopeTurn(${move.name}${steps.isEmpty ? '' : ' ${steps.map((s) => s.name).join('+')}'}'
      '${act == null ? '' : ' · $act'}${session == null ? '' : ' · $session'})';
}

/// ZoeHope H2c + H3b — HopeFlow: PURE na state machine (walang database,
/// walang Qwen, walang widgets). Ang [HopeChat] ang gumagawa ng mga bubble.
///
///   ack → ask → (listen | advice | lighten) → close
///   H3b: advice → action_offer → [item?] → card → done | skip
///
///  • ask = [🎧 Kwento] [💡 Plano] [😄 Pampagaan]; may naka-save na stressHelp →
///    laktaw ang ask (ack + iyon agad).
///  • Type sa ask → [CompanionFacts.helpChoice] (+ mga salita ng chip:
///    kwento / plano / pampagaan); walang tumama → listen. "wag na" / "salamat" → close.
///  • H5d — pagkatapos ng listen / advice / lighten (at ng linya ng Mood matrix):
///    ang susunod na mensahe ay binabasa ng [FollowUpRules]:
///      nagkukuwento pa (o hindi sigurado) → more_1 → more_2 → more_3 + chips → close
///      "paano kung…" → what_if · "ganun pa rin" → didnt_help + ibang pagpipilian
///      "okay na ako" → better (tapos) · "lalo akong nalungkot" → worse
///      "ano sa tingin mo?" → advice muna kung wala pa, saka ask_opinion
///      "salamat" → thanks (tapos) · "wag na" → close
///    Malinaw na kasunod ("ano'ng gagawin ko?") ay sagot kahit sa listahan ito
///    ituturo ng router; may araw ("ano gagawin ko bukas?") → listahan pa rin.
///    Ibang sigurado na topic → bagong usapan; tanong na walang kinalaman →
///    tapos ang usapan, dating daan ang sasagot.
///  • H5d — reopen: wala nang usapan pero ≤ 6 oras ([reopenFor]) at sinabi ng
///    user na "yung kanina…", o parehong topic ulit pagkalipas ng 10 min →
///    "Kumusta na 'yung kanina?" (walang bagong ack / ask).
///  • H3b: pagkatapos ng **advice** lang → alok (isang beses bawat usapan; ✖ /
///    "wag na" → wala nang alok hanggang 10 min). Sagot sa alok ([OfferReply]):
///    "sige" → unang alok · "wag na" / "mamaya na" → skip · "task na lang" /
///    "hatiin natin" → iyon · utos → card (pause) · bagong topic → bagong usapan.
///    Ang [HopeChat] + [ActionBridge] ang nagpapasya ng susunod (item, pili,
///    oras, card) at nagtatala nito dito ([wait]).
///  • Hindi sigurado ang topic + may kandidato → "Tungkol ba 'to sa [X] o sa [Y]?"
///    [X] [Y] [Iba pa]. Iba pa / walang kandidato → lumang feeling script.
///    Hindi magtatanong kapag e5 lang ang pahiwatig at walang nararamdaman.
///  • Masayang mensahe → comeback / small_win lang (ang iba ay para sa mabigat).
///  • H4b small_win (positive flow, walang advice / lighten):
///      ack + ask [🎉 Kwento mo!] [🏆 Itabi natin] [✖] (laging ask, kahit may
///      naka-save na stressHelp) → Kwento → listen → more_1 → more_2 (H5d) →
///      alok ng 🏆 save_win → close. Itabi → tanong ng panalo → win card.
///      Type sa ask: "itabi / save" → save_win · "kwento / sige" (maikli) → listen ·
///      kuwento na mismo → alok agad. Long-term memory OFF → ack + listen →
///      close (walang 🏆). Malungkot na tono → hindi small_win (lumang script).
///  • H4b lonely: ang reminder ("Kumustahin si {item}") ay laging nagtatanong
///    kung sino — walang hula mula sa kuwento.
///  • H4b note (decision / boss_coworker): "isulat / ilista" → note kapag walang
///    task ang topic ([TopicActions.fit]).
///  • Gate: route `feeling` / `unknown` lang (bago ang Qwen label); hindi kapag
///    tungkol sa ibang tao ("my mom is tired from work").
///  • Utos sa gitna (reminder, task, search…) → [HopeMove.pass], naka-pause ang
///    usapan (hindi nagbabago ang step). 10 min na walang galaw → tapos.
///  • H5e — natututo ([LearnView] mula sa HopeLearner): may nakatulong na dati
///    sa topic na ito → ang ask ay "Last time, nakatulong yata…" ([HopeSession.hint]):
///    "oo" / "ganun ulit" → iyon · "iba naman" / "hindi" → karaniwang tanong, nasa
///    dulo ang chip na iyon · "wag na" → close. Ang KUSANG natandaan na stress
///    help ay laktaw-tanong sa mabibigat na topic lang.
///  • Crisis / HarmGuard → [reset] (ginagawa ng brain / controller).
class HopeFlow {
  HopeFlow({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Walang galaw nang ganito katagal → tapos.
  static const idle = Duration(minutes: 10);

  /// H5d: hanggang kailan pwedeng balikan ang huling usapan.
  static const reopenFor = Duration(hours: 6);

  /// H5d: "walang topic" — slot na `any.<step>` sa zoe_hope.db (pagkatapos ng
  /// linya ng Mood matrix). HINDI kasama sa TopicRules.topics.
  static const anyTopic = 'any';

  /// H5d: ilang beses makikinig bago magtanong ng susunod (more_3).
  static const maxMore = 3;

  /// Saan pwedeng magsimula ang usapan.
  static const startRoutes = {ZoeRoute.feeling, ZoeRoute.unknown};

  /// Saan nagpapatuloy ang usapan (iba pa = utos → pause).
  static const continueRoutes = {ZoeRoute.feeling, ZoeRoute.unknown, ZoeRoute.thanks};

  /// H3b: malinaw na utos habang naghihintay ng item / pili / oras → pause.
  /// (Ang askKind — "mag-review ng notes" — ay pwedeng item pa rin.)
  static const commandRoutes = {
    ZoeRoute.reminder,
    ZoeRoute.task,
    ZoeRoute.note,
    ZoeRoute.search,
    ZoeRoute.today,
    ZoeRoute.done,
    ZoeRoute.missed,
    ZoeRoute.stopAlarm,
    ZoeRoute.plan,
  };

  /// H3b: sa tanong ng panalo — utos pa rin ang mga ito, pero ang `done`
  /// ("natapos ko kahapon yung report") ay sagot (panalo).
  static const winCommandRoutes = {
    ZoeRoute.reminder,
    ZoeRoute.task,
    ZoeRoute.note,
    ZoeRoute.search,
    ZoeRoute.today,
    ZoeRoute.missed,
    ZoeRoute.stopAlarm,
    ZoeRoute.plan,
  };

  HopeSession? _session;

  /// H3b: kailan huling tumanggi sa alok (✖, "wag na", Cancel ng card) —
  /// walang bagong alok hanggang lumipas ang [idle].
  DateTime? _declinedAt;

  /// Ngayon (para sa ActionBridge sa [HopeChat]).
  DateTime get now => _clock();

  /// Ang kasalukuyang usapan (null kapag wala o lampas na sa [idle]).
  HopeSession? get session {
    final s = _session;
    if (s != null && s.expired(_clock())) _session = null;
    return _session;
  }

  bool get active => session != null;

  void reset() {
    _session = null;
    _declinedAt = null;
  }

  // ───────────────────────── Gate ─────────────────────────

  /// Pwede bang magsimula ng usapan sa mensaheng ito?
  static bool canStart(String text, ChatRoute route) =>
      startRoutes.contains(route.route) && !aboutOther(text);

  /// Tungkol sa ibang tao lang ("my mom is tired from work", "pagod si mama
  /// galing trabaho") — walang "ako / I / ko" pagkatanggal ng ibang tao.
  static bool aboutOther(String text) => TopicRules.aboutOther(TopicRules.normalize(text));

  /// Kailangan bang patakbuhin ang TopicDetector para dito? (Para hindi
  /// tumatakbo ang FTS / e5 sa bawat mensahe.)
  bool needsTopic(String text, ChatRoute route) {
    final s = session;
    if (s == null) return canStart(text, route);
    // H3b: sagot sa alok / tanong ng action → hindi na kailangan.
    if (s.step.isActionWait) return canStart(text, route) && !_answersAction(s, text);
    if (!continueRoutes.contains(route.route)) return false; // utos → pause
    // H5d: malinaw na kasunod ("okay na ako", "paano kung…") → hindi na kailangan.
    if (s.step.isTalk && followOf(text, route) != null) return false;
    // Sagot sa "Tungkol ba 'to sa…?" → hindi na kailangan; hindi sagot → bagong mensahe.
    if (s.askingTopic) return topicAnswer(text, s.candidates) == null && canStart(text, route);
    if (s.step == HopeStep.ask) return false; // sagot sa ask
    return s.step.isTalk && canStart(text, route); // baka bagong topic
  }

  /// Mukhang sagot ba ang [text] sa hinihintay na action?
  bool _answersAction(HopeSession s, String text) => switch (s.step) {
        HopeStep.actionOffer => offerAnswer(text) != null || FollowUpRules.of(text) != null,
        HopeStep.actionPick => OfferReply.pickFrom(text, s.picks) != null ||
            OfferReply.isNew(text) ||
            ItemGuess.answer(text) != null,
        HopeStep.actionItem => ContextReplies.isCancel(text) ||
            (s.action == HopeAction.saveWin ? winText(text) != null : ItemGuess.answer(text) != null),
        HopeStep.actionFocus => OfferReply.of(text) != null,
        HopeStep.actionTime => ActionBridge.typedTime(text, _clock()) != null,
        _ => false,
      };

  // ───────────────────────── H5d: kasunod ─────────────────────────

  /// Mga malinaw na utos: hindi kailanman binabasang kasunod.
  static const _hardRoutes = {
    ZoeRoute.reminder,
    ZoeRoute.task,
    ZoeRoute.note,
    ZoeRoute.stopAlarm,
    ZoeRoute.plan,
  };

  /// Uri ng kasunod ayon sa salita AT sa route, o null (hindi sigurado). Ang
  /// "ano'ng gagawin ko?" ay napupunta sa listahan ngayong araw at ang "ayoko
  /// ng ideyang 'yan" sa gusto / ayaw — habang may usapan, kasunod ang mga ito.
  static HopeFollow? followOf(String text, ChatRoute route) {
    if (_hardRoutes.contains(route.route)) return null;
    if (route.route == ZoeRoute.memory && !route.learned) return null;
    final f = FollowUpRules.of(text);
    if (f == null) return route.route == ZoeRoute.thanks ? HopeFollow.thanks : null;
    if (f == HopeFollow.more && !_goesOn(text, route)) return null;
    return f;
  }

  static final _listWords = RegExp(
      r"\b(?:reminders?|alarms?|tasks?|to-?dos?|gawain|paalala|sched\w*|iskedyul|agenda|calendar|kalendaryo|listahan|list"
      r"|plano|plans?|show|ipakita|pakita|check|tingnan)\b");

  /// H5d: nagkukuwento ang user kahit listahan ang nahulaan ng router ("my dog
  /// died yesterday" → natapos kahapon; "nakalimutan ko kasi yung deadline" →
  /// na-miss). Habang may usapan lang ito ginagamit. Tanong, maikli, o may
  /// salitang listahan → listahan pa rin.
  static bool tellsStory(String text, ChatRoute route) {
    const lists = {ZoeRoute.today, ZoeRoute.done, ZoeRoute.missed};
    if (!lists.contains(route.route)) return false;
    final t = ChatRouter.clean(text);
    return t.split(' ').length >= 4 && !IntentRules.isQuestion(t) && !_listWords.hasMatch(t);
  }

  /// Tuloy ba ang usapan sa route na ito?
  static bool _goesOn(String text, ChatRoute route) =>
      continueRoutes.contains(route.route) || tellsStory(text, route);

  /// "wala" / "hindi" pagkatapos ng tanong ni Zoe ("May ka-share ka ba sa
  /// load?") ay sagot, hindi "tama na".
  static bool isPlainNo(String text) => _plainNo.hasMatch(ContextReplies.clean(text));

  static final _plainNo = RegExp(r"^(?:wala|wala naman|wala pa|hindi|hindi naman|di naman|no|nope|nah|not really)$");

  // ───────────────────────── Mensahe ─────────────────────────

  /// Mensahe ng user. [topic] = resulta ng TopicDetector (kapag [needsTopic]).
  ///
  /// [memoryOn] = ON ba ang long-term memory (H4b small_win: OFF → walang 🏆).
  /// [last] (H5d) = ang huling usapan, para sa reopen (null = wala / lampas na).
  /// [learn] (H5e) = ano ang nakakatulong dati.
  HopeTurn onMessage(
    String text,
    ChatRoute route, {
    TopicResult? topic,
    CompanionProfile profile = CompanionProfile.empty,
    ZoeLanguage lang = ZoeLanguage.both,
    bool memoryOn = true,
    HopeLast? last,
    LearnView learn = LearnView.none,
  }) {
    final now = _clock();
    topic = trust(text, topic); // chat-1: e5 lang → hindi sapat
    var s = session;
    // H5d: itinanong ang topic pero hindi sinagot ("pinagalitan kasi ako").
    HopeSession? asked;

    if (s == null && last != null) {
      final r = _tryReopen(text, route, topic, last, profile, lang, now);
      if (r != null) return r;
    }

    if (s != null) {
      // Itala ang mensahe (para sa ItemGuess) — hindi binabago ang lastAt.
      s = s.copyWith(texts: _push(s.texts, text));
      _session = s;

      if (s.step.isActionWait) {
        // H3b: sagot sa alok / tanong ng action. null = tapos na ang usapan →
        // ituring na bagong mensahe (tingnan sa baba).
        final r = _onActionWait(s, text, route, topic, lang, now, memoryOn);
        if (r != null) return r;
      } else if (s.step.isTalk) {
        // H5d: kasunod ng pinili / ng linya ng Mood matrix. null = bagong topic.
        final r = _onTalk(s, text, route, topic, lang, now, memoryOn);
        if (r != null) return r;
      } else {
        // H5d: sa ask, "ano'ng gagawin ko?" ay sagot kahit route ng listahan.
        final kind = s.askingTopic || typedChoice(text) != null ? null : followOf(text, route);
        // Utos sa gitna ng usapan → dating daan; naka-pause (walang binabago).
        if (kind == null && !_goesOn(text, route)) return HopeTurn.pass;

        if (s.askingTopic) {
          final ans = topicAnswer(text, s.candidates);
          if (ans == otherValue) {
            _session = null;
            return HopeTurn(HopeMove.other, source: s.source, session: s);
          }
          if (ans != null) {
            return _start(ans, s.source, s.tone, profile, lang, now, memoryOn: memoryOn, learn: learn);
          }
          asked = s;
          _session = null; // hindi sagot → bagong mensahe (tingnan sa baba)
        } else if (s.step == HopeStep.ask) {
          final hinted = _hintAnswer(s, text, lang, now); // H5e
          if (hinted != null) return hinted;
          if (ContextReplies.isCancel(text)) return _close(s, lang);
          if (s.topic == winTopic) {
            if (kind == HopeFollow.thanks) return _end(s, HopeStep.thanks, lang);
            return _winAsk(s, text, lang, now, memoryOn);
          }
          // H5d: hindi pumili pero malinaw ang sinabi. (didnt_help → wala pang
          // nasusubukan → makikinig.)
          if (kind != null && kind != HopeFollow.more && kind != HopeFollow.didntHelp) {
            return _follow(s.copyWith(choice: StressHelp.listen), kind, lang, now, memoryOn);
          }
          // Nagkuwento na lang → makinig, pero hindi ito pagpili (H5e).
          final typed = typedChoice(text);
          return _choose(s, typed ?? StressHelp.listen, lang, now, picked: typed != null);
        } else {
          _session = null; // ack / close na naiwan (hindi dapat) → simula ulit
        }
      }
    }

    // ── Bagong usapan ──
    if (asked != null && tellsStory(text, route)) return _listenTo(asked, text, profile, lang, now, memoryOn);
    if (!canStart(text, route)) return HopeTurn.pass;
    final t = topic;
    if (t == null) return HopeTurn.pass;
    final tone = EmotionFusion.toneOf(text);
    // Masaya ("yay tapos na lahat ng gagawin ko!") → comeback / small_win lang ang
    // masayang topic; ang iba (overwhelmed, pagod…) ay mali ang linya → lumang script.
    if (tone.tone == UserTone.happy && !TopicRules.happyTopics.contains(t.topic)) return HopeTurn.pass;
    // H4b: "nakapasa ako pero malungkot pa rin" → hindi pang-celebrate → lumang script.
    if (t.topic == winTopic && tone.tone.isDown) return HopeTurn.pass;
    if (t.sure) return _start(t.topic!, text, tone, profile, lang, now, memoryOn: memoryOn, learn: learn);
    if (asked != null && tone.tone != UserTone.happy && !offTopicQuestion(text, t)) {
      // H5d: nagkukuwento na imbes na pumili → makinig, huwag nang itanong ulit.
      return _listenTo(asked, text, profile, lang, now, memoryOn);
    }
    if (t.candidates.isEmpty) return HopeTurn.pass; // walang kandidato → lumang script
    // Tanong na walang nararamdaman ("kailan deadline ng BIR?") → hindi usapan.
    if (tone.tone == UserTone.neutral && IntentRules.isQuestion(ChatRouter.clean(text))) {
      return HopeTurn.pass;
    }
    // e5 lang ang may pahiwatig, walang keyword / FTS, walang nararamdaman
    // ("nanood ako ng sine kanina") → mahina → hindi magtatanong.
    if (!hasHint(text, t, tone)) return HopeTurn.pass;
    final ask = HopeSession(
      topic: null,
      step: HopeStep.ask,
      lang: lang,
      style: profile.style,
      startedAt: now,
      lastAt: now,
      tone: tone,
      source: text,
      candidates: List.unmodifiable(t.candidates.take(2)),
      texts: [text],
    );
    _session = ask;
    return HopeTurn(HopeMove.askTopic, session: ask);
  }

  /// H3b — habang naghihintay ng sagot sa alok / item / pili / focus / oras / card.
  /// Ibinabalik: ang galaw; [HopeTurn.pass] (utos → naka-pause); o null
  /// (tapos ang usapan → ituring na bagong mensahe).
  HopeTurn? _onActionWait(HopeSession s, String text, ChatRoute route, TopicResult? topic, ZoeLanguage lang,
      DateTime now, bool memoryOn) {
    switch (s.step) {
      case HopeStep.actionOffer:
        // H5d: "hindi nakatulong", "okay na ako", "paano kung…" → tungkol sa payo,
        // hindi sagot na "hindi" / "okay" sa alok.
        final kind = followOf(text, route);
        if (kind != null && kind != HopeFollow.more && kind != HopeFollow.thanks && !_offerYes.hasMatch(text.trim())) {
          _declinedAt = now;
          return _follow(s, kind, lang, now, memoryOn);
        }
        final ans = offerAnswer(text);
        if (ans != null) {
          if (ans.skips) return _skip(s, lang);
          final picked = ans.kind == OfferKind.yes ? (s.actions.isEmpty ? null : s.actions.first) : ans.action;
          // H4b: "isulat / ilista" = task o note, depende sa topic.
          final a = picked == null ? null : TopicActions.fit(picked, s.allowed);
          if (a != null && s.allowed.contains(a)) return _act(s, HopeAct(a, item: guessFor(a, s)), now);
          // action na hindi pwede dito → hindi sagot (tuloy sa baba).
        }
        if (kind == HopeFollow.thanks) {
          _declinedAt = now;
          return _end(s, HopeStep.thanks, lang);
        }
        if (!_goesOn(text, route)) return HopeTurn.pass; // utos → pause
        if (ContextReplies.isCancel(text)) return _skip(s, lang);
        final t = topic;
        if (t != null && offTopicQuestion(text, t)) {
          _declinedAt = now;
          _session = null;
          return HopeTurn.pass;
        }
        if (t != null && t.sure && t.topic != s.topic && canStart(text, route)) {
          _declinedAt = now;
          _session = null;
          return null; // bagong topic → bagong usapan (walang alok)
        }
        // Nagkuwento pa (hindi sumagot sa alok) → makinig (H5d); hindi na mag-aalok.
        _declinedAt = now;
        return _follow(s, HopeFollow.more, lang, now, memoryOn);

      case HopeStep.actionPick:
        if (ContextReplies.isCancel(text)) return _skip(s, lang);
        final picked = OfferReply.pickFrom(text, s.picks);
        if (picked != null) {
          return _act(s, HopeAct(HopeAction.task, stage: ActStage.picked, item: picked), now);
        }
        if (OfferReply.isNew(text)) {
          return _act(s, HopeAct(HopeAction.task, stage: ActStage.item, item: s.item), now);
        }
        final ans = OfferReply.of(text);
        if (ans != null && ans.skips) return _skip(s, lang);
        if (ans != null && ans.kind == OfferKind.yes && s.picks.length == 1) {
          return _act(s, HopeAct(HopeAction.task, stage: ActStage.picked, item: s.picks.first), now);
        }
        if (commandRoutes.contains(route.route)) return HopeTurn.pass;
        final item = ItemGuess.answer(text);
        if (item != null) return _act(s, HopeAct(HopeAction.task, stage: ActStage.item, item: item), now);
        _session = null;
        return null;

      case HopeStep.actionItem:
        final a = s.action;
        if (a == null) {
          _session = null;
          return null;
        }
        if (ContextReplies.isCancel(text)) return _skip(s, lang);
        // Panalo: kadalasang "natapos ko kahapon yung report" — route `done` iyon
        // (parang "ano natapos ko kahapon"), pero sagot ito sa tanong ni Zoe.
        final win = a == HopeAction.saveWin;
        final item = win ? winText(text) : ItemGuess.answer(text);
        final command = (win ? winCommandRoutes : commandRoutes).contains(route.route);
        if (item != null && !command) return _act(s, HopeAct(a, stage: ActStage.item, item: item), now);
        if (commandRoutes.contains(route.route)) return HopeTurn.pass;
        if (OfferReply.of(text)?.skips ?? false) return _skip(s, lang); // "hindi ko alam"
        _session = null;
        return null;

      case HopeStep.actionFocus:
        final ans = OfferReply.of(text);
        if (ans != null &&
            (ans.kind == OfferKind.yes || (ans.kind == OfferKind.action && ans.action == HopeAction.reminder))) {
          return _act(s, HopeAct(HopeAction.task, stage: ActStage.focusRemind, item: s.item), now);
        }
        if ((ans?.skips ?? false) || ContextReplies.isCancel(text)) return _skip(s, lang);
        _session = null; // walang sinagot sa [⏰ 10 min] → tapos na ang usapan
        return null;

      case HopeStep.actionTime:
        final a = s.action;
        if (a == null) {
          _session = null;
          return null;
        }
        if (ContextReplies.isCancel(text)) return _skip(s, lang);
        final spec = ActionBridge.typedTime(text, now);
        // Oras lang ("9pm", "bukas 9am", "in 15 mins") → sagot, kahit ano ang route.
        // Mahabang utos na may oras ("remind me 8pm mag-review") → sariling card.
        final short = text.trim().split(RegExp(r'\s+')).length <= 3;
        if (spec != null && (short || !commandRoutes.contains(route.route))) {
          return _act(s, HopeAct(a, stage: ActStage.time, item: s.item, time: spec), now);
        }
        if (commandRoutes.contains(route.route)) return HopeTurn.pass;
        if (OfferReply.of(text)?.skips ?? false) return _skip(s, lang);
        _session = null;
        return null;

      case HopeStep.card:
        // Ang "oo" / "wag na" sa card ay sa controller (Accept / Cancel).
        if (!continueRoutes.contains(route.route)) return HopeTurn.pass;
        _session = null; // ibang usapan na; ang card ay may sariling tag (done / skip)
        return null;

      default:
        _session = null;
        return null;
    }
  }

  /// "yes that helps" ay oo sa alok, hindi "gumaan na ako".
  static final _offerYes = RegExp(r"^(?:yes|yeah|yep|sure|oo|opo|sige|g|game|go)\b", caseSensitive: false);

  /// H5d — pagkatapos ng listen / advice / lighten, ng isang kasunod, o ng linya
  /// ng Mood matrix. null = ibang sigurado na topic → bagong usapan.
  HopeTurn? _onTalk(HopeSession s, String text, ChatRoute route, TopicResult? topic, ZoeLanguage lang,
      DateTime now, bool memoryOn) {
    final kind = followOf(text, route);
    if (kind == null && !_goesOn(text, route)) return HopeTurn.pass; // utos → pause
    if (kind != null) return _follow(s, kind, lang, now, memoryOn);

    if (ContextReplies.isCancel(text) &&
        (s.step.isChoice || !isPlainNo(text))) {
      return _close(s, lang);
    }
    // "plano na lang", "patawanin mo ako" (maikli) → palit ng tulong.
    if (s.topic != winTopic && ContextReplies.clean(text).split(' ').length <= 4) {
      final pick = typedChoice(text);
      if (pick != null && (pick != s.choice || s.step.isFollow)) return _choose(s, pick, lang, now);
    }
    // "sige" sa "Tuloy mo pa, o hanap na tayo ng makakatulong?" → tulong na.
    if (s.step == HopeStep.more3 && ContextReplies.isYes(text) && !s.tried.contains(StressHelp.advice)) {
      return _choose(s, StressHelp.advice, lang, now);
    }
    final t = topic;
    // Ibang tanong na walang kinalaman ("ano capital ng france?") → tapos ang
    // usapan, dating daan ang sasagot (hindi close line).
    if (t != null && offTopicQuestion(text, t)) {
      _session = null;
      return HopeTurn.pass;
    }
    if (t != null && t.sure && t.topic != s.topic && canStart(text, route)) {
      _session = null;
      return null;
    }
    return _follow(s, HopeFollow.more, lang, now, memoryOn);
  }

  /// H5e — sagot sa "Last time, nakatulong yata… Ganun ulit, o iba naman?".
  /// null = hindi iyon (pumili ng iba, nagkuwento, "wag na" → dating daan).
  HopeTurn? _hintAnswer(HopeSession s, String text, ZoeLanguage lang, DateTime now) {
    final hint = s.hint;
    if (hint == null || typedChoice(text) != null) return null;
    final t = ContextReplies.clean(text);
    // Mahaba, o "ganun pa rin ako" → kuwento na, hindi sagot.
    if (t.split(' ').length > 5 || _stillSo.hasMatch(t)) return null;
    if (_hintOther.hasMatch(t) || isPlainNo(text)) {
      // "iba naman" → karaniwang tanong, nasa dulo ang dating nakatulong.
      return _stay(s.copyWith(hint: null, avoid: hint), HopeStep.ask, lang, now);
    }
    if (ContextReplies.isYes(text) || _hintAgain.hasMatch(t)) return _choose(s, hint, lang, now);
    return null;
  }

  static final _hintOther = RegExp(
      r"\b(?:iba|ibang|something else|something different|other|another|different|switch it up|palitan)\b");
  static final _stillSo = RegExp(r"\b(?:pa rin|pa din|still)\b");
  static final _hintAgain = RegExp(
      r"\b(?:ulit|uli|again|same|ganun|ganoon|ganon|gaya ng dati|like before|like last time|that one|yun na lang|yun nga)\b");

  /// H5d — itinanong ang topic ([asked]) pero nagkuwento na lang ang user →
  /// any.more_1 (walang topic).
  HopeTurn _listenTo(
          HopeSession asked, String text, CompanionProfile p, ZoeLanguage lang, DateTime now, bool memoryOn) =>
      _follow(
        HopeSession(
          topic: anyTopic,
          step: HopeStep.listen,
          choice: StressHelp.listen,
          lang: lang,
          style: p.style,
          startedAt: now,
          lastAt: now,
          tone: asked.tone,
          source: asked.source,
          texts: [text, if (asked.source.isNotEmpty) asked.source],
        ),
        HopeFollow.more,
        lang,
        now,
        memoryOn,
      );

  /// H5d — ang gagawin ni Zoe sa bawat uri ng kasunod.
  HopeTurn _follow(HopeSession s, HopeFollow kind, ZoeLanguage lang, DateTime now, bool memoryOn) {
    final choice = s.choice;
    final tried = choice == null ? s.tried : {...s.tried, choice};
    switch (kind) {
      case HopeFollow.thanks:
        return _end(s, HopeStep.thanks, lang);
      case HopeFollow.better:
        return _end(s, HopeStep.better, lang);

      case HopeFollow.more || HopeFollow.reopen:
        final depth = s.depth + 1;
        // small_win: more_1 → more_2 → 🏆 (hindi more_3).
        if (s.topic == winTopic && depth >= maxMore) return _winOffer(s, lang, now, memoryOn);
        if (depth > maxMore) return _close(s, lang);
        final step = switch (depth) { 1 => HopeStep.more1, 2 => HopeStep.more2, _ => HopeStep.more3 };
        return _stay(s.copyWith(depth: depth, tried: tried), step, lang, now);

      case HopeFollow.askOpinion:
        // Wala pang payo → payo muna (+ alok). Ang small_win at "any" ay walang
        // advice na linya → opinyon agad.
        if (s.topic != winTopic && s.topic != anyTopic && !tried.contains(StressHelp.advice)) {
          return _choose(s, StressHelp.advice, lang, now);
        }
        return _stay(s.copyWith(tried: tried), HopeStep.askOpinion, lang, now);

      case HopeFollow.worse:
        // Walang plano / biro muna — makikinig si Zoe.
        return _stay(s.copyWith(tried: tried, choice: StressHelp.listen), HopeStep.worse, lang, now);

      case HopeFollow.whatIf:
        return _stay(s.copyWith(tried: tried), HopeStep.whatIf, lang, now);
      case HopeFollow.didntHelp:
        return _stay(s.copyWith(tried: tried), HopeStep.didntHelp, lang, now);
    }
  }

  /// Tuloy ang usapan sa [step].
  HopeTurn _stay(HopeSession s, HopeStep step, ZoeLanguage lang, DateTime now) {
    final next = s.copyWith(step: step, lang: lang, lastAt: now);
    _session = next;
    return HopeTurn(HopeMove.follow, steps: [step], session: next);
  }

  /// Masayang tapos: better / thanks.
  HopeTurn _end(HopeSession s, HopeStep step, ZoeLanguage lang) {
    _session = null;
    return HopeTurn(HopeMove.close, steps: [step], session: s.copyWith(step: step, lang: lang));
  }

  /// Mga pagpipiliang hindi pa nasusubukan (chips ng didnt_help). small_win →
  /// wala (walang plano / pampagaan ang panalo).
  static List<StressHelp> othersFor(HopeSession s) => s.topic == winTopic
      ? const []
      : [
          for (final h in StressHelp.values)
            if (!s.tried.contains(h)) h,
        ];

  /// H5d: mga route kung saan pwedeng bumalik sa naunang usapan ("tanda mo
  /// 'yung sinabi ko kanina?" ay search).
  static const _reopenRoutes = {
    ZoeRoute.feeling,
    ZoeRoute.unknown,
    ZoeRoute.search,
    ZoeRoute.greeting,
    ZoeRoute.today,
    ZoeRoute.done,
    ZoeRoute.missed,
  };

  /// "yung kanina, ganun pa rin" — o parehong mabigat na topic ulit pagkalipas
  /// ng [idle] → reopen, walang bagong ack / ask.
  HopeTurn? _tryReopen(String text, ChatRoute route, TopicResult? topic, HopeLast last, CompanionProfile p,
      ZoeLanguage lang, DateTime now) {
    final age = now.difference(last.at);
    if (age.isNegative || age >= reopenFor) return null;
    final says = _reopenRoutes.contains(route.route) && FollowUpRules.isReopen(text) && !aboutOther(text);
    final same = topic != null &&
        topic.sure &&
        topic.topic == last.topic &&
        !TopicRules.happyTopics.contains(last.topic) &&
        age >= idle &&
        canStart(text, route);
    if (!says && !same) return null;
    // May ibang malinaw na topic ("pagod ulit ako gaya kanina" sa trabaho) → iyon.
    if (!same && topic != null && topic.sure && topic.topic != last.topic) return null;
    final tone = EmotionFusion.toneOf(text);
    if (tone.tone == UserTone.happy) return null;
    final choice = last.choice;
    return _stay(
      HopeSession(
        topic: last.topic,
        step: HopeStep.reopen,
        choice: choice,
        lang: lang,
        style: p.style,
        startedAt: now,
        lastAt: now,
        tone: tone,
        source: text,
        texts: [text],
        tried: choice == null ? const {} : {choice},
      ),
      HopeStep.reopen,
      lang,
      now,
    );
  }

  /// H5d: nasabi na ang linya ng Mood matrix → makinig sa susunod (topic
  /// [anyTopic]). [choice] = naka-save na stressHelp na sinunod na ni Zoe.
  void openMood(String situation, String text, ToneResult tone, ZoeLanguage lang,
      {TalkStyle? style, StressHelp? choice}) {
    final now = _clock();
    _session = HopeSession(
      topic: anyTopic,
      step: HopeStep.mood,
      choice: choice,
      lang: lang,
      style: style,
      startedAt: now,
      lastAt: now,
      tone: tone,
      source: text,
      texts: text.trim().isEmpty ? const [] : [text.trim()],
      tried: choice == null ? const {} : {choice},
      situation: situation,
    );
  }

  /// H5d: tapusin ang usapan (hindi binubura kung kailan huling tumanggi sa alok).
  void end() => _session = null;

  /// May sapat bang pahiwatig para itanong ang "Tungkol ba 'to sa…?"
  ///
  /// chat-1: may damdamin o hirap dapat sa mismong mensahe ([speaksFeeling]).
  /// Hindi na sapat ang mahinang keyword, FTS o e5: "I work at a hospital" →
  /// "Tungkol ba 'to sa pagod sa trabaho?" at "I just got home" → "…malaking
  /// araw bukas?" ang nangyayari dati.
  static bool hasHint(String text, TopicResult t, ToneResult tone) => speaksFeeling(text, tone);

  /// chat-1: may damdamin o hirap bang sinabi ang user mismo?
  static bool speaksFeeling(String text, ToneResult tone) {
    if (tone.tone != UserTone.neutral) return true;
    final lower = ChatRouter.clean(text);
    return IntentRules.isFeeling(lower) || FeelingWords.any(lower);
  }

  /// chat-1: ang topic na e5 LANG ang nagpasya ay pinaniniwalaan lang kapag may
  /// damdamin sa mensahe ([speaksFeeling]) o may keyword din ang topic na iyon.
  /// Kung wala → parang walang nahanap (karaniwang usapan).
  static TopicResult? trust(String text, TopicResult? t) {
    if (t == null || t.layer != TopicLayer.e5) return t;
    if ((t.keyword[t.topic] ?? 0) > 0 || speaksFeeling(text, EmotionFusion.toneOf(text))) return t;
    return TopicResult(topic: null, layer: TopicLayer.unsure, keyword: t.keyword, fts: t.fts, e5: t.e5, hits: t.hits);
  }

  /// Pagkatapos ng listen / advice / lighten: tanong na walang nararamdaman at
  /// walang kahit anong pahiwatig ng topic → hindi na bahagi ng usapan.
  static bool offTopicQuestion(String text, TopicResult t) =>
      !t.sure &&
      t.candidates.isEmpty &&
      EmotionFusion.toneOf(text).tone == UserTone.neutral &&
      IntentRules.isQuestion(ChatRouter.clean(text));

  // ───────────────────────── Chip ─────────────────────────

  /// Halaga ng chip na "Iba pa".
  static const otherValue = 'other';

  /// Prefix ng chip ng topic ("topic:overwhelmed").
  static const topicPrefix = 'topic:';

  /// H3b: chip ng alok ("act:task", "act:steps"…, "act:no" = ✖).
  static const actPrefix = 'act:';
  static const actNo = 'act:no';

  /// H3b: chip ng bukas na task ("pick:Report") at [➕ Bago] ("pick:new").
  static const pickPrefix = 'pick:';
  static const pickNew = 'pick:new';

  /// H3b: [⏰ Simulan in 10 min] pagkatapos ng "{item} muna".
  static const focusRemind = 'focus:remind';

  /// H3b: chip ng oras ("time:in:10", "time:at:20:00", "time:other").
  static const timePrefix = 'time:';

  /// Pinindot ang chip. [topic] / [source] / [action] / [item] = galing sa
  /// tanong (ClarifyEntry) para gumana pa rin ang chip kahit nag-expire na
  /// ang usapan.
  HopeTurn onChip(
    String value, {
    String? topic,
    String source = '',
    String? action,
    String? item,
    CompanionProfile profile = CompanionProfile.empty,
    ZoeLanguage lang = ZoeLanguage.both,
    bool memoryOn = true,
    LearnView learn = LearnView.none,
  }) {
    final now = _clock();
    final s = session;

    if (value == otherValue) {
      _session = null;
      return HopeTurn(HopeMove.other, source: s?.source ?? source, session: s);
    }
    if (value.startsWith(topicPrefix)) {
      final picked = value.substring(topicPrefix.length);
      if (!TopicRules.topics.contains(picked)) return HopeTurn.pass;
      final from = s != null && s.askingTopic ? s.source : source;
      final tone = s != null && s.askingTopic ? s.tone : EmotionFusion.toneOf(from);
      return _start(picked, from, tone, profile, lang, now, memoryOn: memoryOn, learn: learn);
    }
    if (value.startsWith(actPrefix) ||
        value.startsWith(pickPrefix) ||
        value == focusRemind ||
        value.startsWith(timePrefix)) {
      return _actionChip(value, topic: topic, source: source, action: action, item: item,
          profile: profile, lang: lang, now: now);
    }
    final help = StressHelp.fromValue(value);
    if (help == null) return HopeTurn.pass;
    // Ang tamang usapan ba ito? Kung wala / iba (luma na ang chip) → bago mula sa tanong.
    var base = s;
    if (base == null || base.askingTopic || (topic != null && base.topic != topic)) {
      if (topic == null) return HopeTurn.pass;
      base = HopeSession(
        topic: topic,
        step: HopeStep.ask,
        lang: lang,
        style: profile.style,
        startedAt: now,
        lastAt: now,
        tone: EmotionFusion.toneOf(source),
        source: source,
        texts: source.isEmpty ? const [] : [source],
      );
    }
    return _choose(base, help, lang, now);
  }

  /// H3b: chip ng alok / pili / focus / oras.
  HopeTurn _actionChip(
    String value, {
    String? topic,
    required String source,
    String? action,
    String? item,
    required CompanionProfile profile,
    required ZoeLanguage lang,
    required DateTime now,
  }) {
    var base = session;
    if (base == null || base.askingTopic || (topic != null && base.topic != topic)) {
      // Nag-expire / ibang usapan → bago mula sa tanong (kailangan ng topic).
      if (topic == null || !TopicRules.topics.contains(topic)) return HopeTurn.pass;
      base = HopeSession(
        topic: topic,
        step: HopeStep.actionOffer,
        lang: lang,
        style: profile.style,
        startedAt: now,
        lastAt: now,
        tone: EmotionFusion.toneOf(source),
        source: source,
        offered: true,
        allowed: TopicActions.of(topic).toSet(),
        action: HopeAction.fromTag(action),
        item: item,
        texts: source.isEmpty ? const [] : [source],
      );
      _session = base;
    }
    if (value == actNo) return _skip(base, lang);
    if (value.startsWith(actPrefix)) {
      final a = HopeAction.fromTag(value.substring(actPrefix.length));
      if (a == null) return HopeTurn.pass;
      if (base.allowed.isNotEmpty && !base.allowed.contains(a)) return HopeTurn.pass;
      return _act(base, HopeAct(a, item: guessFor(a, base)), now);
    }
    if (value == pickNew) {
      return _act(base, HopeAct(HopeAction.task, stage: ActStage.item, item: item ?? base.item), now);
    }
    if (value.startsWith(pickPrefix)) {
      final title = value.substring(pickPrefix.length).trim();
      if (title.isEmpty) return HopeTurn.pass;
      return _act(base, HopeAct(HopeAction.task, stage: ActStage.picked, item: title), now);
    }
    if (value == focusRemind) {
      final focus = item ?? base.item;
      if (focus == null) return HopeTurn.pass;
      return _act(base, HopeAct(HopeAction.task, stage: ActStage.focusRemind, item: focus), now);
    }
    // time:<spec>
    final a = HopeAction.fromTag(action) ?? base.action;
    if (a == null) return HopeTurn.pass;
    final spec = value.substring(timePrefix.length);
    return _act(base, HopeAct(a, stage: ActStage.time, item: item ?? base.item, time: spec), now);
  }

  // ───────────────────────── H3b: tala mula sa HopeChat ─────────────────────────

  /// Ipinakita na ang alok: [actions] (galing sa tag ng linya), [allowed]
  /// (topic + memory).
  void offered(List<HopeAction> actions, Set<HopeAction> allowed) {
    final s = session;
    if (s == null) return;
    _session = s.copyWith(actions: List.unmodifiable(actions), allowed: Set.unmodifiable(allowed));
  }

  /// Walang linya ng alok (pumalya ang DB) → gaya ng H2 (advice lang).
  void noOffer() {
    final s = session;
    if (s == null || s.step != HopeStep.actionOffer) return;
    _session = s.copyWith(step: HopeStep.advice);
  }

  /// Ano na ang hinihintay pagkatapos ng ActionBridge: item / pili / focus /
  /// oras / card.
  void wait(HopeStep step, {HopeAction? action, String? item, List<String>? picks}) {
    final s = session;
    if (s == null) return;
    _session = s.copyWith(
      step: step,
      action: action ?? s.action,
      item: item,
      picks: picks ?? const [],
      lastAt: _clock(),
    );
  }

  /// Tapos ang card (Accept / Cancel). [saved] = false → tinanggihan (walang
  /// bagong alok hanggang [idle]). Natatapos ang usapan kapag ito pa ang card.
  void cardDone({required bool saved, String? topic}) {
    final s = session;
    if (s != null && (topic == null || s.topic == topic) && s.step == HopeStep.card) _session = null;
    if (!saved) _declinedAt = _clock();
  }

  /// Pwede bang mag-alok ngayon? (isang beses bawat usapan; hindi pagkatapos
  /// tumanggi sa loob ng [idle]; may alok ang topic.)
  bool canOffer(HopeSession s, DateTime now, {bool memoryOn = true}) {
    if (s.offered || TopicActions.of(s.topic, memoryOn: memoryOn).isEmpty) return false;
    final d = _declinedAt;
    return d == null || now.difference(d) >= idle;
  }

  // ───────────────────────── Mga galaw ─────────────────────────

  HopeTurn _start(
      String topic, String source, ToneResult tone, CompanionProfile p, ZoeLanguage lang, DateTime now,
      {bool memoryOn = true, LearnView learn = LearnView.none}) {
    // H4b small_win: laging ack + ask [🎉 Kwento] [🏆 Itabi] (hindi stressHelp);
    // memory OFF → ack + listen (walang maitatabi).
    if (topic == winTopic) {
      final step = memoryOn ? HopeStep.ask : HopeStep.listen;
      final s = HopeSession(
        topic: topic,
        step: step,
        choice: memoryOn ? null : StressHelp.listen,
        lang: lang,
        style: p.style,
        startedAt: now,
        lastAt: now,
        tone: tone,
        source: source,
        texts: source.isEmpty ? const [] : [source],
      );
      _session = s;
      return HopeTurn(HopeMove.start, steps: [HopeStep.ack, step], session: s);
    }
    // H5e: ang kusang natandaan ay laktaw-tanong sa mabibigat na topic lang.
    final help = learn.asksAnyway(topic) ? null : p.stressHelp;
    final next = help == null ? HopeStep.ask : HopeStep.of(help);
    var s = HopeSession(
      topic: topic,
      step: next,
      choice: help,
      lang: lang,
      style: p.style,
      startedAt: now,
      lastAt: now,
      tone: tone,
      source: source,
      texts: source.isEmpty ? const [] : [source],
      tried: help == null ? const {} : {help},
      hint: help == null ? learn.hintFor(topic) : null,
    );
    final steps = [HopeStep.ack, next];
    // H3b: naka-save na "advice" → ack + advice + alok agad.
    if (next == HopeStep.advice && canOffer(s, now)) {
      s = s.copyWith(step: HopeStep.actionOffer, offered: true);
      steps.add(HopeStep.actionOffer);
    }
    _session = s;
    return HopeTurn(HopeMove.start, steps: steps, session: s, picked: help);
  }

  /// [picked] (H5e) = false kapag hindi ito pinili ng user (nagkuwento lang).
  HopeTurn _choose(HopeSession s, StressHelp help, ZoeLanguage lang, DateTime now, {bool picked = true}) {
    final step = HopeStep.of(help);
    // H5d: bagong tulong → balik sa simula ang pakikinig (more_1 ulit).
    var next = s.copyWith(
        step: step, choice: help, lang: lang, lastAt: now, depth: 0, tried: {...s.tried, help}, hint: null);
    final steps = [step];
    // H3b: advice → alok (listen / lighten → wala, AC decision 1).
    if (step == HopeStep.advice && canOffer(next, now)) {
      next = next.copyWith(step: HopeStep.actionOffer, offered: true);
      steps.add(HopeStep.actionOffer);
    }
    _session = next;
    return HopeTurn(HopeMove.choose, steps: steps, session: next, picked: picked ? help : null);
  }

  // ───────────────────────── H4b: small_win ─────────────────────────

  /// Ang masayang topic na may sariling daloy.
  static const winTopic = 'small_win';

  /// "itabi / save / keep it" → 🏆.
  static final _winSave = RegExp(r"\b(?:itabi|itago|i-?save|save|keep it|keep mo|record|i-?record|tandaan)\b");

  /// Type sa "Kwento mo o itabi natin?".
  HopeTurn _winAsk(HopeSession s, String text, ZoeLanguage lang, DateTime now, bool memoryOn) {
    final t = ContextReplies.clean(text);
    final save = _winSave.hasMatch(t) || OfferReply.actionIn(OfferReply.clean(text)) == HopeAction.saveWin;
    if (save && memoryOn) return _act(s, const HopeAct(HopeAction.saveWin), now);
    final short = t.split(' ').where((w) => w.isNotEmpty).length <= 3;
    if (typedChoice(text) == StressHelp.listen || short) return _choose(s, StressHelp.listen, lang, now);
    // Nagkuwento na agad → alok (o close kapag OFF ang memory).
    return _winOffer(s.copyWith(choice: StressHelp.listen), lang, now, memoryOn);
  }

  /// Pagkatapos ng kwento (H5d: more_2): alok ng 🏆 (memory ON, wala pang alok) o close.
  HopeTurn _winOffer(HopeSession s, ZoeLanguage lang, DateTime now, bool memoryOn) {
    if (!memoryOn || !canOffer(s, now, memoryOn: memoryOn)) return _close(s, lang);
    final next = s.copyWith(step: HopeStep.actionOffer, offered: true, lang: lang, lastAt: now);
    _session = next;
    return HopeTurn(HopeMove.choose, steps: const [HopeStep.actionOffer], session: next);
  }

  HopeTurn _close(HopeSession s, ZoeLanguage lang) {
    _session = null;
    return HopeTurn(HopeMove.close,
        steps: const [HopeStep.close], session: s.copyWith(step: HopeStep.close, lang: lang));
  }

  /// H3b: may napili → ang [HopeChat] ang tatawag sa ActionBridge at sa [wait].
  HopeTurn _act(HopeSession s, HopeAct act, DateTime now) {
    final next = s.copyWith(action: act.action, lastAt: now);
    _session = next;
    return HopeTurn(HopeMove.act, act: act, session: next);
  }

  /// H3b: "wag na" / ✖ → action_skip, tapos ang usapan, walang bagong alok.
  HopeTurn _skip(HopeSession s, ZoeLanguage lang) {
    _session = null;
    _declinedAt = _clock();
    return HopeTurn(HopeMove.skip,
        steps: const [HopeStep.actionSkip], session: s.copyWith(step: HopeStep.actionSkip, lang: lang));
  }

  static List<String> _push(List<String> texts, String text) {
    final t = text.trim();
    if (t.isEmpty) return texts;
    return List.unmodifiable([t, ...texts].take(5));
  }

  // ───────────────────────── H3b: item ─────────────────────────

  /// Hula ng item para sa [a] mula sa usapan (task / steps / reminder na may
  /// item lang). Ang panalo (save_win) ay laging itinatanong.
  static String? guessFor(HopeAction a, HopeSession s) {
    final topic = s.topic;
    if (topic == null || a == HopeAction.saveWin || !TopicActions.needsItem(topic, a)) return null;
    // H4b: lonely — ang item ay tao; laging itanong ("Sino'ng kukumustahin mo?").
    if (topic == 'lonely') return null;
    return ItemGuess.fromTexts([...s.texts, if (!s.texts.contains(s.source)) s.source]);
  }

  /// Sagot sa alok — pero ang may oras ("remind me 8pm mag-review") ay sariling
  /// utos (card, naka-pause ang usapan), hindi pagpili ng ⏰ sa alok.
  static OfferAnswer? offerAnswer(String text) {
    if (WhenParser.time(text.toLowerCase()) != null) return null;
    return OfferReply.of(text);
  }

  /// Sagot sa "Ano 'yung panalo mo?" → ang buong sinabi (≤ 300 letra), o null
  /// (tanong / walang laman / "wala").
  static String? winText(String text) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.length < 2 || t.endsWith('?')) return null;
    if (ContextReplies.isCancel(t)) return null;
    return t.length <= MemoryRules.maxLength ? t : t.substring(0, MemoryRules.maxLength).trim();
  }

  // ───────────────────────── Pagbasa ng type ─────────────────────────

  /// Mga salita ng chips (wala sa CompanionFacts.helpChoice).
  static final _chipListen = RegExp(r'\b(?:kwento|kuwento|ikwento|ikukwento|vent|talk it out)\b');
  static final _chipAdvice = RegExp(r'\b(?:plano|plan|planuhin|i-?sort|sort|ayusin)\b');
  static final _chipLighten = RegExp(r'\b(?:pagaan|gumaan|light|lighten|tawa|matawa|cheer)\b');

  /// Type sa ask ("makinig ka lang", "plano na", "patawanin mo ako") → pinili.
  /// Dalawa o wala → null (ang [onMessage] ang magpapasya: listen).
  static StressHelp? typedChoice(String text) {
    final lower = ContextReplies.clean(text);
    final help = CompanionFacts.helpChoice(lower);
    if (help != null) return help;
    final found = <StressHelp>[
      if (_chipListen.hasMatch(lower)) StressHelp.listen,
      if (_chipAdvice.hasMatch(lower)) StressHelp.advice,
      if (_chipLighten.hasMatch(lower)) StressHelp.lighten,
    ];
    return found.length == 1 ? found.first : null;
  }

  /// Mga salitang tumutukoy sa bawat topic (sagot sa "Tungkol ba 'to sa…?").
  static final _topicWords = <String, RegExp>{
    'overwhelmed': RegExp(r'\b(?:dami|daming|marami|overwhelm\w*|gagawin|too much|workload|tambak|load)\b'),
    'procrastination': RegExp(
        r'\b(?:procrastinat\w*|nag-?procrastinate|paliban|pinapaliban|tamad|tinatamad|putting (?:it )?off|delay\w*|ma-?start|simulan)\b'),
    'work_tired': RegExp(r'\b(?:trabaho|work|office|opisina|shift|job|pagod|tired)\b'),
    'self_doubt': RegExp(r'\b(?:duda|nagdududa|doubt\w*|sarili|myself|kaya ko|confidence|tiwala)\b'),
    'comeback': RegExp(r'\b(?:ulit|again|balik|bumalik|babalik|back|simula|start over|restart|comeback)\b'),
    // H4b — Wave 2
    'focus_study': RegExp(r'\b(?:focus|concentrat\w*|aral|mag-?aral|pag-?aaral|study|studying|review|lutang|distract\w*)\b'),
    'sleep_habits': RegExp(r'\b(?:tulog|matulog|puyat|sleep|bedtime|body clock|late)\b'),
    'decision': RegExp(r'\b(?:desisyon|decision|decide|pili|pipiliin|pumili|choose|choice|options?)\b'),
    'motivation_low': RegExp(r'\b(?:gana|motivation|motibasyon|drive|sigla|energy|tamlay|matamlay)\b'),
    'big_day_tomorrow': RegExp(r'\b(?:bukas|tomorrow|interview|exam|big day|malaking araw|kabado|nervous)\b'),
    'comparison': RegExp(r'\b(?:kumpara|compar\w*|iba|others|ahead|behind|naiiwan|inggit)\b'),
    'lonely': RegExp(r'\b(?:mag-?isa|lonely|alone|walang kasama|walang makausap|nag-?iisa)\b'),
    'boss_coworker': RegExp(r'\b(?:boss|amo|manager|supervisor|katrabaho|coworker|officemate|ka-?work|tl)\b'),
    'small_win': RegExp(r'\b(?:panalo|win|pasa|pumasa|nakapasa|natapos|achievement|good news)\b'),
  };

  static final _first = RegExp(r'^(?:(?:yung|ang|sa)\s+)?(?:una|unang|first|1st|1|yung una)\b');
  static final _second =
      RegExp(r'^(?:(?:yung|ang|sa)\s+)?(?:pangalawa|ikalawa|second|2nd|2|huli|last|yung huli)\b');
  static final _otherWords =
      RegExp(r'^(?:iba|iba pa|iba yan|ibang bagay|other|something else|none|neither|wala dun|wala sa dalawa)\b');

  /// Sagot sa "Tungkol ba 'to sa [X] o sa [Y]?" → topic, [otherValue], o null
  /// (hindi sagot — bagong mensahe). Maikli lang (≤ 8 salita).
  static String? topicAnswer(String text, List<String> candidates) {
    final t = ContextReplies.clean(text);
    if (t.isEmpty || candidates.isEmpty) return null;
    if (t.split(' ').length > 8) return null;
    if (_otherWords.hasMatch(t) || ContextReplies.isCancel(text)) return otherValue;
    if (candidates.length == 1 && ContextReplies.isYes(text)) return candidates.first;
    if (_first.hasMatch(t)) return candidates.first;
    if (_second.hasMatch(t)) return candidates.length > 1 ? candidates[1] : null;
    final hit = [
      for (final c in candidates)
        if (_topicWords[c]?.hasMatch(t) ?? false) c,
    ];
    // Isa lang ang tumama → iyon. Dalawa / wala → hindi malinaw (bagong mensahe).
    return hit.length == 1 ? hit.first : null;
  }
}