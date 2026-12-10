import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/phrase_vectors.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// Developer › 20 (ZoeHope H2c): **Flow preview** — maliit na chat na HopeFlow
/// lang (ack → ask → listen / advice / lighten → close), may debug bawat galaw:
/// topic + layer, basa ng EmotionFusion, at baitang ng linya (exact / no_tone…).
///
/// Silip lang: hindi itinatala sa hope_seen, walang mood event, walang
/// sine-save. "(dating daan)" = hindi HopeFlow ang sasagot sa Zoe Chat.
class HopeFlowPreviewCard extends StatefulWidget {
  const HopeFlowPreviewCard({super.key});

  @override
  State<HopeFlowPreviewCard> createState() => _HopeFlowPreviewCardState();
}

class _Line {
  const _Line(this.who, this.text, {this.debug = false});
  final String who;
  final String text;
  final bool debug;

  @override
  String toString() => debug ? '   · $text' : '$who: $text';
}

class _HopeFlowPreviewCardState extends State<HopeFlowPreviewCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _ink = Color(0xFF6B6880);

  final _chat = HopeChat(
    pick: HopeRepo.instance.pick,
    topics: TopicDetector(phrases: HopeRepo.instance, neighbors: HopePhraseVectors.instance),
    remember: false,
  );
  final _input = TextEditingController(text: 'ang dami kong gagawin, di ko alam uunahin');
  final _log = <_Line>[];

  ZoeLanguage _lang = ZoeLanguage.both;
  StressHelp? _help;
  ClarifyEntry? _ask;
  bool _busy = false;

  CompanionProfile get _profile => CompanionProfile(stressHelp: _help);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _restart() {
    _chat.reset();
    setState(() {
      _log.clear();
      _ask = null;
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _ask = null;
      _log.add(_Line('Ikaw', text));
    });
    _input.clear();
    if (CrisisGuard.matches(text)) {
      _chat.reset();
      _add([const _Line('', 'crisis → hotline (CrisisGuard), tapos ang usapan', debug: true)]);
      return;
    }
    final route = ChatRouter.of(text);
    final w = Stopwatch()..start();
    HopeReply? r;
    String? error;
    try {
      r = await _chat.onMessage(text, route, lang: _lang, profile: _profile);
    } catch (e) {
      error = '$e';
      _chat.reset();
    }
    w.stop();
    _show(r, error, w.elapsedMilliseconds, route: route.route.name);
  }

  Future<void> _tap(ClarifyEntry ask, ClarifyChip chip) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _ask = null;
      _log.add(_Line('Ikaw', '[${chip.label}]'));
    });
    final w = Stopwatch()..start();
    HopeReply? r;
    String? error;
    try {
      r = await _chat.onChip(ask, chip, lang: _lang, profile: _profile);
    } catch (e) {
      error = '$e';
      _chat.reset();
    }
    w.stop();
    _show(r, error, w.elapsedMilliseconds);
  }

  void _show(HopeReply? r, String? error, int ms, {String? route}) {
    final out = <_Line>[];
    if (error != null) {
      out.add(_Line('', 'ERROR → dating daan: $error', debug: true));
    } else if (r == null) {
      out.add(const _Line('Zoe', '(dating daan — hindi HopeFlow)'));
    } else if (r.classic != null) {
      out.add(_Line('Zoe', '(Iba pa → lumang feeling script para sa "${r.classic}")'));
    } else {
      for (final e in r.entries) {
        if (e is TextEntry) out.add(_Line('Zoe', e.text));
        if (e is ClarifyEntry) {
          out.add(_Line('Zoe', '${e.question}  ${e.chips.map((c) => '[${c.label}]').join(' ')}'));
          _ask = e;
        }
      }
    }
    final s = _chat.flow.session;
    out.add(_Line(
        '',
        '${route == null ? '' : 'route $route · '}${_chat.lastDebug} · $ms ms'
            ' · session: ${s ?? 'wala'}',
        debug: true));
    _add(out);
  }

  void _add(List<_Line> lines) {
    if (!mounted) return;
    setState(() {
      _log.addAll(lines);
      _busy = false;
    });
  }

  String get _transcript => [
        'ZoeHope Flow preview (H2c) · ${_lang.name} · stressHelp ${_help?.value ?? '-'}',
        ..._log.map((l) => '$l'),
      ].join('\n');

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12);
    final ask = _ask;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Flow preview (H2c)', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (_busy)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const Text('Silip lang — hindi sine-save, hindi itinatala sa hope_seen.', style: small),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final l in ZoeLanguage.values)
                  ChoiceChip(
                    label: Text(l.label, style: small),
                    selected: _lang == l,
                    onSelected: (_) => setState(() => _lang = l),
                  ),
                const SizedBox(width: 8),
                const Text('stressHelp:', style: small),
                DropdownButton<StressHelp?>(
                  value: _help,
                  isDense: true,
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('wala (may ask)')),
                    for (final h in StressHelp.values) DropdownMenuItem(value: h, child: Text(h.value)),
                  ],
                  onChanged: (h) => setState(() => _help = h),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _input,
              minLines: 1,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              onSubmitted: (_) => _send(),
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
                  onPressed: _busy ? null : _send,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Ipadala'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _restart,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Bago'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: _transcript)),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyahin'),
                ),
              ],
            ),
            if (ask != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in ask.chips)
                    ActionChip(
                      label: Text(c.label, style: small),
                      onPressed: _busy ? null : () => _tap(ask, c),
                    ),
                ],
              ),
            ],
            if (_log.isNotEmpty) ...[
              const Divider(height: 16),
              for (final l in _log)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: SelectableText(
                    l.debug ? l.text : '${l.who}: ${l.text}',
                    style: l.debug
                        ? const TextStyle(fontSize: 10.5, color: _ink)
                        : TextStyle(
                            fontSize: 12.5,
                            fontWeight: l.who == 'Ikaw' ? FontWeight.w600 : FontWeight.w400,
                          ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}