import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Nakalubog na pill na may Send sa loob. Lumalaki hanggang 4 na linya.
/// Walang mic hanggang gumana ang voice (pasya ni AC, Dec 29).
class ChatInputBar extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool enabled;
  final bool busy;
  final int maxLength;
  final VoidCallback onSend;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.enabled,
    required this.busy,
    required this.maxLength,
    required this.onSend,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> with WidgetsBindingObserver {
  bool _keyboard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Sarado ang keyboard → mag-iwan ng lugar para sa bilog ni Zoe sa nav.
  /// (Sa loob ng Scaffold ay laging 0 ang viewInsets, kaya ang View ang tinitingnan.)
  @override
  void didChangeMetrics() {
    final open = View.of(context).viewInsets.bottom > 0;
    if (open != _keyboard) setState(() => _keyboard = open);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, _keyboard ? 8 : 24),
      decoration: BoxDecoration(
        color: ChatColors.surface,
        border: Border(top: BorderSide(color: HomeColors.divider)),
      ),
      child: ZoeInset(
        color: ChatColors.inputFill,
        radius: const BorderRadius.all(ZoeRadius.inputCorner),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox(width: 16),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ZoeSize.field),
                child: Center(
                  heightFactor: 1,
                  child: TextField(
                    controller: w.controller,
                    focusNode: w.focusNode,
                    enabled: w.enabled,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: w.maxLength,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => w.onSend(),
                    cursorColor: HomeColors.lavender,
                    style: ChatText.input,
                    decoration: InputDecoration(
                      isDense: true,
                      isCollapsed: true,
                      border: InputBorder.none,
                      counterText: '',
                      hintText: w.hint,
                      hintStyle: ChatText.inputHint,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: w.controller,
              builder: (context, value, _) {
                final canSend = w.enabled && !w.busy && value.text.trim().isNotEmpty;
                return ZoePress(
                  label: 'Send',
                  onTap: canSend ? w.onSend : null,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
                    child: AnimatedContainer(
                      duration: ZoeMotion.select,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: canSend ? const Color(0xFF6E5BD6) : ChatColors.dotLow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}