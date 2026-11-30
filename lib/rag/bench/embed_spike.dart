import 'dart:typed_data';

import 'package:zoe_remind/ai/embed/embedder.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/rag/bench/rag_bench.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/search_scope.dart';

/// Impormasyon tungkol sa pag-load (galing sa card, bago tumakbo ang bench).
class SpikeEnv {
  const SpikeEnv({
    required this.modelLabel,
    required this.loadTime,
    required this.rssBeforeMb,
    required this.rssAfterLoadMb,
    this.totalRamMb,
    this.availBeforeMb,
    this.availAfterLoadMb,
    this.lowMemory,
    this.backend,
    this.withQwen = false,
  });

  final String modelLabel;
  final Duration loadTime;
  final int rssBeforeMb;
  final int rssAfterLoadMb;
  final int? totalRamMb;
  final int? availBeforeMb;
  final int? availAfterLoadMb;
  final bool? lowMemory;
  final String? backend;

  /// Naka-load din si Qwen habang tumatakbo (6 GB test).
  final bool withQwen;
}

/// Isang tanong na wala sa bench — dagdag na pagsubok sa kahulugan.
class SpikeProbe {
  const SpikeProbe(this.question, this.expect);
  final String question;
  final List<String> expect;
}

/// Z1a — sinusukat sa TOTOONG phone ang embedding model:
///   • bilis (load, bawat doc, bawat tanong) at RAM
///   • bench (176 tanong): keyword lang · kahulugan lang · hybrid
///   • grid ng HybridConfig → alin ang pinakamaganda nang ligtas
///     (hindi dumadami ang sigurado-pero-mali, hindi bumababa ang honest)
///
/// Walang sine-save. Ang resulta ay text na kinokopya ni AC papunta sa chat.
class EmbedSpike {
  EmbedSpike._();

  static const probes = <SpikeProbe>[
    SpikeProbe('ano yung pang-connect sa internet?', ['n:wifi-home', 'n:wifi-office']),
    SpikeProbe('saan ko tinago ang mga dokumento ko pang-travel?', ['n:passport']),
    SpikeProbe('kailan ako lilipad papuntang Cebu?', ['n:flight']),
    SpikeProbe("who is my dog's doctor?", ['n:vet']),
    SpikeProbe('paano lutuin yung ulam na gusto ni lola?', ['n:adobo']),
    SpikeProbe('magkano ang binayad ko sa kuryente?', ['n:meralco']),
  ];

  /// Mga HybridConfig na susubukan (36).
  static List<HybridConfig> grid() => [
        for (final zM in const [2.0, 2.5, 3.0, 3.5])
          for (final zS in const [4.0, 5.0, double.infinity])
            for (final w in const [0.3, 0.5, 0.7]) HybridConfig(zMaybe: zM, zStrong: zS, semWeight: w),
      ];

  /// Patakbuhin. [onStatus] = maikling progreso para sa card.
  static Future<String> run(
    Embedder embedder,
    SpikeEnv env, {
    void Function(String status)? onStatus,
  }) async {
    final docs = RagBench.retrievalDocs();

    // ── 1. Docs → vectors (batch na 8)
    onStatus?.call('Ini-embed ang ${docs.length} docs…');
    final docWatch = Stopwatch()..start();
    final vectors = <Float32List>[];
    for (var i = 0; i < docs.length; i += 8) {
      final chunk = docs.sublist(i, i + 8 < docs.length ? i + 8 : docs.length);
      vectors.addAll(await embedder.embedPassages([for (final d in chunk) HybridFusion.passageOf(d)]));
    }
    final docMs = docWatch.elapsedMilliseconds;
    final rssAfterDocs = DeviceMemory.appRssMb;

    // ── 2. Bawat tanong → vector + keyword hits
    onStatus?.call('Ini-embed ang ${benchCases.length + probes.length} tanong…');
    final queryMs = <int>[];
    final sem = <String, List<SemanticHit>>{};
    final kw = <String, List<RetrievalHit>>{};
    final kinds = <String, Set<RetrievalSource>?>{};
    final questions = [for (final c in benchCases) c.question, for (final p in probes) p.question];
    for (final q in questions) {
      final clean = RagBench.cleanQuestion(q);
      final w = Stopwatch()..start();
      final v = await embedder.embedQuery(clean);
      queryMs.add(w.elapsedMilliseconds);
      sem[q] = HybridFusion.score(v, docs, vectors);
      kw[q] = RagBench.keywordAll(q, docs);
      final scope = SearchScope.of(clean);
      kinds[q] = scope.isScoped ? scope.kinds : null;
    }
    final availAfter = await DeviceMemory.availRamMb();
    final lowAfter = await DeviceMemory.lowMemory();

    // ── 3. Bench
    onStatus?.call('Binibilang…');
    const def = HybridConfig();
    final keyword = RagBench.run((c) => kw[c.question]!.take(3).toList());
    final semOnly = RagBench.run((c) => HybridFusion.semanticOnly(sem[c.question]!, kinds: kinds[c.question]));
    final hybrid = RagBench.run((c) => HybridFusion.fuse(kw[c.question]!, sem[c.question]!, kinds: kinds[c.question]));

    // ── 4. Grid
    final rows = <(HybridConfig, BenchScore, bool)>[];
    final k = keyword.all;
    for (final cfg in grid()) {
      final r = RagBench.run(
          (c) => HybridFusion.fuse(kw[c.question]!, sem[c.question]!, config: cfg, kinds: kinds[c.question]));
      final s = r.all;
      final safe = s.sureWrong <= (k.sureWrong < 1 ? 1 : k.sureWrong) && s.honest >= k.honest;
      rows.add((cfg, s, safe));
      await Future<void>.delayed(Duration.zero); // huwag i-freeze ang UI
    }
    int better((HybridConfig, BenchScore, bool) a, (HybridConfig, BenchScore, bool) b) {
      final h = b.$2.hit1.compareTo(a.$2.hit1);
      if (h != 0) return h;
      final h3 = b.$2.hit3.compareTo(a.$2.hit3);
      if (h3 != 0) return h3;
      return a.$2.sureWrong.compareTo(b.$2.sureWrong);
    }

    final safeRows = rows.where((r) => r.$3).toList()..sort(better);
    final allRows = [...rows]..sort(better);
    final best = safeRows.isNotEmpty ? safeRows.first.$1 : def;
    final bestReport = RagBench.run(
        (c) => HybridFusion.fuse(kw[c.question]!, sem[c.question]!, config: best, kinds: kinds[c.question]));

    // ── 5. Text
    final sortedQ = [...queryMs]..sort();
    final p50 = sortedQ.isEmpty ? 0 : sortedQ[sortedQ.length ~/ 2];
    final maxQ = sortedQ.isEmpty ? 0 : sortedQ.last;
    final out = StringBuffer()
      ..writeln('Z1 SPIKE · ${env.modelLabel}${env.withQwen ? ' · KASABAY SI QWEN' : ''}')
      ..writeln('backend: ${env.backend ?? '-'} · 64-bit: ${DeviceMemory.is64Bit}')
      ..writeln('RAM phone: ${env.totalRamMb ?? '-'} MB · libre bago: ${env.availBeforeMb ?? '-'} → '
          'pagka-load: ${env.availAfterLoadMb ?? '-'} → pagkatapos: ${availAfter ?? '-'} MB · '
          'lowMemory: ${lowAfter ?? env.lowMemory ?? '-'}')
      ..writeln('RAM ng app (RSS): ${env.rssBeforeMb} → ${env.rssAfterLoadMb} (load) → '
          '$rssAfterDocs MB (docs)  ⇒ +${rssAfterDocs - env.rssBeforeMb} MB')
      ..writeln('load: ${env.loadTime.inMilliseconds} ms · ${docs.length} docs: $docMs ms '
          '(${(docMs / docs.length).toStringAsFixed(0)} ms/doc) · '
          'tanong: p50 $p50 ms, max $maxQ ms')
      ..writeln('')
      ..writeln('— LAHAT (176) —')
      ..writeln('keyword  : ${k.raw}')
      ..writeln('kahulugan: ${semOnly.all.raw}')
      ..writeln('hybrid   : ${hybrid.all.raw}  [${def.label}]')
      ..writeln('best     : ${bestReport.all.raw}  [${best.label}]${safeRows.isEmpty ? ' (walang ligtas!)' : ''}')
      ..writeln('')
      ..writeln('— paraphrase (18) —')
      ..writeln('keyword  : ${keyword.byCat[BenchCategory.paraphrase]!.raw}')
      ..writeln('kahulugan: ${semOnly.byCat[BenchCategory.paraphrase]!.raw}')
      ..writeln('best     : ${bestReport.byCat[BenchCategory.paraphrase]!.raw}')
      ..writeln('')
      ..writeln('— nothing (20) —')
      ..writeln('keyword  : ${keyword.byCat[BenchCategory.nothing]!.raw}')
      ..writeln('best     : ${bestReport.byCat[BenchCategory.nothing]!.raw}')
      ..writeln('')
      ..writeln('— grid: top 5 ligtas —');
    for (final r in safeRows.take(5)) {
      out.writeln('${r.$1.label.padRight(24)} ${r.$2.raw}');
    }
    out.writeln('— grid: top 3 kahit hindi ligtas —');
    for (final r in allRows.take(3)) {
      out.writeln('${r.$1.label.padRight(24)} ${r.$2.raw}${r.$3 ? '' : ' ⚠️'}');
    }

    // ── 6. Probes (wala sa bench)
    out
      ..writeln('')
      ..writeln('— dagdag na tanong (wala sa bench) —');
    for (final p in probes) {
      final kwTop = _top(kw[p.question]!.take(3).toList());
      final semTop = _top(HybridFusion.semanticOnly(sem[p.question]!, kinds: kinds[p.question]));
      final hyTop = _top(HybridFusion.fuse(kw[p.question]!, sem[p.question]!,
          config: best, kinds: kinds[p.question]));
      final want = p.expect.join('|');
      out
        ..writeln('"${p.question}" (gusto: $want)')
        ..writeln('   kw: ${_mark(kwTop, p.expect)} · kah: ${_mark(semTop, p.expect)} · '
            'best: ${_mark(hyTop, p.expect)}');
      final s = sem[p.question]!;
      if (s.isNotEmpty) {
        out.writeln('   #1 ${RagBench.keyFromId(s.first.doc.id)} sim ${s.first.sim.toStringAsFixed(3)} '
            'z ${s.first.z.toStringAsFixed(1)}'
            '${s.length > 1 ? ' · #2 ${RagBench.keyFromId(s[1].doc.id)} sim ${s[1].sim.toStringAsFixed(3)}' : ''}');
      }
    }

    // ── 7. Mga mali ng best (para makita kung ano ang natitira)
    out
      ..writeln('')
      ..writeln('— mali pa rin sa best (${bestReport.fails.length}) —')
      ..writeln(bestReport.fails.take(25).join('\n'));
    if (bestReport.fails.length > 25) out.writeln('  … +${bestReport.fails.length - 25} pa');
    return out.toString();
  }

  static (String, bool)? _top(List<RetrievalHit> hits) =>
      hits.isEmpty ? null : (RagBench.keyOf(hits.first), hits.first.isSure);

  static String _mark((String, bool)? top, List<String> expect) {
    if (top == null) return '(wala)';
    final ok = expect.contains(top.$1) ? '✅' : '❌';
    return '$ok ${top.$1}${top.$2 ? '' : ' (baka)'}';
  }
}