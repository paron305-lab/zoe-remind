import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// 1234567 → "1,234,567".
String formatCount(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// "1 task" / "2 tasks" / "1,204 tasks".
String countOf(int n, String one, [String? many]) => '${formatCount(n)} ${n == 1 ? one : many ?? '${one}s'}';

/// Bilog na may bilang ng tasks + tapos at hindi pa.
class TaskDonutCard extends StatelessWidget {
  final int done;
  final int open;

  const TaskDonutCard({super.key, required this.done, required this.open});

  @override
  Widget build(BuildContext context) {
    final total = done + open;
    final ratio = total == 0 ? 0.0 : done / total;
    return ZoeCard(
      child: MergeSemantics(
        child: Row(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => SizedBox.square(
                dimension: 72,
                child: CustomPaint(
                  painter: _DonutPainter(value: value, track: HomeColors.lavenderLight, color: HomeColors.mint),
                  child: child,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(formatCount(total), style: ZoeText.stat.copyWith(height: 1.1)),
                      Text(total == 1 ? 'Task' : 'Tasks', style: ZoeText.nav.copyWith(color: HomeColors.inkSoft)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _legend(HomeColors.mint, '${formatCount(done)} completed'),
                  const SizedBox(height: 6),
                  _legend(HomeColors.amber, '${formatCount(open)} pending'),
                ],
              ),
            ),
            if (total > 0) Text('${(ratio * 100).round()}%', style: ZoeText.h2),
          ],
        ),
      ),
    );
  }

  Widget _legend(Color color, String text) => Row(
        children: [
          ZoeDot(color),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: ZoeText.button.copyWith(color: HomeColors.ink))),
        ],
      );
}

class _DonutPainter extends CustomPainter {
  final double value;
  final Color track;
  final Color color;
  _DonutPainter({required this.value, required this.track, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint);
    if (value <= 0) return;
    paint
      ..color = color
      ..strokeCap = value >= 1 ? StrokeCap.butt : StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value.clamp(0.0, 1.0), false, paint);
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.value != value || old.track != track || old.color != color;
}

class HistoryBar {
  /// Nakikita sa ilalim ("D", "W1", "2026").
  final String label;

  /// Buong tawag para sa TalkBack ("December").
  final String name;
  final int value;

  /// Ngayong buwan / linggo / taon.
  final bool now;
  const HistoryBar(this.label, this.value, {String? name, this.now = false}) : name = name ?? label;
}

/// Mga patayong bar: 12 buwan o 4–5 linggo sa isang tingin.
class HistoryBarChart extends StatelessWidget {
  final List<HistoryBar> bars;
  final double height;
  final double barWidth;

  const HistoryBarChart({super.key, required this.bars, this.height = 84, this.barWidth = 14});

  @override
  Widget build(BuildContext context) {
    final top = bars.fold<int>(0, (m, b) => math.max(m, b.value));
    final baseline = BorderSide(color: HomeColors.divider);
    return ZoeCard(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final b in bars)
              Expanded(
                child: Semantics(
                  label: '${b.name}: ${b.value}',
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Walang numero ang 0 — mas malinis tingnan.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(b.value == 0 ? '' : formatCount(b.value), style: ZoeText.captionStrong),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: double.infinity,
                        alignment: Alignment.bottomCenter,
                        decoration: BoxDecoration(border: Border(bottom: baseline)),
                        child: Container(
                          width: barWidth,
                          height: top == 0 ? 4 : math.max(4, height * b.value / top * t),
                          decoration: BoxDecoration(
                            color: b.value == 0
                                ? HomeColors.lavenderLight
                                : b.now
                                    ? HomeColors.lavender
                                    : HomeColors.lavender.withValues(alpha: 0.45),
                            borderRadius: ZoeRadius.bar,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b.label,
                        style: b.now
                            ? ZoeText.captionStrong.copyWith(color: HomeColors.lavender)
                            : ZoeText.caption,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bawat taon: pahigang bar (All time).
class YearRows extends StatelessWidget {
  final List<HistoryBar> bars;
  const YearRows({super.key, required this.bars});

  @override
  Widget build(BuildContext context) {
    final top = bars.fold<int>(0, (m, b) => math.max(m, b.value));
    return ZoeCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (final b in bars)
            Semantics(
              label: '${b.name}: ${b.value}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Text(b.label, style: ZoeText.button.copyWith(color: b.now ? HomeColors.lavender : HomeColors.ink)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: ZoeRadius.pill,
                        child: Container(
                          height: 12,
                          color: HomeColors.lavenderLight,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: top == 0 ? 0 : b.value / top,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(gradient: HomeColors.fabGradient, borderRadius: ZoeRadius.pill),
                              child: SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(formatCount(b.value), style: ZoeText.button.copyWith(color: HomeColors.ink)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}