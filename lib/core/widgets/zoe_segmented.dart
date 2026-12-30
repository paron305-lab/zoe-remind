import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Isa lang ang pipiliin (Repeat, Priority, Month / Year / All time).
/// Ang napili ay nakalubog.
class ZoeSegmented<T> extends StatelessWidget {
  const ZoeSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T>? onChanged;

  static Color get _on => ZoeTheme.pick(const Color(0xFFD3CBF5), const Color(0xFF4A4378));

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: ZoeSize.segmented + 4),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: HomeColors.lavenderLight, borderRadius: ZoeRadius.small),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final v in values)
                Expanded(
                  child: ZoePress(
                    selected: v == selected,
                    onTap: onChanged == null
                        ? null
                        : () {
                            if (v == selected) return;
                            HapticFeedback.selectionClick();
                            onChanged!(v);
                          },
                    child: v == selected
                        ? ZoeInset(color: _on, radius: ZoeRadius.icon, depth: 1.6, child: _text(v, true))
                        : _text(v, false),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _text(T v, bool on) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        child: Center(
          child: Text(
            label(v),
            textAlign: TextAlign.center,
            style: ZoeText.chip.copyWith(
              color: on ? HomeColors.ink : HomeColors.inkSoft,
              fontWeight: on ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      );
}
