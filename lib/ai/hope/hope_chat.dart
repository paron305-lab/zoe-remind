import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_learner.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_remix.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/item_guess.dart';
import 'package:zoe_remind/ai/hope/learn_lines.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/ai/hope/mood_matrix.dart';
import 'package:zoe_remind/ai/hope/phrase_vectors.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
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
  const HopeReply(this.entries,
      {required this.move, this.read, this.classic, this.remix, this.stepsAsk, this.step, this.pick});

  /// Mga bubble ni Zoe (TextEntry, ClarifyEntry para sa mga tanong, at H3b:
  /// ConfirmEntry na may [ConfirmEntry.hope]).
  final List<ChatEntry> entries;
  final HopeMove move;

  /// Ang basa ng EmotionFusion (null sa askTopic / other).
  final EmotionRead? read;

  /// "Iba pa" → gawin ng brain ang LUMANG script para sa mensaheng ito.
  final String? classic;

  /// H3c: ang bubble na pwedeng sabihin ni Qwen sa sariling salita (Plus).
  /// null = script lang.
  final HopeRemix? remix;

  /// H3c: steps card na pwedeng palitan ng hakbang ni Qwen (Plus). null = wala.
  final StepsAsk? stepsAsk;

  /// H5d: ang huling step ng turn na ito (hal. [HopeStep.better]).
  final HopeStep? step;

  /// H5d: ang napili sa Mood matrix ([HopeChat.onMood]).
  final MoodPick? pick;

  bool get started => move == HopeMove.start;

  /// H5d: masayang tapos ("okay na ako", "salamat") → UserPositive.
  bool get endedWell => step == HopeStep.better || step == HopeStep.thanks;
}

/// ZoeHope H2c + H3b — HopeFlow sa Zoe Chat: TopicDetector → [HopeFlow] (pure) →
/// EmotionFusion → [HopeRepo.pick] → mga bubble.
///
/// H3b (action bridge, script lang):
///   advice → alok (ClarifyEntry, chips ayon sa `action` tag ng linya) →
///   [ActionBridge] → tanong ng item / pili / focus / oras → card (ConfirmEntry
///   na may [HopeCard]). Walang nase-save dito — Accept sa controller, saka
///   [cardDone] para sa done / skip line.
///
/// H3c (Qwen sa Plus — ang brain ang tumatawag sa ZoeSpeaker, hindi ito):
///   [HopeReply.remix] = ang choice line (listen / advice / lighten) o close
///   line na galing sa zoe_hope.db, kapag walang pera / kalusugan / legal sa
///   usapan. [HopeReply.stepsAsk] = ang steps card (template muna).
///
/// H4b (Wave 2, 14 topics):
///   small_win → ask na may [🎉 Kwento mo!] [🏆 Itabi natin] [✖] ([winChips]);
///   note → 📝 note card ([ConfirmEntry.note], pamagat `title.note.<topic>` +
///   [ActionBridge.noteBody]); ON/OFF ng long-term memory ipinapasa sa
///   [HopeFlow] kapag small_win ang usapan.
///
/// H5d (follow-ups + Mood matrix):
///   • kasunod ng pinili → linya ng `<topic>.more_1 / what_if / better…`;
///     didnt_help → chips ng IBANG pagpipilian; more_3 → `any.more_3` + chips.
///   • [onMood] — may nararamdaman pero walang topic: isang linya mula sa
///     section "mood" ([MoodMatrix]: sitwasyon × mood ni Zoe × tono), saka
///     nakikinig si Zoe sa susunod (topic "any"). Sa app lang ([moodLines]).
///   • reopen — tinatandaan ang huling topic + pinili nang 6 oras
///     ([HopeLast]; walang mensahe ng user).
///
/// H5e (natututo — [HopeLearner], sa app lang):
///   • nauuna sa chips ang mas madalas nakatulong ([choiceChips] `order`);
///   • "Last time, nakatulong yata…" ([LearnLines]) kapalit ng tanong, isang
///     beses bawat 7 araw;
///   • ang mga bubble na galing sa zoe_hope.db ay may [TextEntry.line] → 👍 / 👎
///     ([rates]); 👎 → hindi na pipiliin ng HopeRepo.
///
/// Ang brain (ChatPreviewBrain) ang tumatawag nito pagkatapos ng CrisisGuard,
/// tono at routing; ang controller naman sa chips ([onChip]).
class HopeChat {
  HopeChat({
    required HopePicker pick,
    TopicDetector? topics,
    HopeFlow? flow,
    this.remember = true,
    Future<List<String>> Function()? openTasks,
    Future<bool> Function()? memoryOn,
    this.moodLines = false,
    Future<String?> Function()? readLast,
    Future<void> Function(String value)? writeLast,
    this.learner,
  })  : _pick = pick,
        _topics = topics ?? TopicDetector(),
        flow = flow ?? HopeFlow(),
        _openTasks = openTasks ?? (() async => const <String>[]),
        _memoryOn = memoryOn ?? (() async => false),
        _readLast = readLast,
        _writeLast = writeLast;

  /// Sa app: totoong zoe_hope.db + phrase bank + e5 (kapag handa) + mga task
  /// ngayong araw + ON/OFF ng long-term memory.
  factory HopeChat.app() {
    final settings = SettingsRepository();
    return HopeChat(
      pick: HopeRepo.instance.pick,
      topics: TopicDetector(phrases: HopeRepo.instance, neighbors: HopePhraseVectors.instance),
      openTasks: appOpenTasks,
      memoryOn: settings.isLongTermMemoryOn,
      moodLines: true,
      readLast: () => settings.getValue(lastKey),
      writeLast: (v) => settings.setValue(lastKey, v),
      learner: HopeLearner.app(),
    );
  }

  /// H5d: settings key ng [HopeLast] (binubura ng "Burahin lahat").
  static const lastKey = 'hope_last';

  final HopePicker _pick;
  final TopicDetector _topics;
  final HopeFlow flow;

  /// H3b: mga pamagat ng hindi pa tapos na task ngayong araw / overdue.
  final Future<List<String>> Function() _openTasks;

  /// H3b: ON ba ang long-term memory? (OFF → walang 🏆 Itabi ang panalo.)
  final Future<bool> Function() _memoryOn;

  /// false = silip lang (Developer › 20 Flow preview): hindi itinatala sa hope_seen.
  final bool remember;

  /// H5d: ON = ang Mood matrix ang sumasagot sa nararamdaman na walang topic
  /// ([onMood]). Sa app lang; sa mga lumang test → dating script.
  final bool moodLines;

  /// H5e: natututo kung ano ang nakakatulong (null = hindi — mga lumang test at
  /// ang Developer › 20 na preview).
  final HopeLearner? learner;

  /// H5e: ang alam para sa mensaheng ito (ayos ng chips).
  LearnView _learn = LearnView.none;

  /// H5d: huling usapan sa settings (null = RAM lang).
  final Future<String?> Function()? _readLast;
  final Future<void> Function(String value)? _writeLast;

  /// H5d: huling usapan (RAM). [_lastLoaded] = nabasa na ang settings.
  HopeLast? _last;
  bool _lastLoaded = false;

  /// H5d: magaan na sitwasyon (bored, excited…) na naghihintay ng isa pang kuwento.
  MoodSituation? _light;
  DateTime? _lightAt;

  /// H5d: kailan huling ginamit ang mga event na sitwasyon (isang beses bawat araw).
  final _eventAt = <MoodSituation, DateTime>{};

  /// H5d: may pinag-uusapan pa ba (para sa "okay lang ako" → masking)?
  bool get talking => flow.active;

  /// Developer › 20: ano ang huling nangyari (topic, basa, step, baitang ng linya).
  String lastDebug = '';

  /// Developer › 20: huling resulta ng TopicDetector (null = hindi pinatakbo).
  TopicResult? lastTopic;

  /// Crisis / HarmGuard / bagong chat → tapos ang usapan, at hindi na babalikan
  /// (H5d: burado rin ang huling usapan).
  void reset() {
    flow.reset();
    learner?.endTalk();
    _light = null;
    final had = _last != null || !_lastLoaded;
    _last = null;
    _lastLoaded = true;
    final write = _writeLast;
    if (had && write != null) {
      unawaited(write('').catchError((Object e) => debugPrint('hope_last clear failed: $e')));
    }
  }

  /// Sa app: hindi pa tapos na task na may petsa ngayon o lumipas na
  /// (overdue muna, saka ayon sa oras).
  static Future<List<String>> appOpenTasks() async {
    final today = ZoeDate.dayOnly(DateTime.now());
    final open = [
      for (final t in await TaskRepository().getAll())
        if (!t.isDone && t.day != null && !t.day!.isAfter(today)) t,
    ];
    int minutes(TimeOfDay? t) => t == null ? 24 * 60 : t.hour * 60 + t.minute;
    open.sort((a, b) {
      final d = a.day!.compareTo(b.day!);
      if (d != 0) return d;
      return minutes(a.timeOfDay).compareTo(minutes(b.timeOfDay));
    });
    return [for (final t in open) t.title];
  }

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
    // H5d: may utos / ibang usapan na → wala nang hinihintay na "kwento mo!".
    if (route.route != ZoeRoute.unknown && route.route != ZoeRoute.feeling) _light = null;
    // H5d: "umiiyak na ako", "okay lang ako" sa gitna ng usapan → Mood matrix
    // (ang brain ang tatawag sa [onMood]).
    if (_moodTakesOver(text, route)) {
      lastTopic = null;
      lastDebug = 'pass → mood matrix';
      return null;
    }
    TopicResult? topic;
    if (flow.needsTopic(text, route)) topic = await _topics.detect(text);
    lastTopic = topic;
    // H4b: small_win lang ang nangangailangan ng ON/OFF ng memory sa flow mismo.
    final s = flow.session;
    final last = s == null ? await _lastSafe() : null;
    final win = topic?.topic == HopeFlow.winTopic ||
        s?.topic == HopeFlow.winTopic ||
        (s?.candidates.contains(HopeFlow.winTopic) ?? false);
    final memOn = win ? await _memoryOnSafe() : true;
    if (topic != null || s != null) _learn = await learner?.view() ?? LearnView.none;
    final turn = flow.onMessage(text, route,
        topic: topic, profile: profile, lang: lang, memoryOn: memOn, last: last, learn: _learn);
    // H5d: "umiiyak ako" ay hindi tinatanong ng "Tungkol ba 'to sa…?".
    if (moodLines && turn.move == HopeMove.askTopic && MoodMatrix.beforeAsk(text)) {
      flow.end();
      lastDebug = 'askTopic → mood matrix${_topicNote()}';
      return null;
    }
    return _render(turn, text, lang: lang, profile: profile, mood: mood, fallback: fallback, memoryOn: memOn);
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
    _learn = await learner?.view() ?? LearnView.none;
    final win = ask.hopeTopic == HopeFlow.winTopic || value == '${HopeFlow.topicPrefix}${HopeFlow.winTopic}';
    final memOn = win ? await _memoryOnSafe() : true;
    final turn = flow.onChip(value,
        topic: ask.hopeTopic,
        source: ask.hopeSource ?? '',
        action: ask.hopeAction,
        item: ask.hopeItem,
        profile: profile,
        lang: lang,
        memoryOn: memOn,
        learn: _learn);
    return _render(turn, '', lang: lang, profile: profile, mood: mood, fallback: fallback, memoryOn: memOn);
  }

  // ───────────────────────── H5d: Mood matrix ─────────────────────────

  /// Dapat bang ang Mood matrix ang sumagot kahit may usapan pa?
  ///   • "okay lang ako" → masking (huwag nang pilitin)
  ///   • "umiiyak na ako…" → crying
  ///   • pagkatapos ng linya ng Mood matrix: ibang malinaw na sitwasyon
  ///     ("ang tanga ko kasi", "miss ko na si mama")
  bool _moodTakesOver(String text, ChatRoute route) {
    if (!moodLines) return false;
    final s = flow.session;
    if (s == null || !s.step.isTalk || HopeFlow.followOf(text, route) != null) return false;
    final m = MoodMatrix.fromText(text);
    if (m == null) return false;
    if (m == MoodSituation.masking) return !HopeFlow.isPlainNo(text); // "wala naman" = sagot lang
    if (m == MoodSituation.crying) return true;
    return s.topic == HopeFlow.anyTopic && s.situation != m.slot && MoodMatrix.heavy(m);
  }

  /// Pwede pa ba ang event na [s] ngayon? Isang beses bawat araw; ang
  /// after_zoe_mistake ay pwede ulit pagkalipas ng isang oras.
  bool _eventFree(MoodSituation s, DateTime now) {
    final at = _eventAt[s];
    if (at == null) return true;
    if (s == MoodSituation.afterZoeMistake) return now.difference(at) >= const Duration(hours: 1);
    return ZoeDate.dayOnly(at) != ZoeDate.dayOnly(now);
  }

  /// May nararamdaman pero walang topic na sinimulan ng HopeFlow → isang linya
  /// ng Mood matrix, saka nakikinig si Zoe sa susunod. null = wala / walang
  /// linya → dating daan.
  ///
  /// [context] = mood ni Zoe BAGO ang mensahe, dahilan, huling chat…
  /// [weekDown] = 3+ araw nang mabigat? Tinatawag lang kapag kailangan (isang
  /// beses bawat araw lang ito sinasabi ng MoodLog).
  Future<HopeReply?> onMood(
    String text,
    ChatRoute route, {
    required ZoeLanguage lang,
    required MoodContext context,
    CompanionProfile profile = CompanionProfile.empty,
    Future<bool> Function()? weekDown,
  }) async {
    if (!moodLines || HopeFlow.aboutOther(text)) return null;
    final now = context.now;
    final ctx = MoodContext(
      now: now,
      tone: context.tone,
      mood: context.mood,
      reason: context.reason,
      gapDays: context.gapDays,
      recentDown: context.recentDown || flow.active,
      feeling: context.feeling,
      greeting: context.greeting,
      allow: (s) => _eventFree(s, now) && context.can(s),
    );
    var pick = MoodMatrix.pick(text, ctx);
    if (pick == null) return _lightFollow(text, route, lang: lang, profile: profile, context: ctx);
    if (weekDown != null && ctx.tone.isDown && pick.situation.yieldsToStreak && await weekDown()) {
      pick = MoodMatrix.pick(text, ctx.withWeek(true)) ?? pick;
    }
    final bubble = await _moodLine(pick, lang, profile);
    if (bubble == null) return null;

    final s = pick.situation;
    if (s.isEvent || (s == MoodSituation.doneButTired && MoodMatrix.fromText(text) != s)) _eventAt[s] = now;
    _light = null;
    switch (s.talk) {
      case MoodTalk.open:
        // back_after_gone na masaya / neutral → "kumusta ka na?" — makinig pa rin.
        final help = s.isGeneral ? profile.stressHelp : null;
        flow.openMood(s.slot, text, EmotionFusion.toneOf(text), lang,
            style: profile.style, choice: help == StressHelp.listen ? null : help);
        // H5e: susundan ng brain ng naka-save na payo / pampagaan → ginamit.
        final opened = flow.session;
        if (opened?.choice != null) await learner?.onSavedUsed(opened!, opened.choice!);
        await _remember(HopeFlow.anyTopic, null, now);
      case MoodTalk.light:
        flow.end();
        _light = s;
        _lightAt = now;
      case MoodTalk.none:
        flow.end();
    }
    return HopeReply([bubble], move: HopeMove.mood, step: HopeStep.mood, pick: pick);
  }

  /// "Ano ang kina-e-excite natin?" → "pupunta kami sa Baguio!" → isa pang
  /// linya ng parehong sitwasyon (isang beses lang), imbes na "hindi ko
  /// naintindihan". Tanong / utos / mabigat → hindi ito.
  Future<HopeReply?> _lightFollow(String text, ChatRoute route,
      {required ZoeLanguage lang, required CompanionProfile profile, required MoodContext context}) async {
    final s = _light;
    final at = _lightAt;
    _light = null;
    if (s == null || at == null || context.now.difference(at) >= HopeFlow.idle) return null;
    if (route.route != ZoeRoute.unknown && route.route != ZoeRoute.feeling) return null;
    if (context.tone.isDown || text.contains('?')) return null;
    final pick = MoodMatrix.resolve(s, text, context.mood, context.tone);
    final bubble = await _moodLine(pick, lang, profile);
    if (bubble == null) return null;
    return HopeReply([bubble], move: HopeMove.mood, step: HopeStep.mood, pick: pick);
  }

  Future<TextEntry?> _moodLine(MoodPick pick, ZoeLanguage lang, CompanionProfile profile) async {
    try {
      final q = pick.query(lang: lang, profile: profile, remember: remember);
      final line = await _pick(q);
      lastDebug = 'mood $pick [${line?.rung ?? 'wala'}]';
      if (line == null) return null;
      return TextEntry(
        fromZoe: true,
        text: line.render(name: profile.nickname),
        // H5e: walang 👍 / 👎 sa sensitibo (umiiyak, may sakit, sinisisi ang sarili…).
        line: pick.situation.scriptOnly ? null : lineRef(line, q),
      );
    } catch (e) {
      debugPrint('HopeChat mood $pick → wala: $e');
      return null;
    }
  }

  // ───────────────────────── H5d: huling usapan ─────────────────────────

  Future<HopeLast?> _lastSafe() async {
    if (!_lastLoaded) {
      _lastLoaded = true;
      final read = _readLast;
      if (read != null) {
        try {
          _last = HopeLast.parse(await read());
        } catch (e) {
          debugPrint('hope_last read failed: $e');
        }
      }
    }
    final l = _last;
    return l == null || flow.now.difference(l.at) >= HopeFlow.reopenFor ? null : l;
  }

  /// Tandaan ang topic + pinili (walang mensahe ng user). OFF ang long-term
  /// memory → RAM lang (nawawala pagsara ng app).
  Future<void> _remember(String? topic, StressHelp? choice, DateTime at) async {
    if (topic == null) return;
    final l = HopeLast(topic: topic, choice: choice, at: at);
    _last = l;
    _lastLoaded = true;
    final write = _writeLast;
    if (write == null || !remember) return;
    try {
      if (await _memoryOn()) await write(l.encode());
    } catch (e) {
      debugPrint('hope_last write failed: $e');
    }
  }

  /// H3b: tapos ang card ng alok — Accept ([saved]) → `action_done.<action>`;
  /// Cancel → `action_skip`. Tinatapos ang usapan.
  Future<List<ChatEntry>> cardDone(
    HopeCard card, {
    required bool saved,
    required ZoeLanguage lang,
    CompanionProfile profile = CompanionProfile.empty,
    MoodState mood = MoodState.content,
  }) async {
    final s = flow.session;
    final tone = s != null && s.topic == card.topic ? s.tone : ToneResult.neutral;
    flow.cardDone(saved: saved, topic: card.topic);
    if (saved) await learner?.onCardSaved(card.topic, lang); // H5e: nakatulong ang plano
    final read = EmotionFusion.fuse(tone: tone, topic: card.topic, profile: profile, current: mood);
    final step = saved ? '${HopeStep.actionDone.slot}.${card.action}' : HopeStep.actionSkip.slot;
    final line = await _line(read, step, lang, item: card.item);
    final say = line == null ? codeLine(saved ? HopeStep.actionDone : HopeStep.actionSkip, lang) : _say(line, read, card.item);
    lastDebug = 'card ${saved ? 'saved' : 'cancelled'} ${card.topic}/${card.action} → $step[${line?.rung ?? 'code'}]';
    return [TextEntry(fromZoe: true, text: say)];
  }

  // ───────────────────────── Bubbles ─────────────────────────

  Future<HopeReply?> _render(
    HopeTurn turn,
    String text, {
    required ZoeLanguage lang,
    required CompanionProfile profile,
    required MoodState mood,
    HopeFallback? fallback,
    bool memoryOn = true,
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
      case HopeMove.act:
        return _act(turn, text, lang: lang, profile: profile, mood: mood);
      case HopeMove.mood:
        return null; // hindi galing sa HopeFlow ([onMood])
      case HopeMove.start:
      case HopeMove.choose:
      case HopeMove.close:
      case HopeMove.skip:
      case HopeMove.follow:
        break;
    }
    _light = null;
    await _remember(s!.topic, s.choice, flow.now);

    final read = EmotionFusion.fuse(
      tone: _toneFor(text, s),
      topic: s.topic,
      profile: profile,
      current: mood,
    );
    final out = <ChatEntry>[];
    final rungs = <String>[];
    // H3c: remix (Plus) — hindi sa skip, at hindi kapag may pera / kalusugan /
    // legal sa usapan. Ang "sinabi ng user" para kay Qwen:
    //   choice → ang unang mensahe ng usapan (doon ang nararamdaman; ang
    //            "plano na lang" / chip ay pagpili lang);
    //   close / kasunod (H5d) → ang mensahe ngayon (o ang una kapag chip).
    final remixOk = (turn.move == HopeMove.start ||
            turn.move == HopeMove.choose ||
            turn.move == HopeMove.close ||
            turn.move == HopeMove.follow) &&
        !HopeRemix.scriptOnly([text, s.source]);
    String userFor(HopeStep step) {
      final now = text.trim();
      final first = s.source.trim();
      if (step == HopeStep.close || step.isFollow) return now.isNotEmpty ? now : first;
      // chat-2: nagkuwento na siya imbes na pumindot ("its my boss again") → pareho.
      if (step == HopeStep.listen && first.isNotEmpty && now != first && now.split(RegExp(r'\s+')).length >= 3) {
        return '${first.replaceAll(RegExp(r'[.!?\s]+$'), '')}. $now';
      }
      return first.isNotEmpty ? first : now;
    }
    HopeRemix? remix;
    for (final step in turn.steps) {
      // H3b: alok pagkatapos ng advice → tanong na may chips.
      if (step == HopeStep.actionOffer) {
        final offer = await _offer(s, read, lang);
        rungs.add('${step.slot}[${offer == null ? 'wala' : 'ok'}]');
        if (offer != null) out.add(offer);
        continue;
      }
      final q = read.query(step.slot,
          lang: lang,
          lighten: s.choice == StressHelp.lighten && !step.isFollow,
          remember: remember,
          slotTopic: step == HopeStep.more3 ? HopeFlow.anyTopic : null);
      HopeLine? line;
      try {
        line = q == null ? null : await _pick(q);
      } catch (e) {
        debugPrint('HopeChat pick ${step.slot} → wala: $e');
        line = null;
      }
      // Bagong usapan pero walang ack (pumalya ang DB) → dating daan na lang.
      if (line == null && step == HopeStep.ack && turn.move == HopeMove.start && text.isNotEmpty) {
        flow.reset();
        lastDebug = 'start pero walang ack → dating daan';
        return null;
      }
      // "any" ay walang close sa db → maikling linya ng code (hindi bagong comfort).
      final plain = s.topic == HopeFlow.anyTopic && step == HopeStep.close;
      final say = line?.render(name: read.nickname) ??
          (plain ? null : fallback?.call(step, s.choice)) ??
          codeLine(step, lang);
      rungs.add('${step.slot}[${line?.rung ?? 'code'}]');
      if (step == HopeStep.ask) {
        // H5e: may nakatulong na dati sa topic na ito → iyon ang itanong.
        final help = s.hint;
        final hint = help == null ? null : LearnLines.hint(help, lang, style: profile.style);
        if (hint != null) await learner?.hintShown();
        out.add(ClarifyEntry(
          question: hint ?? say,
          // H4b: small_win → [🎉 Kwento mo!] [🏆 Itabi natin] [✖].
          chips: s.topic == HopeFlow.winTopic
              ? winChips(lang, memoryOn: memoryOn)
              : choiceChips(lang, order: _learn.orderFor(s.topic!, last: s.avoid)),
          hope: HopeAsk.choice,
          hopeTopic: s.topic,
          hopeSource: s.source,
        ));
      } else if (followChips(step, s, lang, order: _learn.orderFor(s.topic!)) case final chips when chips.isNotEmpty) {
        // H5d: didnt_help → ang hindi pa nasusubukan; more_3 → ano'ng susunod.
        out.add(ClarifyEntry(
          question: say,
          chips: chips,
          hope: HopeAsk.choice,
          hopeTopic: s.topic,
          hopeSource: s.source,
        ));
      } else {
        final bubble = TextEntry(
          fromZoe: true,
          text: say,
          line: line == null || q == null || !rates(step) ? null : lineRef(line, q, session: s),
        );
        out.add(bubble);
        // H3c: isang remix lang bawat turn, linya ng DB lang. chat-2: ang ack
        // kung wala nang iba; mas mahalaga ang listen / advice kapag kasama.
        final userText = userFor(step);
        if (remixOk && (remix == null || remix.step == HopeStep.ack) && line != null && HopeRemix.remixes(step) && userText.isNotEmpty) {
          remix = HopeRemix(
            entry: bubble,
            step: step,
            topic: s.topic,
            script: say,
            userText: userText,
            userTone: read.userTone.name,
            zoeMood: read.moodFor(step.slot).name,
          );
        }
      }
    }
    lastDebug = '${turn.move.name} ${rungs.join(' ')} · ${read.debug}${_topicNote()}'
        '${remix == null ? '' : ' · remix ${remix.step.slot}'}'
        '${s.hint == null ? '' : ' · hint ${s.hint!.value}'}';
    await learner?.onTurn(turn, text, lang); // H5e
    return HopeReply(out, move: turn.move, read: read, remix: remix, step: turn.steps.isEmpty ? null : turn.steps.last);
  }

  /// H3b: ang alok — linya ng `action_offer` (walang save_win kapag OFF ang
  /// memory) + chips ayon sa tag. null = walang linya → gaya ng H2.
  Future<ClarifyEntry?> _offer(HopeSession s, EmotionRead read, ZoeLanguage lang) async {
    final topic = s.topic;
    if (topic == null) {
      flow.noOffer();
      return null;
    }
    final memOn = await _memoryOnSafe();
    final allowed = TopicActions.of(topic, memoryOn: memOn).toSet();
    final blocked = {
      for (final a in HopeAction.values)
        if (!allowed.contains(a)) a.tag,
    };
    final line = await _line(read, HopeStep.actionOffer.slot, lang, blocked: blocked);
    if (line == null) {
      flow.noOffer();
      return null;
    }
    var actions = [
      for (final a in HopeAction.parse(line.action))
        if (allowed.contains(a)) a,
    ];
    if (actions.isEmpty) actions = TopicActions.fallback(topic, allowed);
    if (actions.isEmpty) {
      flow.noOffer();
      return null;
    }
    flow.offered(actions, allowed);
    return ClarifyEntry(
      question: line.render(name: read.nickname),
      chips: offerChips(actions, lang, topic: topic),
      hope: HopeAsk.offer,
      hopeTopic: topic,
      hopeSource: s.source,
    );
  }

  /// H3b: may napili → [ActionBridge] → tanong / card.
  Future<HopeReply?> _act(
    HopeTurn turn,
    String text, {
    required ZoeLanguage lang,
    required CompanionProfile profile,
    required MoodState mood,
  }) async {
    final s = turn.session!;
    final act = turn.act!;
    final topic = s.topic;
    if (topic == null) {
      flow.reset();
      lastDebug = 'act pero walang topic → dating daan';
      return null;
    }
    final read = EmotionFusion.fuse(tone: _toneFor(text, s), topic: topic, profile: profile, current: mood);
    final now = flow.now;
    final open = act.action == HopeAction.task && act.stage == ActStage.begin
        ? await _openTasksSafe()
        : const <String>[];
    final next = ActionBridge.next(act, topic: topic, now: now, lang: lang, openTasks: open);
    final en = _en(lang);
    final out = <ChatEntry>[];
    String rung = '';
    StepsAsk? stepsAsk;

    switch (next.kind) {
      case BridgeKind.askItem:
        final line = await _line(read, '${HopeStep.actionItem.slot}.${next.action.tag}', lang);
        rung = line?.rung ?? 'code';
        out.add(ClarifyEntry(
          question: line == null ? codeItemQuestion(next.action, lang, topic: topic) : _say(line, read, null),
          chips: [noChip(lang)],
          hope: HopeAsk.item,
          hopeTopic: topic,
          hopeSource: s.source,
          hopeAction: next.action.tag,
        ));
        flow.wait(HopeStep.actionItem, action: next.action);

      case BridgeKind.pick:
        final line = await _line(read, HopeStep.actionPick.slot, lang);
        rung = line?.rung ?? 'code';
        final item = next.item;
        out.add(ClarifyEntry(
          question: line == null ? codeLine(HopeStep.actionPick, lang) : _say(line, read, null),
          chips: [
            for (final t in next.picks) ClarifyChip.hope(chipLabel(t), '${HopeFlow.pickPrefix}$t'),
            ClarifyChip.hope(
                item == null ? (en ? '➕ New one' : '➕ Bago') : '➕ ${chipLabel(ItemGuess.cap(item))}',
                HopeFlow.pickNew),
          ],
          hope: HopeAsk.pick,
          hopeTopic: topic,
          hopeSource: s.source,
          hopeAction: HopeAction.task.tag,
          hopeItem: item,
        ));
        flow.wait(HopeStep.actionPick, action: HopeAction.task, item: item, picks: next.picks);

      case BridgeKind.focus:
        final item = next.item!;
        final line = await _line(read, HopeStep.actionFocus.slot, lang, item: item);
        rung = line?.rung ?? 'code';
        out.add(ClarifyEntry(
          question: line == null
              ? (en ? '${ItemGuess.cap(item)} first. Just one.' : '${ItemGuess.cap(item)} muna. Isa lang.')
              : _say(line, read, item),
          chips: [ClarifyChip.hope(en ? '⏰ Start in 10 min' : '⏰ Simulan in 10 min', HopeFlow.focusRemind)],
          hope: HopeAsk.focus,
          hopeTopic: topic,
          hopeSource: s.source,
          hopeAction: HopeAction.task.tag,
          hopeItem: item,
        ));
        flow.wait(HopeStep.actionFocus, action: HopeAction.task, item: item);

      case BridgeKind.askTime:
        final title = await _title(next.titleSlot, next.item, next.action, lang);
        rung = 'title';
        out.add(ClarifyEntry(
          question: en ? '⏰ “$title” — what time?' : '⏰ “$title” — anong oras?',
          chips: [
            for (final t in next.times) ClarifyChip.hope(t.label, '${HopeFlow.timePrefix}${t.spec}'),
          ],
          hope: HopeAsk.time,
          hopeTopic: topic,
          hopeSource: s.source,
          hopeAction: next.action.tag,
          hopeItem: title,
        ));
        flow.wait(HopeStep.actionTime, action: next.action, item: title);

      case BridgeKind.typeTime:
        final title = next.title ?? ActionBridge.codeTitle(next.action, null, lang);
        out.add(ClarifyEntry(
          question: en
              ? 'Okay, just type the time (e.g. 7:30 PM or tomorrow 9 AM).'
              : 'Sige, i-type mo lang ang oras (hal. 7:30 PM o bukas 9 AM).',
          chips: [noChip(lang)],
          hope: HopeAsk.time,
          hopeTopic: topic,
          hopeSource: s.source,
          hopeAction: next.action.tag,
          hopeItem: title,
        ));
        flow.wait(HopeStep.actionTime, action: next.action, item: title);

      case BridgeKind.taskCard:
        final item = next.item!;
        out.add(ConfirmEntry.task(
          TaskDraft(title: ItemGuess.cap(item), date: ZoeDate.dayOnly(now)),
          hope: HopeCard(topic: topic, action: HopeAction.task.tag, item: item),
        ));
        flow.wait(HopeStep.card, action: HopeAction.task, item: item);

      case BridgeKind.stepsCard:
        final item = next.item!;
        final kind = next.stepKind ?? StepKind.generic;
        final (steps, from) = await _steps(kind, lang);
        rung = from;
        final card = ConfirmEntry.steps(
          StepsDraft(item: item, steps: steps, kind: kind.name),
          hope: HopeCard(topic: topic, action: HopeAction.steps.tag, item: item),
        );
        out.add(card);
        // H3c: template muna; si Qwen (Plus) ang gagawa ng hakbang sa background.
        stepsAsk = StepsAsk(card: card, item: item, kind: kind);
        flow.wait(HopeStep.card, action: HopeAction.steps, item: item);

      case BridgeKind.reminderCard:
        final when = ActionBridge.resolve(next.spec, now);
        final title = next.title ?? await _title(next.titleSlot, next.item, next.action, lang);
        if (when == null) {
          // Hindi mabasa ang oras → itanong ulit (type).
          out.add(ClarifyEntry(
            question: en
                ? 'Okay, just type the time (e.g. 7:30 PM or tomorrow 9 AM).'
                : 'Sige, i-type mo lang ang oras (hal. 7:30 PM o bukas 9 AM).',
            chips: [noChip(lang)],
            hope: HopeAsk.time,
            hopeTopic: topic,
            hopeSource: s.source,
            hopeAction: next.action.tag,
            hopeItem: title,
          ));
          flow.wait(HopeStep.actionTime, action: next.action, item: title);
          break;
        }
        final (day, time) = when;
        out.add(ConfirmEntry.reminder(
          ReminderDraft(title: title, date: day, time: time),
          hope: HopeCard(topic: topic, action: next.action.tag, item: next.item),
        ));
        flow.wait(HopeStep.card, action: next.action, item: next.item);

      case BridgeKind.winCard:
        final win = next.item!;
        out.add(ConfirmEntry.memory(
          MemoryDraft(content: win, kind: FactKind.win),
          hope: HopeCard(topic: topic, action: HopeAction.saveWin.tag),
        ));
        flow.wait(HopeStep.card, action: HopeAction.saveWin, item: win);

      case BridgeKind.noteCard:
        // H4b: 📝 pamagat mula sa `title.note.<topic>` + template na pupunan ng user.
        final item = next.item!;
        final title = await _title(next.titleSlot, item, HopeAction.note, lang);
        rung = 'title';
        out.add(ConfirmEntry.note(
          NoteDraft(title: title, content: ActionBridge.noteBody(topic, lang)),
          hope: HopeCard(topic: topic, action: HopeAction.note.tag, item: item),
        ));
        flow.wait(HopeStep.card, action: HopeAction.note, item: item);
    }
    lastDebug = 'act $act → ${next.kind.name}${rung.isEmpty ? '' : '[$rung]'} · ${read.debug}'
        '${stepsAsk == null ? '' : ' · steps ni Qwen (Plus)'}';
    return HopeReply(out, move: HopeMove.act, read: read, stepsAsk: stepsAsk);
  }

  // ───────────────────────── Mga linya ─────────────────────────

  /// Linya ng topic para sa [step] (hal. 'action_item.task'); null kapag wala.
  Future<HopeLine?> _line(EmotionRead read, String step, ZoeLanguage lang,
      {String? item, Set<String> blocked = const {}}) async {
    final q = read.query(step, lang: lang, item: item, remember: remember, blockedActions: blocked);
    if (q == null) return null;
    try {
      return await _pick(q);
    } catch (e) {
      debugPrint('HopeChat pick $step → wala: $e');
      return null;
    }
  }

  /// Ibigay ang linya na may {name} / {item}; malaking titik kapag nagsisimula
  /// sa {item} ("{item} muna." → "Report muna.").
  static String _say(HopeLine line, EmotionRead read, String? item) {
    final out = line.render(name: read.nickname, item: item);
    return line.text.startsWith('{item}') ? ItemGuess.cap(out) : out;
  }

  /// Pamagat ng paalala mula sa section `action` (o code), ≤ 60 letra.
  Future<String> _title(String? slot, String? item, HopeAction action, ZoeLanguage lang) async {
    HopeLine? line;
    if (slot != null) {
      try {
        line = await _pick(HopeQuery(section: 'action', slot: slot, lang: lang, item: item, remember: remember));
      } catch (e) {
        debugPrint('HopeChat title $slot → wala: $e');
      }
    }
    var title = line == null ? ActionBridge.codeTitle(action, item, lang) : ItemGuess.cap(line.render(item: item));
    if (title.length > 60) title = title.substring(0, 60).trim();
    return title;
  }

  /// 3 hakbang mula sa `steps.<kind>` (o generic, o code). Ibinabalik din kung
  /// saan galing (Developer › 20).
  Future<(List<String>, String)> _steps(StepKind kind, ZoeLanguage lang) async {
    for (final k in {kind, StepKind.generic}) {
      try {
        final line = await _pick(HopeQuery(section: 'action', slot: 'steps.${k.name}', lang: lang, remember: remember));
        final steps = line == null ? null : ActionBridge.splitSteps(line.text);
        if (steps != null) return (steps, 'steps.${k.name}[${line!.rung}]');
      } catch (e) {
        debugPrint('HopeChat steps ${k.name} → wala: $e');
      }
    }
    return (ActionBridge.codeSteps(lang), 'steps[code]');
  }

  Future<List<String>> _openTasksSafe() async {
    try {
      return await _openTasks();
    } catch (e) {
      debugPrint('HopeChat open tasks → wala: $e');
      return const [];
    }
  }

  Future<bool> _memoryOnSafe() async {
    try {
      return await _memoryOn();
    } catch (_) {
      return false;
    }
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

  // ───────────────────────── H5e: 👍 / 👎 ─────────────────────────

  /// Aling linya ang may 👍 / 👎: ang piniling tulong at ang pakikinig / payo
  /// pagkatapos nito. (Hindi ang ack, close, "lalo akong…", alok, at tanong.)
  static bool rates(HopeStep step) =>
      step.isChoice ||
      step == HopeStep.more1 ||
      step == HopeStep.more2 ||
      step == HopeStep.whatIf ||
      step == HopeStep.askOpinion;

  /// Ang [LineRef] ng [line] na nakuha sa [q]. [session] → topic + tulong.
  static LineRef lineRef(HopeLine line, HopeQuery q, {HopeSession? session}) => LineRef(
        uid: line.uid,
        slotKey: q.seenKey,
        text: line.text,
        topic: session?.topic,
        help: session?.choice?.value,
      );

  /// Na-👍 ang linya ([on] = false → binawi) → nakatulong ang [LineRef.help].
  Future<void> liked(LineRef line, ZoeLanguage lang, {bool on = true}) async =>
      learner?.onLiked(line.topic, StressHelp.fromValue(line.help), lang, on: on);

  // ───────────────────────── Mga label (code) ─────────────────────────

  static bool _en(ZoeLanguage l) => l == ZoeLanguage.english;

  /// [🎧 Kwento] [💡 Plano] [😄 Pampagaan] — ngayon lang, hindi sine-save.
  /// [order] (H5e) = ang mas nakakatulong muna.
  static List<ClarifyChip> choiceChips(ZoeLanguage lang, {List<StressHelp> order = StressHelp.values}) {
    final chips = {for (final c in _choices(lang)) c.hope: c};
    return [for (final h in order) chips[h.value]!];
  }

  static List<ClarifyChip> _choices(ZoeLanguage lang) => _en(lang)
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

  /// H5d: chips ng kasunod — [] kapag wala.
  ///   didnt_help → ang mga HINDI pa nasusubukan ([HopeFlow.othersFor])
  ///   more_3     → [🎧 Kwento pa] [💡 Plano] [😄 Pampagaan]
  static List<ClarifyChip> followChips(HopeStep step, HopeSession s, ZoeLanguage lang,
      {List<StressHelp> order = StressHelp.values}) {
    switch (step) {
      case HopeStep.didntHelp:
        final left = {for (final h in HopeFlow.othersFor(s)) h.value};
        return [
          for (final c in choiceChips(lang, order: order))
            if (left.contains(c.hope)) c,
        ];
      case HopeStep.more3:
        return [
          ClarifyChip.hope(_en(lang) ? '🎧 Keep talking' : '🎧 Kwento pa', StressHelp.listen.value),
          for (final c in choiceChips(lang, order: order))
            if (c.hope != StressHelp.listen.value) c,
        ];
      default:
        return const [];
    }
  }

  /// H3b: label ng chip ng alok. [topic] (H4b) = para sa 📝 (pros / cons vs isulat muna)
  /// at ⏰ ng lonely (kumustahin).
  static String actionLabel(HopeAction a, ZoeLanguage lang, {String? topic}) {
    final en = _en(lang);
    return switch (a) {
      HopeAction.task => en ? '✅ Make it a task' : '✅ Gawing task',
      HopeAction.steps => en ? '🪜 Break it down' : '🪜 Hatiin sa steps',
      HopeAction.reminder when topic == 'lonely' => en ? '⏰ Remind me to check in' : '⏰ Paalala: kumustahin',
      HopeAction.reminder => en ? '⏰ Remind me' : '⏰ Paalalahanan mo ako',
      HopeAction.rest => en ? '🌙 Rest reminder' : '🌙 Paalala magpahinga',
      HopeAction.takeBreak => '☕ Break reminder',
      HopeAction.saveWin => en ? '🏆 Save a win' : '🏆 Itabi ang panalo',
      HopeAction.note when topic == 'decision' => en ? '📝 Pros and cons' : '📝 Pros at cons',
      HopeAction.note => en ? '📝 Write it first' : '📝 Isulat muna',
    };
  }

  /// H4b: small_win ask — [🎉 Kwento mo!] [🏆 Itabi natin] [✖]. Memory OFF → walang 🏆.
  static List<ClarifyChip> winChips(ZoeLanguage lang, {bool memoryOn = true}) => [
        ClarifyChip.hope(_en(lang) ? '🎉 Tell me!' : '🎉 Kwento mo!', StressHelp.listen.value),
        if (memoryOn)
          ClarifyChip.hope(_en(lang) ? '🏆 Save it' : '🏆 Itabi natin', '${HopeFlow.actPrefix}${HopeAction.saveWin.tag}'),
        noChip(lang),
      ];

  /// H3b: [✖ Hindi na] / [✖ No thanks].
  static ClarifyChip noChip(ZoeLanguage lang) =>
      ClarifyChip.hope(_en(lang) ? '✖ No thanks' : '✖ Hindi na', HopeFlow.actNo);

  /// H3b: chips ng alok + [✖].
  static List<ClarifyChip> offerChips(List<HopeAction> actions, ZoeLanguage lang, {String? topic}) => [
        for (final a in actions)
          ClarifyChip.hope(actionLabel(a, lang, topic: topic), '${HopeFlow.actPrefix}${a.tag}'),
        noChip(lang),
      ];

  /// Pamagat ng task sa chip (≤ 28 letra).
  static String chipLabel(String title) {
    final t = title.trim();
    return t.length <= 28 ? t : '${t.substring(0, 27).trim()}…';
  }

  /// H3b: tanong ng item kapag walang linya.
  static String codeItemQuestion(HopeAction a, ZoeLanguage lang, {String? topic}) {
    final en = _en(lang);
    return switch (a) {
      HopeAction.saveWin => en ? "What's one win you had lately?" : "Ano 'yung isang panalo mo kamakailan?",
      HopeAction.steps => en ? 'What should we break down?' : "Ano 'yung hahatiin natin?",
      HopeAction.reminder when topic == 'lonely' => en ? 'Who would you like to check in on?' : "Sino'ng kukumustahin mo?",
      HopeAction.reminder => en ? 'What should I remind you about?' : 'Ano ang ipapaalala ko?',
      HopeAction.note => en ? 'What should we write down, in a few words?' : "Ano'ng isusulat natin, sa ilang salita?",
      _ => en ? "What's the one thing you'll start with?" : "Ano 'yung uunahin mo?",
    };
  }

  /// Pangalan ng topic sa loob ng tanong ("Tungkol ba 'to sa dami ng gagawin…").
  static String topicPhrase(String topic, ZoeLanguage lang) => _en(lang)
      ? switch (topic) {
          'overwhelmed' => 'having too much to do',
          'procrastination' => 'putting things off',
          'work_tired' => 'being tired from work',
          'self_doubt' => 'doubting yourself',
          'comeback' => 'starting again',
          'focus_study' => 'focusing while studying',
          'sleep_habits' => 'your sleep habits',
          'decision' => 'a decision',
          'motivation_low' => 'low motivation',
          'big_day_tomorrow' => 'a big day tomorrow',
          'comparison' => 'comparing yourself to others',
          'lonely' => 'feeling alone',
          'boss_coworker' => 'your boss or a coworker',
          'small_win' => 'a win',
          _ => topic,
        }
      : switch (topic) {
          'overwhelmed' => 'dami ng gagawin',
          'procrastination' => 'pagpapaliban ng gawain',
          'work_tired' => 'pagod sa trabaho',
          'self_doubt' => 'pagdududa sa sarili',
          'comeback' => 'pagsisimula ulit',
          'focus_study' => 'hirap mag-focus sa pag-aaral',
          'sleep_habits' => 'puyat at oras ng tulog',
          'decision' => 'isang desisyon',
          'motivation_low' => 'kawalan ng gana',
          'big_day_tomorrow' => 'malaking araw bukas',
          'comparison' => 'pagkukumpara sa iba',
          'lonely' => 'pakiramdam na mag-isa',
          'boss_coworker' => 'boss o katrabaho',
          'small_win' => 'isang panalo',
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
          'focus_study' => "🎯 Can't focus",
          'sleep_habits' => '🌙 Sleep habits',
          'decision' => '🤔 A decision',
          'motivation_low' => '🔋 Low motivation',
          'big_day_tomorrow' => '📅 Big day tomorrow',
          'comparison' => '👀 Comparing myself',
          'lonely' => '🫂 Feeling alone',
          'boss_coworker' => '🗣️ Boss / coworker',
          'small_win' => '🎉 A win',
          _ => topic,
        }
      : switch (topic) {
          'overwhelmed' => '📚 Dami ng gagawin',
          'procrastination' => '⏳ Pagpapaliban',
          'work_tired' => '💼 Pagod sa trabaho',
          'self_doubt' => '💭 Pagdududa sa sarili',
          'comeback' => '🌱 Pagsisimula ulit',
          'focus_study' => '🎯 Hirap mag-focus',
          'sleep_habits' => '🌙 Tulog / puyat',
          'decision' => '🤔 Desisyon',
          'motivation_low' => '🔋 Walang gana',
          'big_day_tomorrow' => '📅 Malaking araw bukas',
          'comparison' => '👀 Pagkukumpara',
          'lonely' => '🫂 Mag-isa',
          'boss_coworker' => '🗣️ Boss / katrabaho',
          'small_win' => '🎉 Panalo',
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
      HopeStep.actionOffer => en ? 'Want me to help with one small step?' : 'Gusto mo bang tulungan kita sa isang maliit na hakbang?',
      HopeStep.actionPick => en ? 'Which one should we do first?' : 'Alin ang uunahin natin?',
      HopeStep.actionFocus => en ? 'That one first. Just one.' : 'Iyan muna. Isa lang.',
      HopeStep.actionItem => en ? "What's the one thing you'll start with?" : "Ano 'yung uunahin mo?",
      HopeStep.actionDone => en ? 'Done — saved! ✓' : 'Ayan, na-save na! ✓',
      HopeStep.actionSkip => en ? "That's okay. I'm still here. 💜" : 'Okay lang. Nandito lang ako. 💜',
      HopeStep.actionTime || HopeStep.card => en ? 'Okay.' : 'Sige.',
      // H5d — kasunod (kapag walang linya sa db)
      HopeStep.more1 => en ? "Go on, I'm listening." : 'Sige, kwento mo pa. Nakikinig ako.',
      HopeStep.more2 => en ? 'That makes sense, with everything you said.' : 'Gets ko, sa lahat ng kinwento mo.',
      HopeStep.more3 => en ? 'Want to keep talking, or try something?' : 'Tuloy pa natin ang kwento, o may susubukan na tayo?',
      HopeStep.whatIf => en
          ? "If that happens, we start from there. You don't have to solve it all now."
          : 'Kung mangyari man, doon tayo magsisimula. Hindi kailangang lutasin lahat ngayon.',
      HopeStep.didntHelp => en ? "Okay, that one didn't fit. Let's try another way." : 'Okay, hindi iyon ang bagay. Iba naman ang subukan natin.',
      HopeStep.better => en ? "I'm glad it feels lighter. 💜" : 'Masaya akong gumaan na. 💜',
      HopeStep.worse => en ? "I'm here. No plans for now, just tell me." : 'Nandito ako. Walang plano muna, sabihin mo lang.',
      HopeStep.askOpinion => en ? 'Start with the smallest step. You decide.' : 'Simulan sa pinakamaliit na hakbang. Ikaw ang magpapasya.',
      HopeStep.thanks => en ? 'Anytime. 💜' : 'Walang anuman. 💜',
      HopeStep.reopen => en ? 'Is this about earlier? How is it now?' : "Yung kanina ba? Kumusta na?",
      HopeStep.mood => en ? "I'm here. Tell me about it." : 'Nandito ako. Kwento mo lang.',
      HopeStep.close => en ? "I'm here whenever you need me again." : 'Nandito lang ako kapag kailangan mo ulit.',
    };
  }
}