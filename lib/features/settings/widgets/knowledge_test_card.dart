import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_bench.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_misses.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_search.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_vectors.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Developer › 23 (H6b): Zoe Knowledge.
///
///   • zoe_knowledge.db: version, bilang, laki, cutoff, FTS4, bawat subject
///   • "Subukan": isang tanong → detector (type, salita, personal / malinaw)
///     → top 5 (ranggo, coverage, strong) → hatol (SURE / baka / wala)
///   • "Bench": lahat ng tanong (EN / TL / Taglish + held-out + negatives)
///   • Mga hindi nasagot sa chat (RAM lang)
///   • "Kopyahin" → i-paste kay Claude
class KnowledgeTestCard extends StatefulWidget {
  const KnowledgeTestCard({super.key});

  @override
  State<KnowledgeTestCard> createState() => _KnowledgeTestCardState();
}

class _KnowledgeTestCardState extends State<KnowledgeTestCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);
  static const _amber = Color(0xFFF0AA45);

  final _repo = KnowledgeRepo.instance;
  final _input = TextEditingController(text: 'sino si Lapu-Lapu?');

  KnowledgeDbStatus? _status;
  bool _busy = false;
  String? _tryOut;
  String? _benchOut;
  ZoeLanguage _lang = ZoeLanguage.both;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _busy = true);
    final s = await _repo.status();
    await KnowledgeVectors.instance.open(s.version); // Polish 2b
    if (!mounted) return;
    setState(() {
      _status = s;
      _busy = false;
    });
  }

  Future<void> _try() async {
    final q = _input.text.trim();
    if (q.isEmpty) return;
    setState(() => _busy = true);
    final b = StringBuffer('Tanong: $q\n');
    final ask = KnowledgeDetector.read(q);
    if (ask == null) {
      b.writeln('Detector: hindi tanong ng kaalaman (utos / tungkol kay Zoe / live / safety / walang paksa)');
    } else {
      b.writeln('Detector: $ask');
      b.writeln('Query: ${KnowledgeSearch.build(ask)}');
      final sw = Stopwatch()..start();
      final hits = await _repo.search(ask, limit: 5);
      b.writeln('${sw.elapsedMilliseconds} ms · ${hits.length} nahanap');
      for (final h in hits) {
        b.writeln('  ${h.sure ? '✅' : '·'} $h');
      }
      final top = hits.isEmpty ? null : hits.first;
      final verdict = top == null
          ? (ask.clear ? 'WALA → "Wala pa akong alam diyan."' : 'WALA → dating daan ng chat')
          : top.sure
              ? 'SURE → card: ${top.item.uid}'
              : (ask.clear && top.coverage >= KnowledgeSearch.minCoverage && top.strong >= KnowledgeSearch.minStrong)
                  ? 'BAKA → "Baka ito ang hinahanap mo:" ${top.item.uid}'
                  : (ask.clear ? 'HINDI SIGURADO → "Wala pa akong alam diyan."' : 'HINDI SIGURADO → dating daan');
      b.writeln('Hatol: $verdict');
      if (top != null) {
        b.writeln('\n${top.item.answer(_lang)}');
        final src = await _repo.sources();
        b.writeln('Batay sa: ${top.item.src.map((s) => src[s]?.title ?? s).join(' · ')}'
            '${top.item.asOf == null ? '' : ' · as_of ${top.item.asOf}'}');
      }
    }
    // Polish 2b: pinakamalapit ang kahulugan (e5) — ginagamit sa chat kapag hindi SURE.
    final version = _status?.version ?? await _repo.version();
    final near = await KnowledgeVectors.instance.nearest(q, version: version, asked: ask != null);
    final items = await _repo.byIds([for (final n in near) n.id]);
    b.writeln('\ne5: ${near.isEmpty ? 'walang sapat na malapit (${KnowledgeVectors.instance.note})' : near.map((n) => '${items[n.id]?.uid} z${n.z.toStringAsFixed(2)}').join(' · ')}');
    if (!mounted) return;
    setState(() {
      _tryOut = b.toString();
      _busy = false;
    });
  }

  Future<void> _bench() async {
    setState(() => _busy = true);
    final r = await KnowledgeBench.run(_repo);
    if (!mounted) return;
    setState(() {
      _benchOut = r.report();
      _busy = false;
    });
  }

  String _statusText(KnowledgeDbStatus s) {
    if (!s.ok) return '⚠️ ${s.error} · ${s.note}';
    final mb = s.sizeBytes == null ? '?' : (s.sizeBytes! / 1048576).toStringAsFixed(2);
    final per = s.sizeBytes == null || s.count == 0 ? '?' : (s.sizeBytes! / 1024 / s.count).toStringAsFixed(2);
    return 'v${s.version} · schema ${s.schema} · ${s.count} entries · $mb MB ($per KB/entry)\n'
        '${s.note} · built ${s.builtAt} · cutoff ${s.cutoff}\n'
        'FTS4: ${s.fts}\n'
        'e5: ${KnowledgeVectors.instance.note}\n'
        '${s.bySubject.entries.map((e) => '${KnowledgeSubjects.label(e.key, ZoeLanguage.english)} ${e.value}').join(' · ')}';
  }

  String _copyText() {
    final b = StringBuffer('Zoe Knowledge (H6b)\n');
    final s = _status;
    if (s != null) b.writeln(_statusText(s));
    if (_tryOut != null) b.writeln('\n$_tryOut');
    if (_benchOut != null) b.writeln('\n$_benchOut');
    final misses = KnowledgeMisses.recent;
    if (misses.isNotEmpty) {
      b.writeln('\nHindi nasagot sa chat (${misses.length}):');
      for (final m in misses) {
        b.writeln('· ${m.question}${m.maybe ? ' (baka: ${m.closest})' : m.closest == null ? '' : ' (malapit: ${m.closest})'}');
      }
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12);
    final s = _status;
    final misses = KnowledgeMisses.recent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('zoe_knowledge.db', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (_busy)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                IconButton(
                  onPressed: _busy ? null : _load,
                  icon: const Icon(Icons.refresh_rounded, color: _lavender),
                ),
              ],
            ),
            if (s == null)
              const Text('checking…', style: small)
            else
              Text(
                _statusText(s),
                style: TextStyle(fontSize: 12, color: s.ok ? _mint : _coral, fontWeight: FontWeight.w600),
              ),
            const Divider(height: 20),
            const Text('Subukan ang isang tanong', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            TextField(
              controller: _input,
              style: small,
              decoration: const InputDecoration(isDense: true, hintText: 'ano ang photosynthesis?'),
              onSubmitted: (_) => _try(),
            ),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<ZoeLanguage>(
                  value: _lang,
                  items: [
                    for (final x in ZoeLanguage.values) DropdownMenuItem(value: x, child: Text(x.label, style: small)),
                  ],
                  onChanged: _busy ? null : (v) => setState(() => _lang = v ?? _lang),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy ? null : _try,
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text('Subukan'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _bench,
                  icon: const Icon(Icons.speed_rounded, size: 18),
                  label: Text('Bench (${KnowledgeBench.cases.length + KnowledgeBench.heldOut.length})'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: _copyText())),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyahin'),
                ),
              ],
            ),
            if (_tryOut != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_tryOut!, style: small)),
            if (_benchOut != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _benchOut!,
                  style: TextStyle(fontSize: 12, color: _benchOut!.contains('PASA') ? null : _amber),
                ),
              ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text('Hindi nasagot sa chat (${misses.length}, RAM lang)',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                TextButton(
                  onPressed: misses.isEmpty ? null : () => setState(KnowledgeMisses.clear),
                  child: const Text('Burahin'),
                ),
              ],
            ),
            if (misses.isEmpty) const Text('wala pa', style: small),
            for (final m in misses.take(12))
              Text(
                '· ${m.question}${m.maybe ? '  → baka ${m.closest}' : m.closest == null ? '' : '  (malapit: ${m.closest})'}',
                style: small,
              ),
          ],
        ),
      ),
    );
  }
}