import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_switch.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Isang row ng Settings: icon · title + caption · switch / arrow / button.
/// Ilagay sa loob ng ZoeCardList.
class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? caption;
  final Color? captionColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final bool _isSwitch;

  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.caption,
    this.captionColor,
    this.trailing,
    this.onTap,
    this.iconColor,
  }) : _isSwitch = false;

  /// Bubukas ng ibang screen / sheet.
  SettingsRow.nav({
    super.key,
    required this.icon,
    required this.title,
    required VoidCallback this.onTap,
    this.caption,
    this.captionColor,
    this.iconColor,
  })  : _isSwitch = false,
        trailing = Icon(Icons.chevron_right_rounded, size: 20, color: HomeColors.inkSoft);

  /// ON / OFF. Buong row ang napipindot.
  SettingsRow.toggle({
    super.key,
    required this.icon,
    required this.title,
    required bool value,
    required ValueChanged<bool> onChanged,
    this.caption,
    this.iconColor,
  })  : _isSwitch = true,
        captionColor = null,
        onTap = (() => onChanged(!value)),
        trailing = ZoeSwitch(value: value, onChanged: onChanged);

  @override
  Widget build(BuildContext context) {
    final text = caption;
    final row = ZoeRow(
      leading: ZoeIconBox(icon, color: iconColor),
      title: title,
      captionWidget: text == null || text.isEmpty
          ? null
          : captionColor == null
              ? Text(text, style: ZoeText.caption)
              // May kulay na tuldok; dark pa rin ang letra para mabasa.
              : Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: captionColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(text, style: ZoeText.caption)),
                  ],
                ),
      trailing: trailing,
      onTap: onTap,
    );
    // Isang babasahin lang ng TalkBack ang row at ang switch.
    return _isSwitch ? MergeSemantics(child: row) : row;
  }
}