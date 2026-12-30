import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_bubbles.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/rag/rag_learning.dart';
import 'package:zoe_remind/rag/snippet.dart';

/// Sagot sa "Ano ginawa ko noong…?" — tag ("Assuming Mon, Dec 21") + text + rows.
/// Galing sa notes / memories → ang rows ay ang mga source (pindutin para buksan).
///
/// R3: naka-**bold** ang mga salitang tumama sa tanong ([AnswerEntry.bold]),
/// at may link kapag bahagi lang ng note ang ipinakita.
///
/// R6: pinindot ang row / link ng sagot ng search → sine-save bilang "tama ang
/// sagot" (RagLearning.rowOpened — item lang ng huling search).
class AnswerCard extends StatelessWidget {
  final AnswerEntry entry;
  const AnswerCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) => ZoeMessage(
        child: ZoeSurface(
          padding: const EdgeInsets.all(ZoeSpace.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ZoeTag(entry.assumption, tone: ZoeTone.lavender, icon: _tagIcon(entry)),
              const SizedBox(height: 8),
              Text.rich(boldSpan(entry.text, entry.bold, ChatText.bubble)),
              if (entry.more case final more?) ZoeLink(more.label, onTap: () => _open(context, more.route)),
              for (final row in entry.rows) ...[const SizedBox(height: 8), _AnswerRowTile(row)],
            ],
          ),
        ),
      );
}

/// R3: [text] na may bold sa [bold]. Ang span na lampas / patong / mali ay
/// nilalaktawan (hindi nagka-crash ang chat kahit mali ang offsets).
TextSpan boldSpan(String text, List<SnippetSpan> bold, TextStyle style) {
  if (bold.isEmpty) return TextSpan(text: text, style: style);
  final strong = style.copyWith(fontWeight: FontWeight.w700);
  final children = <TextSpan>[];
  var at = 0;
  for (final s in bold) {
    if (s.start < at || s.end <= s.start || s.end > text.length) continue;
    if (s.start > at) children.add(TextSpan(text: text.substring(at, s.start)));
    children.add(TextSpan(text: text.substring(s.start, s.end), style: strong));
    at = s.end;
  }
  if (at < text.length) children.add(TextSpan(text: text.substring(at)));
  return TextSpan(style: style, children: children);
}

/// R6: buksan ang [route] + sabihan ang learning (pinindot = tama ang sagot).
void _open(BuildContext context, String route) {
  unawaited(RagLearning.instance.rowOpened(route));
  unawaited(context.push(route));
}

IconData _tagIcon(AnswerEntry e) => switch (e.rows.isEmpty ? null : e.rows.first.tone) {
      AnswerTone.note => Icons.description_outlined,
      AnswerTone.memory => Icons.favorite_rounded,
      _ => Icons.event_outlined,
    };

class _AnswerRowTile extends StatelessWidget {
  final AnswerRow row;
  const _AnswerRowTile(this.row);

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (row.tone) {
      AnswerTone.done => (Icons.check_circle_rounded, ZoeTone.mint),
      AnswerTone.reminder => (Icons.notifications_rounded, ZoeTone.coral),
      AnswerTone.event => (Icons.event_note_rounded, ZoeTone.sky),
      AnswerTone.missed => (Icons.schedule_rounded, ZoeTone.amber),
      AnswerTone.note => (Icons.description_outlined, ZoeTone.lavender),
      AnswerTone.memory => (Icons.favorite_rounded, ZoeTone.lavender),
    };
    final route = row.route;
    final face = Container(
      constraints: BoxConstraints(minHeight: route == null ? 36 : ZoeSize.tap),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ZoeBox.tint(tone.soft, radius: ZoeRadius.small),
      child: Row(
        children: [
          Icon(icon, color: tone.strong, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              row.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ChatText.button.copyWith(color: HomeColors.ink),
            ),
          ),
          if (route != null) Icon(Icons.chevron_right_rounded, color: HomeColors.inkSoft, size: 18),
        ],
      ),
    );
    return route == null ? face : ZoePress(onTap: () => _open(context, route), child: face);
  }
}