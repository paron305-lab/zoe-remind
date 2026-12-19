import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/database/repositories/wipe_repository.dart';
import 'package:zoe_remind/memory/episode_writer.dart';

/// Takbuhin:  flutter test test/memory/episode_writer_test.dart
///
/// Z4a (DB v20): episodes — catch-up pagbukas ng chat, ulit kapag nagbago ang
/// mensahe, OFF memory = wala, nabubura kasabay ng chat at "Burahin lahat".
/// Totoong SQLite sa PC (sqflite_common_ffi), sariling temp folder.
void main() {
  // Miyerkules, Dec 2 2026, 10:00 AM.
  var now = DateTime(2026, 12, 2, 10, 0);
  final repo = EpisodeRepository(clock: () => now);
  final history = ChatHistoryRepository();
  final settings = SettingsRepository();
  final writer = EpisodeWriter(history: history, repo: repo, settings: settings, clock: () => now);
  late Database db;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('zoe_episodes_');
    await databaseFactory.setDatabasesPath(dir.path);
    db = await ZoeDatabase.instance.database;
  });

  Future<int> conversation() => db.insert(StorageConstants.conversationsTable, {
        'created_at': '2026-11-20T08:00:00.000',
        'updated_at': '2026-11-20T08:00:00.000',
      });

  Future<void> say(int conv, String at, String text, {String role = 'user'}) =>
      db.insert(StorageConstants.messagesTable, {
        'conversation_id': conv,
        'role': role,
        'content': text,
        'created_at': at,
      });

  late int convA;
  late int convB;

  setUp(() async {
    now = DateTime(2026, 12, 2, 10, 0);
    await settings.setLongTermMemory(true);
    await db.delete(StorageConstants.episodesTable);
    await db.delete(StorageConstants.messagesTable);
    await db.delete(StorageConstants.conversationsTable);

    convA = await conversation();
    // Kahapon (Dec 1): 4 na mensahe ng user + sagot ni Zoe (hindi binibilang).
    await say(convA, '2026-12-01T08:00:00.000', 'pagod na ako sa trabaho');
    await say(convA, '2026-12-01T08:00:05.000', 'Pahinga ka muna ha 💜', role: 'zoe');
    await say(convA, '2026-12-01T12:00:00.000', 'may exam ako sa Math bukas, kinakabahan ako');
    await say(convA, '2026-12-01T20:00:00.000', 'nag-away kami ni mama kanina');
    await say(convA, '2026-12-01T23:59:00.000', 'haha okay lang');
    // Nov 30: 2 lang → walang episode.
    await say(convA, '2026-11-30T09:00:00.000', 'hello');
    await say(convA, '2026-11-30T09:01:00.000', 'may meeting ako');
    // Nov 20: lampas na sa 7 araw → hindi ginagalaw.
    await say(convA, '2026-11-20T09:00:00.000', 'thesis thesis');
    await say(convA, '2026-11-20T09:01:00.000', 'thesis ulit');
    await say(convA, '2026-11-20T09:02:00.000', 'thesis pa rin');

    convB = await conversation();
    // Ngayon (Dec 2): hindi pa tapos ang araw → hindi ginagawa ng catch-up.
    await say(convB, '2026-12-02T08:00:00.000', 'masaya ako ngayon');
    await say(convB, '2026-12-02T08:01:00.000', 'pumasa ako sa board exam!!');
    await say(convB, '2026-12-02T08:02:00.000', 'celebrate kami ni Bea mamaya');
  });

  test('v20 (+ v21, v22): may episodes table', () async {
    expect(await db.getVersion(), 22);
    final cols = (await db.rawQuery('PRAGMA table_info(${StorageConstants.episodesTable})'))
        .map((c) => c['name'] as String)
        .toSet();
    expect(
      cols,
      containsAll(['day', 'scope', 'summary', 'moods', 'events', 'topics', 'msg_count', 'source',
        'importance', 'checked_in', 'vec', 'model']),
    );
  });

  test('userTextsByDay: user lang, naka-grupo bawat araw', () async {
    final byDay = await history.userTextsByDay('2026-11-25', '2026-12-02');
    expect(byDay.keys.toList(), ['2026-11-30', '2026-12-01']);
    expect(byDay['2026-12-01'], hasLength(4));
    expect(byDay['2026-12-01']!.last, 'haha okay lang');
  });

  test('catch-up: kahapon lang ang may episode (hindi ngayon, hindi < 3, hindi lampas 7 araw)', () async {
    expect(await writer.catchUp(), 1);
    final all = await repo.all();
    expect(all.map((e) => e.day).toList(), ['2026-12-01']);
    final e = all.single;
    expect(e.msgCount, 4);
    expect(e.summary, isNotEmpty);
    expect(e.events.map((x) => x.db), containsAll(['fight', 'exam+']));
    expect(e.topics, containsAll(['math', 'mama']));
    expect(e.importance, 3);
  });

  test('catch-up ulit, walang bago → 0 (hindi ginagawa ulit)', () async {
    await writer.catchUp();
    expect(await writer.catchUp(), 0);
  });

  test('may dagdag na mensahe sa araw → ginagawa ulit, pareho ang id', () async {
    await writer.catchUp();
    final first = await repo.byDay('2026-12-01');
    await say(convA, '2026-12-01T23:59:30.000', 'may utang pa ako kay Bea');
    expect(await writer.catchUp(), 1);
    final again = await repo.byDay('2026-12-01');
    expect(again!.id, first!.id);
    expect(again.msgCount, 5);
    expect(again.events.map((x) => x.key), contains('fight'));
  });

  test('force → gawin ulit lahat; checked_in ay hindi nawawala', () async {
    await writer.catchUp();
    final e = await repo.byDay('2026-12-01');
    await repo.setCheckedIn(e!.id!);
    expect(await writer.catchUp(force: true), 1);
    expect((await repo.byDay('2026-12-01'))!.checkedIn, isTrue);
  });

  test('OFF ang long-term memory → walang episode', () async {
    await settings.setLongTermMemory(false);
    expect(await writer.catchUp(), 0);
    expect(await writer.writeDay(now), isNull);
    expect(await repo.count(), 0);
  });

  test('crisis na mensahe → hindi kasama sa buod', () async {
    await say(convA, '2026-12-01T21:00:00.000', 'gusto ko nang mamatay');
    await writer.catchUp();
    final e = await repo.byDay('2026-12-01');
    expect(e!.msgCount, 5); // binilang, pero hindi ginamit
    expect(e.summary, isNot(contains('mamatay')));
    expect(e.topics, isNot(contains('mamatay')));
  });

  test('writeDay(ngayon) — Developer › 17 test', () async {
    final e = await writer.writeDay(now);
    expect(e, isNotNull);
    expect(e!.day, '2026-12-02');
    expect(e.events.map((x) => x.key), contains('passed'));
    expect((await repo.byDay('2026-12-02'))?.id, e.id);
  });

  test('writeDay: < 3 mensahe → null', () async {
    expect(await writer.writeDay(DateTime(2026, 11, 30)), isNull);
  });

  test('deleteConversation → nabubura ang buod ng mga araw nito; gagawin ulit mula sa natira', () async {
    await writer.catchUp();
    await writer.writeDay(now);
    expect(await repo.count(), 2);

    await history.deleteConversation(convA);
    expect(await repo.byDay('2026-12-01'), isNull);
    expect(await repo.byDay('2026-12-02'), isNotNull); // ibang usapan

    // Walang natirang mensahe sa Dec 1 → wala ring gagawin.
    expect(await writer.catchUp(), 0);
    expect(await repo.byDay('2026-12-01'), isNull);
  });

  test('catch-up: may episode pero nabura ang mga mensahe → binubura', () async {
    await writer.catchUp();
    await db.delete(StorageConstants.messagesTable,
        where: "created_at LIKE ?", whereArgs: ['2026-12-01%']);
    await writer.catchUp();
    expect(await repo.byDay('2026-12-01'), isNull);
  });

  test('clearAll (chat history) → lahat ng episode', () async {
    await writer.catchUp();
    await writer.writeDay(now);
    await history.clearAll();
    expect(await repo.count(), 0);
  });

  test('"Burahin lahat" → 0 episode', () async {
    await writer.catchUp();
    await WipeRepository().wipeUserData();
    expect(await repo.count(), 0);
  });

  test('kinabukasan (Dec 3) → kasama na ang Dec 2', () async {
    now = DateTime(2026, 12, 3, 7, 0);
    expect(await writer.catchUp(), 2);
    expect((await repo.all()).map((e) => e.day).toList(), ['2026-12-02', '2026-12-01']);
  });
}