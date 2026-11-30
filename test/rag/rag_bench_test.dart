import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/rag/bench/rag_bench.dart';

/// Takbuhin:  flutter test test/rag/rag_bench_test.dart
///
/// R0 — sukatan ng RAG. Walang database, walang phone, walang Qwen:
/// ang tanong ay dumadaan sa parehong daan ng Zoe Chat
/// (ChatRouter.clean → SearchScope / QueryTerms.parse → Retriever.rankFor),
/// tapos tinitingnan kung tama ang lumabas.
///
/// Z1a: ang data at pagbilang ay nasa lib/rag/bench/ na (rag_bench_data.dart
/// + rag_bench.dart) para iisa ang bench sa PC at sa phone
/// (Developer › 13. Z1 Spike). Pareho ang numero — walang binago.
///
/// Ang [BenchFloor] ay ang baseline. Bawat step (R1, R2…) ay hindi dapat
/// bumaba rito. Kapag tumaas sa isang step → itaas ang floor sa parehong commit.
///
/// Ang ruta ng chat (kung RAG ba ang pupuntahan ng tanong) ay HINDI sakop
/// dito — nasa test/ai/phrase_bank_test.dart iyon.
class BenchFloor {
  BenchFloor._();

  /// R4 (search everything — reminders + tasks): 138 / 156 tama sa #1.
  /// (R2/R3: 123 · R1: 119 · R0 baseline, repo 7f0f8d8: 100.)
  static const hit1 = 138;

  /// R4: 142 / 156 nasa top 3. (R2/R3: 126 · R1: 126 · R0: 113.)
  static const hit3 = 142;

  /// R4: 9 / 20 tapat na "wala". Ang 11 na iba ay "Baka ito? 🤔" na lahat
  /// (hindi na ipinipilit). (R2: 9 · R1: 9 · R0: 9.)
  static const honest = 9;

  /// R2: hanggang ilan lang ang SIGURADO pero mali. Hindi dapat tumaas.
  /// (R4: 1 pa rin · R1: 33 — lahat ng sagot noon ay sigurado.)
  static const maxSureWrong = 1;
}

void main() {
  group('R0 bench data', () {
    test('walang dobleng key; lahat ng expect ay may doc', () {
      final keys = benchDocs.map((d) => d.key).toList();
      expect(keys.toSet().length, keys.length, reason: 'may dobleng key');
      final missing = [
        for (final c in benchCases)
          for (final k in c.expect)
            if (!keys.contains(k)) '"${c.question}" → $k',
      ];
      expect(missing, isEmpty);
    });

    test('≥ 150 tanong at may laman ang bawat category', () {
      expect(benchCases.length, greaterThanOrEqualTo(150));
      for (final cat in BenchCategory.values) {
        expect(benchCases.where((c) => c.category == cat), isNotEmpty, reason: cat.name);
      }
      final questions = benchCases.map((c) => c.question).toList();
      expect(questions.toSet().length, questions.length, reason: 'may dobleng tanong');
    });

    test('ang "nothing" lang ang walang expect', () {
      for (final c in benchCases) {
        expect(c.expect.isEmpty, c.category == BenchCategory.nothing, reason: c.question);
      }
    });
  });

  test('RAG benchmark — score (hindi dapat bumaba sa BenchFloor)', () {
    final docs = RagBench.retrievalDocs();
    final report = RagBench.run((c) => RagBench.keywordAnswer(c.question, docs));
    final all = report.all;

    final out = StringBuffer()
      ..writeln('')
      ..write(report.table())
      ..writeln('')
      ..writeln('Raw: ${all.raw}')
      ..writeln('Floor: hit@1 ${BenchFloor.hit1} · hit@3 ${BenchFloor.hit3} · '
          'honest ${BenchFloor.honest} · sureWrong ≤ ${BenchFloor.maxSureWrong}')
      ..writeln('')
      ..writeln('Mali / walang nahanap (${report.fails.length}):')
      ..writeln(report.fails.join('\n'));
    // ignore: avoid_print
    print(out);

    expect(all.hit1, greaterThanOrEqualTo(BenchFloor.hit1), reason: 'bumaba ang hit@1');
    expect(all.hit3, greaterThanOrEqualTo(BenchFloor.hit3), reason: 'bumaba ang hit@3');
    expect(all.honest, greaterThanOrEqualTo(BenchFloor.honest), reason: 'bumaba ang honest');
    expect(all.sureWrong, lessThanOrEqualTo(BenchFloor.maxSureWrong),
        reason: 'dumami ang sigurado pero mali');
  });
}