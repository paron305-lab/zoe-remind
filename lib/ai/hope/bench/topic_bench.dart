import 'package:zoe_remind/ai/hope/bench/topic_bench_data.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';

/// Iskor ng isang set ng bench.
class TopicBenchScore {
  TopicBenchScore(this.name);

  final String name;
  int topicN = 0;
  int topicOk = 0;

  /// May topic ang tanong pero "hindi sigurado" si Zoe (→ magtatanong siya).
  int unsure = 0;

  /// May topic ang tanong pero IBANG topic ang sigurado si Zoe (ito ang masama).
  int wrongSure = 0;
  int noneN = 0;

  /// Walang topic ang tanong at walang sigurado si Zoe (tama).
  int noneOk = 0;
  final layers = <TopicLayer, int>{};
  final perTopic = <String, List<int>>{}; // topic → [tama, lahat]
  final misses = <String>[];

  double get topicRate => topicN == 0 ? 0 : topicOk / topicN;

  String line() => '$name: topic $topicOk/$topicN (${(topicRate * 100).toStringAsFixed(1)}%) · '
      'unsure $unsure · mali-sigurado $wrongSure · none $noneOk/$noneN · '
      'layers ${layers.entries.map((e) => '${e.key.name} ${e.value}').join(' ')}';
}

/// Isang tanong at ang resulta (para sa threshold sweep ng e5).
class TopicBenchRow {
  const TopicBenchRow(this.c, this.r);
  final TopicCase c;
  final TopicResult r;
}

/// ZoeHope H2a — topic bench (iisa sa PC at sa phone, gaya ng R0 RAG bench).
///
/// PC (`flutter test test/hope/topic_bench_test.dart`): keywords + FTS4 lang.
/// Phone (Developer › 20): may e5 → dito sinusukat kung umaabot sa ≥95%.
class TopicBench {
  TopicBench._();

  static const sets = {
    'dev': topicBenchDev,
    'hold1': topicBenchHold1,
    'hold2': topicBenchHold2,
  };

  /// Patakbuhin ang lahat ng tanong ng isang set.
  static Future<List<TopicBenchRow>> rows(TopicDetector d, List<TopicCase> cases,
      {bool useE5 = true}) async {
    return [
      for (final c in cases) TopicBenchRow(c, await d.detect(c.text, useE5: useE5)),
    ];
  }

  /// Bilangin ang [rows]. [decide] = ibang desisyon (threshold sweep); null = ang resulta.
  static TopicBenchScore score(String name, List<TopicBenchRow> rows,
      {String? Function(TopicResult r)? decide}) {
    final s = TopicBenchScore(name);
    for (final row in rows) {
      final got = decide == null ? row.r.topic : decide(row.r);
      final layer = decide == null
          ? row.r.layer
          : (got == null
              ? TopicLayer.unsure
              : (row.r.layer == TopicLayer.unsure ? TopicLayer.e5 : row.r.layer));
      s.layers[layer] = (s.layers[layer] ?? 0) + 1;
      final want = row.c.topic;
      if (want == null) {
        s.noneN++;
        if (got == null) {
          s.noneOk++;
        } else {
          s.misses.add('NONE→$got  "${row.c.text}"');
        }
        continue;
      }
      s.topicN++;
      final pt = s.perTopic.putIfAbsent(want, () => [0, 0]);
      pt[1]++;
      if (got == want) {
        s.topicOk++;
        pt[0]++;
      } else if (got == null) {
        s.unsure++;
        s.misses.add('$want→?  "${row.c.text}"');
      } else {
        s.wrongSure++;
        s.misses.add('$want→$got ✖  "${row.c.text}"');
      }
    }
    return s;
  }

  /// e5 sweep: parehong resulta, ibang hangganan (walang bagong embed).
  static String? Function(TopicResult r) e5Decider(double sure, double margin, double agree) {
    return (r) {
      if (r.layer == TopicLayer.keyword || r.layer == TopicLayer.fts) return r.topic;
      final e5 = r.e5;
      if (e5 == null) return null;
      return TopicDetector.pickE5(e5, TopicDetector.combinedTop(r.keyword, r.fts),
          sure: sure, margin: margin, agree: agree);
    };
  }

  /// Mga hangganang sinusubukan sa sweep.
  static const sweepSure = [0.84, 0.85, 0.86, 0.87, 0.88, 0.89, 0.90];
  static const sweepMargin = [0.0, 0.01, 0.015, 0.02, 0.03];
}