import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Nakalubog na field. Kapag tina-type-an → puti at lavender ang gilid.
class ZoeField extends StatefulWidget {
  const ZoeField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.icon,
    this.trailing,
    this.maxLength,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.capitalization = TextCapitalization.sentences,
    this.formatters,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.search = false,
    this.fill,
    this.style,
  });

  /// Search: 40 ang taas, bilugan, may magnifier.
  const ZoeField.search({
    super.key,
    this.controller,
    this.focusNode,
    this.hint = 'Search',
    this.trailing,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.fill,
  })  : search = true,
        icon = Icons.search_rounded,
        maxLength = null,
        minLines = 1,
        maxLines = 1,
        keyboardType = TextInputType.text,
        textInputAction = TextInputAction.search,
        capitalization = TextCapitalization.none,
        formatters = null,
        enabled = true,
        errorText = null,
        style = null;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final IconData? icon;
  final Widget? trailing;
  final int? maxLength;
  final int minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? formatters;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final bool search;
  final Color? fill;
  final TextStyle? style;

  @override
  State<ZoeField> createState() => _ZoeFieldState();
}

class _ZoeFieldState extends State<ZoeField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final focused = _focus.hasFocus && !w.search;
    final error = w.errorText;
    final marked = focused || error != null;
    final radius = w.search ? ZoeRadius.pill : ZoeRadius.small;
    final multi = w.maxLines != 1;

    final input = Row(
      crossAxisAlignment: multi ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (w.icon != null) ...[
          Icon(w.icon, size: 20, color: w.search ? HomeColors.inkSoft : HomeColors.lavender),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: TextField(
            controller: w.controller,
            focusNode: _focus,
            enabled: w.enabled,
            autofocus: w.autofocus,
            maxLength: w.maxLength,
            minLines: w.minLines,
            maxLines: w.maxLines,
            keyboardType: w.keyboardType,
            textInputAction: w.textInputAction,
            textCapitalization: w.capitalization,
            inputFormatters: w.formatters,
            onChanged: w.onChanged,
            onSubmitted: w.onSubmitted,
            cursorColor: HomeColors.lavender,
            style: w.style ?? ZoeText.field,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              counterText: '',
              hintText: w.hint,
              hintStyle: ZoeText.hint,
              contentPadding: EdgeInsets.symmetric(vertical: w.search ? 9 : 11),
            ),
          ),
        ),
        if (w.trailing != null) w.trailing!,
      ],
    );

    final padded = ConstrainedBox(
      constraints: BoxConstraints(minHeight: w.search ? ZoeSize.search : ZoeSize.field),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: input),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          excludeFromSemantics: true, // ang TextField na ang binabasa ng TalkBack
          onTap: w.enabled ? _focus.requestFocus : null,
          // Iisang ayos ng widgets naka-focus man o hindi. Kapag nagpalit ng
          // balot, nabubuo ulit ang TextField at nawawala ang keyboard.
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: marked
                  ? Border.all(color: error != null ? HomeColors.coral : HomeColors.lavender, width: 1.5)
                  : null,
            ),
            child: ZoeInset(
              color: marked ? HomeColors.card : w.fill,
              radius: radius,
              depth: marked ? 0 : 1,
              child: padded,
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 16, color: HomeColors.coral),
                const SizedBox(width: 6),
                Expanded(child: Text(error, style: ZoeText.caption.copyWith(color: HomeColors.ink))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Parang field, pero pinipindot (petsa, oras). Buo ang nakasulat.
class ZoePickerField extends StatelessWidget {
  const ZoePickerField({
    super.key,
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String? value;
  final String placeholder;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ZoePress(
        onTap: onTap,
        label: '${value ?? placeholder}, tap to change',
        child: ZoeInset(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: ZoeSize.tap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: HomeColors.lavender),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(value ?? placeholder, style: value == null ? ZoeText.hint : ZoeText.field),
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          ),
        ),
      );
}

/// Label sa itaas ng field ("Title", "When").
class ZoeFieldLabel extends StatelessWidget {
  const ZoeFieldLabel(this.text, {super.key, this.top = 18});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 8),
        child: Text(text, style: ZoeText.label),
      );
}