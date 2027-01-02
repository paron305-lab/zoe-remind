import 'dart:io';

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/chat_one_flow_test.dart
///
/// chat-1 — ang buong daan ng mensahe, gamit ang TOTOONG zoe_knowledge.db at
/// zoe_hope.db, at isang e5 na LAGING mataas ang iskor (gaya ng nangyari sa
/// phone noong Dis 30–31: "I just got home" → "Tungkol ba ito sa…?").

class _NoQwen extends IntentClassifier {
  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async => null;
}

class _NoSearch extends SearchRepository {
  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async => const [];
}

class _LoudE5 implements PhraseNeighbors {
  @override
  Future<Map<String, double>?> nearest(String text) async => {'decision': .89, 'big_day_tomorrow': .86};
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const tl = ZoeLanguage.tagalog;
  const en = ZoeLanguage.english;
  final now = DateTime(2026, 12, 31, 13);
  late KnowledgeRepo know;
  late HopeRepo hope;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
    know = KnowledgeRepo(dbPath: File('assets/zoe_knowledge.db').absolute.path);
    hope = HopeRepo(dbPath: File('assets/zoe_hope.db').absolute.path);
  });
  tearDownAll(() => know.close());

  ChatPreviewBrain brain({List<String> memories = const []}) => ChatPreviewBrain(
        retriever: Retriever(repo: _NoSearch(), clock: () => now),
        memoryOn: () async => true,
        classifier: _NoQwen(),
        mood: () => MoodState.content,
        onMoodEvent: (_) {},
        onTone: (_) {},
        weekNote: (_) async => null,
        clock: () => now,
        activeAlarms: () async => const {},
        profile: () async => CompanionProfile.empty,
        memories: () async => memories,
        knowledge: know,
        hope: HopeChat(pick: hope.pick, topics: TopicDetector(phrases: hope, neighbors: _LoudE5()), moodLines: true),
      );

  String text(List<ChatEntry> r) => r.map((e) => switch (e) {
        TextEntry(:final text) => text,
        KnowledgeAnswerEntry(:final text) => text,
        AnswerEntry(:final text) => text,
        ClarifyEntry(:final question) => question,
        _ => '$e',
      }).join('\n');
  List<String> lines(ZoeSituation s, ZoeLanguage l) => ZoeLines.optionsFor(l, s);

  group('karaniwang usapan → hindi comfort, hindi schedule', () {
    for (final (t, l) in [
      ('i just got home', en), ('im eating lunch', en), ('that movie was so good', en), ('kakauwi ko lang', tl), ('nasa jeep ako ngayon', tl),
      ('we ate at a new restaurant', en), ('kumakain ako ng lugaw', tl),
    ]) {
      test('"$t"', () async {
        final r = await brain().reply(t, l);
        expect(r.whereType<ClarifyEntry>(), isEmpty);
        expect(r.whereType<AnswerEntry>(), isEmpty);
        expect(lines(ZoeSituation.chatAck, l), contains(text(r)));
      });
    }
    test('may damdamin → ZoeHope pa rin', () async {
      for (final t in ["i can't sleep", 'i feel so behind in life', 'hindi ako makatulog', 'nahihirapan ako magdesisyon']) {
        final r = await brain().reply(t, t.startsWith('i') ? en : tl);
        expect(lines(ZoeSituation.chatAck, en) + lines(ZoeSituation.chatAck, tl), isNot(contains(text(r))), reason: t);
        expect(lines(ZoeSituation.unknown, en) + lines(ZoeSituation.unknown, tl), isNot(contains(text(r))), reason: t);
      }
    });
  });

  group('"what do you mean?" → huling sagot', () {
    test('karaniwang sagot → sinasabi kung ano ang sinagot', () async {
      final r = await brain().reply('what do you mean', en, last: LastTurn(you: 'i just got home', zoe: TextEntry(fromZoe: true, text: 'x')));
      expect(text(r), contains('i just got home'));
    });
    test('dalawang sunod → humihingi ng buong pangungusap', () async {
      final b = brain();
      final last = LastTurn(you: 'abc', zoe: TextEntry(fromZoe: true, text: 'x'));
      await b.reply('huh?', en, last: last);
      expect(text(await b.reply('i dont get it', en, last: last)), lines(ZoeSituation.repairStill, en).single);
    });
    test('tanong ni Zoe → parehong tanong ulit, may chips', () async {
      final b = brain();
      final ask = (await b.reply('remind me to call mom', en)).single as ClarifyEntry;
      final r = await b.reply('what do you mean', en, last: LastTurn(you: 'remind me to call mom', zoe: ask));
      final again = r.last as ClarifyEntry;
      expect(again.question, ask.question);
      expect(again.reminder!.title, 'Call mom');
      expect(again.chips.length, ask.chips.length);
    });
    test('card → ipinapaliwanag ang card', () async {
      final b = brain();
      final card = (await b.reply('remind me to call mom tomorrow at 7pm', en)).single;
      expect(text(await b.reply('huh?', en, last: LastTurn(you: 'x', zoe: card))), lines(ZoeSituation.repairCard, en).single);
    });
    test('hotline → buong ulit', () async {
      const said = 'Call ${CrisisGuard.emergency} now.';
      final r = await brain().reply('what', en, last: LastTurn(you: 'x', zoe: TextEntry(fromZoe: true, text: said)));
      expect(text(r), contains(said));
    });
    test('"mali" → humihingi ng paumanhin', () async {
      final r = await brain().reply('hindi yan ang tanong ko', tl, last: LastTurn(you: 'x', zoe: TextEntry(fromZoe: true, text: 'y')));
      expect(text(r), lines(ZoeSituation.repairWrong, tl).single);
    });
    test('walang naunang sagot', () async {
      expect(text(await brain().reply('huh?', en)), lines(ZoeSituation.repairStart, en).single);
    });
  });

  group('pagkawala → pakikiramay, walang "Congratulations"', () {
    test('"my cat passed away"', () async {
      final t = text(await brain().reply('my cat passed away', en));
      expect(t, contains('your cat'));
      expect(t.toLowerCase(), isNot(contains('congrat')));
    });
    test('kasunod na kuwento → nakikinig; bagong tanong → sagot', () async {
      final b = brain();
      await b.reply('namatay ang aso ko kahapon', tl);
      expect(lines(ZoeSituation.lossMore, tl), contains(text(await b.reply('labing-apat na taon na siya', tl))));
      expect((await b.reply('ano ang capital ng france', tl)).single, isA<KnowledgeAnswerEntry>());
    });
    test('may oras → maikling pakikiramay + tanong kung ipapaalala', () async {
      final r = await brain().reply('burol ng tito ko bukas 3pm', tl);
      expect(text([r.first]), lines(ZoeSituation.lossShort, tl).single);
      expect(r.last, isA<ClarifyEntry>());
    });
  });

  group('sugat → first aid na may source', () {
    test('nangyari na', () async {
      final a = (await brain().reply('i cut my finger', en)).single as KnowledgeAnswerEntry;
      expect(a.uid, 'he4b.small_wound.how');
      expect(a.text, contains('running water'));
    });
    test('nagtatanong lang', () async {
      expect(((await brain().reply('how do i treat a burn', en)).single as KnowledgeAnswerEntry).uid, 'he4.burns.how');
    });
  });

  group('Knowledge', () {
    const rows = <String, String>{
      'what is a credit score': 'fl3.credit_history.what',
      'ano ang credit score': 'fl3.credit_history.what',
      'ng vs nang': 'la2.ng_nang.compare',
      'kailan gagamitin ang ng at nang': 'la2.ng_nang.compare',
      'din or rin': 'la2.din_rin.compare',
      'kailan pumutok ang pinatubo': 'ge5.pinatubo.what',
      'when did world war 2 start and who won': 'wh8.world_war_2.when',
      'who won ww1': 'wh7.world_war_1.when',
      'what happened in 1986 in the philippines': 'ph7.edsa_people_power.when',
      'what is ram': 'te1.ram.define',
      'who is the president of france today': 'ge8.france_head_of_state.who',
    };
    rows.forEach((q, uid) {
      test('"$q" → $uid', () async {
        final a = (await brain().reply(q, en)).single as KnowledgeAnswerEntry;
        expect(a.uid, uid);
        expect(a.header, isNull); // tiyak, hindi "Baka ito…"
      });
    });
    test('"how about korea?" → parehong tanong, bagong bansa', () async {
      final b = brain();
      await b.reply('what is the capital of japan', en);
      expect(((await b.reply('how about korea?', en)).single as KnowledgeAnswerEntry).text, contains('Seoul'));
      await b.reply('ano ang kabisera ng japan', tl);
      expect(((await b.reply('eh sa thailand?', tl)).single as KnowledgeAnswerEntry).text, contains('Bangkok'));
    });
  });

  group('reminder', () {
    ConfirmEntry card(List<ChatEntry> r) => r.last as ConfirmEntry;
    test('ulit', () async {
      final d = card(await brain().reply('remind me to take vitamins every day at 8 am', en)).reminder!;
      expect((d.title, d.repeat, d.time, d.date), ('Take vitamins', ReminderRepeat.daily, const TimeOfDay(hour: 8, minute: 0), DateTime(2027)));
    });
    test('lingguhan → susunod na araw na iyon', () async {
      final d = card(await brain().reply('paalalahanan mo ako tuwing lunes 8am magsimba', tl)).reminder!;
      expect((d.title, d.repeat, d.date), ('Magsimba', ReminderRepeat.weekly, DateTime(2027, 1, 4)));
    });
    test('"in 10 minutes"', () async {
      final d = card(await brain().reply('remind me in 10 minutes to check the oven', en)).reminder!;
      expect((d.title, d.repeat, d.time, d.date),
          ('Check the oven', ReminderRepeat.none, const TimeOfDay(hour: 13, minute: 10), DateTime(2026, 12, 31)));
    });
    test('"every weekday" → sinasabing hindi pa kaya', () async {
      final r = await brain().reply('remind me every weekday at 6am to jog', en);
      expect(text([r.first]), contains('daily, weekly or monthly'));
      expect(card(r).reminder!.repeat, ReminderRepeat.daily);
    });
  });

  test('petsa at oras → orasan ng phone', () async {
    expect(text(await brain().reply('what day is it today', en)), contains('Thursday'));
    expect(text(await brain().reply('anong oras na', tl)), contains('1:00 PM'));
  });

  test('"ano ang alam mo tungkol sa akin?" → listahan ng natandaan', () async {
    final t = text(await brain(memories: ['Mas gusto ko ng kape', 'Tawagin akong AC']).reply('ano ang alam mo tungkol sa akin', tl));
    expect(t, contains('• Mas gusto ko ng kape'));
    expect(t, contains('• Tawagin akong AC'));
  });

  test('walang linyang nagsasabing makikita sa Settings ang memory', () {
    expect(File(CompanionLines.asset).readAsStringSync(), isNot(contains('Settings')));
  });
}
