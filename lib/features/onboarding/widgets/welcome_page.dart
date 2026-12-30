import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/onboarding/widgets/onboarding_note.dart';

/// Hakbang 1 — "Hi, I'm Zoe!"
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => const Column(
        children: [
          ZoeTag('Your offline AI companion', tone: ZoeTone.lavender, icon: Icons.auto_awesome_rounded),
          SizedBox(height: 10),
          OnboardingTitle(
            "Hi, I'm Zoe!",
            "I'll help you remember tasks, notes and the little things, right on your phone. "
                'Talk to me in English or Tagalog.',
            big: true,
          ),
          SizedBox(height: 14),
          OnboardingNote('Your data stays on this phone.'),
        ],
      );
}