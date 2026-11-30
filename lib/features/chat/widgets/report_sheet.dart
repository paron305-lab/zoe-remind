import 'package:flutter/material.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/chat/widgets/chat_styles.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/reminders/widgets/new_reminder_widgets.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Z2 — "I-report ang sagot na ito" (bottom sheet, sa loob ng app).
///
///   Dahilan: Nakakasakit · Mali / imbento · Hindi ligtas · Iba pa
///   Sulat (optional, ≤ 500 letra)
///   "Ito lang ang ipapadala:" tanong mo + sagot ni Zoe
///   [Huwag na]  [Ipadala]
///
/// Returns: [ReportOutcome.sent] / [ReportOutcome.queued] / [ReportOutcome.limit]
/// kapag "Ipadala"; [ReportOutcome.notSent] kapag "Huwag na" o isinara.
/// Pagkatapos ng Ipadala, ang screen ang nagtatago ng sagot (→ script line).
Future<ReportOutcome> showReportSheet(
  BuildContext context, {
  required AiReply ai,
  required String reply,
  required bool english,
  ReportService? service,
}) async {
  final outcome = await showModalBottomSheet<ReportOutcome>(
    context: context,
    isScrollControlled: true,
    backgroundColor: HomeColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _ReportSheet(
      ai: ai,
      reply: reply,
      english: english,
      service: service ?? ReportService.instance,
    ),
  );
  return outcome ?? ReportOutcome.notSent;
}

class _ReportSheet extends StatefulWidget {
  final AiReply ai;
  final String reply;
  final bool english;
  final ReportService service;

  const _ReportSheet({
    required this.ai,
    required this.reply,
    required this.english,
    required this.service,
  });

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _note = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;

  String _t(String en, String tl) => widget.english ? en : tl;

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
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_t('Report this reply', 'I-report ang sagot na ito'),
                  style: ReminderText.screenTitle),
              const SizedBox(height: 6),
              Text(
                _t('Thanks — this helps make Zoe safer.',
                    'Salamat — nakakatulong ito para mas ligtas si Zoe.'),
                style: ChatText.footnote,
              ),
              FieldLabel(_t('Why?', 'Bakit?')),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in ReportReason.values)
                    ChoiceChip(
                      label: Text(widget.english ? r.en : r.tl, style: ChatText.chip),
                      selected: _reason == r,
                      selectedColor: HomeColors.lavenderLight,
                      backgroundColor: ChatColors.surface,
                      side: BorderSide(color: ChatColors.chipBorder, width: 1.5),
                      shape: const StadiumBorder(),
                      onSelected: _sending ? null : (_) => setState(() => _reason = r),
                    ),
                ],
              ),
              FieldLabel(_t('Note (optional)', 'Sulat (optional)')),
              TextField(
                controller: _note,
                enabled: !_sending,
                maxLength: ReportService.maxNote,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: ChatText.input,
                cursorColor: HomeColors.lavender,
                decoration: InputDecoration(
                  hintText: _t('What was wrong?', 'Ano ang mali?'),
                  hintStyle: ChatText.inputHint,
                  filled: true,
                  fillColor: HomeColors.fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(_t('Only this will be sent:', 'Ito lang ang ipapadala:'),
                  style: ChatText.cardMeta),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ChatColors.detailFill,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_t('You', 'Ikaw'), style: ChatText.pill),
                    Text(widget.ai.userMessage, style: ChatText.bubble),
                    const SizedBox(height: 8),
                    Text('Zoe', style: ChatText.pill),
                    Text(widget.reply, style: ChatText.bubble),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _t('No name, no other chats, no memories or notes.',
                    'Walang pangalan, ibang chat, memory o note na kasama.'),
                style: ChatText.footnote,
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: _t('Send', 'Ipadala'),
                loading: _sending,
                onTap: _reason == null ? null : _send,
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  onPressed: _sending ? null : _cancel,
                  child: Text(
                    _t('Never mind', 'Huwag na'),
                    style: ChatText.button.copyWith(color: HomeColors.inkSoft),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}