import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/onboarding/widgets/onboarding_note.dart';

/// Hakbang 2 — permissions ng reminder. Ang pagpili ng brain (Get my brain
/// ready / Maybe later) ay nasa mga button sa ibaba ng screen.
class PermissionsPage extends StatelessWidget {
  const PermissionsPage({
    super.key,
    required this.notificationsGranted,
    required this.exactAlarmGranted,
    required this.showExactAlarm,
    required this.onAllowNotifications,
    required this.onAllowExactAlarm,
  });

  final bool notificationsGranted;
  final bool exactAlarmGranted;
  final bool showExactAlarm;
  final VoidCallback onAllowNotifications;
  final VoidCallback onAllowExactAlarm;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const OnboardingTitle(
            'Almost ready!',
            "Let me remind you on time. Then download my AI brain once, and I'll work offline.",
          ),
          const SizedBox(height: 14),
          ZoeCardList(
            children: [
              _row(Icons.notifications_rounded, 'Notifications', 'So reminders show up.',
                  notificationsGranted, onAllowNotifications),
              if (showExactAlarm)
                _row(Icons.alarm_rounded, 'Exact alarms', 'So I ring on time.', exactAlarmGranted,
                    onAllowExactAlarm),
            ],
          ),
          const SizedBox(height: 12),
          const OnboardingNote('Your data stays on this phone.'),
        ],
      );

  Widget _row(IconData icon, String title, String why, bool granted, VoidCallback onAllow) => ZoeRow(
        leading: ZoeIconBox(icon),
        title: title,
        caption: why,
        trailing: granted
            ? const ZoeTag('Allowed', tone: ZoeTone.mint, icon: Icons.check_circle_outline_rounded)
            : ZoeButton.small(label: 'Allow', onTap: onAllow),
      );
}