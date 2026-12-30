import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

enum ZoeTone { lavender, mint, coral, sky, amber, plain }

/// Kulay sa likod at sa icon; dark ang letra (para mabasa).
extension ZoeToneColors on ZoeTone {
  Color get soft => switch (this) {
        ZoeTone.lavender => HomeColors.lavenderLight,
        ZoeTone.mint => HomeColors.mintLight,
        ZoeTone.coral => HomeColors.coralLight,
        ZoeTone.sky => HomeColors.skyLight,
        ZoeTone.amber => HomeColors.amberLight,
        ZoeTone.plain => HomeColors.divider,
      };

  Color get strong => switch (this) {
        ZoeTone.lavender => HomeColors.lavender,
        ZoeTone.mint => HomeColors.mint,
        ZoeTone.coral => HomeColors.coral,
        ZoeTone.sky => HomeColors.sky,
        ZoeTone.amber => HomeColors.amber,
        ZoeTone.plain => HomeColors.inkSoft,
      };
}

/// "Done", "Missed", "From Zoe". 22 ang taas.
class ZoeTag extends StatelessWidget {
  const ZoeTag(this.text, {super.key, required this.tone, this.icon});

  final String text;
  final ZoeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: ZoeSize.tag),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: tone.soft, borderRadius: ZoeRadius.tag),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: tone.strong),
              const SizedBox(width: 4),
            ],
            Flexible(child: Text(text, style: ZoeText.tag)),
          ],
        ),
      );
}

/// Maliit na bilog ng kulay bago ang status / kategorya.
class ZoeDot extends StatelessWidget {
  const ZoeDot(this.color, {super.key});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
