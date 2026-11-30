import 'package:flutter/foundation.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/bank_example.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Z3 — ang tanging nagbabasa / nagsusulat ng `example_bank` (DB v19).
///
/// Walang desisyon dito (iyon ay nasa ExampleBank): basa, sulat, bura lang.
/// Hanggang [maxRows]; kapag puno, nabubura ang pinakamahina tapos ang
/// pinakaluma ([trim]).
class ExampleRepository {
  ExampleRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _table = StorageConstants.exampleBankTable;

  /// Pinakamaraming halimbawang tinatago (hindi kasama ang seeds).
  static const maxRows = 200;

  /// Para sa Developer › 16 (nagbago ang bank).
  static final changes = ValueNotifier<int>(0);

  final DateTime Function() _clock;

  static String normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  // ───────────────────────── Basa ─────────────────────────

  /// Lahat ng halimbawa, pinakamalakas muna.
  Future<List<BankExample>> all() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, orderBy: 'score DESC, updated_at DESC, id DESC');
    return [for (final r in rows) _from(r)];
  }

  Future<int> count() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM $_table');
    return (rows.first['n'] as int?) ?? 0;
  }

  /// Halimbawang may parehong sagot (hindi pinapansin ang laki ng titik /
  /// espasyo). null = wala.
  Future<BankExample?> byReply(String reply) async {
    final key = normalize(reply);
    if (key.isEmpty) return null;
    for (final e in await all()) {
      if (normalize(e.reply) == key) return e;
    }
    return null;
  }

  // ───────────────────────── Sulat ─────────────────────────

  /// Bagong halimbawa. Ibinabalik ang id.
  Future<int> insert(BankExample e) async {
    final db = await ZoeDatabase.instance.database;
    final now = _clock().toIso8601String();
    final id = await db.insert(_table, {
      'user_text': e.userText,
      'reply': e.reply,
      'facts': e.facts,
      'lang': e.lang,
      'source': e.source.name,
      'score': e.score,
      'vec': e.vec == null ? null : VectorStore.encode(e.vec!),
      'model': e.model,
      'created_at': now,
      'updated_at': now,
    });
    await trim();
    _changed();
    return id;
  }

  /// Bagong score (at source kapag [source] != null).
  Future<void> setScore(int id, double score, {BankSource? source}) async {
    final db = await ZoeDatabase.instance.database;
    await db.update(
      _table,
      {
        'score': score,
        if (source != null) 'source': source.name,
        'updated_at': _clock().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    _changed();
  }

  /// Vector ng user_text (bago / nagpalit ng model). Hindi binabago ang
  /// updated_at (hindi ito bagong gamit).
  Future<void> setVector(int id, Float32List vec, String model) async {
    final db = await ZoeDatabase.instance.database;
    await db.update(
      _table,
      {'vec': VectorStore.encode(vec), 'model': model},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  /// Burahin lahat (Developer › 16). Ang "Burahin lahat ng data" ay nasa
  /// WipeRepository.
  Future<void> clear() async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table);
    _changed();
  }

  /// Higit sa [maxRows] → bura ang pinakamahina, tapos ang pinakaluma.
  Future<void> trim() async {
    final db = await ZoeDatabase.instance.database;
    await db.rawDelete('''
      DELETE FROM $_table WHERE id IN (
        SELECT id FROM $_table
        ORDER BY score DESC, updated_at DESC, id DESC
        LIMIT -1 OFFSET ?
      )
    ''', [maxRows]);
  }

  // ───────────────────────── Tulong ─────────────────────────

  void _changed() => changes.value++;

  static BankExample _from(Map<String, Object?> r) {
    final blob = r['vec'];
    return BankExample(
      id: r['id'] as int,
      userText: r['user_text'] as String,
      reply: r['reply'] as String,
      facts: (r['facts'] as String?) ?? '',
      lang: (r['lang'] as String?) ?? 'taglish',
      source: BankSource.from(r['source'] as String?),
      score: (r['score'] as num?)?.toDouble() ?? 1,
      vec: blob is Uint8List && blob.isNotEmpty ? VectorStore.decode(blob) : null,
      model: r['model'] as String?,
      createdAt: DateTime.tryParse((r['created_at'] as String?) ?? ''),
      updatedAt: DateTime.tryParse((r['updated_at'] as String?) ?? ''),
    );
  }
}