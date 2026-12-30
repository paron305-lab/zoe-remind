import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/core/widgets/zoe_empty_state.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Unang bukas (walang mensahe).
class ChatWelcome extends StatelessWidget {
  final String name;
  final String greeting;
  const ChatWelcome({super.key, required this.name, required this.greeting});

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          child: ZoeEmptyState(
            top: 24,
            title: name.isEmpty ? '$greeting 👋' : '$greeting, $name 👋',
            body: 'Ask me to remind you, add a task, save a note, or ask what you did. '
                'Everything stays on your phone.',
          ),
        ),
      );
}

/// Manipis na banner sa taas ng chat: hindi pa naka-download ang brain, o
/// kasalukuyang nagda-download.
class ChatBanner extends StatelessWidget {
  final String text;
  final String? caption;

  /// Hindi null = may progress bar. 0–1; negatibo = gumagalaw lang (hindi pa
  /// alam ang laki).
  final double? progress;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ChatBanner({
    super.key,
    required this.text,
    this.caption,
    this.progress,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: HomeColors.skyLight,
        padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 4, 12, 4),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: ZoeText.label),
                    if (caption != null) Text(caption!, style: ZoeText.caption),
                    if (progress != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: ZoeRadius.bar,
                        child: LinearProgressIndicator(
                          minHeight: 6,
                          value: progress! < 0 ? null : progress,
                          color: HomeColors.lavender,
                          backgroundColor: HomeColors.card,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: 12),
              ZoeButton.small(label: actionLabel!, onTap: onAction),
            ],
          ],
        ),
      );
}

/// Mabilis na simula sa itaas ng input. UI ito → laging English.
class SuggestionRow extends StatelessWidget {
  final List<String> items;
  final ValueChanged<String> onTap;
  const SuggestionRow({super.key, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) => ZoeChipRow(
        children: [
          for (final s in items) ZoeChip(label: s, outlined: true, onTap: () => onTap(s)),
        ],
      );
}