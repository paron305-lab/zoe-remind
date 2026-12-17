import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// ZoeHope H2b — EmotionFusion.
///
/// PURE: walang database, walang Qwen, walang orasan. Pinagsasama ang:
///   • ToneDetector (tono + lakas ng user)
///   • TopicDetector (topic, o null kapag hindi sigurado)
///   • CompanionProfile (nickname, style, stressHelp)
///   • mood ni Zoe ngayon (MoodController) — fallback lang
/// → isang [EmotionRead] na ginagamit ng HopeFlow (H2c) para pumili ng linya.
///
/// Mga rules (plan H2b):
///  1. May tono → iyon ang `user_tone`; lakas (0–3) = intensity.
///     Happy na tanong ("ang saya ba?") → neutral, gaya ng ChatRouter.toneOf.
///  2. Neutral + topic → `TopicRules.defaultTone[topic]`, intensity 1,
///     [EmotionRead.toneFromTopic] = true.
///  3. Mood ni Zoe para sa pagpili:
///       H4b: tono = default na tono ng topic at proud / focused ang mood ng
///            topic (big_day_tomorrow, small_win → proud; decision,
///            focus_study → focused) → iyon (pareho ng `zoe_mood` ng mga linya)
///       down na tono → gentle (gaya ngayon sa ChatPreviewBrain)
///       happy na tono → happy
///       neutral + topic → mood ng topic sa Wave 1 ([topicMood]):
///                         comeback → happy, procrastination → content
///       neutral + walang topic → mood ni Zoe ngayon ([current]; focused → content)
///     Sa `lighten` step, gentle → content (pareho ng zoe_mood ng lighten rows).
///  4. Style + nickname + stressHelp galing sa CompanionProfile.
///  5. WALANG Qwen label sa H2 (decision 8).
///
/// Hindi nito binabago ang MoodController — ang ChatPreviewBrain pa rin ang
/// nagre-report ng UserFeelsDown / UserPositive (iisang lugar lang).
class EmotionFusion {
  EmotionFusion._();

  /// Mood ni Zoe bawat topic — pareho ng `zoe_mood` ng ack/ask rows sa
  /// zoe_hope.db (Wave 1). Ginagamit kapag neutral ang tono ng user.
  static const topicMood = <String, MoodState>{
    'overwhelmed': MoodState.gentle,
    'procrastination': MoodState.content,
    'work_tired': MoodState.gentle,
    'self_doubt': MoodState.gentle,
    'comeback': MoodState.happy,
    // H4b — Wave 2 (zoe_mood ng ack/ask rows)
    'focus_study': MoodState.focused,
    'sleep_habits': MoodState.gentle,
    'decision': MoodState.focused,
    'motivation_low': MoodState.gentle,
    'big_day_tomorrow': MoodState.proud,
    'comparison': MoodState.gentle,
    'lonely': MoodState.gentle,
    'boss_coworker': MoodState.gentle,
    'small_win': MoodState.proud,
  };

  /// H4b: mga mood ng topic na sinusunod kahit down / happy ang tono — basta
  /// iyon ang tonong pinagsulatan ng linya (default na tono ng topic).
  static const _ownMoods = {MoodState.proud, MoodState.focused};

  /// Basahin mula sa mensahe mismo (ToneDetector + ang "?" rule ng ChatRouter).
  static EmotionRead fromText(
    String text, {
    String? topic,
    CompanionProfile profile = CompanionProfile.empty,
    MoodState current = MoodState.content,
  }) =>
      fuse(tone: toneOf(text), topic: topic, profile: profile, current: current);

  /// ToneDetector, pero kapareho ng label ng ChatRouter: ang happy na tanong
  /// ay neutral (strength 0). Kaya iisa ang basa ng brain at ng fusion.
  static ToneResult toneOf(String text) {
    final r = ToneDetector.detect(text);
    return ChatRouter.toneOf(text) == r.tone ? r : ToneResult.neutral;
  }

  /// Pagsamahin. [tone] = [toneOf] / `ToneDetector.detect`, [topic] = sigurado
  /// na topic (null kapag hindi sigurado / wala), [current] = mood ni Zoe ngayon.
  static EmotionRead fuse({
    required ToneResult tone,
    String? topic,
    CompanionProfile profile = CompanionProfile.empty,
    MoodState current = MoodState.content,
  }) {
    var userTone = tone.tone;
    var intensity = tone.strength.clamp(0, 3);
    var fromTopic = false;

    // Rule 2 — neutral + topic → default na tono ng topic.
    if (userTone == UserTone.neutral && topic != null) {
      final d = _toneOf(TopicRules.defaultTone[topic]);
      if (d != null && d != UserTone.neutral) {
        userTone = d;
        intensity = 1;
        fromTopic = true;
      }
    }
    if (userTone == UserTone.neutral) intensity = 0;

    // Rule 3 — mood ni Zoe.
    final MoodState mood;
    final int moodIntensity;
    final own = topic == null ? null : topicMood[topic];
    if (own != null && _ownMoods.contains(own) && userTone == _toneOf(TopicRules.defaultTone[topic])) {
      // H4b: "kinakabahan ako sa interview bukas" → proud (handa ka, kaya mo 'to);
      // "nakapasa ako!" → proud; "di ko alam pipiliin ko" → focused.
      mood = own;
      moodIntensity = 1;
    } else if (userTone.isDown) {
      mood = MoodState.gentle;
      // MoodEngine: UserFeelsDown = gentle 2; malakas (3) → 3.
      moodIntensity = intensity >= 3 ? 3 : 2;
    } else if (userTone == UserTone.happy) {
      mood = MoodState.happy;
      moodIntensity = 1;
    } else if (topic != null && topicMood.containsKey(topic)) {
      mood = topicMood[topic]!;
      moodIntensity = mood == MoodState.content ? 0 : 1;
    } else {
      // Walang bagong basa → ang mood ni Zoe ngayon (focused ay pansamantala).
      mood = current == MoodState.focused ? MoodState.content : current;
      moodIntensity = mood == MoodState.content ? 0 : 1;
    }

    final nick = profile.nickname?.trim();
    return EmotionRead(
      topic: topic,
      userTone: userTone,
      intensity: intensity,
      toneFromTopic: fromTopic,
      zoeMood: mood,
      moodIntensity: moodIntensity,
      style: profile.style,
      nickname: (nick == null || nick.isEmpty) ? null : nick,
      stressHelp: profile.stressHelp,
      matched: tone.matched,
    );
  }

  static UserTone? _toneOf(String? name) {
    if (name == null) return null;
    for (final t in UserTone.values) {
      if (t.name == name) return t;
    }
    return null;
  }
}

/// Resulta ng [EmotionFusion.fuse].
class EmotionRead {
  const EmotionRead({
    required this.topic,
    required this.userTone,
    required this.intensity,
    required this.toneFromTopic,
    required this.zoeMood,
    required this.moodIntensity,
    this.style,
    this.nickname,
    this.stressHelp,
    this.matched = const [],
  });

  /// Topic (null = hindi sigurado / wala).
  final String? topic;

  /// Tono ng user para sa `user_tone` ng linya.
  final UserTone userTone;

  /// 0 = neutral, 1–3 = lakas.
  final int intensity;

  /// true = galing sa `TopicRules.defaultTone` (neutral ang ToneDetector).
  final bool toneFromTopic;

  /// Mood ni Zoe para sa pagpili ng linya (`zoe_mood`).
  final MoodState zoeMood;

  /// 0–3, gaya ng ZoeMood.intensity.
  final int moodIntensity;

  final TalkStyle? style;
  final String? nickname;

  /// Para sa HopeFlow: may laman → laktawan ang ask step (decision 2).
  final StressHelp? stressHelp;

  /// Mga salitang tumama sa ToneDetector (debug / Developer › 20).
  final List<String> matched;

  bool get isDown => userTone.isDown;

  /// Mood ni Zoe para sa isang step. Sa `lighten`, gumagaan si Zoe (gentle →
  /// content; H4b: focused → content, proud → happy), pareho ng zoe_mood ng
  /// lighten rows sa zoe_hope.db.
  ///
  /// H5d (kasunod): what_if / worse → gentle · didnt_help → sorry · better →
  /// happy · thanks / reopen → content · more_* / ask_opinion → ang mood ng
  /// topic (focused → content). Pareho ng zoe_mood ng `follow_h5c`.
  MoodState moodFor(String step) {
    switch (step) {
      case 'lighten':
        return switch (zoeMood) {
          MoodState.gentle || MoodState.focused => MoodState.content,
          MoodState.proud => MoodState.happy,
          _ => zoeMood,
        };
      case 'what_if':
      case 'worse':
        return MoodState.gentle;
      case 'didnt_help':
        return MoodState.sorry;
      case 'better':
        return MoodState.happy;
      case 'thanks':
      case 'reopen':
        return MoodState.content;
      case 'more_1':
      case 'more_2':
      case 'more_3':
      case 'ask_opinion':
        return zoeMood == MoodState.focused ? MoodState.content : zoeMood;
      default:
        return zoeMood;
    }
  }

  /// Tono para sa isang step: ang mga kasunod na may sariling tono sa db
  /// (what_if → worried, better → happy, thanks / reopen → neutral); iba → [userTone].
  UserTone toneFor(String step) => switch (step) {
        'what_if' => UserTone.worried,
        'better' => UserTone.happy,
        'thanks' || 'reopen' => UserTone.neutral,
        _ => userTone,
      };

  /// HopeQuery para sa [step] ng topic na ito (slot = `topic.step`, hal.
  /// `comeback.ack`, H3b: `overwhelmed.action_done.task`). null kapag walang
  /// topic. [lighten] = pinili ng user ang 😄 Pampagaan (mas maluwag ang biro,
  /// Character Bible §3). [blockedActions] = H3b, mga alok na hindi pwede.
  /// [slotTopic] = H5d, ibang topic sa slot (ang `more_3` ay `any.more_3` lang).
  HopeQuery? query(
    String step, {
    required ZoeLanguage lang,
    bool lighten = false,
    String? item,
    bool remember = true,
    Set<String> blockedActions = const {},
    String? slotTopic,
  }) {
    final t = slotTopic ?? topic;
    if (t == null) return null;
    return HopeQuery(
      section: 'topic',
      slot: '$t.$step',
      lang: lang,
      style: style,
      mood: moodFor(step),
      tone: toneFor(step),
      name: nickname,
      item: item,
      humor: HopeQuery.humorFor(userTone, userAsked: lighten || step == 'lighten'),
      remember: remember,
      blockedActions: blockedActions,
    );
  }

  /// Isang linya para sa Developer › 20 (Flow preview).
  String get debug => 'topic=${topic ?? '-'} · tone=${userTone.name}/$intensity'
      '${toneFromTopic ? ' (topic)' : ''} · zoe=${zoeMood.name}/$moodIntensity'
      ' · style=${style?.value ?? 'default'} · name=${nickname ?? '-'}'
      ' · help=${stressHelp?.value ?? '-'}';

  @override
  String toString() => 'EmotionRead($debug)';
}