import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/core/services/data_wipe.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_empty_state.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/task.dart';
import 'package:zoe_remind/database/models/task_category.dart';
import 'package:zoe_remind/database/repositories/task_category_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/tasks/controllers/task_list_logic.dart';
import 'package:zoe_remind/features/tasks/models/task_status.dart';
import 'package:zoe_remind/features/tasks/widgets/delete_task_dialog.dart';
import 'package:zoe_remind/features/tasks/widgets/task_card.dart';
import 'package:zoe_remind/features/tasks/widgets/task_filter_chips.dart';
import 'package:zoe_remind/features/tasks/widgets/tasks_empty_state.dart';

/// Tasks tab: filter chips, tasks grouped by day, + button → New Task screen.
/// Kada minuto (at pagbalik sa app) chine-check kung may bagong Missed.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with WidgetsBindingObserver {
  final _repo = TaskRepository();
  final _categoryRepo = TaskCategoryRepository();
  final _search = TextEditingController();

  List<Task> _all = const [];
  TaskCategories _categories = TaskCategories.empty;
  Timer? _minuteTimer;
  TaskFilter _filter = TaskFilter.all;
  bool _loading = true;
  bool _failed = false;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _search.addListener(() => setState(() {}));
    // Settings › "Delete all data" → i-refresh.
    DataWipe.instance.done.addListener(_load);
    _load();
    _minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DataWipe.instance.done.removeListener(_load);
    _minuteTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  // ---------- data ----------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  /// Kada minuto: i-record ang bagong Missed at i-refresh ang labels
  /// (Missed / 🔒 pagpasok ng bagong araw).
  Future<void> _tick() async {
    if (!mounted) return;
    try {
      final added = await _repo.recordMissed();
      if (added > 0) {
        await _load();
        return;
      }
    } catch (e) {
      debugPrint('Recording missed tasks failed: $e');
    }
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      await _repo.recordMissed();
      final tasks = await _repo.getAll();
      final categories = await _categoryRepo.getLookup();
      if (!mounted) return;
      setState(() {
        _all = tasks;
        _categories = categories;
        _loading = false;
        _failed = false;
      });
    } catch (e) {
      debugPrint('Loading tasks failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _replace(Task updated) {
    setState(() {
      _all = [for (final t in _all) t.id == updated.id ? updated : t];
    });
  }

  Future<void> _toggle(Task task, {bool showUndo = true}) async {
    final id = task.id;
    if (id == null) return;
    final nowDone = !task.isDone;

    // update the UI right away, then save
    _replace(task.copyWith(
      status: nowDone ? Task.statusDone : Task.statusPending,
      completedAt: nowDone ? DateTime.now().toIso8601String() : null,
      clearCompletedAt: !nowDone,
    ));
    if (nowDone) HapticFeedback.lightImpact();

    try {
      await _repo.setDone(id, nowDone);
    } on TaskLockedException catch (e) {
      _replace(task);
      _snack(e.toString(), error: true);
      return;
    } catch (e) {
      debugPrint('Updating task failed: $e');
      _replace(task); // put it back
      _snack("Couldn't update the task. Please try again.", error: true);
      return;
    }

    if (nowDone && showUndo && mounted) {
      _snack(
        'Done! Nice work ✨',
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            final current = _all.where((t) => t.id == id).firstOrNull;
            if (current != null && current.isDone) _toggle(current, showUndo: false);
          },
        ),
      );
    }
  }

  Future<void> _delete(Task task) async {
    final id = task.id;
    if (id == null) return;
    setState(() => _all = _all.where((t) => t.id != id).toList());
    try {
      await _repo.delete(id);
      _snack('Task deleted');
    } on TaskLockedException catch (e) {
      _snack(e.toString(), error: true);
      _load();
    } catch (e) {
      debugPrint('Deleting task failed: $e');
      _snack("Couldn't delete the task.", error: true);
      _load();
    }
  }

  // ---------- navigation ----------

  Future<void> _openNew() async {
    final saved = await context.push<bool>('/tasks/new');
    await _load(); // reload kahit cancel — baka nag-edit ng categories
    if (saved == true) _snack('Task saved ✨');
  }

  Future<void> _openEdit(Task task) async {
    await context.push<bool>('/tasks/edit/${task.id}');
    await _load(); // reload kahit cancel — baka nag-edit ng categories
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _search.clear();
    });
  }

  // ---------- snackbar ----------

  void _snack(String text, {SnackBarAction? action, bool error = false}) {
    if (mounted) ZoeSnack.show(context, text, action: action, error: error);
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final summary = TaskListLogic.weekSummary(_all, now);
    final visible = TaskListLogic.applyFilter(_all, _filter, now,
        query: _search.text, categoryLabel: _categories.label);
    final groups = TaskListLogic.group(visible, _filter, now);
    _now = now;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (ZoeTheme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: HomeColors.cream,
        floatingActionButton: ZoeFab(label: 'New task', onTap: _openNew),
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: HomeColors.lavender,
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 90),
              children: [
                _Header(
                  subtitle: TaskListLogic.weekSummaryText(summary),
                  searching: _searching,
                  onSearchTap: _toggleSearch,
                ),
                if (_searching)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 0, ZoeSpace.screen, 4),
                    child: ZoeField.search(controller: _search, hint: 'Search your tasks…', autofocus: true),
                  ),
                TaskFilterChips(
                  selected: _filter,
                  onChanged: (f) => setState(() => _filter = f),
                ),
                if (_loading)
                  Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator(color: HomeColors.lavender)),
                  )
                else if (_failed)
                  ZoeEmptyState(
                    title: "Couldn't load your tasks",
                    body: 'Something went wrong. Your tasks are still saved.',
                    action: ZoeButton.small(
                      label: 'Try again',
                      onTap: () {
                        setState(() => _loading = true);
                        _load();
                      },
                    ),
                  )
                else if (groups.isEmpty)
                  TasksEmptyState(filter: _filter, searching: _search.text.trim().isNotEmpty)
                else
                  for (final g in groups) ..._buildGroup(g),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Same "now" for every card in one build.
  DateTime _now = DateTime.now();

  /// Isang label, isang card bawat araw.
  List<Widget> _buildGroup(TaskGroup g) => [
        Padding(
          padding: ZoeSpace.screenSides,
          child: ZoeSection(g.label, top: 14),
        ),
        Padding(
          padding: ZoeSpace.screenSides,
          child: ZoeCardList(children: [for (final t in g.tasks) _buildTask(t, g.showDate)]),
        ),
      ];

  Widget _buildTask(Task t, bool showDate) {
    final status = TaskStatus.of(t, _now);
    return Dismissible(
      key: ValueKey('task-${t.id}'),
      // History 🔒 → bawal i-swipe-delete.
      direction: status.isLocked ? DismissDirection.none : DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDeleteTask(context, t.title),
      onDismissed: (_) => _delete(t),
      background: Container(
        color: HomeColors.coralLight,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: HomeColors.coral, size: 22),
      ),
      child: TaskRow(
        task: t,
        status: status,
        categories: _categories,
        showDate: showDate,
        onToggle: () => _toggle(t),
        onTap: () => _openEdit(t),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String subtitle;
  final bool searching;
  final VoidCallback onSearchTap;

  const _Header({required this.subtitle, required this.searching, required this.onSearchTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 10, 12, 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text('Tasks', style: ZoeText.h1)),
                  Text(subtitle, style: ZoeText.caption),
                ],
              ),
            ),
            ZoeIconButton(
              icon: searching ? Icons.close_rounded : Icons.search_rounded,
              label: searching ? 'Close search' : 'Search tasks',
              color: HomeColors.lavender,
              fill: HomeColors.lavenderLight,
              onTap: onSearchTap,
            ),
          ],
        ),
      );
}