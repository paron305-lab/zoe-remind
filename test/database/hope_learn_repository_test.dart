import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/hope_learner.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/repositories/hope_stats_repository.dart';
import 'package:zoe_remind/database/repositories/hope_votes_repository.dart';
import 'package:zoe_remind/database/repositories/memory_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/chat/controllers/zoe_chat_controller.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/example_bank.dart';

/// Takbuhin:  flutter test test/database/hope_learn_repository_test.dart
///
/// ZoeHope H5e sa totoong SQLite (sariling temp folder):
///   • DB v21 → v22: walang nawawala, may hope_stats + hope_votes
///   • HopeStatsRepository, HopeVotesRepository
///   • HopeRepo: ang linyang na-👎 (at ang kaparehong text) ay hindi na lumalabas
///   • HopeLearner.app: kusang natandaan = memories.source 'learned'; sinabi ng
///     user → nananaig
///   • ZoeChatController.rateLine / canRateLine
void main() {
  late Directory dir;
  const l = StressHelp.listen, a = StressHelp.advice;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('zoe_hope_learn_test_');
    await databaseFactory.setDatabasesPath(dir.path);

    // Isang zoe.db na v21 (gaya ng nasa phone bago ang H5e), may laman na. Mga
    // table lang na may laman; ang iba ay gagawin ng ZoeDatabase pagbukas.
    final old = await databaseFactory.openDatabase(
      join(dir.path, 'zoe.db'),
      options: OpenDatabaseOptions(
        version: 21,
        onCreate: (db, _) async {
          for (final s in _v21) {
            await db.execute(s);
          }
          const t = '2026-12-16T08:00:00.000';
          await db.insert('notes', {'title': 'Wifi', 'content': 'zoe123', 'created_at': t, 'updated_at': t});
          await db.insert('tasks', {'title': 'Review thesis', 'created_at': t});
          await db.insert('memories',
              {'content': 'Mas gusto ko ng morning reminders', 'source': 'user', 'created_at': t, 'updated_at': t});
          await db.insert('hope_seen', {'slot_key': 'topic/lonely.ack/tagalog', 'uid': 'u1', 'seen_at': t});
          await db.insert('settings', {'key': 'hope_last', 'value': 'lonely|listen|$t', 'updated_at': t});
        },
      ),
    );
    await old.close();
  });

  tearDownAll(() async {
    try {
      await (await ZoeDatabase.instance.database).close();
      await dir.delete(recursive: true);
    } catch (_) {}
  });

  test('v21 → v22: kumpleto ang lumang data, may dalawang bagong table', () async {
    final db = await ZoeDatabase.instance.database;
    expect(await db.getVersion(), 22);
    expect((await db.query('notes')).single['content'], 'zoe123');
    expect((await db.query('tasks')).single['title'], 'Review thesis');
    expect((await db.query('memories')).single['source'], 'user');
    expect((await db.query('hope_seen')).single['uid'], 'u1');
    expect(await SettingsRepository().getValue('hope_last'), startsWith('lonely|listen|'));
    expect(await HopeStatsRepository().all(), isEmpty);
    expect(await HopeVotesRepository().all(), isEmpty);
  });

  test('hope_stats: nadaragdagan sa iisang row, hindi bababa sa 0', () async {
    final at = DateTime(2026, 12, 17, 9);
    final repo = HopeStatsRepository(clock: () => at);
    await repo.bump('lonely', l, tries: 1);
    await repo.bump('lonely', l, helped: 1);
    await repo.bump('lonely', l, helped: -5);
    await repo.bump('lonely', a, tries: 1, hurt: 1);
    final rows = await repo.all();
    expect([for (final r in rows) '${r.topic}/${r.help.value} ${r.tries}/${r.helped}/${r.hurt}'],
        ['lonely/advice 1/0/1', 'lonely/listen 1/0/0']);
    expect(rows.first.lastAt, at);
    await repo.clear();
    expect(await repo.all(), isEmpty);
  });

  group('👎 sa zoe_hope.db', () {
    HopeQuery q(String style) => HopeQuery(
          section: 'topic',
          slot: 'lonely.listen',
          lang: ZoeLanguage.tagalog,
          style: TalkStyle.fromValue(style),
          remember: false,
        );

    Future<String> smallDb() async {
      final path = join(dir.path, 'small_hope.db');
      if (File(path).existsSync()) return path;
      final db = await openDatabase(path);
      for (final s in HopeRepo.createSql) {
        await db.execute(s);
      }
      var id = 1;
      for (final (uid, style, text) in [
        ('a', 'default', 'Nakikinig ako.'),
        ('b', 'default', 'Kwento ka lang.'),
        ('c', 'diretso', 'Nakikinig ako.'), // kaparehong text, ibang style
        ('d', 'diretso', 'Sige, ano nangyari?'),
      ]) {
        await db.insert('lines', {
          'id': id++, 'uid': uid, 'section': 'topic', 'slot': 'lonely.listen', 'lang': 'tagalog',
          'style': style, 'text': text, 'source': 'pack',
        });
      }
      await db.close();
      return path;
    }

    Future<Set<String>> seen(HopeRepo r, String style) async =>
        {for (var i = 0; i < 30; i++) (await r.pick(q(style)))!.uid};

    test('na-👎 → hindi na lumalabas, pati ang kaparehong text; binawi → lalabas ulit', () async {
      final votes = HopeVotesRepository();
      final r = HopeRepo(dbPath: await smallDb(), seen: MemoryHopeSeenStore(), votes: votes, random: Random(3));
      expect(await seen(r, 'default'), {'a', 'b'});
      expect(await seen(r, 'diretso'), {'c', 'd'});
      await votes.set(uid: 'a', slotKey: 'topic/lonely.listen/tagalog', text: 'Nakikinig ako.', vote: -1);
      expect(await seen(r, 'default'), {'b'});
      expect(await seen(r, 'diretso'), {'d'});
      await votes.set(uid: 'a', slotKey: 'topic/lonely.listen/tagalog', text: 'Nakikinig ako.', vote: 1);
      expect(await seen(r, 'default'), {'a', 'b'});
      await votes.remove('a');
      expect(await votes.all(), isEmpty);
      await r.close();
    });

    test('lahat ng linya ng style ay na-👎 → susunod na baitang, hindi blangko', () async {
      final votes = HopeVotesRepository();
      final r = HopeRepo(dbPath: await smallDb(), seen: MemoryHopeSeenStore(), votes: votes, random: Random(3));
      await votes.set(uid: 'c', slotKey: 'k', text: 'Nakikinig ako.', vote: -1);
      await votes.set(uid: 'd', slotKey: 'k', text: 'Sige, ano nangyari?', vote: -1);
      final line = await r.pick(q('diretso'));
      expect(line!.uid, 'b');
      expect(line.rung, 'default_style');
      await votes.clear();
      await r.close();
    });
  });

  group('HopeLearner.app', () {
    final memories = MemoryRepository();

    Future<List<String>> helps() async => [
          for (final m in await memories.getAll())
            if (m.kind == FactKind.stressHelp) '${m.value}/${m.source}',
        ];

    test('kusang natandaan ay nasa memories (nakikita sa Settings) bilang "learned"', () async {
      final learner = HopeLearner.app();
      await HopeStatsRepository().bump('lonely', l, tries: 3, helped: 2);
      expect((await learner.view()).saved, isNull);
      await memories.add('Kapag stressed ako, makinig ka muna',
          source: HopeLearner.learnedSource, kind: FactKind.stressHelp, value: 'listen');
      expect((await learner.view()).saved, l);
      expect(await helps(), ['listen/learned']);
    });

    test('sinabi ng user → nananaig ("user"), at hindi na "learned"', () async {
      await memories.add('Kapag stressed ako, bigyan mo ako ng payo',
          source: 'user', kind: FactKind.stressHelp, value: 'advice');
      expect(await helps(), ['advice/user']);
      final learner = HopeLearner.app();
      expect((await learner.view()).saved, isNull);
      await learner.clear(); // Developer: ang natutunan lang ang nabubura
      expect(await helps(), ['advice/user']);
      expect(await HopeStatsRepository().all(), isEmpty);
    });

    test('OFF ang long-term memory → walang alam', () async {
      await HopeStatsRepository().bump('lonely', l, tries: 3, helped: 2);
      await SettingsRepository().setLongTermMemory(false);
      expect((await HopeLearner.app().view()).stats, isEmpty);
      await SettingsRepository().setLongTermMemory(true);
      expect((await HopeLearner.app().view()).stats, isNotEmpty);
    });
  });

  group('ZoeChatController', () {
    LineRef ref(String uid) => LineRef(uid: uid, slotKey: 'topic/lonely.listen/tagalog', text: 'linya $uid');

    test('huling linya lang ang may button, at ang mga na-rate na', () async {
      final c = ZoeChatController();
      final one = TextEntry(fromZoe: true, text: '1', line: ref('x1'));
      final two = TextEntry(fromZoe: true, text: '2', line: ref('x2'));
      final plain = TextEntry(fromZoe: true, text: '3');
      c.entries.addAll([one, two, plain]);
      expect([c.canRateLine(one), c.canRateLine(two), c.canRateLine(plain)], [false, true, false]);
      expect(await c.rateLine(two, 1), RateResult.saved);
      final three = TextEntry(fromZoe: true, text: '4', line: ref('x3'));
      c.entries.add(three);
      expect([c.canRateLine(one), c.canRateLine(two), c.canRateLine(three)], [false, true, true]);
      c.dispose();
    });

    test('👎 → naka-save; ulit → binawi; OFF ang memory → walang sine-save', () async {
      final votes = HopeVotesRepository();
      await votes.clear();
      final c = ZoeChatController();
      final e = TextEntry(fromZoe: true, text: '1', line: ref('y1'));
      c.entries.add(e);
      expect(await c.rateLine(e, -1), RateResult.removed);
      expect(e.line!.feedback, -1);
      expect((await votes.hidden()).uids, {'y1'});
      expect(await c.rateLine(e, -1), RateResult.removed);
      expect(e.line!.feedback, 0);
      expect((await votes.hidden()).isEmpty, isTrue);

      await SettingsRepository().setLongTermMemory(false);
      expect(await c.rateLine(e, -1), RateResult.off);
      expect(e.line!.feedback, 0);
      expect(await votes.all(), isEmpty);
      await SettingsRepository().setLongTermMemory(true);
      c.dispose();
    });

    test('hindi linya ng db / sagot ni Qwen → null', () async {
      final c = ZoeChatController();
      final ai = TextEntry(
          fromZoe: true, text: 'q', line: ref('z'), ai: AiReply(userMessage: 'u', fallback: 'f'));
      expect(await c.rateLine(TextEntry(fromZoe: true, text: 'x'), 1), isNull);
      expect(await c.rateLine(ai, 1), isNull);
      expect(c.canRateLine(ai), isFalse);
      c.dispose();
    });
  });
}

/// Schema ng v21 (h5d) ng mga table na may laman sa test na ito.
const _v21 = [
  "CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at TEXT NOT NULL)",
  "CREATE TABLE tasks (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, description TEXT, date TEXT, "
      "time TEXT, priority TEXT, category TEXT NOT NULL DEFAULT 'other', status TEXT NOT NULL DEFAULT 'pending', "
      "created_at TEXT, updated_at TEXT, completed_at TEXT, missed_at TEXT)",
  "CREATE TABLE notes (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, content TEXT NOT NULL DEFAULT '', "
      "source TEXT NOT NULL DEFAULT 'typed', pinned INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL, "
      "updated_at TEXT NOT NULL, search_stems TEXT)",
  "CREATE TABLE memories (id INTEGER PRIMARY KEY AUTOINCREMENT, content TEXT NOT NULL, "
      "source TEXT NOT NULL DEFAULT 'chat', importance INTEGER NOT NULL DEFAULT 3, created_at TEXT NOT NULL, "
      "updated_at TEXT NOT NULL, kind TEXT NOT NULL DEFAULT 'general', value TEXT, search_stems TEXT, "
      "use_count INTEGER NOT NULL DEFAULT 0, last_used_at TEXT)",
  "CREATE TABLE hope_seen (id INTEGER PRIMARY KEY AUTOINCREMENT, slot_key TEXT NOT NULL, uid TEXT NOT NULL, "
      "seen_at TEXT NOT NULL, UNIQUE (slot_key, uid))",
];