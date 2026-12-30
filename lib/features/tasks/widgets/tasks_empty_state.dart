import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_empty_state.dart';
import 'package:zoe_remind/features/tasks/controllers/task_list_logic.dart';

/// Mabait na mensahe kapag walang laman ang listahan.
class TasksEmptyState extends StatelessWidget {
  final TaskFilter filter;
  final bool searching;

  const TasksEmptyState({super.key, required this.filter, this.searching = false});

  (String, String) get _copy {
    if (searching) return ('No results', 'Try a different word or clear the search.');
    return switch (filter) {
      TaskFilter.all => ('No tasks yet', 'Tap + to create your first task.'),
      TaskFilter.today => ('Nothing due today', 'Enjoy your free time, or tap + to plan something.'),
      TaskFilter.upcoming => ('Nothing coming up', 'Tasks you plan for later will show here.'),
      TaskFilter.done => ('Nothing finished yet', 'Check off a task and it will show up here.'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = _copy;
    return ZoeEmptyState(title: title, body: body);
  }
}