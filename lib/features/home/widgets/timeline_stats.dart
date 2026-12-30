import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// "At a glance": natitira ngayong araw · reminders · sunod-sunod na araw.
class TimelineStats extends StatelessWidget {
  /// Reminders ngayong araw na hindi pa tapos. (Dating "Tasks left" — mali,
  /// dahil reminders ang binibilang.)
  final int left;
  final int reminders;
  final int streak;
  final VoidCallback? onSeeHistory;

  const TimelineStats({
    super.key,
    required this.left,
    required this.reminders,
    required this.streak,
    this.onSeeHistory,
  });

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('At a glance', style: ZoeText.h2)),
              ZoeLink('See history', onTap: onSeeHistory),
            ],
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ZoeStat(value: left, label: 'Left today', tone: ZoeTone.mint, icon: Icons.task_alt_rounded),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ZoeStat(
                    value: reminders,
                    label: reminders == 1 ? 'Reminder' : 'Reminders',
                    tone: ZoeTone.coral,
                    icon: Icons.notifications_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ZoeStat(
                    value: streak,
                    label: 'Day streak',
                    tone: ZoeTone.sky,
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

/// Isang bilang: may kulay ang likod at icon, dark ang numero. Gamit din sa History.
class ZoeStat extends StatelessWidget {
  const ZoeStat({super.key, required this.value, required this.label, required this.tone, required this.icon, this.onTap});

  final int value;
  final String label;
  final ZoeTone tone;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: ZoeBox.tint(tone.soft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('$value', style: ZoeText.stat)),
              Icon(icon, size: 18, color: tone.strong),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: ZoeText.caption.copyWith(color: HomeColors.ink, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: onTap == null ? face : ZoePress(onTap: onTap, child: face),
    );
  }
}