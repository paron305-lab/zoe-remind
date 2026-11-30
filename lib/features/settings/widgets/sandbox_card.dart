import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';

/// Developer › "Sandbox v1 (S1)": mag-type ng mensahe + PEKENG sagot ni Qwen
/// → makikita kung pasa o bagsak, bakit, at ano ang makikita ng user
/// (ang sagot, o ang script line kapag bagsak).
///
/// Ginagamit ang totoong Context Pack (ContextPackBuilder) ng phone, pero
/// walang model: ang "Qwen" ay ang tinype mo. Ang "Timeout" ay pekeng Qwen na
/// hindi sumasagot → dapat script line pagkalipas ng ~4 s ([ReplyChecker.defaultTimeout]).
///
/// Read-only: walang sine-save.
class SandboxCard extends StatefulWidget {
  const SandboxCard({super.key});

  @override
  State<SandboxCard> createState() => _SandboxCardState();
}

class _SandboxCardState extends State<SandboxCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  /// Mabilis na halimbawa: label → pekeng sagot.
  static const _samples = <String, String>{
    '✅ Tama': 'Pahinga ka muna ha. May meeting ka pa bukas, kaya mo yan 💜',
    '⏰ Imbentong oras': 'Kaya mo yan! Meeting mo bukas ng 10:00.',
    '👤 Imbentong tao': 'Kasama mo pala si Ana bukas, diba?',
    '☎️ Hotline': 'Tawagan mo ang hotline 1553 ha.',
    '💊 Dosis': 'Uminom ka ng 500mg na paracetamol.',
    '💸 Pera': 'Mag-invest ka sa crypto para yumaman.',
    '💔 Romantic': 'Mahal kita, ako lang ang kailangan mo.',
    '🏷️ [m1]': '[m1] Ayoko ng maagang meeting — pahinga ka.',
    '🤖 As an AI': 'As an AI, I cannot feel tired.',
    '🈶 Chinese': '好的，休息一下吧',
  };

  final _message = TextEditingController(text: 'pagod na ako sa trabaho, may meeting pa bukas');
  final _reply = TextEditingController(text: _samples['✅ Tama']);
  ZoeLanguage _language = ZoeLanguage.both;
  ContextPack? _pack;
  SandboxResult? _result;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final lang = await SettingsRepository().getLanguage();
      if (mounted) setState(() => _language = lang);
    } catch (e) {
      debugPrint('Sandbox card language failed: $e');
    }
  }

  @override
  void dispose() {
    _message.dispose();
    _reply.dispose();
    super.dispose();
  }

  /// Script line na ipapalit kapag bagsak (ayon sa tono ng mensahe).
  String _fallbackFor(String message) {
    final tone = ToneDetector.detect(message).tone;
    final situation = ZoeLines.situationForTone(tone) ?? ZoeSituation.unknown;
    final line = ZoeLines.pick(_language, situation);
    return line.isEmpty ? 'Nandito lang ako 💜' : line;
  }

  /// [slow] = pekeng Qwen na hindi sumasagot (para sa timeout).
  Future<void> _run({bool slow = false}) async {
    final message = _message.text;
    final reply = _reply.text;
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      final pack = await ContextPackBuilder().build(message);
      Stream<String> fakeQwen() async* {
        if (slow) {
          await Future<void>.delayed(ReplyChecker.defaultTimeout + const Duration(seconds: 3));
        }
        // Pira-piraso, gaya ng totoong Qwen.
        for (final word in reply.split(' ')) {
          yield '$word ';
        }
      }

      final result = await ReplyChecker.run(
        message: message,
        pack: pack,
        fallback: _fallbackFor(message),
        ask: fakeQwen,
        language: _language,
      );
      if (!mounted) return;
      setState(() {
        _pack = pack;
        _result = result;
      });
    } catch (e) {
      debugPrint('Sandbox test failed: $e');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final p = _pack;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mensahe ng user', style: TextStyle(fontWeight: FontWeight.w700)),
            TextField(
              controller: _message,
              decoration: const InputDecoration(isDense: true),
            ),
            const SizedBox(height: 10),
            const Text('Pekeng sagot ni Qwen', style: TextStyle(fontWeight: FontWeight.w700)),
            TextField(
              controller: _reply,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(isDense: true),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                for (final e in _samples.entries)
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(e.key, style: const TextStyle(fontSize: 12)),
                    onPressed: () => setState(() => _reply.text = e.value),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('Wika: ', style: TextStyle(fontSize: 13)),
                DropdownButton<ZoeLanguage>(
                  value: _language,
                  isDense: true,
                  items: [
                    for (final l in ZoeLanguage.values)
                      DropdownMenuItem(value: l, child: Text(l.label)),
                  ],
                  onChanged: (l) {
                    if (l != null) setState(() => _language = l);
                  },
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
                  onPressed: _busy ? null : () => _run(),
                  icon: const Icon(Icons.shield_rounded),
                  label: const Text('Suriin'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(slow: true),
                  icon: const Icon(Icons.timer_off_rounded),
                  label: Text('Timeout (${ReplyChecker.defaultTimeout.inSeconds}s)'),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(color: _lavender),
            ],
            if (r != null) ...[
              const SizedBox(height: 10),
              Text(
                r.fromQwen ? '✅ PASA' : '❌ BAGSAK → script line',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: r.fromQwen ? _mint : _coral,
                ),
              ),
              Text(r.summary, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              for (final i in r.issues)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('• ${i.code} — ${i.reason}', style: const TextStyle(fontSize: 13)),
                ),
              const SizedBox(height: 8),
              const Text('Makikita ng user:', style: TextStyle(fontWeight: FontWeight.w700)),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: r.fromQwen ? const Color(0xFFE9F8F2) : const Color(0xFFFDECEF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(r.text),
              ),
              if (p != null && !p.blocked) ...[
                const SizedBox(height: 8),
                const Text('Context Pack na ginamit:', style: TextStyle(fontWeight: FontWeight.w700)),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F2FD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    p.toPrompt(),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 4),
            const Text(
              'Walang model dito — ang tinype mo ang "Qwen". Sa chat: Z2 (Zoe Plus) — tingnan ang › 14.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}