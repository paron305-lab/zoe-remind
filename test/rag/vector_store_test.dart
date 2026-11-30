import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Takbuhin:  flutter test test/rag/vector_store_test.dart
///
/// Z1b: `embeddings` table (DB v18). Totoong SQLite (sqflite_common_ffi sa PC),
/// bagong zoe.db — hindi ginagalaw ang database sa phone.
void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final path = join(await databaseFactory.getDatabasesPath(), 'zoe.db');
    await databaseFactory.deleteDatabase(path);
  });

  Float32List v(List<double> xs) => Float32List.fromList(xs);
  const model = 'me5-small-q8';

  test('encode / decode — pareho ang numero', () {
    final a = v([0.5, -0.25, 1.0, 0.125]);
    final b = VectorStore.decode(VectorStore.encode(a));
    expect(b, a);
    expect(VectorStore.encode(a).lengthInBytes, 16);
  });

  test('upsert → hashes / keys / count / all', () async {
    final store = VectorStore();
    await store.upsertAll(model, [
      (RetrievalSource.note, 1, v([1, 0, 0]), 'h1'),
      (RetrievalSource.memory, 2, v([0, 1, 0]), 'h2'),
      (RetrievalSource.task, 3, v([0, 0, 1]), 'h3'),
    ]);
    expect(await store.hashes(model), {'note#1': 'h1', 'memory#2': 'h2', 'task#3': 'h3'});
    expect(await store.keys(), {'note#1', 'memory#2', 'task#3'});
    expect(await store.count(model: model), 3);
    final all = await store.all(model);
    expect(all.map((e) => e.key).toSet(), {'note#1', 'memory#2', 'task#3'});
    expect(all.firstWhere((e) => e.key == 'memory#2').vec, v([0, 1, 0]));
  });

  test('palit (parehong key) → bagong vector + hash, hindi dumarami', () async {
    final store = VectorStore();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await store.upsertAll(model, [(RetrievalSource.note, 1, v([0.6, 0.8, 0]), 'h1b')]);
    expect(await store.count(model: model), 3);
    expect((await store.hashes(model))['note#1'], 'h1b');
    final all = await store.all(model);
    expect(all.firstWhere((e) => e.key == 'note#1').vec, v([0.6, 0.8, 0]));
  });

  test('ibang model → wala sa hashes / all ng e5', () async {
    final store = VectorStore();
    await store.upsertAll('lumang-model', [(RetrievalSource.reminder, 9, v([1, 1, 0]), 'x')]);
    expect((await store.hashes(model)).containsKey('reminder#9'), isFalse);
    expect((await store.all(model)).any((e) => e.key == 'reminder#9'), isFalse);
    expect(await store.keys(), contains('reminder#9'));
  });

  test('delete → nawawala (at nare-refresh ang cache)', () async {
    final store = VectorStore();
    expect((await store.all(model)).length, 3);
    await store.deleteKeys(['task#3', 'reminder#9', 'sira']);
    expect(await store.keys(), {'note#1', 'memory#2'});
    expect((await store.all(model)).length, 2);
  });

  test('clear → 0', () async {
    final store = VectorStore();
    await store.clear();
    expect(await store.count(), 0);
    expect(await store.all(model), isEmpty);
  });
}