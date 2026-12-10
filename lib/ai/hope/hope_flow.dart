import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/controllers/context_replies.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// Mga step ng HopeFlow sa H2. Ang [name] ang dulo ng slot sa zoe_hope.db
/// (`overwhelmed.ack`, `overwhelmed.listen`…). Ang `action_offer` ay H3 pa.
enum HopeStep {
  ack,
  ask,
  listen,
  advice,
  lighten,
  close;

  /// listen / advice / lighten — ang pinili ng user.
  bool get isChoice => this == listen || this == advice || this == lighten;

  static HopeStep of(StressHelp help) => switch (help) {
        StressHelp.listen => listen,
        StressHelp.advice => advice,
        StressHelp.lighten => lighten,
      };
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
  });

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

  bool get askingTopic => topic == null;

  bool expired(DateTime now) => now.difference(lastAt) >= HopeFlow.idle;

  HopeSession copyWith({
    String? topic,
    HopeStep? step,
    StressHelp? choice,
    ZoeLanguage? lang,
    DateTime? lastAt,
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
      );

  @override
  String toString() => 'HopeSession(${topic ?? '?${candidates.join('/')}'} · ${step.name}'
      '${choice == null ? '' : ' · ${choice!.value}'} · ${lang.name})';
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
}

/// Desisyon ng [HopeFlow] para sa isang mensahe / chip.
class HopeTurn {
  const HopeTurn(this.move, {this.steps = const [], this.session, this.source});

  static const pass = HopeTurn(HopeMove.pass);

  final HopeMove move;

  /// Mga sasabihin, ayon sa pagkakasunod (hal. [ack, ask], [listen], [close]).
  final List<HopeStep> steps;

  /// Ang usapan na pinagmulan ng mga step (topic, tono, pinili…). Sa [HopeMove.close]
  /// ito ang session bago natapos.
  final HopeSession? session;

  /// [HopeMove.other]: ang orihinal na mensahe.
  final String? source;

  bool get passes => move == HopeMove.pass;

  @override
  String toString() => 'HopeTurn(${move.name}${steps.isEmpty ? '' : ' ${steps.map((s) => s.name).join('+')}'}'
      '${session == null ? '' : ' · $session'})';
}

/// ZoeHope H2c — HopeFlow: PURE na state machine (walang database, walang
/// Qwen, walang widgets). Ang [HopeChat] ang gumagawa ng mga bubble.
///
///   ack → ask → (listen | advice | lighten) → close
///
///  • ask = [🎧 Kwento] [💡 Plano] [😄 Pampagaan]; may naka-save na stressHelp →
///    laktaw ang ask (ack + iyon agad).
///  • Type sa ask → [CompanionFacts.helpChoice] (+ mga salita ng chip:
///    kwento / plano / pampagaan); walang tumama → listen. "wag na" / "salamat" → close.
///  • Pagkatapos ng listen / advice / lighten: susunod na mensahe → close
///    (ibang sigurado na topic → bagong usapan; tanong na walang kinalaman →
///    tapos ang usapan, dating daan ang sasagot).
///  • Hindi sigurado ang topic + may kandidato → "Tungkol ba 'to sa [X] o sa [Y]?"
///    [X] [Y] [Iba pa]. Iba pa / walang kandidato → lumang feeling script.
///    Hindi magtatanong kapag e5 lang ang pahiwatig at walang nararamdaman.
///  • Masayang mensahe → comeback lang (ang ibang topic ay para sa mabigat).
///  • Gate: route `feeling` / `unknown` lang (bago ang Qwen label); hindi kapag
///    tungkol sa ibang tao ("my mom is tired from work").
///  • Utos sa gitna (reminder, task, search…) → [HopeMove.pass], naka-pause ang
///    usapan (hindi nagbabago ang step). 10 min na walang galaw → tapos.
///  • Crisis / HarmGuard → [reset] (ginagawa ng brain / controller).
class HopeFlow {
  HopeFlow({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Walang galaw nang ganito katagal → tapos ang usapan.
  static const idle = Duration(minutes: 10);

  /// Saan pwedeng magsimula ang usapan.
  static const startRoutes = {ZoeRoute.feeling, ZoeRoute.unknown};

  /// Saan nagpapatuloy ang usapan (iba pa = utos → pause).
  static const continueRoutes = {ZoeRoute.feeling, ZoeRoute.unknown, ZoeRoute.thanks};

  HopeSession? _session;

  /// Ang kasalukuyang usapan (null kapag wala o lampas na sa [idle]).
  HopeSession? get session {
    final s = _session;
    if (s != null && s.expired(_clock())) _session = null;
    return _session;
  }

  bool get active => session != null;

  void reset() => _session = null;

  // ───────────────────────── Gate ─────────────────────────

  /// Pwede bang magsimula ng usapan sa mensaheng ito?
  static bool canStart(String text, ChatRoute route) =>
      startRoutes.contains(route.route) && !aboutOther(text);

  /// Tungkol sa ibang tao lang ("my mom is tired from work", "pagod si mama
  /// galing trabaho") — walang "ako / I / ko" pagkatanggal ng ibang tao.
  static bool aboutOther(String text) {
    final t = TopicRules.normalize(text);
    final o = TopicRules.other.firstMatch(t);
    if (o == null) return false;
    return !TopicRules.first.hasMatch(t.replaceAll(o[0]!, ' '));
  }

  /// Kailangan bang patakbuhin ang TopicDetector para dito? (Para hindi
  /// tumatakbo ang FTS / e5 sa bawat mensahe.)
  bool needsTopic(String text, ChatRoute route) {
    final s = session;
    if (s == null) return canStart(text, route);
    if (!continueRoutes.contains(route.route)) return false; // utos → pause
    // Sagot sa "Tungkol ba 'to sa…?" → hindi na kailangan; hindi sagot → bagong mensahe.
    if (s.askingTopic) return topicAnswer(text, s.candidates) == null && canStart(text, route);
    if (s.step == HopeStep.ask) return false; // sagot sa ask
    return s.step.isChoice && canStart(text, route); // baka bagong topic
  }

  // ───────────────────────── Mensahe ─────────────────────────

  /// Mensahe ng user. [topic] = resulta ng TopicDetector (kapag [needsTopic]).
  HopeTurn onMessage(
    String text,
    ChatRoute route, {
    TopicResult? topic,
    CompanionProfile profile = CompanionProfile.empty,
    ZoeLanguage lang = ZoeLanguage.both,
  }) {
    final now = _clock();
    final s = session;

    if (s != null) {
      // Utos sa gitna ng usapan → dating daan; naka-pause (walang binabago).
      if (!continueRoutes.contains(route.route)) return HopeTurn.pass;

      if (s.askingTopic) {
        final ans = topicAnswer(text, s.candidates);
        if (ans == otherValue) {
          _session = null;
          return HopeTurn(HopeMove.other, source: s.source, session: s);
        }
        if (ans != null) {
          return _start(ans, s.source, s.tone, profile, lang, now);
        }
        _session = null; // hindi sagot → bagong mensahe (tingnan sa baba)
      } else if (s.step == HopeStep.ask) {
        if (route.route == ZoeRoute.thanks || ContextReplies.isCancel(text)) {
          return _close(s, lang);
        }
        return _choose(s, typedChoice(text) ?? StressHelp.listen, lang, now);
      } else if (s.step.isChoice) {
        final t = topic;
        final switched = t != null && t.sure && t.topic != s.topic && canStart(text, route);
        // Ibang tanong na walang kinalaman ("ano capital ng france?") → tapos ang
        // usapan, dating daan ang sasagot (hindi close line).
        if (t != null && offTopicQuestion(text, t)) {
          _session = null;
          return HopeTurn.pass;
        }
        if (!switched) return _close(s, lang);
        _session = null; // bagong topic → bagong usapan
      } else {
        _session = null; // ack / close na naiwan (hindi dapat) → simula ulit
      }
    }

    // ── Bagong usapan ──
    if (!canStart(text, route)) return HopeTurn.pass;
    final t = topic;
    if (t == null) return HopeTurn.pass;
    final tone = EmotionFusion.toneOf(text);
    // Masaya ("yay tapos na lahat ng gagawin ko!") → comeback lang ang masayang
    // topic; ang iba (overwhelmed, pagod…) ay mali ang linya → lumang script.
    if (tone.tone == UserTone.happy && t.topic != 'comeback') return HopeTurn.pass;
    if (t.sure) return _start(t.topic!, text, tone, profile, lang, now);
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
    );
    _session = ask;
    return HopeTurn(HopeMove.askTopic, session: ask);
  }

  /// May sapat bang pahiwatig para itanong ang "Tungkol ba 'to sa…?": keyword /
  /// FTS na tumama, may nararamdaman (ToneDetector), o mukhang nagkukuwento
  /// ("nahihirapan ako"). e5 lang → hindi (mataas ang cosine ng e5 kahit sa
  /// walang kinalaman).
  static bool hasHint(String text, TopicResult t, ToneResult tone) =>
      t.keyword.values.any((v) => v > 0) ||
      t.fts.values.any((v) => v > 0) ||
      tone.tone != UserTone.neutral ||
      IntentRules.isFeeling(ChatRouter.clean(text));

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

  
  HopeTurn onChip(
    String value, {
    String? topic,
    String source = '',
    CompanionProfile profile = CompanionProfile.empty,
    ZoeLanguage lang = ZoeLanguage.both,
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
      return _start(picked, from, tone, profile, lang, now);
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
      );
    }
    return _choose(base, help, lang, now);
  }

  // ───────────────────────── Mga galaw ─────────────────────────

  HopeTurn _start(
      String topic, String source, ToneResult tone, CompanionProfile p, ZoeLanguage lang, DateTime now) {
    final help = p.stressHelp;
    final next = help == null ? HopeStep.ask : HopeStep.of(help);
    final s = HopeSession(
      topic: topic,
      step: next,
      choice: help,
      lang: lang,
      style: p.style,
      startedAt: now,
      lastAt: now,
      tone: tone,
      source: source,
    );
    _session = s;
    return HopeTurn(HopeMove.start, steps: [HopeStep.ack, next], session: s);
  }

  HopeTurn _choose(HopeSession s, StressHelp help, ZoeLanguage lang, DateTime now) {
    final step = HopeStep.of(help);
    final next = s.copyWith(step: step, choice: help, lang: lang, lastAt: now);
    _session = next;
    return HopeTurn(HopeMove.choose, steps: [step], session: next);
  }

  HopeTurn _close(HopeSession s, ZoeLanguage lang) {
    _session = null;
    return HopeTurn(HopeMove.close,
        steps: const [HopeStep.close], session: s.copyWith(step: HopeStep.close, lang: lang));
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