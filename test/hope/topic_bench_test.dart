import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/bench/topic_bench.dart';
import 'package:zoe_remind/ai/hope/bench/topic_bench_data.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';

/// Takbuhin:  flutter test test/hope/topic_bench_test.dart
///
/// ZoeHope H2a + H4b — topic bench sa PC (14 topics): keywords + phrase bank (totoong assets/zoe_hope.db),
/// WALANG e5 (nasa phone lang ang model → Developer › 20). Walang FTS4 ang SQLite
/// ng `flutter test` sa Windows → HopeRepo.match ay sa memory na lang; pareho
/// ang resulta (kandidato lang ang FTS, ang Dice ang nagpapasya).
///
/// Ang [TopicFloor] ay ang sinukat ni Claude sa Python prototype (parehong rules,
/// parehong db). Kapag tumaas sa susunod na step → itaas ang floor sa parehong
/// commit. Hindi dapat bumaba.
class TopicFloor {
  TopicFloor._();

  /// dev (dito ni-tune ang keywords): 842 / 843 (Python = Dart, 2026-12-12, H4b).
  /// Wave 1: 299 / 300 (dati 298) · Wave 2: 543 / 543.
  static const devTopic = 842;

  /// held-out 1 (nakita na habang nag-tune): 141 / 142 (Wave 1 48 / 49 · Wave 2 93 / 93).
  static const hold1Topic = 141;

  /// held-out 2 (HINDI pinag-tune-an — tapat na sukat, walang e5): 114 / 140.
  static const hold2Topic = 114;

  /// held-out 2, Wave 2 lang (9 topics × 10 + 1 re-label): 86 / 91.
  static const hold2Wave2 = 86;

  /// Wave 1 sa held-out 2: 28 / 49 (pareho bago ang H4b — hindi bumaba).
  static const hold2Wave1 = 28;

  /// Mali-sigurado (ibang topic) sa lahat ng set: 0. Hindi dapat tumaas.
  static const maxWrongSure = 0;

  /// "none" na napagkamalang may topic, bawat set: 0 na (H4b — dati 1).
  static const maxNoneWrong = 0;
}

/// Ilan ang tama sa [topics] (mula sa [TopicBenchScore.perTopic]).
int _okIn(TopicBenchScore s, Set<String> topics) => [
      for (final e in s.perTopic.entries)
        if (topics.contains(e.key)) e.value[0],
    ].fold(0, (a, b) => a + b);

void main() {
  test('bench data: 1,260 tanong, 14 topics, walang doble', () {
    expect(topicBenchDev.length, 930);
    expect(topicBenchHold1.length, 165);
    expect(topicBenchHold2.length, 165);
    expect(TopicRules.topics, hasLength(14));
    final topics = {...TopicRules.topics, null};
    // Bawat Wave 2 topic: ≥ 80 tanong (dev 60 + hold1 10 + hold2 10).
    for (final t in TopicRules.wave2) {
      final n = [...topicBenchDev, ...topicBenchHold1, ...topicBenchHold2].where((c) => c.topic == t).length;
      expect(n, greaterThanOrEqualTo(80), reason: t);
    }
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

    test('phrase bank: FTS4 o fallback sa memory (2,280 phrases, Wave 2 kasama na)', () async {
      final hits = await repo.match(['dami', 'gagawin']);
      // ignore: avoid_print
      print('phrase search: ${repo.phraseFts == true ? 'FTS4' : 'walang FTS4 sa PC na ito → sa memory'}');
      expect(hits, isNotEmpty);
      expect(hits.where((h) => h.topic == 'overwhelmed'), isNotEmpty);
      expect(hits.every((h) => h.text.contains('dami') || h.text.contains('gagawin')), isTrue);
      final all = await repo.allPhrases();
      expect(all.length, greaterThanOrEqualTo(2280));
      for (final t in TopicRules.topics) {
        expect(all.where((p) => p.topic == t).length, greaterThanOrEqualTo(120), reason: t);
      }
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
      expect(_okIn(s, TopicRules.wave2), greaterThanOrEqualTo(TopicFloor.hold2Wave2));
      expect(_okIn(s, TopicRules.topics.toSet().difference(TopicRules.wave2)),
          greaterThanOrEqualTo(TopicFloor.hold2Wave1));
      expect(s.wrongSure, lessThanOrEqualTo(TopicFloor.maxWrongSure));
      expect(s.noneN - s.noneOk, lessThanOrEqualTo(TopicFloor.maxNoneWrong));
    }, skip: skip);
  });
}