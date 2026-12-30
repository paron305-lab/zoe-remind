import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_segmented.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/models/reminder_status.dart';
import 'package:zoe_remind/features/reminders/widgets/delete_reminder_dialog.dart';
import 'package:zoe_remind/features/reminders/screens/reminder_setup_screen.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/features/reminders/services/reminder_permissions.dart';
import 'package:zoe_remind/features/reminders/widgets/form_widgets.dart';

/// What the form tells Home when it closes, so Home can show the right snackbar.
class ReminderFormResult {
  ReminderFormResult._();
  static const created = 'created';
  static const updated = 'updated';
  static const deleted = 'deleted';
}

/// New Reminder / Edit Reminder.
/// + button on Home → new.  Tapping a reminder on Home → edit.
/// History 🔒 (done + lumipas na ang oras) → read-only, walang edit / delete.
/// Pops a [ReminderFormResult] value when something changed, or null on back.
///
/// Galing sa Zoe chat ([draft] != null): naka-prefill ang form, at kapag
/// na-save, ang bagong reminder id (int) ang ibinabalik para ma-update
/// ng chat ang confirmation card.
class ReminderFormScreen extends StatefulWidget {
  /// null = create a new reminder
  final int? reminderId;

  /// true = binuksan mula sa naka-lock na item sa Home (?view=1).
  final bool readOnly;

  /// Hindi pa naka-save na reminder galing sa Zoe chat (Edit button).
  final ReminderDraft? draft;

  const ReminderFormScreen({
    super.key,
    this.reminderId,
    this.readOnly = false,
    this.draft,
  });

  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  static const _maxTitle = 100;

  final _title = TextEditingController();
  final _repo = ReminderRepository();

  Reminder? _original; // set when editing
  DateTime? _date;
  TimeOfDay? _time;
  ReminderRepeat _repeat = ReminderRepeat.none;

  bool _loading = false;
  bool _saving = false;

  /// History 🔒 → bawal baguhin. App code ang nagdedesisyon, hindi si Qwen.
  bool _locked = false;

  bool get _isEdit => widget.reminderId != null;

  /// Binuksan mula sa Zoe chat card.
  bool get _fromChat => widget.draft != null && !_isEdit;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    if (_isEdit) {
      _loading = true;
      _loadReminder();
    } else if (widget.draft != null) {
      // Galing sa Zoe chat → ilagay ang naintindihan ni Zoe.
      final d = widget.draft!;
      _title.text = d.title;
      _date = d.date ?? WhenPicker.tomorrow;
      _time = d.time;
      _repeat = d.repeat;
    } else {
      // same default as the design: Tomorrow selected, time still empty
      _date = WhenPicker.tomorrow;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _loadReminder() async {
    final r = await _repo.getById(widget.reminderId!);
    if (!mounted) return;
    if (r == null) {
      ZoeSnack.show(context, 'That reminder no longer exists.', error: true);
      context.pop(ReminderFormResult.deleted);
      return;
    }
    final day = ZoeDate.parseKey(r.date);
    setState(() {
      _locked = widget.readOnly || ReminderStatusRules.isLockedForEdit(r);
      _original = r;
      _title.text = r.title;
      _date = day;
      _time = ZoeDate.parseTime(r.time);
      _repeat = r.repeat;
      _loading = false;
    });
  }

  // ---------- repeat ----------

  /// Paliwanag sa ilalim ng Repeat, para malinaw kung kailan uulit.
  String? get _repeatNote => switch (_repeat) {
        ReminderRepeat.none => null,
        ReminderRepeat.daily => 'Every day',
        ReminderRepeat.weekly => _date == null ? 'Every week' : 'Every ${ZoeDate.weekday(_date!)}',
        ReminderRepeat.monthly => _date == null ? 'Every month' : 'Every month on day ${_date!.day}',
      };

  // ---------- validation (app code decides, never the AI) ----------

  bool get _hasWhen => _date != null && _time != null;

  String? get _dateKey => _date == null ? null : ZoeDate.key(_date!);
  String? get _timeKey => _time == null ? null : ZoeDate.timeKey(_time!);

  /// Date/time differ from what's saved (always true for a new reminder).
  bool get _whenChanged =>
      _original == null || _original!.date != _dateKey || _original!.time != _timeKey;

  /// A new time in the past isn't allowed. An old reminder can keep its old time
  /// (e.g. you only want to fix the title).
  bool get _isPast =>
      _hasWhen &&
      _whenChanged &&
      _repeat == ReminderRepeat.none &&
      !ZoeDate.combine(_date!, _time!).isAfter(DateTime.now());

  String get _cleanTitle => _title.text.trim();

  bool get _canSave =>
      !_locked && _hasWhen && !_isPast && _cleanTitle.isNotEmpty && !_saving && !_loading;

  /// Ang kulang lang ang itinatanong.
  ZoeHint _hint() {
    if (_locked) {
      return const ZoeHint(tone: HintTone.ok, text: 'This is done and saved in your history. ', bold: "It can't be changed.");
    }
    final day = _date;
    if (day == null) {
      return const ZoeHint(tone: HintTone.ask, text: '', bold: 'What day should I remind you?');
    }
    if (_time == null) {
      final r = ZoeDate.relative(day);
      final short = ZoeDate.short(day);
      return ZoeHint(
        tone: HintTone.ask,
        text: '${r == short ? short : '$r, $short'}. ',
        bold: 'What time should I remind you?',
      );
    }
    if (_isPast) {
      return const ZoeHint(tone: HintTone.warn, text: 'That time has already passed. ', bold: 'Pick a later time.');
    }
    if (_cleanTitle.isEmpty) {
      return const ZoeHint(tone: HintTone.ask, text: 'What should I remind you about? ', bold: 'Add a title first.');
    }
    final note = _repeatNote;
    final when = ZoeDate.relative(day);
    return ZoeHint(
      tone: HintTone.ok,
      text: _isEdit ? "Okay! I'll now remind you " : "Got it! I'll remind you ",
      bold: '${when == 'Today' || when == 'Tomorrow' ? when.toLowerCase() : 'on $when'} at '
          '${ZoeDate.prettyTime(_time!)}${note == null ? '' : ', then ${note.replaceFirst('Every', 'every')}'}.',
    );
  }

  // ---------- save / delete ----------

  Future<void> _save() async {
    if (!_canSave || _locked) return;
    setState(() => _saving = true);
    final now = DateTime.now().toIso8601String();

    try {
      final original = _original;
      int? newId;
      if (original == null) {
        newId = await _repo.add(Reminder(
          title: _cleanTitle,
          date: _dateKey!,
          time: _timeKey!,
          repeat: _repeat,
          createdAt: now,
          updatedAt: now,
        ));
        await ReminderAlarmService.instance.syncById(newId); // schedule alarm
      } else {
        // Moving it to a new date/time makes it "not done" again.
        final reset = _whenChanged;
        await _repo.update(original.copyWith(
          title: _cleanTitle,
          date: _dateKey,
          time: _timeKey,
          repeat: _repeat,
          updatedAt: now,
          status: reset ? 'pending' : null,
          clearLastDoneDate: reset,
          clearCompletedAt: reset,
        ));
        await ReminderAlarmService.instance.syncById(original.id!); // reschedule alarm
      }
      if (!mounted) return;
      // May kulang na permission? Ipakita muna ang Reminder Setup.
      if (await ReminderPermissions.instance.shouldPrompt() && mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ReminderSetupScreen()),
        );
      }
      if (!mounted) return;
      if (_fromChat) {
        context.pop(newId); // Zoe chat → id ng bagong reminder
      } else {
        context.pop(
            original == null ? ReminderFormResult.created : ReminderFormResult.updated);
      }
    } catch (e) {
      debugPrint('Saving reminder failed: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      ZoeSnack.show(context, "Couldn't save the reminder. Please try again.", error: true);
    }
  }

  Future<void> _delete() async {
    final original = _original;
    final id = original?.id;
    if (original == null || id == null || _locked) return; // history 🔒

    final ok = await confirmDeleteReminder(
      context,
      original.title,
      repeats: original.repeat != ReminderRepeat.none,
    );
    if (!ok || !mounted) return;

    try {
      await _repo.delete(id);
      await ReminderAlarmService.instance.cancel(id); // cancel alarm
      if (!mounted) return;
      context.pop(ReminderFormResult.deleted);
    } catch (e) {
      debugPrint('Deleting reminder failed: $e');
      if (!mounted) return;
      ZoeSnack.show(context, "Couldn't delete the reminder.", error: true);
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
                  title: _locked ? 'Reminder' : (_isEdit || _fromChat ? 'Edit Reminder' : 'New Reminder'),
                  onBack: () => context.pop(),
                  actions: [
                    if (_isEdit && _original != null && !_locked)
                      ZoeIconButton(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete reminder',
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
                FormFooter(
                  child: _locked
                      ? ZoeButton(label: 'Close', kind: ZoeButtonKind.outline, onTap: () => context.pop())
                      : ZoeButton(
                          label: _isEdit ? 'Save changes' : (_fromChat ? 'Save reminder' : 'Create reminder'),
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
    final note = _repeatNote;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 6, ZoeSpace.screen, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _hint(),
          const ZoeFieldLabel('Title'),
          ZoeField(
            controller: _title,
            hint: 'e.g. Review my thesis',
            maxLength: _maxTitle,
            enabled: !_locked,
            textInputAction: TextInputAction.done,
          ),
          const ZoeFieldLabel('When'),
          WhenPicker(
            date: _date,
            time: _time,
            onDate: (d) => setState(() => _date = d),
            onTime: (t) => setState(() => _time = t),
            timePlaceholder: 'Set time',
            // Ang lumang reminder ay puwedeng manatili sa dating petsa.
            firstDate: _original == null ? null : ZoeDate.parseKey(_original!.date),
            enabled: !_locked,
          ),
          const ZoeFieldLabel('Repeat', top: 10),
          ZoeSegmented<ReminderRepeat>(
            values: ReminderRepeat.values,
            selected: _repeat,
            label: (r) => switch (r) {
              ReminderRepeat.none => 'Once',
              ReminderRepeat.daily => 'Daily',
              ReminderRepeat.weekly => 'Weekly',
              ReminderRepeat.monthly => 'Monthly',
            },
            onChanged: _locked ? null : (r) => setState(() => _repeat = r),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 2),
              child: Text(note, style: ZoeText.caption),
            ),
        ],
      ),
    );
  }
}