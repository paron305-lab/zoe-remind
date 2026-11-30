import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/embed/embed_model_store.dart';
import 'package:zoe_remind/ai/embed/embed_models.dart';
import 'package:zoe_remind/ai/embed/embedder.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/rag/bench/embed_spike.dart';

/// Developer › "13. Z1 Spike": sinusubok ang embedding model sa TOTOONG phone
/// bago itayo ang Z1b.
///
///   [Download] → huggingface.co + SHA-256 check (models/embed/)
///   [Run]      → load · ini-embed ang 77 bench docs + 182 tanong ·
///                keyword vs kahulugan vs hybrid · RAM · bilis
///   "Kasabay si Qwen" → nilo-load muna si Qwen (6 GB test) at sinusubukang
///                magsalita habang naka-load ang embedder
///   [Kopyahin] → i-paste ang resulta sa chat kay Claude
///
/// Walang sine-save sa database. Hindi pa ginagamit ang embeddings sa chat
/// (Z1b pa). Ang model file lang ang naiiwan (may [Delete]).
class EmbedSpikeCard extends StatefulWidget {
  const EmbedSpikeCard({super.key});

  @override
  State<EmbedSpikeCard> createState() => _EmbedSpikeCardState();
}

class _EmbedSpikeCardState extends State<EmbedSpikeCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  final _store = EmbedModelStore.instance;
  final _ready = <String, bool>{};
  final _partialMb = <String, int>{};
  bool _withQwen = false;
  bool _busy = false;
  String? _status;
  String? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    for (final spec in EmbedModels.all) {
      try {
        _ready[spec.id] = await _store.isReady(spec);
        _partialMb[spec.id] = (await _store.partialBytes(spec)) ~/ (1024 * 1024);
      } catch (e) {
        debugPrint('Embed spike refresh failed: $e');
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _download(EmbedModelSpec spec) async {
    setState(() => _error = null);
    final err = await _store.download(spec);
    if (!mounted) return;
    setState(() => _error = err);
    await _refresh();
  }

  Future<void> _delete(EmbedModelSpec spec) async {
    await _store.delete(spec);
    await _refresh();
  }

  Future<void> _run(EmbedModelSpec spec) async {
    if (QwenEngine.instance.isGenerating) {
      setState(() => _error = 'Nagsasalita pa si Qwen — subukan ulit mamaya.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _status = 'Naghahanda…';
    });
    LlamaEmbedder? embedder;
    try {
      if (_withQwen) {
        setState(() => _status = 'Nilo-load si Qwen…');
        await QwenEngine.instance.load();
      }
      final total = await DeviceMemory.totalRamMb();
      final availBefore = await DeviceMemory.availRamMb();
      final low = await DeviceMemory.lowMemory();
      final rss0 = DeviceMemory.appRssMb;

      setState(() => _status = 'Nilo-load ang ${spec.label}…');
      final path = await EmbedModelStore.pathOf(spec);
      embedder = await LlamaEmbedder.load(spec, path);
      final rss1 = DeviceMemory.appRssMb;
      final availLoaded = await DeviceMemory.availRamMb();

      final env = SpikeEnv(
        modelLabel: spec.label,
        loadTime: embedder.loadTime,
        rssBeforeMb: rss0,
        rssAfterLoadMb: rss1,
        totalRamMb: total,
        availBeforeMb: availBefore,
        availAfterLoadMb: availLoaded,
        lowMemory: low,
        backend: [embedder.backendName, embedder.modelInfo].whereType<String>().join(' · '),
        withQwen: QwenEngine.instance.isLoaded,
      );
      var text = await EmbedSpike.run(
        embedder,
        env,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
      );

      if (_withQwen) {
        setState(() => _status = 'Pinapasalita si Qwen habang naka-load ang embedder…');
        text = '$text\n\n${await _qwenCheck()}';
      }
      if (mounted) setState(() => _result = text);
    } catch (e) {
      debugPrint('Embed spike failed: $e');
      if (mounted) {
        setState(() => _error = 'Pumalya: $e\n(RAM ng app: ${DeviceMemory.appRssMb} MB)');
      }
    } finally {
      await embedder?.dispose();
      if (mounted) {
        setState(() {
          _busy = false;
          _status = null;
        });
      }
    }
  }

  /// Maikling sagot ni Qwen habang naka-load pa ang embedder (6 GB test).
  Future<String> _qwenCheck() async {
    final w = Stopwatch()..start();
    try {
      final buf = StringBuffer();
      await for (final t in QwenEngine.instance.generate(
        const [BrainMessage.user('Sabihin mo lang: ok')],
        maxTokens: 8,
      )) {
        buf.write(t);
      }
      return 'Qwen habang naka-load ang embedder: ✅ ${w.elapsedMilliseconds} ms · '
          '"${buf.toString().trim()}" · RAM ng app ${DeviceMemory.appRssMb} MB · '
          'libre ${await DeviceMemory.availRamMb() ?? '-'} MB';
    } catch (e) {
      return 'Qwen habang naka-load ang embedder: ❌ $e';
    }
  }

  Future<void> _copy() async {
    final r = _result;
    if (r == null) return;
    await Clipboard.setData(ClipboardData(text: r));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nakopya — i-paste mo sa chat kay Claude.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: ValueListenableBuilder<EmbedDownload?>(
          valueListenable: _store.progress,
          builder: (context, dl, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final spec in EmbedModels.all) _modelRow(spec, dl),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Kasabay si Qwen (6 GB test)'),
                subtitle: const Text('Nilo-load muna ang Zoe Lite / Plus na gamit mo.'),
                value: _withQwen,
                onChanged: _busy ? null : (v) => setState(() => _withQwen = v),
              ),
              if (_busy) ...[
                const SizedBox(height: 4),
                const LinearProgressIndicator(color: _lavender),
                if (_status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_status!, style: const TextStyle(fontSize: 12)),
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_error!, style: const TextStyle(color: _coral, fontSize: 13)),
                ),
              if (_result != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Resulta', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    TextButton.icon(
                      onPressed: _copy,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Kopyahin'),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F2FD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    _result!,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                ),
              ],
              const SizedBox(height: 4),
              const Text(
                'Spike lang: walang sine-save, hindi pa ginagamit sa chat (Z1b pa). '
                'Wi-Fi ang gamitin sa download.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modelRow(EmbedModelSpec spec, EmbedDownload? dl) {
    final ready = _ready[spec.id] ?? false;
    final mineDl = (dl != null && dl.specId == spec.id) ? dl : null;
    final mine = mineDl != null;
    final otherBusy = dl != null && !mine;
    final partial = _partialMb[spec.id] ?? 0;
    final String status;
    if (mineDl != null) {
      status = mineDl.verifying ? '🔍 Sine-check ang SHA-256…' : '⬇️ ${mineDl.percent}%';
    } else if (ready) {
      status = '✅ Handa';
    } else if (partial > 0) {
      status = '⏸️ $partial / ${spec.sizeMb} MB';
    } else {
      status = 'Wala pa';
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(spec.label, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
            '${spec.sizeMb} MB · ${spec.dims} dims · ${spec.license} · $status',
            style: TextStyle(fontSize: 12, color: ready ? _mint : Colors.black54),
          ),
          if (mineDl != null && !mineDl.verifying)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: LinearProgressIndicator(value: mineDl.percent / 100, color: _lavender),
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (!ready && !mine)
                OutlinedButton.icon(
                  onPressed: (_busy || otherBusy) ? null : () => _download(spec),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(partial > 0 ? 'Ituloy' : 'Download'),
                ),
              if (mineDl != null && !mineDl.verifying)
                OutlinedButton.icon(
                  onPressed: _store.cancel,
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  label: const Text('Itigil'),
                ),
              if (ready)
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: (_busy || dl != null) ? null : () => _run(spec),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Run'),
                ),
              if (ready || partial > 0)
                TextButton(
                  onPressed: (_busy || mine) ? null : () => _delete(spec),
                  child: const Text('Delete'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}