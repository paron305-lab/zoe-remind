import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/database/models/task.dart';

/// Estado ng isang task ngayon. Deterministic code ang nagdedesisyon — hindi si Qwen.
enum TaskStatus {
  /// Hindi pa tapos, hindi pa lumalampas ang oras → checkbox.
  pending,

  /// Na-done ngayong araw → naka-check, pwede pang i-uncheck / i-edit / i-delete.
  doneToday,

  /// Done at lumipas na ang araw na na-done → HISTORY 🔒.
  history,

  /// Lumampas ang oras, hindi pa tapos → "Missed". Pwede pang i-check nang late.
  missed;

  static TaskStatus of(Task t, DateTime now) {
    if (t.isLockedAt(now)) return TaskStatus.history;
    if (t.isDone) return TaskStatus.doneToday;
    if (t.isMissedAt(now)) return TaskStatus.missed;
    return TaskStatus.pending;
  }
}

extension TaskStatusX on TaskStatus {
  bool get isLocked => this == TaskStatus.history;

  bool get isDone => this == TaskStatus.doneToday || this == TaskStatus.history;

  /// May tag sa kanan ng row.
  bool get hasLabel => this == TaskStatus.history || this == TaskStatus.missed;

  String get label => switch (this) {
        TaskStatus.history => 'Done',
        TaskStatus.missed => 'Missed',
        _ => '',
      };

  ZoeTone get tone => this == TaskStatus.history ? ZoeTone.mint : ZoeTone.coral;
}