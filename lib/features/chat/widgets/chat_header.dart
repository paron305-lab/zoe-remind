import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/features/chat/controllers/zoe_chat_controller.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

enum ChatMenuAction { clear, history }

/// Header ng chat (56): avatar · Zoe + status · "…" menu.
class ChatHeader extends StatelessWidget {
  final ZoeChatStatus status;
  final ValueChanged<ChatMenuAction> onMenu;

  const ChatHeader({super.key, required this.status, required this.onMenu});

  (String, Color) get _statusLabel => switch (status) {
        ZoeChatStatus.ready => ('Ready · offline', HomeColors.mint),
        ZoeChatStatus.thinking => ('Thinking…', HomeColors.lavender),
        ZoeChatStatus.downloading => ('Downloading…', HomeColors.sky),
        ZoeChatStatus.notDownloaded => ('Not downloaded yet', HomeColors.amber),
      };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusLabel;
    return Container(
      padding: EdgeInsets.fromLTRB(ZoeSpace.screen, MediaQuery.paddingOf(context).top, 4, 0),
      constraints: BoxConstraints(minHeight: MediaQuery.paddingOf(context).top + ZoeSize.appBar),
      decoration: BoxDecoration(
        color: ChatColors.surface,
        border: Border(bottom: BorderSide(color: HomeColors.divider)),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: ChatAvatar(
              size: 36,
              asset: status == ZoeChatStatus.thinking
                  ? 'assets/images/zoe/thinking/03_thinking (2).png'
                  : 'assets/images/logo/02_happy.png',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(header: true, child: Text('Zoe', style: ChatText.name)),
                Row(
                  children: [
                    ZoeDot(color),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(label, overflow: TextOverflow.ellipsis, style: ChatText.status),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<ChatMenuAction>(
            tooltip: 'More options',
            icon: Icon(Icons.more_horiz_rounded, color: HomeColors.inkSoft, size: 22),
            onSelected: onMenu,
            itemBuilder: (_) => [
              _item(ChatMenuAction.clear, Icons.add_comment_outlined, 'New chat'),
              _item(ChatMenuAction.history, Icons.history_rounded, 'Chat history'),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<ChatMenuAction> _item(ChatMenuAction value, IconData icon, String label) => PopupMenuItem(
        value: value,
        child: Row(
          children: [
            Icon(icon, size: 20, color: HomeColors.lavender),
            const SizedBox(width: 10),
            Text(label, style: ZoeText.body),
          ],
        ),
      );
}