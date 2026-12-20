import 'package:zoe_remind/ai/knowledge/bench/knowledge_bench_data.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';

/// Isang tanong sa bench: wika ('en' / 'tl' — kasama ang Taglish sa 'tl'),
/// ang tanong, at ang inaasahang entry (o [alts] na tanggap din kapag
/// magkalapit ang dalawang entry, hal. "1987 Constitution" sa history at law).
class KnowledgeBenchCase {
  const KnowledgeBenchCase(this.lang, this.question, this.want, {this.alts = const []});
  final String lang;
  final String question;
  final String want;
  final List<String> alts;

  bool accepts(String uid) => uid == want || alts.contains(uid);
}

/// Bilang bawat wika.
class KnowledgeBenchTally {
  int total = 0;

  /// Tama ang UNA (hit@1), sure man o hindi.
  int hit = 0;

  /// Tama at "sure" (ipapakita bilang sagot).
  int sureHit = 0;

  /// Mali pero "sure" — ito ang pinakamasama (maling sagot na may tiwala).
  int sureWrong = 0;

  /// Hindi nabasa ng detector bilang tanong.
  int missed = 0;

  double get hitRate => total == 0 ? 0 : hit / total;
  double get sureRate => total == 0 ? 0 : sureHit / total;
  double get sureWrongRate => total == 0 ? 0 : sureWrong / total;

  String line(String label) => '$label: hit@1 $hit/$total (${(100 * hitRate).toStringAsFixed(1)}%) · '
      'sure ${(100 * sureRate).toStringAsFixed(1)}% · sure-mali $sureWrong · hindi-nabasa $missed';
}

/// Resulta ng isang takbo.
class KnowledgeBenchResult {
  final byLang = <String, KnowledgeBenchTally>{};
  final heldOut = <String, KnowledgeBenchTally>{};
  int negatives = 0;
  int falseSure = 0;
  final misses = <String>[];
  Duration elapsed = Duration.zero;

  KnowledgeBenchTally tally(String lang) => byLang.putIfAbsent(lang, KnowledgeBenchTally.new);

  /// Target ng H6b: hit@1 ≥ 85% sa EN at TL.
  bool get passes =>
      byLang.isNotEmpty && byLang.values.every((t) => t.hitRate >= KnowledgeBench.target);

  String report() {
    final b = StringBuffer()..writeln('Zoe Knowledge bench (H6b)');
    for (final e in byLang.entries) {
      b.writeln(e.value.line(e.key.toUpperCase()));
    }
    for (final e in heldOut.entries) {
      b.writeln(e.value.line('held-out ${e.key.toUpperCase()}'));
    }
    b.writeln('negatives: $falseSure/$negatives na "sure" (dapat 0)');
    b.writeln('${elapsed.inMilliseconds} ms · target hit@1 ≥ ${(100 * KnowledgeBench.target).round()}% → '
        '${passes ? 'PASA ✅' : 'HINDI PA ❌'}');
    if (misses.isNotEmpty) {
      b.writeln('\nMali / hindi nahanap (${misses.length}):');
      for (final m in misses.take(60)) {
        b.writeln('· $m');
      }
    }
    return b.toString();
  }
}

/// H6b — Knowledge bench: pinatatakbo ang [KnowledgeDetector] + [KnowledgeRepo.search]
/// sa lahat ng tanong. Ginagamit ng Developer › 23 at ng
/// `test/knowledge/knowledge_bench_test.dart`.
class KnowledgeBench {
  KnowledgeBench._();

  static const target = 0.85;

  static List<KnowledgeBenchCase> get cases => knowledgeBenchCases;
  static List<KnowledgeBenchCase> get heldOut => knowledgeBenchHeldOut;
  static List<String> get negatives => knowledgeBenchNegatives;

  static Future<KnowledgeBenchResult> run(KnowledgeRepo repo) async {
    final r = KnowledgeBenchResult();
    final sw = Stopwatch()..start();
    for (final c in cases) {
      await _one(repo, c, r.tally(c.lang), r.misses);
    }
    for (final c in heldOut) {
      await _one(repo, c, r.heldOut.putIfAbsent(c.lang, KnowledgeBenchTally.new), r.misses, tag: 'held-out ');
    }
    for (final q in negatives) {
      r.negatives++;
      final ask = KnowledgeDetector.read(q);
      if (ask == null) continue;
      final hits = await repo.search(ask, limit: 1);
      if (hits.isNotEmpty && hits.first.sure) {
        r.falseSure++;
        r.misses.add('negative "$q" → ${hits.first.item.uid} (sure)');
      }
    }
    r.elapsed = sw.elapsed;
    return r;
  }

  static Future<void> _one(
    KnowledgeRepo repo,
    KnowledgeBenchCase c,
    KnowledgeBenchTally t,
    List<String> misses, {
    String tag = '',
  }) async {
    t.total++;
    final ask = KnowledgeDetector.read(c.question);
    if (ask == null) {
      t.missed++;
      misses.add('$tag[${c.lang}] "${c.question}" → hindi nabasa (gusto: ${c.want})');
      return;
    }
    final hits = await repo.search(ask, limit: 1);
    final top = hits.isEmpty ? null : hits.first;
    if (top != null && c.accepts(top.item.uid)) {
      t.hit++;
      if (top.sure) t.sureHit++;
      return;
    }
    if (top != null && top.sure) t.sureWrong++;
    misses.add('$tag[${c.lang}] "${c.question}" → ${top?.item.uid ?? 'wala'}${top?.sure == true ? ' (sure!)' : ''} '
        '(gusto: ${c.want})');
  }
}