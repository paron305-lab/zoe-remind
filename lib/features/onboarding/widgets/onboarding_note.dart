import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// 🔒 "Your data stays on this phone." — isang linya, sa gitna.
class OnboardingNote extends StatelessWidget {
  const OnboardingNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: HomeColors.lavender),
          const SizedBox(width: 8),
          Flexible(child: Text(text, style: ZoeText.caption)),
        ],
      );
}

/// Title at paliwanag ng bawat hakbang.
class OnboardingTitle extends StatelessWidget {
  const OnboardingTitle(this.title, this.body, {super.key, this.big = false});

  final String title;
  final String body;
  final bool big;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Semantics(
            header: true,
            child: Text(title, textAlign: TextAlign.center, style: big ? ZoeText.display : ZoeText.h1),
          ),
          const SizedBox(height: 4),
          Text(body, textAlign: TextAlign.center, style: ZoeText.bodySoft),
        ],
      );
}