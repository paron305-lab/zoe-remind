import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Header ng mga form at sub-screen: 56 ang taas, ← at title.
class ZoeAppBar extends StatelessWidget {
  const ZoeAppBar({super.key, required this.title, this.onBack, this.actions = const [], this.color});

  final String title;

  /// null = Navigator.maybePop.
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Color? color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ZoeSize.appBar),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              ZoeIconButton(
                icon: Icons.arrow_back_rounded,
                label: 'Back',
                color: color,
                onTap: onBack ?? () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: ZoeText.h2.copyWith(color: color)),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      );
}

/// Bottom sheet ng app: 24 ang sulok, may hawakan, sumusunod sa keyboard, at
/// nasa ibabaw ng bottom nav.
Future<T?> showZoeSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  String? message,
  bool dismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: HomeColors.cream,
    shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.sheet),
    clipBehavior: Clip.antiAlias,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: HomeColors.checkboxBorder, borderRadius: ZoeRadius.bar),
                ),
              ),
              if (title != null) Semantics(header: true, child: Text(title, style: ZoeText.h2)),
              if (message != null) ...[
                const SizedBox(height: 4),
                Text(message, style: ZoeText.bodySoft),
              ],
              if (title != null || message != null) const SizedBox(height: 12),
              builder(ctx),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Isang tanong, dalawang sagot. true = pinindot ang [confirm].
Future<bool> showZoeConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
  String cancel = 'Cancel',
  bool danger = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => ZoeDialog(
      title: title,
      message: message,
      actions: [
        ZoeButton(label: cancel, kind: ZoeButtonKind.text, onTap: () => Navigator.pop(ctx, false)),
        ZoeButton(
          label: confirm,
          kind: danger ? ZoeButtonKind.danger : ZoeButtonKind.primary,
          onTap: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Hugis ng lahat ng dialog.
class ZoeDialog extends StatelessWidget {
  const ZoeDialog({super.key, required this.title, this.message, this.child, required this.actions});

  final String title;
  final String? message;
  final Widget? child;

  /// Dalawa → magkatabi; higit pa → patayo.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: HomeColors.card,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.hero),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: ZoeText.h2)),
                if (message != null) ...[const SizedBox(height: 6), Text(message!, style: ZoeText.bodySoft)],
                if (child != null) ...[const SizedBox(height: 12), child!],
                const SizedBox(height: 16),
                if (actions.length <= 2)
                  Row(
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: actions[i]),
                      ],
                    ],
                  )
                else
                  for (final a in actions) Padding(padding: const EdgeInsets.only(bottom: 6), child: a),
              ],
            ),
          ),
        ),
      );
}
