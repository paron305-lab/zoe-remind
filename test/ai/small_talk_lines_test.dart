import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/small_talk_lines.dart';
import 'package:zoe_remind/ai/parser/small_talk.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Takbuhin:  flutter test test/ai/small_talk_lines_test.dart
///
/// ZoeHope H4c — Small talk 2.0 (pure, walang database):
///   • [SmallTalk.hopeSlot]: 20 bagong kinds → slot na nasa smalltalk pack;
///     12 lumang kinds → null (CompanionLines pa rin)
///   • [SmallTalk.scriptOnly]: pagkakakilanlan + hangganan
///   • [SmallTalkLines.query] / [SmallTalkLines.fallback]
const _old = {
  SmallTalk.hello,
  SmallTalk.howAreYou,
  SmallTalk.whatDoing,
  SmallTalk.whoAreYou,
  SmallTalk.areYouAi,
  SmallTalk.goodNight,
  SmallTalk.bye,
  SmallTalk.compliment,
  SmallTalk.affection,
  SmallTalk.bored,
  SmallTalk.haveYouEaten,
  SmallTalk.letsChat,
};

/// H4d: panahon — section "daily" ([SmallTalk.dailySlot]), hindi smalltalk.
const _daily = {SmallTalk.rainy, SmallTalk.hot};

void main() {
  test('hopeSlot: 20 bagong kinds = mga slot ng assets_src/hope/*/smalltalk.json', () {
    for (final lang in ['english', 'tagalog', 'both']) {
      final pack = jsonDecode(File('assets_src/hope/$lang/smalltalk.json').readAsStringSync())
          as Map<String, dynamic>;
      final slots = {for (final l in pack['lines'] as List) (l as Map)['slot'] as String};
      final mine = {
        for (final t in SmallTalk.values)
          if (t.hopeSlot != null) t.hopeSlot!,
      };
      expect(mine, slots, reason: lang);
    }
    for (final t in SmallTalk.values) {
      expect(t.hopeSlot == null, _old.contains(t) || _daily.contains(t), reason: t.name);
    }
    expect(SmallTalk.values.where((t) => t.hopeSlot != null), hasLength(20));
  });

  test('scriptOnly: sino gumawa / girlfriend / insulto / tao ka ba / love you', () {
    expect(
      {for (final t in SmallTalk.values) if (t.scriptOnly) t},
      {
        SmallTalk.whoMadeYou,
        SmallTalk.beMyGf,
        SmallTalk.useless,
        SmallTalk.areYouAi,
        SmallTalk.affection,
      },
    );
  });

  test('query: section smalltalk, slot, wika, style, pangalan, biro ayon sa tono', () {
    final q = SmallTalkLines.query(SmallTalk.joke,
        lang: ZoeLanguage.tagalog, style: TalkStyle.diretso, name: 'AC', tone: UserTone.tired)!;
    expect(q.section, 'smalltalk');
    expect(q.slot, 'joke');
    expect(q.lang, ZoeLanguage.tagalog);
    expect(q.style, TalkStyle.diretso);
    expect(q.name, 'AC');
    expect(q.humor, isNot(contains('teasing'))); // pagod → walang pang-aasar
    expect(SmallTalkLines.query(SmallTalk.funFact, lang: ZoeLanguage.both)!.slot, 'fun_fact');
    expect(SmallTalkLines.query(SmallTalk.howAreYou, lang: ZoeLanguage.both), isNull);
  });

  test('dailySlot: rainy → rainy_day, hot → hot_day, iba → null', () {
    expect(SmallTalk.rainy.dailySlot, 'rainy_day');
    expect(SmallTalk.hot.dailySlot, 'hot_day');
    for (final t in SmallTalk.values) {
      expect(t.dailySlot == null, !_daily.contains(t), reason: t.name);
      expect(t.scriptOnly && _daily.contains(t), isFalse, reason: t.name);
    }
  });

  test('fallback: bawat bagong kind × 3 wika, walang {name}, lumang kind → null', () {
    for (final t in SmallTalk.values) {
      for (final lang in ZoeLanguage.values) {
        final line = SmallTalkLines.fallback(t, lang);
        if (_old.contains(t) || _daily.contains(t)) {
          expect(line, isNull, reason: t.name);
        } else {
          expect(line, isNotNull, reason: '${t.name}/${lang.name}');
          expect(line!.trim(), isNotEmpty);
          expect(line, isNot(contains('{')), reason: line);
        }
      }
    }
    expect(SmallTalkLines.fallback(SmallTalk.whoMadeYou, ZoeLanguage.english), contains('Brixen AI'));
    expect(SmallTalkLines.fallback(SmallTalk.age, ZoeLanguage.tagalog), contains('AI'));
  });
}