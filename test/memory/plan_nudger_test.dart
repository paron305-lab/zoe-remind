import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/database/models/task.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/plan_nudger.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/memory/plan_nudger_test.dart
///
/// P3 — ipapaalala ni Zoe ang balak sa chat (kinabukasan / sa araw mismo).

class _NoQwen extends IntentClassifier {
  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async => null;
}

class _NoSearch extends SearchRepository {
  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async =>
      const [];
}

/// Walang reminders / tasks (para sa "ano plano ko today?").
class _NoReminders extends ReminderRepository {
  @override
  Future<List<Reminder>> getForDay(DateTime day) async => const [];
}

class _NoTasks extends TaskRepository {
  @override
  Future<List<Task>> getAll() async => const [];
}

void main() {
  // Huwebes, Nov 26 2026, 9:00 AM.
  final now = DateTime(2026, 11, 26, 9, 0);

  Plan plan(
    int id,
    String text,
    String due, {
    PlanStatus status = PlanStatus.pending,
    DateTime? created,
    String? time,
    DateTime? nudgedAt,
  }) =>
      Plan(
        id: id,
        text: text,
        dueDate: due,
        dueTime: time,
        status: status,
        createdAt: created ?? DateTime(2026, 11, 25, 20, 0),
        nudgedAt: nudgedAt,
      );

  group('pick', () {
    test('sinabi kahapon, para ngayon → today', () {
      final b = PlanNudger.pick([plan(1, 'Gusto ko puntahan yung store', '2026-11-26')], now);
      expect(b.nudges.single.kind, NudgeKind.today);
      expect(b.more, 0);
    });

    test('para bukas pa → wala pa', () {
      expect(PlanNudger.pick([plan(1, 'A', '2026-11-27')], now).isEmpty, isTrue);
    });

    test('ngayong araw lang sinabi ("mamaya") → pagkalipas lang ng 3 oras', () {
      final p = plan(1, 'Pupunta ako sa mall', '2026-11-26', created: DateTime(2026, 11, 26, 8, 0));
      expect(PlanNudger.pick([p], now).isEmpty, isTrue); // 1 oras pa lang
      final later = DateTime(2026, 11, 26, 11, 30);
      expect(PlanNudger.pick([p], later).nudges.single.kind, NudgeKind.today);
    });

    test('lumipas ang araw na walang chat → "Kahapon sana" (isang beses)', () {
      final b = PlanNudger.pick([plan(1, 'A', '2026-11-25', created: DateTime(2026, 11, 24))], now);
      expect(b.nudges.single.kind, NudgeKind.late);
    });

    test('mas luma pa sa kahapon → tahimik', () {
      expect(PlanNudger.pick([plan(1, 'A', '2026-11-24', created: DateTime(2026, 11, 23))], now).isEmpty,
          isTrue);
    });

    test('naipaalala na / tapos / binura / ginawang reminder → hindi na', () {
      for (final s in [PlanStatus.nudged, PlanStatus.done, PlanStatus.dismissed, PlanStatus.converted]) {
        expect(PlanNudger.pick([plan(1, 'A', '2026-11-26', status: s)], now).isEmpty, isTrue, reason: '$s');
      }
    });

    test('"Mamaya" → isang beses pa pagkalipas ng 3 oras', () {
      final p = plan(1, 'A', '2026-11-26',
          status: PlanStatus.snoozed, nudgedAt: DateTime(2026, 11, 26, 8, 0));
      expect(PlanNudger.pick([p], now).isEmpty, isTrue);
      expect(PlanNudger.pick([p], DateTime(2026, 11, 26, 11, 0)).nudges.single.kind, NudgeKind.again);
    });

    test('hanggang 2 bawat pagbukas; ngayong araw muna (ayon sa oras), saka "kahapon sana"', () {
      final b = PlanNudger.pick([
        plan(1, 'Kahapon', '2026-11-25', created: DateTime(2026, 11, 24)),
        plan(2, 'Walang oras', '2026-11-26'),
        plan(3, 'Alas 6', '2026-11-26', time: '18:00'),
        plan(4, 'Alas 10', '2026-11-26', time: '10:00'),
      ], now);
      expect(b.nudges.map((n) => n.plan.text), ['Alas 10', 'Alas 6']);
      expect(b.more, 2);
    });
  });

  group('ago', () {
    test('Tagalog / English', () {
      expect(PlanNudger.ago(DateTime(2026, 11, 26, 7), now, english: false), 'kanina');
      expect(PlanNudger.ago(DateTime(2026, 11, 25, 20), now, english: false), 'kahapon');
      expect(PlanNudger.ago(DateTime(2026, 11, 23), now, english: false), 'noong Lunes');
      expect(PlanNudger.ago(DateTime(2026, 11, 25), now, english: true), 'yesterday');
      expect(PlanNudger.ago(DateTime(2026, 11, 23), now, english: true), 'on Monday');
      expect(PlanNudger.ago(DateTime(2026, 11, 10), now, english: true), 'on Nov 10');
    });
  });

  group('brain', () {
    ChatPreviewBrain brain({List<Plan> plans = const []}) => ChatPreviewBrain(
          reminders: _NoReminders(),
          tasks: _NoTasks(),
          retriever: Retriever(repo: _NoSearch(), clock: () => now),
          memoryOn: () async => true,
          classifier: _NoQwen(),
          mood: () => MoodState.content,
          onMoodEvent: (_) {},
          onTone: (_) {},
          weekNote: (_) async => null,
          clock: () => now,
          activeAlarms: () async => const {},
          profile: () async => throw StateError('walang DB'),
          memories: () async => const [],
          plansOn: (day) async => [
            for (final p in plans)
              if (p.dueDate == '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
                  '${'${day.day}'.padLeft(2, '0')}')
                p,
          ],
        );

    test('nudgeEntries: "Uy, kahapon sabi mo: “…”" + Oo / Mamaya / Hindi na', () {
      final b = PlanNudger.pick([plan(7, 'Gusto ko puntahan yung store', '2026-11-26')], now);
      final out = brain().nudgeEntries(b, ZoeLanguage.tagalog);
      final c = out.single as ClarifyEntry;
      expect(c.planNudge, isTrue);
      expect(c.planId, 7);
      expect(c.question, contains('kahapon'));
      expect(c.question, contains('“Gusto ko puntahan yung store”'));
      expect(c.chips.map((x) => x.plan), [PlanAction.yes, PlanAction.later, PlanAction.no]);
    });

    test('nudgeEntries: "Kahapon sana…" → Oo / Hindi lang', () {
      final b = PlanNudger.pick([plan(1, 'Mag-grocery ako', '2026-11-25', created: DateTime(2026, 11, 24))], now);
      final c = brain().nudgeEntries(b, ZoeLanguage.tagalog).single as ClarifyEntry;
      expect(c.question, startsWith('Kahapon sana'));
      expect(c.chips.map((x) => x.plan), [PlanAction.yes, PlanAction.no]);
    });

    test('nudgeEntries: may sobra → "May 2 pang plans…"', () {
      final b = PlanNudger.pick([
        for (var i = 1; i <= 4; i++) plan(i, 'Plan $i', '2026-11-26'),
      ], now);
      final out = brain().nudgeEntries(b, ZoeLanguage.both);
      expect(out.whereType<ClarifyEntry>(), hasLength(2));
      expect((out.last as TextEntry).text, contains('2'));
    });

    test('"ano plano ko today?" → kasama ang balak', () async {
      final reply = await brain(plans: [plan(1, 'Gusto ko puntahan yung bagong store', '2026-11-26')])
          .reply('ano plano ko today?', ZoeLanguage.tagalog);
      final a = reply.single as AnswerEntry;
      expect(a.text, contains('Puntahan yung bagong store'));
      expect(a.rows.last.label, '1 plan · Gusto ko puntahan yung bagong store');
    });
  });
}