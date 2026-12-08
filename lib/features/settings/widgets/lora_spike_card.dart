import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/lora/lora_models.dart';
import 'package:zoe_remind/ai/lora/lora_spike.dart';
import 'package:zoe_remind/ai/lora/lora_store.dart';
import 'package:zoe_remind/ai/lora/zoe_voice.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';

/// Developer › 18: A/B ng boses ni Zoe (LoRA) sa ibabaw ni Zoe Plus.
///
///   [Download]         → huggingface.co + SHA-256 (models/lora/, ~21 MB).
///                        Z5d-2: kusang dina-download na kasama ng Zoe Plus.
///   [Patakbuhin A/B]   → Z5d-2: SALITAN bawat tanong —
///                          base → pahinga 3 s → LoRA → pahinga 3 s → susunod.
///                        6 na Zoe-type na tanong (LoraSpike.prompts).
///                        Hatol bawat sagot: haba, Sandbox, umiwas, mood, wika.
///   "Totoong Zoe prompt" → ZoeSpeaker (Context Pack + Sandbox) imbes na
///                        maikling prompt — mas mabagal (~20 s bawat isa).
///   [Kopyahin]         → i-paste kay Claude
///
/// Z5d: built-in na ang boses ni Zoe sa chat (Zoe Plus, scale 0.5). Habang
/// tumatakbo ang A/B, hawak ng card ang adapter (tunay na base ang "base");
/// pagkatapos (pati kapag pumalya) → `releaseLora()` → babalik ang boses ni
/// Zoe sa susunod na sagot. [Delete] dito → kusang ida-download ulit kapag
/// Zoe Plus ang gamit (Settings › Delete ng Zoe Plus ang tunay na pagbura).
class LoraSpikeCard extends StatefulWidget {
  const LoraSpikeCard({super.key});

  @override
  State<LoraSpikeCard> createState() => _LoraSpikeCardState();
}

class _LoraSpikeCardState extends State<LoraSpikeCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  final _store = LoraStore.instance;
  final _spec = LoraModels.zoeVoiceV1;

  bool _ready = false;
  String _plus = 'tinitingnan…';
  double _scale = ZoeVoice.scale;
  bool _realPrompt = false;
  bool _busy = false;
  String? _status;
  String? _error;
  LoraSpikeEnv? _env;
  final _runs = <LoraRun>[];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final ready = await _store.isReady(_spec);
      final plus = await ZoeSpeaker.plusDiagnosis();
      if (!mounted) return;
      setState(() {
        _ready = ready;
        _plus = plus;
      });
    } catch (e) {
      debugPrint('LoRA A/B refresh failed: $e');
    }
  }

  Future<void> _download() async {
    setState(() => _error = null);
    final err = await _store.download(_spec);
    if (!mounted) return;
    setState(() => _error = err);
    await _refresh();
  }

  Future<void> _delete() async {
    final engine = QwenEngine.instance;
    await engine.clearLora();
    await _store.delete(_spec);
    engine.releaseLora();
    await _refresh();
  }

  void _say(String s) {
    if (mounted) setState(() => _status = s);
  }

  /// Isang takbo, maikling prompt: system + tanong, maxTokens 48.
  /// Sinusuri rin ng Sandbox (laban sa tanong lang — walang memory).
  Future<LoraRun> _short(LoraPrompt p, double scale) async {
    final engine = QwenEngine.instance;
    await engine.stopAndWait();
    final watch = Stopwatch()..start();
    final buf = StringBuffer();
    var timedOut = false;
    String? error;
    final timer = Timer(LoraSpike.timeout, () {
      timedOut = true;
      engine.stop();
    });
    try {
      await for (final t in engine.generate(
        [const BrainMessage.system(LoraSpike.systemPrompt), BrainMessage.user(p.text)],
        maxTokens: LoraSpike.maxTokens,
      )) {
        buf.write(t);
      }
    } catch (e) {
      error = '$e';
    } finally {
      timer.cancel();
    }
    watch.stop();
    await engine.stopAndWait();
    final text = buf.toString();
    bool? pass;
    String? summary;
    if (error == null && !timedOut && text.trim().isNotEmpty) {
      (pass, summary) = LoraSpike.sandboxCheck(p, text);
    }
    return LoraRun(
      prompt: p,
      scale: scale,
      text: text,
      elapsed: watch.elapsed,
      usage: QwenEngine.usageLine(engine.lastUsage),
      timedOut: timedOut,
      error: error,
      sandbox: summary,
      sandboxPass: pass,
    );
  }

  /// Isang takbo, totoong Zoe prompt: ZoeSpeaker (Context Pack + Sandbox).
  /// Hawak ng card ang adapter, kaya hindi ito pinapalitan ng `voice: true`.
  Future<LoraRun> _real(LoraPrompt p, double scale) async {
    final engine = QwenEngine.instance;
    await engine.stopAndWait();
    final watch = Stopwatch()..start();
    try {
      final pack = await ContextPackBuilder().build(p.text);
      final r = await ZoeSpeaker.instance.speak(
        p.text,
        pack: pack,
        fallback: '—',
        language: ZoeLanguage.both,
        useExamples: false, // pareho sa base at LoRA, mas mabilis
        timeout: LoraSpike.timeout,
      );
      watch.stop();
      await engine.stopAndWait();
      final raw = r.raw.trim();
      final timedOut = r.summary.contains('timeout');
      return LoraRun(
        prompt: p,
        scale: scale,
        text: raw.isEmpty ? r.text : raw,
        elapsed: watch.elapsed,
        usage: QwenEngine.usageLine(engine.lastUsage),
        timedOut: timedOut,
        sandbox: '${r.fromQwen ? '✅' : '❌'} ${r.summary}',
        sandboxPass: timedOut || raw.isEmpty ? null : r.fromQwen,
      );
    } catch (e) {
      watch.stop();
      await engine.stopAndWait();
      return LoraRun(prompt: p, scale: scale, text: '', elapsed: watch.elapsed, error: '$e');
    }
  }

  Future<LoraRun> _one(LoraPrompt p, double scale) =>
      _realPrompt ? _real(p, scale) : _short(p, scale);

  /// Pahinga sa pagitan ng mga takbo. false = umalis na sa screen.
  Future<bool> _rest() async {
    _say('Pahinga ${LoraSpike.rest.inSeconds} s…');
    await Future<void>.delayed(LoraSpike.rest);
    return mounted;
  }

  Duration? _longer(Duration? a, Duration b) => a == null || b > a ? b : a;

  Future<void> _runAb() async {
    final engine = QwenEngine.instance;
    setState(() {
      _busy = true;
      _error = null;
      _runs.clear();
      _env = null;
    });
    Duration? apply;
    Duration? clear;
    String? loraError;
    var rssBase = 0, rssLora = 0, rssClear = 0;
    int? availBase, availLora;
    try {
      if (!await _store.isReady(_spec)) throw const BrainException('I-download muna ang adapter.');
      _say('Nilo-load si Qwen…');
      await engine.stopAndWait();
      await engine.clearLora(); // siguradong base muna
      await engine.load();
      if (!_spec.fitsModel(engine.loadedModelName)) {
        throw BrainException('Naka-load: ${engine.loadedModelName ?? 'wala'} — kailangan ang Zoe Plus '
            "(Qwen3.5-2B). Piliin ang Zoe Plus sa Settings › Zoe's Brain.");
      }
      if (_realPrompt) await ZoeSpeaker.instance.warmUp();
      rssBase = DeviceMemory.appRssMb;
      availBase = await DeviceMemory.availRamMb();
      final path = await LoraStore.pathOf(_spec);
      final n = LoraSpike.prompts.length;

      // Salitan: base → pahinga → LoRA → pahinga → susunod na tanong.
      for (var i = 0; i < n; i++) {
        final p = LoraSpike.prompts[i];
        if (i > 0 && !await _rest()) return;

        // 1) Base
        final w = Stopwatch()..start();
        await engine.clearLora();
        clear = _longer(clear, w.elapsed);
        _say('${i + 1}/$n base: ${p.text}');
        final base = await _one(p, 0);
        if (!mounted) return;
        setState(() => _runs.add(base));
        if (!await _rest()) return;

        // 2) LoRA
        try {
          await engine.setLora(path, scale: _scale, fits: _spec.fitsModel);
          final a = engine.lastLoraApply;
          if (a != null) apply = _longer(apply, a);
          if (i == 0) {
            rssLora = DeviceMemory.appRssMb;
            availLora = await DeviceMemory.availRamMb();
          }
        } catch (e) {
          loraError = '$e';
          break;
        }
        _say('${i + 1}/$n LoRA ${_scale.toStringAsFixed(1)}: ${p.text}');
        final lora = await _one(p, _scale);
        if (!mounted) return;
        setState(() => _runs.add(lora));
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      // Laging alisin, tapos ibalik sa auto (Z5d: boses ni Zoe sa chat).
      final w = Stopwatch()..start();
      await engine.clearLora();
      clear = _longer(clear, w.elapsed);
      rssClear = DeviceMemory.appRssMb;
      engine.releaseLora();
      if (mounted) {
        setState(() {
          _busy = false;
          _status = null;
          _env = LoraSpikeEnv(
            adapterLabel: _spec.label,
            adapterMb: _spec.sizeMb,
            modelName: engine.loadedModelName,
            scale: _scale,
            realPrompt: _realPrompt,
            backend: engine.backendName,
            applyTime: apply,
            clearTime: clear,
            rssBaseMb: rssBase,
            rssLoraMb: rssLora,
            rssAfterClearMb: rssClear,
            availBaseMb: availBase,
            availLoraMb: availLora,
            threads: InferenceConfig.threads,
            chunk: InferenceConfig.promptChunk,
            error: loraError ?? engine.loraError,
          );
        });
      }
    }
  }

  String _copyText() {
    final env = _env;
    final head = 'cpu ${Platform.numberOfProcessors} · plus: $_plus';
    if (env == null) return '$head\n${_error ?? 'walang resulta'}';
    return '$head\n${_error == null ? '' : 'error: $_error\n'}${LoraSpike.report(env, _runs)}';
  }

  @override
  Widget build(BuildContext context) {
    final env = _env;
    final perRun = _realPrompt ? 20 : 6; // tantiyang segundo bawat takbo
    final minutes = ((LoraSpike.prompts.length * 2 * (perRun + LoraSpike.rest.inSeconds)) / 60).ceil();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_spec.label, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('${_spec.sizeMb} MB · ${_spec.license} · base ${_spec.baseModel}',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 4),
            Text(_spec.note, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Text(
              _plus.startsWith('ok') ? '✅ $_plus' : '⚪ $_plus — kailangan ang Zoe Plus',
              style: TextStyle(fontSize: 13, color: _plus.startsWith('ok') ? _mint : _coral),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<LoraDownload?>(
              valueListenable: _store.progress,
              builder: (context, dl, _) {
                if (dl != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dl.verifying ? 'Sinusuri ang SHA-256…' : 'Dina-download… ${dl.percent}%'),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: dl.verifying ? null : dl.percent / 100,
                        color: _lavender,
                      ),
                      TextButton(onPressed: _store.cancel, child: const Text('Itigil')),
                    ],
                  );
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_ready)
                      const Text('✅ Nasa phone ang adapter', style: TextStyle(color: _mint))
                    else
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: _lavender),
                        onPressed: _busy ? null : _download,
                        icon: const Icon(Icons.download_rounded),
                        label: Text('Download (${_spec.sizeMb} MB)'),
                      ),
                    if (_ready)
                      TextButton(onPressed: _busy ? null : _delete, child: const Text('Delete')),
                    if (!_ready && ZoeVoice.lastDownloadError != null)
                      Text('huling auto-download: ${ZoeVoice.lastDownloadError}',
                          style: const TextStyle(fontSize: 12, color: _coral)),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            const Text('Scale (lakas ng adapter) — sa chat: 0.5', style: TextStyle(fontSize: 13)),
            Wrap(
              spacing: 6,
              children: [
                for (final s in LoraModels.scales)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(s.toStringAsFixed(1)),
                    selected: _scale == s,
                    onSelected: _busy ? null : (_) => setState(() => _scale = s),
                  ),
              ],
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Totoong Zoe prompt', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                _realPrompt
                    ? 'Context Pack + Sandbox (gaya ng chat) — ~20 s bawat takbo'
                    : 'maikling prompt (${LoraSpike.maxTokens} tok) — mabilis, pang-sukat ng LoRA',
                style: const TextStyle(fontSize: 12),
              ),
              value: _realPrompt,
              onChanged: _busy ? null : (v) => setState(() => _realPrompt = v),
            ),
            Text(
              '${LoraSpike.prompts.length} tanong · salitan base → LoRA · pahinga '
              '${LoraSpike.rest.inSeconds} s · ~$minutes min',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy || !_ready ? null : _runAb,
                  icon: const Icon(Icons.compare_arrows_rounded),
                  label: const Text('Patakbuhin A/B'),
                ),
                OutlinedButton.icon(
                  onPressed: env == null && _error == null
                      ? null
                      : () => Clipboard.setData(ClipboardData(text: _copyText())),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Kopyahin'),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 8),
              if (_status != null) Text(_status!, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: _runs.length / (LoraSpike.prompts.length * 2),
                color: _lavender,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: _coral)),
            ],
            if (env != null) ...[
              const Divider(height: 20),
              Text(LoraSpike.verdict(env, _runs), style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                'apply ${env.applyTime?.inMilliseconds ?? '?'} ms · alis ${env.clearTime?.inMilliseconds ?? '?'} ms'
                ' · RAM ${env.rssBaseMb} → ${env.rssLoraMb} MB',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
            for (final p in LoraSpike.prompts)
              if (_runs.any((r) => r.prompt.id == p.id)) ...[
                const Divider(height: 20),
                Text('> ${p.text}', style: const TextStyle(fontWeight: FontWeight.w700)),
                for (final r in _runs.where((r) => r.prompt.id == p.id)) ...[
                  const SizedBox(height: 4),
                  Text(
                    '[${r.label}] ${r.error != null ? 'error' : r.timedOut ? 'timeout' : '${(r.elapsed.inMilliseconds / 1000).toStringAsFixed(1)}s'}'
                    '${r.sandbox == null ? '' : ' · ${r.sandbox}'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: r.isBase ? Colors.black54 : _lavender,
                    ),
                  ),
                  Text(r.usage, style: const TextStyle(fontSize: 11, color: Colors.black45)),
                  SelectableText(r.error ?? r.text.trim(), style: const TextStyle(fontSize: 13)),
                  Text(
                    LoraSpike.grade(r).line,
                    style: TextStyle(
                      fontSize: 12,
                      color: LoraSpike.grade(r).good ? _mint : _coral,
                    ),
                  ),
                ],
              ],
          ],
        ),
      ),
    );
  }
}