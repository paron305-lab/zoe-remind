import 'package:flutter/material.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/features/reminders/models/reminder_status.dart';

/// Isang reminder sa Home (Today / Coming up).
class HomeItem {
  final String id;
  final String title;
  final TimeOfDay time;
  final bool done;

  /// "Tomorrow", "Nov 8" — kapag hindi ngayon.
  final String? dateLabel;
  final ReminderRepeat repeat;

  /// Araw ng occurrence na ito (para sa late "Mark as done").
  final DateTime day;

  /// Upcoming / Done early / History 🔒 / Dismissed / Missed.
  final ReminderStatus status;

  const HomeItem({
    required this.id,
    required this.title,
    required this.time,
    required this.day,
    this.done = false,
    this.dateLabel,
    this.repeat = ReminderRepeat.none,
    this.status = ReminderStatus.upcoming,
  });

  /// Paulit-ulit → ang delete ay para sa lahat ng araw.
  bool get repeats => repeat != ReminderRepeat.none;

  /// History na → bawal uncheck / edit / delete.
  bool get locked => status.isLocked;

  HomeItem copyWith({bool? done, ReminderStatus? status}) => HomeItem(
        id: id,
        title: title,
        time: time,
        day: day,
        done: done ?? this.done,
        dateLabel: dateLabel,
        repeat: repeat,
        status: status ?? this.status,
      );

  /// "7:00 PM"
  String get timeLabel => ZoeDate.prettyTime(time);

  /// "Once", "Every day", "Every Friday", "Every month"
  String get repeatLabel => switch (repeat) {
        ReminderRepeat.none => 'Once',
        ReminderRepeat.daily => 'Every day',
        ReminderRepeat.weekly => 'Every ${ZoeDate.weekday(day)}',
        ReminderRepeat.monthly => 'Every month',
      };
}