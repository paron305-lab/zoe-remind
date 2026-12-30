import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Zoe sa kaliwa: maliit na avatar sa baba + [child] (bubble o card).
/// [below] = nasa ilalim ng bubble (👍 👎, chips).
class ZoeMessage extends StatelessWidget {
  final Widget child;
  final Widget? below;
  const ZoeMessage({super.key, required this.child, this.below});

  static const _avatar = 28.0;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width * 0.76;
    return Padding(
      padding: const EdgeInsets.only(right: 20, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const ExcludeSemantics(child: ChatAvatar(size: _avatar)),
              const SizedBox(width: 6),
              Flexible(
                child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxW), child: child),
              ),
            ],
          ),
          if (below != null) Padding(padding: const EdgeInsets.only(left: _avatar + 6), child: below),
        ],
      ),
    );
  }
}

/// Puting bubble ni Zoe na may isang malambot na anino.
class ZoeSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const ZoeSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: ZoeBox.card(radius: ZoeRadius.zoeBubble),
        child: child,
      );
}

class UserBubble extends StatelessWidget {
  final String text;
  const UserBubble(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 48, bottom: 10),
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                gradient: ChatColors.userBubble,
                borderRadius: ZoeRadius.userBubble,
              ),
              child: Text(text, style: ChatText.bubbleUser),
            ),
          ),
        ),
      );
}

/// Bubble ni Zoe. Sa ilalim nito, kapag puwede: 👍 👎 at ⋯ (report).
/// Long-press din ang report. [feedback] 1 = naka-👍, −1 = naka-👎.
/// (Ordinaryong script line → walang nakalagay.)
class ZoeBubble extends StatelessWidget {
  final String text;
  final String? footnote;
  final VoidCallback? onReport;
  final VoidCallback? onLike;
  final VoidCallback? onDislike;
  final int feedback;
  const ZoeBubble({
    super.key,
    required this.text,
    this.footnote,
    this.onReport,
    this.onLike,
    this.onDislike,
    this.feedback = 0,
  });

  @override
  Widget build(BuildContext context) {
    final report = onReport;
    final hasActions = report != null || onLike != null || onDislike != null;
    final bubble = ZoeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: ChatText.bubble),
          if (footnote != null) ...[
            const SizedBox(height: 4),
            Text(footnote!, style: ChatText.footnote),
          ],
        ],
      ),
    );
    return ZoeMessage(
      below: !hasActions
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onLike != null)
                  BubbleAction(
                    icon: feedback == 1 ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                    label: 'Like this reply',
                    color: feedback == 1 ? HomeColors.lavender : HomeColors.inkSoft,
                    onTap: onLike!,
                  ),
                if (onDislike != null)
                  BubbleAction(
                    icon: feedback == -1 ? Icons.thumb_down_alt_rounded : Icons.thumb_down_alt_outlined,
                    label: 'Dislike this reply',
                    color: feedback == -1 ? HomeColors.coral : HomeColors.inkSoft,
                    onTap: onDislike!,
                  ),
                if (report != null)
                  BubbleAction(icon: Icons.more_horiz_rounded, label: 'Report this reply', onTap: report),
              ],
            ),
      child: report == null ? bubble : GestureDetector(onLongPress: report, child: bubble),
    );
  }
}

/// Maliit na icon sa ilalim ng sagot (👍 / 👎 / ⋯). 18 ang icon, 44 × 40 ang
/// napipindot.
class BubbleAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const BubbleAction({super.key, required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => ZoePress(
        label: label,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 40,
          child: Icon(icon, size: 18, color: color ?? HomeColors.inkSoft),
        ),
      );
}

/// "New chat" — maliit na pill sa gitna.
class InfoPill extends StatelessWidget {
  final String text;
  const InfoPill(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: ZoeBox.tint(HomeColors.lavenderLight, radius: ZoeRadius.pill),
            child: Text(text, style: ZoeText.tag),
          ),
        ),
      );
}

/// Tatlong tumatalbog na tuldok — "Thinking…".
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key});

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Zoe is typing',
        child: ZoeMessage(
          child: ZoeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: AnimatedBuilder(
              animation: _anim,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    _dot(i),
                    if (i < 2) const SizedBox(width: 5),
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  Widget _dot(int i) {
    // Bawat tuldok ay medyo late (wave).
    final t = (_anim.value - i * 0.18) % 1.0;
    final up = t < 0.5 ? t * 2 : (1 - t) * 2;
    return Transform.translate(
      offset: Offset(0, -4 * up),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: Color.lerp(ChatColors.dotLow, HomeColors.lavender, up),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Error + [Retry].
class ErrorBubble extends StatelessWidget {
  final ErrorEntry entry;
  final VoidCallback onRetry;
  const ErrorBubble({super.key, required this.entry, required this.onRetry});

  @override
  Widget build(BuildContext context) => ZoeMessage(
        below: ZoeButton.small(
          label: 'Retry',
          icon: Icons.refresh_rounded,
          kind: ZoeButtonKind.outline,
          onTap: onRetry,
        ),
        child: ZoeSurface(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1, right: 8),
                child: Icon(Icons.error_outline_rounded, color: HomeColors.coral, size: 18),
              ),
              Expanded(child: Text(entry.text, style: ChatText.bubble)),
            ],
          ),
        ),
      );
}

/// Tanong ni Zoe + chips na mapipindot ([8 AM] [12 PM] …, [🎧 Kwento] …).
/// Ang mga chip dito ay galing kay Zoe, kaya sumusunod sa wika ng user.
class ClarifyBubble extends StatelessWidget {
  final ClarifyEntry entry;
  final ValueChanged<ClarifyChip> onChip;
  const ClarifyBubble({super.key, required this.entry, required this.onChip});

  @override
  Widget build(BuildContext context) {
    final showChips = !entry.answered && entry.chips.isNotEmpty;
    final wantsText = !entry.answered && entry.wantsText;
    return ZoeMessage(
      below: !showChips && !wantsText
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showChips)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in entry.chips)
                        ZoeChip(
                          dense: true,
                          label: c.label,
                          outlined: true,
                          // Orasan lang sa "Iba pa" (time picker).
                          icon: c.isTime && c.time == null ? Icons.schedule_rounded : null,
                          onTap: () => onChip(c),
                        ),
                    ],
                  ),
                if (wantsText)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 2),
                    child: Text('Type your answer below', style: ChatText.footnote),
                  ),
              ],
            ),
      // H2c: tanong ng ZoeHope → 💜 (usapan ng nararamdaman).
      child: ZoeSurface(
        child: Text(entry.asksHope ? '💜 ${entry.question}' : entry.question, style: ChatText.bubble),
      ),
    );
  }
}