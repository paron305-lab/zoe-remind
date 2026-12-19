import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/database/repositories/hope_seen_repository.dart';
import 'package:zoe_remind/database/repositories/hope_votes_repository.dart';

/// Saan tinatandaan ang mga nakitang linya (para hindi maulit).
/// Sa app: [HopeSeenRepository] (zoe.db, table `hope_seen`, v21).
abstract class HopeSeenStore {
  /// uid → kailan huling nakita, para sa isang slot.
  Future<Map<String, DateTime>> recent(String seenKey);

  /// Itala na nakita ang [uid] sa [seenKey].
  Future<void> mark(String seenKey, String uid);
}

/// H5e: mga linyang na-👎 ng user → hindi na pipiliin.
/// Sa app: HopeVotesRepository (zoe.db, table `hope_votes`, v22).
abstract class HopeVoteStore {
  Future<HiddenLines> hidden();
}

/// H5e: mga itinatago — ang linya mismo ([uids]) at ang kaparehong text sa ibang
/// slot / style ([texts]).
class HiddenLines {
  const HiddenLines({this.uids = const {}, this.texts = const {}});

  static const none = HiddenLines();

  final Set<String> uids;
  final Set<String> texts;

  bool get isEmpty => uids.isEmpty && texts.isEmpty;

  bool has(HopeLine l) => uids.contains(l.uid) || texts.contains(l.text);
}

/// Sa memory lang (tests at silip). Nawawala pagsara ng app.
class MemoryHopeSeenStore implements HopeSeenStore {
  MemoryHopeSeenStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _seen = <String, Map<String, DateTime>>{};
  var _tick = 0;

  @override
  Future<Map<String, DateTime>> recent(String seenKey) async =>
      Map.of(_seen[seenKey] ?? const {});

  @override
  Future<void> mark(String seenKey, String uid) async {
    // +tick para magkakaiba ang oras kahit sabay (tests).
    final at = _clock().add(Duration(microseconds: _tick++));
    final m = _seen.putIfAbsent(seenKey, () => {});
    m[uid] = at;
    if (m.length > HopeSeenRepository.keepPerSlot) {
      final oldest = m.entries.reduce((a, b) => a.value.isBefore(b.value) ? a : b);
      m.remove(oldest.key);
    }
  }
}

/// ZoeHope H1 — ang "Zoe dictionary" (`assets/zoe_hope.db`, read-only).
///
///   • [open]: kinokopya ang db mula sa assets papunta sa phone kapag wala pa o
///     kapag iba na ang version (assets/zoe_hope_meta.json), saka binubuksan
///     nang read-only.
///   • [pick]: isang linya para sa isang slot — isang indexed query bawat
///     baitang ng fallback, walang ulit (hope_seen).
///
/// Fallback (bawat wika sa [HopeQuery.langChain]):
///   exact (style + mood + tone) → no_tone → no_mood → default_style → generic
///
/// H5e: ang linyang na-👎 ([HopeVoteStore]) ay hindi na pinipili, sa kahit anong
/// baitang.
///
/// H1: walang gumagamit nito sa chat (companion_lines.json pa rin hanggang H2).
/// Developer › 19 lang.
///
/// H2a: [PhraseSource] din ito — FTS4 sa phrase bank para sa TopicDetector
/// ([match]), at [allPhrases] para sa e5 phrase vectors.
class HopeRepo implements PhraseSource {
  /// [votes] null: sa app → HopeVotesRepository; kapag may sariling [seen]
  /// (tests) → walang 👎.
  HopeRepo({HopeSeenStore? seen, HopeVoteStore? votes, Random? random, String? dbPath})
      : _seen = seen ?? HopeSeenRepository(),
        _votes = votes ?? (seen == null ? HopeVotesRepository() : null),
        _random = random ?? Random(),
        _dbPath = dbPath;

  static final instance = HopeRepo();

  static const asset = 'assets/zoe_hope.db';
  static const metaAsset = 'assets/zoe_hope_meta.json';
  static const fileName = 'zoe_hope.db';

  /// Dapat tugma sa SCHEMA ng tool/hope/build_hope_db.py.
  static const schema = 1;

  /// Pinakamaraming kandidatong binabasa bawat baitang.
  static const _maxCandidates = 400;

  /// Mga column ng `lines` (para sa test na tumitingin kung tugma ang db).
  static const lineColumns = [
    'id', 'uid', 'section', 'slot', 'topic', 'step', 'lang', 'style', 'zoe_mood',
    'user_tone', 'humor', 'action', 'vars', 'user', 'text', 'source', 'pack', 'reviewed',
  ];

  /// Kopya ng schema ng build tool — para sa tests (maliit na db).
  static const createSql = [
    'CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    'CREATE TABLE lines (id INTEGER PRIMARY KEY, uid TEXT NOT NULL UNIQUE, '
        'section TEXT NOT NULL, slot TEXT NOT NULL, topic TEXT, step TEXT, '
        'lang TEXT NOT NULL, style TEXT NOT NULL, zoe_mood TEXT, user_tone TEXT, '
        'humor TEXT, action TEXT, vars TEXT NOT NULL DEFAULT \'\', user TEXT, '
        'text TEXT NOT NULL, source TEXT NOT NULL, pack TEXT, '
        'reviewed INTEGER NOT NULL DEFAULT 0)',
    'CREATE INDEX lines_pick ON lines (section, slot, lang, style, zoe_mood, user_tone)',
    'CREATE TABLE phrases (id INTEGER PRIMARY KEY, topic TEXT NOT NULL, '
        'lang TEXT NOT NULL, text TEXT NOT NULL, pack TEXT)',
  ];

  final HopeSeenStore _seen;
  final HopeVoteStore? _votes;
  final Random _random;
  final String? _dbPath;

  Future<Database>? _opening;

  /// Huling error sa pagbukas (Developer card).
  String? openError;

  /// Ano ang nangyari sa pagbukas: 'kinopya (bago)', 'kinopya (v… → v…)',
  /// 'pareho (v…)', 'path (test)'.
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

  /// Kinokopya ang asset kapag wala pa ang file o iba ang version.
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
        debugPrint('zoe_hope.db sira / luma, kokopyahin ulit: $e');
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

  // ───────────────────────── Pick ─────────────────────────

  /// Isang linya para sa [q], o null kapag wala talaga (o may error).
  Future<HopeLine?> pick(HopeQuery q) async {
    try {
      final db = await database;
      final hidden = await _hidden();
      for (final rung in _rungs(q)) {
        final rows = await db.query(
          'lines',
          where: rung.where,
          whereArgs: rung.args,
          limit: _maxCandidates,
        );
        final candidates = [
          for (final r in rows) HopeLine.fromRow(r, rung: rung.label),
        ].where((l) => _fits(l, q) && !hidden.has(l)).toList();
        if (candidates.isEmpty) continue;
        return await _noRepeat(candidates, q);
      }
      return null;
    } catch (e) {
      debugPrint('HopeRepo.pick failed (${q.seenKey}): $e');
      return null;
    }
  }

  /// H5e: mga na-👎. Pumalya → wala (mas mabuting may sabihin si Zoe).
  Future<HiddenLines> _hidden() async {
    final votes = _votes;
    if (votes == null) return HiddenLines.none;
    try {
      return await votes.hidden();
    } catch (e) {
      debugPrint('hope_votes read failed: $e');
      return HiddenLines.none;
    }
  }

  /// Pumapasa ba sa variables, biro, at (H3b) mga bawal na alok.
  @visibleForTesting
  static bool fits(HopeLine l, HopeQuery q) => _fits(l, q);

  static bool _fits(HopeLine l, HopeQuery q) {
    final hasName = (q.name ?? '').trim().isNotEmpty;
    final hasItem = (q.item ?? '').trim().isNotEmpty;
    if (l.needsName && !hasName) return false;
    if (l.needsItem && !hasItem) return false;
    final humor = q.humor;
    if (humor != null && l.humor != null && !humor.contains(l.humor)) return false;
    // H3b: alok na hindi pwede ngayon (hal. save_win kapag OFF ang memory).
    if (q.blockedActions.isNotEmpty && l.action != null) {
      for (final a in l.action!.split('|')) {
        if (q.blockedActions.contains(a.trim())) return false;
      }
    }
    return true;
  }

  /// Hindi pa nakikita → random. Nakita na lahat → ang pinakamatagal nang hindi
  /// nakikita. Itinatala kapag [HopeQuery.remember].
  Future<HopeLine> _noRepeat(List<HopeLine> candidates, HopeQuery q) async {
    Map<String, DateTime> seen = const {};
    try {
      seen = await _seen.recent(q.seenKey);
    } catch (e) {
      debugPrint('hope_seen read failed: $e');
    }
    final fresh = [for (final c in candidates) if (!seen.containsKey(c.uid)) c];
    final HopeLine chosen;
    if (fresh.isNotEmpty) {
      chosen = fresh[_random.nextInt(fresh.length)];
    } else {
      final sorted = [...candidates]..sort((a, b) => seen[a.uid]!.compareTo(seen[b.uid]!));
      chosen = sorted.first;
    }
    if (q.remember) {
      try {
        await _seen.mark(q.seenKey, chosen.uid);
      } catch (e) {
        debugPrint('hope_seen write failed: $e');
      }
    }
    return chosen;
  }

  /// Ang mga baitang ng fallback, ayon sa pagkakasunod.
  static List<_Rung> _rungs(HopeQuery q) {
    final style = q.styleKey;
    final mood = q.mood?.name;
    final tone = q.tone?.name;
    final out = <_Rung>[];
    final chain = HopeQuery.langChain(q.lang);
    for (final lang in chain) {
      final tag = lang == chain.first ? '' : '@$lang';
      const base = 'section = ? AND slot = ? AND lang = ?';
      final args = [q.section, q.slot, lang];
      if (mood != null && tone != null) {
        out.add(_Rung('exact$tag', '$base AND style = ? AND zoe_mood = ? AND user_tone = ?',
            [...args, style, mood, tone]));
      }
      if (mood != null) {
        out.add(_Rung('no_tone$tag', '$base AND style = ? AND zoe_mood = ?', [...args, style, mood]));
      }
      out.add(_Rung('no_mood$tag', '$base AND style = ?', [...args, style]));
      if (style != 'default') {
        out.add(_Rung('default_style$tag', '$base AND style = ?', [...args, 'default']));
      }
      out.add(_Rung('generic$tag', base, args));
    }
    return out;
  }

  // ───────────────────────── Phrase bank (H2a) ─────────────────────────

  /// Pinakamaraming phrase na ibinabalik ng [match].
  static const _maxPhraseHits = 2000;

  /// true = gumagana ang FTS4; false = walang FTS4 (hal. `flutter test` sa
  /// Windows) → sa memory hinahanap; null = hindi pa nasusubukan.
  bool? get phraseFts => _phraseFts;
  bool? _phraseFts;

  /// Para sa fallback na walang FTS4: lahat ng phrase + mga salita nila.
  List<(PhraseHit, Set<String>)>? _phraseCache;

  /// Mga phrase na may kahit isa sa [tokens].
  ///
  /// FTS4 muna. Kapag walang FTS4 ("no such module: fts4" — SQLite ng
  /// `flutter test` sa Windows), sa memory na lang (1,200 phrases). Pareho ang
  /// resulta ng TopicDetector: kandidato lang ito; ang Dice (parehong salita)
  /// ang nagpapasya.
  @override
  Future<List<PhraseHit>> match(List<String> tokens) async {
    final clean = [
      for (final t in tokens)
        if (t.replaceAll('"', '').trim().isNotEmpty) t.replaceAll('"', '').trim(),
    ];
    if (clean.isEmpty) return const [];
    if (_phraseFts != false) {
      try {
        final db = await database;
        final rows = await db.rawQuery(
          'SELECT p.id AS id, p.topic AS topic, p.text AS text '
          'FROM phrases_fts JOIN phrases p ON p.id = phrases_fts.docid '
          'WHERE phrases_fts MATCH ? LIMIT $_maxPhraseHits',
          [clean.map((t) => '"$t"').join(' OR ')],
        );
        _phraseFts = true;
        return [
          for (final r in rows) PhraseHit(r['id'] as int, r['topic'] as String, r['text'] as String),
        ];
      } catch (e) {
        if (_phraseFts == true) rethrow; // gumana dati → ibang problema ito
        debugPrint('HopeRepo.match: walang FTS4 → sa memory na lang ($e)');
        _phraseFts = false;
      }
    }
    final cache = _phraseCache ??= [
      for (final p in await allPhrases()) (p, TopicRules.tokens(TopicRules.normalize(p.text)).toSet()),
    ];
    final want = clean.toSet();
    return [
      for (final (p, toks) in cache)
        if (toks.any(want.contains)) p,
    ];
  }

  /// Lahat ng phrase (para sa e5 vectors), ayon sa id.
  Future<List<PhraseHit>> allPhrases() async {
    final db = await database;
    final rows = await db.query('phrases', columns: ['id', 'topic', 'text'], orderBy: 'id');
    return [
      for (final r in rows) PhraseHit(r['id'] as int, r['topic'] as String, r['text'] as String),
    ];
  }

  /// meta.version ng nakabukas na zoe_hope.db.
  Future<String> version() async {
    final db = await database;
    final rows = await db.query('meta', where: 'key = ?', whereArgs: ['version']);
    return rows.isEmpty ? '' : '${rows.first['value']}';
  }

  // ───────────────────────── Developer card ─────────────────────────

  Future<HopeDbStatus> status() async {
    final db = await database;
    final meta = {
      for (final r in await db.query('meta')) r['key'] as String: r['value'] as String,
    };
    final counts = <String, Map<String, int>>{};
    for (final r in await db.rawQuery(
        'SELECT section, lang, COUNT(*) AS n FROM lines GROUP BY section, lang ORDER BY section')) {
      counts.putIfAbsent(r['section'] as String, () => {})[r['lang'] as String] = r['n'] as int;
    }
    final topics = <String, int>{};
    for (final r in await db.rawQuery(
        "SELECT topic, COUNT(*) AS n FROM lines WHERE section = 'topic' GROUP BY topic ORDER BY topic")) {
      topics[r['topic'] as String] = r['n'] as int;
    }
    String? fts;
    try {
      final r = await db.rawQuery("SELECT COUNT(*) AS n FROM lines_fts WHERE lines_fts MATCH 'pagod'");
      fts = 'ok (${r.first['n']} "pagod")';
    } catch (e) {
      fts = 'wala ($e)';
    }
    int phrases = 0;
    try {
      final r = await db.rawQuery('SELECT COUNT(*) AS n FROM phrases');
      phrases = r.first['n'] as int;
    } catch (_) {}
    int? size;
    try {
      size = await File(db.path).length();
    } catch (_) {}
    return HopeDbStatus(
      meta: meta,
      counts: counts,
      topics: topics,
      phrases: phrases,
      fts: fts,
      sizeBytes: size,
      openNote: openNote,
    );
  }

  /// Mga slot ng isang section (Developer card dropdown).
  Future<List<String>> slots(String section) async {
    final db = await database;
    final rows = await db.rawQuery(
        'SELECT DISTINCT slot FROM lines WHERE section = ? ORDER BY slot', [section]);
    return [for (final r in rows) r['slot'] as String];
  }

  /// Para sa tests: isara (hal. bago burahin ang file).
  Future<void> close() async {
    final o = _opening;
    _opening = null;
    _phraseCache = null;
    _phraseFts = null;
    if (o != null) await (await o).close();
  }
}

class _Rung {
  const _Rung(this.label, this.where, this.args);
  final String label;
  final String where;
  final List<Object?> args;
}

/// Para sa Developer › 19.
class HopeDbStatus {
  const HopeDbStatus({
    required this.meta,
    required this.counts,
    required this.topics,
    required this.phrases,
    required this.fts,
    required this.sizeBytes,
    required this.openNote,
  });

  final Map<String, String> meta;

  /// section → lang → bilang.
  final Map<String, Map<String, int>> counts;

  /// topic → bilang (section 'topic').
  final Map<String, int> topics;
  final int phrases;
  final String? fts;
  final int? sizeBytes;
  final String openNote;

  int get total => counts.values.fold<int>(0, (a, m) => a + m.values.fold<int>(0, (b, n) => b + n));
}