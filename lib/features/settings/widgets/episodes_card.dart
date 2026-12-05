import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/episode_check_in.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/memory/episode_rollup.dart';
import 'package:zoe_remind/memory/episode_rules.dart';
import 'package:zoe_remind/memory/episode_summarizer.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/memory/episode_writer.dart';

/// Developer › 17 (Z4): episodic memory — buod ng usapan bawat araw.
///
///   • "Subukan": isang mensahe bawat linya → ano ang magiging buod (hindi sine-save)
///   • "Gawin ulit (7 araw)" — catch-up na pinilit (lahat ng araw ulit)
///   • "Ngayong araw (test)" — buod ng ngayon kahit hindi pa tapos ang araw
///   • listahan (EN + TL) + bura bawat isa / lahat
///   • Z4b: check-in — ano ang itatanong ngayon / bukas; "Ulitin" (checked_in = 0)
///   • Z4b: [e1] — ang linyang makikita ni Qwen (EpisodeRecall.packText)
///   • Z4c: "Qwen buod (test)" — isang takbo ng EpisodeSummarizer ngayon (hindi
///     na hinihintay ang 20 s na idle), kasama ang episode NGAYON + huling resulta
///   • Z4c: "Subukan ang [e1]" — mensahe → aling episode ang mapipili + cosine (e5).
///     Kunwari BUKAS na (para kasama ang episode ngayon bilang "kahapon").
///   • Z4d: Plus diagnosis (bakit hindi handa si Qwen) · "Silipin ang roll-up"
///     (ano ang magiging weekly ng mga daily ngayon, HINDI sine-save) ·
///     "Roll-up ngayon" (ang talagang roll-up: lampas 60 araw lang)
///   • "Kopyahin" → i-paste kay Claude
class EpisodesCard extends StatefulWidget {
  const EpisodesCard({super.key});

  @override
  State<EpisodesCard> createState() => _EpisodesCardState();
}

class _EpisodesCardState extends State<EpisodesCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  static const _sample = 'pagod na ako sa trabaho\n'
      'may exam ako sa Math bukas, kinakabahan ako\n'
      'nag-away kami ni mama kanina\n'
      'haha okay lang';

  final _repo = EpisodeRepository();
  final _input = TextEditingController(text: _sample);
  final _e1Input = TextEditingController(text: 'kinakabahan pa rin ako sa math');
  String? _e1Result;
  String _plus = '…';
  String? _rollupPreview;
  ZoeLanguage _language = ZoeLanguage.both;
  List<Episode> _items = const [];
  bool _memoryOn = true;
  bool _busy = false;
  String? _status;
  EpisodeDraft? _draft;

  @override
  void initState() {
    super.initState();
    EpisodeRepository.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    EpisodeRepository.changes.removeListener(_load);
    _input.dispose();
    _e1Input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = await _repo.all();
      final on = await SettingsRepository().isLongTermMemoryOn();
      final lang = await SettingsRepository().getLanguage();
      final plus = await ZoeSpeaker.plusDiagnosis();
      if (!mounted) return;
      setState(() {
        _items = items;
        _memoryOn = on;
        _language = lang;
        _plus = plus;
      });
    } catch (e) {
      if (mounted) setState(() => _status = '⚠️ $e');
    }
  }

  void _try() {
    final lines = _input.text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    setState(() => _draft = EpisodeRules.build('test', lines));
  }

  Future<void> _run(Future<String> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    String msg;
    try {
      msg = await job();
    } catch (e) {
      msg = '⚠️ $e';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = msg;
    });
    await _load();
  }

  Future<String> _redoAll() async {
    final n = await EpisodeWriter.instance.catchUp(force: true);
    return _memoryOn ? 'Nagawa / napalitan: $n araw' : 'OFF ang long-term memory — walang ginawa';
  }

  Future<String> _today() async {
    final e = await EpisodeWriter.instance.writeDay(DateTime.now());
    if (e == null) {
      return _memoryOn
          ? 'Wala pa: kailangan ng ≥ ${EpisodeRules.minMessages} mensahe mo ngayong araw sa Zoe Chat'
          : 'OFF ang long-term memory — walang ginawa';
    }
    return e.isEmpty ? 'Nagawa, pero walang masabi (walang mood / event / paksa)' : 'Nagawa: ${e.summary}';
  }

  /// Z4b: ang check-in ngayon (episode kahapon) at bukas (episode ngayon).
  (String, String) _checkIns() {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    String line(DateTime at) {
      final e = EpisodeCheckIn.pick(_items, at);
      return e == null ? '(wala)' : '${e.day}: ${EpisodeCheckIn.lineFor(e, ZoeLanguage.both)}';
    }

    return (line(now), line(tomorrow));
  }

  /// Z4b: itanong ulit ang check-in ng kahapon (para sa test).
  Future<String> _redoCheckIn() async {
    final now = DateTime.now();
    final y = ZoeDate.key(DateTime(now.year, now.month, now.day - 1));
    final t = ZoeDate.key(DateTime(now.year, now.month, now.day));
    var n = 0;
    for (final e in _items) {
      if ((e.day == y || e.day == t) && e.checkedIn && e.id != null) {
        await _repo.setCheckedIn(e.id!, value: false);
        n++;
      }
    }
    return n == 0
        ? 'Walang naitanong na check-in kahapon / ngayon'
        : 'Itatanong ulit pagbukas ng chat ($n)';
  }

  /// Z4d: ano ang magiging weekly ng mga daily NGAYON (kahit < 60 araw).
  /// Hindi sine-save, walang binubura.
  void _previewRollup() {
    final byWeek = <String, List<Episode>>{};
    for (final e in _items) {
      if (e.scope != EpisodeScope.day || e.isEmpty) continue;
      (byWeek[EpisodeRollup.weekKeyOf(e.day)] ??= []).add(e);
    }
    final lines = [
      for (final w in byWeek.entries) '${w.key}: ${EpisodeRollup.merge(w.key, w.value).summary}',
    ];
    setState(() => _rollupPreview = lines.isEmpty ? '(walang daily)' : lines.join('\n'));
  }

  /// Z4d: ang totoong roll-up (lampas 60 araw lang).
  Future<String> _rollupNow() async {
    final n = await EpisodeWriter.instance.rollUp();
    return n == 0
        ? 'Roll-up: wala pang daily na lampas ${EpisodeRollup.keepDays} araw'
        : 'Roll-up: $n linggo';
  }

  /// Z4c: isang takbo ng EpisodeSummarizer ngayon.
  Future<String> _summarizeNow() async {
    final run = await EpisodeSummarizer.instance.runOnce(_language, includeToday: true);
    return 'Qwen buod: ${run.status}';
  }

  /// Z4c: mensahe → aling episode ang [e1] + cosine ng bawat may vector.
  Future<void> _tryE1() async {
    final msg = _e1Input.text.trim();
    if (msg.isEmpty) return;
    final vector = await EmbedService.instance.queryVector(msg);
    // Kunwari bukas na: ang episode ngayon ay "kahapon" (para masubukan agad).
    final now = DateTime.now().add(const Duration(days: 1));
    final picked = EpisodeRecall.pick(
      msg,
      _items,
      now: now,
      terms: ContextPack.termsOf(ContextPack.contentWords(msg), const {}),
      vector: vector,
    );
    final cos = [
      for (final e in _items)
        if (e.vec != null && vector != null)
          '${e.day}: ${EpisodeRecall.similarity(vector, e).toStringAsFixed(3)}',
    ];
    if (!mounted) return;
    setState(() {
      _e1Result = '(kunwari bukas na)\n'
          '[e1] ${picked == null ? '(wala)' : EpisodeRecall.packText(picked, now)}\n'
          'e5: ${vector == null ? 'wala (keyword lang)' : 'ok'} · min ${EpisodeRecall.semanticMin}\n'
          '${cos.isEmpty ? '(walang vector pa)' : cos.join(' · ')}';
    });
  }

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Burahin lahat ng episode?'),
        content: const Text('Gagawin ulit mula sa chat history pagbukas ng chat (huling 7 araw).'),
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
      ..writeln('Z4 Episodes · memory ${_memoryOn ? 'ON' : 'OFF'} · ${_items.length} row');
    final d = _draft;
    if (d != null) {
      b
        ..writeln('--- Subukan (${d.kept} ginamit, ${d.dropped} inalis) ---')
        ..writeln(_input.text.trim())
        ..writeln('EN: ${d.summaryEn}')
        ..writeln('TL: ${d.summaryTl}')
        ..writeln('moods ${d.moods.join('|')} · events ${d.events.join(',')} · topics ${d.topics.join('|')}'
            ' · importance ${d.importance}');
    }
    final (nowLine, nextLine) = _checkIns();
    if (_e1Result != null) {
      b
        ..writeln('--- Subukan ang [e1]: ${_e1Input.text.trim()} ---')
        ..writeln(_e1Result);
    }
    if (_rollupPreview != null) {
      b
        ..writeln('--- Silipin ang roll-up (Z4d) ---')
        ..writeln(_rollupPreview);
    }
    b
      ..writeln('--- Qwen buod (Z4c) · $_plus ---')
      ..writeln(EpisodeSummarizer.lastResult)
      ..writeln('--- Check-in ---')
      ..writeln('ngayon: $nowLine')
      ..writeln('bukas: $nextLine')
      ..writeln('--- Naka-save ---');
    for (final e in _items) {
      b.writeln('${e.day} [${e.scope.name}/${e.source.name}${e.vec == null ? '' : '/vec'}] ${e.msgCount} msg · imp ${e.importance}'
          '${e.checkedIn ? ' · checked-in' : ''}'
          ' · ${e.isEmpty ? '(walang masabi)' : e.summary}'
          ' · moods ${e.moods.join('|')} · events ${e.events.join(',')} · topics ${e.topics.join('|')}');
      if (!e.isEmpty) b.writeln('   [e1] ${EpisodeRecall.packText(e, DateTime.now())}');
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final d = _draft;
    final filled = _items.where((e) => !e.isEmpty).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Mga episode (buod ng usapan)', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded, color: _lavender)),
              ],
            ),
            Text(
              '${_items.length} naka-save · $filled may buod · long-term memory ${_memoryOn ? 'ON' : 'OFF'}',
              style: TextStyle(fontSize: 12, color: _memoryOn ? _mint : _coral, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            // ── Subukan (hindi sine-save) ──
            const Text('Subukan — isang mensahe bawat linya:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            TextField(
              controller: _input,
              minLines: 3,
              maxLines: 6,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: _lavender),
              onPressed: _try,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: const Text('Subukan'),
            ),
            if (d != null) ...[
              const SizedBox(height: 6),
              Text(
                d.isEmpty ? '(walang masabi)' : 'EN: ${d.summaryEn}\nTL: ${d.summaryTl}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                '${d.kept} ginamit · ${d.dropped} inalis (crisis / HarmGuard) · importance ${d.importance}',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
            const Divider(height: 24),

            // ── Gawin / kopya / bura ──
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(_redoAll),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Gawin ulit (7 araw)'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(_today),
                  icon: const Icon(Icons.today_rounded, size: 18),
                  label: const Text('Ngayong araw (test)'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: _copyText())),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyahin'),
                ),
                OutlinedButton.icon(
                  onPressed: _items.isEmpty ? null : _clearAll,
                  icon: const Icon(Icons.delete_sweep_rounded, size: 18, color: _coral),
                  label: const Text('Burahin lahat'),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Z4b: check-in ──
            Builder(builder: (_) {
              final (nowLine, nextLine) = _checkIns();
              return Text(
                'Check-in ngayon: $nowLine\nCheck-in bukas: $nextLine',
                style: const TextStyle(fontSize: 12),
              );
            }),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_redoCheckIn),
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: const Text('Ulitin ang check-in'),
            ),
            const Divider(height: 24),

            // ── Z4c: Qwen buod + [e1] ──
            Text(
              'Qwen: $_plus\nQwen buod (huli): ${EpisodeSummarizer.lastResult}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_summarizeNow),
              icon: const Icon(Icons.smart_toy_outlined, size: 18),
              label: const Text('Qwen buod (test)'),
            ),
            const SizedBox(height: 8),
            const Text('Subukan ang [e1] — mensahe:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            TextField(
              controller: _e1Input,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: _tryE1,
              icon: const Icon(Icons.manage_search_rounded, size: 18),
              label: const Text('Subukan ang [e1]'),
            ),
            if (_e1Result != null)
              Text(_e1Result!, style: const TextStyle(fontSize: 12)),
            const Divider(height: 24),

            // ── Z4d: weekly roll-up ──
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: _previewRollup,
                  icon: const Icon(Icons.preview_rounded, size: 18),
                  label: const Text('Silipin ang roll-up'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(_rollupNow),
                  icon: const Icon(Icons.calendar_view_week_rounded, size: 18),
                  label: const Text('Roll-up ngayon'),
                ),
              ],
            ),
            if (_rollupPreview != null)
              Text('(hindi sine-save)\n$_rollupPreview', style: const TextStyle(fontSize: 12)),
            if (_status != null) ...[
              const SizedBox(height: 6),
              Text(_status!, style: const TextStyle(fontSize: 12, color: _lavender)),
            ],
            const SizedBox(height: 8),

            // ── Listahan ──
            if (_items.isEmpty)
              const Text(
                'Wala pa. Kailangan ng ≥ 3 mensahe mo sa isang araw; ginagawa kinabukasan pagbukas '
                'ng chat. Pindutin ang "Ngayong araw (test)" para masubukan agad.',
                style: TextStyle(fontSize: 12),
              )
            else
              for (final e in _items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.source == EpisodeSource.qwen ? '🤖' : '📝'}${e.vec == null ? '' : '🧭'}'),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${e.scope == EpisodeScope.week ? 'Linggo ng ${e.day}' : e.day} · ${e.msgCount} msg · imp ${e.importance}'
                          '${e.checkedIn ? ' · ✔ kumusta' : ''}\n'
                          '${e.isEmpty ? '(walang masabi)' : '${e.summary}\n${EpisodeRules.describe(e, tagalog: true)}'}'
                          '${e.isEmpty ? '' : '\n[e1] ${EpisodeRecall.packText(e, DateTime.now())}'}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Burahin',
                        onPressed: e.id == null ? null : () => _repo.delete(e.id!),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18, color: _coral),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 4),
            const Text(
              'Kusang ginagawa pagbukas ng Zoe Chat para sa huling 7 araw (hindi ngayon). '
              'Hindi kasama ang crisis / HarmGuard na mensahe. Nabubura kasabay ng chat history '
              'at sa "Burahin lahat". Lampas 60 araw → isang buod bawat linggo.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}