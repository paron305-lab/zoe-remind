import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/sandbox/summary_checker.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/memory/episode_rules.dart';

/// Z4c — sa idle, pinapaganda ang mga episode:
///   1. Plus: si Qwen ang nagbubuod ng ISANG araw (pinakabago muna) na buod
///      pa ng code → "Nag-away kayo ni mama at kinakabahan ka sa Math exam
///      mo." SummaryChecker (Sandbox) ang may huling salita: bagsak / timeout
///      → buod ng code pa rin (hindi na susubukan ulit ang araw na iyon
///      hanggang isara ang app).
///   2. Lahat ng phone na may e5: vector ng buod (hanggang [vectorsPerRun]) →
///      para sa `[e1]` ayon sa kahulugan.
///
/// Kailan ([runOnce]): tinatawag ng ZoeChatController kapag walang ginagawa
/// ang user nang [idleDelay] (bukas ang chat). Isa lang bawat idle. Nag-send
/// ang user → [cancel] (ihihinto si Qwen, hindi maghihintay ang user).
/// OFF ang long-term memory → walang ginagawa. Hindi nagta-throw.
class EpisodeSummarizer {
  EpisodeSummarizer({
    Future<bool> Function()? canSpeak,
    Stream<String> Function(List<BrainMessage> messages)? generate,
    void Function()? stop,
    Future<Float32List?> Function(String text)? vectorOf,
    String Function()? vectorModel,
    ChatHistoryRepository? history,
    EpisodeRepository? repo,
    SettingsRepository? settings,
    DateTime Function()? clock,
    Duration? timeout,
  })  : _canSpeak = canSpeak ?? ZoeSpeaker.instance.canSpeak,
        _generate = generate ?? _qwen,
        _stop = stop ?? QwenEngine.instance.stop,
        _vectorOf = vectorOf ?? ((t) => EmbedService.instance.queryVector(t)),
        _vectorModel = vectorModel ?? (() => EmbedService.instance.spec.id),
        _history = history ?? ChatHistoryRepository(),
        _repo = repo ?? EpisodeRepository(clock: clock),
        _settings = settings ?? SettingsRepository(),
        _clock = clock ?? DateTime.now,
        _timeout = timeout ?? summaryTimeout;

  static final instance = EpisodeSummarizer();

  /// Gaano katagal walang ginagawa ang user bago magsimula.
  static const idleDelay = Duration(seconds: 20);

  /// Hanggang kailan hihintayin si Qwen (walang naghihintay na user, kaya mas mahaba).
  static const summaryTimeout = Duration(seconds: 15);

  /// Ilang araw pabalik.
  static const lookbackDays = 7;

  /// Ilang mensahe ng user ang ibinibigay kay Qwen (huli muna) at gaano kahaba bawat isa.
  static const maxMessages = 20;
  static const messageChars = 120;

  /// Ilang vector bawat idle.
  static const vectorsPerRun = 3;

  final Future<bool> Function() _canSpeak;
  final Stream<String> Function(List<BrainMessage> messages) _generate;
  final void Function() _stop;
  final Future<Float32List?> Function(String text) _vectorOf;
  final String Function() _vectorModel;
  final ChatHistoryRepository _history;
  final EpisodeRepository _repo;
  final SettingsRepository _settings;
  final DateTime Function() _clock;
  final Duration _timeout;

  /// Mga araw na bumagsak ngayong bukas ang app (hindi na uulitin), bilang
  /// 'araw#bilang ng mensahe' — ginawa ulit ang episode (may bagong mensahe)
  /// → susubukan ulit.
  final _failed = <String>{};

  static String _key(Episode e) => '${e.day}#${e.msgCount}';

  Future<IdleRun>? _running;
  bool _cancelled = false;

  /// Huling resulta (Developer › 17).
  static String lastResult = '–';

  // ───────────────────────── Takbo ─────────────────────────

  /// Isang takbo: isang Qwen na buod (Plus) + hanggang [vectorsPerRun] na vector.
  /// [includeToday] = kasama ang episode NGAYON (Developer › 17 lang, para
  /// masubukan agad pagkatapos ng "Ngayong araw (test)"). Sa Developer, sinusubukan
  /// ulit kahit bumagsak na.
  Future<IdleRun> runOnce(ZoeLanguage language, {bool includeToday = false}) {
    final running = _running;
    if (running != null) return running;
    _cancelled = false;
    final run = _run(language, includeToday).whenComplete(() => _running = null);
    _running = run;
    return run;
  }

  /// Ihinto (nag-send ang user). Hinihintay saglit (≤ 2 s) na matapos.
  Future<void> cancel() async {
    final running = _running;
    if (running == null) return;
    _cancelled = true;
    try {
      _stop();
    } catch (_) {}
    try {
      await running.timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  Future<IdleRun> _run(ZoeLanguage language, bool includeToday) async {
    try {
      if (!await _settings.isLongTermMemoryOn()) return _done(const IdleRun('OFF ang memory'));
      final now = _clock();
      final today = DateTime(now.year, now.month, now.day);
      final from = DateTime(today.year, today.month, today.day - lookbackDays);
      final until = includeToday ? DateTime(today.year, today.month, today.day + 1) : today;
      final episodes = [
        for (final e in await _repo.between(ZoeDate.key(from), ZoeDate.key(until)))
          if (!e.isEmpty) e,
      ]..sort((a, b) => b.day.compareTo(a.day)); // pinakabago muna

      var summarized = '';
      final pending = [for (final e in episodes) if (e.source == EpisodeSource.code) e];
      final canSpeak = await _canSpeak();
      if (canSpeak) {
        for (final e in pending) {
          if (_cancelled) break;
          if (!includeToday && _failed.contains(_key(e))) continue;
          summarized = await _summarize(e, language);
          break; // isa lang bawat idle
        }
      } else if (pending.isNotEmpty) {
        // Para makita sa Developer kung bakit walang buod ni Qwen.
        summarized = 'qwen: hindi pa handa — ${await ZoeSpeaker.plusDiagnosis()}';
      }
      if (_cancelled) return _done(IdleRun('hininto (nag-send ang user)${_tail(summarized)}'));

      final vectors = await _fillVectors(includeToday);
      final did = (canSpeak && summarized.isNotEmpty) || vectors > 0;
      return _done(IdleRun(
        [
          if (summarized.isNotEmpty) summarized,
          if (vectors > 0) 'vector: $vectors',
          if (summarized.isEmpty && vectors == 0) 'walang gagawin',
        ].join(' · '),
        didWork: did,
      ));
    } catch (e) {
      debugPrint('EpisodeSummarizer failed: $e');
      return _done(IdleRun('pumalya: $e'));
    }
  }

  static String _tail(String s) => s.isEmpty ? '' : ' · $s';

  static IdleRun _done(IdleRun r) {
    lastResult = r.status;
    return r;
  }

  /// Buod ni Qwen ng [e]. Ibinabalik ang status ("qwen 2026-12-01: pasa · 4.1s").
  Future<String> _summarize(Episode e, ZoeLanguage language) async {
    final d = ZoeDate.parseKey(e.day);
    final next = ZoeDate.key(DateTime(d.year, d.month, d.day + 1));
    final all = (await _history.userTextsByDay(e.day, next))[e.day] ?? const <String>[];
    final kept = EpisodeRules.keep(all);
    if (kept.isEmpty) {
      _failed.add(_key(e));
      return 'qwen ${e.day}: laktaw (walang magagamit na mensahe)';
    }
    if (all.length != e.msgCount) {
      // May bagong mensahe → gagawin ulit ng EpisodeWriter (o "Ngayong araw (test)").
      return 'qwen ${e.day}: laktaw (${all.length} mensahe na, ${e.msgCount} sa episode — gawin ulit muna)';
    }

    final messages = messagesFor(e, kept, language);
    final now = _clock();
    final result = await ReplyChecker.run(
      message: kept.join('\n'),
      pack: SummaryChecker.sourcePack(now),
      fallback: '',
      ask: () => _generate(messages),
      language: language,
      now: now,
      timeout: _timeout,
      stop: _stop,
    );
    if (_cancelled) return 'qwen ${e.day}: hininto';

    var issues = result.issues.map((i) => i.code).toList();
    var ok = result.fromQwen;
    var text = result.text;
    if (ok) {
      final v = SummaryChecker.check(text, userTexts: kept, language: language, now: now);
      ok = v.passed;
      text = v.text;
      issues = v.codes.toList();
    }
    final secs = '${(result.elapsed.inMilliseconds / 1000).toStringAsFixed(1)}s';
    if (!ok) {
      _failed.add(_key(e));
      return 'qwen ${e.day}: bagsak ${issues.join(', ')} · $secs';
    }

    // Baka nagbago habang nagbubuod (bagong mensahe → ginawa ulit ng writer).
    final fresh = await _repo.byDay(e.day);
    if (fresh == null || fresh.msgCount != e.msgCount || fresh.source != EpisodeSource.code) {
      return 'qwen ${e.day}: nagbago, laktaw';
    }
    await _repo.upsert(fresh.copyWith(summary: text, source: EpisodeSource.qwen, clearVec: true));
    return 'qwen ${e.day}: pasa · $secs';
  }

  /// Vector ng mga episode na wala pa (o luma ang model). Ibinabalik kung ilan.
  Future<int> _fillVectors(bool includeToday) async {
    final model = _vectorModel();
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final from = DateTime(today.year, today.month, today.day - EpisodeRecall.packDays);
    final until = includeToday ? DateTime(today.year, today.month, today.day + 1) : today;
    final todo = [
      for (final e in await _repo.between(ZoeDate.key(from), ZoeDate.key(until)))
        if (!e.isEmpty && (e.vec == null || e.model != model)) e,
    ]..sort((a, b) => b.day.compareTo(a.day));
    var done = 0;
    for (final e in todo.take(vectorsPerRun)) {
      if (_cancelled) break;
      final v = await _vectorOf(textForVector(e));
      if (v == null) break; // walang e5 sa phone na ito / hindi pa handa
      await _repo.upsert(e.copyWith(vec: v, model: model));
      done++;
    }
    return done;
  }

  // ───────────────────────── Prompt (pure) ─────────────────────────

  /// Ang ive-vector: buod + paksa (para tumama kahit iba ang salita).
  static String textForVector(Episode e) =>
      [e.summary, if (e.topics.isNotEmpty) e.topics.join(', ')].join(' · ');

  static String _languageRule(ZoeLanguage language) => switch (language) {
        ZoeLanguage.english => 'Write in English.',
        ZoeLanguage.tagalog => 'Write in Tagalog (Filipino).',
        ZoeLanguage.both => 'Write in Taglish (Tagalog mixed with English), like the user.',
      };

  /// System prompt ng buod.
  static String systemFor(ZoeLanguage language) =>
      'You write a short memory note about ONE day of chat between Zoe and the user.\n'
      'Rules:\n'
      '- Use ONLY what the user said. Never invent names, people, places, times, dates, numbers or events.\n'
      '- 1 or 2 short sentences, at most 25 words. Talk to the user ("you").\n'
      '- Say what happened and how the user felt. No advice, no questions, no greetings.\n'
      '- Never mention self-harm, phone numbers or hotlines.\n'
      '- No lists, no labels, no quotes.\n'
      '- ${_languageRule(language)}';

  /// Halimbawa (ibang paksa — traffic / meeting / boss).
  static (String, String) _example(ZoeLanguage language) {
    const user = 'USER SAID:\n- grabe traffic kanina\n- late ako sa meeting\n- buti mabait si boss\n'
        'NOTES: mood: stressed; events: meeting\n\nWrite the memory note.';
    return switch (language) {
      ZoeLanguage.english => (user, 'You were late to a meeting because of traffic, but your boss was kind about it.'),
      ZoeLanguage.tagalog => (user, 'Na-late ka sa meeting dahil sa trapiko, pero mabait naman ang boss mo.'),
      ZoeLanguage.both => (user, "Na-late ka sa meeting dahil sa traffic, pero buti mabait si boss sa'yo."),
    };
  }

  /// Mga mensahe kay Qwen: system → halimbawa → mga sinabi ng user ng araw na iyon.
  static List<BrainMessage> messagesFor(Episode e, List<String> kept, ZoeLanguage language) {
    final last = kept.length > maxMessages ? kept.sublist(kept.length - maxMessages) : kept;
    String cut(String s) {
      final flat = s.replaceAll(RegExp(r'\s+'), ' ').trim();
      return flat.length <= messageChars ? flat : '${flat.substring(0, messageChars - 1)}…';
    }

    final notes = <String>[
      if (e.moods.isNotEmpty)
        'mood: ${e.moods.map((m) => EpisodeRules.toneLabel(m.tone, tagalog: false)).join(', ')}',
      if (e.events.isNotEmpty)
        'events: ${e.events.map((ev) => EpisodeRules.eventLabel(ev, tagalog: false)).join(', ')}',
      if (e.topics.isNotEmpty) 'topics: ${e.topics.join(', ')}',
    ];
    final (exUser, exNote) = _example(language);
    return [
      BrainMessage.system(systemFor(language)),
      BrainMessage.user(exUser),
      BrainMessage.assistant(exNote),
      BrainMessage.user(
        'USER SAID:\n${last.map((t) => '- ${cut(t)}').join('\n')}\n'
        '${notes.isEmpty ? '' : 'NOTES: ${notes.join('; ')}\n'}'
        '\nWrite the memory note.',
      ),
    ];
  }

  /// Totoong Qwen. May tumatakbo pang generation → maghintay nang kaunti.
  static Stream<String> _qwen(List<BrainMessage> messages) async* {
    final engine = QwenEngine.instance;
    final until = DateTime.now().add(const Duration(seconds: 3));
    while (engine.isGenerating && DateTime.now().isBefore(until)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    yield* engine.generate(messages, maxTokens: InferenceConfig.speakMaxTokens);
  }
}

/// Resulta ng isang takbo sa idle.
class IdleRun {
  const IdleRun(this.status, {this.didWork = false});

  /// Para sa Developer › 17.
  final String status;

  /// true = may nagawa → puwedeng subukan ulit sa susunod na idle.
  final bool didWork;

  @override
  String toString() => status;
}