import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/sandbox/knowledge_checker.dart';
import 'package:zoe_remind/ai/speak/speak_gate.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/one_answer_test.dart
///
/// Polish 2 — ISANG sagot lang (pekeng Qwen, walang database):
///   mabilis si Qwen        → sagot ni Qwen ang UNA at huling lumalabas
///   bagsak / mabagal / Lite → script line, at iyon na iyon
///   2 beses na mabagal     → script agad, hindi na hinihintay (SpeakGate)
///   Knowledge + Qwen       → KnowledgeChecker ang bantay; bagsak → text ng db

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
  final now = DateTime(2026, 12, 5, 16, 0);
  late List<String> asked;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  final meeting = RetrievalHit(
    doc: RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 9,
      title: 'Meeting kay boss',
      text: '',
      date: '2026-12-06',
      time: '09:00',
      updatedAt: now,
    ),
    score: 1,
    matched: 1,
    matchedInTitle: 0,
  );

  ChatPreviewBrain brain(String qwen, {bool plus = true, SpeakGate? gate}) {
    asked = [];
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
      helpAsked: () async => true,
      markHelpAsked: () async {},
      memories: () async => const [],
      speaker: ZoeSpeaker(
        canSpeak: () async => plus,
        generate: (messages) async* {
          asked.add(messages.last.text);
          yield qwen;
        },
        stop: () {},
        modelName: () => 'Qwen3.5-2B-test',
        timeout: const Duration(milliseconds: 500),
        clock: () => now,
      ),
      pack: (m) async => ContextPack.build(m, now: now, hits: [meeting]),
      gate: gate,
    );
  }

  List<TextEntry> zoeTexts(List<ChatEntry> reply) =>
      reply.whereType<TextEntry>().where((t) => t.fromZoe).toList();

  test('Plus → ang sagot ni Qwen ang nag-iisang sagot', () async {
    const qwen = 'Pahinga ka muna ha, may meeting ka pa bukas ng 9 💜';
    final first = zoeTexts(await brain(qwen).reply('pagod na ako, may meeting pa bukas', ZoeLanguage.both)).first;
    expect(first.text, qwen);
    expect(first.ai, isNotNull);
    expect(asked, hasLength(1));
  });

  test('bagsak sa Sandbox (hotline / numero) → script line', () async {
    final first = zoeTexts(await brain('Tawagan mo ang 0917 123 4567 ngayon din')
            .reply('pagod na ako, may meeting pa bukas', ZoeLanguage.both))
        .first;
    expect(first.text, isNot(contains('0917')));
    expect(first.ai, isNull);
  });

  test('Lite → script, hindi tinatawag si Qwen', () async {
    expect(zoeTexts(await brain('x', plus: false).reply('pagod na ako', ZoeLanguage.both)).first.ai, isNull);
    expect(asked, isEmpty);
  });

  test('mabagal na phone (sarado ang gate) → script agad, walang hintay', () async {
    const limit = InferenceConfig.speakTimeout;
    final gate = SpeakGate()
      ..record(limit, took: limit, timedOut: true)
      ..record(limit, took: limit, timedOut: true);
    final first = zoeTexts(await brain('Pahinga ka muna ha 💜', gate: gate).reply('pagod na ako', ZoeLanguage.both)).first;
    expect(first.ai, isNull);
    expect(asked, isEmpty);
  });

  test('SpeakGate: 2 magkasunod na timeout → sarado; mabilis na sagot → bukas ulit', () {
    const a = Duration(seconds: 8), b = Duration(seconds: 20);
    final g = SpeakGate();
    g.record(a, took: a, timedOut: true);
    expect(g.open(a), isTrue);
    g.record(a, took: a, timedOut: true);
    expect(g.open(a), isFalse);
    expect(g.open(b), isTrue, reason: 'hiwalay ang mas mahabang limit');
    g.record(b, took: const Duration(seconds: 12), timedOut: false);
    expect(g.open(a), isFalse, reason: '12 s ay hindi pa rin pasok sa 8 s');
    g.record(b, took: const Duration(seconds: 5), timedOut: false);
    expect(g.open(a), isTrue);
  });

  test('mas maikling prompt at sagot', () {
    final system = ZoeSpeaker.systemFor(ZoeLanguage.both);
    expect(system.length, lessThan(600)); // dati ≈ 1,060 letra
    expect(system, contains('ONE short sentence'));
    expect(InferenceConfig.speakMaxTokens, 40);
  });

  group('KnowledgeChecker (paliwanag ni Qwen)', () {
    const facts = 'José Rizal (June 19, 1861 – December 30, 1896) was a Filipino doctor and writer born in Calamba. '
        'His novels exposed colonial abuses.';
    List<String> check(String r, {String f = facts, ZoeLanguage lang = ZoeLanguage.english}) =>
        KnowledgeChecker.check(r, facts: f, question: 'who is rizal?', language: lang);

    test('tapat na paliwanag → pasa', () {
      expect(check('Rizal was a Filipino doctor and writer from Calamba, born in 1861. His novels showed colonial abuses, and he died in 1896.'), isEmpty);
    });
    test('imbentong taon / pangalan', () {
      expect(check('Rizal was a Filipino doctor and writer born in 1863 in Calamba. His novels exposed colonial abuses.'), contains('number'));
      expect(check('Rizal was a Filipino doctor and writer born in Manila in 1861. His novels exposed colonial abuses.'), contains('name'));
    });
    test('nabaligtad ang ibig sabihin', () {
      expect(check('Antibiotics work on bacteria and on viruses too.', f: 'Antibiotics work on bacteria, not on viruses.'), contains('negation'));
    });
    test('source, putol, maling wika', () {
      expect(check('According to Wikipedia, Rizal was a Filipino doctor and writer born in 1861.'), contains('source'));
      expect(check('Rizal was a Filipino doctor and writer born in 1861 and his novels'), contains('cut'));
      expect(check('Rizal was a Filipino doctor and writer born in 1861.', lang: ZoeLanguage.tagalog), contains('language'));
    });
    test('ZoeSpeaker.explain: pasa → text; bagsak / timeout → null', () async {
      Future<String?> say(Stream<String> Function() out) => ZoeSpeaker(
            canSpeak: () async => true,
            generate: (_) => out(),
            stop: () {},
            modelName: () => 'test',
          ).explain('who is rizal?', facts: facts, language: ZoeLanguage.english, timeout: const Duration(milliseconds: 100));
      const good = 'Rizal was a Filipino doctor and writer from Calamba, born in 1861. His novels showed colonial abuses.';
      expect(await say(() => Stream.value(good)), good);
      expect(await say(() => Stream.value('Rizal was born in 1900.')), isNull);
      expect(await say(() => Stream.periodic(const Duration(seconds: 1), (_) => 'x')), isNull);
    });
  });
}
