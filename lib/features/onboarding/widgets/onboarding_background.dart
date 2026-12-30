import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/colors.dart';

/// Gradient ng buong screen + dalawang malabong bilog (walang image file).
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: ZoeColors.onboardingGradient,
            stops: [0.0, 0.35, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(top: -90, left: -90, child: _circle(270, Colors.white.withValues(alpha: 0.14))),
            Positioned(
              top: 210,
              right: -80,
              child: _circle(200, const Color(0xFF8FE3CF).withValues(alpha: 0.35)),
            ),
            Positioned.fill(child: child),
          ],
        ),
      );

  static Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}