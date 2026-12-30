import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Nasaang hakbang na: mahaba ang kasalukuyan, tuldok ang iba.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Step ${index + 1} of $count',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: ZoeMotion.select,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == index ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == index ? HomeColors.lavender : HomeColors.checkboxBorder,
                  borderRadius: ZoeRadius.pill,
                ),
              ),
          ],
        ),
      );
}