import 'package:flutter/material.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_bubbles.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// H6b: sagot ng Zoe Knowledge.
///
///   [📚 Zoe Knowledge · Agham]
///   (Baka ito ang hinahanap mo:)
///   Ang photosynthesis ay…
///   Dagdag pa →                ← lalabas ang "Dagdag pa" na text
///   Batay sa: OpenStax Biology 2e
///   Datos noong Marso 2025 — puwedeng nagbago na
///   Paliwanag lang ito — hindi personal na payo sa pera.
///                                              ⋯  ← report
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
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: ChatColors.cardHeader,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(e.chip, style: ChatText.pill),
          ),
          if (e.header case final header?) ...[
            const SizedBox(height: 10),
            Text(header, style: ChatText.footnote.copyWith(fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 10),
          Text(e.text, style: ChatText.bubble),
          if (e.more case final more?) ...[
            if (e.expanded) ...[
              const SizedBox(height: 10),
              Text(more, style: ChatText.bubble),
            ] else ...[
              const SizedBox(height: 6),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => e.expanded = true),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    e.moreLabel,
                    style: ChatText.button.copyWith(color: HomeColors.lavender, fontSize: 14),
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: 10),
          Text(e.sourceLine, style: ChatText.footnote),
          if (e.updated case final updated?) ...[
            const SizedBox(height: 2),
            Text('🕒 $updated', style: ChatText.footnote),
          ],
          if (e.care case final care?) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: ChatColors.amberLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(care, style: ChatText.footnote.copyWith(color: HomeColors.ink)),
            ),
          ],
          if (report != null)
            Align(
              alignment: Alignment.centerRight,
              child: Semantics(
                button: true,
                label: 'Report this answer',
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: report,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                    child: Icon(Icons.more_horiz_rounded, size: 20, color: HomeColors.inkSoft),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return ZoeRow(
      child: report == null ? card : GestureDetector(onLongPress: report, child: card),
    );
  }
}