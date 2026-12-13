import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/hope/daily_context.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/small_talk_lines.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/controllers/daily_companion.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Developer › 21 (ZoeHope H4e): **Small talk + Daily preview** — silip ng
/// H4c (small talk 2.0) at H4d (daily companion), may pekeng orasan.
///
///   • Pekeng orasan: petsa + oras (o "Ngayon"), at mabilisang araw: Lunes,
///     Miyerkules, Biyernes, Sabado, Linggo, sweldo, holiday, Semana Santa,
///     Undas, Pasko, Bisperas, Bagong Taon.
///   • Wika · style (default / malambing / diretso) · nickname · gentle ·
///     laman ng araw (totoo / wala / 2 reminders + 3 tasks / tapos lahat).
///   • "Bati": ang sasabihin ni Zoe sa "hi" / unang bukas ng chat sa window na
///     'yon (daily line + agenda). Pangalawang pindot sa parehong window =
///     "(nakita na → dating bati)", gaya ng chat. "Reset" = bagong araw.
///   • "Small talk": mensahe → kind (H4c / lumang 12 / panahon) → linya.
///   • "Linggo": Lunes–Linggo × 6 window → aling slot (walang db) — para
///     makita ang pagkakasunod.
///
/// Silip lang: hindi itinatala sa hope_seen, hindi ginagalaw ang
/// `daily_state` ng totoong chat, walang sine-save.
class DailyPreviewCard extends StatefulWidget {
  const DailyPreviewCard({super.key});

  @override
  State<DailyPreviewCard> createState() => _DailyPreviewCardState();
}

/// Laman ng araw para sa agenda.
enum _Load {
  real('totoo'),
  empty('wala'),
  some('2 rem + 3 task'),
  done('tapos lahat');

  const _Load(this.label);
  final String label;
}

class _DailyPreviewCardState extends State<DailyPreviewCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _ink = Color(0xFF6B6880);

  final _name = TextEditingController();
  final _talk = TextEditingController(text: 'may joke ka?');
  final _log = <String>[];

  ZoeLanguage _lang = ZoeLanguage.both;
  TalkStyle? _style;
  bool _gentle = false;
  _Load _load = _Load.some;

  /// null = orasan ng phone.
  DateTime? _fake;

  /// Pekeng `daily_state` (hindi ang totoo).
  String? _state;
  bool _busy = false;

  DateTime get _now => _fake ?? DateTime.now();
  String? get _nick => _name.text.trim().isEmpty ? null : _name.text.trim();

  late final DailyCompanion _daily = DailyCompanion(
    readState: () async => _state,
    writeState: (v) async => _state = v,
    load: _loadFor,
    pick: _peek,
  );

  @override
  void initState() {
    super.initState();
    CompanionLines.ensureLoaded();
  }

  @override
  void dispose() {
    _name.dispose();
    _talk.dispose();
    super.dispose();
  }

  /// HopeRepo.pick na hindi nagtatala sa hope_seen.
  static Future<HopeLine?> _peek(HopeQuery q) => HopeRepo.instance.pick(HopeQuery(
        section: q.section,
        slot: q.slot,
        lang: q.lang,
        style: q.style,
        mood: q.mood,
        tone: q.tone,
        name: q.name,
        item: q.item,
        humor: q.humor,
        remember: false,
        blockedActions: q.blockedActions,
      ));

  Future<DailyLoad> _loadFor(DateTime now) async => switch (_load) {
        _Load.real => await DailyCompanion.appLoad(now),
        _Load.empty => DailyLoad.empty,
        _Load.some => const DailyLoad(remindersLeft: 2, tasksLeft: 3, tasksDone: 1),
        _Load.done => const DailyLoad(tasksDone: 4),
      };

  // ───────────────────────── Mga araw ─────────────────────────

  /// Mabilisang araw (2026–2027), sa oras ng kasalukuyang pekeng orasan.
  Map<String, DateTime> get _days {
    final h = _now.hour, m = _now.minute;
    DateTime d(int y, int mo, int day) => DateTime(y, mo, day, h, m);
    final e = DailyContext.easter(_now.year >= 2026 ? _now.year : 2026);
    return {
      'Lunes': d(2026, 7, 6),
      'Martes': d(2026, 7, 7),
      'Miyerkules': d(2026, 7, 8),
      'Biyernes': d(2026, 7, 10),
      'Sabado': d(2026, 7, 11),
      'Linggo': d(2026, 7, 12),
      'Sweldo (15)': d(2026, 7, 15),
      'Kalayaan (Hun 12)': d(2026, 6, 12),
      'Heroes (Ago 31)': d(2026, 8, 31),
      'Biyernes Santo': DateTime(e.year, e.month, e.day - 2, h, m),
      'Undas': d(2026, 11, 1),
      'Dis 17': d(2026, 12, 17),
      'Pasko': d(2026, 12, 25),
      'Bisperas': d(2026, 12, 31),
      'Bagong Taon': d(2027, 1, 1),
    };
  }

  static const _times = {'2:00': 2, '8:00': 8, '12:00': 12, '15:00': 15, '18:00': 18, '22:00': 22};

  void _setDay(DateTime d) => setState(() => _fake = d);

  void _setHour(int h) {
    final n = _now;
    setState(() => _fake = DateTime(n.year, n.month, n.day, h));
  }

  Future<void> _pickDate() async {
    final n = _now;
    final d = await showDatePicker(
      context: context,
      initialDate: n,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030, 12, 31),
    );
    if (d == null || !mounted) return;
    setState(() => _fake = DateTime(d.year, d.month, d.day, n.hour, n.minute));
  }

  Future<void> _pickTime() async {
    final n = _now;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: n.hour, minute: n.minute));
    if (t == null || !mounted) return;
    setState(() => _fake = DateTime(n.year, n.month, n.day, t.hour, t.minute));
  }

  String get _clock {
    final n = _now;
    const wd = ['Lun', 'Mar', 'Miy', 'Huw', 'Biy', 'Sab', 'Lin'];
    final hh = n.hour.toString().padLeft(2, '0'), mm = n.minute.toString().padLeft(2, '0');
    return '${wd[n.weekday - 1]} ${ZoeDate.key(n)} $hh:$mm${_fake == null ? ' (phone)' : ''}';
  }

  // ───────────────────────── Mga aksyon ─────────────────────────

  Future<void> _greet() async {
    if (_busy) return;
    setState(() => _busy = true);
    final now = _now;
    final p = DailyContext.pick(now, gentle: _gentle);
    final out = <String>['— Bati @ $_clock · ${_lang.name} · ${_style?.value ?? 'default'}'
        '${_gentle ? ' · gentle' : ''} · laman ${_load.label}'];
    try {
      final lines = await _daily.greet(now: now, lang: _lang, style: _style, name: _nick, gentle: _gentle);
      out.add('   · pick: ${p.slot} (${p.window.name})'
          '${p.holiday == null ? '' : ' · {item} "${p.itemFor(_lang)}"'} · key ${DailyContext.windowKey(now)}');
      if (lines.isEmpty) {
        out.add('Zoe: (nakita na sa window na ito → dating bati)');
      } else {
        for (final l in lines) {
          out.add('Zoe: $l');
        }
      }
      out.add('   · daily_state: ${_state ?? '-'}');
    } catch (e) {
      out.add('   · ERROR: $e');
    }
    _add(out);
  }

  Future<void> _smallTalk() async {
    final text = _talk.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() => _busy = true);
    final out = <String>['— Ikaw: $text'];
    try {
      await CompanionLines.ensureLoaded();
      final route = ChatRouter.of(text);
      final talk = route.talk;
      if (talk == null) {
        out.add('Zoe: (hindi small talk → route ${route.route.name}, ${route.intent.name})');
      } else if (talk.dailySlot != null) {
        final line = await _daily.weather(talk.dailySlot!, lang: _lang, style: _style, name: _nick);
        out.add('Zoe: $line');
        out.add('   · panahon ${talk.name} → daily/${talk.dailySlot} (laging sumasagot)');
      } else if (talk.hopeSlot != null) {
        final q = SmallTalkLines.query(talk, lang: _lang, style: _style, name: _nick, tone: route.tone)!;
        final l = await _peek(q);
        final line = l?.render(name: _nick) ?? SmallTalkLines.fallback(talk, _lang) ?? '?';
        out.add('Zoe: $line');
        out.add('   · H4c ${talk.name} → smalltalk/${talk.hopeSlot} · ${l == null ? 'fallback' : l.rung}'
            '${talk.scriptOnly ? ' · script lang (walang Qwen)' : ' · Plus: pwedeng i-remix ni Qwen'}');
      } else {
        final s = CompanionLines.talkFor(talk);
        if (s == null) {
          // hello → daily line (o dating bati kapag nakita na)
          final lines = await _daily.greet(now: _now, lang: _lang, style: _style, name: _nick, gentle: _gentle);
          out.add(lines.isEmpty ? 'Zoe: (bati — nakita na ang daily line → dating bati)' : 'Zoe: ${lines.join('  ⏎  ')}');
          out.add('   · ${talk.name} → daily (${DailyContext.pick(_now, gentle: _gentle).slot})');
        } else {
          final opts = CompanionLines.optionsFor(_lang, s, _style);
          out.add('Zoe: ${opts.isEmpty ? '?' : opts[DateTime.now().microsecond % opts.length]}');
          out.add('   · lumang ${talk.name} → CompanionLines (${opts.length} linya)'
              '${talk.scriptOnly ? ' · script lang' : ''}');
        }
      }
    } catch (e) {
      out.add('   · ERROR: $e');
    }
    _add(out);
  }

  /// Lunes–Linggo (linggo ng pekeng orasan) × 6 window → slot.
  void _week() {
    final n = _now;
    final monday = DateTime(n.year, n.month, n.day - (n.weekday - 1));
    const wd = ['Lun', 'Mar', 'Miy', 'Huw', 'Biy', 'Sab', 'Lin'];
    final out = <String>['— Linggo mula ${ZoeDate.key(monday)}${_gentle ? ' (gentle)' : ''}'
        ' · 2:00 / 8:00 / 12:00 / 15:00 / 18:00 / 22:00'];
    for (var i = 0; i < 7; i++) {
      final d = DateTime(monday.year, monday.month, monday.day + i);
      final slots = [
        for (final h in _times.values) DailyContext.pick(DateTime(d.year, d.month, d.day, h), gentle: _gentle).slot,
      ];
      out.add('${wd[i]} ${d.month}/${d.day}: ${slots.join(' · ')}');
    }
    setState(() => _log.addAll(out));
  }

  void _reset() => setState(() {
        _state = null;
        _log.add('   · reset — bagong daily_state (parang bagong araw)');
      });

  void _add(List<String> lines) {
    if (!mounted) return;
    setState(() {
      _log.addAll(lines);
      _busy = false;
    });
  }

  String get _transcript => ['Small talk + Daily preview (H4e)', ..._log].join('\n');

  // ───────────────────────── UI ─────────────────────────

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12);
    const dropStyle = TextStyle(fontSize: 12, color: Colors.black87);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Small talk + Daily (H4e)', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (_busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const Text('Silip lang — hindi itinatala sa hope_seen, hindi ginagalaw ang totoong chat.',
                style: small),
            const SizedBox(height: 8),
            // Orasan
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: _ink),
                const SizedBox(width: 6),
                Expanded(child: Text(_clock, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                TextButton(onPressed: _pickDate, child: const Text('Petsa')),
                TextButton(onPressed: _pickTime, child: const Text('Oras')),
                TextButton(onPressed: () => setState(() => _fake = null), child: const Text('Ngayon')),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final e in _times.entries)
                  ActionChip(label: Text(e.key, style: small), onPressed: () => _setHour(e.value)),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final e in _days.entries)
                  ActionChip(label: Text(e.key, style: small), onPressed: () => _setDay(e.value)),
              ],
            ),
            const Divider(height: 16),
            // Mga setting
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
                const SizedBox(width: 4),
                DropdownButton<TalkStyle?>(
                  value: _style,
                  isDense: true,
                  style: dropStyle,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('default')),
                    for (final s in TalkStyle.values) DropdownMenuItem(value: s, child: Text(s.value)),
                  ],
                  onChanged: (s) => setState(() => _style = s),
                ),
                FilterChip(
                  label: const Text('gentle', style: small),
                  selected: _gentle,
                  onSelected: (v) => setState(() => _gentle = v),
                ),
                const Text('laman:', style: small),
                DropdownButton<_Load>(
                  value: _load,
                  isDense: true,
                  style: dropStyle,
                  items: [for (final l in _Load.values) DropdownMenuItem(value: l, child: Text(l.label))],
                  onChanged: (l) => setState(() => _load = l ?? _Load.some),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _name,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Nickname (blangko = wala)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy ? null : _greet,
                  icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                  label: const Text('Bati'),
                ),
                OutlinedButton(onPressed: _busy ? null : _reset, child: const Text('Reset')),
                OutlinedButton(onPressed: _busy ? null : _week, child: const Text('Linggo')),
              ],
            ),
            const Divider(height: 16),
            TextField(
              controller: _talk,
              minLines: 1,
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              onSubmitted: (_) => _smallTalk(),
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Small talk (hal. "may joke ka?", "umuulan dito", "hi")',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _lavender),
                  onPressed: _busy ? null : _smallTalk,
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: const Text('Small talk'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: _transcript)),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyahin'),
                ),
                OutlinedButton(
                  onPressed: () => setState(_log.clear),
                  child: const Text('Linisin'),
                ),
              ],
            ),
            if (_log.isNotEmpty) ...[
              const Divider(height: 16),
              for (final l in _log)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: SelectableText(
                    l,
                    style: l.startsWith('   ·')
                        ? const TextStyle(fontSize: 10.5, color: _ink)
                        : TextStyle(
                            fontSize: 12.5,
                            fontWeight: l.startsWith('—') ? FontWeight.w600 : FontWeight.w400,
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