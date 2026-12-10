import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/bench/topic_bench.dart';
import 'package:zoe_remind/ai/hope/bench/topic_bench_data.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';

/// Takbuhin:  flutter test test/hope/topic_bench_test.dart
///
/// ZoeHope H2a — topic bench sa PC: keywords + phrase bank (totoong assets/zoe_hope.db),
/// WALANG e5 (nasa phone lang ang model → Developer › 20). Walang FTS4 ang SQLite
/// ng `flutter test` sa Windows → HopeRepo.match ay sa memory na lang; pareho
/// ang resulta (kandidato lang ang FTS, ang Dice ang nagpapasya).
///
/// Ang [TopicFloor] ay ang sinukat ni Claude sa Python prototype (parehong rules,
/// parehong db). Kapag tumaas sa susunod na step → itaas ang floor sa parehong
/// commit. Hindi dapat bumaba.
class TopicFloor {
  TopicFloor._();

  /// dev (dito ni-tune ang keywords): 298 / 300 (Python = Dart, 2026-12-10).
  static const devTopic = 298;

  /// held-out 1 (nakita na habang nag-tune): 49 / 50.
  static const hold1Topic = 49;

  /// held-out 2 (HINDI pinag-tune-an — tapat na sukat, walang e5): 28 / 50.
  static const hold2Topic = 28;

  /// Mali-sigurado (ibang topic) sa lahat ng set: 0. Hindi dapat tumaas.
  static const maxWrongSure = 0;

  /// "none" na napagkamalang may topic, bawat set: 1 sa bawat set ngayon.
  static const maxNoneWrong = 1;
}

void main() {
  test('bench data: 480 tanong, kilalang topics lang, walang doble', () {
    expect(topicBenchDev.length, 350);
    expect(topicBenchHold1.length, 65);
    expect(topicBenchHold2.length, 65);
    const topics = {'overwhelmed', 'procrastination', 'work_tired', 'self_doubt', 'comeback', null};
    final seen = <String>{};
    for (final c in [...topicBenchDev, ...topicBenchHold1, ...topicBenchHold2]) {
      expect(topics.contains(c.topic), isTrue, reason: c.text);
      expect(seen.add(c.text.toLowerCase()), isTrue, reason: 'doble: ${c.text}');
    }
  });

  group('topic bench (keywords + FTS4, walang e5)', () {
    final file = File(HopeRepo.asset);
    final skip = file.existsSync() ? false : 'wala pa — python tool/hope/build_hope_db.py';
    late HopeRepo repo;
    late TopicDetector detector;

    setUpAll(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      repo = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      detector = TopicDetector(phrases: repo);
    });

    tearDownAll(() async => repo.close());

    Future<TopicBenchScore> run(String name) async {
      final rows = await TopicBench.rows(detector, TopicBench.sets[name]!, useE5: false);
      final s = TopicBench.score(name, rows);
      // ignore: avoid_print
      print(s.line());
      for (final m in s.misses) {
        // ignore: avoid_print
        print('   $m');
      }
      return s;
    }

    test('phrase bank: FTS4 o fallback sa memory (1,200 phrases)', () async {
      final hits = await repo.match(['dami', 'gagawin']);
      // ignore: avoid_print
      print('phrase search: ${repo.phraseFts == true ? 'FTS4' : 'walang FTS4 sa PC na ito → sa memory'}');
      expect(hits, isNotEmpty);
      expect(hits.where((h) => h.topic == 'overwhelmed'), isNotEmpty);
      expect(hits.every((h) => h.text.contains('dami') || h.text.contains('gagawin')), isTrue);
      expect((await repo.allPhrases()).length, greaterThanOrEqualTo(1200));
    }, skip: skip);

    test('dev', () async {
      final s = await run('dev');
      expect(s.topicOk, greaterThanOrEqualTo(TopicFloor.devTopic));
      expect(s.wrongSure, lessThanOrEqualTo(TopicFloor.maxWrongSure));
      expect(s.noneN - s.noneOk, lessThanOrEqualTo(TopicFloor.maxNoneWrong));
    }, skip: skip);

    test('held-out 1', () async {
      final s = await run('hold1');
      expect(s.topicOk, greaterThanOrEqualTo(TopicFloor.hold1Topic));
      expect(s.wrongSure, lessThanOrEqualTo(TopicFloor.maxWrongSure));
      expect(s.noneN - s.noneOk, lessThanOrEqualTo(TopicFloor.maxNoneWrong));
    }, skip: skip);

    test('held-out 2 (tapat na sukat)', () async {
      final s = await run('hold2');
      expect(s.topicOk, greaterThanOrEqualTo(TopicFloor.hold2Topic));
      expect(s.wrongSure, lessThanOrEqualTo(TopicFloor.maxWrongSure));
      expect(s.noneN - s.noneOk, lessThanOrEqualTo(TopicFloor.maxNoneWrong));
    }, skip: skip);
  });
}