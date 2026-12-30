import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/models/alarm_sound.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';

/// Palitan ang pangalan. Ibinabalik ang bagong pangalan, o null kung cancel.
Future<String?> showEditNameDialog(BuildContext context, String current) => showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(current: current),
    );

class _EditNameDialog extends StatefulWidget {
  final String current;
  const _EditNameDialog({required this.current});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _name = TextEditingController(text: widget.current);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => ZoeDialog(
        title: 'What should Zoe call you?',
        actions: [
          ZoeButton(label: 'Cancel', kind: ZoeButtonKind.text, onTap: () => Navigator.pop(context)),
          ZoeButton(label: 'Save', onTap: _save),
        ],
        child: ZoeField(
          controller: _name,
          hint: 'Your name',
          autofocus: true,
          maxLength: SettingsRepository.maxName,
          capitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          errorText: _error,
        ),
      );
}

/// Listahan ng pagpipilian (may check ang gamit ngayon).
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  String? message,
  required List<T> values,
  required T selected,
  required String Function(T) label,
}) =>
    showZoeSheet<T>(
      context,
      title: title,
      message: message,
      builder: (ctx) => ZoeCardList(
        children: [
          for (final v in values)
            ZoeRow(
              title: label(v),
              minHeight: 50,
              trailing: v == selected
                  ? Icon(Icons.check_rounded, size: 20, color: HomeColors.lavender, semanticLabel: 'Selected')
                  : null,
              onTap: () => Navigator.pop(ctx, v),
            ),
        ],
      ),
    );

Future<int?> showSnoozePicker(BuildContext context, int current) => showChoiceSheet<int>(
      context,
      title: 'Default snooze',
      message: 'This is highlighted when a reminder rings.',
      values: ReminderAlarmService.snoozeOptions,
      selected: current,
      label: (m) => '$m minutes',
    );

Future<AlarmSound?> showSoundPicker(BuildContext context, AlarmSound current) => showChoiceSheet<AlarmSound>(
      context,
      title: 'Alarm sound',
      message: 'Used for every reminder, including the ones already scheduled.',
      values: AlarmSound.values,
      selected: current,
      label: (s) => s.label,
    );