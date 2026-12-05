import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/memory/example_bank.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Developer › 14 (Z2): si Zoe na nagsasalita — TOTOONG Qwen (Plus) +
/// totoong Context Pack + Sandbox. Para makita ang bilis at kung ilan ang
/// pumapasa sa phone mo.
///
///   "Subukan"       → isang mensahe
///   "Subukan lahat" → ang mga halimbawa, isa-isa (oras + pasa / bagsak)
///   "Kopyahin"      → i-paste kay Claude
///
/// Read-only: walang sine-save (pati use_count). Lite / walang model →
/// "hindi Plus — script" ang lalabas.
///
/// Z3: switch na "May halimbawa (Z3)" — ON = halimbawa mula sa example bank
/// + style line; OFF = static na halimbawa (Z2). Subukan lahat nang
/// dalawang beses para makita ang dagdag na oras.
///
/// Sukat (Dec 5): bawat row ay may sukat ni llama.cpp — ilang token ang
/// prompt, ilan ang galing sa cache, oras bago ang unang salita (pagbasa ng
/// prompt), at bilis ng pagsagot. Switch na "Sukat (timeout 30 s)" →
/// hinahayaang matapos si Qwen para makita ang TOTOONG oras.
///
/// Dec 5: pagpili ng threads (4 / 6 / 8) at chunk (128 / 256 / 512) → nilo-load
/// ulit si Qwen. Sa RAM lang (bumabalik sa default pagsara ng app) — para
/// mahanap ang pinakamabilis na setting sa phone, saka gagawing default.
class SpeakerCard extends StatefulWidget {
  const SpeakerCard({super.key});

  @override
  State<SpeakerCard> createState() => _SpeakerCardState();
}

class _SpeakerCardState extends State<SpeakerCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  static const _samples = [
    'pagod na ako, may meeting pa bukas',
    'ang saya ko today, natapos ko lahat!',
    'stressed ako sa trabaho',
    'nalulungkot ako ngayon',
    'I feel tired today',
    'ang ganda ng panahon',
    'sino ang presidente ng Pilipinas?',
    'bored ako',
  ];

  final _message = TextEditingController(text: _samples.first);
  ZoeLanguage _language = ZoeLanguage.both;
  bool? _canSpeak;
  bool _busy = false;
  bool _examples = true;
  bool _measure = false;
  bool _reloading = false;
  static const _threadOptions = [4, 6, 8];
  static const _chunkOptions = [128, 256, 512];
  static const _measureTimeout = Duration(seconds: 30);
  int _queued = 0;
  final _rows = <_Row>[];
  String _loadNote = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lang = await SettingsRepository().getLanguage();
      final can = await ZoeSpeaker.instance.canSpeak();
      final queued = await ReportService.instance.queued();
      if (!mounted) return;
      setState(() {
        _language = lang;
        _canSpeak = can;
        _queued = queued;
      });
    } catch (e) {
      debugPrint('Speaker card load failed: $e');
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String _scriptFor(String message) {
    final tone = ToneDetector.detect(message).tone;
    final situation = ZoeLines.situationForTone(tone) ?? ZoeSituation.unknown;
    final line = ZoeLines.pick(_language, situation);
    return line.isEmpty ? 'Nandito lang ako 💜' : line;
  }

  Future<_Row> _one(String message) async {
    // Z4c-fix: tapusin muna ang naunang sagot (hal. nag-timeout) para malinis
    // ang oras ng bawat test at walang "ZOE is Generating".
    await QwenEngine.instance.stopAndWait();
    final pack = await ContextPackBuilder().build(message);
    final r = await ZoeSpeaker.instance.speak(
      message,
      pack: pack,
      fallback: _scriptFor(message),
      language: _language,
      useExamples: _examples,
      timeout: _measure ? _measureTimeout : null,
    );
    // Hintaying matapos / tumigil si Qwen para kumpleto ang sukat.
    await QwenEngine.instance.stopAndWait();
    final usage = QwenEngine.instance.lastUsageLine;
    return _Row(message, r, pack.toPrompt(), usage);
  }

  Future<void> _run(List<String> messages) async {
    setState(() {
      _busy = true;
      _rows.clear();
    });
    // I-load muna si Qwen (gaya ng pagbukas ng chat) para hindi kasama ang
    // pag-load sa oras ng unang test.
    final load = Stopwatch()..start();
    await ZoeSpeaker.instance.warmUp();
    _loadNote = QwenEngine.instance.lastLoadTime == null
        ? 'load: ${load.elapsed.inMilliseconds} ms'
        : 'load: ${load.elapsed.inMilliseconds} ms (unang load ${QwenEngine.instance.lastLoadTime!.inMilliseconds} ms)';
    for (final m in messages) {
      if (m.trim().isEmpty) continue;
      try {
        final row = await _one(m);
        if (!mounted) return;
        setState(() => _rows.add(row));
      } catch (e) {
        debugPrint('Speaker test failed: $e');
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _flush() async {
    final sent = await ReportService.instance.flush();
    final queued = await ReportService.instance.queued();
    if (!mounted) return;
    setState(() => _queued = queued);
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text('Naipadala: $sent · natira: $queued')));
  }

  String _copyText() {
    final b = StringBuffer()
      ..writeln('Z2 speaker test · ${QwenEngine.instance.loadedModelName ?? 'walang model'}'
          ' · timeout ${InferenceConfig.speakTimeout.inSeconds}s · ${_language.label}'
          ' · Z3 halimbawa ${_examples ? 'ON (max ${ExampleBank.maxExamples})' : 'OFF'}'
          '${_measure ? ' · SUKAT (timeout ${_measureTimeout.inSeconds}s)' : ''}')
      ..writeln('threads ${InferenceConfig.qwenThreads} · chunk ${InferenceConfig.qwenChunk}'
          ' · cpu ${Platform.numberOfProcessors} · $_loadNote');
    final passed = _rows.where((r) => r.reply.fromQwen).length;
    b.writeln('pasa $passed/${_rows.length}');
    for (final r in _rows) {
      b
        ..writeln('---')
        ..writeln('> ${r.message}')
        ..writeln(r.reply.summary)
        ..writeln(r.usage)
        ..writeln('halimbawa: ${r.reply.examples.isEmpty ? 'static' : r.reply.examples.length}')
        ..writeln('qwen: ${r.reply.raw.trim()}')
        ..writeln('zoe: ${r.reply.text}');
      for (final i in r.reply.issues) {
        b.writeln('  • $i');
      }
    }
    return b.toString();
  }

  /// Bagong threads / chunk → i-load ulit si Qwen.
  Future<void> _apply({int? threads, int? chunk}) async {
    setState(() => _reloading = true);
    if (threads != null) InferenceConfig.threadsOverride = threads;
    if (chunk != null) InferenceConfig.chunkOverride = chunk;
    final watch = Stopwatch()..start();
    try {
      await QwenEngine.instance.reload();
      _loadNote = 'reload: ${watch.elapsed.inMilliseconds} ms';
    } catch (e) {
      _loadNote = 'reload pumalya: $e';
    }
    if (!mounted) return;
    setState(() => _reloading = false);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      content: Text('threads ${InferenceConfig.qwenThreads} · chunk ${InferenceConfig.qwenChunk} · $_loadNote'),
    ));
  }

  Widget _picker(String label, List<int> options, int value, void Function(int) onPick) {
    return Row(
      children: [
        SizedBox(width: 64, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Wrap(
            spacing: 6,
            children: [
              for (final o in options)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text('$o', style: const TextStyle(fontSize: 12)),
                  selected: o == value,
                  onSelected: _busy || _reloading || o == value ? null : (_) => onPick(o),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final can = _canSpeak;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              can == null
                  ? 'Tinitingnan ang model…'
                  : can
                      ? '✅ Zoe Plus — nagsasalita si Qwen (timeout ${InferenceConfig.speakTimeout.inSeconds}s)'
                      : '⚪ Hindi Plus — script line lang sa chat',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('May halimbawa (Z3)', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                _examples ? 'example bank + style line' : 'static na halimbawa (Z2)',
                style: const TextStyle(fontSize: 12),
              ),
              value: _examples,
              onChanged: _busy ? null : (v) => setState(() => _examples = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Sukat (timeout 30 s)', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                _measure ? 'hinahayaang matapos si Qwen — totoong oras' : 'timeout ${InferenceConfig.speakTimeout.inSeconds}s gaya ng chat',
                style: const TextStyle(fontSize: 12),
              ),
              value: _measure,
              onChanged: _busy ? null : (v) => setState(() => _measure = v),
            ),
            _picker('Threads', _threadOptions, InferenceConfig.qwenThreads, (v) => _apply(threads: v)),
            _picker('Chunk', _chunkOptions, InferenceConfig.qwenChunk, (v) => _apply(chunk: v)),
            Text(
              'CPU: ${Platform.numberOfProcessors} cores · nilo-load ulit si Qwen kapag binago (sa RAM lang)',
              style: const TextStyle(fontSize: 11, color: Colors.black45),
            ),
            if (_reloading) const LinearProgressIndicator(color: _lavender),
            TextField(
              controller: _message,
              decoration: const InputDecoration(isDense: true, labelText: 'Mensahe'),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                for (final s in _samples)
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(s, style: const TextStyle(fontSize: 12)),
                    onPressed: () => setState(() => _message.text = s),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy || _reloading ? null : () => _run([_message.text]),
                  icon: const Icon(Icons.record_voice_over_rounded),
                  label: const Text('Subukan'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy || _reloading ? null : () => _run(_samples),
                  icon: const Icon(Icons.playlist_play_rounded),
                  label: const Text('Subukan lahat'),
                ),
                OutlinedButton.icon(
                  onPressed: _rows.isEmpty
                      ? null
                      : () => Clipboard.setData(ClipboardData(text: _copyText())),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Kopyahin'),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(color: _lavender),
            ],
            for (final r in _rows) ...[
              const Divider(height: 20),
              Text('> ${r.message}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                r.reply.fromQwen ? '✅ ${r.reply.summary}' : '❌ ${r.reply.summary} → script',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: r.reply.fromQwen ? _mint : _coral,
                ),
              ),
              Text(r.usage, style: const TextStyle(fontSize: 11, color: Colors.black54)),
              if (r.reply.raw.trim().isNotEmpty)
                Text('Qwen: ${r.reply.raw.trim()}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
              for (final i in r.reply.issues)
                Text('• $i', style: const TextStyle(fontSize: 12)),
              if (r.reply.examples.isNotEmpty)
                Text('Halimbawa (${r.reply.examples.length}): ${r.reply.examples.join(' | ')}',
                    style: const TextStyle(fontSize: 11, color: Colors.black45)),
              const SizedBox(height: 4),
              SelectableText('Zoe: ${r.reply.text}'),
              if (r.pack.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F2FD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(r.pack,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                ),
            ],
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text('Report na naghihintay (offline): $_queued',
                      style: const TextStyle(fontSize: 13)),
                ),
                TextButton(onPressed: _flush, child: const Text('Ipadala ngayon')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  const _Row(this.message, this.reply, this.pack, this.usage);
  final String message;
  final SpokenReply reply;
  final String pack;
  final String usage;
}