import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/hope_seen_repository.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Developer › 19 (ZoeHope H1): ang zoe_hope.db sa phone.
///
///   • version, bilang ng linya, laki, nakopya ba ngayon, FTS4
///   • bilang bawat section × wika, at bawat topic (Wave 1)
///   • "Sample pick": section + slot + wika + style → isang linya at kung
///     aling baitang ng fallback ang nakahanap (exact / no_mood / … )
///   • "Kopyahin" → i-paste kay Claude
///
/// Walang ginagalaw sa Zoe Chat (companion_lines.json pa rin hanggang H2).
class HopeDbCard extends StatefulWidget {
  const HopeDbCard({super.key});

  @override
  State<HopeDbCard> createState() => _HopeDbCardState();
}

class _HopeDbCardState extends State<HopeDbCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  static const _sections = ['topic', 'level3', 'mood', 'reaction', 'smalltalk', 'humor', 'daily', 'boundary'];

  final _repo = HopeRepo.instance;
  final _seenRepo = HopeSeenRepository();

  HopeDbStatus? _status;
  String? _error;
  bool _busy = false;
  int _seenCount = 0;

  String _section = 'topic';
  List<String> _slots = const [];
  String? _slot;
  ZoeLanguage _lang = ZoeLanguage.both;
  TalkStyle? _style;
  final _picks = <String>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _busy = true);
    try {
      final s = await _repo.status();
      final slots = await _repo.slots(_section);
      final seen = await _seenRepo.count();
      if (!mounted) return;
      setState(() {
        _status = s;
        _slots = slots;
        _slot = slots.contains(_slot) ? _slot : (slots.isEmpty ? null : slots.first);
        _seenCount = seen;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _repo.openError ?? '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeSection(String s) async {
    setState(() {
      _section = s;
      _slot = null;
    });
    await _load();
  }

  Future<void> _pick({int times = 1}) async {
    final slot = _slot;
    if (slot == null) return;
    setState(() => _busy = true);
    final out = <String>[];
    for (var i = 0; i < times; i++) {
      final l = await _repo.pick(HopeQuery(
        section: _section,
        slot: slot,
        lang: _lang,
        style: _style,
        name: 'AC',
      ));
      out.add(l == null
          ? '✖ walang linya'
          : '${l.render(name: 'AC')}\n   ↳ ${l.rung} · ${l.lang}/${l.style}'
              '${l.mood == null ? '' : '/${l.mood}'}${l.humor == null ? '' : ' · ${l.humor}'}'
              ' · ${l.source} · ${l.uid}');
    }
    final seen = await _seenRepo.count();
    if (!mounted) return;
    setState(() {
      _picks.insertAll(0, out.reversed);
      if (_picks.length > 12) _picks.removeRange(12, _picks.length);
      _seenCount = seen;
      _busy = false;
    });
  }

  Future<void> _clearSeen() async {
    await _seenRepo.clear();
    await _load();
  }

  String _copyText() {
    final s = _status;
    final b = StringBuffer('ZoeHope DB (H1)\n');
    if (s != null) {
      b.writeln('version ${s.meta['version']} · schema ${s.meta['schema']} · built ${s.meta['built_at']}');
      b.writeln('${s.total} linya · ${s.phrases} phrases · '
          '${s.sizeBytes == null ? '?' : (s.sizeBytes! / 1048576).toStringAsFixed(2)} MB · ${s.openNote}');
      b.writeln('FTS4: ${s.fts}');
      for (final e in s.counts.entries) {
        b.writeln('  ${e.key}: ${e.value.entries.map((x) => '${x.key} ${x.value}').join(' · ')}');
      }
      b.writeln('topics: ${s.topics.entries.map((e) => '${e.key} ${e.value}').join(' · ')}');
    }
    b.writeln('hope_seen: $_seenCount');
    if (_picks.isNotEmpty) {
      b.writeln('Sample ($_section/${_slot ?? '-'}/${_lang.name}/${_style?.value ?? 'default'}):');
      for (final p in _picks) {
        b.writeln('- $p');
      }
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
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
                  child: Text('zoe_hope.db', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (_busy)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                IconButton(
                  onPressed: _busy ? null : _load,
                  icon: const Icon(Icons.refresh_rounded, color: _lavender),
                ),
              ],
            ),
            if (_error != null)
              Text('⚠️ $_error', style: const TextStyle(color: _coral, fontSize: 12))
            else if (s == null)
              const Text('checking…', style: small)
            else ...[
              Text(
                'v${s.meta['version']} · ${s.total} linya · ${s.phrases} phrases · '
                '${s.sizeBytes == null ? '?' : (s.sizeBytes! / 1048576).toStringAsFixed(2)} MB',
                style: const TextStyle(fontSize: 12, color: _mint, fontWeight: FontWeight.w600),
              ),
              Text('${s.openNote} · built ${s.meta['built_at']}', style: small),
              Text('FTS4: ${s.fts}', style: small),
              Text('hope_seen (nakita na): $_seenCount', style: small),
              const SizedBox(height: 6),
              const Text('Bawat section (EN · TL · Taglish):',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              for (final e in s.counts.entries)
                Text(
                  '  ${e.key}: ${e.value['english'] ?? 0} · ${e.value['tagalog'] ?? 0} · ${e.value['both'] ?? 0}',
                  style: small,
                ),
              if (s.topics.isNotEmpty) ...[
                const SizedBox(height: 4),
                const Text('Wave 1 topics:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text(s.topics.entries.map((e) => '${e.key} ${e.value}').join(' · '), style: small),
              ],
              const Divider(height: 20),
              const Text('Sample pick (pangalan = "AC")',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownButton<String>(
                    value: _section,
                    items: [
                      for (final x in _sections) DropdownMenuItem(value: x, child: Text(x, style: small)),
                    ],
                    onChanged: _busy ? null : (v) => v == null ? null : _changeSection(v),
                  ),
                  if (_slots.isNotEmpty)
                    DropdownButton<String>(
                      value: _slot,
                      items: [
                        for (final x in _slots) DropdownMenuItem(value: x, child: Text(x, style: small)),
                      ],
                      onChanged: _busy ? null : (v) => setState(() => _slot = v),
                    ),
                  DropdownButton<ZoeLanguage>(
                    value: _lang,
                    items: [
                      for (final x in ZoeLanguage.values)
                        DropdownMenuItem(value: x, child: Text(x.label, style: small)),
                    ],
                    onChanged: _busy ? null : (v) => setState(() => _lang = v ?? _lang),
                  ),
                  DropdownButton<String>(
                    value: _style?.value ?? 'default',
                    items: [
                      for (final x in ['default', 'diretso', 'malambing'])
                        DropdownMenuItem(value: x, child: Text(x, style: small)),
                    ],
                    onChanged: _busy ? null : (v) => setState(() => _style = TalkStyle.fromValue(v)),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _lavender),
                    onPressed: _busy || _slot == null ? null : () => _pick(),
                    icon: const Icon(Icons.casino_outlined, size: 18),
                    label: const Text('Pick'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy || _slot == null ? null : () => _pick(times: 5),
                    icon: const Icon(Icons.repeat_rounded, size: 18),
                    label: const Text('×5'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Clipboard.setData(ClipboardData(text: _copyText())),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Kopyahin'),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _clearSeen,
                    child: const Text('Burahin ang nakita'),
                  ),
                ],
              ),
              for (final p in _picks)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(p, style: small),
                ),
            ],
          ],
        ),
      ),
    );
  }
}