import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/repeat_parser.dart';
import 'package:zoe_remind/ai/parser/title_cleaner.dart';
import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/database/models/reminder.dart';

/// Takbuhin:  flutter test test/ai/reminder_text_test.dart
///
/// chat-1 — ulit, "in 10 minutes", at pamagat ng reminder (code lang).
void main() {
  // Huwebes, Disyembre 31, 2026, 1:00 PM.
  final now = DateTime(2026, 12, 31, 13);
  final today = DateTime(2026, 12, 31);

  group('RepeatParser — ulit', () {
    const rows = <String, (ReminderRepeat, int?, int?)>{
      'remind me to take vitamins every day at 8 am': (ReminderRepeat.daily, null, null),
      'everyday at 9pm': (ReminderRepeat.daily, null, null),
      'remind me daily at 7am to drink water': (ReminderRepeat.daily, null, null),
      'every morning at 6 remind me to stretch': (ReminderRepeat.daily, null, null),
      'araw-araw 9pm paalalahanan mo ako magdasal': (ReminderRepeat.daily, null, null),
      'tuwing umaga ng 7': (ReminderRepeat.daily, null, null),
      'gabi-gabi 10pm': (ReminderRepeat.daily, null, null),
      'every monday at 7 am': (ReminderRepeat.weekly, 1, null),
      'remind me on fridays at 5pm': (ReminderRepeat.weekly, 5, null),
      'tuwing lunes 8am': (ReminderRepeat.weekly, 1, null),
      'kada biyernes ng 5 ng hapon': (ReminderRepeat.weekly, 5, null),
      'tuwing linggo ng 7am': (ReminderRepeat.weekly, 7, null),
      'kada linggo': (ReminderRepeat.weekly, null, null),
      'linggo-linggo 3pm': (ReminderRepeat.weekly, null, null),
      'every month on the 5th at 9 am': (ReminderRepeat.monthly, null, 5),
      'on the 15th of every month': (ReminderRepeat.monthly, null, 15),
      'tuwing ika-30 ng buwan': (ReminderRepeat.monthly, null, 30),
      'buwan-buwan 9am': (ReminderRepeat.monthly, null, null),
      'every month at 10 am': (ReminderRepeat.monthly, null, null),
    };
    rows.forEach((text, want) {
      test('"$text"', () {
        final r = RepeatParser.read(text);
        expect(r?.repeat, want.$1);
        expect(r?.weekday, want.$2);
        expect(r?.monthDay, want.$3);
        expect(r?.unsupported, isFalse);
      });
    });

    for (final text in [
      'remind me about the monthly report tomorrow',
      'the daily standup tomorrow at 10am',
      'watch every episode of the show',
      'submit the weekly report on friday',
      'call mom tomorrow at 7pm',
      'isang linggo na lang',
      'bumili ng tig-iisa bawat isa',
    ]) {
      test('hindi ulit: "$text"', () => expect(RepeatParser.read(text), isNull));
    }

    test('hindi pa kaya ("every weekday", "every 2 hours") → sinasabi', () {
      expect(RepeatParser.read('every weekday at 6am')!.unsupported, isTrue);
      expect(RepeatParser.read('every weekday at 6am')!.repeat, ReminderRepeat.daily);
      expect(RepeatParser.read('every 2 hours')!.unsupported, isTrue);
      expect(RepeatParser.read('every year')!.repeat, ReminderRepeat.none);
    });

    test('unang araw ng ulit', () {
      DateTime first(String t, {required bool later}) =>
          RepeatParser.firstDate(RepeatParser.read(t)!, today: today, day: null, later: later);
      expect(first('every day', later: true), today);
      expect(first('every day', later: false), DateTime(2027));
      expect(first('every monday', later: false), DateTime(2027, 1, 4));
      expect(first('every thursday', later: true), today);
      expect(first('every thursday', later: false), DateTime(2027, 1, 7));
      expect(first('every month on the 5th', later: false), DateTime(2027, 1, 5));
      expect(first('tuwing ika-31', later: false), DateTime(2027, 1, 31));
    });
  });

  group('WhenParser.fromNow — mula ngayon', () {
    const minutes = <String, int>{
      'remind me in 10 minutes to check the oven': 10,
      'in 2 hours': 120,
      'after 45 mins': 45,
      'in half an hour': 30,
      'in an hour and 15 mins': 75,
      '20 minutes from now': 20,
      'pagkatapos ng 10 minuto': 10,
      'makalipas ang isang oras': 60,
      'pagkatapos ng dalawang oras': 120,
    };
    minutes.forEach((text, want) {
      test('"$text" → +$want min', () {
        final r = WhenParser.fromNow(text, now: now)!;
        expect(r.hasTime, isTrue);
        expect(r.at, now.add(Duration(minutes: want)));
      });
    });

    test('araw lang ang alam: "in 3 days", "in 2 weeks"', () {
      expect(WhenParser.fromNow('in 3 days', now: now), (at: DateTime(2027, 1, 3), hasTime: false));
      expect(WhenParser.fromNow('in 2 weeks', now: now), (at: DateTime(2027, 1, 14), hasTime: false));
    });

    test('lampas hatinggabi → bukas', () {
      expect(WhenParser.fromNow('in 2 hours', now: DateTime(2026, 12, 31, 23, 30))!.at, DateTime(2027, 1, 1, 1, 30));
    });

    for (final text in ['in the morning', 'after lunch', 'buy 2 kilos of rice', 'a 10-minute walk']) {
      test('hindi: "$text"', () => expect(WhenParser.fromNow(text, now: now), isNull));
    }
  });

  group('TitleCleaner — pamagat', () {
    const rows = <String, String>{
      'Zoe, remind me tomorrow at 7 PM to review my thesis': 'Review my thesis',
      'paalala mo ako uminom ng gamot bukas ng 8 ng umaga': 'Uminom ng gamot',
      'paalala mo ako uminom ng gamot araw-araw ng 8 ng umaga': 'Uminom ng gamot',
      'remind me to take vitamins every day at 8 am': 'Take vitamins',
      'remind me in 10 minutes to check the oven': 'Check the oven',
      'every morning at 6 remind me to stretch': 'Stretch',
      'paalalahanan mo ako tuwing lunes 8am magsimba': 'Magsimba',
      'remind me to water the plants every monday at 7 am': 'Water the plants',
      'remind me every month to pay the bills at 10 am': 'Pay the bills',
      'remind me about the daily standup tomorrow at 10am': 'Daily standup',
      'remind me tomorrow at 3pm to watch every episode of the show': 'Watch every episode of the show',
      'remind me to buy 2 kilos of rice tomorrow at 5pm': 'Buy 2 kilos of rice',
      'remind me to submit the weekly report on friday at 4pm': 'Submit the weekly report',
      'paalalahanan mo ako pagkatapos ng 2 oras magsaing': 'Magsaing',
    };
    rows.forEach((text, want) => test('"$text"', () => expect(TitleCleaner.clean(text), want)));
  });
}
