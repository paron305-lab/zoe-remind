import 'dart:math' as math;

import 'package:zoe_remind/ai/math/math_core.dart';

/// Isang linya ng paliwanag: (English, Tagalog).
typedef MathLine = (String, String);

/// H6b — Algebra+ ng MathSolver (Antas 1). PURE, code lang.
///   • [rootsOf]: lahat ng sagot ng polynomial = 0 hanggang degree 6
///     (quadratic formula · rational root test + hatiin · numerical na tantiya ·
///     complex na sagot ng quadratic)
///   • [inequality]: 2x + 3 > 7 · x² - 5x + 6 ≤ 0
///   • [absolute]: |2x - 1| = 5
///   • [system]: 2x + y = 5, x - y = 1 (2 o 3 variable, Cramer's rule)
class MathAlgebra {
  MathAlgebra._();

  // ───────────────────────── polynomial = 0 ─────────────────────────

  static PolyRoots rootsOf(Poly p, String v) {
    final steps = <MathLine>[];
    final d = p.degree;
    if (d == 0) {
      return p.isZero ? PolyRoots.identity() : PolyRoots.none();
    }
    if (d == 1) {
      final x = -p[0] / p[1];
      return PolyRoots([Root.exact(x)], steps);
    }
    var rest = p;
    final roots = <Root>[];
    if (d >= 3) {
      steps.add(('Standard form: ${p.show(v)} = 0', 'Ayusin: ${p.show(v)} = 0'));
      // Rational root test (±p/q) → hatiin, ulit hanggang quadratic.
      while (rest.degree >= 3) {
        final r = _rationalRoot(rest);
        if (r == null) break;
        rest = rest.divideByRoot(r);
        roots.add(Root.exact(r));
        final factor = Poly({1: Frac.one, 0: -r}).show(v);
        steps.add((
          'Rational root test (±p/q): $v = ${r.short()} works → divide: ($factor)(${rest.show(v)}) = 0',
          'Rational root test (±p/q): tama ang $v = ${r.short()} → hatiin: ($factor)(${rest.show(v)}) = 0',
        ));
      }
    }
    (Frac, Root)? complex;
    if (rest.degree == 2) {
      final q = _quadratic(rest, v, steps, numbered: d == 2);
      roots.addAll(q.$1);
      complex = q.$2;
    } else if (rest.degree == 1) {
      roots.add(Root.exact(-rest[0] / rest[1]));
    } else if (rest.degree >= 3) {
      final found = _numericRoots(rest);
      steps.add((
        found.isEmpty
            ? 'No more rational roots; ${rest.show(v)} = 0 has no other real solution.'
            : 'No more rational roots → numerical search (bisection) of ${rest.show(v)} = 0',
        found.isEmpty
            ? 'Wala nang rational root; walang iba pang real na sagot ang ${rest.show(v)} = 0.'
            : 'Wala nang rational root → numerical na paghahanap (bisection) sa ${rest.show(v)} = 0',
      ));
      roots.addAll(found);
    }
    return PolyRoots(_sortUnique(roots), steps, complex: complex);
  }

  /// ax² + bx + c = 0 → (mga real na sagot, complex na pares kung D < 0).
  static (List<Root>, (Frac, Root)?) _quadratic(Poly p, String v, List<MathLine> steps, {required bool numbered}) {
    final a = p[2], b = p[1], c = p[0];
    final disc = b * b - Frac.from(4) * a * c;
    if (numbered) steps.add(('Standard form: ${p.show(v)} = 0', 'Ayusin: ${p.show(v)} = 0'));
    final abc = 'a = ${a.short()}, b = ${b.short()}, c = ${c.short()} → discriminant b² - 4ac = ${disc.short()}';
    steps.add((abc, abc));
    final two = Frac.from(2) * a;
    if (disc.isNegative) {
      final re = -b / two;
      final im = (-disc).sqrtExact();
      final imRoot = im != null ? Root.exact((im / two).abs) : Root.approx(math.sqrt(-disc.toDouble()) / two.toDouble().abs());
      return (const <Root>[], (re, imRoot));
    }
    steps.add(('$v = (-b ± √(b² - 4ac)) / 2a', '$v = (-b ± √(b² - 4ac)) / 2a'));
    if (disc.isZero) return ([Root.exact(-b / two)], null);
    final s = disc.sqrtExact();
    if (s != null) return ([Root.exact((-b - s) / two), Root.exact((-b + s) / two)], null);
    final sq = math.sqrt(disc.toDouble());
    final av = two.toDouble(), bv = b.toDouble();
    return ([Root.approx((-bv - sq) / av), Root.approx((-bv + sq) / av)], null);
  }

  /// Rational root (±p/q) ng polynomial, o null.
  static Frac? _rationalRoot(Poly p) {
    if (p[0].isZero) return Frac.zero;
    // Gawing buong numero ang coefficients.
    var lcm = BigInt.one;
    for (final k in p.powers) {
      final d = p[k].d;
      lcm = lcm * d ~/ lcm.gcd(d);
    }
    final a0 = (p[0] * Frac(lcm, BigInt.one)).n.abs();
    final an = (p[p.degree] * Frac(lcm, BigInt.one)).n.abs();
    if (a0 > BigInt.from(10000000) || an > BigInt.from(10000000)) return null;
    final ps = _divisors(a0.toInt()), qs = _divisors(an.toInt());
    final seen = <Frac>{};
    for (final q in qs) {
      for (final pp in ps) {
        for (final sign in const [1, -1]) {
          final r = Frac(BigInt.from(sign * pp), BigInt.from(q));
          if (!seen.add(r)) continue;
          if (p.at(r).isZero) return r;
        }
      }
    }
    return null;
  }

  static List<int> _divisors(int n) {
    if (n == 0) return const [1];
    final out = <int>[];
    for (var i = 1; i * i <= n; i++) {
      if (n % i == 0) {
        out.add(i);
        if (i != n ~/ i) out.add(n ~/ i);
      }
    }
    out.sort();
    return out;
  }

  /// Mga real na sagot (tantiya) sa pamamagitan ng sign change + bisection.
  static List<Root> _numericRoots(Poly p) {
    final n = p.degree;
    final lead = p[n].toDouble();
    var bound = 1.0;
    for (final k in p.powers) {
      if (k == n) continue;
      bound = math.max(bound, 1 + (p[k].toDouble() / lead).abs());
    }
    const steps = 6000;
    final out = <double>[];
    double f(double x) => p.atD(x);
    var x0 = -bound, f0 = f(x0);
    for (var i = 1; i <= steps; i++) {
      final x1 = -bound + 2 * bound * i / steps;
      final f1 = f(x1);
      if (f0 == 0) {
        out.add(x0);
      } else if (f0 * f1 < 0) {
        var lo = x0, hi = x1, flo = f0;
        for (var k = 0; k < 200; k++) {
          final mid = (lo + hi) / 2;
          final fm = f(mid);
          if (flo * fm <= 0) {
            hi = mid;
          } else {
            lo = mid;
            flo = fm;
          }
        }
        out.add((lo + hi) / 2);
      }
      x0 = x1;
      f0 = f1;
    }
    return [for (final x in out) Root.approx(x)];
  }

  static List<Root> _sortUnique(List<Root> roots) {
    final sorted = [...roots]..sort((a, b) => a.value.compareTo(b.value));
    final out = <Root>[];
    for (final r in sorted) {
      if (out.isNotEmpty && (out.last.value - r.value).abs() < 1e-9) continue;
      out.add(r);
    }
    return out;
  }

  // ───────────────────────── inequality ─────────────────────────

  /// [left] [op] [right] — op: <, <=, >, >=.
  static InequalityResult inequality(Poly left, Poly right, String op, String v) {
    final p = left - right;
    final steps = <MathLine>[];
    final less = op.startsWith('<');
    final inclusive = op.endsWith('=');
    bool holds(double x) {
      final y = p.atD(x);
      if (y.abs() < 1e-12) return inclusive;
      return less ? y < 0 : y > 0;
    }

    final d = p.degree;
    if (d == 0) {
      final ok = holds(0);
      return InequalityResult(steps, ok ? const ('every value of', 'lahat ng') : null, all: ok);
    }
    if (d == 1) {
      final a = left[1] - right[1];
      final c = right[0] - left[0];
      final shown = _sym(op);
      steps.add((
        'Put $v on one side, numbers on the other: ${_term(a, v)} $shown ${c.short()}',
        'Ilipat ang $v sa isang panig, ang numero sa kabila: ${_term(a, v)} $shown ${c.short()}',
      ));
      var finalOp = op;
      if (a.isNegative) {
        finalOp = _flip(op);
        steps.add((
          'Divide by ${a.short()} — negative, so the sign flips: $v ${_sym(finalOp)} ${(c / a).short()}',
          'Hatiin sa ${a.short()} — negative, kaya baliktad ang sign: $v ${_sym(finalOp)} ${(c / a).short()}',
        ));
      } else if (a != Frac.one) {
        steps.add(('Divide by ${a.short()}', 'Hatiin sa ${a.short()}'));
      }
      final ans = '$v ${_sym(finalOp)} ${(c / a).show()}';
      return InequalityResult(steps, (ans, ans));
    }
    steps.add(('Standard form: ${p.show(v)} ${_sym(op)} 0', 'Ayusin: ${p.show(v)} ${_sym(op)} 0'));
    final roots = rootsOf(p, v).roots;
    steps.add(
      roots.isEmpty
          ? ('No real roots — the sign is the same everywhere.', 'Walang real na root — pareho ang sign kahit saan.')
          : (
              'Roots: ${roots.map((r) => '$v = ${r.short()}').join(', ')}',
              'Mga root: ${roots.map((r) => '$v = ${r.short()}').join(', ')}',
            ),
    );
    if (roots.isNotEmpty) {
      steps.add(('Test the sign between the roots', 'Subukan ang sign sa bawat pagitan ng mga root'));
    }
    // Mga rehiyon at punto: region0, point0, region1, …, regionK
    final xs = [for (final r in roots) r.value];
    final items = <(bool, int, bool)>[]; // (punto ba, index, tama ba)
    for (var i = 0; i <= xs.length; i++) {
      final mid = xs.isEmpty
          ? 0.0
          : i == 0
              ? xs.first - 1
              : i == xs.length
                  ? xs.last + 1
                  : (xs[i - 1] + xs[i]) / 2;
      items.add((false, i, holds(mid)));
      if (i < xs.length) items.add((true, i, inclusive));
    }
    final parts = <(String, String)>[];
    var i = 0;
    while (i < items.length) {
      if (!items[i].$3) {
        i++;
        continue;
      }
      var j = i;
      while (j + 1 < items.length && items[j + 1].$3) {
        j++;
      }
      parts.add(_interval(items[i], items[j], roots, v));
      i = j + 1;
    }
    if (parts.isEmpty) return InequalityResult(steps, null);
    if (parts.length == 1 && parts.single.$1 == '*') {
      return InequalityResult(steps, const ('every value of', 'lahat ng'), all: true);
    }
    // "x < 2 o x > 2" → "x ≠ 2"
    if (parts.length == 2) {
      final a = RegExp('^$v < (.+)\$').firstMatch(parts[0].$1);
      final b = RegExp('^$v > (.+)\$').firstMatch(parts[1].$1);
      if (a != null && b != null && a[1] == b[1]) {
        return InequalityResult(steps, ('$v ≠ ${a[1]} (every value except ${a[1]})', '$v ≠ ${a[1]} (kahit ano maliban sa ${a[1]})'));
      }
    }
    return InequalityResult(steps, (
      parts.map((e) => e.$1).join(' or '),
      parts.map((e) => e.$2).join(' o '),
    ));
  }

  static (String, String) _interval((bool, int, bool) a, (bool, int, bool) b, List<Root> roots, String v) {
    final n = roots.length;
    String? lo, hi;
    var loIn = false, hiIn = false;
    if (a.$1) {
      lo = roots[a.$2].short();
      loIn = true;
    } else if (a.$2 > 0) {
      lo = roots[a.$2 - 1].short();
    }
    if (b.$1) {
      hi = roots[b.$2].short();
      hiIn = true;
    } else if (b.$2 < n) {
      hi = roots[b.$2].short();
    }
    if (lo == null && hi == null) return ('*', '*');
    if (a.$1 && b.$1 && a.$2 == b.$2) {
      final s = '$v = $lo';
      return (s, s);
    }
    final String s;
    if (lo == null) {
      s = '$v ${hiIn ? '≤' : '<'} $hi';
    } else if (hi == null) {
      s = '$v ${loIn ? '≥' : '>'} $lo';
    } else {
      s = '$lo ${loIn ? '≤' : '<'} $v ${hiIn ? '≤' : '<'} $hi';
    }
    return (s.replaceAll('≈ ', '≈'), s.replaceAll('≈ ', '≈'));
  }

  static String _sym(String op) => switch (op) {
        '<=' => '≤',
        '>=' => '≥',
        _ => op,
      };

  static String _flip(String op) => switch (op) {
        '<' => '>',
        '>' => '<',
        '<=' => '>=',
        _ => '<=',
      };

  static String _term(Frac a, String v) {
    if (a == Frac.one) return v;
    if (a == -Frac.one) return '-$v';
    final sh = a.short();
    return sh.contains('/') ? '($sh)$v' : '$sh$v';
  }

  // ───────────────────────── absolute value ─────────────────────────

  /// |[inner]| = [rhs].
  static AbsResult absolute(Poly inner, Poly rhs, String v) {
    final steps = <MathLine>[];
    if (rhs.isConstant && rhs.constant.isNegative) {
      steps.add((
        "An absolute value can't be negative (${rhs.constant.short()}).",
        'Hindi puwedeng negative ang absolute value (${rhs.constant.short()}).',
      ));
      return AbsResult(steps, const []);
    }
    final i = inner.show(v), r = rhs.show(v);
    final case1 = rootsOf(inner - rhs, v).roots;
    final case2 = rootsOf(inner + rhs, v).roots;
    String list(List<Root> rs) => rs.isEmpty ? '—' : rs.map((x) => '$v = ${x.short()}').join(', ');
    steps.add(('Case 1: $i = $r → ${list(case1)}', 'Kaso 1: $i = $r → ${list(case1)}'));
    final neg = rhs.isConstant ? (-rhs.constant).short() : '-($r)';
    steps.add(('Case 2: $i = $neg → ${list(case2)}', 'Kaso 2: $i = $neg → ${list(case2)}'));
    final good = <Root>[];
    for (final x in _sortUnique([...case1, ...case2])) {
      final lhs = inner.atD(x.value).abs(), right = rhs.atD(x.value);
      if (right < -1e-9 || (lhs - right).abs() > 1e-6 * math.max(1, right.abs())) {
        steps.add((
          '$v = ${x.short()} does not work (the right side would be negative).',
          'Hindi puwede ang $v = ${x.short()} (magiging negative ang kanang panig).',
        ));
        continue;
      }
      good.add(x);
    }
    return AbsResult(steps, good);
  }

  // ───────────────────────── sistema ng equation ─────────────────────────

  /// Mga equation (kaliwa, kanan). 2 o 3 variable; kasing-dami ng equation.
  static SystemResult system(List<(Lin, Lin)> eqs) {
    final rows = [for (final (l, r) in eqs) l - r]; // Σ a·v + c = 0
    final vars = {for (final row in rows) ...row.coef.keys}.toList()..sort();
    final n = eqs.length;
    if (vars.length != n || n < 2 || n > 3) throw const MathFail(MathError.mismatch);
    final a = [
      for (final row in rows) [for (final v in vars) row[v]],
    ];
    final b = [for (final row in rows) -row.c];
    final steps = <MathLine>[];
    final det = _det(a);
    final detLine = n == 2
        ? 'D = (${a[0][0].short()})(${a[1][1].short()}) - (${a[0][1].short()})(${a[1][0].short()}) = ${det.short()}'
        : 'D = det(coefficients) = ${det.short()}';
    steps.add((detLine, detLine));
    if (det.isZero) {
      final consistent = _consistent(a, b);
      steps.add(
        consistent
            ? ('D = 0 and the equations agree → infinitely many solutions.', 'D = 0 at magkatugma ang mga equation → walang hanggang dami ng sagot.')
            : ('D = 0 and the equations contradict → no solution.', 'D = 0 at magkasalungat ang mga equation → walang sagot.'),
      );
      return SystemResult(steps, vars, null, infinite: consistent);
    }
    final values = <String, Frac>{};
    for (var k = 0; k < n; k++) {
      final m = [
        for (var i = 0; i < n; i++) [for (var j = 0; j < n; j++) j == k ? b[i] : a[i][j]],
      ];
      final dk = _det(m);
      values[vars[k]] = dk / det;
      final line = 'D${_sub(vars[k])} = ${dk.short()} → ${vars[k]} = D${_sub(vars[k])} / D = ${(dk / det).short()}';
      steps.add((line, line));
    }
    return SystemResult(steps, vars, values);
  }

  static String _sub(String v) => const {'x': 'ₓ', 'y': 'ᵧ'}[v] ?? v;

  static Frac _det(List<List<Frac>> m) {
    if (m.length == 2) return m[0][0] * m[1][1] - m[0][1] * m[1][0];
    var sum = Frac.zero;
    for (var j = 0; j < 3; j++) {
      final minor = [
        for (var i = 1; i < 3; i++) [for (var k = 0; k < 3; k++) if (k != j) m[i][k]],
      ];
      final term = m[0][j] * _det(minor);
      sum = j.isEven ? sum + term : sum - term;
    }
    return sum;
  }

  /// Magkatugma ba ang sistema kapag D = 0 (rank ng A == rank ng [A|b])?
  static bool _consistent(List<List<Frac>> a, List<Frac> b) {
    final rows = [
      for (var i = 0; i < a.length; i++) [...a[i], b[i]],
    ];
    final cols = a.first.length;
    var r = 0;
    for (var c = 0; c < cols && r < rows.length; c++) {
      final p = rows.indexWhere((row) => !row[c].isZero, r);
      if (p < 0) continue;
      final tmp = rows[r];
      rows[r] = rows[p];
      rows[p] = tmp;
      for (var i = 0; i < rows.length; i++) {
        if (i == r || rows[i][c].isZero) continue;
        final f = rows[i][c] / rows[r][c];
        rows[i] = [for (var k = 0; k <= cols; k++) rows[i][k] - f * rows[r][k]];
      }
      r++;
    }
    for (final row in rows) {
      final allZero = row.take(cols).every((x) => x.isZero);
      if (allZero && !row[cols].isZero) return false;
    }
    return true;
  }
}

class PolyRoots {
  PolyRoots(this.roots, this.steps, {this.complex})
      : identity = false,
        none = false;
  PolyRoots.identity()
      : roots = const [],
        steps = const [],
        complex = null,
        identity = true,
        none = false;
  PolyRoots.none()
      : roots = const [],
        steps = const [],
        complex = null,
        identity = false,
        none = true;

  final List<Root> roots;
  final List<MathLine> steps;

  /// Quadratic na D < 0: re ± im·i.
  final (Frac, Root)? complex;
  final bool identity;
  final bool none;
}

class InequalityResult {
  const InequalityResult(this.steps, this.answer, {this.all = false});
  final List<MathLine> steps;

  /// (EN, TL) o null kapag walang sagot.
  final (String, String)? answer;
  final bool all;
}

class AbsResult {
  const AbsResult(this.steps, this.roots);
  final List<MathLine> steps;
  final List<Root> roots;
}

class SystemResult {
  SystemResult(this.steps, this.vars, this.values, {this.infinite = false});
  final List<MathLine> steps;
  final List<String> vars;
  final Map<String, Frac>? values;
  final bool infinite;
}