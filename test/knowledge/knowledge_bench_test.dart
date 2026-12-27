import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_bench.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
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
    // Pampainit: ang unang takbo ng mga RegExp ng bantay (HarmGuard) at ang paggawa ng
    // index sa memory ay isang beses lang — hindi kasama sa sukat ng bilis bawat tanong.
    for (final c in KnowledgeBench.cases) {
      KnowledgeDetector.read(c.question);
    }
    await repo.search(KnowledgeDetector.read('ano ang photosynthesis?')!);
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
  }, timeout: const Timeout(Duration(minutes: 3)));

  // Pang-hulí lang ng sobrang bagal ng code. Pinakamabilis sa 3 takbo ng 100 tanong:
  // sa buong `flutter test`, sabay-sabay ang maraming file kaya bumabagal ang orasan
  // kahit walang nagbago sa code. Phone = FTS4; Windows = sa memory.
  test('mabilis (< 50 ms bawat tanong sa PC)', () async {
    final qs = [for (final c in KnowledgeBench.cases.take(100)) c.question];
    var best = 1 << 40;
    for (var i = 0; i < 3; i++) {
      final sw = Stopwatch()..start();
      for (final q in qs) {
        final ask = KnowledgeDetector.read(q);
        if (ask != null) await repo.search(ask, limit: 1);
      }
      if (sw.elapsedMicroseconds < best) best = sw.elapsedMicroseconds;
    }
    // ignore: avoid_print
    print('bilis: ${(best / qs.length / 1000).toStringAsFixed(1)} ms bawat tanong');
    expect(best / qs.length, lessThan(50000));
  }, timeout: const Timeout(Duration(minutes: 3)));
}