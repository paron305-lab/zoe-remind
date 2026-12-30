import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_switch.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/home/models/home_item.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/models/reminder_status.dart';

/// Isang card ng reminders (Today / Coming up).
///   oras o petsa · pangalan + ulit · checkbox o tag
/// Swipe pakaliwa → delete (may tanong muna).
class ReminderBoard extends StatefulWidget {
  final List<HomeItem> items;

  /// null = walang checkbox ("Coming up").
  final ValueChanged<HomeItem>? onToggle;
  final ValueChanged<HomeItem>? onTap;

  /// Swipe pakaliwa. Hindi gumagana sa naka-lock (history).
  final Future<bool> Function(HomeItem)? confirmDelete;
  final ValueChanged<HomeItem>? onDelete;

  /// Pinindot ang "Missed" / "Dismissed" → i-mark as done nang late.
  final ValueChanged<HomeItem>? onStatusTap;

  /// Nakaangat (Today, na nakapatong sa header).
  final bool hero;

  /// Ilang row bago ang "Show all".
  final int maxRows;

  const ReminderBoard({
    super.key,
    required this.items,
    this.onToggle,
    this.onTap,
    this.confirmDelete,
    this.onDelete,
    this.onStatusTap,
    this.hero = false,
    this.maxRows = 6,
  });

  @override
  State<ReminderBoard> createState() => _ReminderBoardState();
}

class _ReminderBoardState extends State<ReminderBoard> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) {
      return ZoeCard(
        hero: widget.hero,
        padding: const EdgeInsets.all(ZoeSpace.hero),
        child: Row(
          children: [
            const ZoeIconBox(Icons.event_available_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nothing scheduled yet', style: ZoeText.title),
                  Text('Tap + to add one, or tell Zoe.', style: ZoeText.caption),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final more = items.length > widget.maxRows;
    final shown = more && !_all ? items.take(widget.maxRows) : items;
    return ZoeCardList(
      hero: widget.hero,
      children: [
        for (final item in shown) _row(item),
        if (more)
          Center(
            child: ZoeLink(
              _all ? 'Show less' : 'Show all ${items.length}',
              onTap: () => setState(() => _all = !_all),
            ),
          ),
      ],
    );
  }

  Widget _row(HomeItem item) {
    final row = ColoredBox(
      color: HomeColors.card,
      child: ZoeRow(
        leading: SizedBox(
          width: 62,
          // Isang linya lagi, kahit malaki ang letra ng phone.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              item.dateLabel ?? item.timeLabel,
              style: ZoeText.captionStrong.copyWith(color: HomeColors.inkSoft),
            ),
          ),
        ),
        title: item.title,
        caption: item.dateLabel == null
            ? item.repeatLabel
            : (item.repeats ? '${item.timeLabel} · ${item.repeatLabel}' : item.timeLabel),
        done: item.done,
        onTap: widget.onTap == null ? null : () => widget.onTap!(item),
        padding: const EdgeInsets.fromLTRB(ZoeSpace.card, 7, 6, 7),
        trailing: _right(item),
      ),
    );

    final confirm = widget.confirmDelete;
    final onDelete = widget.onDelete;
    if (confirm == null || onDelete == null || item.locked) return row;
    return Dismissible(
      // Ang isang reminder ay puwedeng lumabas sa ilang araw → kasama ang araw.
      key: ValueKey('board-${item.id}-${item.dateLabel ?? 'today'}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirm(item),
      onDismissed: (_) => onDelete(item),
      background: Container(
        color: HomeColors.coralLight,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: HomeColors.coral, size: 22),
      ),
      child: row,
    );
  }

  /// Hindi pa oras → checkbox. Lumipas na → tag; ang "Missed" at "Dismissed" ay
  /// pinipindot para i-mark as done.
  Widget? _right(HomeItem item) {
    final status = item.status;
    if (status.showsCheckbox) {
      final toggle = widget.onToggle;
      if (toggle == null) return null;
      return ZoeCheck(
        value: item.done,
        label: 'Mark ${item.title} as done',
        onChanged: (_) => toggle(item),
      );
    }
    final tag = Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ZoeTag(status.label, tone: status.tone, icon: status.icon),
    );
    final tap = widget.onStatusTap;
    if (!status.canMarkLate || tap == null) return tag;
    return ZoePress(
      label: '${status.label}. Tap to mark as done',
      onTap: () => tap(item),
      child: SizedBox(height: ZoeSize.tap, child: Center(widthFactor: 1, child: ExcludeSemantics(child: tag))),
    );
  }
}