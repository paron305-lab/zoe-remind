import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/database/models/note.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/memory/memory_rules.dart';

/// Mga [Edit] sheet ng card sa chat. Hindi pa nase-save dito — Accept pa rin
/// sa card.

/// H3b: 3 hakbang (≤ 40 letra bawat isa).
Future<StepsDraft?> showStepsDraftSheet(BuildContext context, StepsDraft draft) =>
    showZoeSheet<StepsDraft>(context, title: 'Edit steps', builder: (_) => _StepsDraftSheet(draft: draft));

/// Note (title + laman). [memory] = walang title, hanggang 300 letra.
Future<NoteDraft?> showNoteDraftSheet(BuildContext context, NoteDraft draft, {bool memory = false}) =>
    showZoeSheet<NoteDraft>(
      context,
      title: memory ? 'Edit memory' : 'Edit note',
      builder: (_) => _NoteDraftSheet(draft: draft, memory: memory),
    );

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

  @override
  Widget build(BuildContext context) {
    final canSave = _steps.every((c) => c.text.trim().isNotEmpty);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 3; i++) ...[
          ZoeFieldLabel('Step ${i + 1}', top: i == 0 ? 0 : 14),
          ZoeField(controller: _steps[i], maxLength: ActionBridge.maxStepChars, hint: 'One small step…'),
        ],
        const SizedBox(height: 20),
        ZoeButton(
          label: 'Done',
          onTap: canSave
              ? () => Navigator.pop(
                    context,
                    widget.draft.copyWith(steps: [for (final c in _steps) c.text.trim()], edited: true),
                  )
              : null,
        ),
      ],
    );
  }
}

class _NoteDraftSheet extends StatefulWidget {
  final NoteDraft draft;
  final bool memory;
  const _NoteDraftSheet({required this.draft, required this.memory});

  @override
  State<_NoteDraftSheet> createState() => _NoteDraftSheetState();
}

class _NoteDraftSheetState extends State<_NoteDraftSheet> {
  late final _title = TextEditingController(text: widget.draft.title);
  late final _content = TextEditingController(text: widget.draft.content);

  @override
  void initState() {
    super.initState();
    _content.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _content.text.trim().isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.memory) ...[
          const ZoeFieldLabel('Title (optional)', top: 0),
          ZoeField(controller: _title, maxLength: Note.maxTitle, hint: 'Untitled note'),
        ],
        ZoeFieldLabel(widget.memory ? 'What should Zoe remember?' : 'Note', top: widget.memory ? 0 : 14),
        ZoeField(
          controller: _content,
          maxLength: widget.memory ? MemoryRules.maxLength : Note.maxContent,
          minLines: 3,
          maxLines: 8,
          hint: 'Write something…',
        ),
        const SizedBox(height: 20),
        ZoeButton(
          label: 'Done',
          onTap: canSave
              ? () => Navigator.pop(
                    context,
                    NoteDraft(title: _title.text.trim(), content: _content.text.trim()),
                  )
              : null,
        ),
      ],
    );
  }
}