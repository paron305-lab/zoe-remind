import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Icon sa loob ng 36 na kahon.
class ZoeIconBox extends StatelessWidget {
  const ZoeIconBox(this.icon, {super.key, this.color, this.fill});

  final IconData icon;
  final Color? color;
  final Color? fill;

  @override
  Widget build(BuildContext context) => Container(
        width: ZoeSize.iconBox,
        height: ZoeSize.iconBox,
        decoration: BoxDecoration(
          color: fill ?? ZoeTheme.pick(const Color(0xFFF1EEFC), HomeColors.lavenderLight),
          borderRadius: ZoeRadius.icon,
        ),
        child: Icon(icon, size: 20, color: color ?? HomeColors.lavender),
      );
}

/// Isang row sa loob ng [ZoeCardList]: leading · title + caption · trailing.
class ZoeRow extends StatelessWidget {
  const ZoeRow({
    super.key,
    required this.title,
    this.caption,
    this.captionWidget,
    this.leading,
    this.trailing,
    this.done = false,
    this.onTap,
    this.onLongPress,
    this.minHeight = ZoeSize.row,
    this.padding = const EdgeInsets.symmetric(horizontal: ZoeSpace.card, vertical: 9),
    this.maxTitleLines = 2,
  });

  final String title;
  final String? caption;

  /// Kapag may icon / dot ang ikalawang linya.
  final Widget? captionWidget;
  final Widget? leading;
  final Widget? trailing;
  final bool done;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double minHeight;
  final EdgeInsets padding;
  final int maxTitleLines;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: maxTitleLines,
                          overflow: TextOverflow.ellipsis,
                          style: done ? ZoeText.done(ZoeText.title) : ZoeText.title,
                        ),
                        if (captionWidget != null) ...[const SizedBox(height: 2), captionWidget!],
                        if (caption != null && caption!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(caption!, style: ZoeText.caption),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                ],
              ),
            ),
          ),
        ),
      );
}
