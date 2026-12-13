import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/hope/bench/topic_bench.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/phrase_vectors.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';

/// Developer › 20 (ZoeHope H2a): TopicDetector sa phone — may e5.
///
///   • Phrase vectors (e5 ng 1,200 phrases): kalagayan + "Gawin" / "Gawin ulit"
///   • "Subukan": isang mensahe → topic, layer, iskor ng keywords / FTS / e5
///   • "Bench": dev + held-out 1 + held-out 2 (H4b: 14 topics, 1,260 tanong),
///     may e5 at wala, at threshold sweep ng e5 → Kopyahin → i-paste kay Claude
///
/// Walang ginagalaw sa Zoe Chat (silip lang).
class TopicTestCard extends StatefulWidget {
  const TopicTestCard({super.key});

  @override
  State<TopicTestCard> createState() => _TopicTestCardState();
}

class _TopicTestCardState extends State<TopicTestCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  final _vectors = HopePhraseVectors.instance;
  late final _detector = TopicDetector(phrases: HopeRepo.instance, neighbors: _vectors);
  final _input = TextEditingController(text: 'ang dami kong kailangang tapusin bago mag-friday');

  bool _busy = false;
  String _version = '';

  /// Bilang ng tanong sa lahat ng set (H4b: 1,260).
  static final int _benchCount = TopicBench.sets.values.fold(0, (n, s) => n + s.length);
  String? _try;
  String? _bench;
  String _progress = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final v = await HopeRepo.instance.version();
      if (mounted) setState(() => _version = v);
    } catch (e) {
      if (mounted) setState(() => _version = 'error: $e');
    }
    await _vectors.ensureBuilt();
  }

  Future<void> _rebuild() async {
    setState(() => _busy = true);
    await _vectors.rebuild();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _test() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    final w = Stopwatch()..start();
    final r = await _detector.detect(text);
    w.stop();
    String fmt(Map<String, num> m) =>
        m.entries.map((e) => '${e.key} ${e.value is int ? e.value : e.value.toStringAsFixed(3)}').join(' · ');
    final b = StringBuffer()
      ..writeln('"$text"')
      ..writeln('→ ${r.topic ?? 'HINDI SIGURADO'} · ${r.layer.name} · ${w.elapsedMilliseconds} ms')
      ..writeln('keywords: ${r.keyword.isEmpty ? '-' : fmt(r.keyword)}')
      ..writeln('hits: ${r.hits.isEmpty ? '-' : r.hits.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join(' | ')}')
      ..writeln('fts: ${r.fts.isEmpty ? '-' : fmt(r.fts)}')
      ..writeln('e5: ${r.e5 == null ? '- (wala / hindi kailangan)' : fmt(r.e5!)}');
    if (r.candidates.isNotEmpty) b.writeln('kandidato (itatanong): ${r.candidates.join(' / ')}');
    if (!mounted) return;
    setState(() {
      _try = b.toString().trim();
      _busy = false;
    });
  }

  Future<void> _runBench() async {
    setState(() {
      _busy = true;
      _bench = null;
    });
    final w = Stopwatch()..start();
    final out = StringBuffer('ZoeHope topic bench (H4b, 14 topics, $_benchCount) · db v$_version · '
        'vectors ${_vectors.status.value}\n');
    final withE5 = <String, List<TopicBenchRow>>{};
    for (final e in TopicBench.sets.entries) {
      if (mounted) setState(() => _progress = '${e.key} (may e5)…');
      final rows = await TopicBench.rows(_detector, e.value);
      withE5[e.key] = rows;
      final noE5 = await TopicBench.rows(_detector, e.value, useE5: false);
      out.writeln('• ${TopicBench.score('${e.key} walang e5', noE5).line()}');
      out.writeln('• ${TopicBench.score('${e.key} MAY e5', rows).line()}');
    }
    out.writeln('Hangganan ngayon: e5Sure ${TopicDetector.e5Sure} · margin ${TopicDetector.e5Margin} · '
        'agree ${TopicDetector.e5Agree}');

    // Threshold sweep (walang bagong embed) — hold2 ang tapat na sukat.
    out.writeln('\nSweep (hold2 | hold1 | dev) topic% · mali-sigurado · none-mali:');
    for (final sure in TopicBench.sweepSure) {
      for (final margin in TopicBench.sweepMargin) {
        final agree = (sure - 0.03).clamp(0.8, 1.0).toDouble();
        final d = TopicBench.e5Decider(sure, margin, agree);
        String cell(String set) {
          final s = TopicBench.score(set, withE5[set]!, decide: d);
          return '${(s.topicRate * 100).toStringAsFixed(0)}% ${s.wrongSure} ${s.noneN - s.noneOk}';
        }

        out.writeln('  sure $sure m $margin a ${agree.toStringAsFixed(2)}: '
            '${cell('hold2')} | ${cell('hold1')} | ${cell('dev')}');
      }
    }

    // Mga mintis ng hold2 (may e5)
    final h2 = TopicBench.score('hold2', withE5['hold2']!);
    out.writeln('\nhold2 mintis (may e5):');
    for (final m in h2.misses) {
      out.writeln('  $m');
    }
    // e5 ng bawat hold2 na hindi sigurado (para makita ang mga numero)
    out.writeln('\nhold2 e5 (pinakamataas 2):');
    for (final row in withE5['hold2']!) {
      final e5 = row.r.e5;
      if (e5 == null) continue;
      final top = e5.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      out.writeln('  ${row.c.topic ?? 'none'} → ${top.take(2).map((e) => '${e.key} ${e.value.toStringAsFixed(3)}').join(', ')}'
          '  "${row.c.text}"');
    }
    out.writeln('\n${(w.elapsedMilliseconds / 1000).toStringAsFixed(1)} s');
    if (!mounted) return;
    setState(() {
      _bench = out.toString().trim();
      _busy = false;
      _progress = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('TopicDetector', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (_busy)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            Text('zoe_hope.db v$_version', style: small),
            ValueListenableBuilder<PhraseVectorStatus>(
              valueListenable: _vectors.status,
              builder: (_, s, __) => Row(
                children: [
                  Expanded(
                    child: Text(
                      'e5 phrase vectors: $s',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: s.ready ? _mint : (s.state == 'error' ? _coral : null),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy || s.state == 'ginagawa' ? null : _rebuild,
                    child: Text(s.ready ? 'Gawin ulit' : 'Gawin'),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            TextField(
              controller: _input,
              minLines: 1,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Mensahe',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy ? null : _test,
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text('Subukan'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _runBench,
                  icon: const Icon(Icons.speed_rounded, size: 18),
                  label: Text('Bench ($_benchCount)'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Clipboard.setData(
                      ClipboardData(text: [if (_try != null) _try!, if (_bench != null) _bench!].join('\n\n'))),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyahin'),
                ),
              ],
            ),
            if (_progress.isNotEmpty) Text(_progress, style: small),
            if (_try != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SelectableText(_try!, style: small),
              ),
            if (_bench != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SelectableText(_bench!, style: const TextStyle(fontSize: 11)),
              ),
          ],
        ),
      ),
    );
  }
}