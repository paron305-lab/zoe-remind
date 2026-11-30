import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/core/device/brain_profile.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Developer › 13 (Z1b): estado ng pag-unawa sa kahulugan.
///
///   • antas (auto-detect) + dahilan · override Auto / ON / OFF
///   • model · naka-load sa RAM · vectors x / y · huling sync · error
///   • [Sync ngayon] [Unload] [Burahin vectors]
///   • subukan: tanong → keyword lang vs hybrid (magkatabi)
class EmbedStatusCard extends StatefulWidget {
  const EmbedStatusCard({super.key});

  @override
  State<EmbedStatusCard> createState() => _EmbedStatusCardState();
}

class _EmbedStatusCardState extends State<EmbedStatusCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  final _service = EmbedService.instance;
  final _question = TextEditingController(text: 'ano yung pang-connect sa internet?');
  UnderstandingOverride _override = UnderstandingOverride.auto;
  int? _availMb;
  bool _busy = false;
  List<RetrievalHit>? _keyword;
  List<RetrievalHit>? _hybrid;
  int? _hybridMs;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await _service.refreshStatus();
    final o = await _service.getOverride();
    final avail = await DeviceMemory.availRamMb();
    if (mounted) {
      setState(() {
        _override = o;
        _availMb = avail;
      });
    }
  }

  Future<void> _do(Future<void> Function() job) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      debugPrint('Embed status action failed: $e');
    }
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _search() async {
    final q = _question.text.trim();
    if (q.isEmpty) return;
    setState(() => _busy = true);
    try {
      final memoryOn = await SettingsRepository().isLongTermMemoryOn();
      final keyword = await Retriever(
        semantic: (question, {bool includeMemories = true}) async => null,
      ).search(q, includeMemories: memoryOn);
      final w = Stopwatch()..start();
      final hybrid = await Retriever().search(q, includeMemories: memoryOn);
      if (mounted) {
        setState(() {
          _keyword = keyword;
          _hybrid = hybrid;
          _hybridMs = w.elapsedMilliseconds;
        });
      }
    } catch (e) {
      debugPrint('Embed test search failed: $e');
    }
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: ValueListenableBuilder<EmbedStatus>(
          valueListenable: _service.status,
          builder: (context, s, _) {
            final p = s.profile;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.active ? '✅ Salita + kahulugan (e5-small)' : '🔤 Keyword lang',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: s.active ? _mint : Colors.black87,
                  ),
                ),
                Text(
                  '${p?.reason ?? '…'} · model: ${s.modelReady ? 'handa' : 'wala'} · '
                  'RAM: ${s.loaded ? 'naka-load' : 'hindi naka-load'}'
                  '${_availMb == null ? '' : ' · libre $_availMb MB'}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                Text(
                  'Vectors: ${s.vectors}${s.items > 0 ? ' / ${s.items}' : ''}'
                  '${s.syncing ? ' · nagsi-sync…' : ''}'
                  '${s.lastSync == null ? '' : ' · huling sync ${s.lastSync}'}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                if (s.lastError != null)
                  Text(s.lastError!, style: const TextStyle(fontSize: 12, color: _coral)),
                const SizedBox(height: 8),
                SegmentedButton<UnderstandingOverride>(
                  segments: const [
                    ButtonSegment(value: UnderstandingOverride.auto, label: Text('Auto')),
                    ButtonSegment(value: UnderstandingOverride.on, label: Text('ON')),
                    ButtonSegment(value: UnderstandingOverride.off, label: Text('OFF')),
                  ],
                  selected: {_override},
                  onSelectionChanged: _busy
                      ? null
                      : (v) => _do(() => _service.setOverride(v.first)),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton(
                      onPressed: _busy ? null : () => _do(() async => _service.sync()),
                      child: const Text('Sync ngayon'),
                    ),
                    OutlinedButton(
                      onPressed: _busy || !s.loaded ? null : () => _do(_service.unload),
                      child: const Text('Unload'),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _do(VectorStore.instance.clear),
                      child: const Text('Burahin vectors'),
                    ),
                  ],
                ),
                const Divider(),
                const Text('Subukan', style: TextStyle(fontWeight: FontWeight.w700)),
                TextField(
                  controller: _question,
                  decoration: const InputDecoration(isDense: true),
                  onSubmitted: (_) => _search(),
                ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy ? null : _search,
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Hanapin'),
                ),
                if (_busy) const LinearProgressIndicator(color: _lavender),
                if (_keyword != null) ...[
                  const SizedBox(height: 8),
                  const Text('Keyword lang:', style: TextStyle(fontWeight: FontWeight.w700)),
                  ..._rows(_keyword!),
                  const SizedBox(height: 6),
                  Text('Hybrid (${_hybridMs ?? '-'} ms):',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  ..._rows(_hybrid ?? const []),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _rows(List<RetrievalHit> hits) {
    if (hits.isEmpty) {
      return const [Text('  (wala)', style: TextStyle(fontSize: 13))];
    }
    return [
      for (final h in hits)
        Text(
          '  ${h.isSure ? '✅' : '🤔'} ${h.doc.source.name} · ${h.doc.title}'
          '${h.matched == 0 ? '  · kahulugan' : '  · ${(h.coverage * 100).round()}%'}',
          style: const TextStyle(fontSize: 13),
        ),
    ];
  }
}