import 'package:flutter/material.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/database/models/reminder.dart';

/// Estado ng isang reminder sa isang araw.
/// Deterministic code ang nagdedesisyon — hindi si Qwen.
enum ReminderStatus {
  /// Hindi pa oras, hindi pa done → checkbox.
  upcoming,

  /// Na-check nang maaga, hindi pa oras → checkbox (pwede pang i-uncheck).
  doneEarly,

  /// Done at lumipas na ang oras → HISTORY 🔒 (bawal uncheck / edit / delete).
  history,

  /// Pinindot ang Dismiss sa ringing screen.
  dismissed,

  /// Lumipas na ang oras, walang ginawa (walang Done / Snooze / Dismiss).
  missed,
}

extension ReminderStatusX on ReminderStatus {
  /// History na → naka-lock.
  bool get isLocked => this == ReminderStatus.history;

  /// Checkbox ang nasa right side (hindi pa oras).
  bool get showsCheckbox =>
      this == ReminderStatus.upcoming || this == ReminderStatus.doneEarly;

  /// Naka-check / naka-strikethrough.
  bool get isDone =>
      this == ReminderStatus.doneEarly || this == ReminderStatus.history;

  /// Pwedeng pindutin para i-mark as done nang late.
  bool get canMarkLate =>
      this == ReminderStatus.dismissed || this == ReminderStatus.missed;

  /// Tag sa kanan ng row.
  String get label => switch (this) {
        ReminderStatus.history => 'Done',
        ReminderStatus.dismissed => 'Dismissed',
        ReminderStatus.missed => 'Missed',
        _ => '',
      };

  ZoeTone get tone => switch (this) {
        ReminderStatus.history => ZoeTone.mint,
        ReminderStatus.dismissed => ZoeTone.amber,
        ReminderStatus.missed => ZoeTone.coral,
        _ => ZoeTone.lavender,
      };

  IconData get icon => switch (this) {
        ReminderStatus.history => Icons.check_circle_rounded,
        ReminderStatus.dismissed => Icons.notifications_off_rounded,
        ReminderStatus.missed => Icons.schedule_rounded,
        _ => Icons.notifications_rounded,
      };
}

class ReminderStatusRules {
  ReminderStatusRules._();

  /// Oras ng reminder sa [day].
  static DateTime occurrenceTime(Reminder r, DateTime day) =>
      ZoeDate.combine(day, ZoeDate.parseTime(r.time));

  /// Estado ng [r] sa [day].
  /// [alarmPending] = may naka-schedule pang alarm (hal. naka-snooze o
  /// kasalukuyang nagri-ring) → hindi pa "Missed".
  static ReminderStatus statusOn(
    Reminder r,
    DateTime day, {
    DateTime? now,
    bool alarmPending = false,
  }) {
    final passed = !occurrenceTime(r, day).isAfter(now ?? DateTime.now());

    if (r.isDoneOn(day)) {
      return passed ? ReminderStatus.history : ReminderStatus.doneEarly;
    }
    if (r.isDismissedOn(day)) return ReminderStatus.dismissed;
    if (passed && !alarmPending) return ReminderStatus.missed;
    return ReminderStatus.upcoming;
  }

  /// Naka-lock ba ang BUONG reminder (para sa Edit / Delete)?
  /// - One-time: oo, kung history na.
  /// - Repeating: hindi — ang ngayong araw lang ang naka-lock; pwede pang
  ///   baguhin ang series (nasa completion_history na ang mga natapos).
  static bool isLockedForEdit(Reminder r, {DateTime? now}) {
    if (r.repeat != ReminderRepeat.none) return false;
    final day = ZoeDate.parseKey(r.date);
    return statusOn(r, day, now: now) == ReminderStatus.history;
  }
}