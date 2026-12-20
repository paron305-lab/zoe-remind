import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/math/math_solver.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/math/math_solver_test.dart
///
/// H6b — MathSolver (PURE, code lang — walang Qwen): PEMDAS, fraction,
/// linear at quadratic equation, expand.
void main() {
  String say(String q, [ZoeLanguage lang = ZoeLanguage.tagalog]) {
    final r = MathSolver.solve(q);
    expect(r, isNotNull, reason: q);
    return MathSolver.say(r!, lang);
  }

  group('kuwenta (PEMDAS, eksakto)', () {
    const cases = {
      '(3 + 4) × 2 - 5': '= 9',
      '2 + 3 * 4': '= 14',
      '2^10': '= 1024',
      'what is 2^10?': '= 1024',
      '1/3 + 1/6': '= 1/2 (0.5)',
      '0.1 + 0.2': '= 0.3',
      '10 - 2 - 3': '= 5',
      '-3^2': '= -9',
      '(-3)^2': '= 9',
      '7 x 8': '= 56',
      'ano ang 3 squared plus 4 squared?': '= 25',
      '2 / 3': '= 2/3 (≈ 0.6667)',
      '1,000 + 250': '= 1250',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(say(e.key), endsWith(e.value)));
    }
    test('hatiin sa 0', () => expect(say('10 / (5 - 5)'), contains('Hindi puwedeng hatiin sa 0')));
  });

  group('linear equation', () {
    const cases = {
      '2x + 3 = 11': 'x = 4',
      'solve 2x + 3 = 11': 'x = 4',
      '3(x - 2) = x + 4': 'x = 5',
      'solve for y: 4y - 7 = 9': 'y = 4',
      'x/2 + 3 = 7': 'x = 8',
      '2.5x = 10': 'x = 4',
      '-x = 5': 'x = -5',
      '3x + 1 = 2': 'x = 1/3 (≈ 0.3333)',
      'i-solve mo ang 5n - 2 = 3n + 6': 'n = 4',
    };
    for (final e in cases.entries) {
      test(e.key, () {
        final out = say(e.key);
        expect(out, contains('✅ ${e.value}'), reason: out);
      });
    }
    test('may hakbang at check', () {
      final out = say('2x + 3 = 11');
      expect(out, contains('2x = 8'));
      expect(out, contains('Hatiin sa 2'));
      expect(out, contains('Check: 11 = 11 ✓'));
    });
    test('English', () {
      final out = say('2x + 3 = 11', ZoeLanguage.english);
      expect(out, contains('Divide by 2'));
      expect(out, contains('✅ x = 4'));
    });
    test('laging tama / walang sagot', () {
      expect(say('2x = 2x'), contains('kahit anong x'));
      expect(say('x + 1 = x + 2'), contains('walang sagot'));
    });
    test('"x = 5" → sagot lang', () => expect(say('x = 5'), '✅ x = 5'));
  });

  group('quadratic', () {
    test('dalawang sagot', () {
      final out = say('x^2 - 5x + 6 = 0');
      expect(out, contains('discriminant b² - 4ac = 1'));
      expect(out, contains('✅ x = 2 o x = 3'));
    });
    test('x² na simbolo + English', () {
      expect(say('x² - 5x + 6 = 0', ZoeLanguage.english), contains('x = 2 or x = 3'));
    });
    test('isang sagot (D = 0)', () => expect(say('x^2 - 4x + 4 = 0'), contains('✅ x = 2')));
    test('walang real na sagot + complex', () {
      final out = say('x² + 1 = 0');
      expect(out, contains('walang real na sagot'));
      expect(out, contains('Complex: x = ± i'));
      expect(say('x^2 + 2x + 5 = 0'), contains('Complex: x = -1 ± 2i'));
      expect(say('x^2 + x + 1 = 0'), contains('Complex: x ≈ -0.5 ± 0.866i'));
    });
    test('hindi buong ugat → tantiya', () => expect(say('x^2 - 2 = 0'), contains('x ≈ -1.4142 o x ≈ 1.4142')));
    test('may panaklong', () => expect(say('2(x+1)^2 = 8'), contains('x = -3 o x = 1')));
    test('x⁷ → lampas na', () => expect(say('x^7 = 1'), contains('Lampas na sa power 6')));
    test('1/x → numerical (Antas 2)', () => expect(say('1/x = 2'), contains('✅ x = 0.5')));
  });

  group('cubic hanggang degree 6 (Antas 1)', () {
    test('rational root test + hatiin', () {
      final out = say('x^3 - 6x^2 + 11x - 6 = 0');
      expect(out, contains('Rational root test'));
      expect(out, contains('(x - 1)(x² - 5x + 6)'));
      expect(out, contains('✅ x = 1 o x = 2 o x = 3'));
    });
    test('x³ = 8 → x = 2 (+ complex ng natira)', () {
      final out = say('x³ = 8');
      expect(out, contains('✅ x = 2'));
      expect(out, contains('Check: 8 = 8 ✓'));
    });
    test('quartic', () => expect(say('x^4 - 5x^2 + 4 = 0'), contains('✅ x = -2 o x = -1 o x = 1 o x = 2')));
    test('walang rational root → tantiya', () {
      expect(say('x^3 - 2 = 0'), contains('✅ x ≈ 1.2599'));
      expect(say('x^3 + x + 1 = 0'), contains('✅ x ≈ -0.6823'));
    });
  });

  group('inequality (Antas 1)', () {
    const cases = {
      '2x + 3 > 7': '✅ x > 2',
      '-3x + 1 <= 7': '✅ x ≥ -2',
      'x² - 5x + 6 ≤ 0': '✅ 2 ≤ x ≤ 3',
      'x^2 - 5x + 6 > 0': '✅ x < 2 o x > 3',
      'x^2 + 1 > 0': '✅ kahit anong x ay tama',
      'x^2 + 1 < 0': 'Walang x na tama',
      '(x-2)^2 > 0': '✅ x ≠ 2',
      '(x-2)^2 <= 0': '✅ x = 2',
      'x is greater than 4': '✅ x > 4',
      '5 > 3': 'totoo ✅',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(say(e.key), contains(e.value)));
    }
    test('negative → baliktad ang sign', () => expect(say('-3x + 1 <= 7'), contains('baliktad ang sign')));
  });

  group('absolute value (Antas 1)', () {
    test('|2x - 1| = 5', () {
      final out = say('|2x - 1| = 5');
      expect(out, contains('Kaso 1: 2x - 1 = 5 → x = 3'));
      expect(out, contains('Kaso 2: 2x - 1 = -5 → x = -2'));
      expect(out, contains('✅ x = -2 o x = 3'));
    });
    test('negative na kanan → walang sagot', () => expect(say('|x + 3| = -2'), contains('Walang sagot')));
    test('tinatanggal ang hindi puwede', () {
      final out = say('|x - 1| = 2x');
      expect(out, contains('Hindi puwede ang x = -1'));
      expect(out, contains('✅ x = 1/3'));
    });
    test('|numero| sa loob ng equation', () => expect(say('x + |-3| = 5'), contains('✅ x = 2')));
  });

  group('sistema ng equation (Antas 1)', () {
    test('2 variable (Cramer)', () {
      final out = say('2x + y = 5, x - y = 1');
      expect(out, contains('D = (2)(-1) - (1)(1) = -3'));
      expect(out, contains('✅ x = 2, y = 1'));
      expect(out, contains('Check: 5 = 5 · 1 = 1 ✓'));
    });
    test('"and" / "at"', () {
      expect(say('solve x + y = 10 and x - y = 2'), contains('✅ x = 6, y = 4'));
      expect(say('x + y = 10 at x - y = 2'), contains('✅ x = 6, y = 4'));
    });
    test('3 variable', () => expect(say('x + y + z = 6, x - y + z = 2, 2x + y - z = 1'), contains('✅ x = 1, y = 2, z = 3')));
    test('walang hanggan / walang sagot', () {
      expect(say('x + y = 2, 2x + 2y = 4'), contains('walang hanggang dami'));
      expect(say('x + y = 2, x + y = 3'), contains('walang sagot'));
    });
    test('hindi linear', () => expect(say('x + y = 3, x*y = 2'), contains('linear lang')));
  });

  group('Antas 2 — engineering calc', () {
    const cases = {
      'sin 30': 'sin(30°) = 0.5',
      'cos(60°)': '= 0.5',
      'tan(45)': '= 1',
      'sin(pi/6)': '= 0.5',
      'asin(0.5)': '= 30',
      'log 1000': '= 3',
      'ln(e^2)': '= 2',
      'log2(8)': '= 3',
      'log(8, 2)': '= 3',
      'sqrt(2)': '= 1.41421',
      'cbrt(27)': '= 3',
      '5!': '5! = 120',
      '√16 + 3!': '✅ √16 + 3! = 10',
      '2pi': '2π = 6.28319',
      'pi * 5^2': '= 78.5398',
      '3.2e-6 * 4.5e3': '= 0.0144',
      '6.02 x 10^23 / 2': '= 3.01 × 10²³',
      'what is 2 sin 30?': '✅ 2 sin 30 = 1',
      'abs(-7.5)': '= 7.5',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(say(e.key), contains(e.value)));
    }
    test('wala sa domain', () {
      for (final q in ['ln(-1)', 'sqrt(-4)', 'tan(90)']) {
        expect(say(q), contains('Wala sa domain'), reason: q);
      }
    });
    test('equation na may function (numerical)', () {
      expect(say('2^x = 50'), contains('✅ x ≈ 5.64386'));
      expect(say('ln(x) = 3'), contains('✅ x ≈ 20.0855'));
      expect(say('e^x = 10'), contains('✅ x ≈ 2.30259'));
      expect(say('x^x = 100'), contains('✅ x ≈ 3.59729'));
      expect(say('sin(x) = 0.5'), contains('✅ x = 30° o x = 150°'));
      expect(say('cos x = 0'), contains('✅ x = 90° o x = 270°'));
      expect(say('2^x = 50'), contains('Check'));
    });
  });

  group('Antas 2 — unit conversion', () {
    const cases = {
      '25 kPa to psi': '✅ 25 kPa = 3.62594 psi',
      '25 kpa to psi': '✅ 25 kPa = 3.62594 psi',
      '5 mA to A': '✅ 5 mA = 0.005 A',
      '5 ma to a': '✅ 5 mA = 0.005 A',
      '100 km/h to m/s': '✅ 100 km/h = 27.7778 m/s',
      '37 °C to °F': '✅ 37 °C = 98.6 °F',
      '98.6 F to C': '✅ 98.6 °F = 37 °C',
      '300 K to C': '✅ 300 K = 26.85 °C',
      'convert 10 ft to m': '✅ 10 ft = 3.048 m',
      'how many cm in 5 inches': '✅ 5 in = 12.7 cm',
      'how many cm in an inch': '✅ 1 in = 2.54 cm',
      'ilang kg ang 150 lb': '✅ 150 lb = 68.0389 kg',
      '1 GB to MB': '✅ 1 GB = 1000 MB',
      '2 hours to minutes': '✅ 2 h = 120 min',
      '5 hp to kW': '✅ 5 hp = 3.7285 kW',
      '10 kΩ to Ω': '✅ 10 kΩ = 10000 Ω',
      '100 uF to nF': '✅ 100 µF = 100000 nF',
      '1 kWh to J': '✅ 1 kWh = 3600000 J',
      '1 acre to m2': '✅ 1 acre = 4046.86 m²',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(say(e.key), contains(e.value)));
    }
    test('may hakbang + check', () {
      final out = say('25 kPa to psi');
      expect(out, contains('Gawing SI: 25 kPa × 1000 = 25000 Pa'));
      expect(out, contains('Check: 3.62594 psi = 25 kPa ✓'));
      expect(say('37 °C to °F'), contains('°F = °C × 9/5 + 32'));
    });
    test('magkaibang uri', () => expect(say('25 kPa to m'), contains('magkaibang uri')));
    test('hindi unit / hindi math', () {
      for (final q in ['5 days to go', 'remind me at 5 pm', 'sin', 'cos ka', 'hello world', 'what is log?']) {
        expect(MathSolver.solve(q), isNull, reason: q);
      }
    });
  });

  group('expand / simplify', () {
    test('(x + 2)(x + 3)', () => expect(say('(x + 2)(x + 3)'), endsWith('= x² + 5x + 6')));
    test('2x + 3x - x', () => expect(say('simplify 2x + 3x - x'), endsWith('= 4x')));
    test('(a - 1)^2', () => expect(say('expand (a - 1)^2'), endsWith('= a² - 2a + 1')));
  });

  group('hindi math → null', () {
    for (final q in [
      'hello',
      'remind me at 3/4',
      '5',
      '3x',
      '5k',
      'ano ang x?',
      '0917-123-4567',
      'meeting at 10am',
      'x-ray',
      'plan b-2',
      '2 + 2 = 4',
      'x + y = 3',
      '',
    ]) {
      test('"$q"', () => expect(MathSolver.solve(q), isNull));
    }
  });

  test('Frac', () {
    expect(Frac.parse('2.5'), Frac(BigInt.from(5), BigInt.two));
    expect(Frac.from(9).sqrtExact(), Frac.from(3));
    expect(Frac.from(8).sqrtExact(), isNull);
    expect((Frac.from(1) / Frac.from(3)).show(), '1/3 (≈ 0.3333)');
  });
}