import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/episode_answers_test.dart
///
/// Z4b sa Zoe Chat: "ano pinag-usapan natin kahapon / last week?" → buod mula
/// sa episodes (code, Lite at Plus — hindi tinatawag si Qwen).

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
  // Miyerkules, Dec 2 2026, 9:00 AM.
  final now = DateTime(2026, 12, 2, 9, 0);

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  const dec1 = Episode(
    id: 1,
    day: '2026-12-01',
    summary: 'x',
    moods: [EpisodeMood(UserTone.tired, 2)],
    events: [EpisodeEvent('exam', upcoming: true)],
    topics: ['math', 'mama'],
    msgCount: 4,
  );
  const nov25 = Episode(
    id: 2,
    day: '2026-11-25',
    summary: 'x',
    moods: [EpisodeMood(UserTone.stressed, 2)],
    topics: ['thesis'],
    msgCount: 5,
  );

  late List<(String, String)> asked;
  var qwenCalled = false;

  ChatPreviewBrain brain({
    bool memoryOn = true,
    List<Episode> episodes = const [dec1, nov25],
    List<String> today = const [],
  }) {
    asked = [];
    qwenCalled = false;
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => memoryOn,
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
        canSpeak: () async => true,
        generate: (messages) async* {
          qwenCalled = true;
          yield 'hindi dapat ito';
        },
        stop: () {},
        modelName: () => 'test',
        clock: () => now,
      ),
      episodesBetween: (from, to) async {
        asked.add((from, to));
        return [
          for (final e in episodes)
            if (e.day.compareTo(from) >= 0 && e.day.compareTo(to) < 0) e,
        ];
      },
      userTextsOn: (day) async => day == '2026-12-02' ? today : const [],
    );
  }

  Future<String> say(ChatPreviewBrain b, String text, {ZoeLanguage lang = ZoeLanguage.both}) async {
    final reply = await b.reply(text, lang);
    return reply.whereType<TextEntry>().where((t) => t.fromZoe).map((t) => t.text).join('\n');
  }

  test('"ano pinag-usapan natin kahapon?" → buod ng kahapon, walang Qwen', () async {
    final b = brain();
    final text = await say(b, 'ano pinag-usapan natin kahapon?');
    expect(text, startsWith('Kahapon (Dec 1):'));
    expect(text, contains('Medyo pagod ka.'));
    expect(text, contains('exam (paparating)'));
    expect(text, contains('math at mama'));
    expect(asked.single, ('2026-12-01', '2026-12-02'));
    expect(qwenCalled, isFalse);
  });

  test('English', () async {
    final text = await say(brain(), 'what did we talk about yesterday?', lang: ZoeLanguage.english);
    expect(text, startsWith('Yesterday (Dec 1):'));
    expect(text, contains('We talked about math and mama.'));
  });

  test('"last week" → listahan ng mga araw sa saklaw', () async {
    final text = await say(brain(), 'ano pinag-usapan natin last week?');
    // Last week = Nov 23–29 → Nov 25 lang.
    expect(text, contains('Nov 25'));
    expect(text, isNot(contains('Dec 1')));
  });

  test('walang saklaw → pinakahuling araw', () async {
    final text = await say(brain(), 'naalala mo ba yung usapan natin?');
    expect(text, startsWith('Kahapon (Dec 1):'));
  });

  test('ngayong araw → ginagawa mula sa mga mensahe ngayon (hindi kasama ang tanong)', () async {
    final b = brain(
      episodes: const [],
      today: const [
        'pagod na ako sa trabaho',
        'nag-away kami ni mama kanina',
        'ano pinag-usapan natin ngayon?',
      ],
    );
    final text = await say(b, 'ano pinag-usapan natin ngayon?');
    expect(text, startsWith('Ngayong araw:'));
    expect(text, contains('nag-away'));
    expect(text, isNot(contains('pinag-usapan natin ngayon')));
  });

  test('wala → tapat na "wala pa"', () async {
    final text = await say(brain(episodes: const []), 'ano pinag-usapan natin last month?');
    expect(text, contains('Wala pa akong natatandaang usapan natin'));
  });

  test('OFF ang long-term memory → paliwanag, hindi binabasa ang episodes', () async {
    final b = brain(memoryOn: false);
    final text = await say(b, 'ano pinag-usapan natin kahapon?');
    expect(text, contains('Naka-OFF'));
    expect(asked, isEmpty);
  });
}