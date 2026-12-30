import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/database/repositories/statistics_repository.dart';
import 'package:zoe_remind/features/companion/controllers/mood_controller.dart';
import 'package:zoe_remind/features/companion/controllers/mood_now.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/home/models/home_item.dart';
import 'package:zoe_remind/features/home/widgets/home_header.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/home/widgets/reminder_board.dart';
import 'package:zoe_remind/features/home/widgets/timeline_stats.dart';
import 'package:zoe_remind/features/reminders/models/reminder_status.dart';
import 'package:zoe_remind/features/reminders/screens/reminder_form_screen.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/features/reminders/widgets/delete_reminder_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _reminders = ReminderRepository();

  String _userName = '';
  List<HomeItem> _today = const [];
  List<HomeItem> _upcoming = const [];
  bool _loading = true;
  bool _remindersOn = true;

  /// Sunod-sunod na araw na may natapos (galing sa completion_history).
  int _streak = 0;

  /// Bawat minuto: i-refresh para maging "Missed" / "Done ✓" ang lumipas na.
  Timer? _tick;

  /// Ilang Missed ngayong araw noong huling load — para malaman kung may bago.
  int _lastMissed = 0;

  @override
  void initState() {
    super.initState();
    _loadName();
    _loadItems();
    // Done / Snooze / Dismiss sa ringing screen -> i-refresh ang Home
    ReminderAlarmService.instance.changes.addListener(_loadItems);
    // Bell sa Home at master switch sa Settings → iisang value.
    ReminderAlarmService.instance.enabled.addListener(_onEnabledChanged);
    // Pinalitan ang pangalan sa Settings → i-refresh.
    SettingsRepository.changes.addListener(_loadName);
    _loadRemindersOn();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => _loadItems());
  }

  // ---------- bell: reminders ON / OFF ----------

  Future<void> _loadRemindersOn() async {
    final on = await ReminderAlarmService.instance.loadEnabled();
    if (mounted) setState(() => _remindersOn = on);
  }

  void _onEnabledChanged() {
    final on = ReminderAlarmService.instance.enabled.value;
    if (mounted && on != _remindersOn) setState(() => _remindersOn = on);
  }

  Future<void> _toggleReminders() async {
    final on = !_remindersOn;
    setState(() => _remindersOn = on); // palitan agad ang kulay
    HapticFeedback.lightImpact();
    await ReminderAlarmService.instance.setEnabled(on);
    if (!mounted) return;
    ZoeSnack.show(
      context,
      on ? 'Reminders are on 🔔' : 'Reminders are off. Nothing will ring.',
    );
  }

  @override
  void dispose() {
    _tick?.cancel();
    ReminderAlarmService.instance.changes.removeListener(_loadItems);
    ReminderAlarmService.instance.enabled.removeListener(_onEnabledChanged);
    SettingsRepository.changes.removeListener(_loadName);
    super.dispose();
  }

  Future<void> _loadName() async {
    final settings = SettingsRepository();
    final name = await settings.getUserName();
    if (!mounted) return;
    setState(() {
      _userName = (name == null || name.isEmpty) ? 'there' : name;
    });
  }

  HomeItem _toItem(
    Reminder r,
    DateTime day, {
    bool showDate = false,
    required DateTime now,
    Map<int, DateTime> activeAlarms = const {},
  }) {
    // May alarm pa para sa occurrence na ito (naka-snooze / nagri-ring)?
    final at = ReminderStatusRules.occurrenceTime(r, day);
    final pendingAt = activeAlarms[r.id];
    final alarmPending = pendingAt != null &&
        pendingAt.year == at.year &&
        pendingAt.month == at.month &&
        pendingAt.day == at.day &&
        pendingAt.hour == at.hour &&
        pendingAt.minute == at.minute;

    final status =
        ReminderStatusRules.statusOn(r, day, now: now, alarmPending: alarmPending);
    return HomeItem(
      id: '${r.id}',
      title: r.title,
      time: ZoeDate.parseTime(r.time),
      done: status.isDone,
      dateLabel: showDate ? ZoeDate.relative(day) : null,
      repeat: r.repeat,
      day: day,
      status: status,
    );
  }

  Future<void> _loadItems() async {
    try {
      final now = DateTime.now();
      final today = ZoeDate.dayOnly(now);
      final active = await ReminderAlarmService.instance.activeAlarmOccurrences();
      // Lumipas na araw na walang Done / Dismiss → i-save as Missed sa database.
      await _reminders.recordMissed(pending: active, now: now);
      final todayList = await _reminders.getForDay(today);
      final upcoming = await _reminders.getUpcoming(days: 30);
      final streak = await StatisticsRepository().dayStreak(now: now);
      if (!mounted) return;
      final todayItems = [
        for (final r in todayList) _toItem(r, today, now: now, activeAlarms: active),
      ];
      // May bagong Missed → sabihan agad si Zoe (gentle), hindi na hintayin
      // ang 5-minutong check ng MoodController.
      final missed = _missedCount(todayItems);
      if (missed > _lastMissed) MoodController.instance.refresh();
      _lastMissed = missed;
      setState(() {
        _streak = streak;
        _today = todayItems;
        _upcoming = [
          for (final (day, r) in upcoming)
            _toItem(r, day, showDate: true, now: now, activeAlarms: active),
        ];
        _loading = false;
      });
    } catch (e) {
      debugPrint('Loading reminders failed: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  static int _missedCount(List<HomeItem> items) =>
      items.where((i) => i.status == ReminderStatus.missed).length;

  /// Checkbox — gumagana lang kapag HINDI PA oras (check nang maaga / uncheck).
  Future<void> _toggle(HomeItem item) async {
    final id = int.tryParse(item.id);
    if (id == null || item.locked || !item.status.showsCheckbox) return;
    final done = !item.done;
    // update the UI right away, then save
    setState(() {
      _today = [
        for (final i in _today)
          i.id == item.id
              ? i.copyWith(
                  done: done,
                  status: done ? ReminderStatus.doneEarly : ReminderStatus.upcoming)
              : i,
      ];
    });
    await _reminders.setDoneOn(id, item.day, done);
    await ReminderAlarmService.instance.syncById(id); // cancel o next day
    await _loadItems();
  }

  /// Pinindot ang "Missed" / "Dismissed" → tanungin kung tapos na (late).
  Future<void> _markLate(HomeItem item) async {
    final id = int.tryParse(item.id);
    if (id == null || !item.status.canMarkLate) return;
    final ok = await showZoeConfirm(
      context,
      title: 'Did you finish this?',
      message: '"${item.title}" was ${item.status.label.toLowerCase()} at ${item.timeLabel}. '
          'If you mark it as done, it moves to your history.',
      cancel: 'Not yet',
      confirm: 'Mark as done',
    );
    if (!ok || !mounted) return;
    await _reminders.setDoneOn(id, item.day, true);
    await ReminderAlarmService.instance.syncById(id);
    await _loadItems();
    if (mounted) ZoeSnack.show(context, 'Nice! Added to your history');
  }

  // ---------- delete (swipe left) ----------

  Future<bool> _confirmDelete(HomeItem item) =>
      confirmDeleteReminder(context, item.title, repeats: item.repeats);

  Future<void> _delete(HomeItem item) async {
    final id = int.tryParse(item.id);
    if (id == null || item.locked) return; // history 🔒 → bawal i-delete
    // remove right away (a repeating one can be in both lists)
    setState(() {
      _today = _today.where((i) => i.id != item.id).toList();
      _upcoming = _upcoming.where((i) => i.id != item.id).toList();
    });
    try {
      await _reminders.delete(id);
      await ReminderAlarmService.instance.cancel(id); // cancel alarm
      if (mounted) ZoeSnack.show(context, 'Reminder deleted');
    } catch (e) {
      debugPrint('Deleting reminder failed: $e');
      if (mounted) ZoeSnack.show(context, "Couldn't delete the reminder.", error: true);
    }
    await _loadItems();
  }

  // ---------- navigation ----------

  Future<void> _openNewReminder() async {
    final result = await context.push<String>('/reminders/new');
    if (result == null) return;
    await _loadItems();
    if (mounted) ZoeSnack.show(context, 'Reminder saved ✨');
  }

  /// "See history" → Your Zoe History.
  /// go() (hindi push) dahil nasa loob ng Home branch ang /home/history —
  /// mas sigurado ito sa StatefulShellRoute. Nire-refresh ang Home ng
  /// mga listener (changes) at ng timer kaya walang kailangang i-await.
  void _openHistory() {
    HapticFeedback.selectionClick();
    context.go('/home/history');
  }

  Future<void> _openEdit(HomeItem item) async {
    // History 🔒 → read-only view
    final path = item.locked
        ? '/reminders/edit/${item.id}?view=1'
        : '/reminders/edit/${item.id}';
    final result = await context.push<String>(path);
    if (result == null) return;
    await _loadItems();
    if (!mounted) return;
    switch (result) {
      case ReminderFormResult.updated:
        ZoeSnack.show(context, 'Changes saved ✨');
      case ReminderFormResult.deleted:
        ZoeSnack.show(context, 'Reminder deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _today.where((i) => i.done).length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // puting status bar icons sa ibabaw ng gradient
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: HomeColors.cream,
        floatingActionButton: ZoeFab(label: 'New reminder', onTap: _openNewReminder),
        body: RefreshIndicator(
          color: HomeColors.lavender,
          onRefresh: _loadItems,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 60),
            child: Column(
              children: [
                // Nakikinig sa mood ni Zoe: nagbabago ang linya kapag may
                // natapos, na-miss, o sinabi mo sa chat na pagod ka.
                ValueListenableBuilder<ZoeMood>(
                  valueListenable: MoodController.instance.mood,
                  builder: (context, mood, _) => HomeHeader(
                    userName: _userName,
                    total: _today.length,
                    done: done,
                    missed: _missedCount(_today),
                    mood: MoodNow.of(mood, DateTime.now()),
                    remindersOn: _remindersOn,
                    onBellTap: _toggleReminders,
                  ),
                ),
                // Nakapatong ang board sa header.
                Transform.translate(
                  offset: const Offset(0, -36),
                  child: Padding(
                    padding: ZoeSpace.screenSides,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_loading)
                          Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(child: CircularProgressIndicator(color: HomeColors.lavender)),
                          )
                        else
                          ReminderBoard(
                            hero: true,
                            items: _today,
                            onToggle: _toggle,
                            onTap: _openEdit,
                            confirmDelete: _confirmDelete,
                            onDelete: _delete,
                            onStatusTap: _markLate,
                          ),
                        const SizedBox(height: 10),
                        TimelineStats(
                          left: _today.length - done,
                          reminders: _today.length,
                          streak: _streak,
                          onSeeHistory: _openHistory,
                        ),
                        if (_upcoming.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: ZoeSpace.section, bottom: 10),
                            child: Text('Coming up', style: ZoeText.h2),
                          ),
                          ReminderBoard(
                            items: _upcoming,
                            maxRows: 5,
                            onTap: _openEdit,
                            confirmDelete: _confirmDelete,
                            onDelete: _delete,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}