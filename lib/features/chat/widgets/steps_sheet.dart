import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/widgets/new_reminder_widgets.dart';

/// H3b: Steps card [Edit] → bottom sheet na may 3 hakbang (≤ 40 letra bawat
/// isa). Hindi pa nase-save — Accept pa rin sa card.
Future<StepsDraft?> showStepsDraftSheet(BuildContext context, StepsDraft draft) {
  return showModalBottomSheet<StepsDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: HomeColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _StepsDraftSheet(draft: draft),
  );
}

class _StepsDraftSheet extends StatefulWidget {
  final StepsDraft draft;
  const _StepsDraftSheet({required this.draft});

  @override
  State<_StepsDraftSheet> createState() => _StepsDraftSheetState();
}

class _StepsDraftSheetState extends State<_StepsDraftSheet> {
  late final List<TextEditingController> _steps = [
    for (var i = 0; i < 3; i++)
      TextEditingController(text: i < widget.draft.steps.length ? widget.draft.steps[i] : ''),
  ];

  @override
  void initState() {
    super.initState();
    for (final c in _steps) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _steps) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _box(String hint) {
    OutlineInputBorder b(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: ReminderText.fieldHint,
      counterText: '',
      filled: true,
      fillColor: HomeColors.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: b(const Color(0xFFB7ACEB), 1.5),
      focusedBorder: b(HomeColors.lavender, 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final canSave = _steps.every((c) => c.text.trim().isNotEmpty);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit steps', style: ReminderText.screenTitle),
              for (var i = 0; i < 3; i++) ...[
                FieldLabel('Step ${i + 1}'),
                TextField(
                  controller: _steps[i],
                  maxLength: ActionBridge.maxStepChars,
                  textCapitalization: TextCapitalization.sentences,
                  style: ReminderText.field,
                  cursorColor: HomeColors.lavender,
                  decoration: _box('Isang maliit na hakbang…'),
                ),
              ],
              const SizedBox(height: 20),
              GradientButton(
                label: 'Done',
                onTap: canSave
                    ? () => Navigator.pop(
                          context,
                          widget.draft.copyWith(
                            steps: [for (final c in _steps) c.text.trim()],
                            edited: true,
                          ),
                        )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}