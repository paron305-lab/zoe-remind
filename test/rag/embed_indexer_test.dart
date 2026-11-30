import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/rag/embed_indexer.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Takbuhin:  flutter test test/rag/embed_indexer_test.dart
///
/// Z1b: kusang ginagawang vector ang notes / memories / reminders / tasks.
/// Totoong SQLite (ffi) + pekeng embedder (walang model sa PC).
void main() {
  const now = '2026-11-30T09:00:00.000';
  const model = 'me5-small-q8';

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final path = join(await databaseFactory.getDatabasesPath(), 'zoe.db');
    await databaseFactory.deleteDatabase(path);
  });

  /// Pekeng embedder: binibilang ang mga text na ini-embed.
  final embedded = <String>[];
  Future<List<Float32List>> fakeEmbed(List<String> texts) async {
    embedded.addAll(texts);
    return [for (final t in texts) Float32List.fromList([t.length.toDouble(), 1, 0])];
  }

  Future<int> run({bool Function()? pause}) =>
      EmbedIndexer().run(model: model, embed: fakeEmbed, shouldPause: pause);

  group('planFor (pure)', () {
    const a = EmbedItem(RetrievalSource.note, 1, 'Wifi', 'h1');
    const b = EmbedItem(RetrievalSource.task, 2, 'Task: Resume', 'h2');

    test('bago / nabago → embed; wala na → delete', () {
      final p = EmbedIndexer.planFor([a, b], {'note#1': 'luma', 'memory#7': 'x'}, {'note#1', 'memory#7'});
      expect(p.toEmbed.map((e) => e.key), ['note#1', 'task#2']);
      expect(p.toDelete, ['memory#7']);
      expect(p.total, 2);
    });

    test('pareho ang hash → walang gagawin', () {
      final p = EmbedIndexer.planFor([a], {'note#1': 'h1'}, {'note#1'});
      expect(p.isEmpty, isTrue);
    });
  });

  test('itemsOf: walang laman ay hindi kasama; reminder may label', () {
    final items = EmbedIndexer.itemsOf([
      RetrievalDoc(source: RetrievalSource.note, id: 1, title: '', text: '', updatedAt: DateTime(2026)),
      RetrievalDoc(source: RetrievalSource.reminder, id: 2, title: 'Dentist', text: '', updatedAt: DateTime(2026)),
    ]);
    expect(items.map((i) => i.text), ['Reminder: Dentist']);
    expect(items.single.hash, EmbedIndexer.hashOf('Reminder: Dentist'));
  });

  test('unang sync → lahat ng item may vector', () async {
    final db = await ZoeDatabase.instance.database;
    await db.insert(StorageConstants.notesTable,
        {'title': 'Wifi bahay', 'content': 'ZoeHome / pass 1234', 'created_at': now, 'updated_at': now});
    await db.insert(StorageConstants.notesTable,
        {'title': 'Passport', 'content': 'nasa drawer', 'created_at': now, 'updated_at': now});
    await db.insert(StorageConstants.memoriesTable,
        {'content': 'Allergic ako sa hipon', 'created_at': now, 'updated_at': now});
    await db.insert(StorageConstants.remindersTable, {
      'title': 'Dentist appointment',
      'date': '2026-12-03',
      'time': '15:00',
      'created_at': now,
      'updated_at': now,
    });
    await db.insert(StorageConstants.tasksTable, {'title': 'Ayusin ang resume', 'created_at': now});

    embedded.clear();
    expect(await run(), 5);
    expect(await VectorStore.instance.count(model: model), 5);
    expect(embedded, contains('Wifi bahay. ZoeHome / pass 1234'));
    expect(embedded, contains('Task: Ayusin ang resume'));
  });

  test('walang nagbago → walang ini-embed ulit', () async {
    embedded.clear();
    expect(await run(), 0);
    expect(embedded, isEmpty);
  });

  test('na-edit ang isang note → iyon lang ang ini-embed ulit', () async {
    final db = await ZoeDatabase.instance.database;
    await db.update(StorageConstants.notesTable, {'content': 'nasa drawer ng aparador'},
        where: 'title = ?', whereArgs: ['Passport']);
    embedded.clear();
    expect(await run(), 1);
    expect(embedded, ['Passport. nasa drawer ng aparador']);
  });

  test('binura ang item → nabubura rin ang vector', () async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(StorageConstants.memoriesTable);
    await run();
    final keys = await VectorStore.instance.keys();
    expect(keys.any((k) => k.startsWith('memory#')), isFalse);
    expect(await VectorStore.instance.count(model: model), 4);
  });

  test('shouldPause (hal. nagsasalita si Qwen) → humihinto, itutuloy sa susunod', () async {
    final db = await ZoeDatabase.instance.database;
    for (var i = 0; i < 12; i++) {
      await db.insert(StorageConstants.notesTable,
          {'title': 'Note $i', 'content': 'laman $i', 'created_at': now, 'updated_at': now});
    }
    var batches = 0;
    final first = await run(pause: () => batches++ >= 1); // isang batch lang
    expect(first, EmbedIndexer.batchSize);
    final rest = await run();
    expect(rest, 12 - EmbedIndexer.batchSize);
    expect(await VectorStore.instance.count(model: model), 16);
  });
}