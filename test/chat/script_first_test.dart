import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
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

/// Takbuhin:  flutter test test/chat/script_first_test.dart
///
/// Dec 5 — "script muna" (pekeng Qwen, walang database):
///   scriptFirst + Plus → script line agad + upgrade → sagot ni Qwen (may AiReply)
///   scriptFirst + bagsak sa Sandbox → upgrade = null (script line na lang)
///   scriptFirst + Lite → walang upgrade, hindi tinatawag si Qwen
///   scriptFirst = false (default) → gaya ng dati (hinihintay si Qwen)
///   mas maikling system prompt + 40 token na sagot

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

  ChatPreviewBrain brain(String qwen, {bool plus = true, bool scriptFirst = true}) {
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
      scriptFirst: scriptFirst,
    );
  }

  List<TextEntry> zoeTexts(List<ChatEntry> reply) =>
      reply.whereType<TextEntry>().where((t) => t.fromZoe).toList();

  test('Plus → script line agad, saka ang sagot ni Qwen sa upgrade', () async {
    const qwen = 'Pahinga ka muna ha, may meeting ka pa bukas ng 9 💜';
    final reply = await brain(qwen).reply('pagod na ako, may meeting pa bukas', ZoeLanguage.both);
    final first = zoeTexts(reply).first;
    expect(first.text, isNot(qwen)); // script line ang unang nakikita
    expect(first.ai, isNull);
    expect(first.upgrade, isNotNull);

    final ai = await first.upgrade!;
    expect(ai, isNotNull);
    expect(ai!.text, qwen);
    expect(ai.ai, isNotNull);
    expect(ai.ai!.fallback, first.text); // report → babalik sa parehong script line
    expect(asked, hasLength(1));
  });

  test('bagsak sa Sandbox (hotline / numero) → upgrade = null', () async {
    final reply = await brain('Tawagan mo ang 0917 123 4567 ngayon din')
        .reply('pagod na ako, may meeting pa bukas', ZoeLanguage.both);
    final first = zoeTexts(reply).first;
    expect(first.upgrade, isNotNull);
    expect(await first.upgrade!, isNull);
  });

  test('Lite → walang upgrade, hindi tinatawag si Qwen', () async {
    final reply = await brain('x', plus: false).reply('pagod na ako', ZoeLanguage.both);
    expect(zoeTexts(reply).first.upgrade, isNull);
    expect(asked, isEmpty);
  });

  test('scriptFirst = false → hinihintay si Qwen gaya ng dati', () async {
    const qwen = 'Pahinga ka muna ha, nandito lang ako 💜';
    final reply = await brain(qwen, scriptFirst: false).reply('pagod na ako', ZoeLanguage.both);
    final first = zoeTexts(reply).first;
    expect(first.text, qwen);
    expect(first.upgrade, isNull);
    expect(first.ai, isNotNull);
  });

  test('mas maikling prompt at sagot', () {
    final system = ZoeSpeaker.systemFor(ZoeLanguage.both);
    expect(system.length, lessThan(600)); // dati ≈ 1,060 letra
    expect(system, contains('ONE short sentence'));
    expect(InferenceConfig.speakMaxTokens, 40);
    expect(InferenceConfig.speakBackgroundTimeout, greaterThan(InferenceConfig.speakTimeout));
  });
}