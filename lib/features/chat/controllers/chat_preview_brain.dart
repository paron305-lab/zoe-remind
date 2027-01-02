import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/ai/hope/daily_lines.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_remix.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/mood_matrix.dart';
import 'package:zoe_remind/ai/hope/small_talk_lines.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_answer.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_follow.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_misses.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_parts.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_reply.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_search.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_vectors.dart';
import 'package:zoe_remind/ai/math/math_solver.dart';
import 'package:zoe_remind/ai/parser/casual_rules.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/parser/hard_news.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/ai/parser/language_detector.dart';
import 'package:zoe_remind/ai/parser/loss_rules.dart';
import 'package:zoe_remind/ai/parser/repair_rules.dart';
import 'package:zoe_remind/ai/parser/repeat_parser.dart';
import 'package:zoe_remind/ai/parser/small_talk.dart';
import 'package:zoe_remind/ai/parser/text_normalizer.dart';
import 'package:zoe_remind/ai/parser/title_cleaner.dart';
import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/ai/safety/crisis_check.dart';
import 'package:zoe_remind/ai/safety/first_aid.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart' show HopeCheck;
import 'package:zoe_remind/ai/speak/speak_gate.dart';
import 'package:zoe_remind/ai/speak/talk_turns.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/models/note.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/models/reminder.dart' show ReminderRepeat;
import 'package:zoe_remind/database/models/reminder_occurrence.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/memory_repository.dart';
import 'package:zoe_remind/database/repositories/plan_repository.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/controllers/context_replies.dart';
import 'package:zoe_remind/features/chat/controllers/daily_companion.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/controllers/mood_controller.dart';
import 'package:zoe_remind/features/companion/controllers/mood_log.dart';
import 'package:zoe_remind/features/companion/controllers/mood_now.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/mood_week.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/features/reminders/models/reminder_status.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/memory/episode_rules.dart';
import 'package:zoe_remind/memory/habit_rules.dart';
import 'package:zoe_remind/memory/memory_recall.dart';
import 'package:zoe_remind/memory/memory_rules.dart';
import 'package:zoe_remind/memory/plan_nudger.dart';
import 'package:zoe_remind/memory/plan_rules.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';
import 'package:zoe_remind/rag/history_query.dart';
import 'package:zoe_remind/rag/rag_learning.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/rag_session.dart';
import 'package:zoe_remind/rag/retriever.dart';
import 'package:zoe_remind/rag/search_misses.dart';
import 'package:zoe_remind/rag/snippet.dart';

/// Utak ng Zoe Chat (hybrid): code muna, si Qwen kapag hindi sigurado ang code.
///
///   0. CrisisGuard (code) → laging una; hindi dumadaan kay Qwen kailanman.
///      H6a: hindi malinaw ("I can't live without him", "hindi ko kayang
///      mabuhay nang wala siya") → [CrisisCheck]: tanong muna nang diretso
///      [💜 Oo] [Hindi] → oo / hindi alam = crisis line · hindi = malasakit.
///   H6b: tanong ng kaalaman (route unknown, hindi malungkot) → Zoe Knowledge
///      (zoe_knowledge.db): sigurado → 📚 card · hindi sigurado → "Baka ito…" ·
///      wala → "Wala pa akong alam diyan." (walang imbento, walang Qwen).
///      "dagdag pa" / "bakit?" / "kailan?" → follow-up. Wala sa notes → Knowledge.
///      Math: [MathSolver] (PEMDAS, fraction, 2x + 3 = 11, x² - 5x + 6 = 0) — code.
///   1. ToneDetector (code) → binabasa ang nararamdaman ng user; ipinapasa
///                            sa MoodController (pagod → gentle si Zoe).
///   2. IntentRules (code) → agad ang sagot, gumagana kahit walang model.
///   3. Walang tumamang rule? → tinatanong si Qwen kung anong INTENT (label lang).
///      B6: may kasamang detalye ang label — mga salitang hahanapin
///      ("search_notes | gamot, mama") o saklaw ("get_missed | last 3 days").
///      Code (ZoeLabel) ang nagsasala: salitang wala sa mensahe → tapon.
///   4. Date, time, title → laging code ang kumukuha (hindi si Qwen).
///   5. Lahat ng write    → confirmation card; walang nase-save hangga't
///                          hindi pinipindot ng user ang Accept.
///   6. Ang mga salita ni Zoe ay galing sa ZoeLines (code), hindi kay Qwen,
///      at pinipili ayon sa mood ni Zoe (gentle / proud / sleepy…).
///      Z2 (Zoe Plus 2B lang): sa nararamdaman ("pagod na ako, may meeting pa
///      bukas") at sa hindi alam ng code, si Qwen ang gumagawa ng sariling
///      sagot mula sa Context Pack ([ZoeSpeaker]). Sandbox (ReplyChecker) ang
///      may huling salita: imbento / mapanganib / timeout → ang script line
///      pa rin. Lite / walang model → script line (gaya ng dati).
///   7. Mood log (Level 2): binibilang ang tone (hindi ang mensahe) sa
///      huling 7 araw. Kapag 3+ araw nang pagod / stressed, minsan isang araw
///      sasabihin ni Zoe: "Mukhang busy ang linggo mo…" bago ang feeling script.
///   8. Mga tanong tungkol sa nakaraan ("ano na-miss ko?", "ano ginawa ko
///      kahapon?") → binabasa ang HISTORY tables (reminder_occurrences,
///      task_history, completion_history), hindi ang kasalukuyang estado.
///      Dito rin babasa ang RAG / Memory Engine.
///      Saklaw (B4): "last week", "this month", "noong Lunes", "huling 3 araw"
///      → HistoryQuery.
///   9. RAG (Phase B): "ano wifi password ko?" → Retriever (FTS4 sa notes +
///      memories). Ang sagot ay ang note / memory MISMO + ang mga source
///      ("📝 Galing sa notes mo" + hanggang 3 note). Walang iniimbento si Zoe.
///      R4: pati reminders + tasks — "may reminder ba ako tungkol sa dentist?"
///      → "May reminder ka: Dentist appointment — Dec 3, 3:00 PM". Ang mga
///      source ay naka-grupo ayon sa uri (⏰ reminders, ✅ tasks, 📝 notes…).
///      R5: follow-up pagkatapos ng sagot (RagSession, RAM lang):
///        "eh kay papa?" → "gamot papa" · "yung isa pa" → susunod na nahanap
///        "hindi yan" → iba na lang / tapat na "wala na" · "buksan mo" → bubuksan
///        "oo" / "yan nga" → "Ayun! 👍".
///      R6: natututo sa phone (RagLearning → search_log, learned_terms,
///        search_feedback): bawat paghahanap ay itinatala; "oo" / "buksan mo" /
///        pinindot = tama, "hindi yan" = mali (maliit na boost sa susunod);
///        pumalya → nag-rephrase → tumama = natututong salita ("net" ↔ "wifi",
///        ginagamit pagkatapos ng 2 beses). Memory na nagamit → +1 use_count.
///  10. Memories (B5): "tandaan mo na mas gusto ko ng morning reminders" →
///      memory card (Accept muna). OFF ang long-term memory → note card na lang.
///      Data ("tandaan mo, wifi password ay…") → note pa rin (MemoryRules).
///  10b. P1: gusto / ayaw nang walang "tandaan mo" ("ayoko ng maagang meeting",
///      "I hate long meetings", "gusto ko ng kape sa umaga") → kusang memory,
///      maikling "Noted 💜" (walang card). OFF → gaya ng dati.
///  10c. P2: balak + kailan sa usapan ("gusto ko puntahan yun bukas", "I need to
///      do groceries tomorrow") → kusang plan (ang controller ang nagse-save),
///      maikling "Sige, ipapaalala ko bukas…" + [⏰ Gawing reminder] [✅ Gawing task]
///      [✖ Huwag na]. OFF ang memory / hindi pala balak → gaya ng dati.
///  10d. P3: paalala ng balak sa chat ([nudgeEntries]; ang controller ang
///      tumatawag pagbukas ng chat / pagkatapos ng sagot) + kasama ang mga
///      balak sa "ano plano ko bukas?".
///  10e. Z4b: "ano pinag-usapan natin kahapon / last week?" → buod ng usapan
///      (episodes) — code lang, Lite at Plus ([EpisodeRecall]). Ngayong araw →
///      ginagawa on the fly mula sa mga mensahe ngayon (hindi sine-save).
///      Z4d: lumang saklaw → kasama ang weekly roll-up.
///  11. Tanong muna (phrase bank): kapag HINDI malinaw na utos
///      ("meeting kay boss 3pm bukas", "kailangan kong magbayad…", "task",
///      "remember… i love to remind about…", hula ni Qwen) → hindi agad card:
///      "Reminder ba 'to, task, o note?" [⏰ Reminder] [✅ Task] [📝 Note] [✖ Wala].
///      Malinaw na utos ("remind me…", "add task…", "i-note mo…") → card agad.
///      Text-speak ("pls rmnd me 2mrw 8am") → TextNormalizer muna.
///
/// Level 3 Companion memory (galing sa memories, sinabi / kinumpirma ng user):
///   "call me AC"                 → memory card "Call me AC" → bati: "Hi, AC!"
///   "diretsuhin mo lang ako"     → maikli ang mga linya, walang "isa-isa lang tayo"
///   "malambing ka sa akin"       → mas malambot ang mga linya
///   "kapag stressed ako, makinig ka muna" → sa susunod na stressed: makikinig
///   Wala pang stress help + down ang user → isang beses lang magtatanong:
///   "Kapag stressed ka, ano'ng nakakatulong?" [🎧 Makinig] [💡 Payo] [😄 Pampagaan] [✖ Huwag na]
///
/// ZoeHope H2c (HopeFlow, script lang — [HopeChat]): sa `feeling` / `unknown`
/// (bago ang Qwen label), tungkol sa user mismo, sa 5 topic ng Wave 1:
///   "ang dami kong gagawin, di ko alam uunahin" → ack + "Ano'ng mas kailangan mo…?"
///   [🎧 Kwento] [💡 Plano] [😄 Pampagaan] → listen / advice / lighten → close.
///   H3b: pagkatapos ng 💡 Plano → alok [✅ Gawing task] [🪜 Hatiin] [⏰ …] [✖] →
///   tanong ng item / pili ng task / oras → card (Accept sa controller) →
///   [hopeCardDone] (done / skip line).
///   May stressHelp na → ack + iyon agad. Hindi sigurado → "Tungkol ba 'to sa
///   [X] o sa [Y]?" [X] [Y] [Iba pa]; Iba pa / walang kandidato → lumang script.
///   Utos sa gitna → card (naka-pause ang usapan). Crisis / HarmGuard → reset.
///   H3c (Zoe Plus lang — [_hopeQwen]): ang choice line (listen / advice /
///   lighten) o close line → hinihintay ang remix ni Qwen ([ZoeSpeaker.remix],
///   pack = [ContextPack.forHope]); hindi umabot → script. Steps card → 3 hakbang
///   ni Qwen ([ZoeSpeaker.steps]) o template. Lite → script lang.
///   Polish 2: ISANG sagot lang — walang pinapalitan pagkatapos ([SpeakGate]).
///
/// chat-2 — Qwen + huling palitan (Zoe Plus; Lite → nakasulat na linya):
///   ordinaryong usapan ("I just got home", "ano sa tingin mo?")
///     → huling palitan + Context Pack → Qwen (hanggang [InferenceConfig.talkTimeout]);
///   "what do you mean?" / "hindi yan" → parehong daan, may [TalkTask];
///   damdamin → ang linya ng ZoeHope pa rin (pati ang ack), sinasabi ni Qwen.
///   Isang tawag lang kay Qwen bawat mensahe: tinatanong lang siya kung ANO ang
///   gusto ng user kapag may palatandaan ([IntentClassifier.worthAsking]).
///   Hindi kailanman kay Qwen: emergency, first aid, pagkawala, math, petsa,
///   oras, laman ng notes.
///
/// H5d follow-ups + Mood matrix ([_moodReply], [HopeChat.onMood]):
///   Pagkatapos ng listen / advice / lighten → "ganun pa rin" (iba naman),
///   "okay na ako", "paano kung…", "ano sa tingin mo?", "salamat"… (HopeFlow).
///   May nararamdaman pero walang topic ("ang pangit ng araw ko", "umiiyak
///   ako", "miss ko na si mama", "bored ako", 2 AM na "di ako makatulog") →
///   linya ng Mood matrix ayon sa mood ni Zoe BAGO ang mensahe, imbes na ang
///   9 na lumang feeling script (na huling sandalan na lang). Plus → si Qwen pa
///   rin ang nagsasalita kung pasado sa Sandbox, maliban sa sensitibo
///   ([MoodSituation.scriptOnly]).
///   3+ araw nang mabigat → down_streak (imbes na "Mukhang busy ang linggo mo").
///
/// H5e natututo: ang mga bubble na galing sa zoe_hope.db (HopeFlow, Mood matrix,
/// small talk) ay may [TextEntry.line] → 👍 / 👎 kahit sa Lite. Naiiwan ito sa
/// remix ni Qwen para mabilang kung aling tulong ang nagustuhan ([lineLiked]).
///
/// H4d Daily companion ([DailyCompanion]): bati ("hi", "good morning", "musta")
/// o unang bukas ng chat sa isang window ([dailyOnOpen]) → daily line ayon sa
/// oras / araw / holiday / mood ni Zoe (+ agenda: "May 2 reminders at 3 tasks
/// ka today"). Isa lang bawat window; nakita na → dating bati. "umuulan dito" /
/// "ang init" → linya ng panahon (laging sumasagot). Script lang (walang Qwen).
///
/// Small talk (buong mensahe lang): "wassup" → bati; "kumusta ka?" → "Okay naman
/// ako! Ikaw?"; "sino ka?" / "tao ka ba?" → tapat na AI si Zoe; "good night",
/// "bye", "ang galing mo", "love you zoe" (hindi romantic), "bored ako".
///
/// Nararamdaman (2c):
///   "pagod na ako"              → feelingTired script, magiging gentle si Zoe
///   "hi zoe, stressed ako"      → feelingStressed (hindi na bati)
///   "stressed na ako, remind me bukas 8am mag-review"
///                               → "Sige, isa-isa lang tayo." + reminder card
///   "yay natapos ko lahat!"     → masaya si Zoe (UserPositive)
///
/// Subukan (may keyword → code):
///   "Zoe, remind me tomorrow at 7 PM to review my thesis"
///   "pa remind ako ng feb 12 2028 mga 9am kakain ako"
///   "add task buy groceries on Saturday"
///   "i-note mo: wifi password ng office ay zoe123"
///   "ano gagawin ko today?" · "ano ginawa ko kahapon?" · "ano na-miss ko?"
///   "ano locker code ko?"                 → hinahanap sa Notes (code)
///   "89+9"                                → code ang nagko-compute, hindi si Qwen
/// Subukan (walang salitang "remind/task/note" pero code pa rin → agad):
///   "gisingin mo ako bukas ng 5:30am" · "kailangan kong magbayad ng kuryente"
///   "tandaan mo, ang wifi password sa bahay ay zoe2026" · "busy ba ako bukas?"
/// Subukan (walang tumamang rule → Qwen, ilang segundo):
///   "sino ang presidente ng Pilipinas?" · "ang ganda ng panahon"
///   "test error"                          → error state + Retry
class ChatPreviewBrain {
  ChatPreviewBrain({
    ReminderRepository? reminders,
    TaskRepository? tasks,
    Retriever? retriever,
    Future<bool> Function()? memoryOn,
    IntentClassifier? classifier,
    MoodState Function()? mood,
    String Function()? moodReason,
    Future<DateTime?> Function(DateTime before)? lastSeen,
    void Function(ZoeEvent event)? onMoodEvent,
    void Function(UserTone tone)? onTone,
    Future<WeekVibe?> Function(UserTone tone)? weekNote,
    DateTime Function()? clock,
    Future<Map<int, DateTime>> Function()? activeAlarms,
    Future<CompanionProfile> Function()? profile,
    Future<bool> Function()? helpAsked,
    Future<void> Function()? markHelpAsked,
    Future<List<String>> Function()? memories,
    RagLearning? learning,
    Future<List<Plan>> Function(DateTime day)? plansOn,
    ZoeSpeaker? speaker,
    Future<ContextPack> Function(String message)? pack,
    Future<List<Episode>> Function(String fromDay, String toDay)? episodesBetween,
    Future<List<Episode>> Function(String fromDay, String toDay)? weeksBetween,
    Future<List<String>> Function(String day)? userTextsOn,
    HopeChat? hope,
    Future<HopeLine?> Function(HopeQuery q)? talkPick,
    DailyCompanion? daily,
    KnowledgeRepo? knowledge,
    KnowledgeVectors? knowledgeVectors,
    SpeakGate? gate,
    bool knowledgeQwen = InferenceConfig.knowledgeQwen,
  })  : _knowledgeQwen = knowledgeQwen,
        // Polish 2: ang app → iisang gate; test → sariling gate.
        _gate = gate ?? (speaker == null && retriever == null ? SpeakGate.instance : SpeakGate()),
        _reminders = reminders ?? ReminderRepository(),
        _tasks = tasks ?? TaskRepository(),
        _retriever = retriever ?? Retriever(),
        // R6: ang app → RagLearning.instance. Fake na Retriever (test) → ang
        // learning nito, o wala.
        _learning = learning ??
            (retriever == null ? RagLearning.instance : (retriever.learning ?? RagLearning.disabled)),
        _memoryOn = memoryOn ?? SettingsRepository().isLongTermMemoryOn,
        _classifier = classifier ?? IntentClassifier(limit: InferenceConfig.labelTimeout),
        _moodOf = mood ?? (() => MoodNow.current),
        // H5d: bakit iyon ang mood + kailan huling nag-chat (Mood matrix).
        _moodReasonOf = moodReason ?? (mood == null ? () => MoodNow.currentReason : () => ''),
        _lastSeen = lastSeen ??
            (retriever == null && classifier == null
                ? ChatHistoryRepository().lastUserAt
                : (_) async => null),
        _report = onMoodEvent ?? MoodController.instance.add,
        _logTone = onTone ?? MoodLog.instance.record,
        _weekNote = weekNote ?? MoodLog.instance.noteFor,
        _clock = clock ?? DateTime.now,
        _activeAlarms = activeAlarms ?? ReminderAlarmService.instance.activeAlarmOccurrences,
        _profileOf = profile ?? MemoryRepository().profile,
        _helpAsked = helpAsked ??
            (() async => await SettingsRepository().getValue(helpAskedKey) == 'true'),
        _markHelpAsked = markHelpAsked ?? (() => SettingsRepository().setValue(helpAskedKey, 'true')),
        _memoriesOf = memories ??
            (() async => [for (final m in await MemoryRepository().getAll()) m.content]),
        _plansOn = plansOn ?? ((day) => PlanRepository().forDay(day)),
        // Z2: ang app → ZoeSpeaker.instance (Plus lang). Fake na Retriever
        // (test) → hindi nagsasalita si Qwen, maliban kung ipinasa.
        _speaker = speaker ?? (retriever == null ? ZoeSpeaker.instance : ZoeSpeaker.off),
        _packOf = pack ?? ((m) => ContextPackBuilder().build(m)),
        _episodesBetween = episodesBetween ?? ((a, b) => EpisodeRepository().between(a, b)),
        _weeksBetween = weeksBetween ?? ((a, b) => EpisodeRepository().weeksBetween(a, b)),
        _userTextsOn = userTextsOn ?? _userTextsFromHistory,
        // H2c: ang app (walang ipinasang retriever / classifier) →
        // HopeChat.app() (zoe_hope.db). Lahat ng lumang test ay may sariling
        // classifier → walang HopeFlow, maliban kung ipinasa (hope_chat_test).
        _hope = hope ?? (retriever == null && classifier == null ? HopeChat.app() : null),
        // H4c: ang app → zoe_hope.db (section smalltalk). Mga lumang test
        // (may sariling retriever / classifier) → SmallTalkLines.fallback.
        _talkPick = talkPick ??
            (retriever == null && classifier == null ? HopeRepo.instance.pick : null),
        // H4d: ang app → DailyCompanion.app() (settings + reminders + tasks +
        // zoe_hope.db). Mga lumang test → walang daily line (dating bati).
        _daily = daily ?? (retriever == null && classifier == null ? DailyCompanion.app() : null),
        // H6b: ang app → zoe_knowledge.db. Mga lumang test → walang Knowledge
        // (maliban kung ipinasa — knowledge_chat_test).
        _knowledge = knowledge ?? (retriever == null && classifier == null ? KnowledgeRepo.instance : null),
        _vectors = knowledgeVectors ?? (retriever == null && classifier == null ? KnowledgeVectors.instance : null);

  /// Settings key: naitanong na ba ang "Kapag stressed ka, ano'ng nakakatulong?"
  /// (Binubura ng "Burahin lahat".)
  static const helpAskedKey = 'companion_help_asked';

  /// true = gumagana ang chat (keywords) kahit walang naka-download na model.
  static const enabled = true;

  final ReminderRepository _reminders;
  final TaskRepository _tasks;

  /// H6b: Zoe Knowledge (null = wala; mga lumang test).
  final KnowledgeRepo? _knowledge;

  /// Polish 2b: Knowledge ayon sa kahulugan (e5). null = salita lang (mga test).
  final KnowledgeVectors? _vectors;

  /// H6b: huling sagot ng Knowledge — para sa "dagdag pa", "bakit?", "kailan?".
  /// `told` = nasa sagot na ang "Dagdag pa" ng entry (hindi na uulitin).
  ({KnowledgeItem item, DateTime at, String question, bool told})? _know;

  /// RAG: hinahanap ang sagot sa notes + memories.
  final Retriever _retriever;

  /// R6: natututo sa phone (search_log, natutunang salita, feedback).
  final RagLearning _learning;

  /// ON ba ang long-term memory? OFF → hindi binabasa / sine-save ang memories.
  final Future<bool> Function() _memoryOn;
  final IntentClassifier _classifier;

  /// Mood ni Zoe ngayon (para sa salita). Sa test: pwedeng ipasa.
  final MoodState Function() _moodOf;

  /// H5d: ZoeMood.reason ngayon ('overdue:3', 'all_done', 'user_down'…).
  final String Function() _moodReasonOf;

  /// H5d: huling mensahe ng user bago ang isang oras (back_after_gone).
  final Future<DateTime?> Function(DateTime before) _lastSeen;

  /// Saan ipapasa ang event (UserFeelsDown, UserPositive). Default: MoodController.
  final void Function(ZoeEvent event) _report;

  /// Saan bibilangin ang tone (mood log, 7 araw). Default: MoodLog.
  final void Function(UserTone tone) _logTone;

  /// May sasabihin ba tungkol sa linggo? (isang beses kada araw). Default: MoodLog.
  final Future<WeekVibe?> Function(UserTone tone) _weekNote;

  /// Oras ngayon. Sa test: pwedeng ipasa ang sariling oras.
  final DateTime Function() _clock;

  /// Mga alarm na naka-snooze / nagri-ring (para hindi agad "Missed").
  /// Default: ReminderAlarmService. Sa test: pwedeng ipasa.
  final Future<Map<int, DateTime>> Function() _activeAlarms;

  /// Level 3: nickname, style, stress help, wins, routines. Default: MemoryRepository.
  final Future<CompanionProfile> Function() _profileOf;

  /// Naitanong na ba ang stress help? Default: settings.
  final Future<bool> Function() _helpAsked;
  final Future<void> Function() _markHelpAsked;

  /// Memory Recall: lahat ng memory (content lang). Default: MemoryRepository.
  final Future<List<String>> Function() _memoriesOf;

  /// P3: mga balak sa isang araw ("ano plano ko bukas?"). Default: PlanRepository.
  final Future<List<Plan>> Function(DateTime day) _plansOn;

  /// Z2: si Qwen na nagsasalita (Plus lang). Default: ZoeSpeaker.instance.
  final ZoeSpeaker _speaker;

  /// Polish 2: hihintayin ba si Qwen, o script agad? Isang sagot lang ang
  /// lumalabas — walang pinapalitan pagkatapos ([SpeakGate]).
  final SpeakGate _gate;

  /// chat-2: ang naka-save na sukat ng bilis (sa app lang; hindi sa test).
  static const gateKey = 'speak_gate';
  Future<void>? _gateLoaded;

  /// chat-2: huling palitan ng mensaheng sinasagot ([LastTurn.turns]).
  List<TalkTurn> _turns = const [];

  /// Polish 2: ipapaliwanag ba ni Qwen ang sagot ng Knowledge ([InferenceConfig.knowledgeQwen]).
  final bool _knowledgeQwen;

  /// Z2: Context Pack para sa mensahe. Default: ContextPackBuilder.
  final Future<ContextPack> Function(String message) _packOf;

  /// Z4b: mga episode mula [fromDay] hanggang bago ang [toDay]. Default: EpisodeRepository.
  final Future<List<Episode>> Function(String fromDay, String toDay) _episodesBetween;

  /// Z4d: mga weekly (roll-up ng lumang araw) sa saklaw. Default: EpisodeRepository.
  final Future<List<Episode>> Function(String fromDay, String toDay) _weeksBetween;

  /// Z4b: mga mensahe ng user sa isang araw ('yyyy-MM-dd'). Default: ChatHistoryRepository.
  final Future<List<String>> Function(String day) _userTextsOn;

  /// H2c: ZoeHope HopeFlow (null = wala — mga lumang test).
  final HopeChat? _hope;

  /// H4c: linya ng small talk mula sa zoe_hope.db (null = fallback lang).
  final Future<HopeLine?> Function(HopeQuery q)? _talkPick;

  /// H4d: daily line + agenda + panahon (null = dating bati lang).
  final DailyCompanion? _daily;

  static Future<List<String>> _userTextsFromHistory(String day) async {
    final d = ZoeDate.parseKey(day);
    final next = ZoeDate.key(DateTime(d.year, d.month, d.day + 1));
    return (await ChatHistoryRepository().userTextsByDay(day, next))[day] ?? const <String>[];
  }

  /// Ang alam ni Zoe tungkol sa user (kinukuha isang beses kada reply).
  CompanionProfile _profile = CompanionProfile.empty;

  /// Ilang beses nang down ang user sa session na ito (para sa winCheer,
  /// tuwing ika-3 lang — hindi sa bawat mensahe).
  int _downReplies = 0;

  /// "ano na-miss ko?" = ilang araw pabalik (kasama ngayon).
  static const missedDays = 7;

  /// R5: ang huling paghahanap (para sa "eh kay papa?", "yung isa pa",
  /// "buksan mo", "hindi yan"). null = walang naunang paghahanap, o may
  /// ibang mensahe na sa pagitan.
  RagSession? _session;

  /// R5: "buksan mo" → ang route na bubuksan ng screen ([takeOpen]).
  String? _openRoute;

  /// H6a: kailan nagtanong si Zoe ng [CrisisCheck.question] (null = walang
  /// hinihintay na sagot). RAM lang.
  DateTime? _checkAt;

  ZoeLanguage _lang = ZoeLanguage.both;

  /// Mood na gagamitin sa sagot na ito (kinukuha isang beses kada reply).
  MoodState _mood = MoodState.content;

  /// H5d: mood ni Zoe at dahilan BAGO ang mensahe (hindi ang gentle na dulot
  /// nito) — dito pumipili ang Mood matrix.
  MoodState _moodBefore = MoodState.content;
  String _moodWhy = '';

  /// true = nasimulan na ang pag-load kay Qwen sa background.
  bool _warmStarted = false;

  /// English → [en], Tagalog / Both → [tl]. (Para sa maliliit na label lang.)
  String _t(String en, String tl) => _lang == ZoeLanguage.english ? en : tl;

  /// Linya ni Zoe mula sa ZoeLines, ayon sa language at mood ni Zoe.
  String _say(ZoeSituation s, [Map<String, String> vars = const {}]) =>
      ZoeLines.pickFor(_lang, s, _mood, vars);

  /// Linya ni Zoe ayon sa Level 3 (nickname + diretso / malambing).
  String _sayFor(CompanionSituation s, {TalkStyle? style, Map<String, String> vars = const {}}) =>
      CompanionLines.pick(_lang, s,
          style: style ?? _profile.style, name: _profile.nickname, vars: vars);

  /// Level 3 profile. Kapag pumalya (o OFF ang long-term memory) → walang alam.
  Future<CompanionProfile> _profileSafe() async {
    try {
      if (!await _memoryOnSafe()) return CompanionProfile.empty;
      return await _profileOf();
    } catch (_) {
      return CompanionProfile.empty;
    }
  }

  /// Ano ang nararamdaman ng user sa mensaheng ito? (Tingnan ang [ChatRouter.toneOf].)
  static UserTone toneOf(String text) => ChatRouter.toneOf(text);

  /// [last] (chat-1) = ang huling palitan, para sa "what do you mean?".
  Future<List<ChatEntry>> reply(String text, ZoeLanguage lang, {LastTurn? last}) async {
    final repairs = _repairs;
    _repairs = 0; // ibabalik ng [_repair] kapag sunod-sunod
    _turns = last?.turns ?? const [];
    _logText = text.length <= 32 ? text : '${text.substring(0, 32)}…';
    _lang = lang;
    _mood = _moodOf();
    _moodBefore = _mood;
    _moodWhy = _moodReasonOf();
    // Text-speak → buong salita ("pls rmnd me 2mrw" → "please remind me tomorrow").
    final lower = ChatRouter.clean(text);

    // Laging una: pananakit sa sarili → nakahandang sagot + hotline.
    // Walang card, walang Qwen, walang ibang rule na makakasapaw,
    // at hindi ito ginagawang mood event.
    if (CrisisGuard.matches(text)) {
      _checkAt = null;
      resetSession();
      resetHope(); // H2c: tapos ang ZoeHope na usapan
      return [
        TextEntry(
          fromZoe: true,
          text: _say(ZoeSituation.crisis, CrisisGuard.lineVars),
        ),
      ];
    }

    // H6a: sagot sa "naiisip mo bang saktan ang sarili mo…?" (type, hindi chip).
    // Ibang mensahe → tapos ang tanong, tuloy ang usapan.
    final asked = _checkAt;
    _checkAt = null;
    if (asked != null && _now().difference(asked) <= CrisisCheck.window) {
      final answer = CrisisCheck.answerOf(text);
      if (answer != null) return [_checkReply(answer)];
    }

    // H6a: hindi malinaw na mabigat ("I can't live without him") → tanong muna.
    if (CrisisCheck.matches(text)) return [_checkAsk(text)];

    if (lower == 'test error') throw StateError('UI preview error');

    // R5: maikling follow-up sa huling paghahanap ("eh kay papa?", "yung isa pa",
    // "buksan mo", "hindi yan"). Isang beses lang ang session: kapag hindi
    // follow-up ang mensaheng ito, nawawala na (ibabalik lang ng bagong search).
    _openRoute = null;
    final session = _session;
    _session = null;
    if (session != null && session.isFresh(_now())) {
      final follow = await _followUp(session, text);
      if (follow != null) return follow;
    }

    // H6b: "dagdag pa" / "bakit?" / "kailan?" pagkatapos ng sagot ng Knowledge.
    final know = _know;
    _know = null;
    if (know != null && _now().difference(know.at) <= KnowledgeFollow.window) {
      final kind = KnowledgeFollow.read(text);
      if (kind != null) return _knowledgeFollow(know, kind);
      // chat-1: "how about korea?" → parehong tanong, bagong paksa.
      final topic = KnowledgeFollow.about(text);
      if (topic != null) {
        for (final q in KnowledgeFollow.swap(know.question, topic)) {
          final r = await _knowledgeReply(q, q.toLowerCase());
          final card = r == null || r.isEmpty ? null : r.first;
          if (card is KnowledgeAnswerEntry && card.uid != know.item.uid) return r!;
        }
      }
    }

    // chat-1: "what do you mean?", "hindi yan", "paki ulit" → balik sa huling
    // sagot. Hindi na napupunta sa comfort o sa Knowledge.
    final repair = RepairRules.read(text);
    if (repair != null) return _repair(repair, last, repairs + 1, know, text);

    // chat-1: "nahiwa ako ng kutsilyo", "how do I treat a cut" → first aid.
    // (Emergency: MedicalGuard sa controller, laging nauuna.)
    final hurt = FirstAid.read(text);
    if (hurt != null) return [await _firstAid(hurt, text)];

    // Level 3: ano'ng alam ni Zoe tungkol sa user + ang mga linya niya.
    _profile = await _profileSafe();
    await CompanionLines.ensureLoaded();

    // chat-1: "can I ask you something?", "do you remember me?" → nakasulat na linya.
    final casual = CasualRules.read(lower);
    if (casual == CasualKind.aboutMe) return [TextEntry(fromZoe: true, text: await _aboutMe())];
    if (casual != null) return [await _casual(casual, text)];

    // Saan pupunta ang mensahe — iisang patakaran (ChatRouter, pure).
    final route = ChatRouter.of(text);
    final tone = route.tone;

    // chat-1: may namatay (tao o alaga) → pakikiramay, walang biro.
    final loss = await _lossReply(text, lower, route);
    if (loss != null) return loss;

    // Nararamdaman ng user → ipaalam sa MoodController (pagod → gentle si Zoe).
    // Ang mensahe ay hindi sine-save dito; ang mood ni Zoe ang nagbabago.
    // Mood log (7 araw): +1 sa bilang ng tone ngayong araw (hindi ang mensahe).
    // OFF sa Settings → walang binibilang. Neutral → wala.
    // Level 3: "kapag stressed ako, makinig ka muna" ay kagustuhan, hindi
    // nararamdaman ngayon → hindi binibilang, hindi nagbabago ang mood.
    // Small talk ("good night", "bored ako") → hindi rin binibilang.
    final aboutMe = route.route == ZoeRoute.memory || route.talk != null;
    if (tone != UserTone.neutral && !aboutMe) _logTone(tone);
    final event = aboutMe ? null : ToneDetector.toMoodEvent(tone);
    if (event != null) {
      _report(event);
      // Ang SAGOT na ito ay ayon na sa bagong mood (hindi na hinihintay ang controller).
      if (tone.isDown) _mood = MoodState.gentle;
    }

    // Math → code ang sumasagot (laging tama), hindi si Qwen.
    final math = _math(lower);
    if (math != null) return [TextEntry(fromZoe: true, text: math)];
    // H6b: PEMDAS, fraction, equation (linear / quadratic), expand — code, eksakto.
    final solved = MathSolver.solve(text);
    if (solved != null) return [TextEntry(fromZoe: true, text: MathSolver.say(solved, _lang))];

    // chat-1: "what day is it today?", "anong oras na?" → code (orasan ng phone).
    final clock = _dateOrTime(lower);
    if (clock != null) return [TextEntry(fromZoe: true, text: clock)];

    // Z4b: "ano pinag-usapan natin kahapon?" → buod ng usapan (episodes).
    if (EpisodeRecall.isAsk(lower)) return [await _episodeAnswer(lower)];

    // H6b: tanong ng kaalaman ("sino si Lapu-Lapu?", "ano ang inflation?") →
    // Zoe Knowledge. Hindi kapag mabigat ang loob (malasakit muna).
    if (route.route == ZoeRoute.unknown && !tone.isDown) {
      final answer = await _knowledgeReply(text, lower);
      if (answer != null) return answer;
    }
    // Polish 2b: "hi zoe, can you tell me what an atom is?" — bati + tanong.
    if (route.route == ZoeRoute.greeting && route.talk == null && !tone.isDown) {
      final rest = text.trim().replaceFirst(_hello, '');
      if (rest != text.trim() && (KnowledgeDetector.read(rest)?.clear ?? false)) {
        final know = await _knowledgeAnswer(rest);
        if (know != null) return [know];
      }
    }

    // H2c: ZoeHope (HopeFlow) — ack → ask → listen / advice / lighten → close.
    // Gate sa loob: feeling / unknown lang (bago ang Qwen label), hindi tungkol
    // sa ibang tao. Utos habang may usapan → null (naka-pause) → dating daan.
    final hope = await _hopeReply(text, lower, route, reported: event != null);
    if (hope != null) return hope;

    return _classic(text, lower, route, reported: event != null);
  }

  // ───────────────────────── chat-1 ─────────────────────────

  static final _clockAsk = RegExp(
    r"^(?:zoe |hi |hey |uy |so |ok )*(?:what(?:'?s| is)? |what |anong |ano (?:ang |na ang |ba ang )?|ano ba |tell me |do you know |alam mo ba (?:kung )?)*(?:the |ang |current )*"
    r'(?:(day|date|araw|petsa)|(time|oras))(?: is it| is today| it is| is it today)?(?: na| ba| po| natin| ngayon| today| now| right now| zoe| please)*[?!. ]*$',
  );

  /// Petsa o oras ngayon, o null. ("araw" / "time" lang na mag-isa → hindi.)
  String? _dateOrTime(String lower) {
    if (!lower.contains(' ')) return null;
    final m = _clockAsk.firstMatch(lower);
    if (m == null) return null;
    final now = _now();
    if (m[2] != null) {
      final t = ZoeDate.prettyTime(TimeOfDay(hour: now.hour, minute: now.minute));
      return _t("It's $t.", '$t na.');
    }
    final d = '${ZoeDate.weekday(now)}, ${ZoeDate.pretty(now)}';
    return _t('Today is $d.', 'Ngayon ay $d.');
  }

  /// "may meeting ako bukas", "I have an exam today" — walang utos, pero
  /// malamang gustong ipaalala → itanong (hindi "Ah, ganun pala").
  static final _eventDay = RegExp(
    r"(?=.*\b(?:today|tonight|tomorrow|bukas|mamaya|mamayang|ngayon|ngayong|next week|this week|later|sa (?:lunes|martes|miyerkules|huwebes|biyernes|sabado|linggo)|on (?:monday|tuesday|wednesday|thursday|friday|saturday|sunday))\b)"
    r"(?=.*\b(?:meeting|appointment|exam|quiz|interview|check-?up|flight|deadline|class|klase|lakad|event|party|birthday|reunion|dentist|doctor|doktor|presentation|defense|submission|bayaran|due)\b)"
    r"(?=.*(?:^may\b|\bmay\b|\bmeron\b|\bi have\b|\bi've got\b|\bi got\b|\bwe have\b|\bthere'?s\b|\bmy\b|\bko\b))",
  );

  /// Ilang sunod-sunod na "huh?" na.
  int _repairs = 0;
  RepairKind? _repairKind;

  /// Kailan huling nagsabi ng pagkawala / mabigat na balita ang user (RAM lang).
  DateTime? _lossAt;
  int _lossTurns = 0;
  ZoeSituation _careMore = ZoeSituation.lossMore;

  static ZoeSituation _casualLine(CasualKind kind) => switch (kind) {
        CasualKind.askMe => ZoeSituation.casualAskMe,
        CasualKind.rememberMe || CasualKind.aboutMe => ZoeSituation.casualRememberMe,
        CasualKind.beingZoe => ZoeSituation.casualBeingZoe,
        CasualKind.different => ZoeSituation.casualDifferent,
        CasualKind.topics => ZoeSituation.casualTopics,
        CasualKind.live => ZoeSituation.casualLive,
        CasualKind.guess => ZoeSituation.casualGuess,
        CasualKind.tellLater => ZoeSituation.casualTellLater,
        CasualKind.tiredOfMe => ZoeSituation.casualTiredOfMe,
      };

  /// chat-2: mga linyang puwedeng sabihin ni Qwen sa sariling salita (Plus).
  /// Ang iba (alaala, "iba ka ba sa AI?", emergency line) → nakasulat lang.
  static const _casualTalk = {CasualKind.beingZoe, CasualKind.topics, CasualKind.guess, CasualKind.tiredOfMe};

  Future<TextEntry> _casual(CasualKind kind, String text) async {
    final script = _say(_casualLine(kind));
    final entry = TextEntry(fromZoe: true, text: script);
    const limit = InferenceConfig.speakTimeout;
    if (!_casualTalk.contains(kind) || !await _mayWait(limit)) return entry;
    return await _timed(
          limit,
          'kaswal',
          () => _remixLine(
            userText: text,
            topic: null,
            step: 'smalltalk',
            userTone: UserTone.neutral.name,
            zoeMood: _mood.name,
            script: script,
          ),
        ) ??
        entry;
  }

  /// "Ano ang alam mo tungkol sa akin?" → ang mga natandaan (hanggang 10).
  Future<String> _aboutMe() async {
    if (!await _memoryOnSafe()) {
      return _t('My long-term memory is off, so I have nothing saved about you. You can turn it on in Settings.',
          'Naka-OFF ang long-term memory ko, kaya wala akong naka-save tungkol sa iyo. Pwede mo itong i-ON sa Settings.');
    }
    List<String> all;
    try {
      all = [for (final m in await _memoriesOf()) if (m.trim().isNotEmpty) m.trim()];
    } catch (_) {
      all = const [];
    }
    if (all.isEmpty) {
      return _t('Nothing yet. Tell me something like "remember that I like coffee" and I\'ll keep it.',
          'Wala pa. Sabihin mo sa akin, tulad ng "tandaan mo na mahilig ako sa kape", at iingatan ko.');
    }
    const max = 10;
    final more = all.length - max;
    return [
      _t("Here's what I remember about you:", 'Ito ang mga natatandaan ko tungkol sa iyo:'),
      for (final m in all.take(max)) '• $m',
      if (more > 0) _t('…and $more more.', '…at $more pa.'),
    ].join('\n');
  }

  /// Balik sa huling sagot. [n] = ilang beses nang sunod-sunod.
  Future<List<ChatEntry>> _repair(
    RepairKind kind,
    LastTurn? last,
    int n,
    ({KnowledgeItem item, DateTime at, String question, bool told})? know,
    String text,
  ) async {
    _repairs = n;
    // Parehong reklamo nang dalawang beses ("huh?" → "huh?") → humingi na ng
    // buong pangungusap. "huh?" → "hindi yan" → sasagutin pa.
    final still = n > 2 || (n > 1 && kind == _repairKind);
    _repairKind = kind;
    final zoe = last?.zoe;
    var you = (last?.you ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (you.length > 60) you = '${you.substring(0, 57).trimRight()}…';
    TextEntry line(ZoeSituation s, [Map<String, String> vars = const {}]) =>
        TextEntry(fromZoe: true, text: _say(s, vars));

    if (zoe == null) return [line(ZoeSituation.repairStart)];

    // Card na naghihintay ng Accept.
    if (zoe is ConfirmEntry && zoe.isPending) return [line(ZoeSituation.repairCard)];

    // Tanong ni Zoe ("Anong oras?") → itanong ulit, may parehong chips.
    if (zoe is ClarifyEntry && kind != RepairKind.wrong) {
      return [
        if (you.isNotEmpty) line(ZoeSituation.repairAskAgain, {'you': you}),
        zoe.again(),
      ];
    }

    final said = switch (zoe) {
      TextEntry(:final text) => text,
      KnowledgeAnswerEntry(:final text) => text,
      _ => '',
    };

    // chat-2: karaniwang bubble ni Zoe ang huli → si Qwen (Plus), kasama ang
    // huling palitan. Hindi sa emergency, card, tanong, listahan o Knowledge
    // (wala ang mga iyon sa [TalkTurns]). Ikalawang "huh?" → nakasulat na linya.
    Future<ChatEntry> talk(TalkTask task, ZoeSituation s, [Map<String, String> vars = const {}]) async {
      final script = _say(s, vars);
      if (still || know != null || zoe is! TextEntry || !_turnIsLast(last?.you)) {
        return TextEntry(fromZoe: true, text: script);
      }
      return _speak(text, script, limit: InferenceConfig.talkTimeout, talk: true, task: task);
    }

    if (kind == RepairKind.wrong) {
      if (know != null) KnowledgeMisses.record(know.question, closest: know.item.uid);
      if (still) return [line(ZoeSituation.repairStill)];
      return [await talk(TalkTask.wrong, ZoeSituation.repairWrong)];
    }
    // Emergency / hotline → laging buong ulit, hindi paraphrase.
    if (said.isNotEmpty && (kind == RepairKind.repeat || said.contains(CrisisGuard.emergency))) {
      return [line(ZoeSituation.repairRepeat, {'last': said})];
    }
    // Sagot ng Knowledge → ang mas mahabang paliwanag kung meron.
    if (know != null && !know.told && know.item.more(_lang) != null) {
      return _knowledgeFollow(know, KnowledgeFollowKind.more);
    }
    if (still) return [line(ZoeSituation.repairStill)];
    if (zoe is KnowledgeAnswerEntry && you.isNotEmpty) return [line(ZoeSituation.repairKnow, {'you': you})];
    if (you.isEmpty) return [line(ZoeSituation.repairStart)];
    return [await talk(TalkTask.explain, ZoeSituation.repairExplain, {'you': you})];
  }

  /// chat-2: ang pinakabagong [_turns] ba ay ang mismong tinutukoy ng "huh?"
  /// ([you] = ang sinagot ni Zoe noon)? Hindi kapag may card, notes o iba pang
  /// nilaktawan sa pagitan: luma na ang palitang iyon.
  bool _turnIsLast(String? you) {
    if (_turns.isEmpty) return false;
    final t = _turns.last.you;
    if (RepairRules.read(t) != null) return true; // "huh?" → sagot → "hindi yan"
    final asked = (you ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    return asked.startsWith(t.endsWith('…') ? t.substring(0, t.length - 1) : t);
  }

  /// Hakbang para sa maliit na pinsala — ang entry ng Zoe Knowledge (may source).
  Future<ChatEntry> _firstAid(FirstAidHit hit, String text) async {
    if (hit.me) {
      _report(const UserFeelsDown());
      _mood = MoodState.gentle;
      _hope?.reset(); // hindi kasunod ng naunang usapan
    }
    final item = await _knowledge?.byUid(hit.kind.uid);
    if (item == null) return TextEntry(fromZoe: true, text: FirstAid.fallback(_lang));
    if (!hit.me) return _knowledgeCard(item, text);
    return _knowledgeCard(item, text, textOverride: '${FirstAid.lead(_lang)}\n${item.answer(_lang)}');
  }

  /// Pakikiramay ([LossRules]), o maikling linya sa kasunod na kuwento. null =
  /// hindi tungkol dito.
  Future<List<ChatEntry>?> _lossReply(String text, String lower, ChatRoute route) async {
    const commands = {
      ZoeRoute.reminder,
      ZoeRoute.task,
      ZoeRoute.note,
      ZoeRoute.memory,
      ZoeRoute.plan,
      ZoeRoute.askKind,
    };
    final hit = LossRules.read(text);
    if (hit != null) {
      _report(const UserFeelsDown());
      _mood = MoodState.gentle;
      _hope?.reset();
      _lossAt = _now();
      _lossTurns = 0;
      _careMore = ZoeSituation.lossMore;
      if (commands.contains(route.route)) {
        // "burol ng tito ko bukas 3pm" → maikli, saka ang card / tanong.
        return [
          TextEntry(fromZoe: true, text: _say(ZoeSituation.lossShort)),
          ...await _classic(text, lower, route, reported: true),
        ];
      }
      final who = _lang == ZoeLanguage.english ? hit.whoEn : hit.whoTl;
      return [
        TextEntry(
          fromZoe: true,
          text: _say(
            switch (hit.kind) {
              LossKind.pet => ZoeSituation.lossPet,
              LossKind.person => ZoeSituation.lossPerson,
              LossKind.other => ZoeSituation.lossOther,
            },
            {'who': who ?? ''},
          ),
        ),
      ];
    }
    // "naospital si papa", "natanggal ako sa trabaho" → kumusta muna.
    final hard = commands.contains(route.route) && route.route != ZoeRoute.askKind ? null : HardNews.read(text);
    if (hard != null) {
      _report(const UserFeelsDown());
      _mood = MoodState.gentle;
      _hope?.reset();
      _lossAt = _now();
      _lossTurns = 0;
      _careMore = ZoeSituation.hardMore;
      return [
        TextEntry(
          fromZoe: true,
          text: _say(hard == HardNewsKind.accident ? ZoeSituation.hardAccident : ZoeSituation.hardNews),
        ),
      ];
    }
    // "he was 14 years old", "miss ko na siya" → makinig lang.
    final at = _lossAt;
    if (at == null) return null;
    if (_now().difference(at) > const Duration(minutes: 10) || _lossTurns >= 3) {
      _lossAt = null;
      return null;
    }
    final story = (route.route == ZoeRoute.unknown || route.route == ZoeRoute.feeling) &&
        !IntentRules.isQuestion(lower) &&
        route.tone != UserTone.happy;
    if (!story) return null;
    _lossTurns++;
    if (route.tone.isDown) _mood = MoodState.gentle;
    return [TextEntry(fromZoe: true, text: _say(_careMore))];
  }

  /// Ang dating daan ng chat (bago ang H2c) para sa [text] na na-route na.
  /// Ginagamit din ng "Iba pa" sa HopeFlow ([hopeChip]) — ang lumang script.
  /// [reported] = may naipasa nang mood event para sa mensaheng ito.
  Future<List<ChatEntry>> _classic(String text, String lower, ChatRoute route,
      {required bool reported}) async {
    final tone = route.tone;
    final aboutMe = route.route == ZoeRoute.memory || route.talk != null;

    // Pagod / stressed pero may utos → "Sige, isa-isa lang tayo." bago ang sagot.
    // Diretso (Level 3) → walang dagdag na linya, card agad.
    List<ChatEntry> gently(List<ChatEntry> answer) => tone.isDown && !aboutMe && !_profile.isDiretso
        ? [TextEntry(fromZoe: true, text: _say(ZoeSituation.feelingAck)), ...answer]
        : answer;

    // Memory Recall: may sinabi ka dati na may kinalaman dito?
    //   "ang sarap kumain ng hipon" + "Allergic ako sa hipon" → "Teka — diba allergic ka sa hipon?"
    //   "di ba sinabi ko allergic ako sa hipon?" → "Oo naman, naaalala ko…"
    // Usapan lang (feeling / bati / hindi alam) — hindi sa utos (reminder, task, note…).
    // H4c: hindi sa tanong tungkol kay Zoe ("ano paborito mo?" ay hindi
    // tungkol sa paborito ng user).
    if (route.route == ZoeRoute.feeling ||
        (route.route == ZoeRoute.greeting &&
            route.talk?.hopeSlot == null &&
            route.talk?.dailySlot == null) ||
        route.route == ZoeRoute.unknown) {
      final hit = await _recall(lower);
      if (hit != null) {
        final line = TextEntry(fromZoe: true, text: MemoryRecall.lineFor(hit, _lang));
        if (!tone.isDown) return [line];
        // Pagod / malungkot: malasakit muna, saka ang paalala. Paborito → hindi muna.
        if (hit.known || hit.fact.kind == RecallKind.avoid) {
          return [TextEntry(fromZoe: true, text: _say(ZoeSituation.comfort)), line];
        }
      }
    }

    // H5d: may nararamdaman pero walang topic → linya ng Mood matrix.
    final mood = await _moodReply(text, lower, route, reported: reported);
    if (mood != null) return mood;

    switch (route.route) {
      // "patayin mo ang alarm" → tulong, hindi bagong reminder.
      case ZoeRoute.stopAlarm:
        return [TextEntry(fromZoe: true, text: _say(ZoeSituation.stopAlarmHelp))];

      // "salamat" / "thank you" (kahit may "ang galing mo") → pasasalamat.
      case ZoeRoute.thanks:
        if (!reported) _report(const UserPositive()); // isang event lang
        return [TextEntry(fromZoe: true, text: _say(ZoeSituation.thanks))];

      // "tandaan mo na mas gusto ko ng morning reminders" → memory card (B5).
      // P1: "ayoko ng maagang meeting" (walang "tandaan mo") → "Noted 💜".
      case ZoeRoute.memory:
        if (route.learned) return gently(await _learned(text, route, lower));
        return gently(await _memory(text));

      // P2: "gusto ko puntahan yun bukas", "I need to do groceries tomorrow" →
      // kusang natatandaan (ang controller ang nagse-save) + chips.
      case ZoeRoute.plan:
        return gently(await _plan(text, route, lower));

      // Hindi malinaw ("meeting 3pm bukas", "kailangan kong…", "task",
      // "remember… i love to remind…") → TANONG muna, hindi agad card.
      case ZoeRoute.askKind:
        return gently([askKind(text, memory: route.memoryChip)]);

      // H4d: "umuulan dito", "ang init ngayon" → linya ng panahon (daily).
      case ZoeRoute.greeting when route.talk?.dailySlot != null:
        return [TextEntry(fromZoe: true, text: await _weather(route.talk!.dailySlot!))];

      // H4c: Small talk 2.0 — "may joke ka?", "ilang taon ka na?", "useless ka"…
      // → zoe_hope.db (section smalltalk); Plus → remix ni Qwen (maliban sa script lang).
      case ZoeRoute.greeting when route.talk?.hopeSlot != null:
        return [await _smallTalk(text, route.talk!, tone)];

      // Small talk: "kumusta ka?", "sino ka?", "tao ka ba?", "good night", "bye"…
      // ("wassup" / "hello" → karaniwang bati sa _answer.)
      case ZoeRoute.greeting when route.talk != null && CompanionLines.talkFor(route.talk!) != null:
        return [
          TextEntry(fromZoe: true, text: _sayFor(CompanionLines.talkFor(route.talk!)!)),
        ];

      // "pagod na ako", "hi zoe, stressed ako" → script para sa nararamdaman.
      case ZoeRoute.feeling:
        final feeling = ZoeLines.situationForTone(tone)!;
        final help = _profile.stressHelp;
        // Level 3: down + alam ang gusto niya (makinig / payo / pampagaan) →
        // iyon ang sagot. Kung hindi pa alam → karaniwang script.
        final script = tone.isDown && help != null
            ? _sayFor(CompanionLines.downFor(help))
            : _say(feeling);
        // Z2: Plus → sariling sagot ni Zoe mula sa Context Pack; kung hindi
        // (Lite, bagsak, timeout) → ang script line na ito.
        final reply = await _speak(text, script);
        final extra = tone.isDown ? await _downExtras() : const <ChatEntry>[];
        // Level 2: ilang araw nang ganito? (isang beses lang kada araw)
        final week = await _weekLine(tone);
        if (week == null) return [reply, ...extra];
        // Pagod / stressed: "Mukhang busy ang linggo mo…" muna, saka ang script.
        // Masaya: ang script muna, saka "Ang dami mong good days…".
        return tone.isDown ? [week, reply, ...extra] : [reply, week, ...extra];

      default:
        return gently(await _answer(route.intent, text, lower));
    }
  }

  /// Dagdag pagkatapos ng sagot sa mabigat na mensahe: paalala ng isang panalo
  /// (tuwing ika-3), o ang isang beses na tanong kung ano ang nakakatulong.
  Future<List<ChatEntry>> _downExtras() async {
    final extra = <ChatEntry>[];
    final help = _profile.stressHelp;
    // Paalala ng isang panalo (tuwing ika-3 down na sagot lang).
    final win = _profile.wins.isEmpty ? null : _profile.wins[_downReplies % _profile.wins.length];
    if (help != null && win != null && _downReplies % 3 == 0) {
      extra.add(TextEntry(
        fromZoe: true,
        text: _sayFor(CompanionSituation.winCheer, vars: {'win': win}),
      ));
    }
    _downReplies++;
    // Isang beses lang: "Kapag stressed ka, ano'ng nakakatulong?"
    if (help == null) {
      final ask = await _helpQuestion();
      if (ask != null) extra.add(ask);
    }
    return extra;
  }

  // ───────────────────────── H5d: Mood matrix ─────────────────────────

  /// Linya ng Mood matrix para sa mensaheng ito, o null (walang sitwasyon /
  /// walang linya / pumalya → dating daan). Hindi nagta-throw.
  ///
  ///   • route feeling / unknown: "ang pangit ng araw ko", "umiiyak ako"
  ///   • "bored ako" (small talk) → bored; "hi" pagkalipas ng 3+ araw →
  ///     back_after_gone
  ///   • maling route na kuwento pala: "bad day today" (listahan), "thankful
  ///     ako today" (salamat), "you didn't remind me" (reminder)
  Future<List<ChatEntry>?> _moodReply(String text, String lower, ChatRoute route,
      {required bool reported}) async {
    final hope = _hope;
    if (hope == null || !hope.moodLines) return null;
    try {
      final now = _now();
      final talk = route.talk;
      final hello = route.route == ZoeRoute.greeting && (talk == null || talk == SmallTalk.hello);
      final bored = route.route == ZoeRoute.greeting && talk == SmallTalk.bored;
      final story = route.route == ZoeRoute.feeling || route.route == ZoeRoute.unknown;
      if (!story && !hello && !bored && !MoodMatrix.overridesRoute(text, route.route.name)) {
        if (route.route != ZoeRoute.askKind || !MoodMatrix.nightTalk(text, now)) return null;
      }

      var gap = 0;
      if (story || hello || bored) {
        final seen = await _lastSeen(now.subtract(const Duration(minutes: 1)));
        if (seen != null) gap = now.difference(seen).inDays;
      }
      // Karaniwang "hi" (walang matagal na pagkawala, walang kuwento) → dating bati.
      if (hello && gap < MoodMatrix.goneDays && MoodMatrix.fromText(text) == null) return null;

      final tone = route.tone;
      final r = await hope.onMood(
        text,
        route,
        lang: _lang,
        profile: _profile,
        context: MoodContext(
          now: now,
          tone: tone,
          mood: _moodBefore,
          reason: _moodWhy,
          gapDays: gap,
          recentDown: _moodBefore == MoodState.gentle && _moodWhy == 'user_down',
          feeling: IntentRules.isFeeling(lower),
          greeting: hello,
        ),
        weekDown: () async {
          try {
            final v = await _weekNote(tone);
            return v == WeekVibe.busy || v == WeekVibe.heavy;
          } catch (_) {
            return false;
          }
        },
      );
      final pick = r?.pick;
      if (r == null || pick == null) return null;

      final s = pick.situation;
      final bubble = r.entries.first as TextEntry;
      final say = bubble.text;
      if (!reported) {
        if (pick.tone.isDown) {
          // "ang pangit ng araw ko" (walang tono) → gentle si Zoe pagkatapos nito.
          _report(const UserFeelsDown());
          _mood = MoodState.gentle;
        } else if (s == MoodSituation.grateful || s == MoodSituation.excited) {
          _report(const UserPositive());
        }
      }
      // Sensitibo → script lang; iba → gaya ng dati (Plus: si Qwen kung pasado).
      final first = s.scriptOnly ? bubble : await _speak(text, say, line: bubble.line);
      final help = _profile.stressHelp;
      if (s.isGeneral) {
        return [
          first,
          // Level 3: alam na payo / pampagaan ang nakakatulong → isunod agad.
          if (help != null && help != StressHelp.listen)
            TextEntry(fromZoe: true, text: _sayFor(CompanionLines.downFor(help))),
          ...await _downExtras(),
        ];
      }
      if (tone == UserTone.happy) {
        final week = await _weekLine(tone); // "Ang dami mong good days…"
        if (week != null) return [first, week];
      }
      return [first];
    } catch (e) {
      debugPrint('Mood matrix failed → dating daan: $e');
      return null;
    }
  }

  // ───────────────────────── H2c: ZoeHope (HopeFlow) ─────────────────────────

  /// HopeFlow para sa mensaheng ito, o null (hindi para sa HopeFlow / walang
  /// HopeChat / pumalya → dating daan). Hindi nagta-throw.
  Future<List<ChatEntry>?> _hopeReply(String text, String lower, ChatRoute route,
      {required bool reported}) async {
    final hope = _hope;
    if (hope == null) return null;
    HopeReply? r;
    try {
      r = await hope.onMessage(text, route,
          lang: _lang, profile: _profile, mood: _mood, fallback: _hopeFallback);
    } catch (e) {
      debugPrint('HopeFlow failed → dating daan: $e');
      hope.reset();
      return null;
    }
    if (r == null) return null;
    // "Iba pa" (type) → ang lumang script ng unang mensahe.
    final classic = r.classic;
    if (classic != null) {
      final src = classic.isEmpty ? text : classic;
      return _classic(src, ChatRouter.clean(src), ChatRouter.of(src), reported: true);
    }
    final tone = route.tone;
    if (!reported) {
      if (route.route == ZoeRoute.thanks) {
        _report(const UserPositive()); // "salamat" sa dulo ng usapan
      } else if (r.endedWell) {
        _report(const UserPositive()); // H5d: "okay na ako", "gumaan na"
      } else if (r.started && route.route == ZoeRoute.unknown && IntentRules.isFeeling(lower)) {
        // Gaya ng dati ("nahihirapan ako" → malasakit): gentle si Zoe.
        _report(const UserFeelsDown());
        _mood = MoodState.gentle;
      }
    }
    // H3c: Plus → remix ni Qwen / hakbang ni Qwen.
    final entries = await _hopeQwen(r);
    // Level 2: "Mukhang busy ang linggo mo…" (isang beses kada araw) bago ang ack.
    if (r.started && tone.isDown) {
      final week = await _weekLine(tone);
      if (week != null) return [week, ...entries];
    }
    return entries;
  }

  /// Pinindot ang chip ng HopeFlow ([🎧 Kwento] [💡 Plano] [😄 Pampagaan] /
  /// [topic] [Iba pa]). Iba pa (o walang HopeFlow) → lumang script ng unang
  /// mensahe. Hindi sine-save ang pinili (hindi ito stressHelp).
  Future<List<ChatEntry>> hopeChip(ClarifyEntry ask, ClarifyChip chip, ZoeLanguage lang) async {
    _turns = const [];
    _lang = lang;
    _mood = _moodOf();
    // H6a: [💜 Oo] [Hindi] sa tanong ng CrisisCheck.
    if (ask.hope == HopeAsk.safety) {
      _checkAt = null;
      return [_checkReply(chip.hope == CrisisCheck.chipYes ? CheckAnswer.yes : CheckAnswer.no)];
    }
    _profile = await _profileSafe();
    await CompanionLines.ensureLoaded();
    HopeReply? r;
    final hope = _hope;
    if (hope != null) {
      try {
        r = await hope.onChip(ask, chip,
            lang: _lang, profile: _profile, mood: _mood, fallback: _hopeFallback);
      } catch (e) {
        debugPrint('HopeFlow chip failed: $e');
        hope.reset();
        r = null;
      }
    }
    if (r != null && r.classic == null && r.entries.isNotEmpty) return _hopeQwen(r);
    final classic = r?.classic ?? '';
    final src = classic.isNotEmpty ? classic : (ask.hopeSource ?? '');
    if (src.trim().isEmpty) return [TextEntry(fromZoe: true, text: _say(ZoeSituation.comfort))];
    return _classic(src, ChatRouter.clean(src), ChatRouter.of(src), reported: true);
  }

  /// H2c: tapusin ang ZoeHope na usapan (crisis, HarmGuard, bagong chat).
  /// H6a: pati ang hinihintay na sagot sa tanong ng CrisisCheck.
  void resetHope() {
    _hope?.reset();
    _checkAt = null;
  }

  // ───────────────────────── H6b: Zoe Knowledge ─────────────────────────

  /// Hindi ito tungkol sa ibang tao / damdamin ("bakit ganun siya?") — para
  /// lang dito ang "Wala pa akong alam diyan".
  static final _personTalk = RegExp(r'\b(?:siya|sya|sila|niya|nila|kanya|kaniya|he|she|they|him|her|them)\b');

  /// Route unknown + tanong ng kaalaman:
  ///   sigurado            → card
  ///   hindi sigurado      → "Baka ito ang hinahanap mo:" + card (malinaw na tanong lang)
  ///   wala + malinaw      → "Wala pa akong alam diyan." (walang imbento; walang Qwen)
  ///   wala + hindi malinaw / usapan ng ZoeHope → null (dating daan)
  ///
  /// Polish 2: hati → hanap → salain → suriin → buod ([KnowledgeAnswerer]):
  ///   halo-halong tanong  → isang card na may sagot sa BAWAT tanong
  ///   maling baybay        → "\"photosynthesis\" ba ang ibig mong sabihin?"
  Future<List<ChatEntry>?> _knowledgeReply(String text, String lower) async {
    final repo = _knowledge;
    if (repo == null) return null;
    final answerer = KnowledgeAnswerer(repo);
    if (!(_hope?.talking ?? false)) {
      final mixed = await answerer.mixed(text);
      if (mixed != null) {
        for (final m in mixed.missing) {
          KnowledgeMisses.record(m, closest: mixed.first.uid);
        }
        return [await _knowledgeSay(mixed, text)];
      }
    }
    final ask = KnowledgeDetector.read(text);
    if (ask == null || ask.personal) return null;
    final hits = await repo.search(ask, limit: 2);
    final top = hits.isEmpty ? null : hits.first;
    if (top != null && top.sure) {
      final extra = await answerer.related(ask, top.item, _lang);
      return [
        await _knowledgeSay(
          KnowledgeAnswer(pieces: [
            KnowledgePiece(part: KnowledgePart(ask.query, text), item: top.item, extra: extra),
          ]),
          text,
        ),
      ];
    }

    // Payo sa pera / kalusugan / batas na walang tiyak na sagot → paliwanag
    // lang ang kaya ni Zoe (plan §3), may mungkahing tanong. Hindi kay Qwen.
    if (ask.advice && ask.care != null) {
      KnowledgeMisses.record(text, closest: top?.item.uid);
      return [TextEntry(fromZoe: true, text: KnowledgeReply.adviceLine(ask.care!, _lang))];
    }
    // Ibang payo ("advice about my relationship") → ZoeHope / dating daan.
    if (ask.advice) return null;

    // ZoeHope na usapan / damdamin / tungkol sa ibang tao → hindi Knowledge.
    final quiet = !ask.clear ||
        (_hope?.talking ?? false) ||
        IntentRules.isFeeling(lower) ||
        _personTalk.hasMatch(ask.query) ||
        ask.type == null;
    if (quiet) return null;

    // Hindi tiyak: maling baybay muna, saka ang kahulugan (e5), saka ang salita.
    final maybe = top != null && top.coverage >= KnowledgeSearch.minCoverage && top.strong >= KnowledgeSearch.minStrong;
    KnowledgeMisses.record(text, closest: top?.item.uid, maybe: maybe);
    if (!maybe) {
      final respelled = await answerer.respelled(ask);
      if (respelled != null) return [await _knowledgeSay(respelled, text)];
    }
    final near = await _nearKnowledge(ask.query, asked: true, prefer: maybe ? top.item.uid : null);
    if (near != null) return [await _knowledgeCard(near, text, maybe: true)];
    if (maybe) return [await _knowledgeCard(top.item, text, maybe: true)];
    return [TextEntry(fromZoe: true, text: KnowledgeReply.missLine(_lang))];
  }

  /// Isang card para sa buong [answer]. Zoe Plus + [_knowledgeQwen]: si Qwen
  /// (boses ni Zoe / LoRA) ang nagpapaliwanag, saka ang Sandbox
  /// ([ZoeSpeaker.explain]); bagsak o mabagal → ang buod ng code. Pera,
  /// kalusugan, batas at sagot na may kulang na bahagi → code lang palagi.
  Future<KnowledgeAnswerEntry> _knowledgeSay(KnowledgeAnswer answer, String question) async {
    final repo = _knowledge!;
    var text = KnowledgeAnswerer.compose(answer, _lang);
    const limit = InferenceConfig.knowledgeTimeout;
    if (_knowledgeQwen &&
        answer.missing.isEmpty &&
        answer.fixed.isEmpty &&
        !answer.items.any((i) => KnowledgeSubjects.needsCare(i.subject)) &&
        await _mayWait(limit)) {
      final facts = text;
      text = await _timed(limit, 'kaalaman', () => _speaker.explain(question, facts: facts, language: _lang, timeout: limit)) ?? facts;
    }
    final card = KnowledgeReply.answerCard(
      answer,
      text: text,
      lang: _lang,
      sources: await repo.sources(),
      question: question,
      version: await repo.version(),
    );
    // Naipakita na ang "Dagdag pa" ng entry kapag iisa ang tanong.
    _know = (item: answer.first, at: _now(), question: question, told: answer.pieces.length == 1 && answer.missing.isEmpty);
    return card;
  }

  /// Polish 2b: mukhang tanong tungkol sa sariling data ("natapos", "ginawa",
  /// "nasaan") pero tanong pala ng kaalaman: halo-halong tanong na may tiyak na
  /// sagot, o EKSAKTONG tanong ng db. null = hindi.
  Future<ChatEntry?> _knowledgeInstead(String text) async {
    final repo = _knowledge;
    if (repo == null) return null;
    final mixed = await KnowledgeAnswerer(repo).mixed(text);
    if (mixed != null) return _knowledgeSay(mixed, text);
    final ask = KnowledgeDetector.read(text);
    if (ask == null || ask.personal || !ask.clear) return null;
    final hits = await repo.search(ask, limit: 1);
    if (hits.isEmpty || !hits.first.exact || !hits.first.sure) return null;
    return _knowledgeSay(
      KnowledgeAnswer(pieces: [KnowledgePiece(part: KnowledgePart(ask.query, text), item: hits.first.item)]),
      text,
    );
  }

  /// Polish 2b: entry na pinakamalapit ang KAHULUGAN sa [text] (e5), o null.
  /// Laging "Baka ito ang hinahanap mo:" — hindi kailanman tiyak.
  /// [prefer] = ang nahanap ng salita; kapag nasa unang 3 rin ng e5, iyon na.
  Future<KnowledgeItem?> _nearKnowledge(String text, {required bool asked, String? prefer}) async {
    final repo = _knowledge;
    final vectors = _vectors;
    if (repo == null || vectors == null) return null;
    if (HarmGuard.unsafeFact(text) || CrisisGuard.matches(text)) return null;
    final near = await vectors.nearest(text, version: await repo.version(), asked: asked);
    if (near.isEmpty) return null;
    final items = await repo.byIds([for (final n in near) n.id]);
    for (final n in near) {
      if (items[n.id]?.uid == prefer) return items[n.id];
    }
    return items[near.first.id];
  }

  static final _hello = RegExp(
    r'^(?:(?:hi|hello|hey|uy|oy|yo|good (?:morning|afternoon|evening|day)|magandang (?:umaga|hapon|gabi|araw))\b[\s,!.]*(?:po\b[\s,!.]*)?)+(?:zoe\b[\s,!.]*)?',
    caseSensitive: false,
  );

  /// Sigurado lang (para sa fallback ng notes search, at bati + tanong). null = wala.
  /// [strict] = tanong na parang tungkol sa sariling data: eksaktong tanong ng db
  /// ("ano nga ulit yung kabisera ng france") o halos lahat ng salita ay tumama.
  Future<ChatEntry?> _knowledgeAnswer(String text, {bool strict = false}) async {
    final repo = _knowledge;
    if (repo == null) return null;
    final ask = KnowledgeDetector.read(text);
    if (ask == null) return null;
    var hits = await repo.search(ask, limit: 1);
    if (strict && !(hits.isNotEmpty && hits.first.exact && !ask.personal)) {
      hits = await repo.search(ask.asPersonal(), limit: 1);
    }
    if (hits.isEmpty || !hits.first.sure) return null;
    return _knowledgeSay(
      KnowledgeAnswer(pieces: [KnowledgePiece(part: KnowledgePart(ask.query, text), item: hits.first.item)]),
      text,
    );
  }

  Future<KnowledgeAnswerEntry> _knowledgeCard(
    KnowledgeItem item,
    String question, {
    bool maybe = false,
    bool followUp = false,
    String? textOverride,
  }) async {
    final repo = _knowledge!;
    final card = KnowledgeReply.card(
      item,
      lang: _lang,
      sources: await repo.sources(),
      question: question,
      version: await repo.version(),
      maybe: maybe,
      followUp: followUp,
      textOverride: textOverride,
    );
    _know = (item: item, at: _now(), question: question, told: textOverride != null);
    return card;
  }

  /// "dagdag pa" → ang "Dagdag pa" ng entry; "bakit?" / "kailan?" → entry ng
  /// parehong topic na may ganoong type; wala → "Iyan pa lang ang alam ko…".
  Future<List<ChatEntry>> _knowledgeFollow(
    ({KnowledgeItem item, DateTime at, String question, bool told}) know,
    KnowledgeFollowKind kind,
  ) async {
    final item = know.item;
    final more = item.more(_lang);
    final type = KnowledgeFollow.typeFor(kind);
    if (type != null && type != item.type) {
      final sibling = await _knowledge?.byTopic(item.topic, type);
      if (sibling != null && sibling.uid != item.uid) {
        return [await _knowledgeCard(sibling, know.question, followUp: true)];
      }
    }
    if (more != null && !know.told && (kind == KnowledgeFollowKind.more || kind == KnowledgeFollowKind.why || kind == KnowledgeFollowKind.how)) {
      return [await _knowledgeCard(item, know.question, followUp: true, textOverride: more)];
    }
    _know = (item: item, at: _now(), question: know.question, told: true);
    return [TextEntry(fromZoe: true, text: KnowledgeReply.noMoreLine(_lang))];
  }

  // ───────────────────────── H6a: CrisisCheck ─────────────────────────

  /// "Naiisip mo bang saktan ang sarili mo…?" [💜 Oo] [Hindi]. Tapos ang
  /// usapan ng ZoeHope at ang huling paghahanap; walang Qwen, walang mood event.
  ClarifyEntry _checkAsk(String source) {
    resetSession();
    _hope?.reset();
    _checkAt = _now();
    return ClarifyEntry(
      question: CrisisCheck.question(_lang),
      chips: [
        ClarifyChip.hope(CrisisCheck.yesLabel(_lang), CrisisCheck.chipYes),
        ClarifyChip.hope(CrisisCheck.noLabel(_lang), CrisisCheck.chipNo),
      ],
      hope: HopeAsk.safety,
      hopeSource: source,
    );
  }

  /// Oo / hindi alam → crisis line (hotline, code lang). Hindi → malasakit.
  TextEntry _checkReply(CheckAnswer answer) => TextEntry(
        fromZoe: true,
        text: answer == CheckAnswer.no
            ? CrisisCheck.relief(_lang)
            : _say(ZoeSituation.crisis, CrisisGuard.lineVars),
      );

  /// H5e: na-👍 ang linya ([on] = false → binawi). Hindi nagta-throw.
  Future<void> lineLiked(LineRef line, ZoeLanguage lang, {bool on = true}) async {
    try {
      await _hope?.liked(line, lang, on: on);
    } catch (e) {
      debugPrint('HopeFlow like failed: $e');
    }
  }

  // ───────────────────────── H4c: Small talk 2.0 ─────────────────────────

  /// "may joke ka?", "ilang taon ka na?", "sino gumawa sa'yo?"… → isang linya
  /// mula sa zoe_hope.db (section smalltalk, walang ulit), o ang
  /// [SmallTalkLines.fallback]. Zoe Plus → hinihintay ang remix ni
  /// Qwen (gaya ng H3c), maliban sa [SmallTalk.scriptOnly]
  /// (sino gumawa sa'yo / girlfriend / insulto). Hindi nagta-throw.
  Future<TextEntry> _smallTalk(String text, SmallTalk talk, UserTone tone) async {
    var script = SmallTalkLines.fallback(talk, _lang) ?? _say(ZoeSituation.greeting);
    LineRef? ref; // H5e: 👍 / 👎 (hindi sa script lang, hindi sa fallback)
    final pick = _talkPick;
    final q = SmallTalkLines.query(talk,
        lang: _lang, style: _profile.style, name: _profile.nickname, tone: tone);
    if (pick != null && q != null) {
      try {
        final line = await pick(q);
        if (line != null) {
          script = line.render(name: _profile.nickname);
          if (!talk.scriptOnly) ref = HopeChat.lineRef(line, q);
        }
      } catch (_) {
        // fallback na lang
      }
    }
    final entry = TextEntry(fromZoe: true, text: script, line: ref);
    if (talk.scriptOnly) return entry;
    const limit = InferenceConfig.speakTimeout;
    if (!await _mayWait(limit)) return entry;
    return await _timed(
          limit,
          'small talk',
          () => _remixLine(
            userText: text,
            topic: null,
            step: 'smalltalk',
            userTone: tone.name,
            zoeMood: _mood.name,
            script: script,
            line: ref,
          ),
        ) ??
        entry;
  }

  // ───────────────────────── H4d: Daily companion ─────────────────────────

  /// Pagbukas ng Zoe Chat (tinatawag ng ZoeChatController pagkatapos ng P3 /
  /// Z4b, kapag walang lumabas sa kanila) → daily line (+ agenda), o `[]`
  /// kapag nakita na sa window na 'to. Hindi nagta-throw.
  Future<List<ChatEntry>> dailyOnOpen(ZoeLanguage lang) async {
    _lang = lang;
    _mood = _moodOf();
    _profile = await _profileSafe();
    return _dailyGreet();
  }

  /// Daily line para sa window ngayon (gentle kapag gentle / sorry si Zoe).
  Future<List<ChatEntry>> _dailyGreet() async {
    final daily = _daily;
    if (daily == null) return const [];
    try {
      final texts = await daily.greet(
        now: _now(),
        lang: _lang,
        style: _profile.style,
        name: _profile.nickname,
        gentle: _mood == MoodState.gentle || _mood == MoodState.sorry,
      );
      return [
        for (final t in texts)
          if (t.trim().isNotEmpty) TextEntry(fromZoe: true, text: t),
      ];
    } catch (e) {
      debugPrint('Daily greet failed: $e');
      return const [];
    }
  }

  /// "umuulan dito" → rainy_day, "ang init" → hot_day.
  Future<String> _weather(String slot) async {
    final daily = _daily;
    if (daily != null) {
      try {
        final t = await daily.weather(slot, lang: _lang, style: _profile.style, name: _profile.nickname);
        if (t.trim().isNotEmpty) return t;
      } catch (e) {
        debugPrint('Daily weather failed: $e');
      }
    }
    return DailyLines.fallback(slot, _lang) ?? _say(ZoeSituation.greeting);
  }

  // ───────────────────────── Polish 2: isang sagot lang ─────────────────────────

  /// Puwede at sulit bang hintayin si Qwen nang hanggang [limit]?
  /// chat-2: Lite → hindi (at walang binibilang sa gate). Isang tawag bawat sagot.
  Future<bool> _mayWait(Duration limit) async {
    try {
      if (!await _speaker.canSpeak()) return false;
      await (_gateLoaded ??= _loadGate());
      if (_gate.open(limit)) return true;
      _log('script agad (mabagal ang phone para sa ${limit.inSeconds}s)');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Patakbuhin ang [ask] at itala kung umabot si Qwen sa [limit].
  Future<T?> _timed<T>(Duration limit, String what, Future<T?> Function() ask) async {
    final watch = Stopwatch()..start();
    final r = await ask();
    final took = watch.elapsed;
    final cold = _speaker.wasCold;
    _gate.record(limit, took: took, timedOut: took >= limit, cold: cold);
    if (_gate == SpeakGate.instance) unawaited(_saveGate());
    _log('$what · ${r == null ? 'script' : 'Qwen'} · '
        '${(took.inMilliseconds / 1000).toStringAsFixed(1)}s${cold ? ' (naghahanda pa)' : ''}'
        '${_speakNote == null ? '' : ' · $_speakNote'}');
    _speakNote = null;
    return r;
  }

  /// Dagdag na detalye ng huling sagot para sa [SpeakLog] ("bagsak: repeat · 2 palitan").
  String? _speakNote;
  String _logText = '';

  void _noteSpoken(SpokenReply r, {int turns = 0}) {
    final raw = r.raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    _speakNote = [
      r.summary,
      if (turns > 0) '$turns palitan',
      if (!r.fromQwen && raw.isNotEmpty) 'sabi ni Qwen: "${raw.length <= 140 ? raw : '${raw.substring(0, 140)}…'}"',
    ].join(' · ');
  }

  void _log(String what) {
    final n = _now();
    SpeakLog.add('${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')} "$_logText" · $what');
  }

  /// chat-2: ibalik ang sukat ng bilis noong huling bukas ng app. Hindi nagta-throw.
  Future<void> _loadGate() async {
    _gate.use(const [InferenceConfig.speakTimeout, InferenceConfig.talkTimeout]);
    if (_gate != SpeakGate.instance || _gate.typical != null) return;
    try {
      _gate.restore(await SettingsRepository().getValue(gateKey));
    } catch (e) {
      debugPrint('SpeakGate load failed: $e');
    }
  }

  Future<void> _saveGate() async {
    try {
      await SettingsRepository().setValue(gateKey, _gate.export());
    } catch (e) {
      debugPrint('SpeakGate save failed: $e');
    }
  }

  // ───────────────────────── H3c: Qwen sa ZoeHope (Plus) ─────────────────────────

  /// Ang mga bubble ng [r], pero sa Zoe Plus:
  ///   • [HopeReply.remix] → hinihintay ang remix ni Qwen (pasa → iyon ang
  ///     bubble; bagsak / timeout / mabagal na phone → script).
  ///   • [HopeReply.stepsAsk] → hinihintay ang 3 hakbang ni Qwen bago ipakita
  ///     ang card (wala → template).
  /// Polish 2: buo na ang sagot bago lumabas; walang nagbabago pagkatapos.
  /// Lite / walang model / pumalya → ang mga bubble mismo. Hindi nagta-throw.
  Future<List<ChatEntry>> _hopeQwen(HopeReply r) async {
    final remix = r.remix;
    final ask = r.stepsAsk;
    if (remix == null && ask == null) return r.entries;
    const limit = InferenceConfig.speakTimeout;
    if (!await _mayWait(limit)) return r.entries;
    var out = r.entries;
    if (remix != null) {
      final i = out.indexOf(remix.entry);
      if (i >= 0) {
        final swap = await _timed(limit, 'damdamin (${remix.step.slot})', () => _hopeRemix(remix));
        if (swap != null) out = [...out]..[i] = swap;
      }
    }
    if (ask != null) {
      final steps = await _timed(limit, 'hakbang', () => _hopeSteps(ask, timeout: limit));
      final draft = ask.card.steps;
      if (steps != null && steps.length == 3 && draft != null) {
        ask.card.steps = draft.copyWith(steps: steps, fromZoe: true);
      }
    }
    return out;
  }

  /// Remix ni Qwen ng isang ZoeHope line. Pasa → bubble na may ⋯ / 👍 👎
  /// (fallback = script line); bagsak / timeout / pumalya → null.
  /// Memory na nabanggit → +1 use_count. Hindi nagta-throw.
  Future<TextEntry?> _hopeRemix(HopeRemix x, {Duration? timeout}) => _remixLine(
        userText: x.userText,
        topic: x.topic,
        step: x.step.remixSlot,
        userTone: x.userTone,
        zoeMood: x.zoeMood,
        script: x.script,
        line: x.entry.line,
        timeout: timeout,
      );

  /// H3c / H4c: remix ni Qwen ng isang zoe_hope.db line ([step] = 'listen' /
  /// 'advice' / 'lighten' / 'close' / 'smalltalk'). Pasa → bubble na may ⋯ /
  /// 👍 👎 (fallback = [script]); bagsak / timeout / pumalya → null.
  Future<TextEntry?> _remixLine({
    required String userText,
    required String? topic,
    required String step,
    required String userTone,
    required String zoeMood,
    required String script,
    LineRef? line,
    Duration? timeout,
  }) async {
    final lang = _lang;
    try {
      final base = await _packOf(userText);
      final pack = base.forHope(
        topic: topic,
        step: step,
        userTone: userTone,
        zoeMood: zoeMood,
        line: script,
      );
      final spoken = await _speaker.remix(
        userText,
        pack: pack,
        hope: HopeCheck(step: step, script: script),
        fallback: script,
        language: lang,
        timeout: timeout,
        grace: InferenceConfig.speakGrace,
      );
      _noteSpoken(spoken);
      if (!spoken.fromQwen) return null;
      for (final ref in spoken.usedRefs) {
        final id = int.tryParse(ref.split('#').last);
        if (id != null) unawaited(_learning.memoryUsed(id: id));
      }
      return TextEntry(
        fromZoe: true,
        text: spoken.text,
        line: line,
        ai: AiReply(
          userMessage: userText,
          fallback: script,
          model: spoken.model,
          lang: langCode(lang),
          // Z3: facts para sa example bank — walang [hope] na linya (hindi ito
          // nakikita ng karaniwang Z2 prompt).
          facts: [
            for (final f in pack.facts)
              if (f.kind != PackFactKind.hope) f.line,
          ].join('\n'),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// 3 hakbang ni Qwen para sa steps card; null = template na lang.
  /// Hindi nagta-throw.
  Future<List<String>?> _hopeSteps(StepsAsk a, {Duration? timeout}) async {
    try {
      final r = await _speaker.steps(a.item, language: _lang, timeout: timeout);
      return r.steps;
    } catch (_) {
      return null;
    }
  }

  /// Linya kapag walang nakuha sa zoe_hope.db — ang lumang script.
  String _hopeFallback(HopeStep step, StressHelp? choice) => switch (step) {
        HopeStep.ack || HopeStep.close => _say(ZoeSituation.comfort),
        HopeStep.ask => HopeChat.codeLine(HopeStep.ask, _lang),
        HopeStep.listen => _sayFor(CompanionLines.downFor(StressHelp.listen)),
        HopeStep.advice => _sayFor(CompanionLines.downFor(StressHelp.advice)),
        HopeStep.lighten => _sayFor(CompanionLines.downFor(StressHelp.lighten)),
        // H3b: mga linya ng action (alok, item, pili, done, skip…) → code.
        HopeStep.actionOffer ||
        HopeStep.actionPick ||
        HopeStep.actionFocus ||
        HopeStep.actionItem ||
        HopeStep.actionDone ||
        HopeStep.actionSkip ||
        HopeStep.actionTime ||
        HopeStep.card ||
        // H5d: mga kasunod → maikling linya ng code.
        HopeStep.more1 ||
        HopeStep.more2 ||
        HopeStep.more3 ||
        HopeStep.whatIf ||
        HopeStep.didntHelp ||
        HopeStep.better ||
        HopeStep.worse ||
        HopeStep.askOpinion ||
        HopeStep.thanks ||
        HopeStep.reopen ||
        HopeStep.mood =>
          HopeChat.codeLine(step, _lang),
      };

  /// H3b: tapos ang card ng alok ni Zoe ([ConfirmEntry.hope]) — Accept
  /// ([saved]) → `action_done.<action>`; Cancel → `action_skip`. Tinatapos ang
  /// ZoeHope na usapan. Hindi nagta-throw.
  Future<List<ChatEntry>> hopeCardDone(ConfirmEntry card, {required bool saved, required ZoeLanguage lang}) async {
    final tag = card.hope;
    _lang = lang;
    _mood = _moodOf();
    final plain = [
      TextEntry(
        fromZoe: true,
        text: saved ? _t('Done — saved! ✓', 'Ayan, na-save na! ✓') : _t("Okay, I won't save it.", 'Sige, hindi ko na ise-save. 👍'),
      ),
    ];
    final hope = _hope;
    if (tag == null || hope == null) return plain;
    try {
      _profile = await _profileSafe();
      return await hope.cardDone(tag, saved: saved, lang: lang, profile: _profile, mood: _mood);
    } catch (e) {
      debugPrint('HopeFlow card done failed: $e');
      return plain;
    }
  }

  /// Linya tungkol sa linggo (mood log), o null kung wala / nasabi na ngayong araw.
  /// Kapag pumalya ang database, null lang — hindi naaapektuhan ang sagot.
  Future<TextEntry?> _weekLine(UserTone tone) async {
    WeekVibe? vibe;
    try {
      vibe = await _weekNote(tone);
    } catch (_) {
      vibe = null;
    }
    if (vibe == null) return null;
    return TextEntry(fromZoe: true, text: _say(ZoeLines.situationForWeek(vibe)));
  }

  /// Sagot ayon sa intent (code muna; si Qwen kapag hindi alam ng code).
  Future<List<ChatEntry>> _answer(ZoeIntent codeIntent, String text, String lower) async {
    var intent = codeIntent;
    // B6: label ni Qwen (kapag siya ang tinanong) — mga salita / saklaw.
    ZoeLabel? guess;
    var labelTook = Duration.zero;
    if (intent == ZoeIntent.unknown) {
      // Hindi nabasa ng ToneDetector pero mukhang nagkukuwento ("nahihirapan ako")
      // → maikling malasakit, agad (hindi na kay Qwen).
      if (IntentRules.isFeeling(lower)) {
        _report(const UserFeelsDown());
        _mood = MoodState.gentle;
        return [await _speak(text, _say(ZoeSituation.comfort))];
      }
      // chat-1: "may meeting ako bukas" → itanong agad kung ipapaalala.
      // chat-2: bago ang hula (walang hintay).
      if (_isStory(text, lower) && _eventDay.hasMatch(lower)) return [askKind(text)];
      // chat-2: tanungin lang si Qwen kung ano ang gusto ng user kapag may
      // palatandaan. Kung wala → usapan ito: isang tawag lang (ang sagot mismo).
      if (IntentClassifier.worthAsking(lower)) {
        final watch = Stopwatch()..start();
        guess = await _classifier.label(text);
        labelTook = watch.elapsed;
        _log('hula ng intent · ${guess?.intent.label ?? 'wala'} · '
            '${(labelTook.inMilliseconds / 1000).toStringAsFixed(1)}s');
      }
      intent = guess?.intent ?? ZoeIntent.unknown;
      // Hula ni Qwen na gumawa (reminder / task / note) → tanong muna, hindi card.
      if (_isCreate(intent)) {
        return [askKind(text, memory: MemoryRules.hasTrigger(lower))];
      }
    } else if (!_warmStarted) {
      // Code ang sumagot ngayon. Habang nagbabasa ang user, ihanda na si Qwen
      // sa background para mabilis na siya kapag kinailangan mamaya.
      // chat-2: sa Plus, ang ZoeSpeaker na ang naghahanda (boses muna, saka ang
      // hula) para hindi sila mag-agawan.
      _warmStarted = true;
      unawaited(_warmLabel());
    }

    switch (intent) {
      case ZoeIntent.createNote:
        return [_note(text)];
      case ZoeIntent.searchNotes:
        return [await _searchNotes(lower, words: guess?.words ?? const [])];
      case ZoeIntent.createReminder:
        return _reminder(text, lower);
      case ZoeIntent.createTask:
        return [_task(text, lower)];
      case ZoeIntent.getDone:
        // Polish 2b: "kailan natapos ang world war 2" ≠ mga natapos ng user.
        final fact = await _knowledgeInstead(text);
        if (fact != null) return [fact];
        // "kahapon", "last week", "this month", "noong Lunes"… (default: kahapon)
        final doneRange = HistoryQuery.range(lower, now: _now()) ??
            _guessRange(guess) ??
            HistoryRange.day(_daysAgo(1));
        return [await _doneIn(doneRange)];
      case ZoeIntent.getMissed:
        // default: huling 7 araw (kasama ngayon)
        final missedRange = HistoryQuery.range(lower, now: _now()) ??
            _guessRange(guess) ??
            HistoryQuery.lastDays(missedDays, now: _now());
        return [await _missedIn(missedRange)];
      case ZoeIntent.getToday:
        // "ano mga tasks ko kahapon?" / "last week" → history (natapos + na-miss).
        // strict: ang "sa lunes" ay susunod na Lunes pa rin (schedule).
        final past =
            HistoryQuery.range(lower, now: _now(), strict: true) ?? _guessRange(guess);
        if (past != null && past.to.isBefore(_today0)) {
          return [await _doneIn(past, withMissed: true)];
        }
        // "busy ba ako bukas?" → bukas ang titingnan, hindi today.
        return [await _scheduleOn(_day(lower) ?? _today0)];
      case ZoeIntent.greeting:
        // H4d: unang bati sa window na 'to → daily line (+ agenda).
        final dailyEntries = await _dailyGreet();
        if (dailyEntries.isNotEmpty) return dailyEntries;
        // Level 3: may nickname at normal ang mood → "Hi, AC! …"
        if (_profile.nickname != null && _mood == MoodState.content) {
          return [TextEntry(fromZoe: true, text: _sayFor(CompanionSituation.greet))];
        }
        return [TextEntry(fromZoe: true, text: _say(ZoeSituation.greeting))];
      case ZoeIntent.unknown:
        // 3b: "ok" / "sige" / "noted" na walang hinihintay si Zoe → maikling
        // sagot lang (dati: "Sorry, I didn't get that").
        if (_bareAck.hasMatch(lower)) {
          return [
            TextEntry(
              fromZoe: true,
              text: switch (_lang) {
                ZoeLanguage.english => "Okay! I'm here when you need me.",
                ZoeLanguage.tagalog => 'Sige! Nandito lang ako kapag kailangan mo.',
                ZoeLanguage.both => 'Sige! Nandito lang ako kung may kailangan ka.',
              },
            ),
          ];
        }
        // Polish 2b: "yung sakit na galing sa lamok" — walang tanong na salita, pero
        // malapit ang kahulugan sa isang entry (mas mataas na threshold).
        final near = lower.split(' ').length < 3 ? null : await _nearKnowledge(text, asked: false);
        if (near != null) return [await _knowledgeCard(near, text, maybe: true)];
        // Z2: Plus → sariling sagot ni Zoe (walang facts → walang imbento).
        // Kung hindi → "Hindi ko naintindihan" + halimbawa (footnote).
        // (Para sa bilis ni Qwen: Developer › Brain Test / › 14.)
        // chat-1: kuwento na may nababasang wika ("I just got home") → "Ah, ganun
        // pala. Kwento ka pa…", hindi "Hindi ko na-gets".
        final story = _isStory(text, lower);
        final script = _say(story ? ZoeSituation.chatAck : ZoeSituation.unknown);
        final footnote = story ? null : 'Try: "Remind me…", "Add a task…", "Save a note…"';
        // chat-2: matagal na ang hula → hindi na maghihintay ulit.
        // Tanong ng kaalaman na wala sa Zoe Knowledge → aminin; hindi hulaan ni Qwen.
        if (labelTook > InferenceConfig.labelBudget || _asksFact(lower)) {
          return [TextEntry(fromZoe: true, text: script, footnote: footnote)];
        }
        return [
          await _speak(text, script, footnote: footnote, limit: InferenceConfig.talkTimeout, talk: true),
        ];
    }
  }

  Future<void> _warmLabel() async {
    if (!await _speaker.canSpeak()) await _classifier.warmUp();
  }

  /// "bakit mainit ang mundo", "who invented the zipper" — hindi tungkol sa
  /// user, kay Zoe, o sa pinag-uusapan ("do you like it?", "how was it?").
  static bool _asksFact(String lower) =>
      lower.trim().split(RegExp(r'\s+')).length >= 3 && _factWord.hasMatch(lower) && !_betweenUs.hasMatch(lower);

  static final _factWord = RegExp(
    r"^(?:zoe,? |so |eh |e |and |at )?(?:what|what's|whats|who|who's|whos|when|where|why|how|which|is|are|does|did|was|were|ano|anong|ano'ng|sino|saan|nasaan|kailan|kelan|bakit|paano|pano|ilan|ilang|magkano|gaano|alin|totoo ba)\b",
  );
  static final _betweenUs = RegExp(
    r"\b(?:you|your|yours|u|ur|i|i'm|im|me|my|mine|we|us|our|zoe|mo|ka|ikaw|kayo|iyo|sayo|sa'yo|ko|ako|akin|tayo|natin|atin|kami|namin|kita|it|that|this|he|she|they|him|her|them|siya|niya|sila|nila|yan|yun|yon|iyan|iyon|ito|to|nun|dun|doon|up|new|good|wrong|next)\b",
  );

  /// Kuwento (hindi tanong) sa wikang nababasa ni Zoe.
  static bool _isStory(String text, String lower) =>
      !IntentRules.isQuestion(lower) && LanguageDetector.detect(text) != null;

  static final _bareAck = RegExp(
      r'^(?:ah |ay |oh |yes |yep |oo |sige )?(?:ok|okay|okie|oks|sige|noted|got it|gets|alright|all right|copy|cge)(?: na| po| lang| zoe| sige| thanks| salamat)?[.! ]*$');

  // ───────────────────────── Z2: si Zoe na nagsasalita ─────────────────────────

  /// Sariling sagot ni Zoe (Plus) o ang [script] line.
  ///   • hindi Plus / pumalya → [script] (+ [footnote]), gaya ng dati;
  ///   • Plus → Context Pack → Qwen → Sandbox; pasa → bubble na may "⋯"
  ///     (I-report), bagsak / timeout → [script].
  /// Memory na talagang nabanggit → +1 use_count (R7). Hindi nagta-throw.
  /// [line] (H5e) = ang linya ng zoe_hope.db na pinanggalingan ng [script].
  /// Polish 2: isang sagot lang ang lumalabas — hinihintay si Qwen hanggang
  /// [limit], o script agad kapag mabagal ang phone ([SpeakGate]).
  /// chat-2: [talk] = usapan → kasama ang huling palitan ([_turns]), at [task]
  /// kung tungkol sa huling sagot. Damdamin → kasama lang kapag nakasandal sa
  /// nauna ang mensahe ("oo, kanina pa").
  Future<TextEntry> _speak(
    String message,
    String script, {
    String? footnote,
    LineRef? line,
    Duration limit = InferenceConfig.speakTimeout,
    bool talk = false,
    TalkTask? task,
  }) async {
    TextEntry plain() => TextEntry(fromZoe: true, text: script, footnote: footnote, line: line);
    try {
      if (!await _mayWait(limit)) return plain();
      final timeout = limit == InferenceConfig.speakTimeout ? null : limit;
      final turns = task != null
          ? _turns.sublist(_turns.length - 1) // ang huling sagot lang ang pinag-uusapan
          : talk || message.trim().split(RegExp(r'\s+')).length <= 5
              ? TalkTurns.fit(_turns, TalkTurns.budgetFor(_gate.typical))
              : const <TalkTurn>[];
      return await _timed(
            limit,
            task != null ? 'balik sa huling sagot' : (talk ? 'usapan' : 'damdamin'),
            () => _qwenReply(message, script, line: line, timeout: timeout, turns: turns, task: task),
          ) ??
          plain();
    } catch (_) {
      return plain();
    }
  }

  /// Context Pack → Qwen → Sandbox. Pasa → bubble na may "⋯" / 👍 👎;
  /// bagsak / timeout / pumalya → null. Hindi nagta-throw.
  Future<TextEntry?> _qwenReply(
    String message,
    String script, {
    LineRef? line,
    Duration? timeout,
    List<TalkTurn> turns = const [],
    TalkTask? task,
  }) async {
    try {
      // "what do you mean?" → ang huling palitan lang ang kailangan, walang facts.
      final pack = task == null ? await _packOf(message) : ContextPack.empty;
      final spoken = await _speaker.speak(
        message,
        pack: pack,
        fallback: script,
        language: _lang,
        timeout: timeout,
        turns: turns,
        task: task,
        grace: InferenceConfig.speakGrace,
      );
      _noteSpoken(spoken, turns: turns.length);
      if (!spoken.fromQwen) return null;
      for (final ref in spoken.usedRefs) {
        final id = int.tryParse(ref.split('#').last);
        if (id != null) unawaited(_learning.memoryUsed(id: id));
      }
      return TextEntry(
        fromZoe: true,
        text: spoken.text,
        line: line,
        ai: AiReply(
          userMessage: message,
          fallback: script,
          model: spoken.model,
          lang: langCode(_lang),
          facts: pack.toPrompt(), // Z3: para sa example bank (sa phone lang)
          inContext: turns.isNotEmpty,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  // ───────────────────────── Z4b: ano pinag-usapan natin ─────────────────────────

  /// "ano pinag-usapan natin kahapon / last week / noong Lunes?" → buod mula
  /// sa episodes. Walang saklaw → ang pinakahuling araw (huling 7 araw).
  /// Kasama ngayong araw → buod ng mga mensahe ngayon (on the fly, hindi
  /// sine-save; hindi kasama ang mismong tanong). OFF ang memory → paliwanag.
  /// Pumalya ang DB → "wala pa akong natatandaan" (hindi crash).
  Future<TextEntry> _episodeAnswer(String lower) async {
    if (!await _memoryOnSafe()) {
      return TextEntry(fromZoe: true, text: EpisodeRecall.offLine(_lang));
    }
    final now = _now();
    final today = _today0;
    final range = HistoryQuery.range(lower, now: now);
    final from = range?.from ?? DateTime(today.year, today.month, today.day - EpisodeRecall.maxAnswerDays);
    final to = range?.to ?? today;
    final toNext = DateTime(to.year, to.month, to.day + 1);

    var episodes = const <Episode>[];
    try {
      episodes = [
        for (final e in await _episodesBetween(ZoeDate.key(from), ZoeDate.key(toNext)))
          if (!e.isEmpty && e.day != ZoeDate.key(today)) e,
      ];
    } catch (_) {
      episodes = const [];
    }
    // Z4d: may saklaw (hal. "noong September") → pati ang weekly ng lumang araw.
    if (range != null) {
      try {
        episodes = [
          ...episodes,
          for (final w in await _weeksBetween(ZoeDate.key(from), ZoeDate.key(toNext)))
            if (!w.isEmpty) w,
        ];
      } catch (_) {}
    }

    EpisodeDraft? live;
    if (!to.isBefore(today) && (range != null || episodes.isEmpty)) {
      try {
        final texts = [
          for (final t in await _userTextsOn(ZoeDate.key(today)))
            if (!EpisodeRecall.isAsk(ChatRouter.clean(t))) t,
        ];
        final draft = EpisodeRules.build(ZoeDate.key(today), texts);
        if (!draft.isEmpty) live = draft;
      } catch (_) {
        live = null;
      }
    }

    return TextEntry(
      fromZoe: true,
      text: EpisodeRecall.answer(
        episodes: episodes,
        now: now,
        language: _lang,
        range: range,
        today: live,
      ),
    );
  }

  /// Wika para sa report: 'en' / 'tl' / 'taglish'.
  static String langCode(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => 'en',
        ZoeLanguage.tagalog => 'tl',
        ZoeLanguage.both => 'taglish',
      };

  /// Saklaw mula sa label ni Qwen ("last 3 days") → petsa (code, HistoryQuery).
  /// null kapag walang saklaw ang label.
  HistoryRange? _guessRange(ZoeLabel? guess) {
    final r = guess?.range;
    return r == null ? null : HistoryQuery.range(r, now: _now());
  }

  // ───────────────────────── Tanong muna (uri) ─────────────────────────

  static bool _isCreate(ZoeIntent i) =>
      i == ZoeIntent.createReminder || i == ZoeIntent.createTask || i == ZoeIntent.createNote;

  /// "Reminder ba 'to, task, o note?" + chips. [memory] = may 💜 Tandaan chip.
  /// Ang [text] ang gagawing card kapag pumili ang user ([draftFor]).
  ClarifyEntry askKind(String text, {bool memory = false}) => ClarifyEntry(
        question: _say(ZoeSituation.askKind),
        source: text,
        chips: [
          ClarifyChip.kind(_t('⏰ Reminder', '⏰ Paalala'), DraftKind.reminder),
          ClarifyChip.kind(_t('✅ Task', '✅ Gawain'), DraftKind.task),
          const ClarifyChip.kind('📝 Note', DraftKind.note),
          if (memory) ClarifyChip.kind(_t('💜 Remember', '💜 Tandaan'), DraftKind.memory),
          ClarifyChip.skip(_t('✖ Never mind', '✖ Wala')),
        ],
      );

  /// Pinili na ng user ang uri → gawin ang card mula sa orihinal na mensahe.
  /// (Card pa rin — walang nase-save hangga't walang Accept.)
  Future<List<ChatEntry>> draftFor(DraftKind kind, String text, ZoeLanguage lang) async {
    _lang = lang;
    _mood = _moodOf();
    final lower = ChatRouter.clean(text);
    return switch (kind) {
      DraftKind.reminder => _reminder(text, lower),
      DraftKind.task => [_task(text, lower)],
      DraftKind.note => [_note(text)],
      DraftKind.memory => await _memory(text),
      // H3b: walang chip na "steps" sa tanong ng uri → task na lang.
      DraftKind.steps => [_task(text, lower)],
    };
  }

  /// B6 implicit learning: "Napansin ko, 5 beses… tatandaan ko 'yan." + memory
  /// draft. Ang controller ang nag-a-auto-save (walang card na lalabas).
  List<ChatEntry> habitOffer(HabitSuggestion s, ZoeLanguage lang) {
    _lang = lang;
    _mood = _moodOf();
    final situation = switch (s.habit) {
      Habit.morning => ZoeSituation.habitMorning,
      Habit.evening => ZoeSituation.habitEvening,
    };
    return [
      TextEntry(fromZoe: true, text: _say(situation, {'count': '${s.count}'})),
      ConfirmEntry.memory(MemoryDraft(content: s.memory(lang), habit: s.habit.name)),
    ];
  }

  /// P1: linya pagka-save ng gusto / ayaw na natutunan nang kusa ("Noted 💜").
  String notedLine(ZoeLanguage lang) {
    _lang = lang;
    _mood = _moodOf();
    return _say(ZoeSituation.prefNoted);
  }

  /// "✖ Wala" / "wag na" sa tanong → maikling sagot, walang card.
  String skipLine(ZoeLanguage lang) {
    _lang = lang;
    return _t("Okay, I won't save anything. 👍", 'Sige, wala akong ise-save. 👍');
  }

  // ───────────────────────── Level 3 Companion memory ─────────────────────────

  /// "Kapag stressed ka, ano'ng nakakatulong?" + chips — isang beses lang
  /// (kahit "✖ Huwag na" ang sagot). null = naitanong na / OFF ang memory.
  Future<ClarifyEntry?> _helpQuestion() async {
    try {
      if (!await _memoryOnSafe() || await _helpAsked()) return null;
      await _markHelpAsked();
    } catch (_) {
      return null; // pumalya ang settings → huwag nang magtanong
    }
    return ClarifyEntry(
      question: _sayFor(CompanionSituation.helpAsk),
      asksHelp: true,
      chips: [
        ClarifyChip.help(_t('🎧 Listen', '🎧 Makinig'), StressHelp.listen.value),
        ClarifyChip.help(_t('💡 Advice', '💡 Payo'), StressHelp.advice.value),
        ClarifyChip.help(_t('😄 Cheer me up', '😄 Pampagaan'), StressHelp.lighten.value),
        ClarifyChip.skip(_t('✖ Never mind', '✖ Huwag na')),
      ],
    );
  }

  /// Linya pagkatapos ma-save ang memory (Accept o chip), ayon sa uri.
  /// Nickname → "{name} na ang itatawag ko sa'yo." (ang BAGONG nickname).
  Future<String> savedLine(FactRead fact, ZoeLanguage lang) async {
    _lang = lang;
    _profile = await _profileSafe();
    await CompanionLines.ensureLoaded();
    switch (fact.kind) {
      case FactKind.nickname:
        return CompanionLines.pick(lang, CompanionSituation.nickSaved,
            style: _profile.style, name: fact.value);
      case FactKind.style:
        return _sayFor(CompanionSituation.styleSaved, style: TalkStyle.fromValue(fact.value));
      case FactKind.stressHelp:
        final help = StressHelp.fromValue(fact.value);
        return _sayFor(help == null ? CompanionSituation.factSaved : CompanionLines.savedFor(help));
      case FactKind.win:
        return _sayFor(CompanionSituation.winSaved);
      case FactKind.routine:
        return _sayFor(CompanionSituation.routineSaved);
      case FactKind.general:
        return _sayFor(CompanionSituation.factSaved);
    }
  }

  /// "✖ Huwag na" sa stress-help na tanong.
  Future<String> helpSkipLine(ZoeLanguage lang) async {
    _lang = lang;
    _profile = await _profileSafe();
    await CompanionLines.ensureLoaded();
    return _sayFor(CompanionSituation.helpSkip);
  }

  // ───────────────────────── Writes (cards) ─────────────────────────

  List<ChatEntry> _reminder(String text, String lower) {
    final time = parseTime(lower);
    var day = _day(lower);
    // chat-1: "every day", "tuwing Lunes", "every month on the 5th".
    final repeat = RepeatParser.read(lower);
    if (repeat != null) {
      final later = time != null && ZoeDate.combine(_today0, time).isAfter(_now());
      day = RepeatParser.firstDate(repeat, today: _today0, day: day, later: later);
    }
    // May oras pero walang araw → today, o bukas kung lumipas na ang oras.
    if (day == null && time != null) {
      final later = ZoeDate.combine(_today0, time).isAfter(_now());
      day = later ? _today0 : _daysAgo(-1);
    }
    var title = TitleCleaner.clean(text);
    // "wake me up at 6am" → walang natirang title, pero malinaw ang ibig sabihin.
    if (title.isEmpty && lower.contains('wake me')) title = 'Wake up';
    if (title.isEmpty && lower.contains('gising')) title = _t('Wake up', 'Gumising');
    return [
      if (repeat != null && repeat.unsupported) TextEntry(fromZoe: true, text: _repeatNote(repeat.repeat)),
      completeReminder(
          ReminderDraft(title: title, date: day, time: time, repeat: repeat?.repeat ?? ReminderRepeat.none)),
    ];
  }

  /// "every weekday" / "every 2 hours" / "every year": hindi pa kaya ng app.
  String _repeatNote(ReminderRepeat near) => switch (near) {
        ReminderRepeat.daily => _t(
            "I can only repeat daily, weekly or monthly for now, so I set this one to daily. You can change it on the card.",
            'Araw-araw, linggo-linggo at buwan-buwan pa lang ang kaya kong ulitin, kaya araw-araw muna ito. Pwede mong palitan sa card.'),
        ReminderRepeat.weekly => _t(
            "I can only repeat daily, weekly or monthly for now, so I set this one to weekly. You can change it on the card.",
            'Araw-araw, linggo-linggo at buwan-buwan pa lang ang kaya kong ulitin, kaya linggo-linggo muna ito. Pwede mong palitan sa card.'),
        _ => _t("I can't repeat a reminder every year yet, so this one is for one time only.",
            'Hindi ko pa kayang mag-ulit taon-taon, kaya isang beses lang muna ito.'),
      };

  /// Kulang ang title → itanong. Kulang ang oras → chips. Kumpleto → card.
  ChatEntry completeReminder(ReminderDraft d) {
    if (d.title.isEmpty) {
      return ClarifyEntry(
        question: _say(ZoeSituation.askReminderTitle),
        reminder: d,
      );
    }
    if (d.time == null) {
      return ClarifyEntry(
        question: _say(ZoeSituation.askTime),
        reminder: d.copyWith(date: d.date ?? _daysAgo(-1)),
        chips: [
          const ClarifyChip('8 AM', TimeOfDay(hour: 8, minute: 0)),
          const ClarifyChip('12 PM', TimeOfDay(hour: 12, minute: 0)),
          const ClarifyChip('7 PM', TimeOfDay(hour: 19, minute: 0)),
          ClarifyChip(_t('Other', 'Iba pa'), null),
        ],
      );
    }
    return ConfirmEntry.reminder(d.copyWith(date: d.date ?? _today0));
  }

  ChatEntry _task(String text, String lower) {
    final time = parseTime(lower);
    final draft = TaskDraft(
      title: TitleCleaner.clean(text),
      date: _day(lower) ?? (time == null ? null : _today0), // may oras → today
      time: time,
    );
    if (draft.title.isEmpty) {
      return ClarifyEntry(
        question: _say(ZoeSituation.askTaskTitle),
        task: draft,
      );
    }
    return ConfirmEntry.task(draft);
  }

  /// Memory card. OFF ang long-term memory → paliwanag + note card na lang.
  Future<List<ChatEntry>> _memory(String text) async {
    final display = TextNormalizer.normalize(text, forDisplay: true);
    // Level 3: nickname / style / stress help → malinaw na salita sa card
    // ("Tawagin akong AC"). Iba pa → ang sinabi ng user.
    final fact = CompanionFacts.read(display);
    final content = CompanionFacts.cardText(fact, tagalog: _lang != ZoeLanguage.english) ??
        MemoryRules.extract(display);
    if (content.isEmpty) return [_note(text)];
    if (!await _memoryOnSafe()) {
      return [
        TextEntry(fromZoe: true, text: _say(ZoeSituation.memoryOff)),
        ConfirmEntry.note(NoteDraft(content: content)),
      ];
    }
    return [ConfirmEntry.memory(MemoryDraft(content: content))];
  }

  /// P1: gusto / ayaw na natutunan nang kusa ("ayoko ng maagang meeting") →
  /// memory draft na tahimik (auto-save + "Noted 💜"). OFF ang long-term
  /// memory → gaya ng dati (hindi humingi ang user na tandaan, kaya walang
  /// "naka-OFF" na paliwanag).
  Future<List<ChatEntry>> _learned(String text, ChatRoute route, String lower) async {
    final content = MemoryRules.extract(TextNormalizer.normalize(text, forDisplay: true));
    if (content.isEmpty || !await _memoryOnSafe()) return _fallback(route, text, lower);
    return [ConfirmEntry.memory(MemoryDraft(content: content, quiet: true))];
  }

  // ───────────────────────── P2: Plans ─────────────────────────

  /// P2: balak na may kailan → [planEntry] (ang controller ang nagse-save
  /// agad, walang card). Hindi pala balak / OFF ang long-term memory →
  /// ang dating daan ([_fallback]).
  Future<List<ChatEntry>> _plan(String text, ChatRoute route, String lower) async {
    final read = PlanRules.read(text, now: _now());
    if (read == null || !await _memoryOnSafe()) return _fallback(route, text, lower);
    return [planEntry(PlanDraft(text: read.text, day: read.day, time: read.time))];
  }

  /// "Sige, tatandaan ko — ipapaalala ko bukas pagbukas mo ng chat. 😊"
  ///   [⏰ Gawing reminder] [✅ Gawing task] [✖ Huwag na]
  ClarifyEntry planEntry(PlanDraft p) => ClarifyEntry(
        question: _say(ZoeSituation.planSaved, {'when': _planWhen(p)}),
        plan: p,
        chips: [
          ClarifyChip.plan(_t('⏰ Make it a reminder', '⏰ Gawing reminder'), PlanAction.reminder),
          ClarifyChip.plan(_t('✅ Make it a task', '✅ Gawing task'), PlanAction.task),
          ClarifyChip.plan(_t('✖ Never mind', '✖ Huwag na'), PlanAction.undo),
        ],
      );

  /// "bukas" / "mamaya" / "sa Sabado, 7:00 PM" (English: "tomorrow"…).
  String _planWhen(PlanDraft p) =>
      PlanRules.whenLabel(p.day, p.time, now: _now(), english: _lang == ZoeLanguage.english);

  /// Sagot pagkatapos pumili / mag-type sa plan (P2 / P3). Ang controller ang
  /// nagpapalit ng estado sa database.
  ///   reminder → reminder card (o "Anong oras?" kapag walang oras)
  ///   task     → task card
  ///   undo / yes / later / no → maikling linya
  List<ChatEntry> afterPlan(PlanAction action, PlanDraft p, ZoeLanguage lang) {
    _lang = lang;
    _mood = _moodOf();
    final title = PlanRules.title(p.text);
    return switch (action) {
      PlanAction.reminder => [completeReminder(ReminderDraft(title: title, date: p.day, time: p.time))],
      PlanAction.task => [ConfirmEntry.task(TaskDraft(title: title, date: p.day, time: p.time))],
      PlanAction.undo => [TextEntry(fromZoe: true, text: _say(ZoeSituation.planUndo))],
      PlanAction.yes => [TextEntry(fromZoe: true, text: _say(ZoeSituation.planYes))],
      PlanAction.later => [TextEntry(fromZoe: true, text: _say(ZoeSituation.planLater))],
      PlanAction.no => [TextEntry(fromZoe: true, text: _say(ZoeSituation.planNo))],
    };
  }

  // ───────────────────────── P3: paalala sa chat ─────────────────────────

  /// "Uy, kahapon sabi mo: “…”. Tuloy ba today? 😊" — bawat balak ay may
  /// sariling chips; ang sobra → "May 2 pang plans ka today…".
  ///   today: [👍 Oo, tuloy] [⏳ Mamaya] [✖ Hindi na]
  ///   again: [👍 Oo, tuloy] [✖ Hindi na]
  ///   late:  [👍 Oo, natuloy] [✖ Hindi]
  /// Ang controller ang nagmamarka na naipaalala na (nudged).
  List<ChatEntry> nudgeEntries(NudgeBatch batch, ZoeLanguage lang) {
    _lang = lang;
    _mood = _moodOf();
    final english = _lang == ZoeLanguage.english;
    final out = <ChatEntry>[];
    for (final n in batch.nudges) {
      final p = n.plan;
      final DateTime day;
      try {
        day = p.day;
      } catch (_) {
        continue;
      }
      final vars = {'plan': p.text, 'ago': PlanNudger.ago(p.createdAt, _now(), english: english)};
      final yes = ClarifyChip.plan(_t('👍 Yes', '👍 Oo, tuloy'), PlanAction.yes);
      final no = ClarifyChip.plan(_t('✖ Not anymore', '✖ Hindi na'), PlanAction.no);
      final (situation, chips) = switch (n.kind) {
        NudgeKind.today => (
            ZoeSituation.planNudgeToday,
            [yes, ClarifyChip.plan(_t('⏳ Later', '⏳ Mamaya'), PlanAction.later), no],
          ),
        NudgeKind.again => (ZoeSituation.planNudgeAgain, [yes, no]),
        NudgeKind.late => (
            ZoeSituation.planNudgeLate,
            [
              ClarifyChip.plan(_t('👍 Yes, it did', '👍 Oo, natuloy'), PlanAction.yes),
              ClarifyChip.plan(_t('✖ No', '✖ Hindi'), PlanAction.no),
            ],
          ),
      };
      out.add(ClarifyEntry(
        question: _say(situation, vars),
        chips: chips,
        plan: PlanDraft(text: p.text, day: day, time: p.time),
        planId: p.id,
        planNudge: true,
      ));
    }
    if (out.isNotEmpty && batch.more > 0) {
      out.add(TextEntry(fromZoe: true, text: _say(ZoeSituation.planMore, {'count': '${batch.more}'})));
    }
    return out;
  }

  /// Mga balak sa [day] (OFF ang memory / pumalya → wala).
  Future<List<Plan>> _plansSafe(DateTime day) async {
    try {
      if (!await _memoryOnSafe()) return const [];
      return await _plansOn(day);
    } catch (_) {
      return const [];
    }
  }

  /// P1 / P2 na hindi natuloy → ang dating daan: hindi sigurado na reminder /
  /// task → "Reminder ba 'to, task, o note?"; iba pa → karaniwang sagot.
  Future<List<ChatEntry>> _fallback(ChatRoute route, String text, String lower) async {
    if (!route.sure && _isCreate(route.intent)) {
      return [askKind(text, memory: route.memoryChip)];
    }
    return _answer(route.intent, text, lower);
  }

  ChatEntry _note(String text) {
    // "i-note mo: abc" → kunin ang nasa likod ng ":" kung meron.
    // Hindi kasama ang ":" ng oras ("5:30").
    final colon = text.indexOf(RegExp(r':(?!\d\d)'));
    var content = colon >= 0 ? text.substring(colon + 1) : text;
    if (colon < 0) {
      for (final p in [
        r'\bzoe\b[,]?',
        r'^\s*((hey|hi|hello|uy|oy|yo|beh|ok|okay|sige|please|pls)[\s,!.]+)+',
        r'\b(pa-?|paki-?)?(i-?save|i-?note|save|note)\s+(mo|nga)(\s+(nga|ito|to|lang|this))*(\s+as\s+(a\s+)?note)?\b',
        r'\b(pa|paki)-?(note|save)\b(\s+(nga|mo|lang))*',
        r'\b(save|add)\s+(this\s+|it\s+)?(as\s+)?(a\s+)?(new\s+)?note\b',
        r'\bnote\s+(this|it)\b',
        r'\bnew\s+note\b',
        r'\b(paki[\s-]?)?tandaan\s+mo(\s+(ito|to|yan|yun|iyan|iyon))?(\s+na)?\b',
        // F1: "… pakitandaan", "tandaan yan", "remember it / mo" (kahit nasa dulo)
        r'\bpakitandaan\b|\btandaan\s+(yan|yun|iyan|iyon|ito|to)\b',
        r'\bremember\s+(it|mo|yan|yun)\b',
        r'\b(write|jot)\s+(this|it|that)\s+down\b',
        r'\bremember\s+(that|this)\b',
        r'\b(keep|save)\s+(this|it)(\s+for\s+me)?\b',
        r'\b(please\s+)?(take\s+)?note(\s+down)?\s+(that|of)\b',
        r'\btake\s+note\b',
        r'\b(isulat|i-?lista)\s+mo(\s+(nga|ito|to))*(\s+na)?\b',
      ]) {
        content = content.replaceAll(RegExp(p, caseSensitive: false), ' ');
      }
    }
    content = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    content = content.replaceAll(RegExp(r'^[\s,.:;-]+'), '');

    final draft = NoteDraft(content: content);
    if (content.isEmpty) {
      return ClarifyEntry(
        question: _say(ZoeSituation.askNote),
        note: draft,
      );
    }
    return ConfirmEntry.note(draft);
  }

  // ───────────────────────── Reads (answer cards) ─────────────────────────
  // Deterministic code ang nagbabasa ng SQLite — ganito rin sa Memory Engine.

  /// "ano locker code ko?" → Retriever (notes + memories + reminders + tasks).
  /// Ang note / memory / item mismo ang ipinapakita — walang iniimbento si Zoe.
  /// Rows = mga source (hanggang 3), napipindot para buksan.
  ///
  /// R2: sigurado → "Ito ang nakita ko…" · hindi sigurado → "Baka ito? 🤔 …"
  /// (parehong source at rows; ang linya lang ang nag-iiba) · wala → tapat
  /// na "wala akong nakita".
  ///
  /// [words] (B6) = mga salitang pinili ni Qwen MULA sa mensahe ("gamot, mama").
  /// Iyon ang hahanapin; kapag wala, ang buong tanong ulit.
  ///
  /// R5: hanggang [RagSession.keep] ang tinatandaan (para sa "yung isa pa").
  Future<ChatEntry> _searchNotes(String lower, {List<String> words = const []}) async {
    final useMemories = await _memoryOnSafe();
    var query = words.isEmpty ? lower : words.join(' ');
    var hits = await _find(query, useMemories);
    if (hits.isEmpty && words.isNotEmpty) {
      query = lower;
      hits = await _find(lower, useMemories);
    }
    // H6b: wala sa notes → baka tanong ng kaalaman ("ano ang inflation?").
    // Mahigpit dito (parang personal): tanong tungkol sa sariling data ito.
    if (hits.isEmpty) {
      final know = await _knowledgeInstead(lower) ?? await _knowledgeAnswer(lower, strict: true);
      if (know != null) return know;
    }
    return _searchResult(query, hits, miss: lower, searched: words);
  }

  /// R6: may item bang may [word]? (Para hindi matuto ng salitang kilala na.)
  Future<bool> _isKnownWord(String word) async =>
      (await _find(word, await _memoryOnSafe())).isNotEmpty;

  /// Retriever; pumalya → walang nahanap (hindi nagka-crash ang chat).
  Future<List<RetrievalHit>> _find(String q, bool useMemories) async {
    try {
      return await _retriever.search(q, includeMemories: useMemories, limit: RagSession.keep);
    } catch (_) {
      return const [];
    }
  }

  /// Sagot mula sa nahanap + bagong [RagSession].
  /// [miss] = itatala sa "Hindi nahanap" (Developer) kapag walang nahanap.
  /// [searched] = mga salitang ipapakita sa chip ("Hinanap…: gamot, mama").
  /// [swapped] (R5) = galing sa "eh kay papa?" → ipinapakita ang hinanap.
  /// R6: itinatala sa search_log; tumama nang sigurado pagkatapos pumalya →
  /// baka may bagong salitang matututunan (RagLearning).
  Future<ChatEntry> _searchResult(
    String query,
    List<RetrievalHit> hits, {
    required String miss,
    List<String> searched = const [],
    bool swapped = false,
  }) async {
    _session = RagSession(query: query, hits: hits, at: _now());
    await _learning.searched(question: miss, query: query, hits: hits, isKnown: _isKnownWord);

    if (hits.isEmpty) {
      // B6: para makita sa Developer kung anong tanong ang pumapalya (RAM lang).
      SearchMisses.record(miss);
      // R5: hindi na "sa notes" lang — kasama ang reminders + tasks (R4).
      final where =
          _t('Searched your notes, reminders and tasks', 'Hinanap sa notes, reminders at tasks mo');
      return AnswerEntry(
        assumption: searched.isEmpty ? where : '$where: ${searched.join(', ')}',
        text: _say(ZoeSituation.noteNotFound),
      );
    }

    return _answerFor(
      hits.first,
      query,
      hits.take(3).toList(),
      note: swapped && searched.isNotEmpty
          ? '${_t('searched', 'hinanap')}: ${searched.join(', ')}'
          : null,
    );
  }

  /// Ang sagot para sa [top] (note, memory, reminder o task).
  /// [rowHits] = mga source sa ilalim (naka-grupo ayon sa uri).
  /// [forceMaybe] (R5) = "hindi yan" → ang susunod ay laging "Baka ito? 🤔".
  /// [label] (R5) = kapalit ng chip ("Iba pang nakita (2 sa 3)").
  /// [note] (R5) = idinudugtong sa chip ("Galing sa notes mo · hinanap: gamot, papa").
  AnswerEntry _answerFor(
    RetrievalHit top,
    String query,
    List<RetrievalHit> rowHits, {
    bool forceMaybe = false,
    String? label,
    String? note,
  }) {
    final best = top.doc;
    final sure = top.isSure && !forceMaybe;
    // R4: mga source, naka-grupo ayon sa uri (ang uri ng sagot muna).
    final rows = _groupedRows(rowHits);
    final chip = label ?? (note == null ? _sourceLabel(best) : '${_sourceLabel(best)} · $note');
    if (best.isItem) return _itemAnswer(top, query, rows, sure: sure, chip: chip);

    // R3: ang linyang tumama lang (naka-bold ang mga salita ng tanong),
    // hindi na ang unang 300 letra ng buong note.
    final snip = Snippet.of(best.text, query);
    final ZoeSituation line;
    if (best.isMemory) {
      line = sure ? ZoeSituation.memoryFound : ZoeSituation.memoryMaybe;
    } else {
      line = sure ? ZoeSituation.noteFound : ZoeSituation.noteMaybe;
    }
    final text = _say(line, best.isMemory ? {'memory': snip.text} : {'note': snip.text});
    // Nasa dulo ng linya ang {note} / {memory} → doon ang bold.
    final at = snip.isEmpty ? -1 : text.lastIndexOf(snip.text);
    return AnswerEntry(
      assumption: chip,
      text: text,
      bold: at < 0 ? const [] : snip.shift(at).bold,
      more: snip.partial && !best.isMemory
          ? AnswerLink(_t('Full note →', 'Buong note →'), '/notes/edit/${best.id}')
          : null,
      rows: rows,
    );
  }

  /// "Galing sa notes mo" / "Galing sa sinabi mo sa akin" / "Galing sa reminders mo"…
  String _sourceLabel(RetrievalDoc d) => switch (d.source) {
        RetrievalSource.note => _t('From your notes', 'Galing sa notes mo'),
        RetrievalSource.memory => _t('From what you told me', 'Galing sa sinabi mo sa akin'),
        RetrievalSource.reminder => _t('From your reminders', 'Galing sa reminders mo'),
        RetrievalSource.task => _t('From your tasks', 'Galing sa tasks mo'),
      };

  /// R4: reminder / task ang sagot.
  ///   "May reminder ka: **Dentist** appointment — Dec 3, 3:00 PM"
  ///   "May task ka: Ayusin ang **resume** — walang petsa"
  /// Naka-bold ang salita ng tanong sa title. Ang row ang nagbubukas ng item.
  AnswerEntry _itemAnswer(
    RetrievalHit top,
    String query,
    List<AnswerRow> rows, {
    required bool sure,
    required String chip,
  }) {
    final d = top.doc;
    final reminder = d.source == RetrievalSource.reminder;
    final snip = Snippet.of(d.title, query);
    final item = '${snip.text} — ${_itemWhen(d)}';
    final ZoeSituation line;
    if (reminder) {
      line = sure ? ZoeSituation.reminderFound : ZoeSituation.reminderMaybe;
    } else {
      line = sure ? ZoeSituation.taskFound : ZoeSituation.taskMaybe;
    }
    final text = _say(line, {'item': item});
    final at = snip.isEmpty ? -1 : text.lastIndexOf(item);
    return AnswerEntry(
      assumption: chip,
      text: text,
      bold: at < 0 ? const [] : snip.shift(at).bold,
      rows: rows,
    );
  }

  // ───────────────────────── R5: follow-up ─────────────────────────

  /// Follow-up sa [s] ("eh kay papa?", "yung isa pa", "hindi yan", "buksan mo",
  /// "oo"). null = hindi follow-up → normal na reply.
  Future<List<ChatEntry>?> _followUp(RagSession s, String text) async {
    final follow = RagFollowUp.read(text);
    if (follow == null) {
      // "oo" / "yan nga" / "tama" pagkatapos ng sagot → "Ayun! 👍".
      // R6: sine-save bilang "tama ang sagot" (feedback +).
      if (s.hasHits && ContextReplies.isYes(text)) {
        _session = s;
        final cur = s.current;
        if (cur != null) await _learning.confirmed(RagLearning.keyOf(cur.doc));
        return [TextEntry(fromZoe: true, text: _say(ZoeSituation.ragConfirmed))];
      }
      return null;
    }
    switch (follow.kind) {
      case FollowUpKind.more:
        if (!s.hasHits) {
          _session = s;
          return [TextEntry(fromZoe: true, text: _say(ZoeSituation.ragNothingToOpen))];
        }
        return [await _nextAnswer(s, rejected: false)];
      case FollowUpKind.reject:
        // "hindi" sa "wala akong nakita" → hindi tungkol sa sagot; normal na reply.
        if (!s.hasHits) return null;
        return [await _nextAnswer(s, rejected: true)];
      case FollowUpKind.open:
        return [await _openCurrent(s)];
      case FollowUpKind.swap:
        // "salamat naman", "ayos naman", "kumusta si mama?" → hindi paghahanap.
        // "eh yung task?" → askKind sa router ("task" lang) — pero kung walang
        // oras / araw, follow-up ito ng paghahanap, hindi bagong task.
        final route = ChatRouter.of(text);
        final lower = ChatRouter.clean(text);
        final noWhen = parseTime(lower) == null && _day(lower) == null;
        final fits = route.route == ZoeRoute.unknown ||
            route.route == ZoeRoute.search ||
            (route.route == ZoeRoute.askKind && noWhen);
        if (!fits || route.tone != UserTone.neutral) return null;
        return [await _swapSearch(s, text)];
    }
  }

  /// "yung isa pa" / "hindi yan" → ang susunod na nahanap (hindi pa tinanggihan).
  /// Wala na → tapat na "wala na akong ibang nakita".
  /// R6: "hindi yan" → sine-save bilang mali (feedback −).
  Future<ChatEntry> _nextAnswer(RagSession s, {required bool rejected}) async {
    final current = s.current;
    if (rejected && current != null) {
      s.rejected.add(RagSession.keyOf(current.doc));
      await _learning.rejected(RagLearning.keyOf(current.doc), query: s.query);
    }
    _session = s;
    final next = s.nextIndex();
    if (next == null) {
      return TextEntry(
        fromZoe: true,
        text: _say(rejected ? ZoeSituation.ragRejectNoMore : ZoeSituation.ragNoMore),
      );
    }
    s.shown = next;
    final (pos, total) = s.positionOf(next);
    final rows = s.remainingFrom(next).take(3).toList();
    _learning.showing(rows);
    return _answerFor(
      s.hits[next],
      s.query,
      rows,
      forceMaybe: rejected,
      label: _t('Another match ($pos of $total)', 'Iba pang nakita ($pos sa $total)'),
    );
  }

  /// "buksan mo" → ang ipinapakita ngayon. Note / reminder / task → route para
  /// sa screen ([takeOpen]). Memory → walang page, ang buong sinabi na lang.
  /// R6: sine-save bilang tama (feedback +).
  Future<ChatEntry> _openCurrent(RagSession s) async {
    _session = s;
    final hit = s.current;
    if (hit == null) {
      return TextEntry(fromZoe: true, text: _say(ZoeSituation.ragNothingToOpen));
    }
    final d = hit.doc;
    await _learning.opened(RagLearning.keyOf(d));
    if (d.isMemory) {
      return TextEntry(fromZoe: true, text: _say(ZoeSituation.ragOpenMemory, {'memory': d.text}));
    }
    _openRoute = _sourceRow(d).route;
    final title = d.isNote ? Note.titleFrom(d.title, d.text) : d.title;
    return TextEntry(fromZoe: true, text: _say(ZoeSituation.ragOpen, {'title': title}));
  }

  /// "eh kay papa?" → pagsamahin sa huling tanong (RagFollowUp.swapQueries),
  /// hanapin lahat ng posibilidad, at piliin ang pinakamagandang sagot:
  /// ibang item kaysa sa ipinakita na (ibang tao / bagay ang tinatanong),
  /// sigurado, mas maraming tumama. Pare-pareho → ang mas maagang posibilidad.
  Future<ChatEntry> _swapSearch(RagSession s, String text) async {
    final queries = RagFollowUp.swapQueries(s.query, text);
    final lower = ChatRouter.clean(text);
    if (queries.isEmpty) return _searchNotes(lower);

    final useMemories = await _memoryOnSafe();
    final shown = s.current == null ? null : RagSession.keyOf(s.current!.doc);
    var bestQuery = queries.first;
    var bestHits = const <RetrievalHit>[];
    var bestScore = -1.0;
    for (final q in queries) {
      final hits = await _find(q, useMemories);
      if (hits.isEmpty) continue;
      final top = hits.first;
      final score = (RagSession.keyOf(top.doc) != shown ? 2.0 : 0.0) +
          (top.isSure ? 1.0 : 0.0) +
          top.coverage * 0.5;
      if (score > bestScore) {
        bestScore = score;
        bestQuery = q;
        bestHits = hits;
      }
    }
    return _searchResult(
      bestQuery,
      bestHits,
      miss: bestQuery,
      searched: bestQuery.split(' '),
      swapped: true,
    );
  }

  /// R4: mga source, naka-grupo ayon sa uri. Ang uri ng unang sagot muna,
  /// tapos ang iba ayon sa pagkakasunod nila sa resulta.
  List<AnswerRow> _groupedRows(List<RetrievalHit> hits) {
    final order = <RetrievalSource>[];
    for (final h in hits) {
      if (!order.contains(h.doc.source)) order.add(h.doc.source);
    }
    return [
      for (final source in order)
        for (final h in hits)
          if (h.doc.source == source) _sourceRow(h.doc),
    ];
  }

  /// "📝 Wifi · Nov 18" → bubuksan ang note. "💜 Mas gusto ko… · Nov 2" → hindi
  /// napipindot (walang listahan ng memories sa app — ON/OFF lang sa Settings).
  /// R4: "⏰ Dentist appointment · Dec 3" → bubuksan ang reminder (read-only
  /// kapag tapos na) · "✅ Ayusin ang resume · walang petsa" → bubuksan ang task.
  AnswerRow _sourceRow(RetrievalDoc d) => switch (d.source) {
        RetrievalSource.note => AnswerRow(
            AnswerTone.note,
            '${d.title} · ${ZoeDate.short(d.updatedAt)}',
            route: '/notes/edit/${d.id}',
          ),
        RetrievalSource.memory => AnswerRow(
            AnswerTone.memory,
            '${d.title} · ${ZoeDate.short(d.updatedAt)}',
          ),
        RetrievalSource.reminder => AnswerRow(
            AnswerTone.reminder,
            '${d.title} · ${_itemWhen(d, short: true)}',
            route: d.done ? '/reminders/edit/${d.id}?view=1' : '/reminders/edit/${d.id}',
          ),
        RetrievalSource.task => AnswerRow(
            d.done ? AnswerTone.done : AnswerTone.event,
            '${d.title} · ${_itemWhen(d, short: true)}',
            route: '/tasks/edit/${d.id}',
          ),
      };

  /// R4: kailan ang reminder / task, ayon sa language.
  ///   reminder: "Dec 3, 3:00 PM" · "araw-araw, 8:00 AM" / "every day, 8:00 AM"
  ///             · "tuwing Lunes, 7:00 PM" · "buwan-buwan (ika-15), 9:00 AM"
  ///             · tapos na (one-time) → "Dec 3, 3:00 PM (tapos na ✓)"
  ///   task:     "Dec 5, 9:00 AM" · "walang petsa" / "no date" · "tapos na ✓"
  /// [short] = para sa row (walang oras).
  String _itemWhen(RetrievalDoc d, {bool short = false}) {
    final day = _parseDay(d.date);
    final time = short ? null : _parseTime(d.time);
    final doneMark = _t('done ✓', 'tapos na ✓');

    if (d.source == RetrievalSource.task) {
      if (d.done) return doneMark;
      if (day == null) return _t('no date', 'walang petsa');
      return [ZoeDate.short(day), if (time != null) time].join(', ');
    }

    final String? span;
    switch (d.repeat) {
      case 'daily':
        span = _t('every day', 'araw-araw');
      case 'weekly':
        span = day == null ? null : _t('every ${ZoeDate.weekday(day)}', 'tuwing ${_tlWeekday(day)}');
      case 'monthly':
        span = day == null
            ? null
            : _t('every month (day ${day.day})', 'buwan-buwan (ika-${day.day})');
      default:
        span = day == null ? null : ZoeDate.short(day);
    }
    final out = [if (span != null) span, if (time != null) time].join(', ');
    if (!d.done) return out;
    return out.isEmpty ? doneMark : '$out ($doneMark)';
  }

  static const _tlWeekdays = [
    'Lunes', 'Martes', 'Miyerkules', 'Huwebes', 'Biyernes', 'Sabado', 'Linggo',
  ];

  static String _tlWeekday(DateTime d) => _tlWeekdays[d.weekday - 1];

  /// 'yyyy-MM-dd' → araw. Mali / wala → null (hindi nagka-crash ang sagot).
  static DateTime? _parseDay(String? key) {
    if (key == null || key.isEmpty) return null;
    try {
      return ZoeDate.parseKey(key);
    } catch (_) {
      return null;
    }
  }

  /// 'HH:mm' → "3:00 PM". Mali / wala → null.
  static String? _parseTime(String? hhmm) {
    if (hhmm == null || hhmm.isEmpty) return null;
    try {
      return ZoeDate.prettyTime(ZoeDate.parseTime(hhmm));
    } catch (_) {
      return null;
    }
  }

  /// Memory Recall (code, walang Qwen). OFF ang long-term memory / pumalya → null.
  /// R6: kasama ang natutunang salita (iisang vocabulary sa search), at ang
  /// memory na naalala ay +1 use_count (mas malakas).
  Future<RecallHit?> _recall(String lower) async {
    try {
      if (!await _memoryOnSafe()) return null;
      final learned = await _learning.snapshot();
      final hit = MemoryRecall.check(lower, await _memoriesOf(), learned: learned.synonyms);
      if (hit != null) await _learning.memoryUsed(content: hit.fact.memory);
      return hit;
    } catch (_) {
      return null;
    }
  }

  /// Long-term memory ON? Kapag pumalya ang database → OFF (ligtas).
  Future<bool> _memoryOnSafe() async {
    try {
      return await _memoryOn();
    } catch (_) {
      return false;
    }
  }

  /// "89+9", "what is 12 x 3?", "100 / 8" → "100 ÷ 8 = 12.5". null = hindi math.
  String? _math(String lower) {
    // H6b: "25 times 4", "100 divided by 5", "7 plus 8" → simbolo.
    lower = lower
        .replaceAllMapped(RegExp(r'(\d)\s+(?:times|multiplied by|beses)\s+(?=-?\d)'), (m) => '${m[1]} * ')
        .replaceAllMapped(RegExp(r'(\d)\s+(?:divided by|hinati sa|over)\s+(?=-?\d)'), (m) => '${m[1]} / ')
        .replaceAllMapped(RegExp(r'(\d)\s+(?:plus|dagdag|at)\s+(?=-?\d)'), (m) => '${m[1]} + ')
        .replaceAllMapped(RegExp(r'(\d)\s+(?:minus|bawas)\s+(?=-?\d)'), (m) => '${m[1]} - ');
    final m = RegExp(
      r"^(?:(?:what is|what's|ano ang|magkano ang|ilan ang)\s+)?"
      r'(-?\d+(?:\.\d+)?)\s*([+\-*/x×÷])\s*(-?\d+(?:\.\d+)?)\s*[=?]*$',
    ).firstMatch(lower);
    if (m == null) return null;

    final a = double.parse(m.group(1)!);
    final b = double.parse(m.group(3)!);
    final op = m.group(2)!;
    double result;
    String sign;
    if (op == '+') {
      result = a + b;
      sign = '+';
    } else if (op == '-') {
      result = a - b;
      sign = '−';
    } else if (op == '/' || op == '÷') {
      if (b == 0) return _say(ZoeSituation.mathDivideByZero);
      result = a / b;
      sign = '÷';
    } else {
      result = a * b; // *, x, ×
      sign = '×';
    }
    return '${_num(a)} $sign ${_num(b)} = ${_num(result)}';
  }

  /// 98.0 → "98", 12.5 → "12.5", 0.333333 → "0.3333".
  String _num(double n) {
    if (n == n.roundToDouble() && n.abs() < 1e15) return n.round().toString();
    return n.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');
  }

  /// Ano ang naka-schedule sa [day] (today, bukas, o "sa Sabado").
  /// P3: kasama ang mga balak na natandaan sa usapan (plans).
  Future<ChatEntry> _scheduleOn(DateTime day) async {
    final isToday = ZoeDate.sameDay(day, _today0);
    final label = ZoeDate.pretty(day);
    final reminders = await _reminders.getForDay(day);
    final tasks = (await _tasks.getAll()).where((t) => t.date == ZoeDate.key(day)).toList();
    final pending = tasks.where((t) => !t.isDone).toList();
    final done = tasks.length - pending.length;
    // P3: mga balak na natandaan sa usapan ("ano plano ko bukas?").
    final plans = await _plansSafe(day);

    final names = [
      ...pending.take(3).map((t) => t.title),
      ...reminders.take(2).map((r) => r.title),
      ...plans.take(2).map((p) => PlanRules.title(p.text)),
    ];
    final items = names.join(', ');
    final String text;
    if (isToday) {
      text = names.isEmpty
          ? _say(ZoeSituation.todayFree)
          : _say(ZoeSituation.todayList, {'items': items});
    } else {
      text = names.isEmpty
          ? _say(ZoeSituation.dayFree, {'day': label})
          : _say(ZoeSituation.dayList, {'day': label, 'items': items});
    }

    return AnswerEntry(
      assumption: isToday ? 'Assuming today, $label' : 'Assuming $label',
      text: text,
      rows: [
        if (pending.isNotEmpty)
          AnswerRow(AnswerTone.event, '${pending.length} ${_plural(pending.length, 'task')} to do'),
        if (done > 0) AnswerRow(AnswerTone.done, '$done ${_plural(done, 'task')} completed'),
        if (reminders.isNotEmpty)
          AnswerRow(
            AnswerTone.reminder,
            '${reminders.length} ${_plural(reminders.length, 'reminder')}'
            ' · ${ZoeDate.prettyTime(ZoeDate.parseTime(reminders.first.time))}',
          ),
        if (plans.isNotEmpty)
          AnswerRow(AnswerTone.memory, '${plans.length} ${_plural(plans.length, 'plan')} · ${plans.first.text}'),
      ],
    );
  }

  /// "ano ginawa ko kahapon / last week / this month?" — galing sa HISTORY:
  ///   tasks     → completion_history (kasama ang na-delete na task)
  ///   reminders → reminder_occurrences na 'done' sa saklaw
  ///               (kaya kasama pa rin ang daily reminder kahit na-done ulit ngayon)
  /// [withMissed] = "ano mga tasks ko kahapon?" → may rows din ng na-miss.
  Future<ChatEntry> _doneIn(HistoryRange range, {bool withMissed = false}) async {
    final tasks = await _tasks.getCompleted(from: range.from, to: range.to);
    final reminders = await _reminders.getOccurrences(
      from: range.from,
      to: range.to,
      status: OccurrenceStatus.done,
    );
    final items = <(String, String)>[
      for (final t in tasks) (ZoeDate.key(t.completedAt), t.title),
      for (final o in reminders) (o.day, o.title),
    ];
    final names = _unique(_newestFirst(items));

    var missedTasks = 0;
    var missedReminders = 0;
    if (withMissed) {
      missedTasks = (await _tasks.getMissed(
              from: ZoeDate.key(range.from), to: ZoeDate.key(range.to)))
          .length;
      missedReminders = (await _reminders.getOccurrences(
              from: range.from, to: range.to, status: OccurrenceStatus.missed))
          .length;
    }

    final String text;
    if (range.isSingleDay) {
      text = names.isEmpty
          ? _say(ZoeSituation.doneNone)
          : _say(ZoeSituation.doneList, {'items': _listOf(names)});
    } else {
      final span = _span(range);
      text = names.isEmpty
          ? _say(ZoeSituation.doneRangeNone, {'range': span})
          : _say(ZoeSituation.doneRangeList, {'range': span, 'items': _listOf(names)});
    }

    return AnswerEntry(
      assumption: _rangeChip(range),
      text: text,
      rows: [
        if (tasks.isNotEmpty)
          AnswerRow(AnswerTone.done, '${tasks.length} ${_plural(tasks.length, 'task')} completed'),
        if (reminders.isNotEmpty)
          AnswerRow(AnswerTone.reminder,
              '${reminders.length} ${_plural(reminders.length, 'reminder')} done'),
        if (missedTasks > 0)
          AnswerRow(AnswerTone.missed, '$missedTasks missed ${_plural(missedTasks, 'task')}'),
        if (missedReminders > 0)
          AnswerRow(AnswerTone.missed,
              '$missedReminders missed ${_plural(missedReminders, 'reminder')}'),
      ],
    );
  }

  /// "ano na-miss ko (last week)?" — tasks + reminders sa saklaw.
  /// Default: huling [missedDays] araw (kasama ngayon). Galing sa HISTORY:
  ///   tasks     → task_history na 'missed'
  ///   reminders → reminder_occurrences na 'missed' (mga lumipas na araw)
  ///               + ngayong araw (kung kasama sa saklaw): lumipas na ang oras,
  ///               walang Done / Dismiss / Snooze (parehong patakaran ng Home)
  Future<ChatEntry> _missedIn(HistoryRange range) async {
    final now = _now();
    final today = _today0;
    final yesterday = _daysAgo(1);

    var active = const <int, DateTime>{};
    try {
      active = await _activeAlarms();
    } catch (_) {
      active = const {};
    }
    // I-record muna ang mga bagong missed (gaya ng Home / History screen).
    // Kapag pumalya, tuloy pa rin — babasahin ang naka-record na.
    try {
      await _reminders.recordMissed(pending: active, now: now);
      await _tasks.recordMissed(now: now);
    } catch (_) {}

    // (araw, title) — para maayos mula pinakabago.
    final items = <(String, String)>[];

    final tasks =
        await _tasks.getMissed(from: ZoeDate.key(range.from), to: ZoeDate.key(range.to));
    for (final row in tasks) {
      items.add((row['day'] as String, row['title'] as String));
    }

    var reminderCount = 0;
    final pastTo = range.to.isBefore(yesterday) ? range.to : yesterday;
    if (!pastTo.isBefore(range.from)) {
      final past = await _reminders.getOccurrences(
        from: range.from,
        to: pastTo,
        status: OccurrenceStatus.missed,
      );
      reminderCount += past.length;
      for (final o in past) {
        items.add((o.day, o.title));
      }
    }

    if (!range.to.isBefore(today) && !range.from.isAfter(today)) {
      for (final r in await _reminders.getForDay(today)) {
        final at = ReminderStatusRules.occurrenceTime(r, today);
        final pendingAt = active[r.id];
        final alarmPending = pendingAt != null && _sameMinute(pendingAt, at);
        final status =
            ReminderStatusRules.statusOn(r, today, now: now, alarmPending: alarmPending);
        if (status == ReminderStatus.missed) {
          reminderCount++;
          items.add((ZoeDate.key(today), r.title));
        }
      }
    }

    // Pinakabago muna. Isang beses lang bawat title sa text.
    final names = _unique(_newestFirst(items));

    return AnswerEntry(
      assumption: _rangeChip(range),
      text: names.isEmpty
          ? _say(ZoeSituation.missedNone)
          : _say(ZoeSituation.missedList, {'items': _listOf(names)}),
      rows: [
        if (tasks.isNotEmpty)
          AnswerRow(AnswerTone.missed, '${tasks.length} missed ${_plural(tasks.length, 'task')}'),
        if (reminderCount > 0)
          AnswerRow(AnswerTone.missed,
              '$reminderCount missed ${_plural(reminderCount, 'reminder')}'),
      ],
    );
  }

  /// Isang araw → "Assuming Nov 17, 2026".
  /// Ilang araw → "Huling 7 araw (Nov 12–Nov 18)" / "Last week (Nov 9–Nov 15)".
  String _rangeChip(HistoryRange r) {
    if (r.isSingleDay) return 'Assuming ${ZoeDate.pretty(r.from)}';
    return '${_t(r.en, r.tl)} (${_span(r)})';
  }

  /// "Nov 9–Nov 15"
  static String _span(HistoryRange r) => '${ZoeDate.short(r.from)}–${ZoeDate.short(r.to)}';

  /// Hanggang 4 na pangalan; ang iba ay "at 3 pa" / "and 3 more".
  String _listOf(List<String> names) {
    final shown = names.take(4).join(', ');
    final more = names.length - 4;
    if (more <= 0) return shown;
    return '$shown${_t(' and $more more', ' at $more pa')}';
  }

  /// Pinakabagong araw muna; pareho ang araw → pareho ang dating ayos.
  static List<String> _newestFirst(List<(String, String)> items) {
    final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])];
    indexed.sort((a, b) {
      final byDay = b.$2.$1.compareTo(a.$2.$1);
      return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2.$2];
  }

  // ───────────────────────── Helpers ─────────────────────────

  DateTime _now() => _clock();
  DateTime get _today0 => ZoeDate.dayOnly(_now());

  /// [n] araw bago ngayon (negative = mga araw pagkatapos: -1 = bukas).
  DateTime _daysAgo(int n) => DateTime(_today0.year, _today0.month, _today0.day - n);
  String _plural(int n, String word) => n == 1 ? word : '${word}s';

  /// Walang ulit, pareho ang pagkakasunod.
  static List<String> _unique(Iterable<String> names) => names.toSet().toList();

  static bool _sameMinute(DateTime a, DateTime b) =>
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day &&
      a.hour == b.hour &&
      a.minute == b.minute;

  /// Araw sa mensahe ("bukas", "sa Biyernes", "sa susunod na linggo"…). Tingnan ang WhenParser.
  /// chat-1: "in 3 days" / "in 10 minutes" (lampas hatinggabi → bukas) muna.
  DateTime? _day(String lower) {
    final from = WhenParser.fromNow(lower, now: _now());
    if (from != null) return DateTime(from.at.year, from.at.month, from.at.day);
    return WhenParser.day(lower, now: _now());
  }

  /// "7 PM", "7:30pm", "alas 7 ng gabi", "19:00", "noon" → TimeOfDay.
  /// (Ginagamit din ng ZoeChatController sa chips na "Iba pa".)
  TimeOfDay? parseTime(String lower) {
    final from = WhenParser.fromNow(lower, now: _now());
    if (from != null && from.hasTime) return TimeOfDay(hour: from.at.hour, minute: from.at.minute);
    return WhenParser.time(lower);
  }

  /// Araw sa sagot ng user ("bukas na lang", "sa Sabado") — para sa pagtatama.
  DateTime? parseDay(String lower) => _day(lower);

  /// Ngayon (para sa ContextReplies sa controller).
  DateTime get now => _now();

  /// R5: kalimutan ang huling paghahanap ("Clear chat", o sumagot ang user
  /// sa card / tanong — hindi na follow-up ang susunod).
  void resetSession() {
    _repairs = 0;
    _lossAt = null;
    _session = null;
    _know = null;
    _openRoute = null;
    _learning.resetSession(); // R6: RAM lang (hindi ang natutunan)
  }

  /// R5: ang route na dapat buksan pagkatapos ng sagot ("buksan mo"), o null.
  /// Isang beses lang — nabubura pagkakuha.
  String? takeOpen() {
    final r = _openRoute;
    _openRoute = null;
    return r;
  }
}

/// Emoji sa card (display lang, hindi sine-save sa title).
String draftEmoji(String title, DraftKind kind) {
  final l = title.toLowerCase();
  bool has(List<String> w) => w.any(l.contains);
  if (has(['thesis', 'study', 'aral', 'review', 'exam', 'chapter'])) return '📚';
  if (has(['gamot', 'medicine', 'vitamin', 'pill'])) return '💊';
  if (has(['grocery', 'groceries', 'palengke', 'buy', 'bili'])) return '🛒';
  if (has(['meeting', 'call', 'tawag', 'zoom'])) return '📞';
  if (has(['workout', 'gym', 'run', 'exercise', 'takbo'])) return '🏃';
  if (has(['bayad', 'pay', 'bill', 'rent'])) return '💳';
  if (has(['birthday', 'bday', 'kaarawan'])) return '🎂';
  return switch (kind) {
    DraftKind.reminder => '🔔',
    DraftKind.task => '✅',
    DraftKind.note => '📝',
    DraftKind.memory => '💜',
    DraftKind.steps => '🪜',
  };
}