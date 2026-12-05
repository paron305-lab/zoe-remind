import 'package:flutter/foundation.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/episode.dart';

/// Z4 — ang tanging nagbabasa / nagsusulat ng `episodes` (DB v20).
///
/// Walang desisyon dito (iyon ay nasa EpisodeWriter / EpisodeRules):
/// basa, sulat, bura lang. Isang row bawat (scope, day).
class EpisodeRepository {
  EpisodeRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _table = StorageConstants.episodesTable;

  /// Para sa Developer › 17 (nagbago ang mga episode).
  static final changes = ValueNotifier<int>(0);

  final DateTime Function() _clock;

  // ───────────────────────── Basa ─────────────────────────

  /// Lahat, pinakabagong araw muna. [withEmpty] = kasama ang walang buod.
  Future<List<Episode>> all({EpisodeScope? scope, bool withEmpty = true}) async {
    final db = await ZoeDatabase.instance.database;
    final where = <String>[
      if (scope != null) 'scope = ?',
      if (!withEmpty) "summary != ''",
    ];
    final rows = await db.query(
      _table,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: [if (scope != null) scope.name],
      orderBy: 'day DESC, scope ASC',
    );
    return [for (final r in rows) Episode.fromRow(r)];
  }

  /// Mga daily episode mula [fromDay] hanggang bago ang [toDay] ('yyyy-MM-dd').
  Future<List<Episode>> between(String fromDay, String toDay) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _table,
      where: "scope = 'day' AND day >= ? AND day < ?",
      whereArgs: [fromDay, toDay],
      orderBy: 'day ASC',
    );
    return [for (final r in rows) Episode.fromRow(r)];
  }

  /// Z4d: mga daily episode bago ang [day] ('yyyy-MM-dd'), luma muna.
  Future<List<Episode>> dailyBefore(String day) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _table,
      where: "scope = 'day' AND day < ?",
      whereArgs: [day],
      orderBy: 'day ASC',
    );
    return [for (final r in rows) Episode.fromRow(r)];
  }

  /// Z4d: mga weekly na may araw sa [fromDay] hanggang bago ang [toDay].
  /// (Ang day ng weekly = Lunes; sakop nito ang Lunes–Linggo.)
  Future<List<Episode>> weeksBetween(String fromDay, String toDay) async {
    final db = await ZoeDatabase.instance.database;
    final from = ZoeDate.parseKey(fromDay);
    final earliest = ZoeDate.key(DateTime(from.year, from.month, from.day - 6));
    final rows = await db.query(
      _table,
      where: "scope = 'week' AND day >= ? AND day < ?",
      whereArgs: [earliest, toDay],
      orderBy: 'day ASC',
    );
    return [for (final r in rows) Episode.fromRow(r)];
  }

  Future<Episode?> byDay(String day, {EpisodeScope scope = EpisodeScope.day}) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _table,
      where: 'scope = ? AND day = ?',
      whereArgs: [scope.name, day],
      limit: 1,
    );
    return rows.isEmpty ? null : Episode.fromRow(rows.first);
  }

  Future<int> count() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM $_table');
    return (rows.first['n'] as int?) ?? 0;
  }

  // ───────────────────────── Sulat ─────────────────────────

  /// Bago o palit (parehong scope + day). Ibinabalik ang id.
  /// (UPDATE muna, saka INSERT — hindi nagbabago ang id at created_at.)
  Future<int> upsert(Episode e) async {
    final db = await ZoeDatabase.instance.database;
    final now = _clock().toIso8601String();
    final row = {...e.toRow(), 'updated_at': now};
    final id = await db.transaction((txn) async {
      final old = await txn.query(
        _table,
        columns: ['id'],
        where: 'scope = ? AND day = ?',
        whereArgs: [e.scope.name, e.day],
        limit: 1,
      );
      if (old.isNotEmpty) {
        final id = old.first['id'] as int;
        await txn.update(_table, row, where: 'id = ?', whereArgs: [id]);
        return id;
      }
      return txn.insert(_table, {...row, 'created_at': now});
    });
    _changed();
    return id;
  }

  Future<void> setCheckedIn(int id, {bool value = true}) async {
    final db = await ZoeDatabase.instance.database;
    await db.update(_table, {'checked_in': value ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  Future<void> delete(int id) async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  /// Z4d: burahin ayon sa id (mga daily na na-roll up na).
  Future<void> deleteIds(Iterable<int> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final db = await ZoeDatabase.instance.database;
    final marks = List.filled(list.length, '?').join(', ');
    await db.delete(_table, where: 'id IN ($marks)', whereArgs: list);
    _changed();
  }

  /// Z4d: burahin ang weekly ng mga linggong ito (Lunes, 'yyyy-MM-dd').
  Future<void> deleteWeeks(Iterable<String> mondays) async {
    final list = mondays.toSet().toList();
    if (list.isEmpty) return;
    final db = await ZoeDatabase.instance.database;
    final marks = List.filled(list.length, '?').join(', ');
    await db.delete(_table, where: "scope = 'week' AND day IN ($marks)", whereArgs: list);
    _changed();
  }

  /// Burahin ang daily episode ng mga araw na ito.
  Future<void> deleteDays(Iterable<String> days) async {
    final list = days.toList();
    if (list.isEmpty) return;
    final db = await ZoeDatabase.instance.database;
    final marks = List.filled(list.length, '?').join(', ');
    await db.delete(_table, where: "scope = 'day' AND day IN ($marks)", whereArgs: list);
    _changed();
  }

  /// Burahin lahat (Developer › 17). Ang "Burahin lahat ng data" ay nasa
  /// WipeRepository; ang "Burahin ang chat history" ay nasa
  /// ChatHistoryRepository.
  Future<void> clear() async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table);
    _changed();
  }

  // ───────────────────────── Tulong ─────────────────────────

  static void _changed() => changes.value++;

  /// Para sa ChatHistoryRepository (nabura ang chat → nabura ang buod).
  static void notifyChanged() => _changed();
}