import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Header na may gradient: ‹ title, tapos ang panahon ("December 2026 ·
/// 12 activities this month") na may ‹ ›.
class HistoryHeader extends StatelessWidget {
  final String periodLabel;
  final String periodSub;
  final VoidCallback onBack;

  /// null = hindi mapipindot (hal. walang mas bagong buwan).
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  /// false sa "All time".
  final bool showArrows;

  const HistoryHeader({
    super.key,
    required this.periodLabel,
    required this.periodSub,
    required this.onBack,
    this.onPrev,
    this.onNext,
    this.showArrows = true,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 4, 8, 14),
        decoration: const BoxDecoration(gradient: HomeColors.headerGradient, borderRadius: ZoeRadius.header),
        child: Column(
          children: [
            Row(
              children: [
                ZoeIconButton(icon: Icons.arrow_back_rounded, label: 'Back', color: Colors.white, onTap: onBack),
                const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Your Zoe History',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ZoeText.h1.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(periodLabel, style: ZoeText.h2.copyWith(color: Colors.white)),
                      Text(periodSub, style: ZoeText.label.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
                if (showArrows) ...[
                  _Arrow(Icons.chevron_left_rounded, 'Previous', onPrev),
                  _Arrow(Icons.chevron_right_rounded, 'Next', onNext),
                ],
              ],
            ),
          ],
        ),
      );
}

class _Arrow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _Arrow(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: ZoeIconButton(icon: icon, label: label, color: Colors.white, iconSize: 24, onTap: onTap),
      );
}