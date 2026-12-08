import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';

/// ZoeHope H1 — ang tanging nagbabasa / nagsusulat ng `hope_seen` (DB v21).
///
/// Mga linyang nakita na ng user bawat slot (section/slot/lang), para hindi
/// maulit agad. Hanggang [keepPerSlot] bawat slot; ang pinakaluma ang
/// nabubura. Kasama sa "Burahin lahat".
class HopeSeenRepository implements HopeSeenStore {
  HopeSeenRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _table = StorageConstants.hopeSeenTable;

  /// Ilang huling linya bawat slot ang tinatandaan.
  static const keepPerSlot = 30;

  final DateTime Function() _clock;

  @override
  Future<Map<String, DateTime>> recent(String seenKey) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _table,
      columns: ['uid', 'seen_at'],
      where: 'slot_key = ?',
      whereArgs: [seenKey],
    );
    return {
      for (final r in rows) r['uid'] as String: DateTime.parse(r['seen_at'] as String),
    };
  }

  @override
  Future<void> mark(String seenKey, String uid) async {
    final db = await ZoeDatabase.instance.database;
    await db.transaction((txn) async {
      await txn.rawInsert(
        'INSERT OR REPLACE INTO $_table (slot_key, uid, seen_at) VALUES (?, ?, ?)',
        [seenKey, uid, _clock().toIso8601String()],
      );
      await txn.rawDelete(
        'DELETE FROM $_table WHERE slot_key = ? AND id NOT IN ('
        'SELECT id FROM $_table WHERE slot_key = ? ORDER BY seen_at DESC, id DESC LIMIT ?)',
        [seenKey, seenKey, keepPerSlot],
      );
    });
  }

  /// Bilang ng lahat (Developer card).
  Future<int> count() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM $_table');
    return (rows.first['n'] as int?) ?? 0;
  }

  /// Developer › "Burahin ang nakita" (para makita ulit lahat).
  Future<void> clear() async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table);
  }
}