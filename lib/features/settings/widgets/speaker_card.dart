import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/speak_gate.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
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
/// prompt), at bilis ng pagsagot. Switch na "Sukat (timeout 60 s)" →
/// hinahayaang matapos si Qwen para makita ang TOTOONG oras.
///
/// Dec 5: pagpili ng threads (4 / 6 / 8) at chunk (128 / 256 / 512) → nilo-load
/// ulit si Qwen. Sa RAM lang (bumabalik sa default pagsara ng app) — para
/// mahanap ang pinakamabilis na setting sa phone, saka gagawing default.
///
/// chat-0: switch na "Naaalala ang simula ng prompt" (PromptCache) para
/// maikumpara ang bilis ng may cache at wala, at "Sukatin ang hula" = gaano
/// katagal hulaan ni Qwen kung ano ang gusto ng user (Lite at Plus).
///
/// chat-2: "Mga sagot sa totoong chat" ([SpeakLog]) — makipag-usap muna sa Zoe
/// Chat, saka bumalik dito: bawat sagot, sino ang nagsalita (Qwen / script),
/// ilang segundo, at bakit bagsak. "I-reset ang bilis" = kalimutan ang sukat ng
/// [SpeakGate] (hihintayin ulit si Qwen).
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
  static const _measureTimeout = Duration(seconds: 60);

  /// chat-0: mga mensaheng hindi nakikilala ng code (kay Qwen napupunta).
  static const _guesses = ['what do you mean', 'ang ganda ng panahon', 'bibili pa ako ng gatas sa Sabado'];
  int _queued = 0;
  final _rows = <_Row>[];
  final _guessRows = <String>[];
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
    final usage = '${QwenEngine.instance.lastUsageLine}\nsimula: ${QwenEngine.instance.lastPrefix}';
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

  /// chat-0: oras ng hula ng intent (gumagana sa Lite at Plus).
  Future<void> _runGuesses() async {
    setState(() {
      _busy = true;
      _guessRows.clear();
    });
    final engine = QwenEngine.instance;
    final classifier = IntentClassifier();
    for (final m in _guesses) {
      await engine.stopAndWait();
      await classifier.label(m);
      await engine.stopAndWait();
      if (!mounted) return;
      setState(() => _guessRows.add('> $m\n${IntentClassifier.lastResult}\n'
          '${engine.lastUsageLine}\nsimula: ${engine.lastPrefix}'));
    }
    if (mounted) setState(() => _busy = false);
  }

  String get _runtime {
    final engine = QwenEngine.instance;
    final build = engine.runtimeBuild ?? 'hindi pa naka-load';
    return 'llama.cpp: ${build.length > 60 ? '${build.substring(0, 60)}…' : build}'
        ' · threads ${engine.runtimeThreads ?? '?'}'
        ' · cache ng simula ${InferenceConfig.promptCache ? 'ON' : 'OFF'}';
  }

  Future<void> _flush() async {
    final sent = await ReportService.instance.flush();
    final queued = await ReportService.instance.queued();
    if (!mounted) return;
    setState(() => _queued = queued);
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text('Naipadala: $sent · natira: $queued')));
  }

  // ───────────── chat-2: mga sagot sa totoong chat ─────────────

  String get _gateLine => SpeakGate.instance.describe(
        feeling: InferenceConfig.speakTimeout,
        talk: InferenceConfig.talkTimeout,
      );

  String _logTextAll() => [
        'Zoe Chat log · ${QwenEngine.instance.loadedModelName ?? 'walang model'} · ${_language.label}',
        'threads ${InferenceConfig.qwenThreads} · chunk ${InferenceConfig.qwenChunk} · cpu ${Platform.numberOfProcessors}',
        _runtime,
        _gateLine,
        'huling sagot: ${QwenEngine.instance.lastUsageLine}',
        'simula: ${QwenEngine.instance.lastPrefix}',
        '---',
        if (SpeakLog.rows.isEmpty) 'wala pa' else ...SpeakLog.rows,
      ].join('\n');

  Future<void> _resetGate() async {
    SpeakGate.instance.reset();
    try {
      await SettingsRepository().setValue(ChatPreviewBrain.gateKey, SpeakGate.instance.export());
    } catch (e) {
      debugPrint('SpeakGate reset failed: $e');
    }
    if (mounted) setState(() {});
  }

  Widget _chatLog() => Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFFF4F2FD), borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mga sagot sa totoong chat (chat-2)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            Text(_gateLine, style: const TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 4),
            if (SpeakLog.rows.isEmpty)
              const Text('Wala pa. Makipag-usap muna sa Zoe Chat, saka bumalik dito.', style: TextStyle(fontSize: 12))
            else
              for (final r in SpeakLog.rows.reversed.take(6)) Text('• $r', style: const TextStyle(fontSize: 11)),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: _logTextAll())),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyahin ang log'),
                ),
                TextButton.icon(
                  onPressed: _resetGate,
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('I-reset ang bilis'),
                ),
              ],
            ),
          ],
        ),
      );

  String _copyText() {
    final b = StringBuffer()
      ..writeln('Z2 speaker test · ${QwenEngine.instance.loadedModelName ?? 'walang model'}'
          ' · timeout ${InferenceConfig.speakTimeout.inSeconds}s · ${_language.label}'
          ' · Z3 halimbawa ${_examples ? 'ON (max ${ExampleBank.maxExamples})' : 'OFF'}'
          '${_measure ? ' · SUKAT (timeout ${_measureTimeout.inSeconds}s)' : ''}')
      ..writeln('threads ${InferenceConfig.qwenThreads} · chunk ${InferenceConfig.qwenChunk}'
          ' · cpu ${Platform.numberOfProcessors} · $_loadNote')
      ..writeln(_runtime);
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
    if (_guessRows.isNotEmpty) b.writeln('--- HULA');
    for (final g in _guessRows) {
      b.writeln(g);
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
            _chatLog(),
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
              title: Text('Sukat (timeout ${_measureTimeout.inSeconds} s)', style: const TextStyle(fontSize: 13)),
              subtitle: Text(
                _measure ? 'hinahayaang matapos si Qwen — totoong oras' : 'timeout ${InferenceConfig.speakTimeout.inSeconds}s gaya ng chat',
                style: const TextStyle(fontSize: 12),
              ),
              value: _measure,
              onChanged: _busy ? null : (v) => setState(() => _measure = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Naaalala ang simula ng prompt (chat-0)', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                InferenceConfig.promptCache ? 'bagong mensahe lang ang binabasa' : 'buong prompt bawat mensahe (dati)',
                style: const TextStyle(fontSize: 12),
              ),
              value: InferenceConfig.promptCache,
              onChanged: _busy ? null : (v) => setState(() => InferenceConfig.promptCache = v),
            ),
            _picker('Threads', _threadOptions, InferenceConfig.qwenThreads, (v) => _apply(threads: v)),
            _picker('Chunk', _chunkOptions, InferenceConfig.qwenChunk, (v) => _apply(chunk: v)),
            Text(
              'CPU: ${Platform.numberOfProcessors} cores · nilo-load ulit si Qwen kapag binago (sa RAM lang)',
              style: const TextStyle(fontSize: 11, color: Colors.black45),
            ),
            Text(_runtime, style: const TextStyle(fontSize: 11, color: Colors.black45)),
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
                  onPressed: _busy || _reloading ? null : _runGuesses,
                  icon: const Icon(Icons.help_outline_rounded),
                  label: const Text('Sukatin ang hula'),
                ),
                OutlinedButton.icon(
                  onPressed: _rows.isEmpty && _guessRows.isEmpty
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
            for (final g in _guessRows) ...[
              const Divider(height: 20),
              SelectableText(g, style: const TextStyle(fontSize: 12)),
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