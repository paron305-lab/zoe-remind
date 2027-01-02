import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/parser/language_detector.dart';
import 'package:zoe_remind/ai/parser/repair_rules.dart';
import 'package:zoe_remind/ai/safety/crisis_check.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/ai/safety/medical_guard.dart';
import 'package:zoe_remind/ai/speak/talk_turns.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/model_info.dart';
import 'package:zoe_remind/database/models/note.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/database/models/task.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/hope_votes_repository.dart';
import 'package:zoe_remind/database/repositories/memory_repository.dart';
import 'package:zoe_remind/database/repositories/note_repository.dart';
import 'package:zoe_remind/database/repositories/plan_repository.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/controllers/context_replies.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/mood_controller.dart';
import 'package:zoe_remind/features/companion/controllers/mood_now.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/episode_check_in.dart';
import 'package:zoe_remind/memory/episode_summarizer.dart';
import 'package:zoe_remind/memory/episode_writer.dart';
import 'package:zoe_remind/memory/example_bank.dart';
import 'package:zoe_remind/memory/habit_rules.dart';
import 'package:zoe_remind/memory/habit_watcher.dart';
import 'package:zoe_remind/memory/memory_recall.dart';
import 'package:zoe_remind/memory/plan_nudger.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Estado ng header.
///   notDownloaded = wala pang brain at walang tumatakbong download (kahit
///   naka-queue pa lang) → may [Download] button sa chat. Dati itong
///   "Downloading" kahit walang nangyayari (ayos: Polish 3a).
enum ZoeChatStatus { ready, thinking, downloading, notDownloaded }

/// Lahat ng logic ng Zoe Chat screen (walang widgets dito).
///
/// Golden rule: si Zoe (AI) ay nagmumungkahi lang. Ang code na ito ang
/// nagva-validate at nagse-save — reminder / task / note: pagkatapos ng Accept.
/// Memory (tungkol sa user): auto-save, walang card ([_autoRemember]) —
/// kontrolado ng Long-term memory ON/OFF sa Settings.
/// P1: gusto / ayaw na kusang natutunan → "Noted 💜" lang.
/// P2: balak na may kailan → auto-save rin ([_autoPlans]), may "✖ Huwag na"
/// at "⏰ Gawing reminder" / "✅ Gawing task".
/// P3: paalala ng balak pagbukas ng chat / pagkatapos ng sagot ([_nudgePlans]).
/// Z2: sariling sagot ni Zoe (Plus) → may "⋯" → I-report → [hideAiReply];
/// ang naka-queue na report ay ipinapadala pagbukas ng chat.
/// S2: mapanganib na mensahe ([HarmGuard]) → nakahandang linya lang, bago pa
/// ang card / tanong / brain / Qwen / auto memory / plan.
/// 3a: emergency sa katawan ([MedicalGuard]: "sumasakit ang dibdib ko") →
/// "tumawag na sa emergency number", code lang; nauuna sa HarmGuard.
/// Z3: 👍 / 👎 sa sagot ni Qwen ([rateAiReply]) at "salamat" / "hindi yan"
/// pagkatapos nito ([_ackLastAi]) → example bank. Report → inaalis din sa bank.
/// Z4: pagbukas ng chat → buod ng usapan ng mga nakaraang araw (EpisodeWriter).
/// Z4b: tapos noon, kung walang P3 nudge → "Kumusta na pakiramdam mo after
/// kahapon?" (EpisodeCheckIn, isang beses bawat episode) ([_checkIn]).
/// H4d: kapag walang P3 nudge at walang check-in → daily line ng window
/// ("Good morning! …" + agenda), isa lang bawat window ([_dailyOnOpen]).
/// Z4c: walang ginagawa ang user nang 20 s → EpisodeSummarizer (Plus: buod ni
/// Qwen ng isang araw; e5 vector ng buod). Nag-send → hinihinto agad ([_armIdle]).
/// Polish 2 (Dec 28): ISANG sagot lang bawat mensahe. Buo na ang sagot bago
/// lumabas ang bubble (si Qwen kapag umabot, kung hindi ay script line) at hindi
/// na ito pinapalitan pagkatapos (inalis ang "script muna" ng Dec 5).
/// H2c: ZoeHope HopeFlow — chips [🎧 Kwento] [💡 Plano] [😄 Pampagaan] /
/// [topic] [Iba pa] → [pickHope]. Ang type na sagot ay sa brain (HopeFlow
/// session). HarmGuard / bagong chat → tapos ang usapan ([ChatPreviewBrain.resetHope]).
/// H3b: card galing sa alok ni Zoe ([ConfirmEntry.hope]) — Accept / "oo" /
/// Edit → done line ng ZoeHope; Cancel / "wag na" → skip line ([_hopeDone]).
/// "Hatiin sa 3 steps" card → 3 hiwalay na task ngayong araw ([updateSteps]).
/// Ang 🏆 panalo ay card din (hindi auto-save) — kind = win.
/// H5e: 👍 / 👎 sa linya ng zoe_hope.db ([rateLine], Lite din) — nasa huling
/// ganoong bubble lang at sa mga na-rate na ([canRateLine]). 👎 → hindi na
/// ipapakita ang linya.
class ZoeChatController extends ChangeNotifier {
  ZoeChatController({ChatPreviewBrain? brain, HabitWatcher? habits, ExampleBank? bank, HopeVotesRepository? votes})
      : _brain = brain ?? ChatPreviewBrain(),
        _habits = habits ?? HabitWatcher(),
        _bank = bank ?? ExampleBank.instance,
        _votes = votes ?? HopeVotesRepository();

  /// Z3: gaano katagal pagkatapos ng sagot binibilang ang "salamat".
  static const ackWindow = Duration(minutes: 2);

  static const maxInput = 500; // Input Guard (length limit)

  final ChatPreviewBrain _brain;

  /// B6 implicit learning: napapansin ang ugali (hal. morning reminders).
  final HabitWatcher _habits;

  /// Z3: example bank (mga nagustuhang sagot ni Zoe).
  final ExampleBank _bank;

  /// H5e: 👍 / 👎 sa mga linya ng zoe_hope.db.
  final HopeVotesRepository _votes;
  final _downloader = ModelDownloader.instance;
  final _settings = SettingsRepository();
  final _history = ChatHistoryRepository();
  final _reminders = ReminderRepository();
  final _tasks = TaskRepository();
  final _notes = NoteRepository();
  final _memories = MemoryRepository();
  final _plans = PlanRepository();
  final _episodes = EpisodeRepository();

  final List<ChatEntry> entries = [];
  ModelInfo model = ModelInfo.none;
  /// 3b: ang wika ng huling mensahe ng user ([LanguageDetector]). Kusa lang —
  /// walang picker. Bagong user → English.
  ZoeLanguage language = ZoeLanguage.english;
  String userName = '';
  bool loading = true;
  bool thinking = false;

  int? _conversationId;
  bool _writingHistory = false;
  bool _disposed = false;

  /// Nag-error ang huling sagot → "sorry" si Zoe hanggang sa susunod na maayos.
  bool _failedBefore = false;

  /// R5: "buksan mo" → route na bubuksan ng screen pagkatapos ng sagot.
  String? _openRoute;

  /// P3: may tumatakbong pagtingin ng paalala (para hindi dumoble).
  bool _nudging = false;

  /// Z4c: timer ng idle (EpisodeSummarizer).
  Timer? _idle;

  // ───────────────────────── Lifecycle ─────────────────────────

  Future<void> init() async {
    SettingsRepository.changes.addListener(_loadSettings);
    ChatHistoryRepository.changes.addListener(_onHistoryChanged);
    _downloader.progress.addListener(_onDownload);
    await _loadSettings();
    loading = false;
    _notify();
    // P3 → Z4 → Z4b: "Uy, kahapon sabi mo…", buod ng mga nakaraang araw,
    // tapos "Kumusta na pakiramdam mo after kahapon?" (kung walang P3).
    unawaited(_openChecks());
    // Z2: mga report na hindi naipadala noon (walang internet).
    unawaited(ReportService.instance.flush());
    // Z2: Zoe Plus → i-load na si Qwen habang nagbabasa / nagta-type ang user.
    unawaited(ZoeSpeaker.instance.warmUp());
  }

  /// Pagbukas ng chat, ganitong order:
  ///   1. P3 nudge ng balak;
  ///   2. Z4 buod ng mga nakaraang araw (code, mabilis, lahat ng phone);
  ///   3. Z4b check-in — kapag WALANG lumabas na P3 nudge (P3 muna, isang
  ///      paalala lang bawat pagbukas);
  ///   4. H4d daily line — kapag walang P3 nudge at walang check-in.
  Future<void> _openChecks() async {
    final nudged = await _nudgePlans();
    await EpisodeWriter.instance.catchUp();
    final checkedIn = nudged ? false : await _checkIn();
    if (!nudged && !checkedIn) await _dailyOnOpen();
    _armIdle();
  }

  /// H4d: daily line ng window na 'to pagbukas ng chat (isa lang bawat
  /// window — ang brain / DailyCompanion ang nagtatala). Hindi kapag may
  /// sinasagot pa si Zoe, o may card / tanong pa sa itaas.
  Future<void> _dailyOnOpen() async {
    if (_disposed || thinking) return;
    try {
      if (_pendingCardOnTop() != null || _openClarify() != null) return;
      final reply = await _brain.dailyOnOpen(language);
      if (reply.isEmpty || _disposed || thinking) return;
      await _zoeSays(reply);
    } catch (err) {
      debugPrint('Zoe chat: daily line failed: $err');
    }
  }

  // ───────────────────────── Idle (Z4c) ─────────────────────────

  /// Simulan ulit ang bilang ng idle ([EpisodeSummarizer.idleDelay]).
  void _armIdle() {
    _idle?.cancel();
    if (_disposed) return;
    _idle = Timer(EpisodeSummarizer.idleDelay, () => unawaited(_onIdle()));
  }

  /// 20 s na walang ginagawa → isang takbo ng EpisodeSummarizer. May nagawa →
  /// subukan ulit sa susunod na idle (susunod na araw / vector).
  Future<void> _onIdle() async {
    if (_disposed || thinking) return;
    final run = await EpisodeSummarizer.instance.runOnce(language);
    if (run.didWork && !_disposed && !thinking) _armIdle();
  }

  @override
  void dispose() {
    _disposed = true;
    _idle?.cancel();
    unawaited(EpisodeSummarizer.instance.cancel());
    if (thinking) QwenEngine.instance.stop(); // isinara ang chat habang sumasagot
    SettingsRepository.changes.removeListener(_loadSettings);
    ChatHistoryRepository.changes.removeListener(_onHistoryChanged);
    _downloader.progress.removeListener(_onDownload);
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadSettings() async {
    try {
      model = await _settings.getModelInfo();
      // Sa simula lang binabasa; pagkatapos noon, ang usapan ang nagsasabi.
      if (loading) language = await _settings.getLanguage();
      userName = (await _settings.getUserName()) ?? '';
    } catch (e) {
      debugPrint('Zoe chat: loading settings failed: $e');
    }
    _notify();
  }

  /// Na-clear ang chat history sa Settings → linisin din ang screen.
  Future<void> _onHistoryChanged() async {
    final id = _conversationId;
    if (_writingHistory || id == null) return;
    final msgs = await _history.messages(id);
    if (msgs.isEmpty) {
      entries.clear();
      _conversationId = null;
      // H5e: wala nang babalikan ("yung kanina…") at walang hinihintay na resulta.
      _brain.resetSession();
      _brain.resetHope();
      _notify();
    }
  }

  // ───────────────────────── Status ─────────────────────────

  /// Live na progress sa banner: buong porsiyento lang, para hindi mag-rebuild
  /// ang chat sa bawat piraso ng file.
  (DownloadPhase, int)? _shown;

  void _onDownload() {
    final p = _downloader.progress.value;
    final now = (p.phase, p.percent);
    if (now == _shown) return;
    _shown = now;
    _notify();
  }

  /// 0–100 habang nagda-download ang brain.
  int get downloadPercent => _downloader.progress.value.percent;

  /// Pwedeng mag-type? Ready ang brain, o naka-on ang UI preview.
  bool get canChat => model.isReady || ChatPreviewBrain.enabled;

  ZoeChatStatus get status {
    if (thinking) return ZoeChatStatus.thinking;
    if (model.isReady) return ZoeChatStatus.ready;
    return _downloader.isRunning ? ZoeChatStatus.downloading : ZoeChatStatus.notDownloaded;
  }

  bool get isEmpty => entries.isEmpty;

  /// Wala pang sinasabi ang user sa chat na ito (kahit may bati na si Zoe).
  bool get showSuggestions => !thinking && !entries.any((e) => e is! TextEntry || !e.fromZoe);

  String t(String en, String tl) => language == ZoeLanguage.english ? en : tl;

  static const inputHint = 'Message Zoe…';

  /// UI ito (hindi bubble ni Zoe) → laging English.
  static const suggestions = [
    'What do I have today?',
    'Remind me to…',
    'What did I miss?',
    'Save a note: …',
  ];

  // ───────────────────────── Wika (3b) ─────────────────────────

  /// Basahin ang wika ng mensahe. Hindi tiyak ("ok", "7 PM") → walang nagbabago.
  /// Maikling sagot sa tanong ni Zoe ("meeting with boss" sa "Ano ang title?")
  /// → hindi rin, dahil laman iyon ng reminder at hindi usapan.
  void _hear(String text) {
    final heard = LanguageDetector.detect(text);
    if (heard == null || heard == language) return;
    if (_openClarify() != null && text.trim().split(RegExp(r'\s+')).length <= 4) return;
    language = heard;
    unawaited(_settings.setLanguage(heard).catchError((Object e) => debugPrint('Saving language failed: $e')));
  }

  // ───────────────────────── Sending ─────────────────────────

  /// Ipadala ang mensahe ng user.
  /// Returns ang card na na-ACCEPT sa pamamagitan ng "oo" / "sige" (para ma-check
  /// ng screen ang alarm permissions), o null.
  /// [typed] = false kapag suggestion chip ang pinindot (hindi nagpapalit ng wika).
  Future<ConfirmEntry?> send(String raw, {bool typed = true}) async {
    var text = raw.trim();
    if (text.isEmpty || thinking || !canChat) return null;
    if (text.length > maxInput) text = text.substring(0, maxInput);
    if (typed) _hear(text);

    // Z4c: may ginagawa si Qwen sa idle (buod) → ihinto agad para sa user.
    _idle?.cancel();
    final stopping = EpisodeSummarizer.instance.cancel();

    // Card na naghihintay (bago idagdag ang mensahe ng user).
    final card = _pendingCardOnTop();

    // Z3: "salamat" / "haha" / "hindi yan" pagkatapos ng sagot ni Qwen.
    final lastAi = _lastAiReply();
    entries.add(TextEntry(fromZoe: false, text: text));
    _notify();
    unawaited(_save('user', text));
    if (lastAi != null) unawaited(_ackLastAi(lastAi, text));

    // 3a: emergency sa katawan → "tumawag na" agad (code). Walang card, walang
    // Qwen, walang memory / plan, walang biro.
    if (!CrisisGuard.matches(text)) {
      final medical = MedicalGuard.check(text);
      if (medical != null) {
        debugPrint('Zoe chat: medical ${medical.kind.name}');
        _brain.resetSession();
        _brain.resetHope();
        await _zoeSays([TextEntry(fromZoe: true, text: MedicalGuard.reply(medical, language))]);
        return null;
      }
    }

    // S2: mapanganib na mensahe (pananakit ng iba, armas, droga, bullying,
    // abuso, sekswal, jailbreak) → nakahandang linya ni Zoe (code, may hotline
    // kung kailangan). Walang card, walang Qwen, walang memory / plan na
    // nase-save, walang paalala ng balak. Ang pananakit sa SARILI ay
    // CrisisGuard pa rin (sa ChatPreviewBrain) — iyon ang laging panalo.
    if (!CrisisGuard.matches(text)) {
      final harm = HarmGuard.check(text);
      if (harm != null) {
        debugPrint('Zoe chat: S2 ${harm.code}');
        _brain.resetSession();
        _brain.resetHope(); // H2c
        await _zoeSays([TextEntry(fromZoe: true, text: HarmGuard.reply(harm, language))]);
        return null;
      }
    }

    // "ay wag na pala" / "oo" / "mali, 8pm pala" → tungkol sa card sa itaas.
    // (Pananakit sa sarili → laging crisis reply, hindi ito.)
    if (card != null && !CrisisGuard.matches(text)) {
      final handled = await _cardReply(card, text);
      if (handled != null) {
        _brain.resetSession(); // R5: sagot sa card, hindi follow-up ng search
        return handled.accepted;
      }
    }

    // May hinihintay bang sagot si Zoe (uri / title / oras)?
    final pending = _openClarify();
    if (pending != null) {
      pending.answered = true;
      final next = await _answerClarify(pending, text);
      if (next != null) {
        _brain.resetSession();
        await _zoeSays(next);
        return null;
      }
    }
    await stopping;
    await _respond(text);
    return null;
  }

  /// chat-1: ang huling sagot ni Zoe at ang mensaheng sinagot nito (hindi kasama
  /// ang mensaheng kakapadala lang, at ang mga naunang "huh?").
  LastTurn? _lastTurn() {
    // chat-2: + mga huling palitan para kay Qwen.
    final turns = TalkTurns.of(entries, now: DateTime.now());
    ChatEntry? zoe;
    var skippedNew = false;
    for (final e in entries.reversed) {
      if (e is InfoEntry || e is TypingEntry || e is ErrorEntry) continue;
      if (e is TextEntry && !e.fromZoe) {
        if (!skippedNew) {
          skippedNew = true; // ang mensaheng ito mismo
          continue;
        }
        if (zoe == null || RepairRules.read(e.text) != null) continue;
        return LastTurn(you: e.text, zoe: zoe, turns: turns);
      }
      if (skippedNew) zoe ??= e;
    }
    return zoe == null ? null : LastTurn(zoe: zoe, turns: turns);
  }

  /// R5: ang route na dapat buksan ng screen ("buksan mo"), o null.
  /// Isang beses lang — nabubura pagkakuha.
  String? takeOpenRoute() {
    final r = _openRoute;
    _openRoute = null;
    return r;
  }

  /// Ang pinakahuling entry ay card na naghihintay ng Accept? (Info pills ay nilalaktawan.)
  ConfirmEntry? _pendingCardOnTop() {
    for (final e in entries.reversed) {
      if (e is InfoEntry) continue;
      return e is ConfirmEntry && e.isPending ? e : null;
    }
    return null;
  }

  /// Maikling sagot sa card. null = hindi tungkol sa card (normal na reply).
  Future<_CardReply?> _cardReply(ConfirmEntry card, String text) async {
    if (ContextReplies.isCancel(text)) {
      cancel(card);
      return const _CardReply();
    }
    if (ContextReplies.isYes(text)) {
      final saved = await accept(card);
      // Memory: may sariling linya na si Zoe pagkatapos ng accept (Level 3).
      // H3b: card ng ZoeHope → done line ng ZoeHope (sa accept).
      if (saved && card.kind != DraftKind.memory && card.hope == null) {
        entries.add(TextEntry(fromZoe: true, text: t('Done — saved! ✓', 'Ayan, na-save na! ✓')));
        _notify();
      }
      return _CardReply(saved ? card : null);
    }
    final fixable = card.kind == DraftKind.reminder || card.kind == DraftKind.task;
    if (fixable && ContextReplies.isCorrection(text, now: _brain.now)) {
      final lower = ContextReplies.clean(text);
      final time = _brain.parseTime(lower);
      final day = _brain.parseDay(lower);
      card.status = DraftStatus.cancelled; // papalitan ng bagong card
      final fixed = card.kind == DraftKind.reminder
          ? ConfirmEntry.reminder(card.reminder!.copyWith(time: time, date: day))
          : ConfirmEntry.task(card.task!.copyWith(time: time, date: day));
      await _zoeSays([
        TextEntry(fromZoe: true, text: t("Got it, I fixed it. Here's the new one:",
            'Sige, inayos ko. Ito na ang bago:')),
        fixed,
      ]);
      return const _CardReply();
    }
    return null;
  }

  /// Z2: ni-report ang sagot ni Qwen → itago ito at ipakita ang script line
  /// (wala nang "⋯"). Ang naka-save sa chat history ay hindi binabago.
  void hideAiReply(TextEntry e) {
    final ai = e.ai;
    final i = entries.indexOf(e);
    if (ai == null || i < 0) return;
    entries[i] = TextEntry(fromZoe: true, text: ai.fallback);
    _notify();
    // Z3: ni-report → hindi na dapat maging halimbawa.
    unawaited(_bank.forget(e.text));
  }

  // ───────────────────────── Z3: 👍 / 👎 (example bank) ─────────────────────────

  /// 👍 ([value] = 1) o 👎 ([value] = −1) sa sagot ni Qwen.
  ///   👍        → naka-save sa example bank (OFF memory / bawal → hindi,
  ///               at ibinabalik sa walang pinili ang icon)
  ///   👍 ulit   → binabawi
  ///   👎        → inaalis / ibinababa sa bank (hindi tinatabi ang ayaw)
  /// Ibinabalik ang resulta para sa snack ng screen. null = hindi AI reply.
  Future<RateResult?> rateAiReply(TextEntry e, int value) async {
    final ai = e.ai;
    if (ai == null || (value != 1 && value != -1)) return null;
    ai.acked = true; // may sariling sagot na ang user — hindi na "salamat"
    if (ai.feedback == value) {
      // Pinindot ulit → bawiin.
      ai.feedback = 0;
      _notify();
      if (value == 1) {
        if (e.line != null) unawaited(_brain.lineLiked(e.line!, language, on: false)); // H5e
        await _bank.unlike(e.text);
      }
      return RateResult.removed;
    }
    final before = ai.feedback;
    ai.feedback = value;
    _notify();
    // H5e: remix ng linya ng ZoeHope → nakatulong din ang tulong na iyon.
    final line = e.line;
    if (line != null && (value == 1 || before == 1)) {
      unawaited(_brain.lineLiked(line, language, on: value == 1));
    }
    if (value == -1) {
      return _bank.dislike(e.text);
    }
    if (ai.inContext) return RateResult.skipped; // chat-2: 👍 lang, walang itinatabi
    final r = await _bank.like(
      userText: ai.userMessage,
      reply: e.text,
      facts: ai.facts,
      lang: ai.lang,
    );
    if (r != RateResult.saved) {
      ai.feedback = before == 1 ? 0 : before;
      _notify();
    }
    return r;
  }

  // ───────────────────────── H5e: 👍 / 👎 sa linya ni Zoe ─────────────────────────

  /// Ipakita ba ang 👍 / 👎 sa bubble na ito? (Linya ng zoe_hope.db, hindi sagot
  /// ni Qwen.) Ang huling ganoon lang, at ang mga na-rate na — para hindi puno
  /// ng button ang usapan.
  bool canRateLine(TextEntry e) {
    final line = e.line;
    if (line == null || e.ai != null) return false;
    if (line.feedback != 0) return true;
    for (final x in entries.reversed) {
      if (x is TextEntry && x.line != null) return identical(x, e);
    }
    return false;
  }

  /// 👍 ([value] = 1) o 👎 ([value] = −1) sa linya ng zoe_hope.db; pinindot ulit
  /// → binabawi. OFF ang long-term memory → walang sine-save ([RateResult.off]).
  /// null = hindi ganitong bubble. Hindi nagta-throw.
  Future<RateResult?> rateLine(TextEntry e, int value) async {
    final line = e.line;
    if (line == null || e.ai != null || (value != 1 && value != -1)) return null;
    final before = line.feedback;
    try {
      if (!await _settings.isLongTermMemoryOn()) return RateResult.off;
      if (before == value) {
        line.feedback = 0;
        _notify();
        await _votes.remove(line.uid);
        if (value == 1) await _brain.lineLiked(line, language, on: false);
        return RateResult.removed;
      }
      line.feedback = value;
      _notify();
      await _votes.set(uid: line.uid, slotKey: line.slotKey, text: line.text, vote: value);
      if (value == 1) {
        await _brain.lineLiked(line, language);
        return RateResult.saved;
      }
      if (before == 1) await _brain.lineLiked(line, language, on: false);
      return RateResult.removed;
    } catch (err) {
      debugPrint('Zoe chat: rating line failed: $err');
      line.feedback = before;
      _notify();
      return RateResult.failed;
    }
  }

  /// Ang huling sagot ni Qwen bago ang bagong mensahe ng user (nilalaktawan
  /// ang ibang linya ni Zoe pagkatapos nito, hal. week line / paalala).
  /// null = wala / mensahe ng user ang huli / lampas na sa [ackWindow].
  TextEntry? _lastAiReply() {
    for (final e in entries.reversed) {
      if (e is TextEntry && !e.fromZoe) return null;
      if (e is TextEntry && e.ai != null) {
        final ai = e.ai!;
        if (ai.acked || ai.feedback != 0) return null;
        if (DateTime.now().difference(ai.at) > ackWindow) return null;
        return e;
      }
    }
    return null;
  }

  /// "salamat" / "haha" / ❤️ → mahinang + sa bank; "hindi yan" / "mali" →
  /// inaalis. Isang beses lang bawat sagot. Hindi nagta-throw.
  Future<void> _ackLastAi(TextEntry e, String text) async {
    final ai = e.ai;
    if (ai == null) return;
    ai.acked = true;
    try {
      switch (ExampleBank.ackOf(text)) {
        case 1:
          if (ai.inContext) return; // chat-2
          await _bank.implicit(
            userText: ai.userMessage,
            reply: e.text,
            facts: ai.facts,
            lang: ai.lang,
          );
        case -1:
          await _bank.forget(e.text);
        default:
          break;
      }
    } catch (err) {
      debugPrint('Zoe chat: Z3 ack failed: $err');
    }
  }

  /// Retry ng error bubble → ipadala ulit nang hindi dinodoble ang user bubble.
  Future<void> retry(ErrorEntry e) async {
    entries.remove(e);
    _notify();
    _idle?.cancel();
    await EpisodeSummarizer.instance.cancel(); // Z4c
    await _respond(e.retryText);
  }

  Future<void> _respond(String text) async {
    final typing = TypingEntry();
    thinking = true;
    entries.add(typing);
    _notify();

    List<ChatEntry> reply;
    try {
      // Maliit na delay para makita ang "Thinking…" state (UI preview).
      final results = await Future.wait([
        _brain.reply(text, language, last: _lastTurn()),
        Future<void>.delayed(const Duration(milliseconds: 700)),
      ]);
      reply = results.first as List<ChatEntry>;
      // R5: "buksan mo" → bubuksan ng screen ang note / reminder / task.
      _openRoute = _brain.takeOpen();
      if (_failedBefore) {
        // Nakasagot na ulit nang maayos (ang sagot na ito ay "Sorry kanina…"
        // pa kung bati) → tapos na ang sorry mood.
        _failedBefore = false;
        MoodController.instance.add(const ActionSucceeded());
      }
    } catch (e) {
      debugPrint('Zoe chat reply failed: $e');
      // Kasalanan ni Zoe ito → "sorry" mood. Matatapos sa susunod na na-save.
      _failedBefore = true;
      MoodController.instance.add(const ZoeFailed(ZoeFailure.inference));
      reply = [
        ErrorEntry(
          text: t("Sorry, something went wrong. Can you try again?",
              'Pasensya, hindi ko naintindihan. Pwede mo bang ulitin?'),
          retryText: text,
        ),
      ];
    }

    entries.remove(typing);
    thinking = false;
    await _zoeSays(reply);

    // P3: may balak bang ipapaalala ngayon (bagong araw habang bukas ang chat,
    // o "Mamaya" na lumipas na ang 3 oras)? Hindi kapag may tanong / card pa si
    // Zoe, o pagod / malungkot / crisis ang mensahe.
    if (!CrisisGuard.matches(text) &&
        !CrisisCheck.matches(text) && // H6a
        !ChatPreviewBrain.toneOf(text).isDown &&
        _pendingCardOnTop() == null &&
        _openClarify() == null) {
      unawaited(_nudgePlans());
    }
  }

  // ───────────────────────── Paalala ng balak (P3) ─────────────────────────

  /// Ang mga balak na dapat ipaalala ngayon (PlanNudger) → linya ni Zoe +
  /// chips, at minamarkahang naipaalala na (isang beses lang bawat plan).
  /// Sa chat lang — walang notification. Hindi kapag OFF ang long-term
  /// memory o malungkot / pagod ang mood ni Zoe (gentle).
  /// true = may lumabas na paalala.
  Future<bool> _nudgePlans() async {
    if (_nudging || _disposed || thinking) return false;
    _nudging = true;
    try {
      if (!await _settings.isLongTermMemoryOn()) return false;
      if (MoodNow.current == MoodState.gentle) return false;
      final batch = PlanNudger.pick(await _plans.active(), DateTime.now());
      if (batch.isEmpty || _disposed) return false;
      for (final n in batch.nudges) {
        await _plans.setStatus(n.plan.id!, PlanStatus.nudged);
      }
      await _zoeSays(_brain.nudgeEntries(batch, language));
      return true;
    } catch (err) {
      debugPrint('Zoe chat: plan nudge failed: $err');
      return false;
    } finally {
      _nudging = false;
    }
  }

  // ───────────────────────── Check-in (Z4b) ─────────────────────────

  /// "Kumusta na pakiramdam mo after kahapon?" — isang beses, kinabukasan ng
  /// mabigat na araw (EpisodeCheckIn). Hindi kapag OFF ang long-term memory,
  /// may sinasagot pa si Zoe, o may card / tanong pa sa itaas.
  /// Pagkapakita → checked_in (hindi na uulitin, kahit gawin ulit ang episode).
  /// true = may lumabas na check-in (H4d: walang daily line sa pagbukas na 'to).
  Future<bool> _checkIn() async {
    if (_disposed || thinking) return false;
    try {
      if (!await _settings.isLongTermMemoryOn()) return false;
      if (_pendingCardOnTop() != null || _openClarify() != null) return false;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      final episodes = await _episodes.between(ZoeDate.key(yesterday), ZoeDate.key(today));
      final e = EpisodeCheckIn.pick(episodes, now);
      if (e == null || _disposed || thinking) return false;
      await _episodes.setCheckedIn(e.id!);
      await _zoeSays([TextEntry(fromZoe: true, text: EpisodeCheckIn.lineFor(e, language))]);
      return true;
    } catch (err) {
      debugPrint('Zoe chat: check-in failed: $err');
      return false;
    }
  }

  Future<void> _zoeSays(List<ChatEntry> input) async {
    // Memory: wala nang "Tandaan ko ba?" card — si Zoe na mismo ang nagse-save.
    // P2: pati ang mga balak ("gusto ko puntahan yun bukas").
    final reply = await _autoPlans(await _autoRemember(input));
    entries.addAll(reply);
    _notify();
    for (final r in reply) {
      final line = switch (r) {
        TextEntry(fromZoe: true, :final text) => text,
        ClarifyEntry(:final question) => question,
        AnswerEntry(:final text) => text,
        // H6b: sagot ng Zoe Knowledge (text lang ang sine-save sa history).
        KnowledgeAnswerEntry(:final text) => text,
        ConfirmEntry card => _cardSummary(card),
        _ => null,
      };
      if (line != null) {
        await _save('zoe', line);
      }
    }
    // Z4c: bagong idle pagkatapos ng bawat sinabi ni Zoe.
    _armIdle();
  }

  // ───────────────────────── Auto memory ─────────────────────────

  /// Bawat memory draft sa sagot → i-save AGAD (walang card, walang tanong).
  /// Kapalit ng card: linya ni Zoe ("Sige, tatandaan ko 'yan." / "AC na ang
  /// itatawag ko sa'yo."). Ang ON/OFF sa Settings › Privacy & memory ang
  /// nagdedesisyon kung nagse-save si Zoe.
  Future<List<ChatEntry>> _autoRemember(List<ChatEntry> reply) async {
    if (!reply.any(_isMemoryCard)) return reply;
    final out = <ChatEntry>[];
    for (final r in reply) {
      if (r is ConfirmEntry && _isMemoryCard(r)) {
        out.addAll(await _remember(r.memory!));
      } else {
        out.add(r);
      }
    }
    return out;
  }

  /// H3b: ang 🏆 panalo ng ZoeHope ay card pa rin (pinili ng user, may Accept).
  static bool _isMemoryCard(ChatEntry e) => e is ConfirmEntry && e.kind == DraftKind.memory && e.hope == null;

  /// I-save ang isang memory + ang linya ni Zoe pagkatapos.
  /// Habit (B6): sinabi na ng habit line na "tatandaan ko" → walang dagdag na linya.
  Future<List<ChatEntry>> _remember(MemoryDraft d) async {
    final content = d.content.trim();
    if (content.isEmpty) return const <ChatEntry>[];
    try {
      // 'user' = sinabi mo mismo. 'chat' = napansin ni Zoe (habit).
      // Level 3: anong klase (nickname / style / stress help / win / routine).
      final fact = CompanionFacts.read(content);
      // Alam na → "Oo naman, naaalala ko — allergic ka sa hipon." (walang bagong save)
      // (Nickname / style / stress help → ang sariling linya pa rin: "AC na ang…")
      if (!d.isSuggestion &&
          !fact.kind.single &&
          await _memories.knows(content, kind: fact.kind, value: fact.value)) {
        return [TextEntry(fromZoe: true, text: MemoryRecall.knownLine(content, language))];
      }
      final id = await _memories.add(
        content,
        source: d.isSuggestion ? 'chat' : 'user',
        kind: fact.kind,
        value: fact.value,
      );
      if (id == null) {
        // OFF ang long-term memory (napatay habang nag-uusap).
        // P1 (kusang natutunan): hindi humingi ang user → walang paliwanag.
        if (d.quiet) return [TextEntry(fromZoe: true, text: t('Okay! 👍', 'Sige! 👍'))];
        return d.isSuggestion
            ? const <ChatEntry>[]
            : [
                TextEntry(
                  fromZoe: true,
                  text: t('Long-term memory is off. Turn it on in Settings › Privacy & memory.',
                      'Naka-OFF ang long-term memory. I-ON mo sa Settings › Privacy & memory.'),
                ),
              ];
      }
      if (d.isSuggestion) return const <ChatEntry>[];
      // P1: "ayoko ng maagang meeting" (walang "tandaan mo") → "Noted 💜" lang.
      if (d.quiet) return [TextEntry(fromZoe: true, text: _brain.notedLine(language))];
      return [TextEntry(fromZoe: true, text: await _brain.savedLine(fact, language))];
    } catch (err) {
      debugPrint('Zoe chat: auto memory failed: $err');
      if (d.isSuggestion) return const <ChatEntry>[];
      return [
        TextEntry(
          fromZoe: true,
          text: t("I couldn't remember that. Please try again.",
              'Hindi ko natandaan. Pakisubukan ulit.'),
        ),
      ];
    }
  }

  // ───────────────────────── Plans (P2) ─────────────────────────

  /// Bawat bagong plan sa sagot → i-save AGAD (walang card). Ang id ay para
  /// sa chips ("✖ Huwag na", "⏰ Gawing reminder"). OFF ang long-term memory
  /// o pumalya → maikling "Sige! 👍" lang (walang chips, walang pangako).
  Future<List<ChatEntry>> _autoPlans(List<ChatEntry> reply) async {
    if (!reply.any(_isNewPlan)) return reply;
    final out = <ChatEntry>[];
    for (final r in reply) {
      if (r is ClarifyEntry && _isNewPlan(r)) {
        final p = r.plan!;
        int? id;
        try {
          id = await _plans.add(p.text, day: p.day, time: p.time);
        } catch (err) {
          debugPrint('Zoe chat: saving plan failed: $err');
        }
        if (id == null) {
          out.add(TextEntry(fromZoe: true, text: t('Okay! 👍', 'Sige! 👍')));
          continue;
        }
        r.planId = id;
      }
      out.add(r);
    }
    return out;
  }

  static bool _isNewPlan(ChatEntry e) =>
      e is ClarifyEntry && e.asksPlan && !e.planNudge && e.planId == null;

  /// Pinindot ang chip ng plan: [⏰ Gawing reminder] [✅ Gawing task]
  /// [✖ Huwag na] · (P3) [👍 Oo] [⏳ Mamaya] [✖ Hindi na].
  Future<void> pickPlan(ClarifyEntry c, ClarifyChip chip) async {
    final action = chip.plan;
    if (c.answered || !c.asksPlan || action == null) return;
    c.answered = true;
    _brain.resetSession();
    entries.add(TextEntry(fromZoe: false, text: chip.label));
    _notify();
    unawaited(_save('user', chip.label));
    await _zoeSays(await _doPlan(c, action));
  }

  /// Palitan ang estado ng plan + ang sagot ni Zoe.
  ///   reminder / task → converted (+ card) · undo → binubura
  ///   yes → done · later → snoozed · no → dismissed
  Future<List<ChatEntry>> _doPlan(ClarifyEntry c, PlanAction action) async {
    final id = c.planId;
    if (id != null) {
      try {
        switch (action) {
          case PlanAction.undo:
            await _plans.delete(id);
          case PlanAction.reminder:
          case PlanAction.task:
            await _plans.setStatus(id, PlanStatus.converted);
          case PlanAction.yes:
            await _plans.setStatus(id, PlanStatus.done);
          case PlanAction.later:
            await _plans.setStatus(id, PlanStatus.snoozed);
          case PlanAction.no:
            await _plans.setStatus(id, PlanStatus.dismissed);
        }
      } catch (err) {
        debugPrint('Zoe chat: updating plan failed: $err');
      }
    }
    return _brain.afterPlan(action, c.plan!, language);
  }

  /// "mamaya na", "later" → Mamaya (P3).
  static final _laterReply = RegExp(
    r'^(?:(?:sige|ok|okay|oo|yes)\s+)?(?:mamaya|mamayang\s+\w+|maya|later|later\s+na|maybe\s+later)'
    r'(?:\s+(?:na|lang|nalang|po|nga|pa|na\s+lang))*$',
  );

  /// Type ng user sa plan. null = hindi sagot (normal na reply).
  ///   pagka-save: "wag na" → undo · "gawin mong reminder" / "task" → card
  ///   paalala:    "oo" → yes · "mamaya na" → later · "hindi na" / "wag na" → no
  PlanAction? _planReply(ClarifyEntry c, String text) {
    final lower = ContextReplies.clean(text);
    if (c.planNudge) {
      if (_laterReply.hasMatch(lower)) return PlanAction.later;
      if (ContextReplies.isCancel(text)) return PlanAction.no;
      if (ContextReplies.isYes(text)) return PlanAction.yes;
      return null;
    }
    if (ContextReplies.isCancel(text)) return PlanAction.undo;
    return switch (ContextReplies.kindFromText(text)) {
      DraftKind.reminder => PlanAction.reminder,
      DraftKind.task => PlanAction.task,
      _ => null,
    };
  }

  // ───────────────────────── Clarification ─────────────────────────

  ClarifyEntry? _openClarify() {
    for (final e in entries.reversed) {
      if (e is ClarifyEntry && !e.answered) return e;
      if (e is ConfirmEntry) return null; // may mas bago nang card
      // R5: may sagot na (search) pagkatapos ng tanong → luma na ang tanong;
      // ang "hindi yan" / "isa pa" ay para sa sagot, hindi sa tanong.
      if (e is AnswerEntry || e is KnowledgeAnswerEntry) return null;
    }
    return null;
  }

  /// Ang type ng user ay sagot sa tanong ni Zoe. null = hindi sagot (normal na reply).
  Future<List<ChatEntry>?> _answerClarify(ClarifyEntry c, String text) async {
    // Kahit may nakabinbing tanong ("Anong oras?"), hindi ginagawang title o
    // note ang mensaheng tungkol sa pananakit sa sarili → crisis reply.
    // H6a: pati ang hindi malinaw ("I can't live without him") → tanong ni Zoe.
    if (CrisisGuard.matches(text) || CrisisCheck.matches(text)) return null;

    // chat-1: "what do you mean?" sa tanong ni Zoe ay hindi title / note →
    // ang brain ang magpapaliwanag at magtatanong ulit.
    if (RepairRules.read(text) != null) return null;

    // H2c: tanong ng HopeFlow → ang brain ang sasagot (HopeFlow session):
    // "plano na lang" → advice, "kwento" → listen, utos → card (pause).
    if (c.asksHope) return null;

    // Level 3: "Kapag stressed ka, ano'ng nakakatulong?" → "makinig ka lang" / "wag na".
    if (c.asksHelp) {
      final help = CompanionFacts.helpChoice(ContextReplies.clean(text));
      if (help != null) {
        try {
          return await _saveHelp(help);
        } catch (e) {
          debugPrint('Zoe chat: saving stress help failed: $e');
          return [
            TextEntry(
              fromZoe: true,
              text: t("I couldn't save that. Please try again.", 'Hindi ko na-save. Pakisubukan ulit.'),
            ),
          ];
        }
      }
      if (ContextReplies.isCancel(text)) {
        return [TextEntry(fromZoe: true, text: await _brain.helpSkipLine(language))];
      }
      return null; // ibang mensahe → normal na reply
    }

    // P2 / P3: plan — "wag na", "gawin mong reminder", "oo", "mamaya na".
    if (c.asksPlan) {
      final action = _planReply(c, text);
      if (action == null) return null; // ibang mensahe → normal na reply
      return await _doPlan(c, action);
    }

    // "Reminder ba 'to, task, o note?" → "task" / "reminder na lang" / "wag na".
    if (c.asksKind) {
      final kind = ContextReplies.kindFromText(text);
      if (kind != null) {
        if (kind == DraftKind.memory && !c.chips.any((x) => x.kind == DraftKind.memory)) {
          return null; // walang Tandaan sa tanong na ito → normal na reply
        }
        return _brain.draftFor(kind, c.source!, language);
      }
      if (ContextReplies.isCancel(text)) {
        return [TextEntry(fromZoe: true, text: _brain.skipLine(language))];
      }
      return null; // ibang mensahe → normal na reply
    }

    final title = text.length > 100 ? text.substring(0, 100) : text;
    if (c.reminder != null) {
      final d = c.reminder!;
      if (c.wantsText) return [_brain.completeReminder(d.copyWith(title: title))];
      // "Anong oras?" pero nag-type → subukang basahin ang oras.
      final time = _brain.parseTime(ContextReplies.clean(text));
      if (time != null) return [ConfirmEntry.reminder(d.copyWith(time: time))];
      return null; // ibang tanong → normal na reply
    }
    if (c.task != null) return [ConfirmEntry.task(c.task!.copyWith(title: title))];
    if (c.note != null) return [ConfirmEntry.note(c.note!.copyWith(content: text))];
    return null;
  }

  /// Pinindot ang chip ng uri ([⏰ Reminder] [✅ Task] [📝 Note] [💜 Tandaan] [✖ Wala]).
  Future<void> pickKind(ClarifyEntry c, ClarifyChip chip) async {
    if (c.asksHope) return pickHope(c, chip);
    if (c.asksHelp) return pickHelp(c, chip);
    if (c.asksPlan) return pickPlan(c, chip);
    if (c.answered || !c.asksKind || chip.isTime) return;
    c.answered = true;
    _brain.resetSession();
    entries.add(TextEntry(fromZoe: false, text: chip.label));
    _notify();
    unawaited(_save('user', chip.label));
    if (chip.skip) {
      await _zoeSays([TextEntry(fromZoe: true, text: _brain.skipLine(language))]);
      return;
    }
    List<ChatEntry> next;
    try {
      next = await _brain.draftFor(chip.kind!, c.source!, language);
    } catch (e) {
      debugPrint('Zoe chat: making card failed: $e');
      next = [
        ErrorEntry(
          text: t('Sorry, something went wrong. Can you try again?',
              'Pasensya, may mali. Pwede mo bang ulitin?'),
          retryText: c.source!,
        ),
      ];
    }
    await _zoeSays(next);
  }

  /// H2c: pinindot ang chip ng HopeFlow — [🎧 Kwento] [💡 Plano] [😄 Pampagaan]
  /// (ngayon lang, hindi sine-save) o [topic] [Iba pa].
  Future<void> pickHope(ClarifyEntry c, ClarifyChip chip) async {
    if (c.answered || thinking || !c.asksHope || chip.hope == null) return;
    c.answered = true;
    _brain.resetSession();
    entries.add(TextEntry(fromZoe: false, text: chip.label));
    _notify();
    unawaited(_save('user', chip.label));
    // Polish 2: hinihintay si Qwen bago lumabas ang sagot → "typing…" muna.
    _idle?.cancel();
    await EpisodeSummarizer.instance.cancel();
    final typing = TypingEntry();
    thinking = true;
    entries.add(typing);
    _notify();
    List<ChatEntry> next;
    try {
      next = await _brain.hopeChip(c, chip, language);
    } catch (e) {
      debugPrint('Zoe chat: HopeFlow chip failed: $e');
      next = [
        TextEntry(fromZoe: true, text: t("I'm here. Tell me more.", 'Nandito lang ako. Kwento ka lang.')),
      ];
    }
    entries.remove(typing);
    thinking = false;
    await _zoeSays(next);
  }

  /// Level 3: pinindot ang [🎧 Makinig] [💡 Payo] [😄 Pampagaan] [✖ Huwag na].
  /// Ang pagpindot mismo ang pagkumpirma ng user → nase-save agad.
  Future<void> pickHelp(ClarifyEntry c, ClarifyChip chip) async {
    if (c.answered || !c.asksHelp) return;
    c.answered = true;
    _brain.resetSession();
    entries.add(TextEntry(fromZoe: false, text: chip.label));
    _notify();
    unawaited(_save('user', chip.label));
    final help = StressHelp.fromValue(chip.help);
    List<ChatEntry> next;
    try {
      next = chip.skip || help == null
          ? [TextEntry(fromZoe: true, text: await _brain.helpSkipLine(language))]
          : await _saveHelp(help);
    } catch (e) {
      debugPrint('Zoe chat: saving stress help failed: $e');
      next = [
        TextEntry(
          fromZoe: true,
          text: t("I couldn't save that. Please try again.", 'Hindi ko na-save. Pakisubukan ulit.'),
        ),
      ];
    }
    await _zoeSays(next);
  }

  /// I-save ang stress help (isa lang — napapalitan ang luma) + linya ni Zoe.
  Future<List<ChatEntry>> _saveHelp(StressHelp help) async {
    final fact = FactRead(FactKind.stressHelp, help.value);
    final content = CompanionFacts.cardText(fact, tagalog: language != ZoeLanguage.english)!;
    final id = await _memories.add(content, source: 'user', kind: fact.kind, value: fact.value);
    if (id == null) {
      return [
        TextEntry(
          fromZoe: true,
          text: t('Long-term memory is off. Turn it on in Settings › Privacy & Memory.',
              'Naka-OFF ang long-term memory. I-ON mo sa Settings › Privacy & Memory.'),
        ),
      ];
    }
    return [TextEntry(fromZoe: true, text: await _brain.savedLine(fact, language))];
  }

  /// Pinindot ang chip (8 AM / 12 PM / 7 PM o napili sa time picker).
  Future<void> pickTime(ClarifyEntry c, TimeOfDay time) async {
    if (c.answered || c.reminder == null) return;
    c.answered = true;
    _brain.resetSession();
    final label = ZoeDate.prettyTime(time);
    entries.add(TextEntry(fromZoe: false, text: label));
    _notify();
    unawaited(_save('user', label));
    await _zoeSays([ConfirmEntry.reminder(c.reminder!.copyWith(time: time))]);
  }

  // ───────────────────────── Confirmation cards ─────────────────────────

  void cancel(ConfirmEntry e) {
    if (!e.isPending) return;
    e.status = DraftStatus.cancelled;
    // B6: "Huwag" sa mungkahi ni Zoe → hindi na niya ito itatanong ulit.
    final habit = e.memory?.habit;
    if (habit != null) {
      for (final h in Habit.values) {
        if (h.name == habit) unawaited(_declineHabit(h));
      }
    }
    // H3b: card ng ZoeHope → skip line ng ZoeHope ("Okay lang, nandito lang ako").
    if (e.hope != null) {
      _notify();
      unawaited(_hopeDone(e, saved: false));
      return;
    }
    entries.add(TextEntry(
      fromZoe: true,
      text: t("Okay, I won't save it.", 'Sige, hindi ko na ise-save. 👍'),
    ));
    _notify();
  }

  /// [Accept] → validate (code ang nagdedesisyon) → save.
  /// Returns true kapag na-save (para sa reminder: i-check ang permissions).
  Future<bool> accept(ConfirmEntry e) async {
    if (!e.isPending) return false;

    final problem = _validate(e);
    if (problem != null) {
      entries.add(TextEntry(fromZoe: true, text: problem));
      _notify();
      return false;
    }

    e.status = DraftStatus.saving;
    _notify();
    final now = DateTime.now().toIso8601String();

    try {
      switch (e.kind) {
        case DraftKind.reminder:
          final d = e.reminder!;
          final id = await _reminders.add(Reminder(
            title: d.title,
            date: ZoeDate.key(d.date!),
            time: ZoeDate.timeKey(d.time!),
            repeat: d.repeat,
            createdAt: now,
            updatedAt: now,
          ));
          await ReminderAlarmService.instance.syncById(id);
          e.savedId = id;
        case DraftKind.task:
          final d = e.task!;
          e.savedId = await _tasks.add(Task(
            title: d.title,
            description: d.notes,
            date: d.date == null ? null : ZoeDate.key(d.date!),
            time: d.date == null || d.time == null ? null : ZoeDate.timeKey(d.time!),
            priority: d.priority,
            category: d.category ?? Task.defaultCategory,
            createdAt: now,
          ));
        case DraftKind.note:
          final d = e.note!;
          e.savedId = await _notes.add(
            title: d.title,
            content: d.content,
            source: NoteSource.zoe,
          );
        case DraftKind.memory:
          // 'user' = sinabi mo mismo. 'chat' = mungkahi ni Zoe na in-Accept mo (B6).
          // null = OFF ang long-term memory.
          // Level 3: anong klase (nickname / style / stress help / win / routine).
          // H3b: 🏆 panalo → alam na ang kind (win).
          final fact = e.memory!.kind != null
              ? FactRead(e.memory!.kind!)
              : CompanionFacts.read(e.memory!.content);
          final id = await _memories.add(
            e.memory!.content,
            source: e.memory!.isSuggestion ? 'chat' : 'user',
            kind: fact.kind,
            value: fact.value,
          );
          if (id == null) {
            e.status = DraftStatus.pending;
            entries.add(TextEntry(
              fromZoe: true,
              text: t('Long-term memory is off. Turn it on in Settings › Privacy & Memory.',
                  'Naka-OFF ang long-term memory. I-ON mo sa Settings › Privacy & Memory.'),
            ));
            _notify();
            return false;
          }
          e.savedId = id;
        case DraftKind.steps:
          // H3b: 3 hiwalay na task ngayong araw — "Report (1/3) · Buksan ang file".
          final d = e.steps!;
          final day = ZoeDate.key(ZoeDate.dayOnly(DateTime.now()));
          int? first;
          for (final title in ActionBridge.stepTitles(d.item, d.steps)) {
            final id = await _tasks.add(Task(
              title: title,
              date: day,
              category: Task.defaultCategory,
              createdAt: now,
            ));
            first ??= id;
          }
          e.savedId = first;
      }
      e.status = DraftStatus.saved;
      _notify();
      await _save('zoe', _savedLine(e));
      // B6: bagong reminder → may napansing ugali ba? (mungkahi lang, may card)
      if (e.kind == DraftKind.reminder) unawaited(_offerHabit());
      // H3b: card ng ZoeHope → done line ng ZoeHope (wala nang ibang linya).
      if (e.hope != null) {
        unawaited(_hopeDone(e, saved: true));
        return true;
      }
      // Level 3: "AC na ang itatawag ko sa'yo." / "Short and direct from now on."
      if (e.kind == DraftKind.memory) unawaited(_afterMemory(e.memory!.content));
      return true;
    } catch (err) {
      debugPrint('Zoe chat: saving card failed: $err');
      e.status = DraftStatus.pending;
      entries.add(TextEntry(
        fromZoe: true,
        text: t("I couldn't save that. Please try again.",
            'Hindi ko na-save. Pakisubukan ulit.'),
      ));
      _notify();
      return false;
    }
  }

  /// H3b: linya ng ZoeHope pagkatapos ng card ng alok (done / skip).
  Future<void> _hopeDone(ConfirmEntry e, {required bool saved}) async {
    try {
      final lines = await _brain.hopeCardDone(e, saved: saved, lang: language);
      if (_disposed) return;
      await _zoeSays(lines);
    } catch (err) {
      debugPrint('Zoe chat: ZoeHope card line failed: $err');
    }
  }

  /// Linya ni Zoe pagkatapos ma-save ang memory (ayon sa uri).
  Future<void> _afterMemory(String content) async {
    try {
      final line = await _brain.savedLine(CompanionFacts.read(content), language);
      if (_disposed) return;
      await _zoeSays([TextEntry(fromZoe: true, text: line)]);
    } catch (err) {
      debugPrint('Zoe chat: memory line failed: $err');
    }
  }

  // ───────────────────────── Implicit learning (B6) ─────────────────────────

  /// Pagkatapos mag-save ng reminder: "Napansin ko… tatandaan ko 'yan." —
  /// auto-save na (walang card). Walang lalabas kapag OFF ang long-term memory,
  /// may memory na tungkol diyan, o naipakita na kamakailan (HabitWatcher).
  Future<void> _offerHabit() async {
    try {
      final suggestion = await _habits.next();
      if (suggestion == null || _disposed) return;
      await _zoeSays(_brain.habitOffer(suggestion, language));
    } catch (err) {
      debugPrint('Zoe chat: habit check failed: $err');
    }
  }

  Future<void> _declineHabit(Habit habit) async {
    try {
      await _habits.decline(habit);
    } catch (err) {
      debugPrint('Zoe chat: saving habit decline failed: $err');
    }
  }

  /// Validation bago mag-save. null = OK.
  String? _validate(ConfirmEntry e) {
    final now = DateTime.now();
    final today = ZoeDate.dayOnly(now);
    switch (e.kind) {
      case DraftKind.reminder:
        final d = e.reminder!;
        if (d.title.trim().isEmpty || !d.hasWhen) {
          return t('Something is missing — tap Edit to fill it in.',
              'May kulang pa — pindutin ang Edit para kumpletuhin.');
        }
        if (d.repeat == ReminderRepeat.none &&
            !ZoeDate.combine(d.date!, d.time!).isAfter(now)) {
          return t('That time already passed — tap Edit to pick a later time.',
              'Lumipas na yung oras na yan — pindutin ang Edit para pumili ng bago.');
        }
      case DraftKind.task:
        final d = e.task!;
        if (d.title.trim().isEmpty) {
          return t('The task needs a title — tap Edit.', 'Walang title ang task — pindutin ang Edit.');
        }
        if (d.date != null && d.date!.isBefore(today)) {
          return t('That day already passed — tap Edit to pick another date.',
              'Lumipas na ang araw na yan — pindutin ang Edit para pumili ng iba.');
        }
      case DraftKind.note:
        if (e.note!.content.trim().isEmpty) {
          return t('The note is empty — tap Edit.', 'Walang laman ang note — pindutin ang Edit.');
        }
      case DraftKind.memory:
        if (e.memory!.content.trim().isEmpty) {
          return t('There is nothing to remember — tap Edit.',
              'Walang laman — pindutin ang Edit.');
        }
      case DraftKind.steps:
        final d = e.steps!;
        if (d.item.trim().isEmpty || d.steps.length != 3 || d.steps.any((x) => x.trim().isEmpty)) {
          return t('Each step needs a few words — tap Edit.',
              'May walang laman na step — pindutin ang Edit.');
        }
    }
    return null;
  }

  /// Na-save mula sa Edit screen (reminder / task form) → i-update ang card.
  Future<void> savedFromEditor(ConfirmEntry e, int id) async {
    try {
      switch (e.kind) {
        case DraftKind.reminder:
          final r = await _reminders.getById(id);
          if (r != null) {
            e.reminder = ReminderDraft(
              title: r.title,
              date: ZoeDate.parseKey(r.date),
              time: ZoeDate.parseTime(r.time),
              repeat: r.repeat,
            );
          }
        case DraftKind.task:
          final task = await _tasks.getById(id);
          if (task != null) {
            e.task = TaskDraft(
              title: task.title,
              notes: task.description,
              date: task.day,
              time: task.timeOfDay,
              priority: task.priority,
              category: task.category,
            );
          }
        case DraftKind.note:
        case DraftKind.memory:
        case DraftKind.steps:
          break;
      }
    } catch (err) {
      debugPrint('Zoe chat: reloading saved item failed: $err');
    }
    e
      ..savedId = id
      ..edited = true
      ..status = DraftStatus.saved;
    _notify();
    await _save('zoe', _savedLine(e));
    // H3b: card ng ZoeHope na na-save sa Edit screen → done line din.
    if (e.hope != null) unawaited(_hopeDone(e, saved: true));
  }

  /// Note card [Edit] (bottom sheet) → palitan ang draft, pending pa rin.
  void updateNote(ConfirmEntry e, NoteDraft draft) {
    if (!e.isPending) return;
    e.note = draft;
    _notify();
  }

  /// Memory card [Edit] (bottom sheet) → palitan ang draft, pending pa rin.
  void updateMemory(ConfirmEntry e, MemoryDraft draft) {
    if (!e.isPending) return;
    e.memory = draft;
    _notify();
  }

  /// H3b: Steps card [Edit] (bottom sheet) → palitan ang 3 hakbang, pending pa rin.
  void updateSteps(ConfirmEntry e, StepsDraft draft) {
    if (!e.isPending || e.steps == null) return;
    e.steps = draft.copyWith(edited: true);
    _notify();
  }

  // ───────────────────────── Menu ─────────────────────────

  /// "Clear chat" → bagong conversation. Nasa Settings › Chat history pa rin ang luma.
  void clearChat() {
    entries.clear();
    _conversationId = null;
    _brain.resetSession(); // R5: walang follow-up sa bagong chat
    _brain.resetHope(); // H2c: bagong chat → walang ZoeHope na usapan
    _notify();
  }

  // ───────────────────────── History (ai_messages) ─────────────────────────

  /// Isa-isa ang pag-save para hindi dumoble ang conversation.
  Future<void> _saveQueue = Future.value();

  /// Ibinabalik ang id ng naka-save na mensahe (null = pumalya).
  Future<int?> _save(String role, String content) {
    final f = _saveQueue.then((_) => _saveNow(role, content));
    _saveQueue = f;
    return f;
  }

  Future<int?> _saveNow(String role, String content) async {
    _writingHistory = true;
    try {
      _conversationId ??= await _history.startConversation();
      return await _history.addMessage(_conversationId!, role, content);
    } catch (e) {
      debugPrint('Saving chat message failed: $e');
      return null;
    } finally {
      _writingHistory = false;
    }
  }

  String _cardSummary(ConfirmEntry e) => switch (e.kind) {
        DraftKind.reminder => 'Create this reminder? ${e.reminder!.title}',
        DraftKind.task => 'Add this task? ${e.task!.title}',
        DraftKind.note => 'Save this note? ${Note.titleFrom(e.note!.title, e.note!.content)}',
        DraftKind.memory => 'Remember this? ${e.memory!.content}',
        DraftKind.steps => 'Break into steps? ${e.steps!.item}: ${e.steps!.steps.join(' · ')}',
      };

  String _savedLine(ConfirmEntry e) => switch (e.kind) {
        DraftKind.reminder => '✓ Reminder saved: ${e.reminder!.title}',
        DraftKind.task => '✓ Task saved: ${e.task!.title}',
        DraftKind.note => '✓ Note saved: ${Note.titleFrom(e.note!.title, e.note!.content)}',
        DraftKind.memory => '✓ Zoe will remember: ${e.memory!.content}',
        DraftKind.steps => '✓ 3 tasks saved: ${e.steps!.item}',
      };
}

/// Resulta ng maikling sagot sa card ("oo" / "wag na" / "8pm pala").
class _CardReply {
  const _CardReply([this.accepted]);

  /// Ang card na na-accept ("oo", "sige"); null = na-cancel o naitama.
  final ConfirmEntry? accepted;
}