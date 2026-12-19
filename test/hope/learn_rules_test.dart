import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/learn_lines.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Takbuhin:  flutter test test/hope/learn_rules_test.dart
///
/// ZoeHope H5e — mga patakaran ng pagkatuto (pure): ayos ng chips, pahiwatig,
/// kusang pagtanda, paglimot, at ang 54 linya ng "Last time, nakatulong yata…".

const _l = StressHelp.listen, _a = StressHelp.advice, _f = StressHelp.lighten;

HelpStat _s(String topic, StressHelp help, int tries, int helped, int hurt, [int day = 1]) =>
    HelpStat(topic: topic, help: help, tries: tries, helped: helped, hurt: hurt, lastAt: DateTime(2026, 12, day));

void main() {
  group('order', () {
    test('walang alam → dating ayos', () {
      expect(LearnRules.order('overwhelmed', const []), [_l, _a, _f]);
    });

    test('ang nakatulong sa topic na ito ang una; ang hindi gumana ang huli', () {
      final stats = [_s('overwhelmed', _f, 2, 2, 0), _s('overwhelmed', _l, 2, 0, 2)];
      expect(LearnRules.order('overwhelmed', stats), [_f, _a, _l]);
    });

    test('bagong topic → ang nakatulong sa parehong uri (mabigat); hindi ang sa ibang uri', () {
      final stats = [_s('lonely', _a, 2, 2, 0), _s('decision', _f, 5, 5, 0)];
      expect(LearnRules.order('work_tired', stats).first, _a);
      expect(LearnRules.order('procrastination', stats).first, _f);
    });

    test('mas matimbang ang sariling topic kaysa sa iba', () {
      final stats = [_s('overwhelmed', _l, 1, 1, 0), _s('lonely', _a, 9, 9, 0)];
      expect(LearnRules.order('overwhelmed', stats).first, _l);
    });

    test('last → laging nasa dulo kahit nakatulong', () {
      final stats = [_s('overwhelmed', _l, 3, 3, 0)];
      expect(LearnRules.order('overwhelmed', stats, last: _l), [_a, _f, _l]);
    });
  });

  group('hint', () {
    test('parehong topic lang, at mas madalas gumaan kaysa hindi', () {
      final stats = [_s('overwhelmed', _a, 2, 1, 0), _s('lonely', _l, 3, 1, 1)];
      expect(LearnRules.hint('overwhelmed', stats), _a);
      expect(LearnRules.hint('lonely', stats), isNull);
      expect(LearnRules.hint('work_tired', stats), isNull);
    });

    test('tabla → ang pinakahuli; small_win → wala', () {
      final stats = [_s('lonely', _l, 1, 1, 0, 1), _s('lonely', _f, 1, 1, 0, 5), _s('small_win', _l, 3, 3, 0)];
      expect(LearnRules.hint('lonely', stats), _f);
      expect(LearnRules.hint('small_win', stats), isNull);
    });

    test('LearnView: hindi pa tapos ang 7 araw → walang hint', () {
      final stats = [_s('lonely', _l, 1, 1, 0)];
      expect(LearnView(stats: stats).hintFor('lonely'), _l);
      expect(LearnView(stats: stats, hintReady: false).hintFor('lonely'), isNull);
    });
  });

  group('auto (kusang tandaan)', () {
    test('3 gamit + 2 gumaan, kahit magkakaibang mabigat na topic', () {
      expect(LearnRules.auto([_s('overwhelmed', _l, 2, 1, 0), _s('lonely', _l, 1, 1, 0)]), _l);
    });

    test('kulang → hindi pa', () {
      expect(LearnRules.auto([_s('overwhelmed', _l, 2, 2, 0)]), isNull);
      expect(LearnRules.auto([_s('overwhelmed', _l, 5, 1, 0)]), isNull);
      expect(LearnRules.auto([_s('overwhelmed', _l, 4, 2, 2)]), isNull);
    });

    test('hindi mabigat na topic → hindi binibilang', () {
      expect(LearnRules.auto([_s('decision', _a, 9, 9, 0)]), isNull);
    });

    test('tabla ang dalawa → hindi pa; may lamang → iyon', () {
      final tie = [_s('lonely', _l, 3, 3, 0), _s('any', _f, 3, 3, 0)];
      expect(LearnRules.auto(tie), isNull);
      expect(LearnRules.auto([...tie, _s('comparison', _f, 1, 1, 0)]), _f);
    });

    test('drop: kasindami na ang hindi gumana → kalimutan', () {
      expect(LearnRules.drop([_s('lonely', _l, 5, 2, 1)], _l), isFalse);
      expect(LearnRules.drop([_s('lonely', _l, 5, 2, 2)], _l), isTrue);
      expect(LearnRules.drop(const [], _l), isFalse);
    });
  });

  group('topics', () {
    test('heavyTopics ay totoong topic (+ any); walang masayang topic', () {
      for (final t in LearnRules.heavyTopics) {
        expect(t == HopeFlow.anyTopic || TopicRules.topics.contains(t), isTrue, reason: t);
      }
      expect(LearnRules.winTopic, HopeFlow.winTopic);
      expect(LearnRules.heavy(HopeFlow.winTopic), isFalse);
      expect(LearnRules.counts(HopeFlow.winTopic), isFalse);
      expect(LearnRules.counts(null), isFalse);
    });

    test('asksAnyway: kusang natandaan + hindi mabigat → magtanong pa rin', () {
      const v = LearnView(saved: _l);
      expect(v.asksAnyway('decision'), isTrue);
      expect(v.asksAnyway('lonely'), isFalse);
      expect(const LearnView().asksAnyway('decision'), isFalse); // sinabi ng user → sundin
    });
  });

  group('LearnLines', () {
    final all = [
      for (final h in StressHelp.values)
        for (final l in ZoeLanguage.values)
          for (final s in [null, ...TalkStyle.values]) ...LearnLines.optionsFor(h, l, style: s),
    ];

    test('54 linya, walang ulit, at may alok na iba', () {
      expect(all, hasLength(54));
      expect(all.toSet(), hasLength(54));
      final other = RegExp(r'\biba|something|switch|else', caseSensitive: false);
      for (final l in all) {
        expect(other.hasMatch(l), isTrue, reason: l);
        expect(l.contains('?'), isTrue, reason: l);
      }
    });

    test('hindi sigurado ang tono, at walang "po" / panunumbat', () {
      final unsure = RegExp(r'\b(?:yata|parang|mukhang|seemed|i think)\b', caseSensitive: false);
      final bad = RegExp(r"\b(?:po|always|lagi|sabi ko|dapat|should have)\b", caseSensitive: false);
      for (final l in all) {
        expect(unsure.hasMatch(l), isTrue, reason: l);
        expect(bad.hasMatch(l), isFalse, reason: l);
      }
    });

    test('English na style → walang Tagalog', () {
      for (final h in StressHelp.values) {
        for (final s in [null, ...TalkStyle.values]) {
          for (final l in LearnLines.optionsFor(h, ZoeLanguage.english, style: s)) {
            expect(RegExp(r'\b(?:ang|ulit|natin|yata|ka|mo)\b').hasMatch(l), isFalse, reason: l);
          }
        }
      }
      expect(LearnLines.hint(_l, ZoeLanguage.both, random: Random(1)), isNotEmpty);
    });
  });
}