import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/plan_chat_test.dart
///
/// P2: balak + kailan sa usapan → ClarifyEntry na may PlanDraft (ang
/// controller ang nagse-save) + [⏰ Gawing reminder] [✅ Gawing task] [✖ Huwag na].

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

void main() {
  // Miyerkules, Nov 25 2026, 10:00 AM.
  final now = DateTime(2026, 11, 25, 10, 0);

  ChatPreviewBrain brain({bool memoryOn = true}) => ChatPreviewBrain(
        retriever: Retriever(repo: _NoSearch(), clock: () => now),
        memoryOn: () async => memoryOn,
        classifier: _NoQwen(),
        mood: () => MoodState.content,
        onMoodEvent: (_) {},
        onTone: (_) {},
        weekNote: (_) async => null,
        clock: () => now,
        activeAlarms: () async => const {},
        profile: () async => throw StateError('walang DB'),
        memories: () async => const [],
      );

  test('kuwento + "gusto ko puntahan yun bukas" → plan entry', () async {
    final reply = await brain().reply(
        'alam mo zoe naglalakad ako may nakita akong bagong store, gusto ko puntahan yun bukas',
        ZoeLanguage.tagalog);
    final c = reply.single as ClarifyEntry;
    expect(c.asksPlan, isTrue);
    expect(c.planNudge, isFalse);
    expect(c.planId, isNull); // ang controller ang magbibigay
    expect(c.plan!.text, 'Naglalakad ako may nakita akong bagong store — gusto ko puntahan yun');
    expect(ZoeDate.key(c.plan!.day), '2026-11-26');
    expect(c.question, contains('bukas'));
    expect(c.chips.map((x) => x.plan),
        [PlanAction.reminder, PlanAction.task, PlanAction.undo]);
    expect(c.chips.every((x) => !x.isTime), isTrue);
  });

  test('English: "I forgot I need to do groceries tomorrow"', () async {
    final reply = await brain().reply(
        "hey zoe when I'm hungry I just grab some noodles but I forgot I need to do groceries tomorrow",
        ZoeLanguage.english);
    final c = reply.single as ClarifyEntry;
    expect(c.plan!.text, 'I need to do groceries');
    expect(c.question, contains('tomorrow'));
  });

  test('"kailangan kong magbayad ng kuryente sa Sabado" → plan (dati: tanong)', () async {
    final reply = await brain().reply('kailangan kong magbayad ng kuryente sa Sabado', ZoeLanguage.tagalog);
    final c = reply.single as ClarifyEntry;
    expect(c.asksPlan, isTrue);
    expect(c.asksKind, isFalse);
    expect(c.question, contains('sa Sabado'));
  });

  test('OFF ang long-term memory → gaya ng dati ("Reminder ba \'to, task, o note?")', () async {
    final reply =
        await brain(memoryOn: false).reply('kailangan kong magbayad ng kuryente sa Sabado', ZoeLanguage.tagalog);
    final c = reply.single as ClarifyEntry;
    expect(c.asksPlan, isFalse);
    expect(c.asksKind, isTrue);
  });

  test('tanong / walang kailan → hindi plan', () async {
    for (final q in ['kailangan ko bang pumunta bukas?', 'gusto ko subukan yung ramen dun someday']) {
      final reply = await brain().reply(q, ZoeLanguage.tagalog);
      expect(reply.whereType<ClarifyEntry>().where((c) => c.asksPlan), isEmpty, reason: q);
    }
  });

  test('"remind me tomorrow at 7pm to buy milk" → reminder card pa rin', () async {
    final reply = await brain().reply('remind me tomorrow at 7pm to buy milk', ZoeLanguage.english);
    expect((reply.single as ConfirmEntry).kind, DraftKind.reminder);
  });

  group('afterPlan', () {
    final p = PlanDraft(text: 'Kailangan kong magbayad ng kuryente', day: DateTime(2026, 11, 28));

    test('⏰ Gawing reminder (walang oras) → "Anong oras?" na may petsa na', () {
      final out = brain().afterPlan(PlanAction.reminder, p, ZoeLanguage.tagalog);
      final c = out.single as ClarifyEntry;
      expect(c.reminder!.title, 'Magbayad ng kuryente');
      expect(ZoeDate.key(c.reminder!.date!), '2026-11-28');
      expect(c.chips.first.isTime, isTrue);
    });

    test('⏰ Gawing reminder (may oras) → reminder card', () {
      final timed = PlanDraft(
          text: 'Gusto kong mag-gym', day: DateTime(2026, 11, 26), time: const TimeOfDay(hour: 18, minute: 0));
      final out = brain().afterPlan(PlanAction.reminder, timed, ZoeLanguage.tagalog);
      final card = out.single as ConfirmEntry;
      expect(card.kind, DraftKind.reminder);
      expect(card.reminder!.title, 'Mag-gym');
    });

    test('✅ Gawing task → task card', () {
      final out = brain().afterPlan(PlanAction.task, p, ZoeLanguage.tagalog);
      final card = out.single as ConfirmEntry;
      expect(card.kind, DraftKind.task);
      expect(card.task!.title, 'Magbayad ng kuryente');
      expect(ZoeDate.key(card.task!.date!), '2026-11-28');
    });

    test('✖ Huwag na / Oo / Mamaya / Hindi na → linya', () {
      for (final (a, s) in [
        (PlanAction.undo, ZoeSituation.planUndo),
        (PlanAction.yes, ZoeSituation.planYes),
        (PlanAction.later, ZoeSituation.planLater),
        (PlanAction.no, ZoeSituation.planNo),
      ]) {
        final out = brain().afterPlan(a, p, ZoeLanguage.tagalog);
        expect(ZoeLines.optionsFor(ZoeLanguage.tagalog, s), contains((out.single as TextEntry).text));
      }
    });
  });
}