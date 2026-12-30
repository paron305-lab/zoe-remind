import 'dart:async';
import 'dart:math' as math;

import 'package:alarm/alarm.dart';
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';

/// Lalabas kapag tumunog ang reminder (kahit naka-lock ang phone).
/// Mas malaki ang oras at mga button dito kaysa sa ibang screen: bagong gising,
/// madilim, at nagmamadali ang gumagamit.
class ReminderRingingScreen extends StatefulWidget {
  const ReminderRingingScreen({super.key, required this.alarm});
  final AlarmSettings alarm;

  @override
  State<ReminderRingingScreen> createState() => _ReminderRingingScreenState();
}

class _ReminderRingingScreenState extends State<ReminderRingingScreen>
    with SingleTickerProviderStateMixin {
  static const _gradTop = Color(0xFF7B6FD6);
  static const _gradBottom = Color(0xFF4FADE0);

  static const _days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  late final Timer _clock;
  late final RingInfo _info;
  StreamSubscription<AlarmSet>? _ringSub;
  DateTime _now = DateTime.now();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _info = ReminderAlarmService.readPayload(widget.alarm);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    // Kung na-stop ang alarm sa ibang paraan, isara ang screen.
    _ringSub = Alarm.ringing.listen((set) {
      final stillRinging = set.alarms.any((a) => a.id == widget.alarm.id);
      if (!stillRinging && !_busy) {
        _busy = true;
        ReminderAlarmService.instance.finish();
        _leave();
      }
    });
  }

  @override
  void dispose() {
    _bob.dispose();
    _clock.cancel();
    _ringSub?.cancel();
    super.dispose();
  }

  // ───────────────────────── Actions ─────────────────────────

  Future<void> _run(Future<void> Function() action, String message) async {
    if (_busy) return;
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    await action();
    if (!mounted) return;
    ZoeSnack.show(context, message);
    _leave();
  }

  void _snooze(int minutes) => _run(
        () => ReminderAlarmService.instance.snooze(widget.alarm, minutes),
        "Okay, I'll remind you again in $minutes minutes.",
      );

  void _done() => _run(
        () => ReminderAlarmService.instance.markDone(widget.alarm),
        'Done: ${_info.title}',
      );

  void _dismiss() => _run(
        () => ReminderAlarmService.instance.dismiss(widget.alarm),
        'Dismissed. It stays on your list.',
      );

  void _leave() {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  // ───────────────────────── Helpers ─────────────────────────

  String _hm(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  String _dateLabel(DateTime d) =>
      '${_days[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';

  String _dayLabel(DateTime t) {
    final diff = DateUtils.dateOnly(t).difference(DateUtils.dateOnly(_now)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return '${_months[t.month - 1].substring(0, 3)} ${t.day}';
  }

  // ───────────────────────── UI ─────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // bawal i-back; Mark done / Snooze / Dismiss lang
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: _gradBottom,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_gradTop, _gradBottom],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -70,
                  right: -120,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        _hm(_now),
                        style: ZoeText.display.copyWith(
                          fontSize: ZoeType.alarmTime,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      Text(_dateLabel(_now), style: ZoeText.label.copyWith(color: Colors.white)),
                      // Si Zoe ang unang liliit kapag maliit ang phone o malaki
                      // ang font. Laging buo ang card at mga button.
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 16, ZoeSpace.screen, 18),
                          child: LayoutBuilder(
                            builder: (context, box) => Column(
                              children: [
                                Expanded(child: Center(child: _zoe())),
                                const SizedBox(height: 12),
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: math.max(0, box.maxHeight - 12)),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: SizedBox(width: box.maxWidth, child: _reminderCard()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _actions(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _zoe() => ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _bob,
          builder: (_, child) {
            final t = Curves.easeInOut.transform(_bob.value);
            return Transform.translate(
              offset: Offset(0, -10 * t),
              child: Transform.rotate(angle: math.sin(t * math.pi) * 0.03, child: child),
            );
          },
          child: Image.asset('assets/images/logo/02_happy.png', height: 220),
        ),
      );

  Widget _reminderCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(ZoeSpace.hero),
        decoration: ZoeBox.hero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ZoeTag('Reminder', tone: ZoeTone.coral, icon: Icons.notifications_active_outlined),
            const SizedBox(height: 8),
            Text(
              _info.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: ZoeText.h1.copyWith(fontSize: ZoeType.alarmTitle, height: 1.25),
            ),
            const SizedBox(height: 2),
            Text(
              '${_dayLabel(_info.originalTime)} · ${_hm(_info.originalTime)}',
              style: ZoeText.bodySoft,
            ),
          ],
        ),
      );

  /// Mark done (pinakamalaki) → Snooze (isang pindot lang) → Dismiss.
  Widget _actions(BuildContext context) {
    final bigText = MediaQuery.textScalerOf(context).scale(ZoeType.label) > ZoeType.label * 1.15;
    final label = Text('Snooze', style: ZoeText.bodyStrong);
    final options = Row(
      children: [
        for (final (i, m) in ReminderAlarmService.snoozeOptions.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: ZoeButton(
              label: '$m min',
              kind: ZoeButtonKind.outline,
              height: ZoeSize.alarmSecondary,
              // Ang default snooze (Settings › Reminders) ay may kulay.
              fill: m == ReminderAlarmService.instance.defaultSnooze.value ? HomeColors.lavenderLight : null,
              onTap: _busy ? null : () => _snooze(m),
            ),
          ),
        ],
      ],
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          ZoeSpace.screen, 18, ZoeSpace.screen, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(color: HomeColors.cream, borderRadius: ZoeRadius.sheet),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZoeButton(
            label: 'Mark done',
            icon: Icons.check_rounded,
            kind: ZoeButtonKind.done,
            height: ZoeSize.alarmPrimary,
            onTap: _busy ? null : _done,
          ),
          const SizedBox(height: 14),
          if (bigText) ...[
            Align(alignment: Alignment.centerLeft, child: label),
            const SizedBox(height: 6),
            options,
          ] else
            Row(children: [label, const SizedBox(width: 12), Expanded(child: options)]),
          const SizedBox(height: 8),
          ZoeButton(label: 'Dismiss', kind: ZoeButtonKind.text, height: ZoeSize.tap, onTap: _busy ? null : _dismiss),
        ],
      ),
    );
  }
}