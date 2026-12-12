import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Takbuhin:  flutter test test/hope/steps_card_test.dart
///
/// ZoeHope H3b — "Hatiin sa 3 steps" card (walang database):
///   • StepsDraft / ConfirmEntry.steps (DraftKind.steps, may HopeCard)
///   • HopeChat: template ng `steps.<kind>` → card; walang template → generic → code
///   • 3 pamagat ng task "(1/3)…(3/3)" na isine-save ng controller pagka-Accept
void main() {
  group('StepsDraft / ConfirmEntry.steps', () {
    const draft = StepsDraft(item: 'report', steps: ['Buksan ang file', 'Isulat ang title', 'Gawin ang intro'], kind: 'work');

    test('kind = steps, may hope tag, pending', () {
      final e = ConfirmEntry.steps(draft, hope: const HopeCard(topic: 'procrastination', action: 'steps', item: 'report'));
      expect(e.kind, DraftKind.steps);
      expect(e.isPending, isTrue);
      expect(e.steps!.steps, hasLength(3));
      expect(e.hope!.action, 'steps');
      expect(e.task, isNull);
      expect(e.reminder, isNull);
    });

    test('copyWith (Edit) → edited = true, parehong kind', () {
      final d = draft.copyWith(steps: const ['a', 'b', 'c'], edited: true);
      expect(d.steps, ['a', 'b', 'c']);
      expect(d.edited, isTrue);
      expect(d.kind, 'work');
      expect(d.item, 'report');
      expect(draft.edited, isFalse);
    });

    test('mga karaniwang card: walang hope tag (gaya ng dati)', () {
      expect(ConfirmEntry.task(const TaskDraft(title: 'x')).hope, isNull);
      expect(ConfirmEntry.task(const TaskDraft(title: 'x')).kind, DraftKind.task);
      expect(ConfirmEntry.memory(const MemoryDraft(content: 'x')).kind, DraftKind.memory);
    });

    test('MemoryDraft.kind (🏆 panalo) nananatili sa copyWith', () {
      const m = MemoryDraft(content: 'nakapasa ako', kind: FactKind.win);
      expect(m.copyWith(content: 'nakapasa ako sa quiz').kind, FactKind.win);
      expect(const MemoryDraft(content: 'x').kind, isNull);
    });

    test('3 pamagat ng task (ang ise-save ng controller)', () {
      expect(ActionBridge.stepTitles(draft.item, draft.steps), [
        'Report (1/3) · Buksan ang file',
        'Report (2/3) · Isulat ang title',
        'Report (3/3) · Gawin ang intro',
      ]);
      final long = ActionBridge.stepTitles('x' * 40, ['y' * 40, 'z', 'w']);
      expect(long.every((t) => t.length <= 120), isTrue);
    });

    test('emoji ng card', () {
      expect(draftEmoji('Ayusin ang drawer', DraftKind.steps), '🪜');
      expect(draftEmoji('Thesis', DraftKind.steps), '📚');
    });
  });

  group('HopeChat → steps card', () {
    late Map<String, String?> texts;
    late List<String> asked;

    Future<HopeLine?> pick(HopeQuery q) async {
      asked.add(q.slot);
      final t = texts.containsKey(q.slot) ? texts[q.slot] : '[${q.slot}]';
      if (t == null) return null;
      return HopeLine(
        id: asked.length,
        uid: '${q.slot}#${asked.length}',
        section: q.section,
        slot: q.slot,
        lang: q.langKey,
        style: q.styleKey,
        text: t,
        source: 'pack',
        rung: 'exact',
      );
    }

    setUp(() {
      texts = {};
      asked = [];
    });

    /// Hanggang sa steps card: alok → [🪜 Hatiin] → item na "labada" (cleaning).
    Future<ConfirmEntry> stepsCard() async {
      final now = DateTime(2026, 12, 10, 20, 0);
      final chat = HopeChat(pick: pick, flow: HopeFlow(clock: () => now), topics: _Fixed('overwhelmed'));
      const route = ChatRoute(ZoeRoute.feeling, ZoeIntent.unknown, UserTone.stressed);
      const unknown = ChatRoute(ZoeRoute.unknown, ZoeIntent.unknown, UserTone.neutral);
      await chat.onMessage('stressed na ako', route, lang: ZoeLanguage.tagalog);
      final r = await chat.onMessage('plano na lang', unknown, lang: ZoeLanguage.tagalog);
      final offer = r!.entries.whereType<ClarifyEntry>().single;
      final ask = await chat.onChip(
          offer, offer.chips.singleWhere((c) => c.hope == 'act:steps'), lang: ZoeLanguage.tagalog);
      expect(ask!.entries.whereType<ClarifyEntry>().single.hope, HopeAsk.item);
      final card = await chat.onMessage('yung labada', unknown, lang: ZoeLanguage.tagalog);
      expect(chat.flow.session!.step, HopeStep.card);
      return card!.entries.whereType<ConfirmEntry>().single;
    }

    test('template ng kind (cleaning)', () async {
      texts['steps.cleaning'] = 'Ilabas ang labahan | Ihiwalay ang puti | Isalang ang unang batch';
      final c = await stepsCard();
      expect(c.kind, DraftKind.steps);
      expect(c.steps!.item, 'labada');
      expect(c.steps!.kind, 'cleaning');
      expect(c.steps!.steps, ['Ilabas ang labahan', 'Ihiwalay ang puti', 'Isalang ang unang batch']);
      expect(c.hope!.action, 'steps');
      expect(c.hope!.item, 'labada');
      expect(asked, contains('steps.cleaning'));
    });

    test('mali ang template (hindi 3) → generic', () async {
      texts['steps.cleaning'] = 'isa lang';
      texts['steps.generic'] = 'Piliin ang unang bahagi | Gawin ito | Tingnan ang natitira';
      final c = await stepsCard();
      expect(c.steps!.steps.first, 'Piliin ang unang bahagi');
      expect(c.steps!.kind, 'cleaning'); // kind ng item pa rin
    });

    test('walang template (pumalya) → code steps', () async {
      texts['steps.cleaning'] = null;
      texts['steps.generic'] = null;
      final c = await stepsCard();
      expect(c.steps!.steps, ActionBridge.codeSteps(ZoeLanguage.tagalog));
    });

    test('StepKind ng item', () {
      expect(StepKind.of('labada'), StepKind.cleaning);
    });
  });
}

/// Laging iisang sigurado na topic.
class _Fixed extends TopicDetector {
  _Fixed(this.topic);
  final String topic;

  @override
  Future<TopicResult> detect(String text, {bool useE5 = true}) async =>
      TopicResult(topic: topic, layer: TopicLayer.keyword, keyword: {topic: 3});
}