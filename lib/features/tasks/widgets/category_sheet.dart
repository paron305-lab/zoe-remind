import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/database/models/task_category.dart';
import 'package:zoe_remind/database/repositories/task_category_repository.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/tasks/widgets/task_styles.dart';

/// Bagong category (existing == null) o i-edit. Ibinabalik ang na-save, o null.
Future<TaskCategory?> showCategorySheet(BuildContext context, {TaskCategory? existing}) =>
    showZoeSheet<TaskCategory>(
      context,
      title: existing == null ? 'New category' : 'Edit category',
      builder: (_) => _CategorySheet(existing: existing),
    );

enum CategoryAction { edit, delete }

/// Long-press sa category: Edit / Delete.
Future<CategoryAction?> showCategoryActions(BuildContext context, TaskCategory category) =>
    showZoeSheet<CategoryAction>(
      context,
      title: category.label,
      builder: (ctx) => ZoeCardList(
        children: [
          ZoeRow(
            leading: const ZoeIconBox(Icons.edit_rounded),
            title: 'Edit',
            caption: 'Change the name or color',
            onTap: () => Navigator.pop(ctx, CategoryAction.edit),
          ),
          ZoeRow(
            leading: ZoeIconBox(Icons.delete_outline_rounded, color: HomeColors.coral, fill: HomeColors.coralLight),
            title: 'Delete',
            caption: 'Its tasks are kept',
            onTap: () => Navigator.pop(ctx, CategoryAction.delete),
          ),
        ],
      ),
    );

/// [taskCount] = ilang task ang gumagamit ng category na ito.
Future<bool> confirmDeleteCategory(BuildContext context, String label, int taskCount) => showZoeConfirm(
      context,
      title: 'Delete "$label"?',
      message: switch (taskCount) {
        0 => 'No tasks are using it.',
        1 => '1 task will move to "No category".',
        _ => '$taskCount tasks will move to "No category".',
      },
      confirm: 'Delete',
      danger: true,
    );

class _CategorySheet extends StatefulWidget {
  final TaskCategory? existing;
  const _CategorySheet({this.existing});

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  final _repo = TaskCategoryRepository();
  late final _name = TextEditingController(text: widget.existing?.label ?? '');
  late int _color = widget.existing?.color ?? TaskColors.categoryPresets.first;
  String? _error;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() => _error = null));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final existing = widget.existing;
      final saved = existing == null
          ? await _repo.add(_name.text, _color)
          : await _repo.update(existing, _name.text, _color);
      if (!mounted) return;
      Navigator.pop(context, saved);
    } on CategoryNameException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _saving = false;
      });
    } catch (e) {
      debugPrint('Saving category failed: $e');
      if (!mounted) return;
      setState(() {
        _error = "Couldn't save. Please try again.";
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ZoeFieldLabel('Name', top: 0),
        ZoeField(
          controller: _name,
          autofocus: !_isEdit,
          maxLength: TaskCategory.maxLabel,
          capitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          hint: 'e.g. Gym, Family, Side project',
          errorText: _error,
        ),
        const ZoeFieldLabel('Color'),
        Wrap(
          children: [
            for (final c in TaskColors.categoryPresets)
              _Swatch(color: Color(c), selected: c == _color, onTap: () => setState(() => _color = c)),
          ],
        ),
        const ZoeFieldLabel('Preview', top: 10),
        ZoeChip(label: name.isEmpty ? 'Category' : name, dot: Color(_color), onTap: null),
        const SizedBox(height: 16),
        ZoeButton(
          label: _isEdit ? 'Save changes' : 'Add category',
          loading: _saving,
          onTap: name.isEmpty ? null : _save,
        ),
      ],
    );
  }
}

/// Bilog na kulay: 30 ang itsura, 48 ang napipindot.
class _Swatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _Swatch({required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => ZoePress(
        label: 'Color',
        selected: selected,
        onTap: onTap,
        child: SizedBox.square(
          dimension: ZoeSize.tap,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? HomeColors.ink : Colors.transparent, width: 2),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
              ),
            ),
          ),
        ),
      );
}