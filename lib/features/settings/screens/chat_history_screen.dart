import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_empty_state.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/chat_message.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/features/chat/widgets/chat_bubbles.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Settings › Privacy & Memory › Chat history.
/// Listahan ng usapan kay Zoe (pinakabago sa taas) + Clear all.
/// Route: /settings/chat-history
class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  final _repo = ChatHistoryRepository();
  List<ChatConversation> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ChatHistoryRepository.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    ChatHistoryRepository.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = await _repo.conversations();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Loading chat history failed: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _clearAll() async {
    final ok = await showZoeConfirm(
      context,
      title: 'Clear chat history?',
      message: "All your chats with Zoe will be deleted. This can't be undone.",
      confirm: 'Clear',
      danger: true,
    );
    if (!ok) return;
    try {
      await _repo.clearAll();
      if (mounted) ZoeSnack.show(context, 'Chat history cleared');
    } catch (e) {
      if (mounted) ZoeSnack.show(context, "Couldn't clear the chat history.", error: true);
    }
  }

  Future<void> _delete(ChatConversation c) async {
    final ok = await showZoeConfirm(
      context,
      title: 'Delete this chat?',
      message: '"${c.title}" will be deleted. This can\'t be undone.',
      confirm: 'Delete',
      danger: true,
    );
    if (!ok) return;
    try {
      await _repo.deleteConversation(c.id);
      if (mounted) ZoeSnack.show(context, 'Chat deleted');
    } catch (e) {
      if (mounted) ZoeSnack.show(context, "Couldn't delete the chat.", error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SubScreen(
      title: 'Chat history',
      actions: [
        if (_items.isNotEmpty)
          ZoeLink('Clear all', onTap: _clearAll),
      ],
      child: _loading
          ? Center(child: CircularProgressIndicator(color: HomeColors.lavender))
          : _items.isEmpty
              ? const Center(
                  child: SingleChildScrollView(
                    child: ZoeEmptyState(
                      top: 0,
                      title: 'No chats yet',
                      body: 'Your chats with Zoe show up here. They stay on this phone.',
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 4, ZoeSpace.screen, 32),
                  children: [
                    ZoeCardList(
                      children: [
                        for (final c in _items)
                          Semantics(
                            hint: 'Press and hold to delete',
                            child: ZoeRow(
                              title: c.title,
                              maxTitleLines: 1,
                              captionWidget: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (c.lastMessage.isNotEmpty)
                                    Text(
                                      c.lastMessage,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: ZoeText.label.copyWith(
                                          fontWeight: FontWeight.w400, color: HomeColors.inkSoft),
                                    ),
                                  const SizedBox(height: 4),
                                  Text('${_messages(c.messageCount)} · ${relativeDay(c.updatedAt)}',
                                      style: ZoeText.caption),
                                ],
                              ),
                              trailing:
                                  Icon(Icons.chevron_right_rounded, size: 20, color: HomeColors.inkSoft),
                              onTap: () => context.push('/settings/chat-history/${c.id}'),
                              onLongPress: () => _delete(c),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Press and hold a chat to delete it.',
                        textAlign: TextAlign.center, style: ZoeText.caption),
                  ],
                ),
    );
  }

  static String _messages(int n) => n == 1 ? '1 message' : '$n messages';
}

/// Basahin ang isang usapan (read-only).
/// Route: /settings/chat-history/:id
class ChatConversationScreen extends StatefulWidget {
  final int conversationId;
  const ChatConversationScreen({super.key, required this.conversationId});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  List<ChatMessage> _messages = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final msgs = await ChatHistoryRepository().messages(widget.conversationId);
      if (!mounted) return;
      setState(() {
        _messages = msgs;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Loading conversation failed: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SubScreen(
      title: 'Chat',
      child: _loading
          ? Center(child: CircularProgressIndicator(color: HomeColors.lavender))
          : _messages.isEmpty
              ? const Center(
                  child: SingleChildScrollView(
                    child: ZoeEmptyState(top: 0, title: 'Nothing here', body: 'This chat may have been deleted.'),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 8, ZoeSpace.screen, 32),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final m = _messages[i];
                    if (!m.fromZoe) return UserBubble(m.content);
                    return Padding(
                      padding: const EdgeInsets.only(right: 48, bottom: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ZoeSurface(child: Text(m.content, style: ChatText.bubble)),
                      ),
                    );
                  },
                ),
    );
  }
}

/// ← title + laman. Para sa dalawang screen dito.
class _SubScreen extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Widget child;

  const _SubScreen({required this.title, required this.child, this.actions = const []});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: HomeColors.cream,
        body: SafeArea(
          child: Column(
            children: [
              ZoeAppBar(title: title, actions: actions),
              Expanded(child: child),
            ],
          ),
        ),
      );
}

/// "Today" / "Yesterday" / "Nov 3".
String relativeDay(DateTime t, {DateTime? now}) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  final base = '${months[t.month - 1]} ${t.day}';
  return t.year == n.year ? base : '$base, ${t.year}';
}