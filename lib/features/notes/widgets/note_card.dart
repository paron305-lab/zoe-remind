import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/database/models/note.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/notes/widgets/note_styles.dart';

/// Isang note: title (+ bituin kapag naka-pin), 2 linya ng laman, pinanggalingan
/// at oras. Tap = buksan · Long-press = Pin / Delete (walang swipe-delete).
class NoteCard extends StatelessWidget {
  final Note note;
  final String preview;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NoteCard({
    super.key,
    required this.note,
    required this.preview,
    required this.timeLabel,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        hint: 'Press and hold to pin or delete',
        child: ZoeCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ZoeText.title),
                  ),
                  if (note.pinned) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.star_rounded, color: NoteColors.amber, size: 18, semanticLabel: 'Pinned'),
                  ],
                ],
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ZoeText.label.copyWith(fontWeight: FontWeight.w400, color: HomeColors.inkSoft),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  NoteSourceTag(fromZoe: note.fromZoe),
                  const SizedBox(width: 8),
                  Expanded(child: Text(timeLabel, textAlign: TextAlign.right, style: ZoeText.caption)),
                ],
              ),
            ],
          ),
        ),
      );
}