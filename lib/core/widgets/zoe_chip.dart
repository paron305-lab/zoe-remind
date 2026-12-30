import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Filter / quick pick / suggestion. 32 ang itsura, 48 ang napipindot.
class ZoeChip extends StatelessWidget {
  const ZoeChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.dot,
    this.icon,
    this.outlined = false,
    this.onLongPress,
    this.compact = false,
    this.dense = false,
    this.hint,
  });

  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  /// Bilog ng kulay (kategorya).
  final Color? dot;
  final IconData? icon;

  /// Puti na may gilid (suggestion sa chat).
  final bool outlined;

  /// Mas makitid ang gilid para magkasya sa isang linya.
  final bool compact;

  /// Mas dikit ang mga hanay kapag nasa Wrap (42 ang napipindot).
  final bool dense;

  /// Para sa TalkBack kapag icon lang ang laman.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF6E5BD6) : (outlined ? HomeColors.card : HomeColors.lavenderLight);
    final fg = selected ? Colors.white : (outlined ? HomeColors.lavender : HomeColors.inkSoft);
    return ZoePress(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      label: hint,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: dense ? 5 : (ZoeSize.tap - ZoeSize.chip) / 2),
        child: AnimatedContainer(
          duration: ZoeMotion.select,
          constraints: BoxConstraints(minHeight: ZoeSize.chip, minWidth: label.isEmpty ? ZoeSize.button : 0),
          padding: EdgeInsets.symmetric(horizontal: label.isEmpty ? 8 : (compact ? 10 : 14), vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: ZoeRadius.pill,
            border: outlined && !selected ? Border.all(color: HomeColors.lavender.withValues(alpha: 0.28)) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (dot != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                    border: selected ? Border.all(color: Colors.white, width: 1) : null,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                if (label.isNotEmpty) const SizedBox(width: 6),
              ],
              if (label.isNotEmpty)
                Text(label,
                    style: ZoeText.chip.copyWith(color: fg, fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Isang linya ng chips. Kasya ang apat sa 360 dp; kapag malaki ang letra ng
/// phone, puwedeng i-swipe.
class ZoeChipRow extends StatelessWidget {
  const ZoeChipRow({super.key, required this.children, this.padding = ZoeSpace.screenSides, this.gap = 8});

  final List<Widget> children;
  final EdgeInsets padding;
  final double gap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              children[i],
            ],
          ],
        ),
      );
}