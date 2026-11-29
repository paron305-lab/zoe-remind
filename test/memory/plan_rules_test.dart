import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/memory/plan_rules.dart';

/// Takbuhin:  flutter test test/memory/plan_rules_test.dart
///
/// P2 — balak + kailan na nakakalat sa kuwento → kusang natatandaan.
void main() {
  // Miyerkules, Nov 25 2026, 10:00 AM.
  final now = DateTime(2026, 11, 25, 10, 0);
  final wed = DateTime(2026, 11, 25);
  final thu = DateTime(2026, 11, 26);
  final fri = DateTime(2026, 11, 27);
  final sat = DateTime(2026, 11, 28);

  group('read — balak na may kailan', () {
    final cases = <String, (String, DateTime, TimeOfDay?)>{
      'alam mo zoe naglalakad ako may nakita akong bagong store, gusto ko puntahan yun bukas': (
        'Naglalakad ako may nakita akong bagong store — gusto ko puntahan yun',
        thu,
        null,
      ),
      "hey zoe when I'm hungry I just grab some noodles but I forgot I need to do groceries tomorrow": (
        'I need to do groceries',
        thu,
        null,
      ),
      'pupunta ako sa mall mamayang gabi': ('Pupunta ako sa mall', wed, null),
      'kailangan kong magbayad ng kuryente sa Sabado': ('Kailangan kong magbayad ng kuryente', sat, null),
      'bibili ako ng regalo para kay mama sa Biyernes 7pm': (
        'Bibili ako ng regalo para kay mama',
        fri,
        const TimeOfDay(hour: 19, minute: 0),
      ),
      'manonood ako ng sine this weekend': ('Manonood ako ng sine', sat, null),
      'mag-grocery ako bukas ng umaga': ('Mag-grocery ako', thu, null),
      'gusto kong mag-gym bukas 6pm': ('Gusto kong mag-gym', thu, const TimeOfDay(hour: 18, minute: 0)),
      'kailangan ko mag-review mamayang 7pm': (
        'Kailangan ko mag-review',
        wed,
        const TimeOfDay(hour: 19, minute: 0),
      ),
      // Oras lang: mamaya pa → ngayon; lumipas na → bukas.
      'kailangan kong tawagan si lola ng 3pm': (
        'Kailangan kong tawagan si lola',
        wed,
        const TimeOfDay(hour: 15, minute: 0),
      ),
      'kailangan kong tawagan si lola ng 8am': (
        'Kailangan kong tawagan si lola',
        thu,
        const TimeOfDay(hour: 8, minute: 0),
      ),
      'bkas pala kailangan kong mag-review para sa exam': ('Kailangan kong mag-review para sa exam', thu, null),
    };
    cases.forEach((input, want) {
      test('"$input"', () {
        final p = PlanRules.read(input, now: now);
        expect(p, isNotNull);
        expect(p!.text, want.$1);
        expect(ZoeDate.key(p.day), ZoeDate.key(want.$2));
        expect(p.time, want.$3);
        expect(PlanRules.matches(ChatRouter.clean(input)), isTrue);
      });
    });
  });

  group('read — HINDI plan', () {
    for (final q in [
      'gusto ko subukan yung ramen dun someday', // walang kailan (v2)
      'kailangan ko mag-review ngayon', // ngayon mismo
      'kailangan ko bang pumunta bukas?', // tanong
      'pupunta ka ba bukas?',
      'si mama pupunta bukas', // tungkol sa iba
      'kung may pera ako bibili ako bukas', // kung
      'pumunta ako sa mall kahapon', // nakaraan
      'hindi ako pupunta bukas', // hindi
      "I'll do it later", // malabo
      "I'll call you later", // kay Zoe
      'gusto kitang makita bukas',
      'kakain ako mamaya', // karaniwang gawain ngayong araw
      "I'm going to sleep later",
      'kailangan ko ng reminder bukas', // utos na gumawa ng item
      'meeting kay boss 3pm bukas', // walang balak na salita (tatanungin pa rin)
    ]) {
      test('"$q"', () {
        expect(PlanRules.read(q, now: now), isNull);
        expect(PlanRules.matches(ChatRouter.clean(q)), isFalse);
      });
    }
  });

  group('title — para sa reminder / task', () {
    final cases = {
      'Kailangan kong magbayad ng kuryente': 'Magbayad ng kuryente',
      'I need to do groceries': 'Do groceries',
      'Gusto ko puntahan yun': 'Puntahan yun',
      'Pupunta ako sa mall': 'Pupunta ako sa mall',
    };
    cases.forEach((input, want) {
      test('"$input" → "$want"', () => expect(PlanRules.title(input), want));
    });
  });

  group('whenLabel', () {
    test('Tagalog', () {
      expect(PlanRules.whenLabel(wed, null, now: now, english: false), 'mamaya');
      expect(PlanRules.whenLabel(thu, null, now: now, english: false), 'bukas');
      expect(PlanRules.whenLabel(sat, null, now: now, english: false), 'sa Sabado');
      expect(PlanRules.whenLabel(DateTime(2026, 12, 5), null, now: now, english: false), 'sa Dec 5');
      expect(
          PlanRules.whenLabel(thu, const TimeOfDay(hour: 19, minute: 0), now: now, english: false),
          'bukas, 7:00 PM');
    });
    test('English', () {
      expect(PlanRules.whenLabel(wed, null, now: now, english: true), 'later today');
      expect(PlanRules.whenLabel(thu, null, now: now, english: true), 'tomorrow');
      expect(PlanRules.whenLabel(sat, null, now: now, english: true), 'on Saturday');
    });
  });

  test('ChatRouter → plan (hindi askKind) para sa "kailangan kong… bukas"', () {
    expect(ChatRouter.of('need kong magbayad ng renta bukas').route, ZoeRoute.plan);
    expect(ChatRouter.of('I should pay the electric bill tomorrow').route, ZoeRoute.plan);
    // Walang kailan → tanong pa rin kung reminder / task / note.
    expect(ChatRouter.of('kailangan ko pang mag-review para sa exam').route, ZoeRoute.askKind);
    // Malinaw na utos → reminder pa rin.
    expect(ChatRouter.of('remind me tomorrow to buy milk').route, ZoeRoute.reminder);
    // Pagod → feeling muna.
    expect(ChatRouter.of('pagod na ako, kailangan ko pang mag-review bukas').route, ZoeRoute.feeling);
  });
}