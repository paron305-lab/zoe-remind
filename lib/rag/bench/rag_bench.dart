import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/rag/bench/rag_bench_data.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';
import 'package:zoe_remind/rag/search_scope.dart';

export 'package:zoe_remind/rag/bench/rag_bench_data.dart';

/// R0 bench — ang PAGBIBILANG (walang data dito; nasa rag_bench_data.dart).
///
/// Z1a: inilipat mula sa test para pareho ang sukatan sa PC
/// (test/rag/rag_bench_test.dart) at sa phone (Developer › 13. Z1 Spike).
/// Walang binago sa paraan ng pagbilang — pareho ang "Raw:" na linya.
///
///   hit@1   = tama ang UNANG sagot (ito ang nakikita ng user)
///   hit@3   = nasa top 3 ang tama
///   honest  = sa mga tanong na WALANG sagot sa data, walang lumabas
///   wrong   = may lumabas pero mali
///   baka    = ang unang sagot ay "Baka ito? 🤔" (hindi sigurado)
///   sureW   = SIGURADO si Zoe pero mali (ito ang pinakamasama)
class RagBench {
  RagBench._();

  /// Isang araw na hindi nagbabago (para sa "bago" na bonus ng Retriever).
  static final now = DateTime(2026, 11, 27, 9, 0);

  /// R4: lahat na ang hinahanap (R0–R3: note + memory lang).
  static const searchable = {BenchKind.note, BenchKind.memory, BenchKind.reminder, BenchKind.task};

  /// Ginagawang RetrievalDoc ang BenchDoc — kapareho ng RetrievalDoc.noteRow /
  /// memoryRow / reminderRow / taskRow. Ang id ay posisyon sa [benchDocs]
  /// (simula sa 1).
  ///
  /// R4: reminder / task = title lang ang hinahanap (gaya ng app: walang laman
  /// ang text ng reminder, at walang description ang mga task dito). Ang
  /// [BenchDoc.text] nila ay paalala lang kung kailan (hal. "Dec 3, 3:00 PM").
  static List<RetrievalDoc> retrievalDocs() {
    final out = <RetrievalDoc>[];
    for (var i = 0; i < benchDocs.length; i++) {
      final d = benchDocs[i];
      if (!searchable.contains(d.kind)) continue;
      final updated = now.subtract(Duration(days: d.daysAgo));
      if (d.kind == BenchKind.memory) {
        out.add(RetrievalDoc(
          source: RetrievalSource.memory,
          id: i + 1,
          title: RetrievalDoc.shortTitle(d.text),
          text: d.text,
          importance: d.importance,
          updatedAt: updated,
        ));
      } else if (d.kind == BenchKind.reminder || d.kind == BenchKind.task) {
        out.add(RetrievalDoc(
          source: d.kind == BenchKind.reminder ? RetrievalSource.reminder : RetrievalSource.task,
          id: i + 1,
          title: d.title,
          text: '',
          updatedAt: updated,
        ));
      } else {
        final content = d.text.trim();
        out.add(RetrievalDoc(
          source: RetrievalSource.note,
          id: i + 1,
          title: d.title,
          text: content.isEmpty ? d.title : content,
          pinned: d.pinned,
          updatedAt: updated,
        ));
      }
    }
    return out;
  }

  /// Ang tanong pagkatapos ng ChatRouter.clean (pareho ng Zoe Chat).
  static String cleanQuestion(String question) => ChatRouter.clean(question);

  /// Keyword lang (R1–R4, ang app ngayon): top 3, walang laman = walang nahanap.
  /// Ang [docs] ay LAHAT ng note + memory + reminder + task, kaya walang
  /// CorpusStats (eksakto ang IDF). R4: kapag may "reminder" / "task" sa
  /// tanong, sa uring iyon muna.
  static List<RetrievalHit> keywordAnswer(String question, List<RetrievalDoc> docs) =>
      keywordAll(question, docs).take(3).toList();

  /// Pareho ng [keywordAnswer] pero lahat ng natira (hindi pa pinuputol sa 3)
  /// — para sa hybrid.
  static List<RetrievalHit> keywordAll(String question, List<RetrievalDoc> docs) {
    final scope = SearchScope.of(cleanQuestion(question));
    if (scope.all.isEmpty) return const [];
    return Retriever.rankFor(scope, docs, now: now);
  }

  /// Key ng doc ('n:wifi-home') mula sa hit.
  static String keyOf(RetrievalHit h) => keyFromId(h.doc.id);

  /// Key ng doc mula sa id (posisyon sa [benchDocs], simula sa 1).
  static String keyFromId(int id) => benchDocs[id - 1].key;

  /// Patakbuhin ang lahat ng tanong sa [answer] (top 3 bawat tanong).
  static BenchReport run(List<RetrievalHit> Function(BenchCase c) answer) {
    final report = BenchReport();
    for (final c in benchCases) {
      final hits = answer(c).take(3).toList();
      report.add(c, hits);
    }
    return report;
  }
}

/// Bilang ng isang grupo (lahat, isang category, o isang wika).
class BenchScore {
  int n = 0;
  int answerable = 0;
  int hit1 = 0;
  int hit3 = 0;
  int noAnswer = 0;
  int honest = 0;
  int wrong = 0;
  int maybe = 0;
  int sureWrong = 0;

  void add(BenchCase c, List<RetrievalHit> hits) {
    final got = hits.map(RagBench.keyOf).toList();
    n++;
    if (hits.isNotEmpty) {
      final right = c.expect.contains(got.first);
      if (!hits.first.isSure) maybe++;
      if (hits.first.isSure && !right) sureWrong++;
    }
    if (c.expect.isEmpty) {
      noAnswer++;
      if (got.isEmpty) {
        honest++;
      } else {
        wrong++;
      }
      return;
    }
    answerable++;
    if (got.isNotEmpty && c.expect.contains(got.first)) hit1++;
    if (got.any(c.expect.contains)) hit3++;
    if (got.isNotEmpty && !c.expect.contains(got.first)) wrong++;
  }

  /// "hit@1 138/156 · hit@3 142/156 · honest 9/20 · wrong 18 · baka 40 · sureWrong 1"
  String get raw => 'hit@1 $hit1/$answerable · hit@3 $hit3/$answerable · '
      'honest $honest/$noAnswer · wrong $wrong · '
      'baka $maybe · sureWrong $sureWrong';
}

/// Buong resulta ng bench: lahat + bawat category + bawat wika + mga mali.
class BenchReport {
  final all = BenchScore();
  final byCat = {for (final c in BenchCategory.values) c: BenchScore()};
  final byLang = {for (final l in BenchLang.values) l: BenchScore()};
  final fails = <String>[];

  void add(BenchCase c, List<RetrievalHit> hits) {
    final got = hits.map(RagBench.keyOf).toList();
    all.add(c, hits);
    byCat[c.category]!.add(c, hits);
    byLang[c.lang]!.add(c, hits);
    final ok = c.expect.isEmpty ? got.isEmpty : got.isNotEmpty && c.expect.contains(got.first);
    if (!ok) {
      final want = c.expect.isEmpty ? '(wala)' : c.expect.join(' | ');
      final top = got.isEmpty ? '(wala)' : got.join(', ');
      final how = hits.isEmpty ? '' : (hits.first.isSure ? ' · SIGURADO' : ' · baka');
      fails.add('  [${c.category.name}] "${c.question}"\n      gusto: $want · lumabas: $top$how');
    }
  }

  static String pct(int a, int b) =>
      b == 0 ? '    —' : '${(100 * a / b).toStringAsFixed(1).padLeft(5)}%';

  static String row(String name, BenchScore s) => '${name.padRight(12)} ${'${s.n}'.padLeft(4)} '
      '${pct(s.hit1, s.answerable)}  ${pct(s.hit3, s.answerable)}  '
      '${pct(s.honest, s.noAnswer)}  ${'${s.wrong}'.padLeft(5)}  '
      '${'${s.maybe}'.padLeft(4)}  ${'${s.sureWrong}'.padLeft(5)}';

  /// Ang table (pareho ng dating output ng test).
  String table({String title = 'Zoe RAG bench', bool withLangs = true}) {
    final out = StringBuffer()
      ..writeln('══════════ $title ══════════')
      ..writeln('bucket          n   hit@1   hit@3  honest  wrong  baka  sureW')
      ..writeln(row('LAHAT', all))
      ..writeln('');
    byCat.forEach((k, v) => out.writeln(row(k.name, v)));
    if (withLangs) {
      out.writeln('');
      byLang.forEach((k, v) => out.writeln(row('lang:${k.name}', v)));
    }
    return out.toString();
  }
}