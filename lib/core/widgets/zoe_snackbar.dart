import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Maikling mensahe sa baba. Mint = ayos, coral = may problema: nasa likod at
/// icon ang kulay, dark ang letra (dating puti sa mint — hindi mabasa).
class ZoeSnack {
  ZoeSnack._();

  static Timer? _timer;

  static void show(
    BuildContext context,
    String text, {
    SnackBarAction? action,
    bool error = false,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    // Mahaba o may button → mas matagal.
    final duration = Duration(seconds: action != null || text.length > 60 ? 4 : 2);

    _timer?.cancel();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
                size: 20,
                color: error ? HomeColors.coral : HomeColors.mint,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: ZoeText.label)),
            ],
          ),
          backgroundColor: error ? HomeColors.coralLight : HomeColors.mintLight,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(ZoeSpace.screen, 0, ZoeSpace.screen, 26),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          shape: RoundedRectangleBorder(
            borderRadius: ZoeRadius.button,
            side: BorderSide(color: (error ? HomeColors.coral : HomeColors.mint).withValues(alpha: 0.35)),
          ),
          elevation: 2,
          duration: duration,
          action: action == null
              ? null
              : SnackBarAction(label: action.label, onPressed: action.onPressed, textColor: HomeColors.lavender),
        ),
      );

    _timer = Timer(duration, messenger.hideCurrentSnackBar);
  }
}