import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/memory_rules.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';
import 'package:zoe_remind/rag/search_scope.dart';

/// Takbuhin:  flutter test test/chat/f1_fixes_test.dart
///
/// F1 — mga pumalya sa R4–R7 mobile test (Nov 28):
///   (a) "Ano gamot ni mama"                         → search (walang "ko")
///   (b) "Ayoko ng maagang meeting ah remember it"  → memory ("remember it" sa dulo)
///   (c) "may task ba akong maglinis ng kwarto?"    → task na "Maglinis ng kwarto"

class _NoQwen extends IntentClassifier {
  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async => null;
}

class _FakeSearch extends SearchRepository {
  _FakeSearch(this.docs);
  final List<RetrievalDoc> docs;

  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async =>
      docs.where((d) => includeMemories || !d.isMemory).toList();
}

void main() {
  final now = DateTime(2026, 11, 28, 22, 0);
  const lang = ZoeLanguage.tagalog;

  // Gaya ng setup ng mobile test (claude/r4-r7-mobile-test.md).
  final docs = [
    RetrievalDoc(
      source: RetrievalSource.note,
      id: 1,
      title: 'Gamot ni mama',
      text: 'Losartan tuwing umaga',
      updatedAt: DateTime(2026, 11, 28),
    ),
    RetrievalDoc(
      source: RetrievalSource.note,
      id: 2,
      title: 'Gamot ni papa',
      text: 'Metformin pagkatapos kumain',
      updatedAt: DateTime(2026, 11, 28),
    ),
    RetrievalDoc(
      source: RetrievalSource.note,
      id: 3,
      title: 'Wifi',
      text: 'Wifi: ZoeHome / pass 1234',
      updatedAt: DateTime(2026, 11, 28),
    ),
    RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 4,
      title: 'Dentist appointment',
      text: '',
      date: '2026-12-03',
      time: '15:00',
      repeat: 'none',
      updatedAt: DateTime(2026, 11, 28),
    ),
    RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 5,
      title: 'Meeting kay boss',
      text: '',
      date: '2026-11-29',
      time: '09:00',
      repeat: 'none',
      updatedAt: DateTime(2026, 11, 28),
    ),
    RetrievalDoc(
      source: RetrievalSource.task,
      id: 6,
      title: 'Maglinis ng kwarto',
      text: '',
      updatedAt: DateTime(2026, 11, 28),
    ),
  ];

  ChatPreviewBrain brain() => ChatPreviewBrain(
        retriever: Retriever(repo: _FakeSearch(docs), clock: () => now),
        memoryOn: () async => true,
        classifier: _NoQwen(),
        mood: () => MoodState.content,
        onMoodEvent: (_) {},
        onTone: (_) {},
        weekNote: (_) async => null,
        clock: () => now,
        activeAlarms: () async => const {},
        profile: () async => throw StateError('walang DB'),
        memories: () async => const [],
      );

  group('(a) tanong tungkol sa ibang tao → search', () {
    for (final q in [
      'Ano gamot ni mama',
      'ano gamot ni mama?',
      'saan susi ni papa?',
      'kailan bday ni Niño?',
      'ano sabi kay boss?',
      "what's mom's medicine?",
      'where are dad\'s keys?',
    ]) {
      test('"$q" → searchNotes', () {
        expect(IntentRules.match(q), ZoeIntent.searchNotes);
        expect(ChatRouter.of(q).route, ZoeRoute.search);
      });
    }
    for (final q in ['sino si mama?', 'ano oras na?', 'kumusta si mama?']) {
      test('hindi: "$q"', () => expect(IntentRules.match(q), isNot(ZoeIntent.searchNotes)));
    }

    test('"Ano gamot ni mama" → ang note na "Gamot ni mama"', () async {
      final reply = await brain().reply('Ano gamot ni mama', lang);
      final a = reply.single as AnswerEntry;
      expect(a.text, contains('Losartan'));
      expect(a.rows.first.route, '/notes/edit/1');
    });
  });

  group('(b) "remember it / mo", "pakitandaan", "tandaan yan" kahit nasa dulo', () {
    test('"Ayoko ng maagang meeting ah remember it" → memory', () {
      const q = 'Ayoko ng maagang meeting ah remember it';
      expect(MemoryRules.isRememberAboutMe(ChatRouter.clean(q)), isTrue);
      expect(MemoryRules.extract(q), 'Ayoko ng maagang meeting');
      expect(ChatRouter.of(q).route, ZoeRoute.memory);
    });

    test('brain → memory draft (auto-save sa controller)', () async {
      final reply = await brain().reply('Ayoko ng maagang meeting ah remember it', lang);
      final card = reply.single as ConfirmEntry;
      expect(card.kind, DraftKind.memory);
      expect(card.memory!.content, 'Ayoko ng maagang meeting');
    });

    for (final (q, want) in [
      ('remember mo na vegetarian ako', 'Vegetarian ako'),
      ('pakitandaan, ayoko ng maanghang', 'Ayoko ng maanghang'),
      ('ayoko ng maanghang, tandaan yan', 'Ayoko ng maanghang'),
      ('I hate waking up early, remember it', 'I hate waking up early'),
    ]) {
      test('"$q" → "$want"', () {
        expect(MemoryRules.isRememberAboutMe(ChatRouter.clean(q)), isTrue);
        expect(MemoryRules.extract(q), want);
      });
    }

    test('data + "remember it" → note (hindi memory)', () {
      const q = 'locker code ko ay 4521 remember it';
      expect(MemoryRules.isRememberAboutMe(ChatRouter.clean(q)), isFalse);
      expect(IntentRules.match(q), ZoeIntent.createNote);
    });

    for (final q in ["i can't remember it", 'di ko na remember yun', "i don't remember it"]) {
      test('hindi utos: "$q"', () {
        expect(MemoryRules.hasTrigger(ChatRouter.clean(q)), isFalse);
        expect(IntentRules.match(q), isNot(ZoeIntent.createNote));
      });
    }
  });

  group('(c) "may task ba akong maglinis ng kwarto?"', () {
    const q = 'may task ba akong maglinis ng kwarto?';

    test('router → search (hindi schedule)', () {
      expect(SearchScope.asksAboutItem(ChatRouter.clean(q)), isTrue);
      expect(ChatRouter.of(q).route, ZoeRoute.search);
    });

    test('Retriever → ang task, sigurado', () {
      final hits = Retriever.rankFor(SearchScope.of(ChatRouter.clean(q)), docs, now: now);
      expect(hits, isNotEmpty);
      expect(hits.first.doc.id, 6);
      expect(hits.first.isSure, isTrue);
    });

    test('brain → "May gawain ka: Maglinis ng kwarto — walang petsa"', () async {
      final reply = await brain().reply(q, lang);
      final a = reply.single as AnswerEntry;
      expect(a.text, contains('Maglinis ng kwarto'));
      expect(a.rows.first.route, '/tasks/edit/6');
    });

    test('pagkatapos ng "may reminder ba ako tungkol sa dentist?" (gaya ng test #1 → #2)', () async {
      final b = brain();
      final first = await b.reply('may reminder ba ako tungkol sa dentist?', lang);
      expect((first.single as AnswerEntry).text, contains('Dentist'));
      final second = await b.reply(q, lang);
      final a = second.single as AnswerEntry;
      expect(a.text, contains('Maglinis ng kwarto'));
    });

    test('ibang baybay ("kuwarto") → tumatama pa rin', () {
      final hits = Retriever.rankFor(
          SearchScope.of(ChatRouter.clean('may task ba akong maglinis ng kuwarto?')), docs,
          now: now);
      expect(hits.first.doc.id, 6);
    });
  });
}