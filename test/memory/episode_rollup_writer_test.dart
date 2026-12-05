import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_writer.dart';

/// Takbuhin:  flutter test test/memory/episode_rollup_writer_test.dart
///
/// Z4d — roll-up sa totoong SQLite (sqflite_common_ffi): daily na lampas 60
/// araw → weekly; nabubura ang mga daily; burahin ang chat → bura ang weekly.
void main() {
  // Sabado, Dec 5 2026 → cutoff = Okt 6.
  final now = DateTime(2026, 12, 5, 10, 0);
  final repo = EpisodeRepository(clock: () => now);
  final history = ChatHistoryRepository();
  final settings = SettingsRepository();
  final writer = EpisodeWriter(history: history, repo: repo, settings: settings, clock: () => now);
  late Database db;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('zoe_rollup_');
    await databaseFactory.setDatabasesPath(dir.path);
    db = await ZoeDatabase.instance.database;
  });

  Future<void> daily(String d, List<String> topics, {int msgs = 3}) => repo.upsert(Episode(
        day: d,
        summary: 'x',
        moods: const [EpisodeMood(UserTone.tired, 1)],
        topics: topics,
        msgCount: msgs,
      ));

  setUp(() async {
    await settings.setLongTermMemory(true);
    await db.delete(StorageConstants.episodesTable);
    await db.delete(StorageConstants.messagesTable);
    await db.delete(StorageConstants.conversationsTable);
    await daily('2026-09-29', ['thesis']); // linggo ng Sep 28 → due
    await daily('2026-10-01', ['thesis', 'gym']);
    await daily('2026-10-05', ['gym']); // linggo ng Okt 5 → hindi pa
    await daily('2026-12-04', ['math']); // bago
  });

  test('rollUp: isang weekly, nabura ang 2 daily, natira ang iba', () async {
    expect(await writer.rollUp(), 1);
    final all = await repo.all();
    final week = all.singleWhere((e) => e.scope == EpisodeScope.week);
    expect(week.day, '2026-09-28');
    expect(week.msgCount, 6);
    expect(week.topics.first, 'thesis');
    expect(week.summary, startsWith('Week of Sep 28 (2 days)'));
    expect(
      all.where((e) => e.scope == EpisodeScope.day).map((e) => e.day).toList(),
      ['2026-12-04', '2026-10-05'],
    );
  });

  test('rollUp ulit → walang bago', () async {
    await writer.rollUp();
    expect(await writer.rollUp(), 0);
  });

  test('catch-up → kasama ang roll-up', () async {
    await writer.catchUp();
    expect(await repo.byDay('2026-09-28', scope: EpisodeScope.week), isNotNull);
    expect(await repo.byDay('2026-09-29'), isNull);
  });

  test('OFF ang long-term memory → walang roll-up', () async {
    await settings.setLongTermMemory(false);
    expect(await writer.rollUp(), 0);
    expect(await repo.byDay('2026-09-29'), isNotNull);
  });

  test('weeksBetween: sakop ng saklaw (kahit sa gitna ng linggo)', () async {
    await writer.rollUp();
    expect((await repo.weeksBetween('2026-10-01', '2026-10-31')).map((e) => e.day).toList(), ['2026-09-28']);
    expect(await repo.weeksBetween('2026-11-01', '2026-11-30'), isEmpty);
  });

  test('burahin ang usapan ng linggong iyon → bura rin ang weekly', () async {
    await writer.rollUp();
    final conv = await db.insert(StorageConstants.conversationsTable, {
      'created_at': '2026-10-01T08:00:00.000',
      'updated_at': '2026-10-01T08:00:00.000',
    });
    await db.insert(StorageConstants.messagesTable, {
      'conversation_id': conv,
      'role': 'user',
      'content': 'thesis na naman',
      'created_at': '2026-10-01T08:00:00.000',
    });
    await history.deleteConversation(conv);
    expect(await repo.byDay('2026-09-28', scope: EpisodeScope.week), isNull);
    expect(await repo.byDay('2026-10-05'), isNotNull); // ibang linggo
  });

  test('clearAll (chat history) → lahat, kasama ang weekly', () async {
    await writer.rollUp();
    await history.clearAll();
    expect(await repo.count(), 0);
  });
}