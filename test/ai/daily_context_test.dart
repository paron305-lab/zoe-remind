import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/daily_context.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/ai/daily_context_test.dart
///
/// ZoeHope H4d — DailyContext (pure, orasan ng phone):
///   • window ayon sa oras · isang susi bawat window
///   • pagkakasunod: gentle → late_night → espesyal na araw → araw ng linggo →
///     christmas_season → oras
///   • holiday (+ huling Lunes ng Agosto), Semana Santa (Easter), sweldo
///   • agenda: alin at paano isinusulat ang {item}
///   • tugma sa DAILY_SLOTS ng check_hope.py at sa daily.json
void main() {
  // Dis 2026: Lun 14, Mar 15 (sweldo), Miy 16, Huw 17, Biy 18, Sab 19, Lin 20.
  DateTime at(int y, int m, int d, int h, [int min = 0]) => DateTime(y, m, d, h, min);
  String slot(DateTime t, {bool gentle = false}) => DailyContext.pick(t, gentle: gentle).slot;

  group('window', () {
    test('mga hangganan ng oras', () {
      final cases = {
        0: DailyWindow.lateNight,
        4: DailyWindow.lateNight,
        5: DailyWindow.morning,
        10: DailyWindow.morning,
        11: DailyWindow.lunch,
        13: DailyWindow.lunch,
        14: DailyWindow.afternoon,
        16: DailyWindow.afternoon,
        17: DailyWindow.evening,
        20: DailyWindow.evening,
        21: DailyWindow.night,
        23: DailyWindow.night,
      };
      cases.forEach((h, w) => expect(DailyContext.windowOf(at(2026, 12, 17, h, 59)), w, reason: '$h:59'));
    });

    test('windowKey: petsa + window', () {
      expect(DailyContext.windowKey(at(2026, 12, 13, 9)), '2026-12-13.morning');
      expect(DailyContext.windowKey(at(2026, 12, 13, 2)), '2026-12-13.lateNight');
      expect(DailyContext.windowKey(at(2026, 12, 13, 9)), DailyContext.windowKey(at(2026, 12, 13, 10, 59)));
      expect(DailyContext.windowKey(at(2026, 12, 13, 10, 59)), isNot(DailyContext.windowKey(at(2026, 12, 13, 11))));
    });
  });

  group('karaniwang araw (Huwebes, Hulyo 9 2026)', () {
    test('oras ng araw', () {
      expect(slot(at(2026, 7, 9, 8)), 'morning');
      expect(slot(at(2026, 7, 9, 12)), 'lunch');
      expect(slot(at(2026, 7, 9, 15)), 'afternoon_slump');
      expect(slot(at(2026, 7, 9, 18)), 'evening');
      expect(slot(at(2026, 7, 9, 22)), 'night');
      expect(slot(at(2026, 7, 9, 2)), 'late_night');
    });

    test('gentle → gentle_* (laging una)', () {
      expect(slot(at(2026, 7, 9, 8), gentle: true), 'gentle_morning');
      expect(slot(at(2026, 7, 9, 12), gentle: true), 'gentle_day');
      expect(slot(at(2026, 7, 9, 15), gentle: true), 'gentle_day');
      expect(slot(at(2026, 7, 9, 18), gentle: true), 'gentle_evening');
      expect(slot(at(2026, 7, 9, 22), gentle: true), 'gentle_evening');
      expect(slot(at(2026, 7, 9, 2), gentle: true), 'gentle_late_night');
      // pati sa Pasko / Bagong Taon
      expect(slot(at(2026, 12, 25, 9), gentle: true), 'gentle_morning');
      expect(slot(at(2027, 1, 1, 1), gentle: true), 'gentle_late_night');
      expect(DailyContext.pick(at(2026, 7, 9, 8), gentle: true).isGentle, isTrue);
    });
  });

  group('araw ng linggo (Hulyo 2026, walang holiday)', () {
    test('Lunes: monday / monday_pm', () {
      expect(slot(at(2026, 7, 6, 8)), 'monday');
      expect(slot(at(2026, 7, 6, 16)), 'monday');
      expect(slot(at(2026, 7, 6, 17)), 'monday_pm');
      expect(slot(at(2026, 7, 6, 23)), 'monday_pm');
      expect(slot(at(2026, 7, 6, 3)), 'late_night');
    });

    test('Miyerkules: wednesday hanggang 20:59, tapos night', () {
      expect(slot(at(2026, 7, 8, 9)), 'wednesday');
      expect(slot(at(2026, 7, 8, 20)), 'wednesday');
      expect(slot(at(2026, 7, 8, 21)), 'night');
    });

    test('Martes / Huwebes: oras lang', () {
      expect(slot(at(2026, 7, 7, 9)), 'morning');
      expect(slot(at(2026, 7, 9, 19)), 'evening');
    });

    test('Biyernes: friday / friday_pm', () {
      expect(slot(at(2026, 7, 10, 9)), 'friday');
      expect(slot(at(2026, 7, 10, 19)), 'friday_pm');
    });

    test('Sabado / Linggo: weekend, saturday_pm, sunday_pm', () {
      expect(slot(at(2026, 7, 11, 9)), 'weekend');
      expect(slot(at(2026, 7, 11, 19)), 'saturday_pm');
      expect(slot(at(2026, 7, 12, 14)), 'weekend');
      expect(slot(at(2026, 7, 12, 21)), 'sunday_pm');
    });
  });

  group('espesyal na araw', () {
    test('Bagong Taon, Bisperas, Pasko (pati hatinggabi ng Ene 1 / Dis 25)', () {
      expect(slot(at(2027, 1, 1, 0, 5)), 'new_year');
      expect(slot(at(2027, 1, 1, 15)), 'new_year');
      expect(slot(at(2026, 12, 31, 20)), 'new_years_eve');
      expect(slot(at(2026, 12, 31, 2)), 'late_night');
      expect(slot(at(2026, 12, 24, 10)), 'christmas');
      expect(slot(at(2026, 12, 25, 0, 30)), 'christmas');
      expect(slot(at(2026, 12, 24, 1)), 'late_night');
    });

    test('Undas: Nob 1–2', () {
      expect(slot(at(2026, 11, 1, 9)), 'undas');
      expect(slot(at(2026, 11, 2, 18)), 'undas');
      expect(slot(at(2026, 11, 3, 9)), isNot('undas'));
    });

    test('Easter at Semana Santa (Huwebes–Sabado)', () {
      expect(DailyContext.easter(2026), DateTime(2026, 4, 5));
      expect(DailyContext.easter(2027), DateTime(2027, 3, 28));
      expect(DailyContext.easter(2028), DateTime(2028, 4, 16));
      expect(DailyContext.easter(2025), DateTime(2025, 4, 20));
      expect(slot(at(2026, 4, 2, 9)), 'holy_week'); // Huwebes Santo
      expect(slot(at(2026, 4, 3, 19)), 'holy_week'); // Biyernes Santo
      expect(slot(at(2026, 4, 4, 12)), 'holy_week'); // Sabado de Gloria
      expect(slot(at(2026, 4, 5, 9)), isNot('holy_week')); // Easter
      expect(slot(at(2026, 4, 1, 9)), 'wednesday');
    });

    test('holiday na may {item} sa 3 wika', () {
      final p = DailyContext.pick(at(2026, 6, 12, 9));
      expect(p.slot, 'holiday');
      expect(p.itemFor(ZoeLanguage.english), 'Independence Day');
      expect(p.itemFor(ZoeLanguage.tagalog), 'Araw ng Kalayaan');
      expect(p.itemFor(ZoeLanguage.both), 'Independence Day');
      expect(slot(at(2026, 4, 9, 9)), 'holiday');
      expect(slot(at(2026, 5, 1, 9)), 'holiday');
      expect(slot(at(2026, 11, 30, 9)), 'holiday');
      expect(slot(at(2026, 12, 30, 9)), 'holiday');
      expect(DailyContext.pick(at(2026, 12, 30, 9)).itemFor(ZoeLanguage.tagalog), 'Araw ni Rizal');
      expect(DailyContext.pick(at(2026, 7, 9, 9)).itemFor(ZoeLanguage.english), isNull);
    });

    test('National Heroes Day = huling Lunes ng Agosto', () {
      expect(DailyContext.holidayOn(DateTime(2026, 8, 31)), DailyContext.heroesDay);
      expect(DailyContext.holidayOn(DateTime(2026, 8, 24)), isNull);
      expect(DailyContext.holidayOn(DateTime(2027, 8, 30)), DailyContext.heroesDay);
      expect(DailyContext.holidayOn(DateTime(2027, 8, 23)), isNull);
      expect(slot(at(2026, 8, 31, 9)), 'holiday');
    });

    test('sweldo: 15 at 30, Pebrero = huling araw; nauuna sa araw ng linggo', () {
      expect(DailyContext.isPayday(DateTime(2026, 7, 15)), isTrue);
      expect(DailyContext.isPayday(DateTime(2026, 7, 30)), isTrue);
      expect(DailyContext.isPayday(DateTime(2026, 7, 31)), isFalse);
      expect(DailyContext.isPayday(DateTime(2026, 2, 28)), isTrue);
      expect(DailyContext.isPayday(DateTime(2028, 2, 29)), isTrue);
      expect(DailyContext.isPayday(DateTime(2028, 2, 28)), isFalse);
      expect(slot(at(2026, 7, 15, 9)), 'payday'); // Miyerkules
      expect(slot(at(2026, 6, 15, 9)), 'payday'); // Lunes
      expect(slot(at(2026, 7, 15, 2)), 'late_night');
    });

    test('christmas_season: Dis 1–23 sa Martes / Huwebes, hanggang 20:59', () {
      expect(slot(at(2026, 12, 17, 9)), 'christmas_season'); // Huwebes
      expect(slot(at(2026, 12, 22, 20)), 'christmas_season'); // Martes
      expect(slot(at(2026, 12, 17, 21)), 'night');
      expect(slot(at(2026, 12, 14, 9)), 'monday'); // araw ng linggo muna
      expect(slot(at(2026, 12, 15, 9)), 'payday');
      expect(slot(at(2026, 12, 8, 9)), 'christmas_season');
    });
  });

  group('agenda', () {
    test('alin: may natitira → agenda, may natapos lang → agenda_done, wala → agenda_empty', () {
      expect(DailyContext.agendaSlot(const DailyLoad(remindersLeft: 1)), 'agenda');
      expect(DailyContext.agendaSlot(const DailyLoad(tasksLeft: 2, tasksDone: 1)), 'agenda');
      expect(DailyContext.agendaSlot(const DailyLoad(tasksDone: 3)), 'agenda_done');
      expect(DailyContext.agendaSlot(DailyLoad.empty), 'agenda_empty');
    });

    test('{item} sa 3 wika', () {
      const both = DailyLoad(remindersLeft: 2, tasksLeft: 3);
      expect(DailyContext.agendaItem(both, ZoeLanguage.english), '2 reminders and 3 tasks');
      expect(DailyContext.agendaItem(both, ZoeLanguage.tagalog), '2 paalala at 3 gawain');
      expect(DailyContext.agendaItem(both, ZoeLanguage.both), '2 reminders at 3 tasks');
      expect(DailyContext.agendaItem(const DailyLoad(remindersLeft: 1), ZoeLanguage.english), '1 reminder');
      expect(DailyContext.agendaItem(const DailyLoad(tasksLeft: 1), ZoeLanguage.both), '1 task');
    });

    test('loadOf: reminders na mas huli sa oras ngayon lang', () {
      final l = DailyContext.loadOf(
        now: at(2026, 12, 13, 9, 30),
        reminderTimes: ['08:00', '09:30', '09:31', '15:00'],
        tasksLeft: 2,
        tasksDone: 1,
      );
      expect(l.remindersLeft, 2);
      expect(l.left, 4);
      expect(l.tasksDone, 1);
    });
  });

  group('tugma sa content', () {
    test('allSlots == DAILY_SLOTS ng tool/hope/check_hope.py', () {
      final src = File('tool/hope/check_hope.py').readAsStringSync();
      final names = <String>{};
      for (final v in ['DAILY_TIME', 'DAILY_GENTLE', 'DAILY_DAYS', 'DAILY_SPECIAL', 'DAILY_AGENDA']) {
        final m = RegExp('^$v = \\[([^\\]]*)\\]', multiLine: true).firstMatch(src);
        expect(m, isNotNull, reason: v);
        names.addAll(RegExp(r'"([a-z_]+)"').allMatches(m!.group(1)!).map((x) => x.group(1)!));
      }
      expect(DailyContext.allSlots, names);
    });

    test('allSlots == mga slot ng assets_src/hope/*/daily.json', () {
      for (final lang in ['english', 'tagalog', 'both']) {
        final pack = jsonDecode(File('assets_src/hope/$lang/daily.json').readAsStringSync())
            as Map<String, dynamic>;
        final slots = {for (final l in pack['lines'] as List) (l as Map)['slot'] as String};
        expect(slots, DailyContext.allSlots, reason: lang);
      }
    });

    test('bawat araw ng 2026–2027 × bawat oras → slot na nasa pickSlots', () {
      var d = DateTime(2026, 1, 1);
      while (d.year < 2028) {
        for (final h in [2, 8, 12, 15, 18, 22]) {
          for (final g in [false, true]) {
            final p = DailyContext.pick(DateTime(d.year, d.month, d.day, h), gentle: g);
            expect(DailyContext.pickSlots, contains(p.slot), reason: '$d $h $g');
            expect(p.slot == 'holiday', p.holiday != null, reason: '$d $h');
          }
        }
        d = DateTime(d.year, d.month, d.day + 1);
      }
    });
  });
}