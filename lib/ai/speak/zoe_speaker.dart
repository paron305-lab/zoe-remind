import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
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
/// Sa test: ipasa ang [canSpeak], [generate], [stop] (pekeng Qwen) — walang
/// model, walang database → `flutter test test/ai/zoe_speaker_test.dart`.
class ZoeSpeaker {
  ZoeSpeaker({
    Future<bool> Function()? canSpeak,
    Stream<String> Function(List<BrainMessage> messages)? generate,
    void Function()? stop,
    String? Function()? modelName,
    Duration? timeout,
    DateTime Function()? clock,
    Future<void> Function()? load,
  })  : _canSpeak = canSpeak ?? _plusReady,
        _generate = generate ?? _qwen,
        _stop = stop ?? QwenEngine.instance.stop,
        _modelName = modelName ?? (() => QwenEngine.instance.loadedModelName),
        _timeout = timeout ?? InferenceConfig.speakTimeout,
        _clock = clock ?? DateTime.now,
        _load = load ?? QwenEngine.instance.load;

  /// Ang ginagamit ng app.
  static final instance = ZoeSpeaker();

  /// Hindi kailanman nagsasalita (script lang). Para sa mga test na may
  /// pekeng Retriever (ChatPreviewBrain) — walang database, walang model.
  static final off = ZoeSpeaker(
    canSpeak: () async => false,
    stop: () {},
    modelName: () => null,
    load: () async {},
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

  /// Ihanda si Qwen (load lang, walang sagot) para hindi kainin ng pag-load
  /// ang [InferenceConfig.speakTimeout] sa unang mensahe. Plus lang.
  /// Tinatawag pagbukas ng chat. Ligtas tawagin nang paulit-ulit; hindi nagta-throw.
  Future<void> warmUp() async {
    try {
      if (await canSpeak()) await _load();
    } catch (e) {
      debugPrint('ZoeSpeaker warm-up failed: $e');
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
  Future<SpokenReply> speak(
    String message, {
    required ContextPack pack,
    required String fallback,
    ZoeLanguage language = ZoeLanguage.both,
  }) async {
    if (!await canSpeak()) {
      lastResult = 'hindi Plus — script';
      return SpokenReply.script(fallback, 'hindi Plus');
    }
    try {
      final messages = messagesFor(message, pack, language);
      final result = await ReplyChecker.run(
        message: message,
        pack: pack,
        fallback: fallback,
        ask: () => _generate(messages),
        language: language,
        now: _clock(),
        timeout: _timeout,
        stop: _stop,
      );
      lastResult = result.summary;
      return SpokenReply(
        text: result.text,
        fromQwen: result.fromQwen,
        summary: result.summary,
        raw: result.raw,
        issues: [for (final i in result.issues) '$i'],
        model: result.fromQwen ? _modelName() : null,
        usedRefs: result.fromQwen ? usedRefs(result.text, pack) : const [],
      );
    } catch (e) {
      // ReplyChecker.run ay hindi nagta-throw, pero kung sakali: script.
      debugPrint('ZoeSpeaker speak failed: $e');
      lastResult = 'error — script';
      return SpokenReply.script(fallback, 'error: $e');
    }
  }

  // ─────────────────────────────── prompt ───────────────────────────────

  /// Ang ibibigay kay Qwen: system (pareho lagi) + isang halimbawa + ang
  /// pack at mensahe.
  static List<BrainMessage> messagesFor(String message, ContextPack pack, ZoeLanguage language) {
    var input = message.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (input.length > InferenceConfig.speakMaxInput) {
      input = input.substring(0, InferenceConfig.speakMaxInput);
    }
    final (exUser, exZoe) = _example(language);
    return [
      BrainMessage.system(systemFor(language)),
      BrainMessage.user(exUser),
      BrainMessage.assistant(exZoe),
      BrainMessage.user(turn(input, pack)),
    ];
  }

  /// Huling user turn: "FACTS:\n[mood] …\n\nUSER: …".
  static String turn(String message, ContextPack pack) {
    final facts = pack.toPrompt();
    return 'FACTS:\n${facts.isEmpty ? '(none)' : facts}\n\nUSER: $message';
  }

  /// System prompt (English — mas naiintindihan ni Qwen). Pareho lagi bawat wika.
  static String systemFor(ZoeLanguage language) =>
      'You are Zoe, a warm and caring friend inside a reminder app. '
      'Reply to USER in 1 or 2 short sentences, like a kind friend texting.\n'
      'Rules:\n'
      '- Use ONLY the FACTS. Never invent names, people, times, dates, numbers or events.\n'
      '- If a fact fits (a reminder, task, plan or something the user told you), mention it naturally.\n'
      '- If a fact ends with (unsure), do not mention it.\n'
      '- Never give phone numbers, hotlines, medicine, money or legal advice.\n'
      '- No lists, no labels like [s1], no "As an AI". You are not human.\n'
      '- ${_languageRule(language)}\n'
      'FACTS: [u] the user (name = what to call them), [m] what the user told you before, '
      '[p] the user\'s plan, [s] the user\'s saved reminder, task or note, '
      '[mood] how the user feels and your mood.';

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

  // ─────────────────────────────── defaults ───────────────────────────────

  /// Zoe Plus ang pinili, ready, at nasa phone ang file.
  static Future<bool> _plusReady() async {
    final settings = SettingsRepository();
    if (await settings.getActiveTier() != ModelTier.plus) return false;
    final info = await settings.getModelInfo(ModelTier.plus);
    final path = info.filePath;
    return info.isReady && path != null && await File(path).exists();
  }

  /// Totoong Qwen. Kapag may tumatakbo pang generation (hal. warm-up ng
  /// IntentClassifier), maghintay nang kaunti — kasama ito sa timeout.
  static Stream<String> _qwen(List<BrainMessage> messages) async* {
    final engine = QwenEngine.instance;
    final until = DateTime.now().add(const Duration(seconds: 3));
    while (engine.isGenerating && DateTime.now().isBefore(until)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    yield* engine.generate(messages, maxTokens: InferenceConfig.speakMaxTokens);
  }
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

  @override
  String toString() => '$summary → $text';
}