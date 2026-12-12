import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/settings/widgets/hope_preview_format.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H3d — teksto ng card sa Developer › 20 Flow preview.
void main() {
  final now = DateTime(2026, 12, 12, 14, 30);
  const hope = HopeCard(topic: 'overwhelmed', action: 'task', item: 'thesis');

  group('time', () {
    test('12-hour na may AM / PM', () {
      expect(HopePreviewFormat.time(const TimeOfDay(hour: 21, minute: 0)), '9:00 PM');
      expect(HopePreviewFormat.time(const TimeOfDay(hour: 0, minute: 5)), '12:05 AM');
      expect(HopePreviewFormat.time(const TimeOfDay(hour: 12, minute: 30)), '12:30 PM');
      expect(HopePreviewFormat.time(const TimeOfDay(hour: 8, minute: 0)), '8:00 AM');
    });
  });

  group('day', () {
    test('ngayon / bukas / kahapon / petsa', () {
      expect(HopePreviewFormat.day(DateTime(2026, 12, 12), now), 'ngayon');
      expect(HopePreviewFormat.day(DateTime(2026, 12, 13), now), 'bukas');
      expect(HopePreviewFormat.day(DateTime(2026, 12, 11), now), 'kahapon');
      expect(HopePreviewFormat.day(DateTime(2026, 12, 25), now), '12/25');
    });
  });

  group('card', () {
    test('reminder na may araw at oras', () {
      final c = ConfirmEntry.reminder(
        ReminderDraft(title: 'Pahinga na 💜', date: DateTime(2026, 12, 12), time: const TimeOfDay(hour: 21, minute: 0)),
        hope: hope,
      );
      expect(HopePreviewFormat.card(c, now: now), '⏰ Reminder: Pahinga na 💜 · ngayon 9:00 PM');
    });

    test('reminder na walang oras', () {
      final c = ConfirmEntry.reminder(const ReminderDraft(title: 'Unahin: report'), hope: hope);
      expect(HopePreviewFormat.card(c, now: now), '⏰ Reminder: Unahin: report · (walang oras)');
    });

    test('task ngayong araw', () {
      final c = ConfirmEntry.task(TaskDraft(title: 'Thesis', date: DateTime(2026, 12, 12)), hope: hope);
      expect(HopePreviewFormat.card(c, now: now), '✅ Task: Thesis · ngayon');
    });

    test('steps: template at ✨ inayos ni Zoe', () {
      final c = ConfirmEntry.steps(
        const StepsDraft(item: 'report', steps: ['Buksan ang file', 'Isulat ang title', 'Isang talata'], kind: 'work'),
        hope: hope,
      );
      expect(HopePreviewFormat.card(c, now: now),
          '🪜 Steps (report · work): 1) Buksan ang file  2) Isulat ang title  3) Isang talata');
      c.steps = c.steps!.copyWith(steps: ['A', 'B', 'C'], fromZoe: true);
      expect(HopePreviewFormat.card(c, now: now), '🪜 Steps (report · work · ✨ inayos ni Zoe): 1) A  2) B  3) C');
    });

    test('panalo (memory)', () {
      final c = ConfirmEntry.memory(
        const MemoryDraft(content: 'na-submit ko yung report', kind: FactKind.win),
        hope: hope,
      );
      expect(HopePreviewFormat.card(c, now: now), '🏆 Panalo: na-submit ko yung report');
    });
  });

  group('raw', () {
    test('isang linya at pinaikli', () {
      expect(HopePreviewFormat.raw('a\n\n b   c'), 'a b c');
      final long = 'x' * 200;
      final out = HopePreviewFormat.raw(long);
      expect(out.length, 161);
      expect(out.endsWith('…'), isTrue);
    });
  });
}