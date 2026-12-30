import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Lumiliit nang kaunti kapag pinindot (0.97). Lahat ng pinipindot ay dito
/// dumadaan para pare-pareho ang pakiramdam.
class ZoePress extends StatefulWidget {
  const ZoePress({super.key, required this.child, required this.onTap, this.onLongPress, this.label, this.selected});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Para sa TalkBack. Kailangan kapag icon lang ang laman.
  final String? label;
  final bool? selected;

  @override
  State<ZoePress> createState() => _ZoePressState();
}

class _ZoePressState extends State<ZoePress> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: widget.onTap != null,
        label: widget.label,
        selected: widget.selected,
        onTap: widget.onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          child: AnimatedScale(
            scale: _down ? 0.97 : 1,
            duration: ZoeMotion.press,
            child: AnimatedOpacity(
              opacity: _down ? 0.85 : 1,
              duration: ZoeMotion.press,
              child: widget.child,
            ),
          ),
        ),
      );
}

enum ZoeButtonKind {
  /// Solid lavender + puting letra. Isa lang bawat screen / card.
  primary,

  /// Manipis na gilid, lavender na letra.
  outline,

  /// Walang likod (Cancel, Maybe later).
  text,

  /// Coral na gilid, dark na letra (Delete).
  danger,

  /// Mint na likod, dark na letra (Mark done sa alarm).
  done,
}

/// Ang iisang button ng app. 44 ang taas (36 kapag [small]), 48 ang napipindot.
class ZoeButton extends StatelessWidget {
  const ZoeButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = ZoeButtonKind.primary,
    this.icon,
    this.small = false,
    this.expand = true,
    this.loading = false,
    this.height,
    this.fill,
  });

  const ZoeButton.small({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = ZoeButtonKind.primary,
    this.icon,
    this.expand = false,
    this.loading = false,
    this.fill,
  })  : small = true,
        height = null;

  final String label;

  /// null = hindi pa puwedeng pindutin.
  final VoidCallback? onTap;
  final ZoeButtonKind kind;
  final IconData? icon;
  final bool small;

  /// Buong lapad ng lalagyan.
  final bool expand;
  final bool loading;

  /// Alarm lang: 56 / 48.
  final double? height;

  /// Mapusyaw na likod ng outline (hal. ang default na snooze).
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    final (bg, fg, border) = switch (kind) {
      _ when !enabled && !loading && kind != ZoeButtonKind.text => (HomeColors.divider, HomeColors.inkSoft, null),
      ZoeButtonKind.primary => (_solid, Colors.white, null),
      ZoeButtonKind.outline => (fill ?? Colors.transparent, HomeColors.lavender, HomeColors.lavender.withValues(alpha: 0.4)),
      ZoeButtonKind.text => (Colors.transparent, enabled ? HomeColors.lavender : HomeColors.inkSoft, null),
      ZoeButtonKind.danger => (Colors.transparent, HomeColors.ink, HomeColors.coral),
      ZoeButtonKind.done => (HomeColors.mint, const Color(0xFF2B2A3D), null),
    };
    final h = height ?? (small ? ZoeSize.buttonSmall : ZoeSize.button);
    final big = h >= ZoeSize.alarmPrimary;
    final style = (small ? ZoeText.buttonSmall : ZoeText.button)
        .copyWith(color: fg, fontSize: big ? ZoeType.h2 : null, fontWeight: big ? FontWeight.w700 : null);

    final face = Container(
      constraints: BoxConstraints(minHeight: h, minWidth: small ? 0 : 88),
      padding: EdgeInsets.symmetric(horizontal: small ? 14 : (expand ? 10 : 20), vertical: 6),
      alignment: expand ? Alignment.center : null,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: small ? ZoeRadius.small : (big ? ZoeRadius.card : ZoeRadius.button),
        border: border == null ? null : Border.all(color: border, width: kind == ZoeButtonKind.danger ? 1.5 : 1),
      ),
      child: loading
          ? Center(
              widthFactor: 1,
              heightFactor: 1,
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: big ? 24 : 18),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(label, textAlign: TextAlign.center, style: style)),
              ],
            ),
    );

    // 48 ang napipindot kahit 36 ang itsura.
    final extra = h < ZoeSize.tap ? (ZoeSize.tap - h) / 2 : 0.0;
    return ZoePress(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: small ? extra : 0),
        child: expand ? SizedBox(width: double.infinity, child: face) : face,
      ),
    );
  }

  /// Solid na lavender. Sa dark mode, ang mas matingkad para mabasa ang puti.
  static const _solid = Color(0xFF6E5BD6);
}

/// Icon na button: 40 ang itsura, 48 ang napipindot. [label] = para sa TalkBack.
class ZoeIconButton extends StatelessWidget {
  const ZoeIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.fill,
    this.border,
    this.iconSize = 22,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? fill;
  final BoxBorder? border;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: ZoePress(
          label: label,
          onTap: onTap,
          child: SizedBox.square(
            dimension: ZoeSize.tap,
            child: Center(
              child: Container(
                width: ZoeSize.iconButton,
                height: ZoeSize.iconButton,
                decoration: BoxDecoration(color: fill, borderRadius: ZoeRadius.small, border: border),
                child: Icon(icon, size: iconSize, color: color ?? HomeColors.ink),
              ),
            ),
          ),
        ),
      );
}

/// Letra lang na pinipindot ("See history", "Clear"). 48 ang napipindot.
class ZoeLink extends StatelessWidget {
  const ZoeLink(this.label, {super.key, required this.onTap, this.color});

  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ZoePress(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZoeSize.tap, minWidth: ZoeSize.tap),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            alignment: Alignment.centerRight,
            child: Text(
              label,
              style: ZoeText.link.copyWith(color: onTap == null ? ZoeText.hintColor : color),
            ),
          ),
        ),
      );
}

/// + button: ang gradient ay nananatili dito.
class ZoeFab extends StatelessWidget {
  const ZoeFab({super.key, required this.onTap, this.label = 'Add', this.size = ZoeSize.fab});

  final VoidCallback onTap;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) => ZoePress(
        label: label,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: HomeColors.fabGradient,
            borderRadius: ZoeRadius.card,
            boxShadow: ZoeShadow.raised,
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
        ),
      );
}
