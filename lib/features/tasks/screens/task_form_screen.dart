import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_segmented.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/task.dart';
import 'package:zoe_remind/database/models/task_category.dart';
import 'package:zoe_remind/database/repositories/task_category_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/widgets/form_widgets.dart';
import 'package:zoe_remind/features/tasks/widgets/category_sheet.dart';
import 'package:zoe_remind/features/tasks/widgets/delete_task_dialog.dart';

/// New Task / Edit Task. Opened from the + button (new) or by tapping a
/// task (edit). Pops `true` when something was saved or deleted so the
/// Tasks screen knows to reload.
///
/// History 🔒 task (done, at lumipas na ang araw) → read-only:
/// walang edit, walang delete.
///
/// Galing sa Zoe chat ([draft] != null): naka-prefill ang form, at kapag
/// na-save, ang bagong task id (int) ang ibinabalik sa chat.
class TaskFormScreen extends StatefulWidget {
  /// null = create a new task
  final int? taskId;

  /// Hindi pa naka-save na task galing sa Zoe chat (Edit button).
  final TaskDraft? draft;

  const TaskFormScreen({super.key, this.taskId, this.draft});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  static const _maxTitle = 120;
  static const _maxNotes = 1000;

  final _repo = TaskRepository();
  final _categoryRepo = TaskCategoryRepository();
  final _title = TextEditingController();
  final _notes = TextEditingController();

  Task? _original; // set when editing
  DateTime? _date;
  TimeOfDay? _time;
  TaskCategories _categories = TaskCategories.empty;
  String _category = Task.defaultCategory;
  TaskPriority _priority = TaskPriority.medium;

  bool _loading = false;
  bool _saving = false;

  bool get _isEdit => widget.taskId != null;

  /// Binuksan mula sa Zoe chat card.
  bool get _fromChat => widget.draft != null && !_isEdit;

  /// Done at lumipas na ang araw → history, hindi na mababago.
  bool get _locked => _original?.isLockedAt(DateTime.now()) ?? false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _loading = true;
    if (_isEdit) {
      _loadTask();
    } else if (widget.draft != null) {
      // Galing sa Zoe chat → ilagay ang naintindihan ni Zoe.
      final d = widget.draft!;
      _title.text = d.title;
      _notes.text = d.notes ?? '';
      _date = d.date;
      _time = d.date == null ? null : d.time; // walang araw → walang oras
      _priority = d.priority;
      _loadCategories(pickDefault: true);
    } else {
      _date = _today;
      _loadCategories(pickDefault: true);
    }
  }

  Future<void> _loadCategories({bool pickDefault = false}) async {
    try {
      final cats = await _categoryRepo.getLookup();
      if (!mounted) return;
      setState(() {
        _categories = cats;
        if (pickDefault) {
          final wanted = widget.draft?.category;
          _category = (wanted != null && cats.has(wanted)) ? wanted : cats.defaultKey;
        }
        _loading = false;
      });
    } catch (e) {
      debugPrint('Loading categories failed: $e');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadTask() async {
    final task = await _repo.getById(widget.taskId!);
    final cats = await _categoryRepo.getLookup();
    if (!mounted) return;
    if (task == null) {
      ZoeSnack.show(context, 'That task no longer exists.', error: true);
      context.pop(true);
      return;
    }
    setState(() {
      _original = task;
      _title.text = task.title;
      _notes.text = task.description ?? '';
      _date = task.day;
      _time = task.timeOfDay;
      _categories = cats;
      _category = cats.has(task.category) ? task.category : Task.noCategory;
      _priority = task.priority;
      _loading = false;
    });
  }

  // ---------- date / time ----------

  DateTime get _today => ZoeDate.dayOnly(DateTime.now());

  void _setDate(DateTime? d) => setState(() {
        _date = d;
        if (d == null) _time = null; // walang silbi ang oras kapag walang araw
      });

  /// Pumili ng oras nang walang petsa → ngayon.
  void _setTime(TimeOfDay? t) => setState(() {
        _time = t;
        if (t != null) _date ??= _today;
      });

  // ---------- validation (app code decides, never the AI) ----------

  String get _cleanTitle => _title.text.trim();

  /// A new date in the past isn't allowed. An overdue task can keep its old date.
  bool get _isPastDate {
    if (_date == null || !_date!.isBefore(_today)) return false;
    final originalDay = _original?.day;
    return originalDay == null || !ZoeDate.sameDay(originalDay, _date!);
  }

  bool get _canSave =>
      !_locked && _cleanTitle.isNotEmpty && !_isPastDate && !_saving && !_loading;

  /// Ang kulang lang ang itinatanong.
  ZoeHint _hint() {
    if (_locked) {
      return const ZoeHint(tone: HintTone.ok, text: 'This is done and saved in your history. ', bold: "It can't be changed.");
    }
    if (_cleanTitle.isEmpty) {
      return const ZoeHint(tone: HintTone.ask, text: 'What do you need to do? ', bold: 'Add a title first.');
    }
    if (_isPastDate) {
      return const ZoeHint(tone: HintTone.warn, text: 'That day has already passed. ', bold: 'Pick another date.');
    }
    if (_date == null) {
      return const ZoeHint(tone: HintTone.ok, text: "Got it! I'll keep this under ", bold: 'Someday.');
    }
    final when = _time == null
        ? ZoeDate.relative(_date!)
        : '${ZoeDate.relative(_date!)} at ${ZoeDate.prettyTime(_time!)}';
    return ZoeHint(tone: HintTone.ok, text: 'Got it! Task for ', bold: '$when · ${_categories.label(_category)}.');
  }

  // ---------- save / delete ----------

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() => _saving = true);

    final notes = _notes.text.trim();
    try {
      final original = _original;
      int? newId;
      if (original == null) {
        newId = await _repo.add(Task(
          title: _cleanTitle,
          description: notes.isEmpty ? null : notes,
          date: _date == null ? null : ZoeDate.key(_date!),
          time: _time == null ? null : ZoeDate.timeKey(_time!),
          category: _category,
          priority: _priority,
          createdAt: DateTime.now().toIso8601String(),
        ));
      } else {
        await _repo.update(original.copyWith(
          title: _cleanTitle,
          description: notes.isEmpty ? null : notes,
          clearDescription: notes.isEmpty,
          date: _date == null ? null : ZoeDate.key(_date!),
          clearDate: _date == null,
          time: _time == null ? null : ZoeDate.timeKey(_time!),
          clearTime: _time == null,
          category: _category,
          priority: _priority,
        ));
      }
      if (!mounted) return;
      // Zoe chat → id ng bagong task. Tasks screen → true (reload).
      context.pop(_fromChat ? newId : true);
    } on TaskLockedException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ZoeSnack.show(context, e.toString(), error: true);
    } catch (e) {
      debugPrint('Saving task failed: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      ZoeSnack.show(context, "Couldn't save the task. Please try again.", error: true);
    }
  }

  Future<void> _delete() async {
    final original = _original;
    if (original?.id == null) return;
    final ok = await confirmDeleteTask(context, original!.title);
    if (!ok || !mounted) return;
    try {
      await _repo.delete(original.id!);
      if (!mounted) return;
      context.pop(true);
    } on TaskLockedException catch (e) {
      if (!mounted) return;
      ZoeSnack.show(context, e.toString(), error: true);
    } catch (e) {
      debugPrint('Deleting task failed: $e');
      if (!mounted) return;
      ZoeSnack.show(context, "Couldn't delete the task.", error: true);
    }
  }

  // ---------- categories ----------

  /// Tap ulit sa naka-select → walang category.
  void _selectCategory(String key) {
    setState(() => _category = _category == key ? Task.noCategory : key);
  }

  Future<void> _addCategory() async {
    final saved = await showCategorySheet(context);
    if (saved == null || !mounted) return;
    await _loadCategories();
    if (!mounted) return;
    setState(() => _category = saved.key);
  }

  Future<void> _categoryMenu(TaskCategory c) async {
    final action = await showCategoryActions(context, c);
    if (action == null || !mounted) return;
    switch (action) {
      case CategoryAction.edit:
        final saved = await showCategorySheet(context, existing: c);
        if (saved != null) await _loadCategories();
      case CategoryAction.delete:
        await _deleteCategory(c);
    }
  }

  Future<void> _deleteCategory(TaskCategory c) async {
    try {
      final count = await _categoryRepo.taskCount(c.key);
      if (!mounted) return;
      final ok = await confirmDeleteCategory(context, c.label, count);
      if (!ok) return;
      await _categoryRepo.delete(c.key);
      await _loadCategories();
      if (!mounted) return;
      if (_category == c.key) setState(() => _category = Task.noCategory);
    } catch (e) {
      debugPrint('Deleting category failed: $e');
      if (!mounted) return;
      ZoeSnack.show(context, "Couldn't delete the category.", error: true);
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: (ZoeTheme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: HomeColors.cream,
          body: SafeArea(
            child: Column(
              children: [
                ZoeAppBar(
                  title: _locked ? 'Task' : (_isEdit || _fromChat ? 'Edit Task' : 'New Task'),
                  onBack: () => context.pop(_fromChat ? null : false),
                  actions: [
                    if (_isEdit && _original != null && !_locked)
                      ZoeIconButton(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete task',
                        color: HomeColors.coral,
                        onTap: _delete,
                      ),
                  ],
                ),
                Expanded(
                  child: _loading
                      ? Center(child: CircularProgressIndicator(color: HomeColors.lavender))
                      : _form(),
                ),
                if (!_locked)
                  FormFooter(
                    child: ZoeButton(
                      label: _isEdit ? 'Save changes' : (_fromChat ? 'Save task' : 'Create task'),
                      loading: _saving,
                      onTap: _canSave ? _save : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  Widget _form() {
    final editable = !_locked;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 6, ZoeSpace.screen, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _hint(),
          const ZoeFieldLabel('Title', top: 16),
          ZoeField(
            controller: _title,
            hint: 'e.g. Review Chapter 3',
            maxLength: _maxTitle,
            enabled: editable,
            textInputAction: TextInputAction.done,
          ),
          const ZoeFieldLabel('Notes (optional)', top: 16),
          ZoeField(
            controller: _notes,
            hint: 'Details, links, anything to remember…',
            maxLength: _maxNotes,
            minLines: 2,
            maxLines: 6,
            enabled: editable,
          ),
          const ZoeFieldLabel('When', top: 16),
          WhenPicker(
            date: _date,
            time: _time,
            onDate: _setDate,
            onTime: _setTime,
            timePlaceholder: 'Any time',
            // Ang lampas nang task ay puwedeng manatili sa dating petsa.
            firstDate: _original?.day,
            allowNoDate: true,
            enabled: editable,
          ),
          const ZoeFieldLabel('Category', top: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final c in _categories.list)
                if (editable || c.key == _category)
                  ZoeChip(
                    label: c.label,
                    dot: c.colorValue,
                    compact: true,
                    dense: true,
                    selected: c.key == _category,
                    onTap: editable ? () => _selectCategory(c.key) : null,
                    onLongPress: editable ? () => _categoryMenu(c) : null,
                  ),
              if (editable)
                ZoeChip(label: '', hint: 'Add a category', icon: Icons.add_rounded, dense: true, onTap: _addCategory)
              else if (_category == Task.noCategory)
                Text(TaskCategories.noneLabel, style: ZoeText.bodySoft),
            ],
          ),
          if (editable && _categories.list.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('Press and hold a category to edit or delete it.', style: ZoeText.caption),
            ),
          const ZoeFieldLabel('Priority', top: 16),
          ZoeSegmented<TaskPriority>(
            values: TaskPriority.values,
            selected: _priority,
            label: (p) => switch (p) {
              TaskPriority.low => 'Low',
              TaskPriority.medium => 'Medium',
              TaskPriority.high => 'High',
            },
            onChanged: editable ? (p) => setState(() => _priority = p) : null,
          ),
        ],
      ),
    );
  }
}