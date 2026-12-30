import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_bubbles.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// H6b: sagot ng Zoe Knowledge.
///
///   (Baka ito ang hinahanap mo:)
///   Ang photosynthesis ay…
///   Dagdag pa →                ← lalabas ang "Dagdag pa" na text
///   Datos noong Marso 2025 — puwedeng nagbago na
///   Paliwanag lang ito — hindi personal na payo sa pera.
///   ⋯  ← report (sa ilalim ng bubble)
///
/// Bubble ito ni Zoe, kaya sumusunod sa wika ng user.
/// Walang source sa card (pasya ni AC, Dec 20 at 28). Nasa entry pa rin ang
/// [KnowledgeAnswerEntry.chip] at [KnowledgeAnswerEntry.sourceLine] para sa
/// report at Developer › 23.
class KnowledgeCard extends StatefulWidget {
  final KnowledgeAnswerEntry entry;
  final VoidCallback? onReport;
  const KnowledgeCard({super.key, required this.entry, this.onReport});

  @override
  State<KnowledgeCard> createState() => _KnowledgeCardState();
}

class _KnowledgeCardState extends State<KnowledgeCard> {
  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final report = e.reported ? null : widget.onReport;
    final card = ZoeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (e.header case final header?) ...[
            Text(header, style: ChatText.footnote),
            const SizedBox(height: 4),
          ],
          Text(e.text, style: ChatText.bubble),
          if (e.more case final more?)
            if (e.expanded) ...[
              const SizedBox(height: 8),
              Text(more, style: ChatText.bubble),
            ] else
              ZoeLink(e.moreLabel, onTap: () => setState(() => e.expanded = true)),
          if (e.updated case final updated?) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule_rounded, size: 15, color: HomeColors.inkSoft),
                const SizedBox(width: 5),
                Expanded(child: Text(updated, style: ChatText.footnote)),
              ],
            ),
          ],
          if (e.care case final care?) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: ZoeBox.tint(ChatColors.amberLight, radius: ZoeRadius.small),
              child: Text(care, style: ChatText.footnote.copyWith(color: HomeColors.ink)),
            ),
          ],
        ],
      ),
    );
    return ZoeMessage(
      below: report == null
          ? null
          : BubbleAction(icon: Icons.more_horiz_rounded, label: 'Report this answer', onTap: report),
      child: report == null ? card : GestureDetector(onLongPress: report, child: card),
    );
  }
}