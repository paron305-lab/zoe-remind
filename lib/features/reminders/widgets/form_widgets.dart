import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/home/widgets/zoe_avatar.dart';

/// Mga bahaging pareho sa New / Edit Task at New / Edit Reminder.

enum HintTone { ask, warn, ok }

/// Si Zoe sa itaas ng form: itinatanong lang ang KULANG.
class ZoeHint extends StatelessWidget {
  final HintTone tone;
  final String text;

  /// Ang mahalagang bahagi (naka-bold).
  final String bold;

  const ZoeHint({super.key, required this.tone, required this.text, required this.bold});

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: AnimatedContainer(
          duration: ZoeMotion.sheet,
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          decoration: ZoeBox.tint(switch (tone) {
            HintTone.ask => HomeColors.skyLight,
            HintTone.warn => HomeColors.coralLight,
            HintTone.ok => HomeColors.mintLight,
          }),
          child: Row(
            children: [
              const ExcludeSemantics(child: ZoeAvatar(size: 28, scale: 1.2)),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: text,
                    children: [TextSpan(text: bold, style: const TextStyle(fontWeight: FontWeight.w700))],
                  ),
                  style: ZoeText.body,
                ),
              ),
            ],
          ),
        ),
      );
}

/// Nakapirming button sa baba ng form.
class FormFooter extends StatelessWidget {
  final Widget child;
  const FormFooter({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 10, ZoeSpace.screen, 12),
        decoration: BoxDecoration(
          color: HomeColors.cream,
          border: Border(top: BorderSide(color: HomeColors.divider)),
        ),
        child: child,
      );
}

/// Petsa + oras + mabilis na pili ("Today", "Tomorrow", "Weekend").
class WhenPicker extends StatelessWidget {
  const WhenPicker({
    super.key,
    required this.date,
    required this.time,
    required this.onDate,
    required this.onTime,
    required this.timePlaceholder,
    this.firstDate,
    this.allowNoDate = false,
    this.enabled = true,
  });

  final DateTime? date;
  final TimeOfDay? time;
  final ValueChanged<DateTime?> onDate;

  /// null = inalis ang oras (Tasks lang).
  final ValueChanged<TimeOfDay?> onTime;

  /// "Set time" sa reminder, "Any time" sa task.
  final String timePlaceholder;

  /// Pinakamaagang petsa (hal. ang dating petsa ng luma nang item).
  final DateTime? firstDate;

  /// May "No date" na chip, at puwedeng alisin ang oras (Tasks).
  final bool allowNoDate;
  final bool enabled;

  static DateTime get today => ZoeDate.dayOnly(DateTime.now());

  static DateTime get weekend {
    final t = today;
    return t.weekday >= DateTime.saturday ? t : DateTime(t.year, t.month, t.day + DateTime.saturday - t.weekday);
  }

  static DateTime get tomorrow {
    final t = today;
    return DateTime(t.year, t.month, t.day + 1);
  }

  /// "Sat, Dec 26" · ibang taon → "Jan 4, 2027". Buo lagi.
  static String dateLabel(DateTime d) => d.year == today.year
      ? '${ZoeDate.weekday(d).substring(0, 3)}, ${ZoeDate.short(d)}'
      : ZoeDate.pretty(d);

  Future<void> _pickDate(BuildContext context) async {
    final first = firstDate != null && firstDate!.isBefore(today) ? firstDate! : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: date != null && !date!.isBefore(first) ? date! : today,
      firstDate: first,
      lastDate: today.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) onDate(picked);
  }

  Future<void> _pickTime(BuildContext context) async {
    final next = DateTime.now().add(const Duration(hours: 1));
    final picked = await showTimePicker(
      context: context,
      initialTime: time ?? TimeOfDay(hour: next.hour, minute: 0),
    );
    if (picked != null) onTime(picked);
  }

  @override
  Widget build(BuildContext context) {
    final d = date;
    final picks = <(String, DateTime?)>[
      ('Today', today),
      ('Tomorrow', tomorrow),
      ('Weekend', weekend),
      if (allowNoDate) ('No date', null),
    ];
    // Isa lang ang naka-highlight kahit Sabado ngayon ("Today" = "Weekend").
    final on = picks.indexWhere((p) => d == null ? p.$2 == null : (p.$2 != null && ZoeDate.sameDay(d, p.$2!)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ZoePickerField(
                  icon: Icons.event_outlined,
                  value: d == null ? null : dateLabel(d),
                  placeholder: 'No date',
                  onTap: enabled ? () => _pickDate(context) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ZoePickerField(
                  icon: Icons.schedule_rounded,
                  value: time == null ? null : ZoeDate.prettyTime(time!),
                  placeholder: timePlaceholder,
                  onTap: enabled ? () => _pickTime(context) : null,
                ),
              ),
            ],
          ),
        ),
        if (enabled) ...[
          const SizedBox(height: 2),
          ZoeChipRow(
            padding: EdgeInsets.zero,
            gap: 5,
            children: [
              for (var i = 0; i < picks.length; i++)
                ZoeChip(label: picks[i].$1, compact: true, selected: i == on, onTap: () => onDate(picks[i].$2)),
            ],
          ),
          if (allowNoDate && time != null) ZoeLink('Clear time', onTap: () => onTime(null)),
        ],
      ],
    );
  }
}