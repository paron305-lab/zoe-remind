import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/memory_rules.dart';

/// Ang tanging nagbabasa / nagsusulat ng plans table (P2, v17).
///
///   Zoe Chat: "gusto ko puntahan yung bagong store bukas" → [add] (kusang save)
///   P3 nudge: [active] → [setStatus] (nudged / snoozed / done / dismissed)
///   P4: Context Pack ([active]) + Developer › Plans ([all], [delete])
///   "ano plano ko bukas?" → [forDay]
///
/// Kailangan ng ON na long-term memory para mag-save ([add] → null kapag OFF).
/// Hanggang [maxPlans]; nabubura [keepDays] araw pagkatapos ng due.
class PlanRepository {
  PlanRepository({SettingsRepository? settings, DateTime Function()? clock})
      : _settings = settings ?? SettingsRepository(),
        _clock = clock ?? DateTime.now;

  static const _table = StorageConstants.plansTable;

  /// Pinakamaraming plan na tinatago.
  static const maxPlans = 100;

  /// Ilang araw pagkatapos ng due bago burahin.
  static const keepDays = 7;

  static final changes = ValueNotifier<int>(0);

  final SettingsRepository _settings;
  final DateTime Function() _clock;

  static const _activeSql = "status IN ('pending', 'snoozed', 'nudged')";
  static const _order =
      'due_date, CASE WHEN due_time IS NULL THEN 1 ELSE 0 END, due_time, created_at, id';

  /// Bagong plan. null = OFF ang long-term memory (walang na-save).
  /// Walang doble: parehong araw + parehong balak (MemoryRules.sameMemory) →
  /// iyon na lang ang ina-update (bagong salita / oras) at ibinabalik ang id.
  Future<int?> add(String text, {required DateTime day, TimeOfDay? time}) async {
    if (!await _settings.isLongTermMemoryOn()) return null;
    final t = text.trim();
    if (t.isEmpty) return null;
    final db = await ZoeDatabase.instance.database;
    final now = _clock().toIso8601String();
    final dueDate = ZoeDate.key(day);
    final dueTime = time == null ? null : ZoeDate.timeKey(time);

    final same = await db.query(
      _table,
      columns: ['id', 'text'],
      where: 'due_date = ? AND $_activeSql',
      whereArgs: [dueDate],
    );
    for (final row in same) {
      if (!MemoryRules.sameMemory(row['text'] as String, t)) continue;
      final id = row['id'] as int;
      await db.update(
        _table,
        {'text': t, 'due_time': dueTime, 'status': PlanStatus.pending.name, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
      changes.value++;
      return id;
    }

    final id = await db.insert(_table, {
      'text': t,
      'due_date': dueDate,
      'due_time': dueTime,
      'status': PlanStatus.pending.name,
      'created_at': now,
      'updated_at': now,
    });
    await prune();
    changes.value++;
    return id;
  }

  /// Mga buhay na plan (pending / snoozed / nudged) mula kahapon pataas —
  /// pinakamalapit muna. (Kahapon: para sa "Kahapon sana…" ng P3.)
  Future<List<Plan>> active() async {
    final db = await ZoeDatabase.instance.database;
    final yesterday = ZoeDate.key(_plusDays(_clock(), -1));
    final rows = await db.query(
      _table,
      where: '$_activeSql AND due_date >= ?',
      whereArgs: [yesterday],
      orderBy: _order,
    );
    return rows.map(Plan.fromRow).toList();
  }

  /// Mga buhay na plan sa [day] ("ano plano ko bukas?").
  Future<List<Plan>> forDay(DateTime day) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _table,
      where: '$_activeSql AND due_date = ?',
      whereArgs: [ZoeDate.key(day)],
      orderBy: _order,
    );
    return rows.map(Plan.fromRow).toList();
  }

  /// Lahat (pinakabago muna) — para sa Developer › Plans.
  Future<List<Plan>> all() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, orderBy: 'created_at DESC, id DESC', limit: maxPlans);
    return rows.map(Plan.fromRow).toList();
  }

  Future<Plan?> getById(int id) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Plan.fromRow(rows.first);
  }

  /// Palitan ang estado. nudged / snoozed → itinatala rin ang oras ([Plan.nudgedAt]).
  Future<void> setStatus(int id, PlanStatus status) async {
    final db = await ZoeDatabase.instance.database;
    final now = _clock().toIso8601String();
    await db.update(
      _table,
      {
        'status': status.name,
        'updated_at': now,
        if (status == PlanStatus.nudged || status == PlanStatus.snoozed) 'nudged_at': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    changes.value++;
  }

  Future<void> delete(int id) async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    changes.value++;
  }

  /// Burahin ang lumang plan ([keepDays] araw pagkatapos ng due) at ang sobra
  /// sa [maxPlans] (pinakaluma muna).
  Future<void> prune() async {
    try {
      final db = await ZoeDatabase.instance.database;
      final cutoff = ZoeDate.key(_plusDays(_clock(), -keepDays));
      await db.delete(_table, where: 'due_date < ?', whereArgs: [cutoff]);
      await db.rawDelete(
        'DELETE FROM $_table WHERE id NOT IN '
        '(SELECT id FROM $_table ORDER BY created_at DESC, id DESC LIMIT $maxPlans)',
      );
    } catch (e) {
      debugPrint('Plan prune failed: $e');
    }
  }

  static DateTime _plusDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
}