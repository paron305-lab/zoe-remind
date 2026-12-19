import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/hope/follow_up_rules.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_learner.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/ai/hope/mood_matrix.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/hope_stats_repository.dart';
import 'package:zoe_remind/database/repositories/hope_votes_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// Developer › 22 (ZoeHope H5e): **Mood + Follow-ups + Natutunan**.
///
///   • Mood matrix: mensahe + pekeng oras + ilang araw na walang chat + mood ni
///     Zoe → aling sitwasyon at linya. O pumili mismo ng sitwasyon × mood × tono.
///   • Follow-up: paano nababasa ang "ganun pa rin", "okay na ako"… at ang linya
///     ni Zoe para sa napiling topic.
///   • Natutunan: ang TOTOONG `hope_stats` at `hope_votes`, ano ang kusang
///     tatandaan, at mga button para magsimula ulit.
///
/// Ang unang dalawa ay silip lang (hindi itinatala sa hope_seen, walang
/// binibilang).
class LearnPreviewCard extends StatefulWidget {
  const LearnPreviewCard({super.key});

  @override
  State<LearnPreviewCard> createState() => _LearnPreviewCardState();
}

class _LearnPreviewCardState extends State<LearnPreviewCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _coral = Color(0xFFF0768E);
  static const _ink = Color(0xFF6B6880);

  final _moodText = TextEditingController(text: 'ang pangit ng araw ko');
  final _followText = TextEditingController(text: 'ganun pa rin');
  final _learner = HopeLearner.app();
  final _stats = HopeStatsRepository();
  final _votes = HopeVotesRepository();
  final _log = <String>[];

  ZoeLanguage _lang = ZoeLanguage.both;
  TalkStyle? _style;
  MoodState _mood = MoodState.content;
  int _hour = 15;
  int _gap = 0;

  /// null = basahin mula sa mensahe.
  MoodSituation? _situation;
  UserTone? _tone;
  String _topic = 'overwhelmed';
  bool _busy = false;

  List<HelpStat> _rows = const [];
  List<HopeVote> _voted = const [];
  LearnView _view = LearnView.none;
  SavedHelp? _saved;
  bool _memoryOn = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _moodText.dispose();
    _followText.dispose();
    super.dispose();
  }

  // ───────────────────────── Mood matrix ─────────────────────────

  CompanionProfile get _profile => CompanionProfile(style: _style);

  Future<void> _moodPreview() => _run(() async {
        final text = _moodText.text.trim();
        final MoodPick? pick;
        final String how;
        final s = _situation;
        if (s != null) {
          final tone = _tone != null && s.tones.contains(_tone) ? _tone! : s.tones.first;
          pick = MoodPick(s, s.moods.contains(_mood) ? _mood : s.moods.first, tone);
          how = 'pinili';
        } else {
          final n = DateTime.now();
          pick = MoodMatrix.pick(
            text,
            MoodContext(
              now: DateTime(n.year, n.month, n.day, _hour),
              tone: ChatRouter.toneOf(text),
              mood: _mood,
              gapDays: _gap,
              feeling: IntentRules.isFeeling(ChatRouter.clean(text)),
            ),
          );
          how = 'mula sa mensahe';
        }
        final out = ['— Mood: ${s == null ? '"$text"' : s.slot} · $_hour:00 · ${_lang.name} · ${_style?.value ?? 'default'}'];
        if (pick == null) {
          out.add('Zoe: (walang sitwasyon → dating daan)');
          return out;
        }
        final line = await HopeRepo.instance.pick(pick.query(lang: _lang, profile: _profile, remember: false));
        out
          ..add('Zoe: ${line?.render() ?? '(walang linya)'}')
          ..add('   · $how → $pick · ${line?.rung ?? '-'}'
              '${pick.situation.scriptOnly ? ' · script lang, walang 👍 / 👎' : ''} · pagkatapos: ${pick.situation.talk.name}');
        return out;
      });

  // ───────────────────────── Follow-up ─────────────────────────

  static HopeStep _stepOf(HopeFollow? f) => switch (f) {
        HopeFollow.whatIf => HopeStep.whatIf,
        HopeFollow.didntHelp => HopeStep.didntHelp,
        HopeFollow.better => HopeStep.better,
        HopeFollow.worse => HopeStep.worse,
        HopeFollow.askOpinion => HopeStep.askOpinion,
        HopeFollow.thanks => HopeStep.thanks,
        HopeFollow.reopen => HopeStep.reopen,
        HopeFollow.more || null => HopeStep.more1,
      };

  Future<void> _followPreview() => _run(() async {
        final text = _followText.text.trim();
        final kind = HopeFlow.followOf(text, ChatRouter.of(text));
        final step = _stepOf(kind);
        final line = await HopeRepo.instance.pick(HopeQuery(
          section: 'topic',
          slot: '$_topic.${step.slot}',
          lang: _lang,
          style: _style,
          remember: false,
        ));
        return [
          '— Follow-up: "$text" · $_topic · ${_lang.name}',
          'Zoe: ${line?.render() ?? HopeChat.codeLine(step, _lang)}',
          '   · ${kind?.key ?? 'hindi sigurado → nakikinig (more)'} → $_topic.${step.slot} · ${line?.rung ?? 'code'}'
              '${FollowUpRules.isReopen(text) ? ' · pwede ring reopen (≤ 6 oras)' : ''}',
        ];
      });

  // ───────────────────────── Natutunan ─────────────────────────

  Future<void> _load() async {
    try {
      final on = await SettingsRepository().isLongTermMemoryOn();
      final rows = await _stats.all();
      final votes = await _votes.all();
      final view = await _learner.view();
      final saved = await _learner.saved();
      if (!mounted) return;
      setState(() {
        _memoryOn = on;
        _rows = rows;
        _voted = votes;
        _view = view;
        _saved = saved;
      });
    } catch (e) {
      if (mounted) setState(() => _log.add('   · ERROR: $e'));
    }
  }

  List<String> get _learned {
    final auto = LearnRules.auto(_rows);
    final saved = _saved;
    return [
      if (!_memoryOn) '⚠️ OFF ang long-term memory → walang binibilang at ginagamit',
      if (_rows.isEmpty) 'Wala pang natutunan.',
      for (final r in _rows) '$r',
      if (_rows.isNotEmpty)
        for (final t in {for (final r in _rows) r.topic})
          'chips sa $t: ${_view.orderFor(t).map((h) => h.value).join(' → ')}'
              '${LearnRules.hint(t, _rows) == null ? '' : ' · hint: ${LearnRules.hint(t, _rows)!.value}'}',
      'pahiwatig ("Last time…"): ${_view.hintReady ? 'pwede na' : 'hintay muna (isang beses bawat 7 araw)'}',
      'kusang tatandaan: ${auto?.value ?? 'hindi pa sapat (3 gamit, 2 gumaan, mabibigat na topic)'}',
      'naka-save: ${saved == null ? 'wala' : '${saved.help.value} (${saved.learned ? 'natutunan' : 'sinabi ng user'})'}',
      '👍 / 👎: ${_voted.length}',
      for (final v in _voted.take(10)) '${v.vote > 0 ? '👍' : '👎'} ${v.slotKey} · ${v.text}',
    ];
  }

  Future<void> _reset(Future<void> Function() act) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await act();
    } catch (e) {
      _log.add('   · ERROR: $e');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _load();
  }

  // ───────────────────────── Tulong ─────────────────────────

  Future<void> _run(Future<List<String>> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    List<String> out;
    try {
      out = await work();
    } catch (e) {
      out = ['   · ERROR: $e'];
    }
    if (!mounted) return;
    setState(() {
      _log.addAll(out);
      _busy = false;
    });
  }

  String get _transcript => ['Mood + Follow-ups + Natutunan (H5e)', ..._learned, '', ..._log].join('\n');

  // ───────────────────────── UI ─────────────────────────

  static const _small = TextStyle(fontSize: 12);
  static const _dropStyle = TextStyle(fontSize: 12, color: Colors.black87);
  static const _title = TextStyle(fontSize: 13, fontWeight: FontWeight.w700);

  Widget _drop<T>(T value, Map<T, String> items, ValueChanged<T> onPick) => DropdownButton<T>(
        value: value,
        isDense: true,
        style: _dropStyle,
        items: [for (final e in items.entries) DropdownMenuItem<T>(value: e.key, child: Text(e.value))],
        onChanged: (v) => setState(() => onPick(v as T)),
      );

  Widget _input(TextEditingController c, String label, VoidCallback go) => TextField(
        controller: c,
        minLines: 1,
        maxLines: 2,
        style: const TextStyle(fontSize: 13),
        onSubmitted: (_) => go(),
        decoration: InputDecoration(isDense: true, labelText: label, border: const OutlineInputBorder()),
      );

  Widget _wrap(List<Widget> children) => Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      );

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Natutunan ni Zoe (totoo)', style: _title)),
                if (_busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const SizedBox(height: 4),
            for (final l in _learned)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: SelectableText(l, style: const TextStyle(fontSize: 11.5, color: _ink)),
              ),
            const SizedBox(height: 6),
            _wrap([
              OutlinedButton(onPressed: _busy ? null : _load, child: const Text('I-refresh')),
              OutlinedButton(
                onPressed: _busy ? null : () => _reset(_learner.allowHint),
                child: const Text('Pwede ulit ang hint'),
              ),
              TextButton(
                onPressed: _busy ? null : () => _reset(_votes.clear),
                child: const Text('Burahin ang 👍 / 👎', style: TextStyle(color: _coral)),
              ),
              TextButton(
                onPressed: _busy ? null : () => _reset(_learner.clear),
                child: const Text('Burahin ang natutunan', style: TextStyle(color: _coral)),
              ),
            ]),
            const Divider(height: 20),
            _wrap([
              for (final l in ZoeLanguage.values)
                ChoiceChip(
                  label: Text(l.label, style: _small),
                  selected: _lang == l,
                  onSelected: (_) => setState(() => _lang = l),
                ),
              _drop<TalkStyle?>(
                _style,
                {null: 'default', for (final s in TalkStyle.values) s: s.value},
                (v) => _style = v,
              ),
            ]),
            const SizedBox(height: 10),
            const Text('Mood matrix (silip)', style: _title),
            const SizedBox(height: 6),
            _input(_moodText, 'Mensahe (hal. "umiiyak ako", "di ako makatulog")', _moodPreview),
            const SizedBox(height: 6),
            _wrap([
              const Text('oras:', style: _small),
              _drop<int>(_hour, {for (final h in const [2, 8, 12, 15, 20, 23]) h: '$h:00'}, (v) => _hour = v),
              const Text('walang chat:', style: _small),
              _drop<int>(_gap, {for (final d in const [0, 1, 3, 7]) d: '$d araw'}, (v) => _gap = v),
              const Text('mood ni Zoe:', style: _small),
              _drop<MoodState>(_mood, {for (final m in MoodSituation.allMoods) m: m.name}, (v) => _mood = v),
              const Text('sitwasyon:', style: _small),
              _drop<MoodSituation?>(
                _situation,
                {null: 'mula sa mensahe', for (final s in MoodSituation.values) s: s.slot},
                (v) {
                  _situation = v;
                  _tone = v?.tones.first;
                },
              ),
              if (_situation case final s?)
                _drop<UserTone?>(_tone, {for (final t in s.tones) t: t.name}, (v) => _tone = v),
            ]),
            const SizedBox(height: 6),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _lavender),
              onPressed: _busy ? null : _moodPreview,
              child: const Text('Linya ng mood'),
            ),
            const SizedBox(height: 12),
            const Text('Follow-up (silip)', style: _title),
            const SizedBox(height: 6),
            _input(_followText, 'Kasunod (hal. "ganun pa rin", "okay na ako")', _followPreview),
            const SizedBox(height: 6),
            _wrap([
              const Text('topic:', style: _small),
              _drop<String>(
                _topic,
                {for (final t in [...TopicRules.topics, HopeFlow.anyTopic]) t: t},
                (v) => _topic = v,
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _lavender),
                onPressed: _busy ? null : _followPreview,
                child: const Text('Basahin'),
              ),
            ]),
            const Divider(height: 20),
            _wrap([
              OutlinedButton.icon(
                onPressed: () => Clipboard.setData(ClipboardData(text: _transcript)),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Kopyahin'),
              ),
              OutlinedButton(onPressed: () => setState(_log.clear), child: const Text('Linisin')),
            ]),
            for (final l in _log)
              Padding(
                padding: const EdgeInsets.only(top: 3),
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
        ),
      ),
    );
  }
}