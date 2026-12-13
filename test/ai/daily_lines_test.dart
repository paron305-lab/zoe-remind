import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/daily_context.dart';
import 'package:zoe_remind/ai/hope/daily_lines.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Takbuhin:  flutter test test/ai/daily_lines_test.dart
///
/// ZoeHope H4d — DailyLines (pure, walang database):
///   • [DailyLines.query]: section daily, slot, wika, style, pangalan, {item}
///   • [DailyLines.fallback]: bawat slot × 3 wika, walang {name}, {item} napalitan
void main() {
  test('query: section daily + mga field', () {
    final q = DailyLines.query('holiday',
        lang: ZoeLanguage.tagalog, style: TalkStyle.malambing, name: 'AC', item: 'Araw ni Rizal');
    expect(q.section, 'daily');
    expect(q.slot, 'holiday');
    expect(q.lang, ZoeLanguage.tagalog);
    expect(q.style, TalkStyle.malambing);
    expect(q.name, 'AC');
    expect(q.item, 'Araw ni Rizal');
    expect(q.mood, isNull); // gentle ay sariling slot, hindi mood
    expect(q.seenKey, 'daily/holiday/tagalog');
    expect(q.humor, containsAll(['corny_hugot', 'wholesome', 'dry', 'teasing']));
  });

  test('fallback: bawat slot × 3 wika, may laman, walang { }', () {
    for (final slot in DailyContext.allSlots) {
      for (final lang in ZoeLanguage.values) {
        final item = slot == 'holiday' ? 'Rizal Day' : (slot == 'agenda' ? '2 tasks' : null);
        final line = DailyLines.fallback(slot, lang, item: item);
        expect(line, isNotNull, reason: '$slot/${lang.name}');
        expect(line!.trim(), isNotEmpty);
        expect(line, isNot(contains('{')), reason: line);
        if (item != null) expect(line, contains(item), reason: line);
      }
    }
    expect(DailyLines.fallback('walang_ganito', ZoeLanguage.both), isNull);
  });

  test('fallback: tamang wika', () {
    expect(DailyLines.fallback('morning', ZoeLanguage.english), startsWith('Good morning'));
    expect(DailyLines.fallback('morning', ZoeLanguage.tagalog), startsWith('Magandang umaga'));
    expect(DailyLines.fallback('rainy_day', ZoeLanguage.tagalog), contains('payong'));
    expect(DailyLines.fallback('agenda', ZoeLanguage.tagalog, item: '2 paalala'), contains('May 2 paalala ka'));
  });
}