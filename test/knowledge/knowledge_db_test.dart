import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_bench.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_memory_index.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/rag/stemmer.dart';

/// Takbuhin:  flutter test test/knowledge/knowledge_db_test.dart
///
/// H6b — ang TOTOONG assets/zoe_knowledge.db (gawa ng
/// tool/knowledge/build_knowledge_db.py) + KnowledgeRepo.
///
/// Pumalya pagkatapos baguhin ang content / stemmer?
///   python tool/knowledge/build_knowledge_db.py
///   python tool/knowledge/stemmer.py --fixture
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final path = File('assets/zoe_knowledge.db').absolute.path;
  late Database db;
  late KnowledgeRepo repo;

  setUpAll(() async {
    db = await databaseFactoryFfi.openDatabase(path, options: OpenDatabaseOptions(readOnly: true));
    repo = KnowledgeRepo(dbPath: path);
  });

  tearDownAll(() async {
    await db.close();
    await repo.close();
  });

  test('schema ${KnowledgeRepo.schema}: mga table at column', () async {
    final tables = {
      for (final r in await db.rawQuery("SELECT name FROM sqlite_master WHERE type IN ('table','index')")) r['name'],
    };
    expect(tables, containsAll(['meta', 'sources', 'entries', 'entries_fts', 'entries_topic']));
    final cols = {for (final r in await db.rawQuery('PRAGMA table_info(entries)')) r['name']};
    expect(cols, containsAll(KnowledgeRepo.entryColumns));
    final meta = {for (final r in await db.query('meta')) r['key']: r['value']};
    expect(meta['schema'], '${KnowledgeRepo.schema}');
    expect(meta['stemmer'], '${Stemmer.version}', reason: 'Python stemmer VERSION == Dart Stemmer.version');
    for (final k in ['version', 'count', 'sources', 'built_at', 'cutoff', 'by_subject', 'by_type']) {
      expect(meta[k], isNotNull, reason: k);
    }
  });

  test('assets/zoe_knowledge_meta.json = meta ng db (para sa copy-on-version)', () async {
    final json = jsonDecode(File('assets/zoe_knowledge_meta.json').readAsStringSync()) as Map<String, dynamic>;
    final meta = {for (final r in await db.query('meta')) r['key']: r['value']};
    expect(json['version'], meta['version']);
    expect('${json['count']}', meta['count']);
    expect(json['schema'], KnowledgeRepo.schema);
  });

  test('pilot: ≥ 500 entries, 12 subject, may source lahat', () async {
    final n = (await db.rawQuery('SELECT COUNT(*) AS n FROM entries')).first['n']! as int;
    expect(n, greaterThanOrEqualTo(500));
    final subjects = {for (final r in await db.rawQuery('SELECT DISTINCT subject FROM entries')) r['subject']};
    expect(subjects, containsAll(KnowledgeSubjects.all));
    final sourceIds = {for (final r in await db.query('sources')) r['id']};
    for (final r in await db.query('entries', columns: ['uid', 'src', 'a_en', 'a_tl', 'as_of', 'subject'])) {
      final item = KnowledgeItem.fromRow({
        ...r,
        'id': 0,
        'pack': '',
        'topic': '',
        'type': '',
      });
      expect(item.src, isNotEmpty, reason: item.uid);
      for (final s in item.src) {
        expect(sourceIds, contains(s), reason: '${item.uid}: $s');
      }
      expect(item.aEn.length, lessThanOrEqualTo(300), reason: item.uid);
      expect(item.aTl.length, lessThanOrEqualTo(300), reason: item.uid);
      if (item.asOf != null) expect(item.asOf, matches(RegExp(r'^\d{4}(-\d{2}(-\d{2})?)?$')), reason: item.uid);
    }
  });

  test('walang "ngayon" / "currently" sa entry na may as_of (Noong…, hindi ngayon)', () async {
    final rows = await db.rawQuery('SELECT uid, a_en, a_tl FROM entries WHERE as_of IS NOT NULL');
    expect(rows, isNotEmpty);
    final now = RegExp(r'\b(?:ngayon|ngayong|currently|today|at present|nowadays|sa kasalukuyan)\b', caseSensitive: false);
    for (final r in rows) {
      expect(now.hasMatch('${r['a_en']} ${r['a_tl']}'), isFalse, reason: '${r['uid']}');
    }
  });

  test('pera / kalusugan / batas: walang "guaranteed" na payo, walang dosage', () async {
    final rows = await db.rawQuery("SELECT uid, a_en, a_tl FROM entries WHERE subject IN ('finance','health','legal')");
    final dose = RegExp(r'\b\d+\s?(?:mg|ml|mcg)\b', caseSensitive: false);
    for (final r in rows) {
      final text = '${r['a_en']} ${r['a_tl']}';
      expect(dose.hasMatch(text), isFalse, reason: '${r['uid']}');
      final unquoted = text.replaceAll(RegExp(r'"[^"]*"'), '');
      expect(unquoted.toLowerCase(), isNot(contains('guaranteed')), reason: '${r['uid']}');
    }
  });

  test('ugat ng Python (build) == Dart Stemmer (lahat ng token ng content)', () {
    final f = jsonDecode(File('test/knowledge/stem_fixture.json').readAsStringSync()) as Map<String, dynamic>;
    expect(f['version'], Stemmer.version);
    final stems = (f['stems'] as Map<String, dynamic>).cast<String, String>();
    expect(stems.length, greaterThan(3000));
    final diff = <String>[
      for (final e in stems.entries)
        if (Stemmer.stem(e.key) != e.value) '${e.key}: py=${e.value} dart=${Stemmer.stem(e.key)}',
    ];
    expect(diff, isEmpty, reason: diff.take(20).join('\n'));
  });

  group('KnowledgeRepo', () {
    test('status', () async {
      final s = await repo.status();
      expect(s.ok, isTrue, reason: s.error);
      expect(s.count, greaterThanOrEqualTo(500));
      // 'ok' = FTS4 (phone, Linux) · 'memory' = walang FTS4 (`flutter test` sa Windows).
      expect(s.fts, anyOf(startsWith('ok'), startsWith('memory')), reason: s.fts);
      expect(s.bySubject.keys, containsAll(KnowledgeSubjects.all));
      expect(s.sizeBytes, isNotNull);
      expect(s.sizeBytes! / s.count, lessThan(4096), reason: 'KB/entry (para sa 35k na target)');
    });

    test('version / sources / byUid / byTopic', () async {
      expect(await repo.version(), isNotEmpty);
      final src = await repo.sources();
      expect(src['openstax_biology']?.tier, 'REF');
      expect(src['pdic']?.tier, 'GOV');
      final p = await repo.byUid('sc1.photosynthesis.what');
      expect(p, isNotNull);
      expect(p!.subject, 'science');
      expect(p.aTl, isNotEmpty);
      final w = await repo.byTopic('constitution_1987', 'when');
      expect(w?.uid, 'ph8.constitution_1987.when');
      expect(await repo.byUid('wala.dito.what'), isNull);
    });

    test('search: sure na sagot', () async {
      final cases = {
        'ano ang photosynthesis?': 'sc1.photosynthesis.what',
        'sino si Lapu-Lapu?': 'ph2.lapulapu.who',
        'what is the capital of japan?': 'ge7.capital_japan.what',
        'insured ba ang pera ko sa bangko?': 'fl2.pdic.what',
        'paano mag cpr?': 'he4.cpr.how',
      };
      for (final e in cases.entries) {
        final hits = await repo.search(KnowledgeDetector.read(e.key)!);
        expect(hits, isNotEmpty, reason: e.key);
        expect(hits.first.item.uid, e.value, reason: '${e.key} → ${hits.first}');
        if (!e.key.contains(' ko ')) expect(hits.first.sure, isTrue, reason: '${e.key} → ${hits.first}');
      }
    });

    test('H6+0: maikling salita → tamang entry, hindi prefix', () async {
      const cases = {
        'ano ang daga?': 'sc7c.rats.define',
        'what are flies?': 'sc7c.flies.define',
        'what is a wolf?': 'sc7c.wolves.define',
        'what is leon in English?': 'sc7c.lions.define',
        'ano ang pusa?': 'sc7c.cats.define',
        'ano ang baka?': 'sc7c.cows.define',
        'ano ang kalabaw?': 'sc7c.carabaos.define',
        'ano ang buwaya?': 'sc7c.crocodiles.define',
        'ano ang abaka?': 'sc7c.abaca.define',
        'what is a cactus?': 'sc7c.cactus.define',
      };
      for (final e in cases.entries) {
        final hits = await repo.search(KnowledgeDetector.read(e.key)!);
        expect(hits.first.item.uid, e.value, reason: '${e.key} → ${hits.first}');
        expect(hits.first.sure, isTrue, reason: '${e.key} → ${hits.first}');
      }
    });

    test('H6+1–2: Tech & IT', () async {
      const cases = {
        'What does Ctrl+O do?': 'te2.key_ctrl_o.what',
        'ano ang motherboard?': 'te1.motherboard.define',
        'What is ransomware?': 'te3.ransomware.define',
        'What is port 22 used for?': 'te4.port_22.what',
        'Ano ang .ph domain?': 'te4.cctld_ph.what',
        'What is cloud computing?': 'te5.cloud_computing.define',
        'ano ang machine learning?': 'te6.machine_learning.define',
      };
      for (final e in cases.entries) {
        final hits = await repo.search(KnowledgeDetector.read(e.key)!);
        expect(hits.first.item.uid, e.value, reason: '${e.key} → ${hits.first}');
        expect(hits.first.sure, isTrue, reason: '${e.key} → ${hits.first}');
      }
    });

    test('search: tao vs kapangalang lugar (H6d-1)', () async {
      // "sino" → ang tao, sure kahit may Lapu-Lapu City / Rizal province.
      for (final e in {'sino si Lapu-Lapu?': 'ph2.lapulapu.who', 'who is Rizal?': 'ph2.rizal.who'}.entries) {
        final hits = await repo.search(KnowledgeDetector.read(e.key)!);
        expect(hits.first.item.uid, e.value, reason: '${e.key} → ${hits.first}');
        expect(hits.first.sure, isTrue, reason: '${e.key} → ${hits.first}');
      }
      // "saan" → ang lugar.
      for (final e in {'saan ang Lapu-Lapu City?': 'ge3.lapu_lapu_city.where', 'where is Rizal province?': 'ge2.rizal.where'}.entries) {
        final hits = await repo.search(KnowledgeDetector.read(e.key)!);
        expect(hits, isNotEmpty, reason: e.key);
        expect(hits.first.item.uid, e.value, reason: '${e.key} → ${hits.first}');
      }
    });

    test('search: wala sa db → hindi sure', () async {
      for (final q in ['sino si Kim Taehyung?', 'who invented the zipper?', 'ano ang kubernetes?']) {
        final hits = await repo.search(KnowledgeDetector.read(q)!);
        expect(hits.isEmpty || !hits.first.sure, isTrue, reason: '$q → ${hits.firstOrNull}');
      }
    });

    test('walang FTS4 → sa memory (KnowledgeMemoryIndex), pareho ang sagot', () async {
      final mem = KnowledgeRepo(dbPath: path, forceMemory: true);
      final hits = await mem.search(KnowledgeDetector.read('ano ang photosynthesis?')!);
      expect(hits.first.item.uid, 'sc1.photosynthesis.what');
      expect(hits.first.sure, isTrue);
      expect(mem.usesFts, isFalse);
      expect((await mem.status()).fts, startsWith('memory'));
      await mem.close();
    });

    test('memory index == FTS4: parehong ranggo at iskor sa lahat ng tanong ng bench', () async {
      final fts = KnowledgeRepo(dbPath: path);
      final mem = KnowledgeRepo(dbPath: path, forceMemory: true);
      await fts.search(KnowledgeDetector.read('ano ang photosynthesis?')!);
      if (fts.usesFts != true) {
        markTestSkipped('walang FTS4 dito (Windows) — sa Linux / CI ito sinusukat');
        return;
      }
      final qs = [
        for (final c in [...KnowledgeBench.cases, ...KnowledgeBench.heldOut]) c.question,
        ...KnowledgeBench.negatives,
      ];
      final diff = <String>[];
      for (final q in qs) {
        final ask = KnowledgeDetector.read(q);
        if (ask == null) continue;
        String line(List<KnowledgeHit> hs) =>
            hs.map((h) => '${h.item.uid}:${h.score.toStringAsFixed(4)}:${h.sure}').join(' ');
        final a = line(await fts.search(ask, limit: 3));
        final b = line(await mem.search(ask, limit: 3));
        if (a != b) diff.add('$q\n  fts $a\n  mem $b');
      }
      expect(diff, isEmpty, reason: diff.take(5).join('\n'));
      await fts.close();
      await mem.close();
    });

    test('memory tokenizer = unicode61 remove_diacritics', () {
      expect(KnowledgeMemoryIndex.ftsTokens('Niño, CAFÉ — ₱1,000,000 (RA 10173)!'),
          ['nino', 'cafe', '1', '000', '000', 'ra', '10173']);
      final cols = KnowledgeMemoryIndex.columnTexts(
        questions: 'What is X?\nAno ang X?',
        keywords: 'alpha | beta gamma',
        topic: 'some_topic',
        aEn: 'Answer.',
        aTl: 'Sagot.',
      );
      expect(cols[0], 'What is X? . Ano ang X?');
      expect(cols[1], 'alpha . beta gamma . some topic');
    });

    test('sirang path → walang laman (hindi nagta-throw)', () async {
      final bad = KnowledgeRepo(dbPath: '${Directory.systemTemp.path}/wala/zoe_knowledge.db');
      expect(await bad.search(KnowledgeDetector.read('ano ang photosynthesis?')!), isEmpty);
      expect(await bad.version(), '');
      expect((await bad.status()).ok, isFalse);
    });
  });
}