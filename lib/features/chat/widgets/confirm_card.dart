import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/hope/item_guess.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/database/models/note.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_bubbles.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// "Create this reminder?" — [Cancel] [Edit] [Accept]. Accept lang ang solid.
/// Pagkatapos: "Reminder saved" + View, o "Cancelled".
/// H3b: "Break into 3 steps?" — Accept → 3 task ngayong araw.
class ConfirmCard extends StatelessWidget {
  final ConfirmEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onAccept;
  final VoidCallback onView;

  const ConfirmCard({
    super.key,
    required this.entry,
    required this.onEdit,
    required this.onCancel,
    required this.onAccept,
    required this.onView,
  });

  String get _question => switch (entry.kind) {
        DraftKind.reminder => 'Create this reminder?',
        DraftKind.task => 'Add this task?',
        DraftKind.note => 'Save this note?',
        DraftKind.memory => 'Remember this?',
        DraftKind.steps => 'Break into 3 steps?',
      };

  String get _savedLabel => switch (entry.kind) {
        DraftKind.reminder => 'Reminder saved',
        DraftKind.task => 'Task added',
        DraftKind.note => 'Note saved',
        DraftKind.memory => 'Zoe will remember this',
        DraftKind.steps => '3 tasks added',
      };

  String get _title => switch (entry.kind) {
        DraftKind.reminder => entry.reminder!.title,
        DraftKind.task => entry.task!.title,
        DraftKind.note => Note.titleFrom(entry.note!.title, entry.note!.content),
        DraftKind.memory => Note.titleFrom('', entry.memory!.content),
        DraftKind.steps => ItemGuess.cap(entry.steps!.item),
      };

  /// null = walang bubuksan (memory: walang listahan sa app).
  String? get _viewLabel => switch (entry.kind) {
        DraftKind.reminder => 'View in Home',
        DraftKind.task || DraftKind.steps => 'View in Tasks',
        DraftKind.note => 'View note',
        DraftKind.memory => null,
      };

  @override
  Widget build(BuildContext context) {
    final status = entry.status;
    final cancelled = status == DraftStatus.cancelled;
    final view = _viewLabel;

    return ZoeMessage(
      child: Container(
        padding: const EdgeInsets.fromLTRB(ZoeSpace.card, ZoeSpace.card, ZoeSpace.card, 8),
        decoration: ZoeBox.card(border: Border.all(color: HomeColors.divider)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            switch (status) {
              DraftStatus.saved => ZoeTag(
                  entry.edited ? '$_savedLabel · edited' : _savedLabel,
                  tone: ZoeTone.mint,
                  icon: Icons.check_circle_rounded,
                ),
              DraftStatus.cancelled => const ZoeTag('Cancelled', tone: ZoeTone.plain, icon: Icons.block_rounded),
              _ => Text(_question, style: ChatText.cardHeader),
            },
            const SizedBox(height: 6),
            Opacity(
              opacity: cancelled ? 0.6 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title,
                    style: ChatText.cardTitle.copyWith(decoration: cancelled ? TextDecoration.lineThrough : null),
                  ),
                  const SizedBox(height: 4),
                  _details(),
                ],
              ),
            ),
            switch (status) {
              DraftStatus.pending || DraftStatus.saving => _actions(status == DraftStatus.saving),
              DraftStatus.saved when view != null => ZoeLink(view, onTap: onView),
              _ => const SizedBox(height: 6),
            },
          ],
        ),
      ),
    );
  }

  Widget _details() {
    switch (entry.kind) {
      case DraftKind.reminder:
        final d = entry.reminder!;
        return _metas([
          (Icons.event_outlined, d.date == null ? 'No date' : _day(d.date!)),
          (Icons.schedule_rounded, d.time == null ? 'No time' : ZoeDate.prettyTime(d.time!)),
          if (d.repeat != ReminderRepeat.none) (Icons.repeat_rounded, _repeat(d.repeat)),
        ]);
      case DraftKind.task:
        final d = entry.task!;
        return _metas([
          (Icons.event_outlined, d.date == null ? 'No date' : _day(d.date!)),
          (Icons.schedule_rounded, d.date == null || d.time == null ? 'Any time' : ZoeDate.prettyTime(d.time!)),
        ]);
      case DraftKind.note:
        // Maikling note: pareho na ang title at laman.
        final text = entry.note!.content.trim();
        return text == _title ? const SizedBox.shrink() : _Quote(text, maxLines: 4);
      case DraftKind.memory:
        final text = entry.memory!.content;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Buong memory (hindi pinuputol).
            if (text.length > 60) ...[_Quote(text), const SizedBox(height: 6)],
            _metas([(Icons.lock_outline_rounded, 'Stays on this phone')]),
          ],
        );
      case DraftKind.steps:
        final d = entry.steps!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < d.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 20, child: Text('${i + 1}.', style: ChatText.cardHeader)),
                    Expanded(child: Text(d.steps[i], style: ChatText.bubble)),
                  ],
                ),
              ),
            _metas([
              (Icons.event_outlined, 'Today · 3 tasks'),
              // H3c: mga hakbang ni Qwen (Plus) na pumasa sa Sandbox.
              if (d.fromZoe && !d.edited) (Icons.auto_awesome_rounded, 'Improved by Zoe'),
            ]),
          ],
        );
    }
  }

  /// "Tomorrow", "Wed, Jan 6"
  static String _day(DateTime d) {
    final r = ZoeDate.relative(d);
    return r == 'Today' || r == 'Tomorrow' ? r : '${ZoeDate.weekday(d).substring(0, 3)}, $r';
  }

  static String _repeat(ReminderRepeat r) => switch (r) {
        ReminderRepeat.none => '',
        ReminderRepeat.daily => 'Every day',
        ReminderRepeat.weekly => 'Weekly',
        ReminderRepeat.monthly => 'Monthly',
      };

  Widget _metas(List<(IconData, String)> items) => Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          for (final (icon, text) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: HomeColors.inkSoft),
                const SizedBox(width: 4),
                Text(text, style: ChatText.cardMeta),
              ],
            ),
        ],
      );

  Widget _actions(bool saving) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            ZoeButton.small(label: 'Cancel', kind: ZoeButtonKind.text, onTap: saving ? null : onCancel),
            const SizedBox(width: 4),
            Expanded(
              child: ZoeButton.small(
                label: 'Edit',
                kind: ZoeButtonKind.outline,
                expand: true,
                onTap: saving ? null : onEdit,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ZoeButton.small(label: 'Accept', expand: true, loading: saving, onTap: saving ? null : onAccept),
            ),
          ],
        ),
      );
}

/// Laman ng note / memory sa loob ng card.
class _Quote extends StatelessWidget {
  final String text;
  final int? maxLines;
  const _Quote(this.text, {this.maxLines});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: ZoeBox.tint(ChatColors.detailFill, radius: ZoeRadius.small),
        child: Text(
          text,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: ChatText.bubble,
        ),
      );
}