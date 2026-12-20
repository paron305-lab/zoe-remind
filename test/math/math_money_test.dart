import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/math/math_money.dart';
import 'package:zoe_remind/ai/math/math_solver.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/math/math_money_test.dart
///
/// H6c (K2) — MathMoney (PURE, code lang): porsyento, diskwento, VAT, tip,
/// utang (diminishing + add-on), ipon, simple / compound interest.
void main() {
  String say(String q, [ZoeLanguage lang = ZoeLanguage.tagalog]) {
    final r = MathSolver.solve(q);
    expect(r, isNotNull, reason: q);
    return MathSolver.say(r!, lang);
  }

  String en(String q) => say(q, ZoeLanguage.english);

  double number(String q) {
    final r = MathMoney.solve(q);
    expect(r, isNotNull, reason: q);
    return r!.number!;
  }

  group('porsyento', () {
    const cases = {
      '20% of 500': '✅ 100',
      'ilan ang 20% ng 500?': '✅ 100',
      'how much is 20% of 150?': '✅ 30',
      '15 percent of 80': '✅ 12',
      '12.5% ng 2,000': '✅ 250',
      'what percent is 30 of 120': '✅ 25%',
      'ilang % ang 30 sa 120': '✅ 25%',
      '30 is what percent of 120?': '✅ 25%',
      'ilang porsyento ang 1 sa 3': '✅ ≈ 33.33%',
      '25 is 20% of what?': '✅ 125',
      '500 + 20%': '✅ 600',
      'increase 500 by 20%': '✅ 600',
      'bawasan ng 10% ang 800': '✅ 720',
    };
    cases.forEach((q, want) {
      test(q, () => expect(say(q), contains(want)));
    });

    test('pagbabago: tumaas / bumaba', () {
      expect(say('% increase from 40 to 50'), contains('✅ Tumaas ng 25%'));
      expect(en('percent change from 50 to 40'), contains('✅ Decrease of 20%'));
      expect(say('mula 40 naging 50 ilang porsyento?'), contains('25%'));
    });

    test('reverse may check', () {
      expect(say('25 is 20% of what?'), contains('Check: 20% ng 125 = 25 ✓'));
    });
  });

  group('diskwento, VAT, tip', () {
    test('diskwento → ₱ at tipid', () {
      expect(say('20% off 1500'), contains('✅ ₱1,200 (tipid ₱300)'));
      expect(en('price after 30 percent off of 1500 pesos'), contains('✅ ₱1,050 (you save ₱450)'));
      expect(say('20% discount sa ₱1,500'), contains('✅ ₱1,200'));
      expect(say('magkano ang 1500 less 20%?'), contains('✅ 1,200'));
    });

    test('VAT: dagdag, kasama na, hindi sinabi', () {
      final add = say('1000 + 12% VAT');
      expect(add, contains('✅ VAT ₱120 · Kabuuan ₱1,120'));
      expect(add, isNot(contains('12% VAT ng PH'))); // sinabi ang %
      expect(say('1120 VAT inclusive'), contains('✅ Bago VAT ₱1,000 · VAT ₱120'));
      expect(say('tanggalin ang vat sa 2240'), contains('Bago VAT ₱2,000'));
      final both = en('how much is the vat on 1120 pesos');
      expect(both, contains('₱134.40 (added)'));
      expect(both, contains('₱120 (already inside the price)'));
      expect(both, contains('PH VAT of 12% (as of 2026)'));
    });

    test('tip at hati', () {
      expect(say('10% tip on 850'), contains('✅ Kabuuan ₱935 (tip ₱85)'));
      expect(en('10% tip on 850 split 4'), contains('✅ ₱233.75 each (4 people) · total ₱935'));
      expect(say('tip 15% sa 1,200 hatiin sa 3 tao'), contains('₱460 bawat isa'));
    });
  });

  group('utang', () {
    test('diminishing balance: hulog, kabuuan, unang 3 buwan', () {
      final t = say('loan 100k at 12% for 24 months magkano monthly?');
      expect(t, contains('✅ Buwanang hulog ≈ ₱4,707.35'));
      expect(t, contains('Buwan 1: interest ₱1,000 · principal ₱3,707.35 · natitira ₱96,292.65'));
      expect(t, contains('Buwan 3:'));
      expect(t, isNot(contains('Buwan 4:')));
      expect(t, contains('Inakala kong 12% kada taon')); // walang "a year"
      expect(t, contains('hindi personal na payo'));
      expect(t, contains('"add-on"'));
      expect(number('loan 100k at 12% for 24 months magkano monthly?'), closeTo(4707.35, 0.01));
    });

    test('per year na sinabi → walang "inakala"', () {
      final t = en('utang 1.2M 7% a year 20 years, how much monthly?');
      expect(t, contains('Monthly payment ≈ ₱9,303.59'));
      expect(t, isNot(contains('I assumed')));
    });

    test('add-on: hulog + paghahambing + totoong rate', () {
      final t = say('utang 50k 1.5% a month add-on 12 months magkano hulog?');
      expect(t, contains('Interest = 50,000 × 1.5% × 12 buwan = ₱9,000'));
      expect(t, contains('✅ Buwanang hulog ≈ ₱4,916.67'));
      expect(t, contains('Kung diminishing balance sa parehong rate: ₱4,584/buwan'));
      expect(t, contains('Totoong rate ≈ 2.64% kada buwan'));
    });

    test('0% → hati lang', () {
      expect(say('loan 12000 at 0% for 12 months magkano monthly?'), contains('✅ Buwanang hulog ≈ ₱1,000'));
    });

    test('kulang → itanong (rate / buwan)', () {
      final t = say('utang 100k magkano monthly?');
      expect(t, contains('kailangan ko pa ang interest'));
      expect(t, contains('ilang buwan ang hulugan'));
      expect(say('loan 100k at 12% magkano monthly?'), isNot(contains('ang interest (hal.')));
    });
  });

  group('ipon', () {
    test('layunin + panahon', () {
      final t = say('ipon 50k in 10 months');
      expect(t, contains('✅ Mag-ipon ng ₱5,000 kada buwan'));
      expect(t, contains('≈ ₱1,153.85 kada linggo'));
      expect(en('save 10000 in 4 weeks, how much per week?'), contains('✅ Save ₱2,500 per week'));
      expect(en('save 24000 in 2 years'), contains('✅ Save ₱1,000 per month'));
    });

    test('hulog + layunin → gaano katagal', () {
      expect(say('save 2000 a month how long to 50k?'), contains('✅ 25 buwan (2 taon at 1 buwan)'));
      expect(en('ipon 500 a week until 3000, how long?'), contains('✅ 6 weeks'));
    });

    test('hulog + panahon (+ rate)', () {
      expect(say('save 2000 a month for 12 months magkano?'), contains('✅ Kabuuan ₱24,000'));
      final t = en('save 2000 a month for 5 years at 4%, magkano?');
      expect(t, contains('✅ Total ≈ ₱132,597.96'));
      expect(t, contains('interest ≈ ₱12,597.96'));
    });

    test('layunin + panahon + rate → kailangang hulog', () {
      expect(en('ipon 100k in 3 years at 5%, magkano monthly?'), contains('✅ Save ≈ ₱2,580.42 per month'));
    });
  });

  group('tubo (interest)', () {
    test('simple', () {
      expect(say('simple interest 10k 5% 3 years'), contains('✅ Tubo ₱1,500 · Kabuuan ₱11,500'));
    });

    test('compound monthly + bawat taon', () {
      final t = en('compound interest 10k 5% 3 years compounded monthly');
      expect(t, contains('✅ Total ≈ ₱11,614.72'));
      expect(t, contains('Year 1: ₱10,511.62'));
      expect(t, isNot(contains('Assumed compounded yearly')));
    });

    test('compound na walang dalas → yearly + sinasabi', () {
      expect(en('compound interest 10000 at 5% for 2 years'), contains('Assumed compounded yearly'));
    });

    test('hindi sinabi kung simple o compound → pareho', () {
      final t = say('magkano tubo ng 10000 at 5% for 3 years?');
      expect(t, contains('✅ Kabuuan ≈ ₱11,576.25'));
      expect(t, contains('Kung simple interest: ₱1,500'));
    });

    test('rate kada buwan', () {
      expect(en('simple interest 10000 at 1% a month for 6 months'), contains('✅ Interest ₱600'));
    });
  });

  group('hindi kuwenta (iba ang sasagot)', () {
    const none = [
      'utang ko kay mama 5000',
      'remind me to pay my loan payment of 5000 on the 15th',
      'may utang ako 50k, stressed na ako',
      'nakaipon na ako ng 5000 in 2 months',
      'I need to save 5000 by friday',
      'nakakuha ako ng 80% sa exam ng 50 items',
      'ano ang compound interest?',
      'ano ang 12% VAT?',
      'magkano ang 20% discount?',
      '30% chance of rain bukas?',
      'paalala bayaran utang 3000 sa sabado',
      'battery ko 20%',
      '20%',
    ];
    for (final q in none) {
      test(q, () => expect(MathMoney.solve(q), isNull, reason: q));
    }

    test('formula ng Antas 3 ay hindi kinukuha', () {
      expect(MathMoney.solve('simple interest i = ?, p = 1000, r = 5%, t = 2'), isNull);
    });

    test('lumang math ay hindi nagagalaw', () {
      expect(say('7 x 8'), contains('= 56'));
      expect(say('2x + 3 = 11'), contains('✅ x = 4'));
      expect(say('25 kPa to psi'), contains('psi'));
    });
  });

  test('pareho ang bilang ng linya sa EN at TL', () {
    for (final q in ['loan 100k at 12% for 24 months?', 'ipon 50k in 10 months', '20% off 1500', 'compound interest 10k 5% 3 years']) {
      final r = MathSolver.solve(q)!;
      expect(MathSolver.say(r, ZoeLanguage.english).split('\n').length, MathSolver.say(r, ZoeLanguage.tagalog).split('\n').length, reason: q);
    }
  });
}