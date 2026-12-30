import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_switch.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/database/models/task.dart';
import 'package:zoe_remind/database/models/task_category.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/tasks/models/task_status.dart';

/// Isang row ng task sa loob ng card ng araw:
///   checkbox · pangalan + "● Study · 8:00 PM" · tag / flag
class TaskRow extends StatelessWidget {
  final Task task;
  final TaskStatus status;
  final TaskCategories categories;

  /// Ipakita ang petsa (mga seksiyong may halo-halong araw).
  final bool showDate;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const TaskRow({
    super.key,
    required this.task,
    required this.status,
    required this.categories,
    required this.onToggle,
    required this.onTap,
    this.showDate = false,
  });

  String get _meta {
    final day = task.day;
    final time = task.timeOfDay;
    return [
      categories.label(task.category),
      if (showDate && day != null) ZoeDate.relative(day),
      if (time != null) ZoeDate.prettyTime(time) else if (day != null && !showDate) 'Any time',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: HomeColors.card,
        child: ZoeRow(
          padding: const EdgeInsets.fromLTRB(2, 7, 14, 7),
          onTap: onTap,
          title: task.title,
          done: status.isDone,
          leading: Opacity(
            opacity: status.isLocked ? 0.55 : 1,
            child: Transform.translate(
              offset: const Offset(6, 0),
              child: ZoeCheck(
                value: status.isDone,
                label: status.isLocked
                    ? '${task.title}, done and saved in history'
                    : 'Mark ${task.title} as ${status.isDone ? 'not done' : 'done'}',
                onChanged: status.isLocked ? null : (_) => onToggle(),
              ),
            ),
          ),
          captionWidget: Row(
            children: [
              ZoeDot(categories.color(task.category)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(_meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: ZoeText.caption),
              ),
            ],
          ),
          trailing: status.hasLabel
              ? ZoeTag(
                  status.label,
                  tone: status.tone,
                  icon: status.isLocked ? Icons.check_circle_rounded : Icons.schedule_rounded,
                )
              : (task.priority == TaskPriority.high && !status.isDone
                  ? const Icon(Icons.flag_rounded, size: 18, color: HomeColors.coral, semanticLabel: 'High priority')
                  : null),
        ),
      );
}