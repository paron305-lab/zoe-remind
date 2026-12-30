import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/features/reminders/services/reminder_permissions.dart';

/// "Reminder Setup" — checklist ng permissions para tumunog si Zoe
/// sa kahit anong brand. Binubuksan mula sa Settings o pagkatapos
/// mag-save ng reminder kung may kulang.
class ReminderSetupScreen extends StatefulWidget {
  const ReminderSetupScreen({super.key});

  @override
  State<ReminderSetupScreen> createState() => _ReminderSetupScreenState();
}

class _ReminderSetupScreenState extends State<ReminderSetupScreen>
    with WidgetsBindingObserver {
  final _perms = ReminderPermissions.instance;
  SetupStatus? _status;
  bool _openedAutostart = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Kung na-ON ang exact alarm ngayon, i-schedule ulit lahat ng reminders.
    ReminderAlarmService.instance.syncAll();
    super.dispose();
  }

  // Pagbalik galing sa phone Settings → i-check ulit.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final s = await _perms.check();
    if (mounted) setState(() => _status = s);
  }

  Future<void> _fix(SetupItem item) async {
    if (item == SetupItem.autostart) setState(() => _openedAutostart = true);
    await _perms.fix(item);
    await _refresh();
  }

  // ───────────────────────── Text per item ─────────────────────────

  String _title(SetupItem i) => switch (i) {
        SetupItem.notifications => 'Notifications',
        SetupItem.exactAlarm => 'Alarms & reminders',
        SetupItem.fullScreen => 'Full-screen notifications',
        SetupItem.battery => 'Unrestricted battery',
        SetupItem.overlay => 'Display over other apps',
        SetupItem.autostart => 'Autostart and background',
      };

  String _why(SetupItem i) => switch (i) {
        SetupItem.notifications => 'Lets Zoe show your reminders.',
        SetupItem.exactAlarm => 'Lets reminders ring at the exact time.',
        SetupItem.fullScreen =>
          'Shows the reminder screen even when your phone is locked.',
        SetupItem.battery =>
          'Keeps battery saver from stopping your alarms. Choose "Allow".',
        SetupItem.overlay =>
          'Shows the reminder screen while you are using another app. '
          'Find Zoe in the list and turn it on.',
        SetupItem.autostart => _autostartTip(_status?.manufacturer ?? ''),
      };

  IconData _icon(SetupItem i) => switch (i) {
        SetupItem.notifications => Icons.notifications_active_rounded,
        SetupItem.exactAlarm => Icons.alarm_rounded,
        SetupItem.fullScreen => Icons.fullscreen_rounded,
        SetupItem.battery => Icons.battery_charging_full_rounded,
        SetupItem.overlay => Icons.picture_in_picture_alt_rounded,
        SetupItem.autostart => Icons.rocket_launch_rounded,
      };

  bool _critical(SetupItem i) =>
      i == SetupItem.notifications || i == SetupItem.exactAlarm;

  /// Ang mga nasa panipi ay ang eksaktong tawag sa Settings ng bawat brand.
  String _autostartTip(String m) {
    switch (m) {
      case 'xiaomi':
      case 'redmi':
      case 'poco':
        return 'Turn on Autostart for Zoe. Then, in "Other permissions", turn on '
            '"Show on Lock screen" and "Display pop-up windows while running in background".';
      case 'oppo':
      case 'realme':
      case 'oneplus':
        return 'Turn on "Allow auto launch" or "Auto startup" for Zoe. '
            'In Battery, choose "Allow background activity".';
      case 'vivo':
      case 'iqoo':
        return 'Turn on "Autostart" or "Background startup" for Zoe. '
            'In Battery, choose "Allow high background power consumption".';
      case 'huawei':
      case 'honor':
        return 'In App launch, turn off "Manage automatically" for Zoe. Then turn on '
            'Auto-launch, Secondary launch and Run in background.';
      case 'samsung':
        return 'In Battery, open "Background usage limits". Make sure Zoe is not in '
            '"Sleeping apps" or "Deep sleeping apps".';
      case 'infinix':
      case 'tecno':
      case 'itel':
        return 'In Phone Master, open "Auto-start management" and turn on Zoe. '
            'Also lock Zoe in your recent apps so it does not get cleared.';
      default:
        return "Turn on autostart or background activity for Zoe in your phone's settings.";
    }
  }

  bool get _isXiaomi => const {'xiaomi', 'redmi', 'poco'}.contains(_status?.manufacturer);

  // ───────────────────────── UI ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = _status;
    return Scaffold(
      backgroundColor: HomeColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            const ZoeAppBar(title: 'Reminder Setup'),
            Expanded(
              child: s == null
                  ? Center(child: CircularProgressIndicator(color: HomeColors.lavender))
                  : RefreshIndicator(
                      color: HomeColors.lavender,
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 4, ZoeSpace.screen, 24),
                        children: [
                          _summary(s),
                          const SizedBox(height: 14),
                          ZoeCardList(children: [for (final item in s.items) _step(s, item)]),
                          const SizedBox(height: 8),
                          Center(
                            child: ZoeLink("Open Zoe's app info", onTap: _perms.openAppDetails),
                          ),
                          Text(
                            'Phone: ${s.manufacturer} · Android SDK ${s.sdkInt}',
                            textAlign: TextAlign.center,
                            style: ZoeText.caption,
                          ),
                        ],
                      ),
                    ),
            ),
            if (s != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 8, ZoeSpace.screen, 12),
                child: ZoeButton(
                  label: s.allOk ? 'Done' : 'Finish later',
                  kind: s.allOk ? ZoeButtonKind.primary : ZoeButtonKind.outline,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary(SetupStatus s) {
    final total = s.items.length;
    final tone = s.allOk ? ZoeTone.mint : (s.criticalOk ? ZoeTone.amber : ZoeTone.coral);
    final (title, text) = s.allOk
        ? ('Zoe is ready', 'Your reminders will ring even when the app is closed or your phone is locked.')
        : s.criticalOk
            ? ('Almost there', 'Reminders will ring. Finish the rest so your phone never blocks them.')
            : ("Reminders won't ring yet", 'Turn on the items marked Required first.');
    return Container(
      padding: const EdgeInsets.all(ZoeSpace.card),
      decoration: ZoeBox.tint(tone.soft),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 44,
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: total == 0 ? 1 : s.readyCount / total,
                  strokeWidth: 5,
                  color: tone.strong,
                  backgroundColor: HomeColors.card,
                ),
                Center(
                  child: Text('${s.readyCount}/$total',
                      textScaler: TextScaler.noScaling, style: ZoeText.captionStrong),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ZoeText.title),
                const SizedBox(height: 2),
                Text(text, style: ZoeText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Tapos na → isang linya at check. Hindi pa → paliwanag + button.
  Widget _step(SetupStatus s, SetupItem item) {
    final ok = s.isOk(item);
    final tone = ok ? ZoeTone.mint : (_critical(item) ? ZoeTone.coral : ZoeTone.amber);
    final auto = item == SetupItem.autostart;
    final icon = ZoeIconBox(_icon(item), color: tone.strong, fill: tone.soft);
    if (ok) {
      return ZoeRow(
        leading: icon,
        title: _title(item),
        trailing: auto
            ? ZoeLink('Redo', onTap: () => _confirmAutostart(false))
            : const Icon(Icons.check_circle_rounded, size: 22, color: HomeColors.mint, semanticLabel: 'Ready'),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(ZoeSpace.card, 12, ZoeSpace.card, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(_title(item), style: ZoeText.title),
                    if (_critical(item)) const ZoeTag('Required', tone: ZoeTone.coral),
                  ],
                ),
                const SizedBox(height: 2),
                Text(_why(item), style: ZoeText.caption),
                Wrap(
                  spacing: 8,
                  children: [
                    ZoeButton.small(label: auto ? 'Open settings' : 'Turn on', onTap: () => _fix(item)),
                    if (auto && _isXiaomi)
                      ZoeButton.small(
                        label: 'Other permissions',
                        kind: ZoeButtonKind.outline,
                        onTap: _perms.openOemPermissions,
                      ),
                    // Walang API para i-check ang autostart → user ang magkukumpirma.
                    if (auto)
                      ZoeButton.small(
                        label: "I've turned it on",
                        kind: ZoeButtonKind.outline,
                        onTap: _openedAutostart ? () => _confirmAutostart(true) : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAutostart(bool done) async {
    await _perms.confirmAutostart(done);
    await _refresh();
  }
}