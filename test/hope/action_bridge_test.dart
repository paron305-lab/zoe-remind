import 'dart:io';

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/hope/action_bridge_test.dart
///
/// ZoeHope H3b — ActionBridge (PURE): alok → tanong / card.
///   task: pili (≤ 3, walang doble ng item) → focus → [⏰ 10 min] → reminder card;
///         walang bukas → item (hula / tanong) → task card
///   steps: item → steps card (StepKind) · save_win: item → memory card
///   reminder / rest / break: pamagat + oras → reminder card
///   + oras (chips, resolve, type), steps template, TopicActions = check_hope.py
void main() {
  final now = DateTime(2026, 12, 10, 20, 0);
  const tl = ZoeLanguage.tagalog;

  BridgeNext next(HopeAct a, {String topic = 'overwhelmed', List<String> open = const [], DateTime? at}) =>
      ActionBridge.next(a, topic: topic, now: at ?? now, lang: tl, openTasks: open);

  group('task', () {
    test('may bukas na task → pili (≤ 3, walang item / doble)', () {
      final n = next(const HopeAct(HopeAction.task, item: 'report'),
          open: ['Labada', 'Report', 'labada', 'Email kay boss', 'Grocery', 'Linis']);
      expect(n.kind, BridgeKind.pick);
      expect(n.picks, ['Labada', 'Email kay boss', 'Grocery']);
      expect(n.item, 'report');
    });

    test('walang bukas: may item → task card; wala → tanong', () {
      expect(next(const HopeAct(HopeAction.task, item: 'report')).kind, BridgeKind.taskCard);
      expect(next(const HopeAct(HopeAction.task)).kind, BridgeKind.askItem);
      expect(next(const HopeAct(HopeAction.task, item: '  ')).kind, BridgeKind.askItem);
    });

    test('item (type / ➕) → task card kahit may bukas na task', () {
      final n = next(const HopeAct(HopeAction.task, stage: ActStage.item, item: 'thesis'), open: ['Labada']);
      expect(n.kind, BridgeKind.taskCard);
      expect(n.item, 'thesis');
    });

    test('pinili → focus → [⏰ 10 min] → reminder card (pamagat ayon sa topic)', () {
      final f = next(const HopeAct(HopeAction.task, stage: ActStage.picked, item: 'Labada'));
      expect(f.kind, BridgeKind.focus);
      expect(f.item, 'Labada');

      final r = next(const HopeAct(HopeAction.task, stage: ActStage.focusRemind, item: 'Labada'));
      expect(r.kind, BridgeKind.reminderCard);
      expect(r.action, HopeAction.reminder);
      expect(r.spec, 'in:10');
      expect(r.titleSlot, 'title.reminder.overwhelmed');
      // work_tired / self_doubt: walang {item} ang title.reminder → ang item mismo.
      expect(next(const HopeAct(HopeAction.task, stage: ActStage.focusRemind, item: 'x'), topic: 'work_tired').titleSlot,
          isNull);
    });
  });

  group('steps / save_win', () {
    test('steps: item → steps card (StepKind); wala → tanong', () {
      final n = next(const HopeAct(HopeAction.steps, item: 'math homework'));
      expect(n.kind, BridgeKind.stepsCard);
      expect(n.stepKind, StepKind.study);
      expect(next(const HopeAct(HopeAction.steps)).kind, BridgeKind.askItem);
    });

    test('save_win: item (panalo) → memory card; wala → tanong', () {
      expect(next(const HopeAct(HopeAction.saveWin, item: 'nakapasa ako'), topic: 'self_doubt').kind,
          BridgeKind.winCard);
      expect(next(const HopeAct(HopeAction.saveWin), topic: 'self_doubt').kind, BridgeKind.askItem);
    });

    test('StepKind.of', () {
      const cases = {
        'math homework': StepKind.study,
        'review para sa exam': StepKind.study,
        'thesis': StepKind.study,
        'report': StepKind.work,
        'email kay boss': StepKind.work,
        'presentation': StepKind.work,
        'labada': StepKind.cleaning,
        'paglilinis ng kusina': StepKind.cleaning,
        'room': StepKind.cleaning,
        'workout': StepKind.workout,
        'work out sa gym': StepKind.workout,
        'grocery list': StepKind.errands,
        'magbayad ng bills': StepKind.errands,
        'tumawag kay lola': StepKind.generic,
      };
      cases.forEach((item, kind) => expect(StepKind.of(item), kind, reason: item));
    });
  });

  group('reminder / rest / break', () {
    test('reminder ng ow / pr / cb: walang item → tanong; may item → oras', () {
      expect(next(const HopeAct(HopeAction.reminder)).kind, BridgeKind.askItem);
      final n = next(const HopeAct(HopeAction.reminder, item: 'report'));
      expect(n.kind, BridgeKind.askTime);
      expect(n.titleSlot, 'title.reminder.overwhelmed');
      expect(n.item, 'report');
    });

    test('reminder ng work_tired / self_doubt: walang item → oras agad', () {
      for (final t in ['work_tired', 'self_doubt']) {
        final n = next(const HopeAct(HopeAction.reminder), topic: t);
        expect(n.kind, BridgeKind.askTime, reason: t);
        expect(n.titleSlot, 'title.reminder.$t');
      }
    });

    test('rest / break → oras + title.rest / title.break', () {
      expect(next(const HopeAct(HopeAction.rest), topic: 'work_tired').titleSlot, 'title.rest');
      expect(next(const HopeAct(HopeAction.takeBreak)).titleSlot, 'title.break');
    });

    test('oras → reminder card (dala ang pamagat); "other" → type', () {
      final n = next(const HopeAct(HopeAction.rest, stage: ActStage.time, item: 'Pahinga na 💜', time: 'at:21:00'),
          topic: 'work_tired');
      expect(n.kind, BridgeKind.reminderCard);
      expect(n.title, 'Pahinga na 💜');
      expect(n.spec, 'at:21:00');
      expect(next(const HopeAct(HopeAction.takeBreak, stage: ActStage.time, item: 'x', time: 'other')).kind,
          BridgeKind.typeTime);
    });
  });

  group('oras', () {
    List<String> specs(HopeAction a, DateTime at) => [for (final c in ActionBridge.timeChoices(a, at, tl)) c.spec];

    test('reminder: 6 PM → [10 min] [8 PM] [Bukas 8 AM] [Iba]; 8 PM → walang 8 PM', () {
      expect(specs(HopeAction.reminder, DateTime(2026, 12, 10, 18, 0)), ['in:10', 'at:20:00', 'tom:08:00', 'other']);
      expect(specs(HopeAction.reminder, now), ['in:10', 'tom:08:00', 'other']);
    });

    test('rest: 8 PM → 9 / 10 PM; 9:40 PM → 10 PM lang; 11 PM → 15 / 30 min', () {
      expect(specs(HopeAction.rest, now), ['at:21:00', 'at:22:00', 'other']);
      expect(specs(HopeAction.rest, DateTime(2026, 12, 10, 21, 40)), ['at:22:00', 'other']);
      expect(specs(HopeAction.rest, DateTime(2026, 12, 10, 23, 0)), ['in:15', 'in:30', 'other']);
    });

    test('break: 25 / 50 min', () {
      expect(specs(HopeAction.takeBreak, now), ['in:25', 'in:50', 'other']);
    });

    test('labels (TL / EN)', () {
      expect(ActionBridge.timeLabel('in:10', tl), '⏱ 10 min');
      expect(ActionBridge.timeLabel('at:20:00', tl), 'Mamayang 8 PM');
      expect(ActionBridge.timeLabel('tom:08:00', tl), 'Bukas 8 AM');
      expect(ActionBridge.timeLabel('other', tl), '🕒 Iba');
      expect(ActionBridge.timeLabel('in:10', ZoeLanguage.english), '⏱ In 10 min');
      expect(ActionBridge.timeLabel('at:21:30', ZoeLanguage.english), 'Tonight 9:30 PM');
      expect(ActionBridge.timeLabel('tom:08:00', ZoeLanguage.english), 'Tomorrow 8 AM');
    });

    test('resolve', () {
      expect(ActionBridge.resolve('in:10', now), (DateTime(2026, 12, 10), const TimeOfDay(hour: 20, minute: 10)));
      expect(ActionBridge.resolve('in:30', DateTime(2026, 12, 10, 23, 45)),
          (DateTime(2026, 12, 11), const TimeOfDay(hour: 0, minute: 15)));
      expect(ActionBridge.resolve('at:21:00', now), (DateTime(2026, 12, 10), const TimeOfDay(hour: 21, minute: 0)));
      expect(ActionBridge.resolve('at:19:00', now), (DateTime(2026, 12, 11), const TimeOfDay(hour: 19, minute: 0)));
      expect(ActionBridge.resolve('tom:08:00', now), (DateTime(2026, 12, 11), const TimeOfDay(hour: 8, minute: 0)));
      expect(ActionBridge.resolve('on:2026-12-12@09:30', now),
          (DateTime(2026, 12, 12), const TimeOfDay(hour: 9, minute: 30)));
      expect(ActionBridge.resolve('other', now), isNull);
      expect(ActionBridge.resolve('at:99:00', now), isNull);
      expect(ActionBridge.resolve(null, now), isNull);
    });

    test('typedTime', () {
      expect(ActionBridge.typedTime('9pm', now), 'on:2026-12-10@21:00');
      expect(ActionBridge.typedTime('7pm', now), 'on:2026-12-11@19:00'); // lumipas na → bukas
      expect(ActionBridge.typedTime('bukas 9am', now), 'on:2026-12-11@09:00');
      expect(ActionBridge.typedTime('in 15 mins', now), 'in:15');
      expect(ActionBridge.typedTime('mga 30 minuto', now), 'in:30');
      expect(ActionBridge.typedTime('in 2 hours', now), 'in:120');
      expect(ActionBridge.typedTime('mamaya na lang', now), isNull);
      expect(ActionBridge.typedTime('', now), isNull);
    });
  });

  group('steps template / pamagat', () {
    test('splitSteps: eksaktong 3, ≤ 40 letra', () {
      expect(ActionBridge.splitSteps('Buksan ang file | Isulat ang title | Gawin ang intro'),
          ['Buksan ang file', 'Isulat ang title', 'Gawin ang intro']);
      expect(ActionBridge.splitSteps('a | b'), isNull);
      expect(ActionBridge.splitSteps('a | b | c | d'), isNull);
      expect(ActionBridge.splitSteps('a | b | ${'x' * 41}'), isNull);
      expect(ActionBridge.splitSteps('[steps.work]'), isNull);
    });

    test('stepTitles: "Report (1/3) · …"', () {
      expect(ActionBridge.stepTitles('report', const ['Buksan ang file', 'Isulat ang title', 'Gawin ang intro']), [
        'Report (1/3) · Buksan ang file',
        'Report (2/3) · Isulat ang title',
        'Report (3/3) · Gawin ang intro',
      ]);
    });

    test('codeSteps / codeTitle', () {
      expect(ActionBridge.codeSteps(tl), hasLength(3));
      expect(ActionBridge.codeSteps(ZoeLanguage.english).every((s) => s.length <= ActionBridge.maxStepChars), isTrue);
      expect(ActionBridge.codeTitle(HopeAction.rest, null, tl), 'Pahinga na 💜');
      expect(ActionBridge.codeTitle(HopeAction.reminder, 'report', tl), 'Report');
    });
  });

  group('TopicActions', () {
    test('of: OFF memory → walang save_win', () {
      expect(TopicActions.of('self_doubt'), contains(HopeAction.saveWin));
      expect(TopicActions.of('self_doubt', memoryOn: false), isNot(contains(HopeAction.saveWin)));
      expect(TopicActions.of('bogus'), isEmpty);
    });

    test('HopeAction.parse', () {
      expect(HopeAction.parse('task|steps'), [HopeAction.task, HopeAction.steps]);
      expect(HopeAction.parse('break'), [HopeAction.takeBreak]);
      expect(HopeAction.parse(null), isEmpty);
      expect(HopeAction.parse('bogus'), isEmpty);
    });

    test('HopeRepo.fits: bawal na alok (save_win kapag OFF ang memory)', () {
      HopeLine line(String? action) => HopeLine(
            id: 1,
            uid: 'u',
            section: 'topic',
            slot: 'self_doubt.action_offer',
            lang: 'both',
            style: 'default',
            text: 'x',
            source: 'pack',
            action: action,
          );
      const q = HopeQuery(
          section: 'topic', slot: 'self_doubt.action_offer', lang: ZoeLanguage.both, blockedActions: {'save_win'});
      expect(HopeRepo.fits(line('save_win'), q), isFalse);
      expect(HopeRepo.fits(line('task|save_win'), q), isFalse);
      expect(HopeRepo.fits(line('task|steps'), q), isTrue);
      expect(HopeRepo.fits(line(null), q), isTrue);
      const open = HopeQuery(section: 'topic', slot: 'self_doubt.action_offer', lang: ZoeLanguage.both);
      expect(HopeRepo.fits(line('save_win'), open), isTrue);
    });

    test('itemActions = ITEM_ACTIONS ng tool/hope/check_hope.py', () {
      final py = File('tool/hope/check_hope.py').readAsStringSync();
      final block = RegExp(r'ITEM_ACTIONS = \{(.*?)\n\}', dotAll: true).firstMatch(py)![1]!;
      final want = <String, Set<String>>{
        for (final m in RegExp(r'"(\w+)":\s*\{([^}]*)\}').allMatches(block))
          m[1]!: {for (final a in RegExp(r'"(\w+)"').allMatches(m[2]!)) a[1]!},
      };
      final got = {
        for (final e in TopicActions.itemActions.entries) e.key: {for (final a in e.value) a.tag},
      };
      expect(got, want);
    });
  });

  group('H4b — note / prep / lonely / 14 topics', () {
    test('note: walang item → tanong; may item → note card + title.note.<topic>', () {
      expect(next(const HopeAct(HopeAction.note), topic: 'decision').kind, BridgeKind.askItem);
      final n = next(const HopeAct(HopeAction.note, item: 'job offer'), topic: 'decision');
      expect(n.kind, BridgeKind.noteCard);
      expect(n.isCard, isTrue);
      expect(n.titleSlot, 'title.note.decision');
      expect(next(const HopeAct(HopeAction.note, item: 'meeting kanina'), topic: 'boss_coworker').titleSlot,
          'title.note.boss_coworker');
    });

    test('noteBody: pros / cons (decision), nangyari / kalmado (boss_coworker), laging may laman', () {
      expect(ActionBridge.noteBody('decision', ZoeLanguage.english), contains('Pros:'));
      expect(ActionBridge.noteBody('decision', ZoeLanguage.tagalog), contains('pros'));
      expect(ActionBridge.noteBody('boss_coworker', ZoeLanguage.both), contains('calm version'));
      for (final l in ZoeLanguage.values) {
        for (final t in ['decision', 'boss_coworker', 'iba']) {
          expect(ActionBridge.noteBody(t, l).trim(), isNotEmpty, reason: '$t ${l.name}');
        }
      }
      expect(ActionBridge.codeTitle(HopeAction.note, 'offer', ZoeLanguage.english), 'Notes: Offer');
    });

    test('steps: big_day_tomorrow → laging prep; iba → ayon sa item', () {
      expect(next(const HopeAct(HopeAction.steps, item: 'interview'), topic: 'big_day_tomorrow').stepKind,
          StepKind.prep);
      expect(next(const HopeAct(HopeAction.steps, item: 'math homework'), topic: 'focus_study').stepKind,
          StepKind.study);
      expect(StepKind.of('interview'), isNot(StepKind.prep));
    });

    test('lonely ⏰: tanong kung sino → "si mama" → mama (pamagat "Kumustahin si {item}")', () {
      expect(next(const HopeAct(HopeAction.reminder), topic: 'lonely').kind, BridgeKind.askItem);
      final r = next(const HopeAct(HopeAction.reminder, stage: ActStage.item, item: 'si mama'), topic: 'lonely');
      expect(r.kind, BridgeKind.askTime);
      expect(r.item, 'mama');
      expect(r.titleSlot, 'title.reminder.lonely');
      // sleep_habits: walang item → pamagat + oras agad
      expect(next(const HopeAct(HopeAction.reminder), topic: 'sleep_habits').kind, BridgeKind.askTime);
    });

    test('TopicActions: lahat ng 14 topic · fit (task ↔ note) · small_win OFF memory → wala', () {
      expect(TopicActions.byTopic.keys.toSet(), TopicRules.topics.toSet());
      expect(TopicActions.fit(HopeAction.task, {HopeAction.note, HopeAction.reminder}), HopeAction.note);
      expect(TopicActions.fit(HopeAction.note, {HopeAction.task, HopeAction.steps}), HopeAction.task);
      expect(TopicActions.fit(HopeAction.steps, {HopeAction.note}), isNull);
      expect(TopicActions.of('small_win', memoryOn: false), isEmpty);
      expect(TopicActions.needsItem('sleep_habits', HopeAction.reminder), isFalse);
      expect(TopicActions.needsItem('decision', HopeAction.note), isTrue);
    });
  });
}