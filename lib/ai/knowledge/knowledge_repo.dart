import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_alias.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_memory_index.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_search.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_spell.dart';

/// H6b — Zoe Knowledge (`assets/zoe_knowledge.db`, read-only).
///
///   • [open]: kinokopya ang db mula sa assets papunta sa phone kapag wala pa o
///     kapag iba na ang version (assets/zoe_knowledge_meta.json), saka binubuksan
///     nang read-only (gaya ng HopeRepo).
///   • [search]: FTS4 MATCH → matchinfo → [KnowledgeSearch.score] + bonus ng
///     type → pinakamataas muna. [KnowledgeHit.sure] = ipapakita sa chat.
///     H6+0: ang entry na may kaparehong tanong ang laging una.
///   • [byTopic]: follow-up ("eh bakit?" → `why` ng parehong topic).
///   • Walang FTS4 ("no such module: fts4" — SQLite ng `flutter test` sa
///     Windows) → [KnowledgeMemoryIndex] (parehong iskor, sa memory).
///
/// Walang user data dito — hindi kasama sa "Burahin lahat".
class KnowledgeRepo {
  KnowledgeRepo({String? dbPath, @visibleForTesting bool forceMemory = false})
      : _dbPath = dbPath,
        _fts = forceMemory ? false : null;

  static final instance = KnowledgeRepo();

  static const asset = 'assets/zoe_knowledge.db';
  static const metaAsset = 'assets/zoe_knowledge_meta.json';
  static const fileName = 'zoe_knowledge.db';

  /// Dapat tugma sa SCHEMA ng tool/knowledge/build_knowledge_db.py.
  static const schema = 1;

  /// Pinakamaraming row na binabasa ang matchinfo bawat tanong. H6+0: 3000 → 12000 —
  /// ayon sa id ang putol, kaya hindi umaabot sa te… / wh… ang tanong na may
  /// malawak na salita ("which country uses the .jp domain?").
  static const maxCandidates = 12000;

  /// Ilang row ang tinitingnan kung may kaparehong tanong (H6+0).
  static const maxExact = 400;

  /// Mga column ng `entries` (para sa test na tumitingin kung tugma ang db).
  static const entryColumns = [
    'id', 'uid', 'subject', 'pack', 'topic', 'type', 'a_en', 'a_tl', 'more_en', 'more_tl',
    'keywords', 'questions', 'years', 'src', 'as_of', 'status',
  ];

  final String? _dbPath;
  Future<Database>? _opening;

  /// true = FTS4; false = walang FTS4 → [KnowledgeMemoryIndex]; null = hindi pa alam.
  bool? _fts;
  bool? get usesFts => _fts;
  KnowledgeMemoryIndex? _memory;
  Map<String, KnowledgeSource>? _sources;

  /// Huling error sa pagbukas / paghahanap (Developer › 23).
  String? openError;

  /// 'kinopya (bago, v…)', 'kinopya (v… → v…)', 'pareho (v…)', 'path (test)'.
  String openNote = '';

  Future<Database> get database => _opening ??= _open();

  Future<void> open() async {
    await database;
  }

  Future<Database> _open() async {
    try {
      final custom = _dbPath;
      if (custom != null) {
        openNote = 'path (test)';
        return await openDatabase(custom, readOnly: true, singleInstance: false);
      }
      final path = join(await getDatabasesPath(), fileName);
      await _copyIfNeeded(path);
      return await openDatabase(path, readOnly: true);
    } catch (e) {
      openError = '$e';
      _opening = null; // subukan ulit sa susunod
      rethrow;
    }
  }

  Future<void> _copyIfNeeded(String path) async {
    final meta = jsonDecode(await rootBundle.loadString(metaAsset)) as Map<String, dynamic>;
    final want = '${meta['version']}';
    final file = File(path);
    String? have;
    if (await file.exists()) {
      try {
        final old = await openDatabase(path, readOnly: true, singleInstance: false);
        try {
          final rows = await old.query('meta', where: 'key = ?', whereArgs: ['version']);
          have = rows.isEmpty ? null : rows.first['value'] as String?;
        } finally {
          await old.close();
        }
      } catch (e) {
        debugPrint('zoe_knowledge.db sira / luma, kokopyahin ulit: $e');
      }
    }
    if (have == want) {
      openNote = 'pareho (v$want)';
      return;
    }
    await Directory(dirname(path)).create(recursive: true);
    final data = await rootBundle.load(asset);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final tmp = File('$path.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    if (await file.exists()) await file.delete();
    await tmp.rename(path);
    openNote = have == null ? 'kinopya (bago, v$want)' : 'kinopya (v$have → v$want)';
  }

  /// Mga nahanap para sa [ask], pinakamataas muna (hanggang [limit]).
  /// Pumalya ang db → walang laman (hindi nagta-throw; tingnan ang [openError]).
  Future<List<KnowledgeHit>> search(KnowledgeAsk ask, {int limit = 5}) async {
    // chat-1: "ng o nang?" → diretso sa entry (stopword ang paksa).
    final alias = KnowledgeAlias.uidOf(ask.text);
    if (alias != null) {
      final item = await byUid(alias);
      if (item != null) {
        return [
          KnowledgeHit(item: item, score: 100, coverage: 1, strong: 1, matched: 1, groups: 1, typeMatch: true, sure: true, exact: true),
        ];
      }
    }
    final q = KnowledgeSearch.build(ask);
    if (q.isEmpty) return const [];
    try {
      final rows = await _match(q);
      if (rows.isEmpty) return const [];
      final scored = <(int, KnowledgeScore)>[
        for (final (id, mi) in rows) (id, KnowledgeSearch.score(mi, q)),
      ];
      // Kunin ang pinakamataas (bago ang bonus ng type) — sapat na ang 40 para sa bonus.
      // H6+5: kasama ang coverage sa pagpili, kung hindi ay naiiwan ang tamang bansa sa
      // "anong number tatawagan pag emergency sa dubai" (57 entry na halos magkakapareho).
      final early = {for (final (id, s) in scored) id: KnowledgeSearch.rank(s.score, s.coverage, 0)};
      scored.sort((a, b) => early[b.$1]!.compareTo(early[a.$1]!));
      final exact = await _exact([ask.text, ask.query, ...KnowledgeSearch.plainForms(ask.query)], [for (final s in scored.take(maxExact)) s.$1]);
      final top = [
        ...scored.take(40),
        for (final s in scored.skip(40).take(maxExact)) if (exact.contains(s.$1)) s,
      ];
      final items = await _items([for (final t in top) t.$1]);
      // "ano ang Tagalog ng give up?" — stopword ang "give up" kaya "tagalog" lang ang natira.
      final translateOnly = KnowledgeSearch.onlyLanguageName(q);
      bool unnamed(String uid) => KnowledgeSearch.unnamedScope(uid, ask.text);
      final ranked = <(KnowledgeItem, KnowledgeScore, double, double)>[];
      final tooNarrow = <int>{}; // Polish 2b: mas tiyak kaysa sa tinanong
      for (final (id, s) in top) {
        final item = items[id];
        if (item == null) continue;
        final bonus = KnowledgeSearch.typeScore(q.type, item.type);
        // H6+4: "paano mag-sort ng list" ≠ Python; "emergency number" ≠ isang piling bansa.
        // H6+5: "bakit lumulutang ang yelo" ≠ bokabularyo.
        final narrow = !exact.contains(id) &&
            ((item.type == 'who' || q.type == 'who') &&
                    !KnowledgeSearch.namesWhole(q, [...item.questions, ...item.keywords]) ||
                item.type != 'who' && KnowledgeSearch.tooSpecific(q, [...item.questions, ...item.keywords]));
        if (narrow) tooNarrow.add(id);
        final scope = KnowledgeSearch.scopeFactor(item.uid, ask.text) * (narrow ? KnowledgeSearch.specificFactor : 1);
        ranked.add((item, s, bonus, KnowledgeSearch.rank(s.score, s.coverage, bonus) * scope));
      }
      ranked.sort((a, b) {
        // H6+0: kaparehong tanong muna ("what is a wolf?" → wolves, hindi "plural of wolf").
        final ea = exact.contains(a.$1.id), eb = exact.contains(b.$1.id);
        if (ea != eb) return ea ? -1 : 1;
        final c = b.$4.compareTo(a.$4);
        return c != 0 ? c : a.$1.uid.compareTo(b.$1.uid);
      });
      final hits = <KnowledgeHit>[];
      for (var i = 0; i < ranked.length && i < limit; i++) {
        final (item, s, bonus, r) = ranked[i];
        var next = i + 1 < ranked.length ? ranked[i + 1] : null;
        // H6d-1: "sino si Lapu-Lapu?" — ang kapangalang lugar (Lapu-Lapu City, Rizal, Quezon…)
        // ay hindi kalaban ng sagot tungkol sa TAO. Kapag "sino" ang tanong at "who" ang una,
        // ang ibang "who" lang ang tinitingnan para sa lamang.
        if (i == 0 && q.type == 'who' && item.type == 'who') {
          next = null;
          for (var j = 1; j < ranked.length; j++) {
            if (ranked[j].$1.type == 'who') {
              next = ranked[j];
              break;
            }
          }
        }
        // "sure" lang ang una, at kapag malinaw ang lamang sa pangalawa.
        // Kaparehong tanong (at iisa lang ang ganoon) → sure na, maliban kung personal.
        final same = exact.contains(item.id);
        final sure = i == 0 &&
            (same || !translateOnly) &&
            (same || !unnamed(item.uid)) &&
            (same || !tooNarrow.contains(item.id)) &&
            (same && exact.length == 1 && !ask.personal ||
                KnowledgeSearch.isSure(r, s.coverage,
                        groups: s.groups, strong: s.strong, strict: ask.strict, personal: ask.personal) &&
                    KnowledgeSearch.clearWinner(r, s.coverage, next?.$4, next?.$2.coverage));
        hits.add(KnowledgeHit(
          item: item,
          score: r,
          coverage: s.coverage,
          strong: s.strong,
          matched: s.matched,
          groups: s.groups,
          typeMatch: bonus >= KnowledgeSearch.typeBonus,
          sure: sure,
          exact: same,
        ));
      }
      return hits.take(limit).toList();
    } catch (e) {
      openError = '$e';
      debugPrint('KnowledgeRepo.search: $e');
      return const [];
    }
  }

  /// (docid, matchinfo 'pcnalx') ng mga tumama — FTS4, o sa memory kapag walang FTS4.
  Future<List<(int, Uint8List)>> _match(KnowledgeQuery q) async {
    final db = await database;
    if (_fts != false) {
      try {
        final rows = await db.rawQuery(
          "SELECT docid, matchinfo(entries_fts, 'pcnalx') AS mi FROM entries_fts "
          'WHERE entries_fts MATCH ? LIMIT $maxCandidates',
          [q.match],
        );
        _fts = true;
        return [
          for (final r in rows)
            if (r['mi'] case final Uint8List mi) (r['docid']! as int, mi),
        ];
      } catch (e) {
        if (_fts == true || !'$e'.contains('no such module')) rethrow;
        debugPrint('KnowledgeRepo: walang FTS4 → sa memory na lang ($e)');
        _fts = false;
      }
    }
    final index = _memory ??= KnowledgeMemoryIndex.build(await db.query(
      'entries',
      columns: ['id', 'questions', 'keywords', 'topic', 'a_en', 'a_tl'],
    ));
    return index.match(q, limit: maxCandidates);
  }

  /// H6+0: alin sa [ids] ang may tanong na kapareho ng [asked]. Mas malawak kaysa
  /// sa 40 na nira-rank: sa "ano ang ginagawa ng Ctrl+O?" pare-pareho ang iskor ng
  /// lahat ng "Ctrl+…" kaya puwedeng nasa ibaba ang tama.
  Future<Set<int>> _exact(List<String> asked, List<int> ids) async {
    if (ids.isEmpty) return const {};
    final memory = _memory;
    if (memory != null) return KnowledgeSearch.exactIds(asked, memory.questionsOf(ids));
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT id, questions FROM entries WHERE id IN (${List.filled(ids.length, '?').join(',')})',
      ids,
    );
    return KnowledgeSearch.exactIds(asked, {
      for (final r in rows) r['id']! as int: '${r['questions'] ?? ''}',
    });
  }

  Future<Map<int, KnowledgeItem>> _items(List<int> ids) async {
    if (ids.isEmpty) return const {};
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM entries WHERE id IN (${List.filled(ids.length, '?').join(',')})',
      ids,
    );
    return {for (final r in rows) r['id']! as int: KnowledgeItem.fromRow(r)};
  }

  /// Polish 2b: mga entry ayon sa row id (para sa KnowledgeVectors). Pumalya → wala.
  Future<Map<int, KnowledgeItem>> byIds(List<int> ids) async {
    try {
      return await _items(ids);
    } catch (e) {
      debugPrint('KnowledgeRepo.byIds: $e');
      return const {};
    }
  }

  /// Follow-up: ang [type] ng [topic] ("eh bakit?" → why). null = wala.
  Future<KnowledgeItem?> byTopic(String topic, String type) async {
    try {
      final db = await database;
      final rows = await db.query('entries', where: 'topic = ? AND type = ?', whereArgs: [topic, type], limit: 1);
      return rows.isEmpty ? null : KnowledgeItem.fromRow(rows.first);
    } catch (e) {
      debugPrint('KnowledgeRepo.byTopic: $e');
      return null;
    }
  }

  Future<KnowledgeSpell?>? _spell;

  /// Polish 2: diksyunaryo para sa maling baybay (mga salita sa tanong ng db).
  /// Ginagawa lang sa unang tanong na walang nahanap; pagkatapos ay naka-cache.
  Future<KnowledgeSpell?> spell() => _spell ??= () async {
        try {
          final db = await database;
          final rows = await db.query('entries', columns: ['questions']);
          return KnowledgeSpell.from([for (final r in rows) '${r['questions']}']);
        } catch (e) {
          debugPrint('KnowledgeRepo.spell: $e');
          return null;
        }
      }();

  /// Ang entry na may [uid], o null.
  Future<KnowledgeItem?> byUid(String uid) async {
    try {
      final db = await database;
      final rows = await db.query('entries', where: 'uid = ?', whereArgs: [uid], limit: 1);
      return rows.isEmpty ? null : KnowledgeItem.fromRow(rows.first);
    } catch (e) {
      debugPrint('KnowledgeRepo.byUid: $e');
      return null;
    }
  }

  /// Lahat ng source (naka-cache).
  Future<Map<String, KnowledgeSource>> sources() async {
    final cached = _sources;
    if (cached != null) return cached;
    try {
      final db = await database;
      final rows = await db.query('sources');
      return _sources = {for (final r in rows) r['id']! as String: KnowledgeSource.fromRow(r)};
    } catch (e) {
      debugPrint('KnowledgeRepo.sources: $e');
      return const {};
    }
  }

  /// Version ng db (meta), o '' kapag hindi mabuksan.
  Future<String> version() async {
    try {
      final db = await database;
      final rows = await db.query('meta', where: 'key = ?', whereArgs: ['version']);
      return rows.isEmpty ? '' : '${rows.first['value']}';
    } catch (_) {
      return '';
    }
  }

  /// Para sa Developer › 23.
  Future<KnowledgeDbStatus> status() async {
    try {
      final db = await database;
      final meta = {
        for (final r in await db.query('meta')) '${r['key']}': '${r['value']}',
      };
      String fts;
      if (_fts == false) {
        fts = 'memory (walang FTS4 — ${(await _match(KnowledgeSearch.buildTerms(['what']))).length} "what*")';
      } else {
        try {
          final r = await db.rawQuery("SELECT COUNT(*) AS n FROM entries_fts WHERE entries_fts MATCH 'what*'");
          fts = 'ok (${r.first['n']} "what*")';
        } catch (e) {
          if ('$e'.contains('no such module')) {
            _fts = false;
            fts = 'memory (walang FTS4 — ${(await _match(KnowledgeSearch.buildTerms(['what']))).length} "what*")';
          } else {
            fts = 'wala ($e)';
          }
        }
      }
      Map<String, int> bySubject = const {};
      try {
        bySubject = (jsonDecode(meta['by_subject'] ?? '{}') as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toInt()));
      } catch (_) {}
      int? size;
      try {
        size = await File(db.path).length();
      } catch (_) {}
      return KnowledgeDbStatus(
        ok: true,
        version: meta['version'] ?? '?',
        count: int.tryParse(meta['count'] ?? '') ?? 0,
        schema: meta['schema'] ?? '?',
        builtAt: meta['built_at'] ?? '?',
        cutoff: meta['cutoff'] ?? '',
        bySubject: bySubject,
        sizeBytes: size,
        fts: fts,
        note: openNote,
      );
    } catch (e) {
      return KnowledgeDbStatus(ok: false, error: '$e', note: openNote);
    }
  }

  Future<void> close() async {
    final f = _opening;
    _opening = null;
    _sources = null;
    _spell = null;
    if (f != null) await (await f).close();
  }
}

/// Kalagayan ng zoe_knowledge.db (Developer › 23).
class KnowledgeDbStatus {
  const KnowledgeDbStatus({
    required this.ok,
    this.version = '',
    this.count = 0,
    this.schema = '',
    this.builtAt = '',
    this.cutoff = '',
    this.bySubject = const {},
    this.sizeBytes,
    this.fts = '',
    this.note = '',
    this.error,
  });

  final bool ok;
  final String version;
  final int count;
  final String schema;
  final String builtAt;
  final String cutoff;
  final Map<String, int> bySubject;
  final int? sizeBytes;
  final String fts;
  final String note;
  final String? error;
}