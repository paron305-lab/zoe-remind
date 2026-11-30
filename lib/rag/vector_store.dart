import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/rag/rag_models.dart';

/// Isang naka-save na vector.
class VectorEntry {
  const VectorEntry(this.kind, this.id, this.vec);

  final RetrievalSource kind;
  final int id;
  final Float32List vec;

  String get key => VectorStore.keyOf(kind, id);
}

/// Z1b — ang `embeddings` table (DB v18): isang vector bawat note / memory /
/// reminder / task.
///
/// Ang [all] ay naka-cache sa RAM (384 × 4 bytes ≈ 1.5 KB bawat item →
/// 2,000 items ≈ 3 MB). Bago gamitin, tinitingnan kung may nagbago
/// (bilang + pinakabagong updated_at) — kaya pagkatapos ng "Burahin lahat"
/// o bagong vector, kusang binabasa ulit. Walang kailangang i-reset sa labas.
class VectorStore {
  VectorStore();
  static final instance = VectorStore();

  static const _table = StorageConstants.embeddingsTable;

  String? _cacheModel;
  String? _cacheSig;
  List<VectorEntry> _cache = const [];

  /// 'note#5' — pareho ng RagLearning.keyOf.
  static String keyOf(RetrievalSource kind, int id) => '${kind.name}#$id';

  static RetrievalSource? kindOf(String name) =>
      RetrievalSource.values.where((k) => k.name == name).firstOrNull;

  // ───────────────────────── Bytes ─────────────────────────

  static Uint8List encode(Float32List v) {
    final bytes = ByteData(v.length * 4);
    for (var i = 0; i < v.length; i++) {
      bytes.setFloat32(i * 4, v[i], Endian.little);
    }
    return bytes.buffer.asUint8List();
  }

  static Float32List decode(Uint8List b) {
    final data = ByteData.sublistView(b);
    final out = Float32List(b.lengthInBytes ~/ 4);
    for (var i = 0; i < out.length; i++) {
      out[i] = data.getFloat32(i * 4, Endian.little);
    }
    return out;
  }

  // ───────────────────────── Basa ─────────────────────────

  /// 'note#5' → text_hash ng naka-save (para malaman kung ano ang bago /
  /// nabago). Kasama ang model: ibang model = parang wala.
  Future<Map<String, String>> hashes(String model) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _table,
      columns: ['kind', 'item_id', 'text_hash'],
      where: 'model = ?',
      whereArgs: [model],
    );
    return {
      for (final r in rows) '${r['kind']}#${r['item_id']}': r['text_hash'] as String,
    };
  }

  /// Lahat ng key (kahit anong model) — para mabura ang wala nang item.
  Future<Set<String>> keys() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, columns: ['kind', 'item_id']);
    return {for (final r in rows) '${r['kind']}#${r['item_id']}'};
  }

  Future<int> count({String? model}) async {
    final db = await ZoeDatabase.instance.database;
    final rows = model == null
        ? await db.rawQuery('SELECT COUNT(*) AS n FROM $_table')
        : await db.rawQuery('SELECT COUNT(*) AS n FROM $_table WHERE model = ?', [model]);
    return (rows.first['n'] as int?) ?? 0;
  }

  /// Lahat ng vector ng [model] (naka-cache).
  Future<List<VectorEntry>> all(String model) async {
    final db = await ZoeDatabase.instance.database;
    final sigRows = await db.rawQuery(
      'SELECT COUNT(*) AS n, MAX(updated_at) AS u FROM $_table WHERE model = ?',
      [model],
    );
    final sig = '${sigRows.first['n']}|${sigRows.first['u']}';
    if (_cacheModel == model && _cacheSig == sig) return _cache;

    final rows = await db.query(
      _table,
      columns: ['kind', 'item_id', 'vec'],
      where: 'model = ?',
      whereArgs: [model],
    );
    final out = <VectorEntry>[];
    for (final r in rows) {
      final kind = kindOf(r['kind'] as String);
      final blob = r['vec'];
      if (kind == null || blob is! Uint8List) continue;
      out.add(VectorEntry(kind, r['item_id'] as int, decode(blob)));
    }
    _cacheModel = model;
    _cacheSig = sig;
    _cache = List.unmodifiable(out);
    return _cache;
  }

  // ───────────────────────── Sulat ─────────────────────────

  /// Bago o palit (isang transaction para sa buong batch).
  Future<void> upsertAll(
    String model,
    List<(RetrievalSource kind, int id, Float32List vec, String hash)> items,
  ) async {
    if (items.isEmpty) return;
    final db = await ZoeDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final (kind, id, vec, hash) in items) {
        batch.insert(
          _table,
          {
            'kind': kind.name,
            'item_id': id,
            'model': model,
            'dims': vec.length,
            'vec': encode(vec),
            'text_hash': hash,
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Burahin ang mga key ('note#5').
  Future<void> deleteKeys(Iterable<String> keys) async {
    final list = keys.toList();
    if (list.isEmpty) return;
    final db = await ZoeDatabase.instance.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final k in list) {
        final i = k.indexOf('#');
        if (i <= 0) continue;
        batch.delete(
          _table,
          where: 'kind = ? AND item_id = ?',
          whereArgs: [k.substring(0, i), int.tryParse(k.substring(i + 1)) ?? -1],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Developer › "Burahin ang vectors" (gagawin ulit sa susunod na sync).
  Future<void> clear() async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table);
  }
}