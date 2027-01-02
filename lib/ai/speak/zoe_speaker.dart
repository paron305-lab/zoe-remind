import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/ai/sandbox/knowledge_checker.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/speak/talk_turns.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/bank_example.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/example_bank.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Z2 — Nagsasalita si Zoe (grounded): si Qwen (Plus 2B lang) ang gumagawa
/// ng sariling sagot mula sa Context Pack, at ang Sandbox (ReplyChecker) ang
/// may huling salita.
///
///   Mensahe: "pagod na ako, may meeting pa bukas"
///   Pack:    [mood] user: tired 1 · zoe: gentle
///            [s1] reminder · Meeting kay boss · tomorrow 09:00
///   Qwen:    "Pahinga ka muna ha, may meeting ka pa bukas ng 9 💜"  → pasa → ipinapakita
///   Qwen:    "Meeting mo bukas ng 10 kasama si Ana"                → bagsak → script line
///
/// Mga bantay:
///   • Plus lang ([canSpeak]): pinili ang Zoe Plus sa Settings, ready, at nasa
///     phone ang file. Lite / walang model → hindi tinatawag si Qwen.
///   • Crisis (pack blocked / CrisisGuard) → script line, walang Qwen
///     (ginagawa ng ReplyChecker.run).
///   • Pumalya / timeout ([InferenceConfig.speakTimeout]) / bagsak → [fallback].
///   • Walang sinusulat sa database. Ang tumatawag ang bahala sa use_count
///     ([SpokenReply.usedRefs]).
///   • Hindi nagta-throw.
///
/// Prompt: pareho lagi ang system (bawat wika) para ma-reuse ni llama.cpp ang
/// nabasa na; ang pack + mensahe ay nasa huling user turn.
///
/// Z3 (example bank): ang static na halimbawa ay pinapalitan ng hanggang
/// [ExampleBank.maxExamples] na halimbawang pinakakahawig ng mensahe (mga
/// nagustuhan ng user + seeds), pinakakahawig sa huli. May style line sa dulo
/// ng system kapag ≥ 3 na ang 👍 (bihirang magbago → cached pa rin). Walang
/// tugmang halimbawa → ang static na halimbawa ng Z2. Bagong bantay:
/// [copiedFromExample] — fact na galing sa LUMANG halimbawa pero wala sa
/// bagong pack → script line.
///
/// Sa test: ipasa ang [canSpeak], [generate], [stop] (pekeng Qwen) — walang
/// model, walang database → `flutter test test/ai/zoe_speaker_test.dart`.
/// Z3: kapag pekeng [generate] at walang [examples] / [style], hindi
/// ginagalaw ang example bank (static na halimbawa).
///
/// H3c — ZoeHope (Plus lang):
///   • [remix] — sinasabi ni Qwen sa sariling salita ang script line ng
///     ZoeHope (choice o close step). Pareho ang system prompt (Z2) + boses ni
///     Zoe (LoRA); ang FACTS ay [ContextPack.forHope] (u + m + `[hope]`); isang
///     static na halimbawa ng remix (hindi ang example bank). Sandbox: lahat ng
///     bantay + hope rules ([HopeCheck]). Bagsak / timeout → script line.
///       [hope] … step: listen · line: "Ang bigat ng araw mo. Nandito lang ako."
///       USER:  pagod na pagod ako sa trabaho
///       Qwen:  "Ang bigat ng trabaho mo ngayon, ha. Nandito lang ako 💜" → pasa
///       Qwen:  "Dapat magpahinga ka muna."                             → hope_advice_in_listen
///   • [steps] — 3 maliit na hakbang para sa item ng 🪜 Hatiin (walang LoRA,
///     mas sumusunod sa utos). Sandbox: [ReplyChecker.checkSteps]. Bagsak →
///     null (template ang naiiwan sa card).
///   Sa test: [generate] (pekeng Qwen) ang ginagamit din ng remix / steps,
///   o ipasa ang [generateMax] para makita ang maxTokens / voice.
///
/// chat-2 — ORDINARYONG USAPAN na may huling palitan ([speak] na may `turns`):
///     system
///     USER: i just got home        → Zoe: Welcome back! How was your day?
///     FACTS + USER: it was long    → Qwen
///   • Ang mga palitan ang pumapalit sa mga halimbawa ng Z3 (parehong anyo sa
///     prompt), kaya halos hindi humahaba ang binabasa at iisa ang naaalalang
///     simula (system prompt).
///   • [TalkTask] = dagdag na utos para sa "what do you mean?" / "hindi yan".
///   • Sandbox: + ulit / gaya / "I'll remind you" ([SandboxTalk]).
class ZoeSpeaker {
  ZoeSpeaker({
    Future<bool> Function()? canSpeak,
    Stream<String> Function(List<BrainMessage> messages)? generate,
    void Function()? stop,
    String? Function()? modelName,
    Duration? timeout,
    DateTime Function()? clock,
    Future<void> Function()? load,
    Future<List<BankExample>> Function(String message, ZoeLanguage language)? examples,
    Future<String?> Function()? style,
    Future<void> Function()? warmBank,
    Future<void> Function()? prepare,
    QwenAsk? generateMax,
    bool Function({required bool after})? cold,
    bool Function(int maxTokens)? cutShort,
  })  : _cold = cold ?? (generate == null ? _qwenCold : _notCold),
        _cutShort = cutShort ?? (generate == null ? _qwenCut : _notCut),
        _canSpeak = canSpeak ?? _plusReady,
        _generate = generate ?? _qwen,
        // H3c: remix / steps (iba ang maxTokens / voice). Pekeng [generate]
        // (test) → iyon din ang ginagamit.
        _generateMax = generateMax ?? (generate == null ? _qwenMax : _fixed(generate)),
        _stop = stop ?? QwenEngine.instance.stop,
        _modelName = modelName ?? (() => QwenEngine.instance.loadedModelName),
        _timeout = timeout ?? InferenceConfig.speakTimeout,
        _clock = clock ?? DateTime.now,
        _load = load ?? QwenEngine.instance.load,
        // Z3: pekeng Qwen / load (test) at walang ipinasang bank → walang
        // halimbawa (static na halimbawa ng Z2), walang database / e5.
        _examples = examples ?? (generate == null ? _bankExamples : _noExamples),
        _style = style ?? (generate == null ? ExampleBank.instance.styleLine : _noStyle),
        _warmBank = warmBank ?? (load == null ? ExampleBank.instance.warmUp : _noWarm),
        // chat-0: pekeng Qwen / load (test) → walang ihahanda.
        _prepare = prepare ?? (generate == null && load == null ? _prepareQwen : _noWarm);

  /// Ang ginagamit ng app.
  static final instance = ZoeSpeaker();

  /// Hindi kailanman nagsasalita (script lang). Para sa mga test na may
  /// pekeng Retriever (ChatPreviewBrain) — walang database, walang model.
  static final off = ZoeSpeaker(
    canSpeak: () async => false,
    stop: () {},
    modelName: () => null,
    load: () async {},
    examples: (_, __) async => const [],
    style: () async => null,
    warmBank: () async {},
  );

  /// Huling resulta (para sa Developer › 14): "pasa · 3.1s", "timeout · 8.0s",
  /// "bagsak: invented_time · 2.4s", "Lite — script".
  static String lastResult = '–';

  final Future<bool> Function() _canSpeak;
  final Stream<String> Function(List<BrainMessage> messages) _generate;
  final void Function() _stop;
  final String? Function() _modelName;
  final Duration _timeout;
  final DateTime Function() _clock;
  final Future<void> Function() _load;
  final Future<List<BankExample>> Function(String message, ZoeLanguage language) _examples;
  final Future<String?> Function() _style;
  final Future<void> Function() _warmBank;
  final Future<void> Function() _prepare;
  final QwenAsk _generateMax;
  final bool Function({required bool after}) _cold;
  final bool Function(int maxTokens) _cutShort;

  /// chat-2: nilo-load pa ba ang model, o unang beses binasa ang system prompt,
  /// sa huling sagot? Hindi iyon sukatan ng bilis ng phone (SpeakGate).
  bool wasCold = false;

  /// H3c: haba ng remix (tokens) — 1–2 maikling pangungusap (≤ 220 letra).
  static const remixMaxTokens = 64;

  /// H3c: haba ng 3 hakbang (tokens) — 3 linya, ≤ 40 letra bawat isa.
  static const stepsMaxTokens = 72;

  /// H3c: huling resulta ng remix / steps (para sa Developer › 20 sa H3d).
  static String lastRemix = '–';
  static String lastSteps = '–';

  /// Ihanda si Qwen (load lang, walang sagot) para hindi kainin ng pag-load
  /// ang [InferenceConfig.speakTimeout] sa unang mensahe. Plus lang.
  /// Tinatawag pagbukas ng chat. Ligtas tawagin nang paulit-ulit; hindi nagta-throw.
  Future<void> warmUp() async {
    try {
      if (await canSpeak()) {
        await _load();
        // Z3: vector ng seeds (para may halimbawa agad sa unang mensahe), saka
        // chat-0: ipabasa na kay Qwen ang system prompt (isang beses lang).
        // Sunod-sunod para hindi mag-agawan sa CPU.
        unawaited(_warmRest());
      }
    } catch (e) {
      debugPrint('ZoeSpeaker warm-up failed: $e');
    }
  }

  Future<void> _warmRest() async {
    for (final step in [_warmBank, _prepare]) {
      try {
        await step();
      } catch (e) {
        debugPrint('ZoeSpeaker warm-up failed: $e');
      }
    }
  }

  /// Pwede bang magsalita si Qwen ngayon? (Plus + ready.) Pumalya → false.
  Future<bool> canSpeak() async {
    try {
      return await _canSpeak();
    } catch (e) {
      debugPrint('ZoeSpeaker canSpeak failed: $e');
      return false;
    }
  }

  /// Sariling sagot ni Zoe para sa [message], gamit ang [pack].
  /// Kapag hindi pwede / pumalya / bagsak → [fallback] (fromQwen = false).
  /// [useExamples] = false → static na halimbawa lang (Developer › 14: para
  /// makita ang oras na may / walang halimbawa).
  /// [timeout] = gaano katagal hihintayin (default [InferenceConfig.speakTimeout]).
  /// chat-2: [turns] = huling palitan (luma → bago; [TalkTurns.fit]); [task] =
  /// dagdag na utos; [grace] = dagdag na hintay kapag nagsusulat na.
  Future<SpokenReply> speak(
    String message, {
    required ContextPack pack,
    required String fallback,
    ZoeLanguage language = ZoeLanguage.both,
    bool useExamples = true,
    Duration? timeout,
    List<TalkTurn> turns = const [],
    TalkTask? task,
    Duration grace = Duration.zero,
  }) async {
    wasCold = false;
    if (!await canSpeak()) {
      lastResult = 'hindi Plus — script';
      return SpokenReply.script(fallback, 'hindi Plus');
    }
    try {
      final before = _cold(after: false);
      final examples = useExamples && turns.isEmpty && !pack.blocked
          ? await _safeExamples(message, language)
          : const <BankExample>[];
      final style = useExamples && !pack.blocked ? await _safeStyle() : null;
      final messages =
          messagesFor(message, pack, language, examples: examples, style: style, turns: turns, task: task);
      final result = await ReplyChecker.run(
        message: message,
        pack: pack,
        fallback: fallback,
        ask: () => _generate(messages),
        language: language,
        now: _clock(),
        timeout: timeout ?? _timeout,
        stop: _stop,
        grace: grace,
        cutShort: () => _cutShort(InferenceConfig.speakMaxTokens),
        talk: SandboxTalk(
          you: [for (final t in turns) t.you],
          zoe: [for (final t in turns) t.zoe],
          staticWords: turns.isEmpty && examples.isEmpty ? _staticWords : const {},
        ),
      );
      wasCold = before || _cold(after: true);
      var reply = SpokenReply(
        text: result.text,
        fromQwen: result.fromQwen,
        summary: result.summary,
        raw: result.raw,
        issues: [for (final i in result.issues) '$i'],
        model: result.fromQwen ? _modelName() : null,
        usedRefs: result.fromQwen ? usedRefs(result.text, pack) : const [],
        examples: [for (final e in examples) e.reply],
        style: style,
      );
      // Z3: fact na galing sa lumang halimbawa (wala sa bagong pack) → script.
      if (reply.fromQwen) {
        final copied = copiedFromExample(reply.text, message, pack, examples);
        if (copied.isNotEmpty) {
          final time = result.summary.split('·').last.trim();
          reply = SpokenReply(
            text: fallback,
            fromQwen: false,
            summary: 'bagsak: copied_from_example · $time',
            raw: result.raw,
            issues: ['copied_from_example: ${copied.join(', ')}'],
            examples: reply.examples,
            style: style,
          );
        }
      }
      lastResult = reply.summary;
      return reply;
    } catch (e) {
      // ReplyChecker.run ay hindi nagta-throw, pero kung sakali: script.
      debugPrint('ZoeSpeaker speak failed: $e');
      lastResult = 'error — script';
      return SpokenReply.script(fallback, 'error: $e');
    }
  }

  Future<List<BankExample>> _safeExamples(String message, ZoeLanguage language) async {
    try {
      return await _examples(message, language);
    } catch (e) {
      debugPrint('ZoeSpeaker examples failed: $e');
      return const [];
    }
  }

  Future<String?> _safeStyle() async {
    try {
      return await _style();
    } catch (e) {
      debugPrint('ZoeSpeaker style failed: $e');
      return null;
    }
  }

  // ─────────────────────────────── prompt ───────────────────────────────

  /// Ang ibibigay kay Qwen: system (pareho lagi, + style line) + mga
  /// halimbawa + ang pack at mensahe.
  ///
  ///   Walang [examples] → ang isang static na halimbawa (Z2).
  ///   May [examples]    → bawat isa: FACTS (noon) + USER → sagot na nagustuhan.
  ///                       Ang pagkakasunod ay galing sa ExampleBank
  ///                       (pinakakahawig sa huli).
  static List<BrainMessage> messagesFor(
    String message,
    ContextPack pack,
    ZoeLanguage language, {
    List<BankExample> examples = const [],
    String? style,
    List<TalkTurn> turns = const [],
    TalkTask? task,
  }) {
    var input = message.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (input.length > InferenceConfig.speakMaxInput) {
      input = input.substring(0, InferenceConfig.speakMaxInput);
    }
    final system = style == null || style.trim().isEmpty
        ? systemFor(language)
        : '${systemFor(language)}\n${style.trim()}';
    final shots = <BrainMessage>[];
    if (turns.isNotEmpty) {
      // chat-2: ang totoong usapan ang pinakamagandang halimbawa.
      for (final t in turns) {
        shots
          ..add(BrainMessage.user('FACTS:\n(none)\n\nUSER: ${t.you}'))
          ..add(BrainMessage.assistant(t.zoe));
      }
    } else if (examples.isEmpty) {
      final (exUser, exZoe) = _example(language);
      shots
        ..add(BrainMessage.user(exUser))
        ..add(BrainMessage.assistant(exZoe));
    } else {
      for (final e in examples) {
        shots
          ..add(BrainMessage.user(exampleTurn(e)))
          ..add(BrainMessage.assistant(e.reply));
      }
    }
    return [
      BrainMessage.system(system),
      ...shots,
      BrainMessage.user(task == null ? turn(input, pack) : '${turn(input, pack)}\nTASK: ${task.prompt}'),
    ];
  }

  /// chat-2: mga salita ng static na halimbawa ([_example]) — hindi dapat
  /// lumabas sa sagot kung wala sa usapan.
  static const _staticWords = {'uniform', 'labhan', 'labada', 'paglalaba', 'maglaba', 'washing', 'laundry'};

  static String exampleTurn(BankExample e) {
    final facts = e.facts.trim();
    var user = e.userText.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (user.length > InferenceConfig.speakMaxInput) {
      user = user.substring(0, InferenceConfig.speakMaxInput);
    }
    return 'FACTS:\n${facts.isEmpty ? '(none)' : facts}\n\nUSER: $user';
  }

  /// Huling user turn: "FACTS:\n[mood] …\n\nUSER: …".
  static String turn(String message, ContextPack pack) {
    final facts = pack.toPrompt();
    return 'FACTS:\n${facts.isEmpty ? '(none)' : facts}\n\nUSER: $message';
  }

  /// System prompt (English — mas naiintindihan ni Qwen). Pareho lagi bawat wika.
  /// Dec 5: pinaikli (≈ 250 → ≈ 115 token) — binabasa ni Qwen ang buong prompt
  /// bawat mensahe (walang cache, ≈ 19 tok/s sa CPU), kaya bawat token ≈ 50 ms.
  /// Isang maikling pangungusap na lang ang sagot (≈ 15 salita).
  static String systemFor(ZoeLanguage language) =>
      'You are Zoe, a caring friend in a reminder app. '
      'Reply to USER in ONE short sentence (max 15 words), like a kind text.\n'
      '- Use only FACTS. Never invent names, times, dates, numbers or events. Skip facts marked (unsure).\n'
      '- If a fact fits, mention it naturally.\n'
      '- No hotlines, medicine, money or legal advice. No lists or labels. You are not human.\n'
      '- ${_languageRule(language)}\n'
      'FACTS: [u] user, [m] told you before, [p] plan, '
      '[e] what you and the user talked about before, [s] reminder/task/note, [mood] feelings.';

  static String _languageRule(ZoeLanguage language) => switch (language) {
        ZoeLanguage.english => 'Reply in English.',
        ZoeLanguage.tagalog => 'Reply in Tagalog (Filipino), polite and warm.',
        ZoeLanguage.both => 'Reply in Taglish (Tagalog mixed with English), like the user.',
      };

  /// Isang maikling halimbawa (hindi totoong data — ibang paksa sa karaniwan
  /// para hindi makopya ang facts nito).
  static (String, String) _example(ZoeLanguage language) {
    const facts = 'FACTS:\n[mood] user: stressed 1 · zoe: gentle\n'
        '[s1] task · Labhan ang uniform · today\n\n';
    return switch (language) {
      ZoeLanguage.english => (
          '${facts}USER: so much to do today',
          "One thing at a time, okay? Washing your uniform today is a good first step 💜",
        ),
      ZoeLanguage.tagalog => (
          '${facts}USER: ang dami kong gagawin ngayon',
          'Isa-isa lang tayo, ha? Unahin mo muna ang paglalaba ng uniform mo ngayon 💜',
        ),
      ZoeLanguage.both => (
          '${facts}USER: ang dami kong gagawin today',
          'Isa-isa lang tayo, okay? Unahin mo muna yung labada ng uniform mo today 💜',
        ),
    };
  }


  // ─────────────────────────────── H3c: remix ───────────────────────────────

  /// ZoeHope remix: ang [fallback] (script line ng [hope] step) sa sariling
  /// salita ni Qwen, para sa [message] ng user. [pack] = [ContextPack.forHope].
  /// Hindi Plus / pumalya / bagsak → [fallback] (fromQwen = false).
  /// Hindi nagta-throw.
  Future<SpokenReply> remix(
    String message, {
    required ContextPack pack,
    required HopeCheck hope,
    required String fallback,
    ZoeLanguage language = ZoeLanguage.both,
    Duration? timeout,
    Duration grace = Duration.zero,
  }) async {
    wasCold = false;
    if (!await canSpeak()) {
      lastRemix = 'hindi Plus — script';
      return SpokenReply.script(fallback, 'hindi Plus');
    }
    try {
      final before = _cold(after: false);
      final messages = remixMessagesFor(message, pack, language, hope.step);
      final result = await ReplyChecker.run(
        message: message,
        pack: pack,
        fallback: fallback,
        ask: () => _generateMax(messages, maxTokens: remixMaxTokens, voice: true),
        language: language,
        now: _clock(),
        timeout: timeout ?? _timeout,
        stop: _stop,
        hope: hope,
        grace: grace,
        cutShort: () => _cutShort(remixMaxTokens),
      );
      wasCold = before || _cold(after: true);
      final reply = SpokenReply(
        text: result.text,
        fromQwen: result.fromQwen,
        summary: result.summary,
        raw: result.raw,
        issues: [for (final i in result.issues) '$i'],
        model: result.fromQwen ? _modelName() : null,
        usedRefs: result.fromQwen ? usedRefs(result.text, pack) : const [],
      );
      lastRemix = '${hope.step}: ${reply.summary}';
      return reply;
    } catch (e) {
      debugPrint('ZoeSpeaker remix failed: $e');
      lastRemix = 'error — script';
      return SpokenReply.script(fallback, 'error: $e');
    }
  }

  /// Ang ibibigay kay Qwen para sa remix: system (pareho ng Z2) + isang
  /// static na halimbawa ng remix + FACTS (u, m, [hope]) + USER + TASK.
  static List<BrainMessage> remixMessagesFor(
    String message,
    ContextPack pack,
    ZoeLanguage language,
    String step,
  ) {
    var input = message.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (input.length > InferenceConfig.speakMaxInput) {
      input = input.substring(0, InferenceConfig.speakMaxInput);
    }
    final (exUser, exZoe) = _remixExample(language);
    return [
      BrainMessage.system(systemFor(language)),
      BrainMessage.user(exUser),
      BrainMessage.assistant(exZoe),
      BrainMessage.user(remixTurn(input, pack, step)),
    ];
  }

  /// "FACTS:\n[u] …\n[hope] …\n\nUSER: …\nTASK: …".
  static String remixTurn(String message, ContextPack pack, String step) {
    final facts = pack.toPrompt();
    return 'FACTS:\n${facts.isEmpty ? '(none)' : facts}\n\nUSER: $message\nTASK: ${remixTask(step)}';
  }

  /// Ang utos ng remix, ayon sa step.
  static String remixTask(String step) {
    const base = 'Say the [hope] line in your own words, for what USER just said. '
        'Same meaning, 1-2 short sentences (max 25 words), same language. No new advice or facts.';
    final extra = switch (step) {
      'listen' => ' Only listen and comfort. No advice, no tips.',
      // chat-2: unang sagot sa damdamin; may kasunod nang tanong ni Zoe.
      'ack' => ' Only comfort. No advice, no tips, no question.',
      'close' => ' Close warmly. Do not ask a new question.',
      'lighten' => ' Keep it light and kind.',
      'advice' => ' Keep the same one small tip, nothing more.',
      _ => '',
    };
    return '$base$extra';
  }

  /// Isang halimbawa ng remix (listen). Walang facts maliban sa [hope] —
  /// ang "deadline" ay galing sa USER mismo.
  static (String, String) _remixExample(ZoeLanguage language) {
    final task = remixTask('listen');
    return switch (language) {
      ZoeLanguage.english => (
          'FACTS:\n[hope] topic: overwhelmed · step: listen · user: stressed · zoe: gentle · '
              'line: "That sounds like a lot to carry all at once. I\'m here."\n\n'
              'USER: i have so many deadlines\nTASK: $task',
          "So many deadlines at once, that's really heavy. I'm right here with you 💜",
        ),
      ZoeLanguage.tagalog => (
          'FACTS:\n[hope] topic: overwhelmed · step: listen · user: stressed · zoe: gentle · '
              'line: "Ang bigat niyan dalhin nang mag-isa. Nandito lang ako."\n\n'
              'USER: ang dami kong deadline\nTASK: $task',
          'Sabay-sabay pa ang mga deadline mo, ang bigat nga niyan. Nandito lang ako 💜',
        ),
      ZoeLanguage.both => (
          'FACTS:\n[hope] topic: overwhelmed · step: listen · user: stressed · zoe: gentle · '
              'line: "Ang bigat niyan, lalo na kung sabay-sabay. Nandito lang ako."\n\n'
              'USER: ang dami kong deadlines\nTASK: $task',
          'Sabay-sabay yung deadlines mo, ang bigat talaga. Nandito lang ako 💜',
        ),
    };
  }

  // ───────────────────────── Polish 2: paliwanag ng Knowledge ─────────────────────────

  /// Huling resulta ng [explain].
  static String lastExplain = '–';

  /// Mas malinaw na paliwanag ng [facts] (galing sa zoe_knowledge.db) para sa
  /// [question], sa boses ni Zoe (LoRA — v1 ngayon, v2 kapag napalitan ang
  /// adapter; walang babaguhin dito). [KnowledgeChecker] ang Sandbox.
  /// Hindi Plus / timeout / bagsak → null (ang text ng db ang ipapakita).
  /// Hindi nagta-throw.
  Future<String?> explain(
    String question, {
    required String facts,
    required ZoeLanguage language,
    Duration? timeout,
  }) async {
    wasCold = false;
    if (!await canSpeak()) {
      lastExplain = 'hindi Plus';
      return null;
    }
    if (HarmGuard.unsafeFact(question)) return null;
    final watch = Stopwatch()..start();
    final buf = StringBuffer();
    try {
      final stream = _generateMax(
        explainMessagesFor(question, facts, language),
        maxTokens: InferenceConfig.knowledgeMaxTokens,
        voice: true,
      );
      await stream.forEach(buf.write).timeout(timeout ?? InferenceConfig.knowledgeTimeout);
    } on TimeoutException {
      _stop();
      lastExplain = 'timeout · ${watch.elapsed.inSeconds}s';
      return null;
    } catch (e) {
      debugPrint('ZoeSpeaker explain failed: $e');
      lastExplain = 'error';
      return null;
    }
    final text = buf.toString().trim();
    final issues = KnowledgeChecker.check(text, facts: facts, question: question, language: language);
    lastExplain = issues.isEmpty ? 'pasa · ${watch.elapsed.inSeconds}s' : 'bagsak: ${issues.join(', ')}';
    return issues.isEmpty ? text : null;
  }

  /// Ang prompt ng [explain]. Ito rin ang format na gagamitin sa LoRA v2
  /// ("knowledge" na bahagi ng dataset) — kapag binago ito, baguhin din doon.
  static List<BrainMessage> explainMessagesFor(String question, String facts, ZoeLanguage language) => [
        BrainMessage.system('You are Zoe, a warm and clear teacher. Explain FACTS to answer QUESTION in 2-4 short, simple sentences.\n'
            '- Use only FACTS. Keep every name, number and date exactly. Add nothing new.\n'
            '- No sources, links, lists or titles.\n'
            '- ${_languageRule(language)}'),
        BrainMessage.user('FACTS:\n$facts\n\nQUESTION: ${question.trim()}'),
      ];

  // ─────────────────────────────── H3c: steps ───────────────────────────────

  /// 3 maliit na hakbang para sa [item] ("report"), mula kay Qwen (Plus).
  /// Hindi Plus / pumalya / bagsak → [SpokenSteps.steps] = null (template na
  /// lang sa card). [timeout] default: [ReplyChecker.stepsTimeout].
  /// Hindi nagta-throw.
  Future<SpokenSteps> steps(
    String item, {
    ZoeLanguage language = ZoeLanguage.both,
    Duration? timeout,
  }) async {
    wasCold = false;
    if (!await canSpeak()) {
      lastSteps = 'hindi Plus — template';
      return const SpokenSteps(null, 'hindi Plus');
    }
    try {
      final messages = stepsMessagesFor(item, language);
      final result = await ReplyChecker.runSteps(
        item: item,
        ask: () => _generateMax(messages, maxTokens: stepsMaxTokens, voice: false),
        language: language,
        now: _clock(),
        timeout: timeout ?? ReplyChecker.stepsTimeout,
        stop: _stop,
      );
      lastSteps = result.summary;
      return SpokenSteps(
        result.steps,
        result.summary,
        raw: result.raw,
        issues: [for (final i in result.issues) '$i'],
      );
    } catch (e) {
      debugPrint('ZoeSpeaker steps failed: $e');
      lastSteps = 'error — template';
      return SpokenSteps(null, 'error: $e');
    }
  }

 
  static List<BrainMessage> stepsMessagesFor(String item, ZoeLanguage language) {
    var task = item.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (task.length > 80) task = task.substring(0, 80);
    final (exUser, exZoe) = _stepsExample(language);
    return [
      BrainMessage.system(stepsSystemFor(language)),
      BrainMessage.user(exUser),
      BrainMessage.assistant(exZoe),
      BrainMessage.user('TASK: $task'),
    ];
  }

  static String stepsSystemFor(ZoeLanguage language) =>
      'You break a task into exactly 3 small, easy first steps.\n'
      '- Reply with 3 lines only, one step per line. No numbers, bullets or titles.\n'
      '- Each step is under 40 characters and starts with a verb.\n'
      '- No times, dates, numbers, names or people. No money, health or legal advice.\n'
      '- ${_stepsLanguageRule(language)}';

  static String _stepsLanguageRule(ZoeLanguage language) => switch (language) {
        ZoeLanguage.english => 'Write in English.',
        ZoeLanguage.tagalog => 'Write in Tagalog (Filipino).',
        ZoeLanguage.both => 'Write in Taglish (Tagalog mixed with English), like the task.',
      };

  static (String, String) _stepsExample(ZoeLanguage language) => switch (language) {
        ZoeLanguage.english => (
            'TASK: clean my room',
            'Pick up the clothes on the floor\nPut things back in place\nWipe the table',
          ),
        ZoeLanguage.tagalog => (
            'TASK: linisin ang kwarto',
            'Pulutin ang damit sa sahig\nIbalik ang gamit sa lalagyan\nPunasan ang mesa',
          ),
        ZoeLanguage.both => (
            'TASK: linisin yung room ko',
            'Pulutin yung damit sa floor\nIbalik ang gamit sa lalagyan\nPunasan ang table',
          ),
      };

  // ─────────────────────────────── use_count ───────────────────────────────

  static const _common = {
    'ako', 'akin', 'ikaw', 'mo', 'ko', 'ang', 'mga', 'yung', 'para', 'kasi', 'naman',
    'talaga', 'lang', 'muna', 'pero', 'sana', 'kaya', 'ngayon', 'bukas', 'today',
    'tomorrow', 'that', 'this', 'with', 'your', 'have', 'just', 'really', 'okay',
  };

  /// Mga memory (m1 / m2) na talagang nabanggit sa [reply] (parehong salita,
  /// ≥ 4 letra). Ito lang ang +1 use_count (R7: hindi ang pagpasok sa pack).
  /// Hal. ['memory#4'].
  static List<String> usedRefs(String reply, ContextPack pack) {
    final said = {
      for (final w in QueryTerms.tokens(reply))
        if (w.length >= 4 && !_common.contains(w)) w,
    };
    if (said.isEmpty) return const [];
    return [
      for (final f in pack.facts)
        if (f.kind == PackFactKind.memory &&
            f.ref != null &&
            QueryTerms.tokens(f.text).any(said.contains))
          f.ref!,
    ];
  }

  // ─────────────────────────────── Z3: kinopya? ───────────────────────────────

  /// Mga salita ng label ng pack at karaniwang salita — hindi fact.
  static const _packWords = {
    'reminder', 'task', 'note', 'plan', 'today', 'tomorrow', 'yesterday', 'name',
    'style', 'stress', 'user', 'mood', 'unsure', 'none', 'listen', 'advice',
    'lighten', 'diretso', 'gentle', 'happy', 'content', 'sleepy', 'proud',
    'focused', 'sorry', 'tired', 'stressed', 'anxious', 'lonely', 'angry', 'excited',
    'grateful', 'bored', 'calm', 'okay', 'ayoko', 'gusto', 'kailangan', 'sobra',
    'mamaya', 'later', 'week', 'monday', 'tuesday', 'wednesday', 'thursday',
    'friday', 'saturday', 'sunday',
    // Z4b: mga label ng [e1].
    'chat', 'felt', 'talked', 'about', 'coming', 'worried', 'upset',
  };

  /// Z3: mga salita (≥ 4 letra) sa [reply] na nasa FACTS ng isang halimbawa
  /// pero WALA sa bagong [pack] o sa [message]. Hal. halimbawang may
  /// "[s1] task · Labhan ang uniform" → sagot ngayon na "labhan mo ang uniform"
  /// kahit walang ganoong task ngayon → ['labhan', 'uniform'].
  /// Ang mga salita sa SAGOT ng halimbawa (estilo) ay hindi binibilang.
  static List<String> copiedFromExample(
    String reply,
    String message,
    ContextPack pack,
    List<BankExample> examples,
  ) {
    if (examples.isEmpty) return const [];
    final allowed = {
      ...QueryTerms.tokens(pack.toPrompt()),
      ...QueryTerms.tokens(message),
    };
    final fromExamples = <String>{
      for (final e in examples)
        for (final w in QueryTerms.tokens(e.facts))
          if (w.length >= 4 && !_packWords.contains(w) && !_common.contains(w)) w,
    };
    final out = <String>[];
    for (final w in QueryTerms.tokens(reply)) {
      if (fromExamples.contains(w) && !allowed.contains(w) && !out.contains(w)) out.add(w);
    }
    return out;
  }

  // ─────────────────────────────── defaults ───────────────────────────────

  /// Z4d: bakit hindi makapagsalita si Qwen (para sa Developer):
  ///   "ok — Plus ready" · "active: lite (hindi Plus)" · "Plus: downloading"
  ///   · "Plus: ready pero wala ang file: /…/qwen.gguf". Hindi nagta-throw.
  static Future<String> plusDiagnosis() async {
    try {
      final settings = SettingsRepository();
      final tier = await settings.getActiveTier();
      if (tier != ModelTier.plus) return 'active: ${tier.name} (hindi Plus)';
      final info = await settings.getModelInfo(ModelTier.plus);
      if (!info.isReady) return 'Plus: ${info.status?.name ?? 'wala pang download'}';
      final path = info.filePath;
      if (path == null) return 'Plus: ready pero walang file path';
      if (!await File(path).exists()) return 'Plus: ready pero wala ang file: $path';
      return 'ok — Plus ready';
    } catch (e) {
      return 'pumalya: $e';
    }
  }

  /// Zoe Plus ang pinili, ready, at nasa phone ang file.
  static Future<bool> _plusReady() async {
    final settings = SettingsRepository();
    if (await settings.getActiveTier() != ModelTier.plus) return false;
    final info = await settings.getModelInfo(ModelTier.plus);
    final path = info.filePath;
    return info.isReady && path != null && await File(path).exists();
  }

  static bool _notCold({required bool after}) => false;
  static bool _notCut(int _) => false;

  /// Bago sumagot: wala pa ba sa RAM ang model, o inihahanda pa? Pagkatapos:
  /// ngayon lang ba ginawa (o naputol ang paggawa ng) simula ng prompt?
  static bool _qwenCold({required bool after}) {
    final e = QwenEngine.instance;
    if (!after) return !e.isLoaded || e.isPreparing;
    return e.lastPrefix.startsWith('ginawa') || e.lastPrefix.startsWith('naputol');
  }

  /// Naubos ang max tokens → malamang putol ang huling pangungusap.
  static bool _qwenCut(int maxTokens) => (QwenEngine.instance.lastUsage?.completionTokens ?? 0) >= maxTokens;

  static Future<List<BankExample>> _noExamples(String _, ZoeLanguage __) async => const [];
  static Future<String?> _noStyle() async => null;
  static Future<void> _noWarm() async {}

  /// Z3: mga halimbawa mula sa example bank.
  static Future<List<BankExample>> _bankExamples(String message, ZoeLanguage language) =>
      ExampleBank.instance.pick(message, language: language);

  /// Totoong Qwen. Kapag may tumatakbo pang generation (lumang sagot na
  /// nag-timeout, buod ng Z4c, warm-up ng IntentClassifier) → Stop + hintay
  /// (≤ 3 s) — mas mahalaga ang sagot sa user. Kasama ito sa timeout.
  /// Z5d: `voice: true` → boses ni Zoe (LoRA, scale 0.5) kapag Zoe Plus.
  static Stream<String> _qwen(List<BrainMessage> messages) async* {
    final engine = QwenEngine.instance;
    await engine.makeWay();
    yield* engine.generate(messages,
        maxTokens: InferenceConfig.speakMaxTokens, voice: true, stable: stableOf(messages));
  }

  /// chat-0: ilang mensahe sa simula ang laging pareho? System + static na
  /// halimbawa (Z2 / remix) → 3; system lang (iba-iba ang halimbawa ng Z3) → 1.
  static int stableOf(List<BrainMessage> messages) {
    if (messages.length < 2 || messages.first.role != BrainRole.system) return 0;
    if (messages.length >= 4) {
      for (final lang in ZoeLanguage.values) {
        for (final (user, zoe) in [_example(lang), _remixExample(lang)]) {
          if (messages[1].text == user && messages[2].text == zoe) return 3;
        }
      }
    }
    return 1;
  }

  /// chat-0: ang system prompt sa huling wika ng user, sa boses ni Zoe.
  static Future<void> _prepareQwen() async {
    final language = await SettingsRepository().getLanguage();
    final style = await ExampleBank.instance.styleLine();
    final message = messagesFor('A', ContextPack.empty, language, style: style).first;
    await QwenEngine.instance.prepare([message], voice: true);
    // chat-2: pati ang simula ng remix (damdamin), para mabilis na rin ang una.
    // Isang beses lang binabasa; naka-save sa file kahit isara ang app.
    final remix = remixMessagesFor('A', ContextPack.empty, language, 'listen');
    await QwenEngine.instance.prepare(remix.sublist(0, stableOf(remix)), voice: true);
    // Huli: ang hula ng intent (bihira na itong kailangan).
    await IntentClassifier().warmUp();
    // Ibalik ang boses (LoRA) para hindi kasama ang pag-load nito sa unang sagot.
    await QwenEngine.instance.prepare([message], voice: true);
  }

  /// H3c: pekeng Qwen (test) na walang maxTokens / voice.
  static QwenAsk _fixed(Stream<String> Function(List<BrainMessage> messages) g) =>
      (messages, {required int maxTokens, required bool voice}) => g(messages);

  /// H3c: totoong Qwen na may sariling maxTokens / voice (remix / steps).
  static Stream<String> _qwenMax(
    List<BrainMessage> messages, {
    required int maxTokens,
    required bool voice,
  }) async* {
    final engine = QwenEngine.instance;
    await engine.makeWay();
    yield* engine.generate(messages,
        maxTokens: maxTokens, voice: voice, stable: stableOf(messages));
  }
}

/// chat-2: dagdag na utos kay Qwen kapag tungkol sa huling sagot ang mensahe.
enum TalkTask {
  /// "what do you mean?", "di ko gets"
  explain('USER did not understand your last message. Say what you meant again in simpler words. Add nothing new.'),

  /// "not that", "mali ang sagot mo"
  wrong('USER says your last answer missed the point. Say sorry in a few words, then ask what they meant.');

  const TalkTask(this.prompt);
  final String prompt;
}

/// H3c: Qwen na may maxTokens at boses (LoRA) — para sa remix / steps.
typedef QwenAsk = Stream<String> Function(
  List<BrainMessage> messages, {
  required int maxTokens,
  required bool voice,
});

/// H3c: resulta ng [ZoeSpeaker.steps].
class SpokenSteps {
  const SpokenSteps(this.steps, this.summary, {this.raw = '', this.issues = const []});

  /// Ang 3 hakbang ni Qwen (pumasa sa Sandbox). null = template na lang.
  final List<String>? steps;

  /// "pasa · 4.2s", "bagsak: steps_long · 3.0s", "hindi Plus"…
  final String summary;
  final String raw;
  final List<String> issues;

  bool get fromQwen => steps != null;

  @override
  String toString() => '$summary → ${steps?.join(' | ') ?? 'template'}';
}

/// Resulta ng [ZoeSpeaker.speak].
class SpokenReply {
  const SpokenReply({
    required this.text,
    required this.fromQwen,
    required this.summary,
    this.raw = '',
    this.issues = const [],
    this.model,
    this.usedRefs = const [],
    this.examples = const [],
    this.style,
  });

  factory SpokenReply.script(String fallback, String why) =>
      SpokenReply(text: fallback, fromQwen: false, summary: why);

  /// Ang ipapakita: sagot ni Qwen (nalinis) o ang script line.
  final String text;

  /// true = galing kay Qwen at pumasa sa Sandbox.
  final bool fromQwen;

  /// "pasa · 3.1s", "timeout · 8.0s", "hindi Plus"…
  final String summary;

  /// Hilaw na sagot ni Qwen (para sa Developer).
  final String raw;

  /// Bakit bagsak (para sa Developer).
  final List<String> issues;

  /// Pangalan ng model (para sa report). null kapag script.
  final String? model;

  /// Mga memory na nabanggit (hal. 'memory#4') → +1 use_count.
  final List<String> usedRefs;

  /// Z3: mga sagot ng halimbawang ginamit sa prompt (Developer). Walang laman
  /// = static na halimbawa.
  final List<String> examples;

  /// Z3: style line na ginamit (Developer). null = wala.
  final String? style;

  @override
  String toString() => '$summary → $text';
}