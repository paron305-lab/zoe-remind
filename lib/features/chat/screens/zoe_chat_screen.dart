import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/features/chat/controllers/zoe_chat_controller.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/answer_card.dart';
import 'package:zoe_remind/features/chat/widgets/chat_bubbles.dart';
import 'package:zoe_remind/features/chat/widgets/chat_header.dart';
import 'package:zoe_remind/features/chat/widgets/chat_input_bar.dart';
import 'package:zoe_remind/features/chat/widgets/chat_states.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/chat/widgets/confirm_card.dart';
import 'package:zoe_remind/features/chat/widgets/knowledge_card.dart';
import 'package:zoe_remind/features/chat/widgets/report_sheet.dart';
import 'package:zoe_remind/features/chat/widgets/steps_sheet.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/services/reminder_permissions.dart';
import 'package:zoe_remind/features/settings/brain_download_flow.dart';
import 'package:zoe_remind/memory/example_bank.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Zoe Chat tab.
///
/// Ang logic ay nasa ZoeChatController; mga widget lang dito.
/// English ang lahat ng UI; ang mga bubble ni Zoe ay sumusunod sa wika ng user.
class ZoeChatScreen extends StatefulWidget {
  const ZoeChatScreen({super.key});

  @override
  State<ZoeChatScreen> createState() => _ZoeChatScreenState();
}

class _ZoeChatScreenState extends State<ZoeChatScreen> {
  final _chat = ZoeChatController();
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _chat.addListener(_refresh);
    _chat.init();
    _loadBrainSize();
    // Z1b: ihanda ang pag-unawa (load + vector ng bagong notes) habang
    // nagta-type pa ang user, para mabilis ang unang tanong.
    EmbedService.instance.syncSoon(delay: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _chat.removeListener(_refresh);
    _chat.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  // ───────────────────────── Actions ─────────────────────────

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    // "oo" / "sige" sa card → na-accept na; i-check ang alarm permissions.
    final accepted = await _chat.send(text);
    if (accepted != null) await _afterSave(accepted);
    // R5: "buksan mo" pagkatapos ng sagot → buksan ang note / reminder / task.
    final open = _chat.takeOpenRoute();
    if (open != null && mounted) await context.push(open);
  }

  /// "Remind me…" → ilagay sa input. Buong tanong → i-send agad.
  void _suggestion(String s) {
    if (s.endsWith('…')) {
      _input.text = s.substring(0, s.length - 1);
      _input.selection = TextSelection.collapsed(offset: _input.text.length);
      _focus.requestFocus();
    } else {
      _chat.send(s, typed: false);
    }
  }

  Future<void> _edit(ConfirmEntry e) async {
    switch (e.kind) {
      case DraftKind.reminder:
        final id = await context.push<Object?>('/reminders/new', extra: e.reminder);
        if (id is int) await _chat.savedFromEditor(e, id);
      case DraftKind.task:
        final id = await context.push<Object?>('/tasks/new', extra: e.task);
        if (id is int) await _chat.savedFromEditor(e, id);
      case DraftKind.note:
        final draft = await showNoteDraftSheet(context, e.note!);
        if (draft != null) _chat.updateNote(e, draft);
      case DraftKind.memory:
        final draft = await showNoteDraftSheet(
          context,
          NoteDraft(content: e.memory!.content),
          memory: true,
        );
        if (draft != null) {
          // H3b: panatilihin ang kind (🏆 panalo).
          _chat.updateMemory(e, MemoryDraft(content: draft.content, kind: e.memory!.kind));
        }
      case DraftKind.steps:
        // H3b: 3 hakbang (bottom sheet) — pending pa rin, Accept pa rin.
        final draft = await showStepsDraftSheet(context, e.steps!);
        if (draft != null) _chat.updateSteps(e, draft);
    }
  }

  Future<void> _accept(ConfirmEntry e) async {
    final saved = await _chat.accept(e);
    if (saved) await _afterSave(e);
  }

  /// Na-save ang card (Accept o "oo"). Reminder → i-check ang permissions.
  Future<void> _afterSave(ConfirmEntry e) async {
    if (!mounted) return;
    // May kulang na permission → hindi tutunog ang alarm. Ipakita ang Setup.
    if (e.kind == DraftKind.reminder && await ReminderPermissions.instance.shouldPrompt()) {
      if (mounted) await context.push('/reminders/setup');
    }
  }

  void _view(ConfirmEntry e) {
    switch (e.kind) {
      case DraftKind.reminder:
        context.go('/home');
      case DraftKind.task:
        context.go('/tasks');
      case DraftKind.note:
        if (e.savedId != null) context.push('/notes/edit/${e.savedId}');
      case DraftKind.memory:
        break; // auto-save na ang memory (walang card / listahan)
      case DraftKind.steps:
        context.go('/tasks'); // H3b: 3 task ngayong araw
    }
  }

  Future<void> _chip(ClarifyEntry c, ClarifyChip chip) async {
    // [⏰ Reminder] [✅ Task] [📝 Note] [💜 Tandaan] [✖ Wala]
    if (!chip.isTime) {
      await _chat.pickKind(c, chip);
      return;
    }
    var time = chip.time;
    if (time == null) {
      final next = DateTime.now().add(const Duration(hours: 1));
      time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: next.hour, minute: 0),
      );
    }
    if (time != null) await _chat.pickTime(c, time);
  }

  /// Z2: "⋯" / long-press sa sariling sagot ni Zoe → report sheet.
  /// Ipinadala (o naka-queue) → itinatago ang sagot → script line.
  Future<void> _report(TextEntry t) async {
    final ai = t.ai;
    if (ai == null) return;
    final outcome = await showReportSheet(context, ai: ai, reply: t.text);
    if (!mounted) return;
    switch (outcome) {
      case ReportOutcome.sent:
      case ReportOutcome.queued:
        _chat.hideAiReply(t);
        ZoeSnack.show(
          context,
          outcome == ReportOutcome.sent
              ? 'Thanks! Report sent 💜'
              : "Thanks! I'll send it when you're online 💜",
        );
      case ReportOutcome.limit:
        ZoeSnack.show(
          context,
          'Too many reports today. Try again tomorrow.',
          error: true,
        );
      case ReportOutcome.notSent:
        break;
    }
  }

  /// H6b: "⋯" sa sagot ng Zoe Knowledge → report sheet (tanong + sagot +
  /// id ng entry @ bersiyon ng db). Nananatili ang card (galing sa db ang
  /// text); nawawala lang ang ⋯.
  Future<void> _reportKnowledge(KnowledgeAnswerEntry k) async {
    final outcome = await showReportSheet(context, ai: k.report, reply: k.text);
    if (!mounted) return;
    switch (outcome) {
      case ReportOutcome.sent:
      case ReportOutcome.queued:
        setState(() => k.reported = true);
        ZoeSnack.show(
          context,
          outcome == ReportOutcome.sent
              ? 'Thanks! I\'ll check this answer 💜'
              : "Thanks! I'll send it when you're online 💜",
        );
      case ReportOutcome.limit:
        ZoeSnack.show(
          context,
          'Too many reports today. Try again tomorrow.',
          error: true,
        );
      case ReportOutcome.notSent:
        break;
    }
  }

  /// Z3: 👍 / 👎 sa sariling sagot ni Zoe → example bank. Maikling snack
  /// lang kapag may dapat malaman ang user (na-save, OFF ang memory…).
  Future<void> _rate(TextEntry t, int value) async {
    final wasSame = t.ai?.feedback == value;
    final r = await _chat.rateAiReply(t, value);
    if (!mounted || r == null || wasSame) return;
    final msg = switch (r) {
      RateResult.saved => "Thanks! I'll reply more like this 💜",
      RateResult.removed => "Got it — I'll avoid replies like that.",
      RateResult.off => 'Long-term memory is OFF, so I can\'t learn from this.',
      RateResult.skipped => null,
      RateResult.failed => "Sorry, I couldn't save that.",
    };
    if (msg != null) ZoeSnack.show(context, msg, error: r == RateResult.failed);
  }

  /// H5e: 👍 / 👎 sa linya ni Zoe (Lite din). Pinindot ulit = binawi → walang snack.
  Future<void> _rateLine(TextEntry t, int value) async {
    final undo = t.line?.feedback == value;
    final r = await _chat.rateLine(t, value);
    if (!mounted || r == null || (undo && r == RateResult.removed)) return;
    final msg = switch (r) {
      RateResult.saved => "Thanks! I'm glad you liked that 💜",
      RateResult.removed => "Okay, I won't say that line again.",
      RateResult.off => 'Long-term memory is OFF, so I can\'t learn from this.',
      RateResult.skipped => null,
      RateResult.failed => "Sorry, I couldn't save that.",
    };
    if (msg != null) ZoeSnack.show(context, msg, error: r == RateResult.failed);
  }

  /// Laki ng Zoe Lite (Qwen + e5), para sa banner.
  String _brainSize = BrainBundle.size(BrainBundle.fallbackLiteBytes);

  Future<void> _loadBrainSize() async {
    final files = BrainBundle.files(ModelTier.lite, understands: await BrainBundle.understands());
    if (mounted) setState(() => _brainSize = BrainBundle.size(BrainBundle.total(files)));
  }

  Future<void> _downloadBrain() => BrainDownloadFlow.start(context, ModelTier.lite);

  void _menu(ChatMenuAction action) {
    switch (action) {
      case ChatMenuAction.clear:
        _chat.clearChat();
      case ChatMenuAction.history:
        context.push('/settings/chat-history');
    }
  }

  // ───────────────────────── UI ─────────────────────────

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 5 || h >= 18) return 'Good evening';
    return h < 12 ? 'Good morning' : 'Good afternoon';
  }

  @override
  Widget build(BuildContext context) {
    final chat = _chat;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (ZoeTheme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Container(
        decoration: BoxDecoration(gradient: ChatColors.background),
        child: Column(
          children: [
            ChatHeader(
              status: chat.status,
              onMenu: _menu,
            ),
            if (chat.status == ZoeChatStatus.downloading)
              ChatBanner(
                text: "Downloading Zoe's brain · ${chat.downloadPercent}%",
                caption: 'You can keep using the app.',
                progress: chat.downloadPercent > 0 ? chat.downloadPercent / 100 : -1,
              )
            else if (chat.status == ZoeChatStatus.notDownloaded && !chat.loading)
              ChatBanner(
                text: "Zoe's brain isn't downloaded yet",
                caption: '$_brainSize · Wi-Fi recommended',
                actionLabel: 'Download',
                onAction: _downloadBrain,
              ),
            Expanded(child: _body()),
            if (chat.canChat && !chat.loading) ...[
              // Kahit may bati na si Zoe: mga halimbawa hangga't walang sinasabi ang user.
              if (chat.showSuggestions) ...[
                SuggestionRow(items: ZoeChatController.suggestions, onTap: _suggestion),
                const SizedBox(height: 4),
              ],
              ChatInputBar(
                controller: _input,
                focusNode: _focus,
                hint: ZoeChatController.inputHint,
                enabled: chat.canChat,
                busy: chat.thinking,
                maxLength: ZoeChatController.maxInput,
                onSend: _send,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _body() {
    final chat = _chat;
    if (chat.loading) {
      return Center(child: CircularProgressIndicator(color: HomeColors.lavender));
    }
    if (chat.isEmpty) {
      return ChatWelcome(
        name: chat.userName,
        greeting: _greeting,
      );
    }

    final items = chat.entries;
    // reverse: true → laging nasa baba ang bagong message (kahit bukas ang keyboard).
    return ListView.builder(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final entry = items[items.length - 1 - i];
        return KeyedSubtree(key: ValueKey(entry.id), child: _entry(entry));
      },
    );
  }

  Widget _entry(ChatEntry entry) => switch (entry) {
        TextEntry t when !t.fromZoe => UserBubble(t.text),
        // H5e: linya ng zoe_hope.db → 👍 / 👎 (walang ⋯; hindi ito sagot ng AI).
        TextEntry t when _chat.canRateLine(t) => ZoeBubble(
            text: t.text,
            footnote: t.footnote,
            onLike: () => _rateLine(t, 1),
            onDislike: () => _rateLine(t, -1),
            feedback: t.line!.feedback,
          ),
        TextEntry t => ZoeBubble(
            text: t.text,
            footnote: t.footnote,
            onReport: t.ai == null ? null : () => _report(t),
            onLike: t.ai == null ? null : () => _rate(t, 1),
            onDislike: t.ai == null ? null : () => _rate(t, -1),
            feedback: t.ai?.feedback ?? 0,
          ),
        InfoEntry i => InfoPill(i.text),
        TypingEntry() => const TypingBubble(),
        ConfirmEntry c => ConfirmCard(
            entry: c,
            onEdit: () => _edit(c),
            onCancel: () => _chat.cancel(c),
            onAccept: () => _accept(c),
            onView: () => _view(c),
          ),
        ClarifyEntry c => ClarifyBubble(entry: c, onChip: (chip) => _chip(c, chip)),
        AnswerEntry a => AnswerCard(entry: a),
        KnowledgeAnswerEntry k => KnowledgeCard(entry: k, onReport: () => _reportKnowledge(k)),
        ErrorEntry err => ErrorBubble(entry: err, onRetry: () => _chat.retry(err)),
      };
}