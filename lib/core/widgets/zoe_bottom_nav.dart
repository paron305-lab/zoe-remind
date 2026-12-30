import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Ang balangkas ng limang tab: Home · Tasks · ZOE (gitna, nakaangat) · Notes ·
/// Settings. Ang bilog ni Zoe ay nakapatong sa ibabaw ng bar.
///
/// Ang ayos ay DAPAT tugma sa branches ng router.dart.
class ZoeShell extends StatelessWidget {
  const ZoeShell({super.key, required this.body, required this.currentIndex, required this.onTap});

  final Widget body;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const zoeIndex = 2;

  @override
  Widget build(BuildContext context) {
    // Bukas ang keyboard → natatakpan ang bar, kaya itago rin ang bilog.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Stack(
      children: [
        Scaffold(
          // Walang SafeArea dito — bawat screen ang bahala sa itaas nito, para
          // nasa likod ng status bar ang gradient ng Home.
          body: body,
          bottomNavigationBar: _Bar(currentIndex: currentIndex, onTap: onTap),
        ),
        if (!keyboard)
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom + ZoeSize.nav + 18 - ZoeSize.navZoe,
            child: Center(
              child: _ZoeButton(selected: currentIndex == zoeIndex, onTap: () => onTap(zoeIndex)),
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = <(IconData, IconData, String)>[
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.check_box_outlined, Icons.check_box_rounded, 'Tasks'),
    (Icons.chat_bubble_rounded, Icons.chat_bubble_rounded, 'Zoe'),
    (Icons.description_outlined, Icons.description_rounded, 'Notes'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: HomeColors.card,
          border: Border(top: BorderSide(color: HomeColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: ZoeSize.nav - 1,
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++) Expanded(child: _item(i)),
              ],
            ),
          ),
        ),
      );

  Widget _item(int i) {
    final on = i == currentIndex;
    final color = on ? HomeColors.lavender : HomeColors.inkSoft;
    final (icon, active, label) = _items[i];
    final zoe = i == ZoeShell.zoeIndex;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true,
      onTap: () => _go(i),
      child: InkResponse(
        onTap: () => _go(i),
        radius: 34,
        child: Column(
          mainAxisAlignment: zoe ? MainAxisAlignment.end : MainAxisAlignment.center,
          children: [
            // Ang icon ni Zoe ay nasa nakaangat na bilog.
            if (!zoe) ...[
              Icon(on ? active : icon, size: 22, color: color),
              const SizedBox(height: 3),
            ],
            // Hanggang 1.2× lang ang laki ng letra dito para hindi umapaw.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Text(
                label,
                maxLines: 1,
                style: ZoeText.nav.copyWith(color: color, fontWeight: on ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
            if (zoe) const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }

  void _go(int i) {
    if (i != currentIndex) HapticFeedback.selectionClick();
    onTap(i);
  }
}

class _ZoeButton extends StatelessWidget {
  const _ZoeButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ZoePress(
        label: 'Chat with Zoe',
        selected: selected,
        onTap: () {
          if (!selected) HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: ZoeSize.navZoe,
          height: ZoeSize.navZoe,
          decoration: BoxDecoration(
            color: const Color(0xFF6E5BD6),
            shape: BoxShape.circle,
            border: Border.all(color: HomeColors.card, width: 3),
            boxShadow: ZoeShadow.raised,
          ),
          child: Icon(
            selected ? Icons.chat_bubble_rounded : Icons.chat_bubble_outline_rounded,
            color: Colors.white,
            size: 23,
          ),
        ),
      );
}