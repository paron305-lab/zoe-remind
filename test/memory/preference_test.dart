import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/memory_rules.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/memory/preference_test.dart
///
/// P1 — kusang natatandaan ang gusto / ayaw kahit walang "tandaan mo".
/// Hindi tanong, hindi tungkol sa iba / kay Zoe, hindi pansamantala.
/// Sagot: maikling "Noted 💜" (walang card).

class _NoQwen extends IntentClassifier {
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
  final now = DateTime(2026, 11, 29, 9, 0);

  group('isPreference — gusto / ayaw (natututunan)', () {
    for (final q in [
      'ayoko ng maagang meeting',
      'ayaw ko sa maingay na lugar',
      'hindi ko gusto ang ampalaya',
      'mas gusto ko ng tsaa',
      'gusto ko ang ulan',
      'gusto ko ng kape sa umaga',
      'gusto ko ng tahimik na music tuwing gabi',
      'love ko ang sinigang',
      'i hate long meetings',
      'i prefer short replies',
      'i really like spicy food',
      "i don't like waking up early",
      'hey zoe ayoko ng maagang meeting kasi antok pa ako',
      'zoe, i love sinigang',
    ]) {
      test('"$q"', () => expect(MemoryRules.isPreference(ChatRouter.clean(q)), isTrue));
    }
  });

  group('isPreference — HINDI', () {
    for (final q in [
      'gusto ko ng kape', // gusto ngayon, walang "lagi / sa umaga"
      'gusto ko matulog', // gusto ngayon
      'ayoko na', // pagod / suko
      'ayoko na ngayon',
      'ayoko ng maingay ngayon', // pansamantala
      'ayoko ng meeting bukas', // malapit na oras
      'ano gusto ko?', // tanong
      'do you like sinigang?',
      "ayoko sa'yo", // kay Zoe
      'i love you zoe',
      'i like your answer',
      'ayoko kay boss', // ibang tao
      'si mama ayaw ng maanghang',
      'i hate it', // malabo
      'ayoko ng ganito',
      'i hate my life', // mabigat na damdamin
      'dati ayoko ng gulay', // dati
      'kung ayoko ng trabaho ko', // kung
      'i would like a coffee',
      'gusto ko ng reminder sa umaga', // utos / reminder
      'i like it when you remind me',
    ]) {
      test('"$q"', () => expect(MemoryRules.isPreference(ChatRouter.clean(q)), isFalse));
    }
  });

  group('extract — ang gusto / ayaw lang', () {
    final cases = {
      'ayoko ng maagang meeting': 'Ayoko ng maagang meeting',
      'hey zoe ayoko ng maagang meeting kasi antok pa ako': 'Ayoko ng maagang meeting',
      'I hate long meetings, they drain me': 'I hate long meetings',
      'gusto ko ng kape sa umaga': 'Gusto ko ng kape sa umaga',
      'Zoe, mas gusto ko ng tsaa': 'Mas gusto ko ng tsaa',
    };
    cases.forEach((input, want) {
      test('"$input" → "$want"', () => expect(MemoryRules.extract(input), want));
    });
  });

  group('ChatRouter', () {
    test('"ayoko ng maagang meeting" → memory (learned)', () {
      final r = ChatRouter.of('ayoko ng maagang meeting');
      expect(r.route, ZoeRoute.memory);
      expect(r.learned, isTrue);
    });

    test('"tandaan mo na ayoko ng maanghang" → memory (hindi learned — sinabi mismo)', () {
      final r = ChatRouter.of('tandaan mo na ayoko ng maanghang');
      expect(r.route, ZoeRoute.memory);
      expect(r.learned, isFalse);
    });

    test('pagod / malungkot → feeling, hindi memory', () {
      final r = ChatRouter.of('ayoko ng maagang meeting, pagod na pagod na ako');
      expect(r.route, ZoeRoute.feeling);
    });

    test('malinaw na utos → utos pa rin', () {
      expect(ChatRouter.of('remind me bukas 8am, i hate being late').route, ZoeRoute.reminder);
    });
  });

  group('brain', () {
    ChatPreviewBrain brain({bool memoryOn = true}) => ChatPreviewBrain(
          retriever: Retriever(repo: _NoSearch(), clock: () => now),
          memoryOn: () async => memoryOn,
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

    test('"ayoko ng maagang meeting" → tahimik na memory draft', () async {
      final reply = await brain().reply('ayoko ng maagang meeting', ZoeLanguage.tagalog);
      final card = reply.single as ConfirmEntry;
      expect(card.kind, DraftKind.memory);
      expect(card.memory!.content, 'Ayoko ng maagang meeting');
      expect(card.memory!.quiet, isTrue);
    });

    test('"I hate long meetings" (English)', () async {
      final reply = await brain().reply('I hate long meetings', ZoeLanguage.english);
      final card = reply.single as ConfirmEntry;
      expect(card.memory!.content, 'I hate long meetings');
      expect(card.memory!.quiet, isTrue);
    });

    test('OFF ang long-term memory → walang memory, walang "naka-OFF" na paliwanag', () async {
      final reply = await brain(memoryOn: false).reply('ayoko ng maagang meeting', ZoeLanguage.tagalog);
      expect(reply.whereType<ConfirmEntry>(), isEmpty);
      final off = ZoeLines.optionsFor(ZoeLanguage.tagalog, ZoeSituation.memoryOff);
      expect(reply.whereType<TextEntry>().any((t) => off.contains(t.text)), isFalse);
    });

    test('notedLine → "Noted 💜" na linya', () {
      final line = brain().notedLine(ZoeLanguage.tagalog);
      expect(ZoeLines.optionsFor(ZoeLanguage.tagalog, ZoeSituation.prefNoted), contains(line));
      expect(line, contains('💜'));
    });
  });
}