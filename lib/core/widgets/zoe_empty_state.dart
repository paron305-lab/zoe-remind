import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/typography.dart';

/// "No tasks yet" — si Zoe, isang title, isang linya.
class ZoeEmptyState extends StatelessWidget {
  const ZoeEmptyState({super.key, required this.title, required this.body, this.action, this.top = 56});

  final String title;
  final String body;
  final Widget? action;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(40, top, 40, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Image.asset(
                'assets/images/logo/02_happy.png',
                height: 120,
                errorBuilder: (_, __, ___) => const SizedBox(height: 120),
              ),
            ),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: ZoeText.h2),
            const SizedBox(height: 4),
            Text(body, textAlign: TextAlign.center, style: ZoeText.bodySoft),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      );
}
