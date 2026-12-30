import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Soft UI (Polish 3c) — isang malambot na anino lang ang nakaangat.
/// Bawal ang direktang `BoxShadow(...)` sa mga screen (test/core/ui_tokens_test.dart).
class ZoeShadow {
  ZoeShadow._();

  static const _ink = Color(0xFF2B2A3D);

  static BoxShadow _s(double y, double blur, double opacity) => BoxShadow(
        color: (ZoeTheme.isDark ? Colors.black : _ink)
            .withValues(alpha: ZoeTheme.isDark ? (opacity * 1.6 + 0.12) : opacity),
        offset: Offset(0, y),
        blurRadius: blur,
      );

  /// Karaniwang card, bubble.
  static List<BoxShadow> get soft => [_s(2, 8, 0.06)];

  /// Hero card, + button, Zoe button.
  static List<BoxShadow> get raised => [_s(4, 16, 0.10)];

  /// Bottom sheet, dialog.
  static List<BoxShadow> get sheet => [_s(-4, 24, 0.10)];
}

/// Mga handang lalagyan.
class ZoeBox {
  ZoeBox._();

  /// Sa dark mode ay hindi kita ang anino → manipis na gilid.
  static Border? get _edge => ZoeTheme.isDark ? Border.all(color: HomeColors.divider) : null;

  static BoxDecoration card({BorderRadius radius = ZoeRadius.card, Color? color, BoxBorder? border}) => BoxDecoration(
        color: color ?? HomeColors.card,
        borderRadius: radius,
        border: border ?? _edge,
        boxShadow: ZoeShadow.soft,
      );

  static BoxDecoration get hero => BoxDecoration(
        color: HomeColors.card,
        borderRadius: ZoeRadius.hero,
        border: _edge,
        boxShadow: ZoeShadow.raised,
      );

  /// Patag na may kulay (stat, banner) — walang anino.
  static BoxDecoration tint(Color color, {BorderRadius radius = ZoeRadius.card}) =>
      BoxDecoration(color: color, borderRadius: radius);
}

/// Nakalubog: tina-type-an (field, search, chat input) at ang napili sa segmented.
class ZoeInset extends StatelessWidget {
  const ZoeInset({
    super.key,
    required this.child,
    this.color,
    this.radius = ZoeRadius.small,
    this.depth = 1,
  });

  final Widget child;
  final Color? color;
  final BorderRadius radius;

  /// 1 = field, 1.6 = napiling segment.
  final double depth;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _InsetPainter(
          color: color ?? HomeColors.fieldFill,
          radius: radius,
          shade: (ZoeTheme.isDark ? Colors.black : const Color(0xFF2B2A3D))
              .withValues(alpha: (ZoeTheme.isDark ? 0.32 : 0.13) * depth),
        ),
        child: child,
      );
}

class _InsetPainter extends CustomPainter {
  const _InsetPainter({required this.color, required this.radius, required this.shade});

  final Color color;
  final BorderRadius radius;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect);
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRect(rect, Paint()..color = color);
    // Anino mula sa itaas, papasok: lahat ng nasa LABAS ng hugis, ibinaba ng 1.
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(12))
      ..addRRect(shape.shift(const Offset(0, 1)));
    canvas.drawPath(
      outside,
      Paint()
        ..color = shade
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InsetPainter old) => old.color != color || old.shade != shade || old.radius != radius;
}
