import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/ai/parser/small_talk.dart';
import 'package:zoe_remind/ai/parser/text_normalizer.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/memory_rules.dart';
import 'package:zoe_remind/memory/plan_rules.dart';
import 'package:zoe_remind/rag/search_scope.dart';

/// Saan pupunta ang mensahe (pagkatapos ng CrisisGuard at math).
enum ZoeRoute {
  /// "patayin mo ang alarm" → tulong.
  stopAlarm,

  /// "salamat", "ty", "thank you zoe".
  thanks,

  /// "tandaan mo na mas gusto ko…" / "call me AC" → memory card.
  memory,

  /// Hindi malinaw na utos → "Reminder ba 'to, task, o note?"
  askKind,

  /// "pagod na ako", "yay natapos ko!" → script para sa nararamdaman.
  feeling,

  /// P2: balak na may kailan, nakakalat sa kuwento ("gusto ko puntahan yun
  /// bukas", "I need to do groceries tomorrow") → kusang natatandaan.
  plan,

  /// Malinaw na utos → card (o tanong ng oras / title).
  reminder,
  task,
  note,

  /// Tanong tungkol sa na-save ("ano wifi password ko?") → RAG.
  /// R4: pati "may reminder ba ako tungkol sa dentist?" (reminders + tasks).
  search,

  /// "ano gagawin ko today?", "busy ba ako bukas?", "ano mga reminders ko bukas?"
  today,

  /// "ano natapos ko kahapon?"
  done,

  /// "ano na-miss ko?"
  missed,

  /// "hi", "gm", "kumusta", "wassup", "sino ka?", "good night" (tingnan ang [ChatRoute.talk])
  greeting,

  /// Walang tumamang rule → IntentRules.isFeeling (malasakit) o si Qwen.
  unknown,
}

/// Desisyon ng router para sa isang mensahe.
class ChatRoute {
  const ChatRoute(
    this.route,
    this.intent,
    this.tone, {
    this.memoryChip = false,
    this.talk,
    this.learned = false,
    this.sure = true,
  });

  final ZoeRoute route;

  /// Ang hula ng IntentRules (para sa [ChatPreviewBrain] _answer).
  final ZoeIntent intent;

  /// Nararamdaman ng user (pagod → "isa-isa lang tayo" bago ang card).
  final UserTone tone;

  /// [ZoeRoute.askKind]: may 💜 Tandaan chip ba?
  final bool memoryChip;

  /// [ZoeRoute.greeting]: anong klaseng small talk ("kumusta ka?" → howAreYou).
  /// null = karaniwang bati galing sa IntentRules.
  final SmallTalk? talk;

  /// P1: [ZoeRoute.memory] na natutunan nang kusa ("ayoko ng maagang meeting",
  /// walang "tandaan mo") → maikling "Noted 💜". OFF ang memory → gaya ng dati.
  final bool learned;

  /// Sigurado ba ang IntentRules ([IntentMatch.sure])? Para sa P1 / P2: kapag
  /// hindi pala gusto / balak (o OFF ang memory), babalik sa dating daan
  /// (hindi sigurado na reminder / task → "Reminder ba 'to, task, o note?").
  final bool sure;

  @override
  String toString() => 'ChatRoute($route, $intent, $tone, memoryChip: $memoryChip, talk: $talk'
      '${learned ? ', learned' : ''}${sure ? '' : ', unsure'})';
}

/// Ang pagkakasunod ng desisyon ng Zoe Chat — PURE (walang database, walang model).
///
///   1. stopAlarm   "patayin mo ang alarm"
///   2. thanks      walang ibang intent + "salamat / thank"
///   2b. memory     Level 3: nickname / style / stress help / (tandaan +) win, routine
///   2c. greeting   small talk LANG ang buong mensahe ("wassup", "kumusta ka?",
///                  "sino ka?", "good night", "bye") — may iba pa → tuloy sa baba
///   3. memory      "tandaan mo / remember / call me…" + tungkol sa iyo, walang oras
///                  (may "remind" din → askKind na may 💜 Tandaan)
///   3b. memory     P1: gusto / ayaw nang walang "tandaan mo" ("ayoko ng maagang
///                  meeting", "I hate long meetings") — hindi kapag pagod / malungkot,
///                  tanong, o malinaw na utos ([ChatRoute.learned])
///   3c. plan       P2: balak + kailan sa usapan ("gusto ko puntahan yun bukas",
///                  "kailangan kong magbayad ng kuryente sa Sabado") — hindi kapag
///                  pagod / malungkot o malinaw na utos ("remind me…" → reminder)
///   4. feeling     nararamdaman + walang utos (o bati lang, o pahayag na
///                  "natapos ko lahat!" / "ang saya ko today" — hindi tanong)
///   5. askKind     hindi sigurado ang reminder / task ("meeting 3pm bukas")
///                  (pagod + "kailangan kong…" → feeling, hindi tanong)
///   6. intent      malinaw na utos / tanong → card o sagot
///      R4: tanong tungkol sa reminder / task NA MAY PAKSA
///      ("may reminder ba ako tungkol sa dentist?", "may task ba akong
///      maglinis ng kwarto?") → search, hindi schedule. Walang paksa
///      ("ano mga reminders ko bukas?") → schedule pa rin.
///
/// Ginagamit ng [ChatPreviewBrain.reply], at ng phrase-bank test
/// (`flutter test test/ai/phrase_bank_test.dart`) — kaya iisa ang patakaran.
class ChatRouter {
  ChatRouter._();

  /// Text-speak → buong salita, maliit na titik, isang space lang.
  static String clean(String text) =>
      TextNormalizer.normalize(text).toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Ano ang nararamdaman ng user sa mensaheng ito?
  /// Ang "happy" sa tanong ("nice ba yung movie?") ay hindi binibilang.
  static UserTone toneOf(String text) {
    final tone = ToneDetector.detect(text).tone;
    if (tone == UserTone.happy && text.trim().endsWith('?')) return UserTone.neutral;
    return tone;
  }

  static bool _isCreate(ZoeIntent i) =>
      i == ZoeIntent.createReminder || i == ZoeIntent.createTask || i == ZoeIntent.createNote;

  static ChatRoute of(String text) {
    final lower = clean(text);
    final tone = toneOf(text);

    if (IntentRules.isStopAlarm(lower)) {
      return ChatRoute(ZoeRoute.stopAlarm, ZoeIntent.unknown, tone);
    }

    final match = IntentRules.matchFull(lower);
    final intent = match.intent;

    // Level 3 Companion memory (bago ang thanks / feeling / intent):
    //   "call me AC", "diretsuhin mo lang ako", "be gentle with me",
    //   "kapag stressed ako, makinig ka muna" → memory card (kahit walang "tandaan").
    //   "tandaan mo, nakapasa ako…" / "remember, I gym every MWF" → memory card.
    // Tanong ("do you remember that I passed?") → hindi win / routine.
    final trigger = !IntentRules.isQuestion(lower) && MemoryRules.hasTrigger(lower);
    if (CompanionFacts.isStatement(lower, hasTrigger: trigger)) {
      return ChatRoute(ZoeRoute.memory, intent, tone);
    }

    if (intent == ZoeIntent.unknown && (lower.contains('salamat') || lower.contains('thank'))) {
      return ChatRoute(ZoeRoute.thanks, intent, tone);
    }

    // Small talk: "wassup zoe", "kumusta ka?", "tao ka ba?", "good night".
    // Buong mensahe lang — "hi zoe, ano gagawin ko?" ay hindi small talk.
    final talk = SmallTalkRules.read(lower);
    if (talk != null) {
      return ChatRoute(ZoeRoute.greeting, ZoeIntent.greeting, tone, talk: talk);
    }

    // Memory bago ang intent: ang "reminders" sa "gusto ko ng morning reminders"
    // ay tatama sa reminder rule. Tanong ("do you remember…?") → hindi.
    if (intent != ZoeIntent.searchNotes && MemoryRules.isRememberAboutMe(lower)) {
      if (MemoryRules.mentionsReminder(lower)) {
        return ChatRoute(ZoeRoute.askKind, intent, tone, memoryChip: true);
      }
      return ChatRoute(ZoeRoute.memory, intent, tone);
    }

    // P1 / P2: usapan lang (hindi malinaw na utos / tanong tungkol sa listahan).
    final question = IntentRules.isQuestion(lower);
    final loose = intent == ZoeIntent.unknown ||
        intent == ZoeIntent.greeting ||
        (!match.sure && _isCreate(intent)) ||
        (!question &&
            (intent == ZoeIntent.getToday ||
                intent == ZoeIntent.getDone ||
                intent == ZoeIntent.getMissed));

    // P1: "ayoko ng maagang meeting", "gusto ko ng kape sa umaga" → kusang
    // natatandaan. Pagod / malungkot ("I hate Mondays, pagod na ako") → hindi.
    if (loose && !tone.isDown && MemoryRules.isPreference(lower)) {
      return ChatRoute(ZoeRoute.memory, intent, tone,
          learned: true, sure: match.sure, memoryChip: MemoryRules.hasTrigger(lower));
    }

    // P2: "gusto ko puntahan yun bukas", "I need to do groceries tomorrow" →
    // kusang natatandaan (PlanRules: balak ng user + kailan, hindi tanong /
    // kung / nakaraan / tungkol sa iba). Pagod / malungkot → feeling muna.
    if (loose && !tone.isDown && PlanRules.matches(lower)) {
      return ChatRoute(ZoeRoute.plan, intent, tone,
          sure: match.sure, memoryChip: MemoryRules.hasTrigger(lower));
    }

    final feeling = ZoeLines.situationForTone(tone) != null;
    // "yay natapos ko lahat!", "ang saya ko today", "grabe pagod ko ngayon" →
    // pahayag ng nararamdaman (hindi tanong) → feeling, hindi listahan.
    final story = !IntentRules.isQuestion(lower) &&
        (intent == ZoeIntent.getToday || intent == ZoeIntent.getDone || intent == ZoeIntent.getMissed);
    if (feeling &&
        (intent == ZoeIntent.unknown || intent == ZoeIntent.greeting || story)) {
      return ChatRoute(ZoeRoute.feeling, intent, tone);
    }

    if (!match.sure && _isCreate(intent)) {
      // "pagod na ako, kailangan ko pang tapusin to" → nagkukuwento, hindi utos.
      if (feeling && tone.isDown) return ChatRoute(ZoeRoute.feeling, intent, tone);
      return ChatRoute(ZoeRoute.askKind, intent, tone, memoryChip: MemoryRules.hasTrigger(lower));
    }

    // R4: "may reminder ba ako tungkol sa dentist?" → hanapin ang reminder,
    // hindi ang schedule ngayong araw. (SearchScope.asksAboutItem: may
    // salitang reminder / task + may paksa na hindi oras / listahan.)
    if (intent == ZoeIntent.getToday &&
        IntentRules.isQuestion(lower) &&
        SearchScope.asksAboutItem(lower)) {
      return ChatRoute(ZoeRoute.search, ZoeIntent.searchNotes, tone);
    }

    final route = switch (intent) {
      ZoeIntent.createReminder => ZoeRoute.reminder,
      ZoeIntent.createTask => ZoeRoute.task,
      ZoeIntent.createNote => ZoeRoute.note,
      ZoeIntent.searchNotes => ZoeRoute.search,
      ZoeIntent.getToday => ZoeRoute.today,
      ZoeIntent.getDone => ZoeRoute.done,
      ZoeIntent.getMissed => ZoeRoute.missed,
      ZoeIntent.greeting => ZoeRoute.greeting,
      ZoeIntent.unknown => ZoeRoute.unknown,
    };
    return ChatRoute(route, intent, tone);
  }
}