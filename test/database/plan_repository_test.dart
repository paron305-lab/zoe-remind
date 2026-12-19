import 'dart:io';

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/repositories/plan_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';

/// Takbuhin:  flutter test test/database/plan_repository_test.dart
///
/// P2 (DB v17): plans table — kusang save, walang doble, OFF = walang save,
/// estado (P3), at paglilinis (7 araw / 100). Totoong SQLite sa PC
/// (sqflite_common_ffi), sariling temp folder.
void main() {
  // Miyerkules, Nov 25 2026, 10:00 AM.
  var now = DateTime(2026, 11, 25, 10, 0);
  final repo = PlanRepository(clock: () => now);
  late Database db;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('zoe_plans_');
    await databaseFactory.setDatabasesPath(dir.path);
    db = await ZoeDatabase.instance.database;
  });

  setUp(() async {
    now = DateTime(2026, 11, 25, 10, 0);
    await SettingsRepository().setLongTermMemory(true);
    await db.delete(StorageConstants.plansTable);
  });

  test('v17 (+ v18, v19, v20, v21, v22): may plans table', () async {
    expect(await db.getVersion(), 22);
    final cols = (await db.rawQuery('PRAGMA table_info(${StorageConstants.plansTable})'))
        .map((c) => c['name'] as String)
        .toSet();
    expect(cols, containsAll(['text', 'due_date', 'due_time', 'status', 'created_at', 'nudged_at']));
  });

  test('add → active / forDay', () async {
    final id = await repo.add('Gusto ko puntahan yung bagong store', day: DateTime(2026, 11, 26));
    expect(id, isNotNull);
    final active = await repo.active();
    expect(active.single.text, 'Gusto ko puntahan yung bagong store');
    expect(active.single.dueDate, '2026-11-26');
    expect(active.single.status, PlanStatus.pending);
    expect(await repo.forDay(DateTime(2026, 11, 26)), hasLength(1));
    expect(await repo.forDay(DateTime(2026, 11, 27)), isEmpty);
  });

  test('may oras → due_time', () async {
    await repo.add('Gusto kong mag-gym', day: DateTime(2026, 11, 26), time: const TimeOfDay(hour: 18, minute: 0));
    final p = (await repo.active()).single;
    expect(p.dueTime, '18:00');
    expect(p.time, const TimeOfDay(hour: 18, minute: 0));
  });

  test('parehong araw + parehong balak → walang doble', () async {
    final a = await repo.add('Kailangan kong mag-grocery', day: DateTime(2026, 11, 26));
    final b = await repo.add('kailangan kong mag grocery', day: DateTime(2026, 11, 26));
    expect(b, a);
    expect(await repo.active(), hasLength(1));
    // Ibang araw → hiwalay.
    await repo.add('Kailangan kong mag-grocery', day: DateTime(2026, 11, 28));
    expect(await repo.active(), hasLength(2));
  });

  test('OFF ang long-term memory → walang na-save', () async {
    await SettingsRepository().setLongTermMemory(false);
    expect(await repo.add('Pupunta ako sa mall', day: DateTime(2026, 11, 26)), isNull);
    expect(await repo.all(), isEmpty);
  });

  test('setStatus: nudged / snoozed → may nudged_at; done / dismissed → wala na sa active', () async {
    final a = (await repo.add('A', day: DateTime(2026, 11, 25)))!;
    final b = (await repo.add('B', day: DateTime(2026, 11, 25)))!;
    final c = (await repo.add('C', day: DateTime(2026, 11, 25)))!;
    await repo.setStatus(a, PlanStatus.nudged);
    await repo.setStatus(b, PlanStatus.done);
    await repo.setStatus(c, PlanStatus.snoozed);
    final active = await repo.active();
    expect(active.map((p) => p.text), ['A', 'C']);
    expect(active.first.nudgedAt, now);
    expect((await repo.getById(b))!.status, PlanStatus.done);
  });

  test('active: kasama ang kahapon (para sa "Kahapon sana…"), hindi ang mas luma', () async {
    await repo.add('Kahapon', day: DateTime(2026, 11, 24));
    await repo.add('Noong isang araw', day: DateTime(2026, 11, 23));
    expect((await repo.active()).map((p) => p.text), ['Kahapon']);
  });

  test('prune: nabubura 7 araw pagkatapos ng due', () async {
    await repo.add('Luma', day: DateTime(2026, 11, 10));
    await repo.add('Bago', day: DateTime(2026, 11, 26)); // nagpu-prune pagka-add
    expect((await repo.all()).map((p) => p.text), ['Bago']);
  });

  test('prune: hanggang ${PlanRepository.maxPlans} lang', () async {
    for (var i = 0; i < PlanRepository.maxPlans + 5; i++) {
      now = DateTime(2026, 11, 25, 10, 0).add(Duration(seconds: i));
      await repo.add('Balak item$i', day: DateTime(2026, 11, 26 + (i % 3)));
    }
    final all = await repo.all();
    expect(all, hasLength(PlanRepository.maxPlans));
    expect(all.first.text, 'Balak item${PlanRepository.maxPlans + 4}');
  });

  test('delete', () async {
    final id = (await repo.add('Burahin mo', day: DateTime(2026, 11, 26)))!;
    await repo.delete(id);
    expect(await repo.all(), isEmpty);
  });
}