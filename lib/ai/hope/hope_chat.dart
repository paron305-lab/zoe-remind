import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/phrase_vectors.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// Kukuha ng isang linya (sa app: [HopeRepo.pick]).
typedef HopePicker = Future<HopeLine?> Function(HopeQuery q);

/// Linya kapag walang nakuha sa zoe_hope.db (pumalya ang DB). Sa app: ang
/// lumang script ng brain (comfort / downListen…).
typedef HopeFallback = String Function(HopeStep step, StressHelp? choice);

/// Resulta ng [HopeChat] para sa isang mensahe / chip.
class HopeReply {
  const HopeReply(this.entries, {required this.move, this.read, this.classic});

  /// Mga bubble ni Zoe (TextEntry, o ClarifyEntry para sa ask / tanong ng topic).
  final List<ChatEntry> entries;
  final HopeMove move;

  /// Ang basa ng EmotionFusion (null sa askTopic / other).
  final EmotionRead? read;

  /// "Iba pa" → gawin ng brain ang LUMANG script para sa mensaheng ito.
  final String? classic;

  bool get started => move == HopeMove.start;
}

/// ZoeHope H2c — HopeFlow sa Zoe Chat: TopicDetector → [HopeFlow] (pure) →
/// EmotionFusion → [HopeRepo.pick] → mga bubble.
///
/// Script lang sa H2 (walang Qwen — H3 ang remix). Ang brain
/// (ChatPreviewBrain) ang tumatawag nito pagkatapos ng CrisisGuard, tono at
/// routing; ang controller naman sa chips ([onChip]).
class HopeChat {
  HopeChat({
    required HopePicker pick,
    TopicDetector? topics,
    HopeFlow? flow,
    this.remember = true,
  })  : _pick = pick,
        _topics = topics ?? TopicDetector(),
        flow = flow ?? HopeFlow();

  /// Sa app: totoong zoe_hope.db + phrase bank + e5 (kapag handa).
  factory HopeChat.app() => HopeChat(
        pick: HopeRepo.instance.pick,
        topics: TopicDetector(phrases: HopeRepo.instance, neighbors: HopePhraseVectors.instance),
      );

  final HopePicker _pick;
  final TopicDetector _topics;
  final HopeFlow flow;

  /// false = silip lang (Developer › 20 Flow preview): hindi itinatala sa hope_seen.
  final bool remember;

  /// Developer › 20: ano ang huling nangyari (topic, basa, step, baitang ng linya).
  String lastDebug = '';

  /// Developer › 20: huling resulta ng TopicDetector (null = hindi pinatakbo).
  TopicResult? lastTopic;

  void reset() => flow.reset();

  /// Mensahe ng user (pagkatapos ng CrisisGuard / HarmGuard at ChatRouter).
  /// null = hindi para sa HopeFlow → dating daan ng chat.
  Future<HopeReply?> onMessage(
    String text,
    ChatRoute route, {
    required ZoeLanguage lang,
    CompanionProfile profile = CompanionProfile.empty,
    MoodState mood = MoodState.content,
    HopeFallback? fallback,
  }) async {
    TopicResult? topic;
    if (flow.needsTopic(text, route)) topic = await _topics.detect(text);
    lastTopic = topic;
    final turn = flow.onMessage(text, route, topic: topic, profile: profile, lang: lang);
    return _render(turn, text, lang: lang, profile: profile, mood: mood, fallback: fallback);
  }

  /// Pinindot ang chip ng HopeFlow ([ClarifyChip.hope]).
  Future<HopeReply?> onChip(
    ClarifyEntry ask,
    ClarifyChip chip, {
    required ZoeLanguage lang,
    CompanionProfile profile = CompanionProfile.empty,
    MoodState mood = MoodState.content,
    HopeFallback? fallback,
  }) async {
    final value = chip.hope;
    if (value == null) return null;
    lastTopic = null;
    final turn = flow.onChip(value,
        topic: ask.hopeTopic, source: ask.hopeSource ?? '', profile: profile, lang: lang);
    return _render(turn, '', lang: lang, profile: profile, mood: mood, fallback: fallback);
  }

  // ───────────────────────── Bubbles ─────────────────────────

  Future<HopeReply?> _render(
    HopeTurn turn,
    String text, {
    required ZoeLanguage lang,
    required CompanionProfile profile,
    required MoodState mood,
    HopeFallback? fallback,
  }) async {
    final s = turn.session;
    switch (turn.move) {
      case HopeMove.pass:
        lastDebug = 'pass${_topicNote()}';
        return null;
      case HopeMove.other:
        lastDebug = 'other → lumang script';
        return HopeReply(const [], move: HopeMove.other, classic: turn.source ?? '');
      case HopeMove.askTopic:
        lastDebug = 'askTopic ${s!.candidates.join(' / ')}${_topicNote()}';
        return HopeReply([topicQuestion(s, lang)], move: HopeMove.askTopic);
      case HopeMove.start:
      case HopeMove.choose:
      case HopeMove.close:
        break;
    }

    final read = EmotionFusion.fuse(
      tone: _toneFor(text, s!),
      topic: s.topic,
      profile: profile,
      current: mood,
    );
    final out = <ChatEntry>[];
    final rungs = <String>[];
    for (final step in turn.steps) {
      final q = read.query(step.name,
          lang: lang, lighten: s.choice == StressHelp.lighten, remember: remember);
      HopeLine? line;
      try {
        line = q == null ? null : await _pick(q);
      } catch (e) {
        debugPrint('HopeChat pick ${step.name} → wala: $e');
        line = null;
      }
      // Bagong usapan pero walang ack (pumalya ang DB) → dating daan na lang.
      if (line == null && step == HopeStep.ack && turn.move == HopeMove.start && text.isNotEmpty) {
        flow.reset();
        lastDebug = 'start pero walang ack → dating daan';
        return null;
      }
      final say = line?.render(name: read.nickname) ?? fallback?.call(step, s.choice) ?? codeLine(step, lang);
      rungs.add('${step.name}[${line?.rung ?? 'code'}]');
      if (step == HopeStep.ask) {
        out.add(ClarifyEntry(
          question: say,
          chips: choiceChips(lang),
          hope: HopeAsk.choice,
          hopeTopic: s.topic,
          hopeSource: s.source,
        ));
      } else {
        out.add(TextEntry(fromZoe: true, text: say));
      }
    }
    lastDebug = '${turn.move.name} ${rungs.join(' ')} · ${read.debug}${_topicNote()}';
    return HopeReply(out, move: turn.move, read: read);
  }

  /// Tono ng mensahe; neutral (o chip) → ang tono ng unang mensahe ng usapan.
  static ToneResult _toneFor(String text, HopeSession s) {
    if (text.trim().isEmpty) return s.tone;
    final t = EmotionFusion.toneOf(text);
    return t.tone == UserTone.neutral ? s.tone : t;
  }

  String _topicNote() {
    final t = lastTopic;
    if (t == null) return '';
    return ' · topic ${t.topic ?? '?'} (${t.layer.name}'
        '${t.candidates.isEmpty ? '' : ', kandidato ${t.candidates.join('/')}'})';
  }

  // ───────────────────────── Mga label (code) ─────────────────────────

  static bool _en(ZoeLanguage l) => l == ZoeLanguage.english;

  /// [🎧 Kwento] [💡 Plano] [😄 Pampagaan] — ngayon lang, hindi sine-save.
  static List<ClarifyChip> choiceChips(ZoeLanguage lang) => _en(lang)
      ? const [
          ClarifyChip.hope('🎧 Vent', 'listen'),
          ClarifyChip.hope('💡 Plan', 'advice'),
          ClarifyChip.hope('😄 Cheer me up', 'lighten'),
        ]
      : const [
          ClarifyChip.hope('🎧 Kwento', 'listen'),
          ClarifyChip.hope('💡 Plano', 'advice'),
          ClarifyChip.hope('😄 Pampagaan', 'lighten'),
        ];

  /// Pangalan ng topic sa loob ng tanong ("Tungkol ba 'to sa dami ng gagawin…").
  static String topicPhrase(String topic, ZoeLanguage lang) => _en(lang)
      ? switch (topic) {
          'overwhelmed' => 'having too much to do',
          'procrastination' => 'putting things off',
          'work_tired' => 'being tired from work',
          'self_doubt' => 'doubting yourself',
          'comeback' => 'starting again',
          _ => topic,
        }
      : switch (topic) {
          'overwhelmed' => 'dami ng gagawin',
          'procrastination' => 'pagpapaliban ng gawain',
          'work_tired' => 'pagod sa trabaho',
          'self_doubt' => 'pagdududa sa sarili',
          'comeback' => 'pagsisimula ulit',
          _ => topic,
        };

  /// Chip ng topic.
  static String topicChip(String topic, ZoeLanguage lang) => _en(lang)
      ? switch (topic) {
          'overwhelmed' => '📚 Too much to do',
          'procrastination' => '⏳ Putting things off',
          'work_tired' => '💼 Tired from work',
          'self_doubt' => '💭 Self-doubt',
          'comeback' => '🌱 Starting again',
          _ => topic,
        }
      : switch (topic) {
          'overwhelmed' => '📚 Dami ng gagawin',
          'procrastination' => '⏳ Pagpapaliban',
          'work_tired' => '💼 Pagod sa trabaho',
          'self_doubt' => '💭 Pagdududa sa sarili',
          'comeback' => '🌱 Pagsisimula ulit',
          _ => topic,
        };

  /// "Tungkol ba 'to sa [X] o sa [Y]?" [X] [Y] [Iba pa].
  static ClarifyEntry topicQuestion(HopeSession s, ZoeLanguage lang) {
    final c = s.candidates;
    final a = topicPhrase(c.first, lang);
    final String q;
    if (_en(lang)) {
      q = c.length > 1 ? 'Is this about $a, or ${topicPhrase(c[1], lang)}?' : 'Is this about $a?';
    } else {
      q = c.length > 1 ? "Tungkol ba 'to sa $a o sa ${topicPhrase(c[1], lang)}?" : "Tungkol ba 'to sa $a?";
    }
    return ClarifyEntry(
      question: q,
      chips: [
        for (final t in c) ClarifyChip.hope(topicChip(t, lang), '${HopeFlow.topicPrefix}$t'),
        ClarifyChip.hope(_en(lang) ? '🤷 Something else' : '🤷 Iba pa', HopeFlow.otherValue),
      ],
      hope: HopeAsk.topic,
      hopeSource: s.source,
    );
  }

  /// Huling sandalan kapag walang linya at walang [HopeFallback] (preview / test).
  static String codeLine(HopeStep step, ZoeLanguage lang) {
    final en = _en(lang);
    return switch (step) {
      HopeStep.ack => en ? 'I hear you.' : 'Naiintindihan kita.',
      HopeStep.ask => en
          ? 'What would help more right now: should I listen, help you plan, or lighten things up?'
          : "Ano'ng mas makakatulong ngayon: makinig ako, magplano tayo, o pampagaan muna?",
      HopeStep.listen => en ? "Go ahead, I'm listening." : 'Sige, kwento ka lang. Nakikinig ako.',
      HopeStep.advice => en
          ? "One step at a time. What's the smallest thing you can start with?"
          : "Isa-isa lang tayo. Ano'ng pinakamaliit na pwede mong simulan?",
      HopeStep.lighten =>
        en ? 'Breathe first. One smile, then we keep going. 🙂' : 'Huminga muna tayo. Isang ngiti lang, tapos tuloy ulit. 🙂',
      HopeStep.close => en ? "I'm here whenever you need me again." : 'Nandito lang ako kapag kailangan mo ulit.',
    };
  }
}