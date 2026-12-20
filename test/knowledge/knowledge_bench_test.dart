import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_bench.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';

/// H6b — Knowledge bench laban sa TOTOONG assets/zoe_knowledge.db.
/// Target: hit@1 ≥ 85% sa EN at TL (kasama ang Taglish sa TL).
///
/// Kapag pumalya pagkatapos baguhin ang content: patakbuhin muna ang
/// `python tool/knowledge/build_knowledge_db.py` para ma-update ang db.
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late KnowledgeRepo repo;
  late KnowledgeBenchResult r;

  setUpAll(() async {
    expect(File('assets/zoe_knowledge.db').existsSync(), isTrue,
        reason: 'Walang assets/zoe_knowledge.db — patakbuhin ang tool/knowledge/build_knowledge_db.py');
    repo = KnowledgeRepo(dbPath: File('assets/zoe_knowledge.db').absolute.path);
    r = await KnowledgeBench.run(repo);
    // ignore: avoid_print
    print(r.report());
  });

  tearDownAll(() => repo.close());

  test('may sapat na tanong (~300+, EN at TL)', () {
    expect(KnowledgeBench.cases.length, greaterThanOrEqualTo(300));
    expect(KnowledgeBench.cases.where((c) => c.lang == 'en').length, greaterThanOrEqualTo(150));
    expect(KnowledgeBench.cases.where((c) => c.lang == 'tl').length, greaterThanOrEqualTo(150));
  });

  test('hit@1 ≥ 85% sa EN', () {
    expect(r.byLang['en']!.hitRate, greaterThanOrEqualTo(KnowledgeBench.target));
  });

  test('hit@1 ≥ 85% sa TL / Taglish', () {
    expect(r.byLang['tl']!.hitRate, greaterThanOrEqualTo(KnowledgeBench.target));
  });

  test('held-out (hindi ginamit sa tuning) ≥ 85%', () {
    for (final t in r.heldOut.values) {
      expect(t.hitRate, greaterThanOrEqualTo(KnowledgeBench.target));
    }
  });

  test('bihira ang maling sagot na "sure" (≤ 2%)', () {
    for (final t in [...r.byLang.values, ...r.heldOut.values]) {
      expect(t.sureWrongRate, lessThanOrEqualTo(0.02));
    }
  });

  test('negatives: walang "sure" (small talk, live na datos, wala sa db, mapanganib)', () {
    expect(r.falseSure, 0, reason: r.misses.where((m) => m.startsWith('negative')).join('\n'));
  });

  test('walang FTS4 (memory, gaya ng `flutter test` sa Windows) → pasado rin', () async {
    final mem = KnowledgeRepo(dbPath: File('assets/zoe_knowledge.db').absolute.path, forceMemory: true);
    final m = await KnowledgeBench.run(mem);
    expect(m.passes, isTrue, reason: m.report());
    expect(m.falseSure, 0);
    await mem.close();
  });

  // Pang-hulí lang ng sobrang bagal. Windows (walang FTS4 → memory, sabay-sabay
  // na test) ~13 ms; Linux (FTS4) ~1 ms; phone = FTS4.
  test('mabilis (< 50 ms bawat tanong sa PC)', () {
    final n = KnowledgeBench.cases.length + KnowledgeBench.heldOut.length + KnowledgeBench.negatives.length;
    expect(r.elapsed.inMicroseconds / n, lessThan(50000));
  });
}