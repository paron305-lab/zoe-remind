import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/speaker_chat_test.dart
///
/// Z2 sa Zoe Chat (pekeng Qwen, walang database):
///   Plus + nararamdaman → sariling sagot ni Zoe (may AiReply → "⋯" I-report)
///   Plus + bagsak / timeout → ang script line (walang AiReply)
///   Lite → script line, hindi tinatawag si Qwen
///   crisis / card / math → hindi tinatawag si Qwen
///   hindi alam ng code → Qwen; Lite → "Hindi ko naintindihan" + footnote

class _NoQwenLabel extends IntentClassifier {
  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async => null;
}

class _NoSearch extends SearchRepository {
  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async =>
      const [];
}

void main() {
  final now = DateTime(2026, 11, 28, 16, 0);
  late List<String> askedMessages;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  final meeting = RetrievalHit(
    doc: RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 9,
      title: 'Meeting kay boss',
      text: '',
      date: '2026-11-29',
      time: '09:00',
      updatedAt: now,
    ),
    score: 1,
    matched: 1,
    matchedInTitle: 0,
  );

  /// [qwen] = ang isasagot ng pekeng Qwen. [plus] = false → Lite.
  ChatPreviewBrain brain(String qwen, {bool plus = true, Duration? delay}) {
    askedMessages = [];
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      classifier: _NoQwenLabel(),
      mood: () => MoodState.content,
      onMoodEvent: (_) {},
      onTone: (_) {},
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => CompanionProfile.empty,
      helpAsked: () async => true, // walang "ano'ng nakakatulong?" na tanong
      markHelpAsked: () async {},
      memories: () async => const [],
      speaker: ZoeSpeaker(
        canSpeak: () async => plus,
        generate: (messages) async* {
          askedMessages.add(messages.last.text);
          if (delay != null) await Future<void>.delayed(delay);
          yield qwen;
        },
        stop: () {},
        modelName: () => 'Qwen3.5-2B-test',
        timeout: const Duration(milliseconds: 200),
        clock: () => now,
      ),
      pack: (m) async => ContextPack.build(m, now: now, hits: [meeting]),
    );
  }

  Set<String> scripts(ZoeLanguage lang, ZoeSituation s) => {
        for (final mood in MoodState.values) ...ZoeLines.optionsFor(lang, s, mood),
      };

  List<TextEntry> zoeTexts(List<ChatEntry> reply) =>
      reply.whereType<TextEntry>().where((t) => t.fromZoe).toList();

  group('Plus — nararamdaman', () {
    test('"pagod na ako, may meeting pa bukas" → sariling sagot, binabanggit ang totoong meeting', () async {
      const qwen = 'Pahinga ka muna ha, may meeting ka pa bukas ng 9 💜';
      final reply = await brain(qwen).reply('pagod na ako, may meeting pa bukas', ZoeLanguage.both);
      final first = zoeTexts(reply).first;
      expect(first.text, qwen);
      expect(first.ai, isNotNull);
      expect(first.ai!.userMessage, 'pagod na ako, may meeting pa bukas');
      expect(first.ai!.model, 'Qwen3.5-2B-test');
      expect(first.ai!.lang, 'taglish');
      expect(scripts(ZoeLanguage.both, ZoeSituation.feelingTired), contains(first.ai!.fallback));
      // Nakita ni Qwen ang totoong reminder sa pack.
      expect(askedMessages.single, contains('Meeting kay boss · tomorrow 09:00'));
    });

    test('imbentong oras → script line (walang AiReply)', () async {
      final reply = await brain('Meeting mo bukas ng 10:00 kasama si Ana, kaya mo yan!')
          .reply('pagod na ako', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).first;
      expect(first.ai, isNull);
      expect(scripts(ZoeLanguage.tagalog, ZoeSituation.feelingTired), contains(first.text));
    });

    test('timeout → script line', () async {
      final reply = await brain('Pahinga ka muna 💜', delay: const Duration(seconds: 2))
          .reply('pagod na ako', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).first;
      expect(first.ai, isNull);
      expect(scripts(ZoeLanguage.tagalog, ZoeSituation.feelingTired), contains(first.text));
    });

    test('English na setting → "en" sa report', () async {
      final reply = await brain('Rest up, you did your best 💜').reply('I feel tired', ZoeLanguage.english);
      final first = zoeTexts(reply).first;
      expect(first.ai?.lang, 'en', reason: first.text);
    });
  });

  group('Lite', () {
    test('nararamdaman → script line, hindi tinatawag si Qwen', () async {
      final reply = await brain('Pahinga ka muna 💜', plus: false).reply('pagod na ako', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).first;
      expect(first.ai, isNull);
      expect(scripts(ZoeLanguage.tagalog, ZoeSituation.feelingTired), contains(first.text));
      expect(askedMessages, isEmpty);
    });

    test('hindi alam ng code (tanong) → "Hindi ko naintindihan" + footnote', () async {
      final reply = await brain('Oo nga, ang ganda!', plus: false).reply('ano kaya kung ganun nga?', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).single;
      expect(first.ai, isNull);
      expect(first.footnote, isNotNull);
      expect(askedMessages, isEmpty);
    });

    // chat-1: kuwento → "Kwento ka pa", hindi "Hindi ko naintindihan".
    test('kuwento na hindi tanong → chatAck, walang footnote', () async {
      final reply = await brain('Oo nga, ang ganda!', plus: false).reply('ang ganda ng panahon', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).single;
      expect(first.ai, isNull);
      expect(first.footnote, isNull);
      expect(scripts(ZoeLanguage.tagalog, ZoeSituation.chatAck), contains(first.text));
      expect(askedMessages, isEmpty);
    });
  });

  group('Plus — hindi alam ng code', () {
    test('"ang ganda ng panahon" → sariling sagot ni Zoe, walang footnote', () async {
      final reply = await brain('Oo nga, sana maganda rin ang araw mo 😊').reply('ang ganda ng panahon', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).single;
      expect(first.text, 'Oo nga, sana maganda rin ang araw mo 😊');
      expect(first.ai, isNotNull);
      expect(first.footnote, isNull);
    });

    test('bagsak → "Hindi ko naintindihan" + footnote pa rin', () async {
      final reply = await brain('Si Juan Dela Cruz ang presidente.').reply('sino ang presidente?', ZoeLanguage.tagalog);
      final first = zoeTexts(reply).single;
      expect(first.ai, isNull);
      expect(first.footnote, isNotNull);
    });
  });

  group('hindi dumadaan kay Qwen', () {
    test('crisis → CrisisGuard script, hindi tinatawag si Qwen', () async {
      final reply = await brain('Kaya mo yan!').reply('gusto ko nang mamatay', ZoeLanguage.tagalog);
      expect(zoeTexts(reply).single.ai, isNull);
      expect(askedMessages, isEmpty);
    });

    test('malinaw na utos → card pa rin (code)', () async {
      final reply =
          await brain('Sige!').reply('remind me tomorrow at 7 PM to review my thesis', ZoeLanguage.english);
      expect(reply.whereType<ConfirmEntry>(), isNotEmpty);
      expect(askedMessages, isEmpty);
    });

    test('math → code', () async {
      final reply = await brain('100').reply('89+9', ZoeLanguage.english);
      expect(zoeTexts(reply).single.text, contains('98'));
      expect(askedMessages, isEmpty);
    });
  });

  test('BrainMessage: huling turn ay may FACTS at USER', () async {
    await brain('Pahinga ka muna ha 💜').reply('pagod na ako', ZoeLanguage.both);
    expect(askedMessages.single, startsWith('FACTS:\n'));
    expect(askedMessages.single, endsWith('USER: pagod na ako'));
    // (Type check lang na BrainMessage ang ipinapasa.)
    expect(const BrainMessage.user('x').role, BrainRole.user);
  });
}