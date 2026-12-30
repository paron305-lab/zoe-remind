import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_empty_state.dart';
import 'package:zoe_remind/core/widgets/zoe_segmented.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/note_repository.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/database/repositories/statistics_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/home/widgets/timeline_stats.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/features/statistics/widgets/history_cards.dart';
import 'package:zoe_remind/features/statistics/widgets/history_charts.dart';
import 'package:zoe_remind/features/statistics/widgets/history_header.dart';

enum HistoryRange { month, year, allTime }

/// "See all" sa Home → Your Zoe History.
/// Lahat ng numero ay binibilang mula sa zoe.db (StatisticsRepository).
class HistoryStatisticsScreen extends StatefulWidget {
  const HistoryStatisticsScreen({super.key});

  @override
  State<HistoryStatisticsScreen> createState() => _HistoryStatisticsScreenState();
}

class _HistoryStatisticsScreenState extends State<HistoryStatisticsScreen> {
  final _stats = StatisticsRepository();

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  HistoryRange _range = HistoryRange.month;

  /// Unang araw ng buwan (Month) o ng taon (Year) na tinitingnan.
  late DateTime _anchor;

  StatsBuckets? _data;
  DateTime? _earliest;
  bool _loading = true;

  /// Para hindi mag-overwrite ang lumang query kapag mabilis pumindot.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _anchor = DateTime(now.year, now.month);
    _load(recordMissed: true);
    NoteRepository.changes.addListener(_reload);
    ChatHistoryRepository.changes.addListener(_reload);
    ReminderAlarmService.instance.changes.addListener(_reload);
  }

  @override
  void dispose() {
    NoteRepository.changes.removeListener(_reload);
    ChatHistoryRepository.changes.removeListener(_reload);
    ReminderAlarmService.instance.changes.removeListener(_reload);
    super.dispose();
  }

  void _reload() => _load();

  // ───────────────────────── data ─────────────────────────

  (DateTime, DateTime, StatsGroup) _window() {
    switch (_range) {
      case HistoryRange.month:
        return (
          _anchor,
          DateTime(_anchor.year, _anchor.month + 1),
          StatsGroup.day,
        );
      case HistoryRange.year:
        return (DateTime(_anchor.year), DateTime(_anchor.year + 1), StatsGroup.month);
      case HistoryRange.allTime:
        return (DateTime(1970), DateTime(9999), StatsGroup.year);
    }
  }

  Future<void> _load({bool recordMissed = false}) async {
    final id = ++_request;
    try {
      if (recordMissed) {
        // Siguraduhing naka-record na ang lahat ng Missed bago bumilang.
        final now = DateTime.now();
        final active = await ReminderAlarmService.instance.activeAlarmOccurrences();
        await ReminderRepository().recordMissed(pending: active, now: now);
        await TaskRepository().recordMissed(now: now);
      }
      final (from, to, group) = _window();
      final data = await _stats.load(from: from, to: to, group: group);
      final earliest = await _stats.earliestDay();
      if (!mounted || id != _request) return;
      setState(() {
        _data = data;
        _earliest = earliest;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Loading history failed: $e');
      if (mounted && id == _request) setState(() => _loading = false);
    }
  }

  void _setRange(int i) {
    final r = HistoryRange.values[i];
    if (r == _range) return;
    HapticFeedback.selectionClick();
    final now = DateTime.now();
    setState(() {
      _range = r;
      // Month → kasalukuyang buwan ng taong tinitingnan (o ngayon).
      _anchor = r == HistoryRange.month && _anchor.year == now.year
          ? DateTime(now.year, now.month)
          : r == HistoryRange.month
              ? DateTime(_anchor.year, 12)
              : DateTime(_anchor.year, _anchor.month);
      _loading = true;
    });
    _load();
  }

  void _shift(int step) {
    HapticFeedback.selectionClick();
    setState(() {
      _anchor = _range == HistoryRange.month
          ? DateTime(_anchor.year, _anchor.month + step)
          : DateTime(_anchor.year + step, _anchor.month);
      _loading = true;
    });
    _load();
  }

  bool get _canGoNext {
    final now = DateTime.now();
    if (_range == HistoryRange.month) {
      return _anchor.isBefore(DateTime(now.year, now.month));
    }
    return _anchor.year < now.year;
  }

  bool get _canGoPrev {
    final first = _earliest;
    if (first == null) return false;
    if (_range == HistoryRange.month) {
      return _anchor.isAfter(DateTime(first.year, first.month));
    }
    return _anchor.year > first.year;
  }

  bool get _isCurrent {
    final now = DateTime.now();
    if (_range == HistoryRange.month) {
      return _anchor.year == now.year && _anchor.month == now.month;
    }
    return _anchor.year == now.year;
  }

  // ───────────────────────── labels ─────────────────────────

  String get _periodLabel => switch (_range) {
        HistoryRange.month => '${_months[_anchor.month - 1]} ${_anchor.year}',
        HistoryRange.year => '${_anchor.year}',
        HistoryRange.allTime => 'All time',
      };

  String _periodSub(int activities) {
    final n = countOf(activities, 'activity', 'activities');
    switch (_range) {
      case HistoryRange.month:
        return _isCurrent ? '$n this month' : n;
      case HistoryRange.year:
        return _isCurrent ? '$n so far' : n;
      case HistoryRange.allTime:
        final first = _earliest;
        if (first == null) return 'No activity yet';
        return '$n since ${_months[first.month - 1].substring(0, 3)} ${first.year}';
    }
  }

  // ───────────────────────── build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: HomeColors.cream,
        body: Column(
          children: [
            HistoryHeader(
              periodLabel: _periodLabel,
              periodSub: data == null ? ' ' : _periodSub(data.totalActivities),
              onBack: () => context.canPop() ? context.pop() : context.go('/home'),
              showArrows: _range != HistoryRange.allTime,
              onPrev: _canGoPrev ? () => _shift(-1) : null,
              onNext: _canGoNext ? () => _shift(1) : null,
            ),
            Expanded(
              child: RefreshIndicator(
                color: HomeColors.lavender,
                onRefresh: () => _load(recordMissed: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 14, ZoeSpace.screen, 32),
                  children: [
                    ZoeSegmented<int>(
                      values: const [0, 1, 2],
                      selected: _range.index,
                      label: (i) => const ['Month', 'Year', 'All time'][i],
                      onChanged: _setRange,
                    ),
                    const SizedBox(height: 14),
                    if (data == null && _loading)
                      Padding(
                        padding: const EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator(color: HomeColors.lavender)),
                      )
                    else if (data == null)
                      ZoeEmptyState(
                        title: "Couldn't load your history",
                        body: 'Something went wrong. Your data is still saved.',
                        action: ZoeButton.small(label: 'Try again', onTap: _load),
                      )
                    else
                      AnimatedOpacity(
                        opacity: _loading ? 0.5 : 1,
                        duration: const Duration(milliseconds: 150),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ...switch (_range) {
                              HistoryRange.month => _monthBody(data),
                              HistoryRange.year => _yearBody(data),
                              HistoryRange.allTime => _allTimeBody(data),
                            },
                            const SizedBox(height: ZoeSpace.gap),
                            ZoeButton(
                              label: 'Ask Zoe about this',
                              icon: Icons.chat_bubble_outline_rounded,
                              kind: ZoeButtonKind.outline,
                              onTap: () => context.go('/chat'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(String title, [String? hint]) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(title, style: ZoeText.h2))),
            if (hint != null) Text(hint, style: ZoeText.caption),
          ],
        ),
      );

  // ───────────── Month ─────────────

  List<Widget> _monthBody(StatsBuckets d) {
    final daysInMonth = DateTime(_anchor.year, _anchor.month + 1, 0).day;
    final weekCount = (daysInMonth - 1) ~/ 7 + 1;
    final weeks = List<int>.filled(weekCount, 0);
    d.tasksDone.forEach((key, count) {
      final day = int.tryParse(key.length >= 10 ? key.substring(8, 10) : '');
      if (day == null || day < 1) return;
      final w = (day - 1) ~/ 7;
      weeks[w < weekCount ? w : weekCount - 1] += count;
    });

    final done = d.totalTasksDone;
    var bestWeek = 0;
    for (var i = 1; i < weeks.length; i++) {
      if (weeks[i] > weeks[bestWeek]) bestWeek = i;
    }
    final period = _isCurrent ? 'this month' : 'in ${_months[_anchor.month - 1]}';
    final thisWeek = _isCurrent ? (DateTime.now().day - 1) ~/ 7 : -1;

    final String title;
    final String body;
    if (d.totalTasks == 0) {
      title = 'No tasks $period yet.';
      body = 'Add a task and Zoe will keep count here.';
    } else if (done == 0) {
      title = 'No tasks completed $period yet.';
      body = '${formatCount(d.totalTasksOpen)} still open. You got this 💪';
    } else {
      title = 'You completed ${countOf(done, 'task')} $period.';
      body = 'Week ${bestWeek + 1} was your busiest, with ${formatCount(weeks[bestWeek])} done.';
    }

    return [
      TaskDonutCard(done: done, open: d.totalTasksOpen),
      const SizedBox(height: ZoeSpace.gap),
      StatRow(stats: [
        _reminders(d),
        ZoeStat(
          value: d.totalNotes,
          label: d.totalNotes == 1 ? 'Note' : 'Notes',
          tone: ZoeTone.lavender,
          icon: Icons.description_rounded,
        ),
      ]),
      const SizedBox(height: ZoeSpace.gap),
      StatRow(stats: [
        _chats(d),
        ZoeStat(value: d.totalMissed, label: 'Missed', tone: ZoeTone.amber, icon: Icons.schedule_rounded),
      ]),
      const SizedBox(height: 16),
      _heading('Tasks per week', 'Completed'),
      HistoryBarChart(
        height: 56,
        barWidth: 34,
        bars: [
          for (var i = 0; i < weeks.length; i++)
            HistoryBar('W${i + 1}', weeks[i], name: 'Week ${i + 1}', now: i == thisWeek),
        ],
      ),
      const SizedBox(height: ZoeSpace.gap),
      ZoeInsightCard(title: title, body: body),
    ];
  }

  // ───────────── Year ─────────────

  List<Widget> _yearBody(StatsBuckets d) {
    final now = DateTime.now();
    final y = _anchor.year;
    final bars = <HistoryBar>[];
    var bestMonth = -1;
    var bestValue = 0;
    for (var m = 1; m <= 12; m++) {
      final value = d.activitiesFor('$y-${m.toString().padLeft(2, '0')}');
      if (value > bestValue) {
        bestValue = value;
        bestMonth = m;
      }
      final name = _months[m - 1];
      bars.add(HistoryBar(name[0], value, name: name, now: y == now.year && m == now.month));
    }

    final title = bestMonth == -1
        ? 'No activity in $y yet.'
        : _isCurrent
            ? "You've been most active in ${_months[bestMonth - 1]}."
            : 'You were most active in ${_months[bestMonth - 1]}.';
    final body = bestMonth == -1
        ? 'Tasks, reminders, notes and Zoe chats will show up here.'
        : '${countOf(bestValue, 'activity', 'activities')} that month.';

    return [
      _heading('Monthly overview', 'Activities'),
      HistoryBarChart(bars: bars),
      const SizedBox(height: 14),
      _summary(d),
      const SizedBox(height: ZoeSpace.gap),
      ZoeInsightCard(title: title, body: body),
    ];
  }

  // ───────────── All time ─────────────

  List<Widget> _allTimeBody(StatsBuckets d) {
    final now = DateTime.now();
    final years = d.activityKeys.map(int.tryParse).whereType<int>().toSet();
    final firstYear = _earliest?.year ?? now.year;
    final lastYear = [now.year, ...years].reduce((a, b) => a > b ? a : b);

    final bars = <HistoryBar>[];
    var bestYear = -1;
    var bestValue = 0;
    for (var y = firstYear; y <= lastYear; y++) {
      final value = d.activitiesFor('$y');
      if (value > bestValue) {
        bestValue = value;
        bestYear = y;
      }
      bars.add(HistoryBar('$y', value, now: y == now.year));
    }

    final total = d.totalActivities;
    final tasks = countOf(d.totalTasksDone, 'task');
    final reminders = countOf(d.totalReminders, 'reminder');
    final title = total == 0 ? 'Your history starts today.' : 'Zoe has helped you ${countOf(total, 'time')}.';
    final body = total == 0
        ? 'Tasks, reminders, notes and Zoe chats will show up here.'
        : bars.length == 1
            ? '$tasks done and $reminders so far.'
            : '$bestYear was your busiest year, with ${countOf(bestValue, 'activity', 'activities')}.';

    return [
      ZoeInsightCard(title: title, body: body),
      const SizedBox(height: 14),
      _summary(d),
      const SizedBox(height: 16),
      _heading('Yearly overview', 'Activities'),
      YearRows(bars: bars),
    ];
  }

  // ───────────── Mga bilang ─────────────

  ZoeStat _reminders(StatsBuckets d) => ZoeStat(
        value: d.totalReminders,
        label: d.totalReminders == 1 ? 'Reminder' : 'Reminders',
        tone: ZoeTone.coral,
        icon: Icons.notifications_rounded,
      );

  ZoeStat _chats(StatsBuckets d) => ZoeStat(
        value: d.totalChats,
        label: d.totalChats == 1 ? 'Zoe chat' : 'Zoe chats',
        tone: ZoeTone.sky,
        icon: Icons.chat_bubble_rounded,
      );

  Widget _summary(StatsBuckets d) => StatRow(stats: [
        ZoeStat(
          value: d.totalTasksDone,
          label: d.totalTasksDone == 1 ? 'Task done' : 'Tasks done',
          tone: ZoeTone.mint,
          icon: Icons.task_alt_rounded,
        ),
        _reminders(d),
        _chats(d),
      ]);
}