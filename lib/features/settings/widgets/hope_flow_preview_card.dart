import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_remix.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/phrase_vectors.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/settings/widgets/hope_preview_format.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';

/// Developer › 20 (ZoeHope H2c → H3d): **Flow preview** — maliit na chat na
/// HopeFlow lang, may debug bawat galaw.
///
/// H2c: ack → ask → listen / advice / lighten → close (topic + layer, basa ng
/// EmotionFusion, baitang ng linya).
///
/// H3d (dagdag):
///   • alok pagkatapos ng 💡 Plano → chips → item / pili / oras → **card
///     preview** na may [✓ Accept (silip)] [✖ Cancel] → done / skip line.
///     WALANG sine-save (walang task / reminder / memory na nagagawa).
///   • Mga task para sa "Gawing task": totoo (ngayong araw / overdue) / wala /
///     3 sample — para masubukan ang pili at ang "Ano 'yung uunahin mo?".
///   • Long-term memory: totoo / ON / OFF — OFF = walang 🏆 Itabi ang panalo.
///   • Zoe Plus: ang remix ni Qwen (choice / close line) — script vs Qwen,
///     oras, hatol ng Sandbox (pasa / bagsak: …), hilaw na sagot kapag bagsak;
///     at ang 3 hakbang ni Qwen para sa steps card (✨ inayos ni Zoe).
///     "Qwen: OFF" = script lang kahit Plus (para makita ang Lite).
///
/// H4e: mabilisang halimbawa para sa 14 na topic (Wave 1 + Wave 2) — pindot
/// = "Bago" + ilalagay ang halimbawa sa Mensahe (hindi pa ipinapadala).
///
/// H5d: gumagana rin dito ang mga kasunod pagkatapos ng pinili — subukan ang
/// "ganun pa rin", "paano kung di ko kaya?", "ano sa tingin mo?", "okay na ako".
/// Ang Mood matrix ay sa totoong chat pa lang (preview sa H5e, Developer › 22).
///
/// Silip lang: hindi itinatala sa hope_seen, walang mood event, walang
/// sine-save, hindi tumataas ang use_count. "(dating daan)" = hindi HopeFlow
/// ang sasagot sa Zoe Chat.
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

/// Saan kukunin ang mga task para sa "✅ Gawing task".
enum _Tasks {
  real('totoo'),
  none('wala'),
  sample('3 sample');

  const _Tasks(this.label);
  final String label;
}

/// ON / OFF ng long-term memory para sa alok (🏆 Itabi ang panalo).
enum _Mem {
  real('totoo'),
  on('ON'),
  off('OFF');

  const _Mem(this.label);
  final String label;
}

class _HopeFlowPreviewCardState extends State<HopeFlowPreviewCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _ink = Color(0xFF6B6880);
  static const _qwenInk = Color(0xFF5A4FCF);

  static const _sampleTasks = ['Thesis chapter 2', 'Labahan', 'Review para sa quiz'];

  /// H4e: isang halimbawa bawat topic (Wave 1 + Wave 2).
  static const _examples = {
    'overwhelmed': 'ang dami kong gagawin, di ko alam uunahin',
    'procrastination': 'kanina ko pa pinapaliban yung report ko',
    'work_tired': 'pagod na pagod ako sa trabaho ngayon',
    'self_doubt': 'parang hindi ko kaya, baka hindi ako magaling',
    'comeback': 'ilang araw akong hindi nakapag-aral, gusto ko bumalik',
    'focus_study': 'di ako makapag-focus mag-aral',
    'sleep_habits': 'puyat na naman ako, magulo tulog ko',
    'decision': 'di ko alam pipiliin ko sa dalawang job offer',
    'motivation_low': 'wala akong gana gumawa ng kahit ano',
    'big_day_tomorrow': 'may interview ako bukas, kinakabahan ako',
    'comparison': 'ang galing nila, ako wala pa',
    'lonely': 'feeling ko mag-isa ako lately',
    'boss_coworker': 'pinagalitan ako ng boss ko kanina',
    'small_win': 'nakapasa ako sa exam!',
  };

  late final HopeChat _chat = HopeChat(
    pick: HopeRepo.instance.pick,
    topics: TopicDetector(phrases: HopeRepo.instance, neighbors: HopePhraseVectors.instance),
    remember: false,
    openTasks: _openTasks,
    memoryOn: _memoryOn,
  );
  final _input = TextEditingController(text: 'ang dami kong gagawin, di ko alam uunahin');
  final _log = <_Line>[];

  ZoeLanguage _lang = ZoeLanguage.both;
  StressHelp? _help;
  _Tasks _tasks = _Tasks.real;
  _Mem _mem = _Mem.real;
  bool _qwenOn = true;

  ClarifyEntry? _ask;
  ConfirmEntry? _card;
  bool _busy = false;
  bool _qwenBusy = false;

  /// null = hindi pa alam; true = Zoe Plus handa.
  bool? _plus;
  Future<void>? _warm;

  CompanionProfile get _profile => CompanionProfile(stressHelp: _help);

  @override
  void initState() {
    super.initState();
    _checkPlus();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _checkPlus() async {
    final plus = await ZoeSpeaker.instance.canSpeak();
    if (!mounted) return;
    setState(() => _plus = plus);
  }

  /// I-load si Qwen isang beses (para hindi kasama ang pag-load sa oras ng
  /// unang remix).
  Future<void> _warmOnce() => _warm ??= ZoeSpeaker.instance.warmUp();

  Future<List<String>> _openTasks() async {
    switch (_tasks) {
      case _Tasks.real:
        return await HopeChat.appOpenTasks();
      case _Tasks.none:
        return const <String>[];
      case _Tasks.sample:
        return _sampleTasks;
    }
  }

  Future<bool> _memoryOn() async {
    switch (_mem) {
      case _Mem.real:
        return await SettingsRepository().isLongTermMemoryOn();
      case _Mem.on:
        return true;
      case _Mem.off:
        return false;
    }
  }

  bool get _locked => _busy || _qwenBusy;

  /// H4e: "Bago" + halimbawa ng [topic] sa Mensahe.
  void _example(String topic) {
    _restart();
    _input.text = _examples[topic]!;
    setState(() => _log.add(_Line('', 'halimbawa: $topic', debug: true)));
  }

  void _restart() {
    _chat.reset();
    setState(() {
      _log.clear();
      _ask = null;
      _card = null;
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _locked) return;
    setState(() {
      _busy = true;
      _ask = null;
      _log.add(_Line('Ikaw', text));
    });
    _input.clear();
    if (CrisisGuard.matches(text)) {
      _chat.reset();
      _card = null;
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
    if (r != null) await _qwen(r);
  }

  Future<void> _tap(ClarifyEntry ask, ClarifyChip chip) async {
    if (_locked) return;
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
    if (r != null) await _qwen(r);
  }

  /// H3d: Accept / Cancel ng card — silip lang, walang sine-save.
  Future<void> _cardDone(ConfirmEntry card, {required bool saved}) async {
    final tag = card.hope;
    if (_busy || tag == null) return;
    setState(() {
      _busy = true;
      _card = null;
      _log.add(_Line('Ikaw', saved ? '[✓ Accept]' : '[✖ Cancel]'));
    });
    card.status = saved ? DraftStatus.saved : DraftStatus.cancelled;
    final w = Stopwatch()..start();
    final out = <_Line>[];
    try {
      final entries = await _chat.cardDone(tag, saved: saved, lang: _lang, profile: _profile);
      for (final e in entries) {
        if (e is TextEntry) out.add(_Line('Zoe', e.text));
      }
    } catch (e) {
      out.add(_Line('', 'ERROR sa cardDone: $e', debug: true));
      _chat.reset();
    }
    w.stop();
    out.add(_Line(
        '',
        '${_chat.lastDebug} · ${w.elapsedMilliseconds} ms · (silip — walang na-save)'
            ' · session: ${_chat.flow.session ?? 'wala'}',
        debug: true));
    _add(out);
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
        if (e is ConfirmEntry) {
          out.add(_Line('Zoe', '[CARD] ${HopePreviewFormat.card(e, now: DateTime.now())}'));
          _card = e;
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

  // ───────────────────────── H3d: Qwen (Plus) ─────────────────────────

  /// Remix ni Qwen ng choice / close line at 3 hakbang para sa steps card —
  /// gaya ng chat (ChatPreviewBrain._hopeQwen), pero hinihintay at may oras.
  Future<void> _qwen(HopeReply r) async {
    final remix = r.remix;
    final ask = r.stepsAsk;
    if (remix == null && ask == null) return;
    if (!_qwenOn) {
      _add([const _Line('', 'Qwen: OFF → script / template lang (gaya ng Lite)', debug: true)]);
      return;
    }
    final plus = await ZoeSpeaker.instance.canSpeak();
    if (!mounted) return;
    setState(() => _plus = plus);
    if (!plus) {
      _add([const _Line('', 'hindi Plus → script / template lang (gaya ng H3b)', debug: true)]);
      return;
    }
    setState(() => _qwenBusy = true);
    try {
      await _warmOnce();
      if (remix != null) await _remix(remix);
      if (ask != null) await _steps(ask);
    } finally {
      if (mounted) setState(() => _qwenBusy = false);
    }
  }

  Future<void> _remix(HopeRemix x) async {
    final step = x.step.remixSlot;
    final script = x.script;
    final userText = x.userText;
    _add([_Line('', 'remix $step… (hinihintay si Qwen)', debug: true)], keepBusy: true);
    final w = Stopwatch()..start();
    ContextPack base;
    try {
      base = await ContextPackBuilder().build(userText);
    } catch (_) {
      base = ContextPack.empty;
    }
    final pack = base.forHope(
      topic: x.topic,
      step: step,
      userTone: x.userTone,
      zoeMood: x.zoeMood,
      line: script,
    );
    final spoken = await ZoeSpeaker.instance.remix(
      userText,
      pack: pack,
      hope: HopeCheck(step: step, script: script),
      fallback: script,
      language: _lang,
      timeout: InferenceConfig.speakBackgroundTimeout,
    );
    w.stop();
    final out = <_Line>[
      if (spoken.fromQwen) _Line('Zoe ✨Qwen', spoken.text) else const _Line('Zoe', '(script pa rin — walang palit)'),
      _Line(
          '',
          'remix $step · ${spoken.summary} · kabuuan ${w.elapsedMilliseconds} ms'
              ' · ${script.length} → ${spoken.fromQwen ? spoken.text.length : script.length} letra'
              ' · USER kay Qwen: "${HopePreviewFormat.raw(userText, max: 60)}"',
          debug: true),
      if (spoken.issues.isNotEmpty) _Line('', 'issues: ${spoken.issues.join('; ')}', debug: true),
      if (!spoken.fromQwen && spoken.raw.trim().isNotEmpty)
        _Line('', 'raw: ${HopePreviewFormat.raw(spoken.raw)}', debug: true),
    ];
    _add(out, keepBusy: true);
  }

  Future<void> _steps(StepsAsk a) async {
    final card = a.card;
    final item = a.item;
    _add([_Line('', 'steps ni Qwen para sa "$item"… (template muna sa card)', debug: true)], keepBusy: true);
    final w = Stopwatch()..start();
    final spoken = await ZoeSpeaker.instance.steps(
      item,
      language: _lang,
      timeout: InferenceConfig.speakBackgroundTimeout,
    );
    w.stop();
    final out = <_Line>[];
    final steps = spoken.steps;
    final draft = card.steps;
    if (steps != null && draft != null) {
      final stillOpen = identical(_card, card) && card.isPending && !draft.edited;
      if (stillOpen) {
        card.steps = draft.copyWith(steps: steps, fromZoe: true);
        out.add(_Line('Zoe', '[CARD] ${HopePreviewFormat.card(card, now: DateTime.now())}'));
      } else {
        out.add(_Line('', 'dumating ang steps pero tapos na ang card → walang palit: '
            '${HopePreviewFormat.steps(steps)}', debug: true));
      }
    } else {
      out.add(const _Line('Zoe', '(template pa rin — walang palit)'));
    }
    out.add(_Line('', 'steps · ${spoken.summary} · kabuuan ${w.elapsedMilliseconds} ms', debug: true));
    if (spoken.issues.isNotEmpty) out.add(_Line('', 'issues: ${spoken.issues.join('; ')}', debug: true));
    if (steps == null && spoken.raw.trim().isNotEmpty) {
      out.add(_Line('', 'raw: ${HopePreviewFormat.raw(spoken.raw)}', debug: true));
    }
    _add(out, keepBusy: true);
  }

  // ───────────────────────── Log ─────────────────────────

  void _add(List<_Line> lines, {bool keepBusy = false}) {
    if (!mounted) return;
    setState(() {
      _log.addAll(lines);
      if (!keepBusy) _busy = false;
    });
  }

  String get _plusLabel => switch (_plus) {
        null => '?',
        true => 'handa',
        false => 'hindi',
      };

  String get _transcript => [
        'ZoeHope Flow preview (H5d) · ${_lang.name} · stressHelp ${_help?.value ?? '-'}'
            ' · tasks ${_tasks.label} · memory ${_mem.label}'
            ' · Qwen ${_qwenOn ? 'auto' : 'OFF'} · Plus $_plusLabel',
        ..._log.map((l) => '$l'),
      ].join('\n');

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12);
    const dropStyle = TextStyle(fontSize: 12, color: Colors.black87);
    final ask = _ask;
    final card = _card;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Flow preview (H5d)', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (_locked)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            Text(
              'Silip lang — walang sine-save, hindi itinatala sa hope_seen. Zoe Plus: $_plusLabel',
              style: small,
            ),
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
                  style: dropStyle,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('wala (may ask)')),
                    for (final h in StressHelp.values) DropdownMenuItem(value: h, child: Text(h.value)),
                  ],
                  onChanged: (h) => setState(() => _help = h),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('tasks:', style: small),
                DropdownButton<_Tasks>(
                  value: _tasks,
                  isDense: true,
                  style: dropStyle,
                  items: [for (final t in _Tasks.values) DropdownMenuItem(value: t, child: Text(t.label))],
                  onChanged: (t) => setState(() => _tasks = t ?? _Tasks.real),
                ),
                const SizedBox(width: 8),
                const Text('memory:', style: small),
                DropdownButton<_Mem>(
                  value: _mem,
                  isDense: true,
                  style: dropStyle,
                  items: [for (final m in _Mem.values) DropdownMenuItem(value: m, child: Text(m.label))],
                  onChanged: (m) => setState(() => _mem = m ?? _Mem.real),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(_qwenOn ? 'Qwen: auto' : 'Qwen: OFF', style: small),
                  selected: _qwenOn,
                  onSelected: _qwenBusy ? null : (v) => setState(() => _qwenOn = v),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text('Halimbawa (14 topics):', style: small),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final t in _examples.keys)
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(t, style: const TextStyle(fontSize: 11)),
                    onPressed: _locked ? null : () => _example(t),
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
                  onPressed: _locked ? null : _send,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Ipadala'),
                ),
                OutlinedButton.icon(
                  onPressed: _locked ? null : _restart,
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
                      onPressed: _locked ? null : () => _tap(ask, c),
                    ),
                ],
              ),
            ],
            if (card != null && card.hope != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: _lavender.withValues(alpha: 0.5)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(HopePreviewFormat.card(card, now: DateTime.now()), style: small),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        // Hindi naka-lock habang si Qwen ay gumagawa ng steps —
                        // para masubukan ang "tapos na ang card → walang palit".
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: _lavender),
                          onPressed: _busy ? null : () => _cardDone(card, saved: true),
                          child: const Text('✓ Accept (silip)'),
                        ),
                        OutlinedButton(
                          onPressed: _busy ? null : () => _cardDone(card, saved: false),
                          child: const Text('✖ Cancel'),
                        ),
                      ],
                    ),
                  ],
                ),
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
                            color: l.who == 'Zoe ✨Qwen' ? _qwenInk : null,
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