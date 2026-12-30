import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Z2 — "Report this reply" (bottom sheet, sa loob ng app).
///
///   Why?  Offensive · Wrong / made up · Unsafe · Other
///   Note (optional, ≤ 500 letra)
///   "Only this will be sent:" tanong mo + sagot ni Zoe
///   [Send report]  [Never mind]
///
/// Returns: [ReportOutcome.sent] / [ReportOutcome.queued] / [ReportOutcome.limit]
/// kapag "Send"; [ReportOutcome.notSent] kapag "Never mind" o isinara.
/// Pagkatapos ng Send, ang screen ang nagtatago ng sagot (→ script line).
Future<ReportOutcome> showReportSheet(
  BuildContext context, {
  required AiReply ai,
  required String reply,
  ReportService? service,
}) async {
  final outcome = await showZoeSheet<ReportOutcome>(
    context,
    title: 'Report this reply',
    message: 'Thanks. This helps make Zoe safer.',
    builder: (_) => _ReportSheet(ai: ai, reply: reply, service: service ?? ReportService.instance),
  );
  return outcome ?? ReportOutcome.notSent;
}

class _ReportSheet extends StatefulWidget {
  final AiReply ai;
  final String reply;
  final ReportService service;

  const _ReportSheet({required this.ai, required this.reply, required this.service});

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _note = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  AiReport get _report => AiReport(
        reason: _reason ?? ReportReason.other,
        note: _note.text,
        userMessage: widget.ai.userMessage,
        zoeReply: widget.reply,
        model: widget.ai.model,
        lang: widget.ai.lang,
      );

  Future<void> _send() async {
    if (_reason == null || _sending) return;
    setState(() => _sending = true);
    final outcome = await widget.service.submit(_report, agreed: true);
    if (mounted) Navigator.pop(context, outcome);
  }

  Future<void> _cancel() async {
    // Hindi pumayag → walang ipinapadala (agreed: false).
    final outcome = await widget.service.submit(_report, agreed: false);
    if (mounted) Navigator.pop(context, outcome);
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Why?', style: ZoeText.label),
          Wrap(
            spacing: 8,
            children: [
              for (final r in ReportReason.values)
                ZoeChip(
                  dense: true,
                  label: r.en,
                  selected: _reason == r,
                  onTap: _sending ? null : () => setState(() => _reason = r),
                ),
            ],
          ),
          const ZoeFieldLabel('Note (optional)', top: 8),
          ZoeField(
            controller: _note,
            enabled: !_sending,
            maxLength: ReportService.maxNote,
            minLines: 2,
            maxLines: 4,
            hint: 'What was wrong?',
          ),
          const ZoeFieldLabel('Only this will be sent'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: ZoeBox.tint(ChatColors.detailFill),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('You', style: ChatText.pill),
                Text(widget.ai.userMessage, style: ChatText.bubble),
                const SizedBox(height: 8),
                Text('Zoe', style: ChatText.pill),
                Text(widget.reply, style: ChatText.bubble),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text('No name, no other chats, no memories or notes.', style: ZoeText.caption),
          const SizedBox(height: 16),
          ZoeButton(label: 'Send report', loading: _sending, onTap: _reason == null ? null : _send),
          const SizedBox(height: 4),
          ZoeButton(label: 'Never mind', kind: ZoeButtonKind.text, onTap: _sending ? null : _cancel),
        ],
      );
}