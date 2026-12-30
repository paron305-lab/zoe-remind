import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Puting card na may isang malambot na anino.
class ZoeCard extends StatelessWidget {
  const ZoeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ZoeSpace.card),
    this.hero = false,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Mas nakaangat (Home hero).
  final bool hero;

  /// Lavender na gilid (hal. ang brain na ginagamit).
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: double.infinity,
      padding: padding,
      decoration: hero
          ? ZoeBox.hero
          : ZoeBox.card(border: selected ? Border.all(color: HomeColors.lavender, width: 1.5) : null),
      child: child,
    );
    if (onTap == null && onLongPress == null) return face;
    return ZoePress(onTap: onTap, onLongPress: onLongPress, child: face);
  }
}

/// Isang card, maraming row, manipis na guhit sa pagitan. (Hindi bawat item
/// ay card.)
class ZoeCardList extends StatelessWidget {
  const ZoeCardList({super.key, required this.children, this.hero = false});

  final List<Widget> children;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final radius = hero ? ZoeRadius.hero : ZoeRadius.card;
    return Container(
      width: double.infinity,
      decoration: hero ? ZoeBox.hero : ZoeBox.card(),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1) Divider(height: 1, thickness: 1, color: HomeColors.divider),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Today", "Zoe's brain" — maliit na label sa itaas ng grupo.
class ZoeSection extends StatelessWidget {
  const ZoeSection(this.text, {super.key, this.top = ZoeSpace.section, this.bottom = 8});

  final String text;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: bottom),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Semantics(header: true, child: Text(text, style: ZoeText.section)),
        ),
      );
}
