import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';

/// Mga kulay na pang-Notes lang (hindi nagbago sa Soft UI).
class NoteColors {
  NoteColors._();

  static const amber = Color(0xFFF0AA45);
  static Color get searchFill => ZoeTheme.pick(const Color(0xFFF3F5FD), const Color(0xFF2A2738));

  static const headerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF8F80E0), Color(0xFF6E98E2), Color(0xFF4FAEE0)],
    stops: [0.0, 0.5, 1.0],
  );
}

/// "From Zoe" / "Typed".
class NoteSourceTag extends StatelessWidget {
  final bool fromZoe;
  const NoteSourceTag({super.key, required this.fromZoe});

  @override
  Widget build(BuildContext context) => fromZoe
      ? const ZoeTag('From Zoe', tone: ZoeTone.mint, icon: Icons.auto_awesome_rounded)
      : const ZoeTag('Typed', tone: ZoeTone.lavender, icon: Icons.edit_rounded);
}