import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// ON / OFF. 40 × 24 ang itsura, 48 ang napipindot.
class ZoeSwitch extends StatelessWidget {
  const ZoeSwitch({super.key, required this.value, required this.onChanged, this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  static Color get _off => ZoeTheme.pick(const Color(0xFFDCD8EE), const Color(0xFF3A3750));

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: value,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onChanged == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onChanged!(!value);
                },
          child: SizedBox(
            width: ZoeSize.tap,
            height: ZoeSize.tap,
            child: Center(
              child: AnimatedContainer(
                duration: ZoeMotion.select,
                width: 40,
                height: 24,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: value ? HomeColors.lavender : _off,
                  borderRadius: ZoeRadius.pill,
                ),
                child: AnimatedAlign(
                  duration: ZoeMotion.select,
                  curve: Curves.easeOut,
                  alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: ZoeShadow.soft,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Checkbox: 20 ang itsura, 48 ang napipindot.
class ZoeCheck extends StatelessWidget {
  const ZoeCheck({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Para sa TalkBack ("Mark Review as done").
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        checked: value,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onChanged == null
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onChanged!(!value);
                },
          child: SizedBox.square(
            dimension: ZoeSize.tap,
            child: Center(
              child: AnimatedContainer(
                duration: ZoeMotion.done,
                width: ZoeSize.check,
                height: ZoeSize.check,
                decoration: BoxDecoration(
                  color: value ? HomeColors.lavender : Colors.transparent,
                  borderRadius: ZoeRadius.check,
                  border: Border.all(color: value ? HomeColors.lavender : HomeColors.navInactive, width: 1.5),
                ),
                child: AnimatedScale(
                  scale: value ? 1 : 0,
                  duration: ZoeMotion.done,
                  curve: Curves.easeOutBack,
                  child: Icon(Icons.check_rounded, size: 15, color: ZoeTheme.pick(Colors.white, const Color(0xFF16151F))),
                ),
              ),
            ),
          ),
        ),
      );
}
