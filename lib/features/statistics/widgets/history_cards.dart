import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/home/widgets/timeline_stats.dart';
import 'package:zoe_remind/features/home/widgets/zoe_avatar.dart';

/// Mga bilang na magkakatabi (2 o 3 bawat hanay), pantay ang taas.
class StatRow extends StatelessWidget {
  final List<ZoeStat> stats;
  const StatRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, s) in stats.indexed) ...[
              if (i > 0) const SizedBox(width: ZoeSpace.gap),
              Expanded(child: s),
            ],
          ],
        ),
      );
}

/// Sabi ni Zoe: "You completed 62 tasks this month."
class ZoeInsightCard extends StatelessWidget {
  final String title;
  final String body;

  const ZoeInsightCard({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: ZoeBox.tint(HomeColors.lavenderLight),
        child: Row(
          children: [
            const ExcludeSemantics(child: ZoeAvatar(size: 40, scale: 1.2)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ZoeText.title),
                  const SizedBox(height: 2),
                  Text(body, style: ZoeText.caption),
                ],
              ),
            ),
          ],
        ),
      );
}