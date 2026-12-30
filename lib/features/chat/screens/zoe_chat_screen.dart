import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/note.dart';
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
import 'package:zoe_remind/features/reminders/widgets/new_reminder_widgets.dart';
import 'package:zoe_remind/features/settings/brain_download_flow.dart';
import 'package:zoe_remind/memory/example_bank.dart';
import 'package:zoe_remind/memory/memory_rules.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Zoe Chat tab.
///
/// UI-first: gumagana ito ngayon gamit ang ChatPreviewBrain (simple rules).
/// Kapag handa na si Qwen + Sandbox, ang controller lang ang papalitan —
/// hindi ang mga widget dito.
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
      _chat.send(s);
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
        builder: (ctx, child) => Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: Theme.of(ctx).colorScheme.copyWith(
                  primary: HomeColors.lavender,
                  onPrimary: Colors.white,
                  surface: HomeColors.card,
                  onSurface: HomeColors.ink,
                ),
          ),
          child: child!,
        ),
      );
    }
    if (time != null) await _chat.pickTime(c, time);
  }

  /// Z2: "⋯" / long-press sa sariling sagot ni Zoe → report sheet.
  /// Ipinadala (o naka-queue) → itinatago ang sagot → script line.
  Future<void> _report(TextEntry t) async {
    final ai = t.ai;
    if (ai == null) return;
    final english = _chat.language == ZoeLanguage.english;
    final outcome = await showReportSheet(context, ai: ai, reply: t.text, english: english);
    if (!mounted) return;
    switch (outcome) {
      case ReportOutcome.sent:
      case ReportOutcome.queued:
        _chat.hideAiReply(t);
        ZoeSnack.show(
          context,
          outcome == ReportOutcome.sent
              ? _chat.t('Thanks! Report sent 💜', 'Salamat! Naipadala ang report 💜')
              : _chat.t("Thanks! I'll send it when you're online 💜",
                  'Salamat! Ipapadala ko kapag may internet na 💜'),
        );
      case ReportOutcome.limit:
        ZoeSnack.show(
          context,
          _chat.t('Too many reports today. Try again tomorrow.',
              'Marami ka nang report ngayong araw. Subukan ulit bukas.'),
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
    final english = _chat.language == ZoeLanguage.english;
    final outcome = await showReportSheet(context, ai: k.report, reply: k.text, english: english);
    if (!mounted) return;
    switch (outcome) {
      case ReportOutcome.sent:
      case ReportOutcome.queued:
        setState(() => k.reported = true);
        ZoeSnack.show(
          context,
          outcome == ReportOutcome.sent
              ? _chat.t('Thanks! I\'ll check this answer 💜', 'Salamat! Susuriin ko ang sagot na ito 💜')
              : _chat.t("Thanks! I'll send it when you're online 💜",
                  'Salamat! Ipapadala ko kapag may internet na 💜'),
        );
      case ReportOutcome.limit:
        ZoeSnack.show(
          context,
          _chat.t('Too many reports today. Try again tomorrow.',
              'Marami ka nang report ngayong araw. Subukan ulit bukas.'),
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
      RateResult.saved => _chat.t("Thanks! I'll reply more like this 💜",
          'Salamat! Ganito na ang mga sagot ko 💜'),
      RateResult.removed => _chat.t("Got it — I'll avoid replies like that.",
          'Sige — iiwasan ko ang ganyang sagot.'),
      RateResult.off => _chat.t('Long-term memory is OFF, so I can\'t learn from this.',
          'Naka-OFF ang long-term memory kaya hindi ko ito matatandaan.'),
      RateResult.skipped => null,
      RateResult.failed => _chat.t("Sorry, I couldn't save that.", 'Pasensya, hindi ko na-save.'),
    };
    if (msg != null) ZoeSnack.show(context, msg, error: r == RateResult.failed);
  }

  /// H5e: 👍 / 👎 sa linya ni Zoe (Lite din). Pinindot ulit = binawi → walang snack.
  Future<void> _rateLine(TextEntry t, int value) async {
    final undo = t.line?.feedback == value;
    final r = await _chat.rateLine(t, value);
    if (!mounted || r == null || (undo && r == RateResult.removed)) return;
    final msg = switch (r) {
      RateResult.saved => _chat.t("Thanks! I'm glad you liked that 💜", 'Salamat! Buti at nagustuhan mo 💜'),
      RateResult.removed => _chat.t("Okay, I won't say that line again.", 'Sige, hindi ko na uulitin ang linyang iyan.'),
      RateResult.off => _chat.t('Long-term memory is OFF, so I can\'t learn from this.',
          'Naka-OFF ang long-term memory kaya hindi ko ito matatandaan.'),
      RateResult.skipped => null,
      RateResult.failed => _chat.t("Sorry, I couldn't save that.", 'Pasensya, hindi ko na-save.'),
    };
    if (msg != null) ZoeSnack.show(context, msg, error: r == RateResult.failed);
  }

  Future<void> _pickLanguage() async {
    final picked = await showModalBottomSheet<ZoeLanguage>(
      context: context,
      backgroundColor: HomeColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text('Zoe Chat language', style: ChatText.title),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Naiintindihan pa rin ni Zoe ang English, Tagalog, at Taglish.',
                    style: ChatText.footnote),
              ),
              for (final l in ZoeLanguage.values)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  title: Text(l.label, style: ChatText.cardTitle),
                  subtitle: Text(l.description, style: ChatText.footnote),
                  trailing: l == _chat.language
                      ? Icon(Icons.check_rounded, color: HomeColors.lavender)
                      : null,
                  onTap: () => Navigator.pop(ctx, l),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await _chat.setLanguage(picked);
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
    if (_chat.language == ZoeLanguage.english) {
      return h < 12 ? 'Good morning' : (h < 18 ? 'Good afternoon' : 'Good evening');
    }
    return h < 12 ? 'Magandang umaga' : (h < 18 ? 'Magandang hapon' : 'Magandang gabi');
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
              onLanguageTap: _pickLanguage,
              onMenu: _menu,
            ),
            if (chat.status == ZoeChatStatus.downloading)
              ChatBanner(
                icon: Icons.downloading_rounded,
                text: "Downloading Zoe's brain · ${chat.downloadPercent}%",
                color: HomeColors.sky,
                fill: HomeColors.skyLight,
                progress: true,
                value: chat.downloadPercent > 0 ? chat.downloadPercent / 100 : null,
              )
            else if (chat.status == ZoeChatStatus.notDownloaded && !chat.loading)
              ChatBanner(
                icon: Icons.psychology_alt_rounded,
                text: "Zoe's brain isn't downloaded yet.",
                caption: '$_brainSize · Wi-Fi recommended',
                color: HomeColors.sky,
                fill: HomeColors.skyLight,
                actionLabel: 'Download',
                onAction: _downloadBrain,
              ),
            Expanded(child: _body()),
            if (chat.canChat && !chat.loading) ...[
              if (chat.isEmpty) ...[
                SuggestionRow(items: chat.suggestions, onTap: _suggestion),
                const SizedBox(height: 10),
              ],
              ChatInputBar(
                controller: _input,
                focusNode: _focus,
                hint: chat.inputHint,
                enabled: chat.canChat,
                busy: chat.thinking,
                maxLength: ZoeChatController.maxInput,
                onSend: _send,
                onMic: () => ZoeSnack.show(context, 'Voice is coming in a later version 🎤'),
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
        body: chat.t(
          'Ask me to remind you, add a task, save a note, or ask what you did. '
              'Everything stays on your phone. 🔒',
          'Sabihin mo lang: remind, task, o note — o itanong kung ano ginawa mo. '
              'Lahat ng data mo ay nasa phone mo lang. 🔒',
        ),
      );
    }

    final items = chat.entries;
    // reverse: true → laging nasa baba ang bagong message (kahit bukas ang keyboard).
    return ListView.builder(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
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

/// Note card [Edit] → bottom sheet (title + content). Hindi pa nase-save.
/// [memory] = Memory card [Edit]: walang title, hanggang 300 letra.
Future<NoteDraft?> showNoteDraftSheet(BuildContext context, NoteDraft draft, {bool memory = false}) {
  return showModalBottomSheet<NoteDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: HomeColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _NoteDraftSheet(draft: draft, memory: memory),
  );
}

class _NoteDraftSheet extends StatefulWidget {
  final NoteDraft draft;
  final bool memory;
  const _NoteDraftSheet({required this.draft, this.memory = false});

  @override
  State<_NoteDraftSheet> createState() => _NoteDraftSheetState();
}

class _NoteDraftSheetState extends State<_NoteDraftSheet> {
  late final _title = TextEditingController(text: widget.draft.title);
  late final _content = TextEditingController(text: widget.draft.content);

  @override
  void initState() {
    super.initState();
    _content.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  InputDecoration _box(String hint) {
    OutlineInputBorder b(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: ReminderText.fieldHint,
      counterText: '',
      filled: true,
      fillColor: HomeColors.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      enabledBorder: b(const Color(0xFFB7ACEB), 1.5),
      focusedBorder: b(HomeColors.lavender, 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final canSave = _content.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.memory ? 'Edit memory' : 'Edit note', style: ReminderText.screenTitle),
            if (!widget.memory) ...[
              const FieldLabel('Title (optional)'),
              TextField(
                controller: _title,
                maxLength: Note.maxTitle,
                textCapitalization: TextCapitalization.sentences,
                style: ReminderText.field,
                cursorColor: HomeColors.lavender,
                decoration: _box('Untitled note'),
              ),
            ],
            FieldLabel(widget.memory ? 'What should Zoe remember?' : 'Note'),
            TextField(
              controller: _content,
              maxLength: widget.memory ? MemoryRules.maxLength : Note.maxContent,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              style: ReminderText.field.copyWith(fontWeight: FontWeight.w500),
              cursorColor: HomeColors.lavender,
              decoration: _box('Write something…'),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Done',
              onTap: canSave
                  ? () => Navigator.pop(
                        context,
                        NoteDraft(title: _title.text.trim(), content: _content.text.trim()),
                      )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}