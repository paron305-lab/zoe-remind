import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/bank_example.dart';
import 'package:zoe_remind/database/repositories/example_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/example_bank.dart';

/// Developer › 16 (Z3): example bank — mga nagustuhang sagot ni Zoe.
///
///   • bilang + long-term memory ON/OFF + style line
///   • "Subukan ang pagpili": mensahe → aling halimbawa ang mapipili + cosine
///   • listahan (👍 like / 💬 implicit) + bura bawat isa / lahat
///   • "Kopyahin" → i-paste kay Claude (para ma-tune ang minSim)
class ExampleBankCard extends StatefulWidget {
  const ExampleBankCard({super.key});

  @override
  State<ExampleBankCard> createState() => _ExampleBankCardState();
}

class _ExampleBankCardState extends State<ExampleBankCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _coral = Color(0xFFF0768E);

  static const _samples = [
    'pagod na ako, may meeting pa bukas',
    'ang saya ko today',
    'nalulungkot ako',
    'I feel tired',
    'ang ganda ng panahon',
  ];

  final _repo = ExampleRepository();
  final _message = TextEditingController(text: _samples.first);
  List<BankExample> _items = const [];
  bool _memoryOn = true;
  String? _style;
  ZoeLanguage _language = ZoeLanguage.both;
  PickResult? _pick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ExampleRepository.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    ExampleRepository.changes.removeListener(_load);
    _message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = await _repo.all();
      final on = await SettingsRepository().isLongTermMemoryOn();
      final lang = await SettingsRepository().getLanguage();
      final style = await ExampleBank.instance.styleLine();
      if (!mounted) return;
      setState(() {
        _items = items;
        _memoryOn = on;
        _language = lang;
        _style = style;
      });
    } catch (e) {
      debugPrint('Example bank card load failed: $e');
    }
  }

  Future<void> _try() async {
    final text = _message.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    final r = await ExampleBank.instance.explain(text, language: _language);
    if (!mounted) return;
    setState(() {
      _pick = r;
      _busy = false;
    });
  }

  Future<void> _delete(BankExample e) async {
    if (e.id == null) return;
    await _repo.delete(e.id!);
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Burahin lahat ng halimbawa?'),
        content: const Text('Ang seeds (sariling linya ni Zoe) ay mananatili.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huwag')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Burahin')),
        ],
      ),
    );
    if (ok == true) await _repo.clear();
  }

  String _copyText() {
    final b = StringBuffer()
      ..writeln('Z3 example bank · ${_items.length} naka-save · seeds ${ExampleSeeds.all.length}'
          ' · memory ${_memoryOn ? 'ON' : 'OFF'} · minSim ${ExampleBank.minSim}'
          ' · max ${ExampleBank.maxExamples}')
      ..writeln('style: ${_style ?? '(wala pa — kailangan ng ${ExampleBank.minLikesForStyle} 👍)'}');
    final p = _pick;
    if (p != null) {
      b.writeln('pagpili "${_message.text.trim()}": ${p.note}');
      for (final s in p.picked) {
        b.writeln('  ${s.sim.toStringAsFixed(3)} [${s.example.source.name}/${s.example.lang}] '
            '${s.example.userText} → ${s.example.reply}');
      }
    }
    for (final e in _items) {
      b.writeln('- ${e.source.name} ${e.score.toStringAsFixed(1)} [${e.lang}] '
          '${e.userText} → ${e.reply}${e.vec == null ? ' (walang vector)' : ''}');
    }
    return b.toString();
  }

  String _icon(BankSource s) => switch (s) {
        BankSource.like => '👍',
        BankSource.implicit => '💬',
        BankSource.seed => '🌱',
      };

  @override
  Widget build(BuildContext context) {
    final pick = _pick;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_items.length} naka-save · ${ExampleSeeds.all.length} seeds · '
              'memory ${_memoryOn ? 'ON' : 'OFF (seeds lang)'}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              _style ?? 'Style: wala pa (kailangan ng ${ExampleBank.minLikesForStyle} 👍)',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const Divider(height: 20),
            TextField(
              controller: _message,
              decoration: const InputDecoration(isDense: true, labelText: 'Subukan ang pagpili'),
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
                  onPressed: _busy ? null : _try,
                  icon: const Icon(Icons.manage_search_rounded),
                  label: const Text('Pumili'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: _copyText())),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Kopyahin'),
                ),
                OutlinedButton.icon(
                  onPressed: _items.isEmpty ? null : _clear,
                  icon: const Icon(Icons.delete_sweep_rounded, color: _coral),
                  label: const Text('Burahin lahat'),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(color: _lavender),
            ],
            if (pick != null) ...[
              const SizedBox(height: 8),
              Text(pick.toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              for (final s in pick.picked)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${s.sim.toStringAsFixed(3)} ${_icon(s.example.source)} '
                    '"${s.example.userText}" → ${s.example.reply}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
            const Divider(height: 20),
            if (_items.isEmpty)
              const Text('Wala pang 👍. Mag-like ng sagot ni Zoe (Plus) sa chat.',
                  style: TextStyle(fontSize: 13))
            else
              for (final e in _items.take(30))
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '${_icon(e.source)} ${e.score.toStringAsFixed(1)} · "${e.userText}"\n'
                          '→ ${e.reply}${e.vec == null ? '  (walang vector pa)' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => _delete(e),
                    ),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}