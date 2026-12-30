import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/features/tasks/controllers/task_list_logic.dart';

/// All / Today / Upcoming / Done — kasya ang apat sa isang linya.
class TaskFilterChips extends StatelessWidget {
  final TaskFilter selected;
  final ValueChanged<TaskFilter> onChanged;

  const TaskFilterChips({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => ZoeChipRow(
        children: [
          for (final f in TaskFilter.values)
            ZoeChip(label: f.label, selected: f == selected, onTap: () => onChanged(f)),
        ],
      );
}