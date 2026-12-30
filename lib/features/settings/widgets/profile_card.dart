import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/zoe_avatar.dart';

/// Card na may gradient: si Zoe + pangalan mo. Tap = palitan ang pangalan.
class ProfileCard extends StatelessWidget {
  final String name;
  final DateTime? since;
  final VoidCallback onEdit;

  const ProfileCard({super.key, required this.name, required this.since, required this.onEdit});

  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8F80E0), Color(0xFF6C9BE8), Color(0xFF52C6B0)],
    stops: [0.0, 0.55, 1.0],
  );

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final s = since;
    final shown = name.isEmpty ? 'Your name' : name;
    final glass = Colors.white.withValues(alpha: 0.2);
    return ZoePress(
      onTap: onEdit,
      label: '$shown. Edit name',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: _gradient,
            borderRadius: ZoeRadius.hero,
            boxShadow: ZoeShadow.raised,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: glass, shape: BoxShape.circle),
                child: const ZoeAvatar(size: 40, scale: 1.3),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shown,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ZoeText.h2.copyWith(color: Colors.white),
                    ),
                    Text(
                      s == null ? 'Tap to edit your name' : 'With Zoe since ${_months[s.month - 1]} ${s.year}',
                      style: ZoeText.label.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: ZoeSize.iconButton,
                height: ZoeSize.iconButton,
                decoration: BoxDecoration(color: glass, borderRadius: ZoeRadius.button),
                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}