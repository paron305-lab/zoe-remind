import 'dart:math' as math;

import 'package:zoe_remind/ai/math/math_algebra.dart' show MathLine;
import 'package:zoe_remind/ai/math/math_calc.dart';
import 'package:zoe_remind/ai/math/math_core.dart';

/// H6b — Professional na math ng MathSolver (Antas 3). PURE, code lang.
///
///   Matrix:      "det [[1,2],[3,4]]" · "inverse [1 2; 3 4]" · "[[1,2],[3,4]] * [[5,6],[7,8]]"
///                "transpose [[1,2,3],[4,5,6]]"
///   Derivative:  "derivative of x^3 + 2x" · "d/dx x^2 at x = 3" · "derivative of sin(x) at x = 0"
///   Integral:    "integral of x^2 from 0 to 2" · "integrate 3x^2 + 1" · "integral of sin(x) from 0 to pi"
///   Statistics:  "mean of 2, 4, 6, 8" · "median 5 1 3" · "std dev of 2,4,4,4,5,5,7,9" · "stats 1 2 3 4"
///   Formula:     "ohm's law I = 2, R = 5" · "kinetic energy m = 2, v = 3" · "V = IR, I = 2, R = 5"
class MathPro {
  MathPro._();

  /// Antas 3 ba ang [text]? null = hindi.
  static List<MathLine>? solve(String text) {
    final s = text
        .toLowerCase()
        .replaceAll('×', '*')
        .replaceAll('−', '-')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[?]+$'), '')
        .trim();
    if (s.isEmpty) return null;
    try {
      if (s.contains('[')) return _matrix(s);
      if (_derivWords.hasMatch(s)) return _derivative(s);
      if (_integralWords.hasMatch(s)) return _integral(s);
      final stats = _statKind(s);
      if (stats != null) return _stats(s, stats);
      return _formula(s);
    } on MathFail catch (e) {
      return [_fail(e.kind)];
    } on FormatException {
      return null;
    }
  }

  static MathLine _fail(MathError e) => switch (e) {
        MathError.divideByZero => ("Can't divide by 0. 🙂", 'Hindi puwedeng hatiin sa 0. 🙂'),
        MathError.mismatch => (
            "Those matrix sizes don't match for that operation. 📐",
            'Hindi tugma ang laki ng mga matrix para diyan. 📐',
          ),
        MathError.domain => (
            'Out of the domain for that function. 📐',
            'Wala sa domain ng function na iyan. 📐',
          ),
        _ => (
            "I can't do that form yet. 📐",
            'Hindi ko pa kaya ang ganyang anyo. 📐',
          ),
      };

  static List<MathLine> _numbered(List<MathLine> steps) => [
        for (var i = 0; i < steps.length; i++) ('${i + 1}. ${steps[i].$1}', '${i + 1}. ${steps[i].$2}'),
      ];

  static MathLine _same(String s) => (s, s);

  // ───────────────────────── matrix ─────────────────────────

  static List<MathLine>? _matrix(String s) {
    final groups = _bracketGroups(s);
    if (groups.isEmpty) return null;
    final mats = [for (final g in groups) _parseMatrix(g.$3)];
    if (mats.any((m) => m == null)) return null;
    final a = mats.first!;
    // ang mga salita / operasyon sa labas ng bracket
    var outside = s;
    for (final g in groups.reversed) {
      outside = outside.replaceRange(g.$1, g.$2, ' M ');
    }
    outside = outside.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (mats.length == 1) {
      if (RegExp(r'\b(?:det|determinant|determinante)\b').hasMatch(outside)) return _det(a);
      if (RegExp(r'\b(?:inverse|inv|kabaligtaran)\b|\^\s*-1').hasMatch(outside)) return _inverse(a);
      if (RegExp(r'\b(?:transpose|transpos)\b|\^\s*t\b').hasMatch(outside)) return _transpose(a);
      return null;
    }
    if (mats.length == 2) {
      final b = mats[1]!;
      final op = RegExp(r'M\s*([*x+\-])\s*M|M\s+(?:times|plus|minus)\s+M|M\s*M').firstMatch(outside);
      if (op == null && !RegExp(r'\b(?:multiply|product)\b').hasMatch(outside)) return null;
      final sym = op?[1] ??
          (outside.contains('plus')
              ? '+'
              : outside.contains('minus')
                  ? '-'
                  : '*');
      if (sym == '+' || sym == '-') return _addSub(a, b, sym);
      return _multiply(a, b);
    }
    return null;
  }

  /// Mga [ ... ] sa pinakalabas: (simula, dulo, laman).
  static List<(int, int, String)> _bracketGroups(String s) {
    final out = <(int, int, String)>[];
    var depth = 0, start = -1;
    for (var i = 0; i < s.length; i++) {
      if (s[i] == '[') {
        if (depth == 0) start = i;
        depth++;
      } else if (s[i] == ']') {
        depth--;
        if (depth < 0) throw const FormatException(']');
        if (depth == 0) out.add((start, i + 1, s.substring(start + 1, i)));
      }
    }
    if (depth != 0) throw const FormatException('[');
    return out;
  }

  static List<List<Frac>>? _parseMatrix(String inner) {
    List<String> rows;
    if (inner.contains('[')) {
      rows = [for (final m in RegExp(r'\[([^\[\]]*)\]').allMatches(inner)) m[1]!];
    } else {
      rows = inner.split(';');
    }
    final m = <List<Frac>>[];
    for (final r in rows) {
      final cells = r.trim().split(RegExp(r'[,\s]+')).where((c) => c.isNotEmpty).toList();
      if (cells.isEmpty) return null;
      m.add([for (final c in cells) _num(c)]);
    }
    if (m.isEmpty || m.any((r) => r.length != m.first.length)) return null;
    if (m.length > 4 || m.first.length > 4) throw const MathFail(MathError.tooHigh);
    return m;
  }

  /// "3", "-2.5", "1/2" → Frac.
  static Frac _num(String c) {
    final t = c.trim();
    final f = RegExp(r'^(-?\d+(?:\.\d+)?)/(\d+(?:\.\d+)?)$').firstMatch(t);
    if (f != null) return Frac.parse(f[1]!.replaceFirst('-', '')) * (f[1]!.startsWith('-') ? -Frac.one : Frac.one) / Frac.parse(f[2]!);
    if (!RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(t)) throw const FormatException('cell');
    final neg = t.startsWith('-');
    final v = Frac.parse(neg ? t.substring(1) : t);
    return neg ? -v : v;
  }

  static String _row(List<Frac> r) => '[${r.map((x) => x.short()).join(', ')}]';

  static List<MathLine> _show(List<List<Frac>> m) => [for (final r in m) _same('   ${_row(r)}')];

  static Frac _detOf(List<List<Frac>> m) {
    final n = m.length;
    if (n == 1) return m[0][0];
    if (n == 2) return m[0][0] * m[1][1] - m[0][1] * m[1][0];
    var sum = Frac.zero;
    for (var j = 0; j < n; j++) {
      final minor = [
        for (var i = 1; i < n; i++) [for (var k = 0; k < n; k++) if (k != j) m[i][k]],
      ];
      final t = m[0][j] * _detOf(minor);
      sum = j.isEven ? sum + t : sum - t;
    }
    return sum;
  }

  static List<MathLine> _det(List<List<Frac>> m) {
    if (m.length != m.first.length) throw const MathFail(MathError.mismatch);
    final d = _detOf(m);
    final lines = <MathLine>[('Determinant of', 'Determinant ng'), ..._show(m)];
    final steps = <MathLine>[];
    if (m.length == 2) {
      final l = 'det = ad - bc = (${m[0][0].short()})(${m[1][1].short()}) - (${m[0][1].short()})(${m[1][0].short()})';
      steps.add(_same(l));
    } else if (m.length == 3) {
      final parts = <String>[];
      for (var j = 0; j < 3; j++) {
        final minor = [
          for (var i = 1; i < 3; i++) [for (var k = 0; k < 3; k++) if (k != j) m[i][k]],
        ];
        parts.add('${j == 1 ? '-' : '+'} (${m[0][j].short()})(${_detOf(minor).short()})');
      }
      final l = parts.join(' ').replaceFirst('+ ', '');
      steps.add((
        'Expand along row 1 (cofactors): $l',
        'Palawakin sa row 1 (cofactors): $l',
      ));
    } else {
      steps.add(('Cofactor expansion along row 1', 'Cofactor expansion sa row 1'));
    }
    lines.addAll(_numbered(steps));
    lines.add(_same('✅ det = ${d.show()}'));
    return lines;
  }

  static List<MathLine> _inverse(List<List<Frac>> m) {
    final n = m.length;
    if (n != m.first.length) throw const MathFail(MathError.mismatch);
    final d = _detOf(m);
    final lines = <MathLine>[('Inverse of', 'Inverse ng'), ..._show(m)];
    if (d.isZero) {
      lines.add((
        '❌ det = 0, so this matrix has no inverse (singular).',
        '❌ det = 0, kaya walang inverse ang matrix na ito (singular).',
      ));
      return lines;
    }
    final inv = _gaussInverse(m);
    final steps = <MathLine>[_same('det = ${d.short()}')];
    if (n == 2) {
      steps.add(_same('A⁻¹ = 1/det · [[d, -b], [-c, a]] = 1/${d.short()} · '
          '[[${m[1][1].short()}, ${(-m[0][1]).short()}], [${(-m[1][0]).short()}, ${m[0][0].short()}]]'));
    } else {
      steps.add(('A⁻¹ = adj(A) / det (Gauss-Jordan)', 'A⁻¹ = adj(A) / det (Gauss-Jordan)'));
    }
    lines
      ..addAll(_numbered(steps))
      ..add(_same('✅ A⁻¹ ='))
      ..addAll(_show(inv));
    final prod = _mul(m, inv);
    final isId = [
      for (var i = 0; i < n; i++)
        for (var j = 0; j < n; j++) prod[i][j] == (i == j ? Frac.one : Frac.zero),
    ].every((x) => x);
    if (isId) lines.add(_same('Check: A × A⁻¹ = I ✓'));
    return lines;
  }

  static List<List<Frac>> _gaussInverse(List<List<Frac>> m) {
    final n = m.length;
    final a = [
      for (var i = 0; i < n; i++) [...m[i], for (var j = 0; j < n; j++) i == j ? Frac.one : Frac.zero],
    ];
    for (var c = 0; c < n; c++) {
      final p = a.indexWhere((r) => !r[c].isZero, c);
      if (p < 0) throw const MathFail(MathError.divideByZero);
      final t = a[c];
      a[c] = a[p];
      a[p] = t;
      final piv = a[c][c];
      a[c] = [for (final x in a[c]) x / piv];
      for (var i = 0; i < n; i++) {
        if (i == c || a[i][c].isZero) continue;
        final f = a[i][c];
        a[i] = [for (var k = 0; k < 2 * n; k++) a[i][k] - f * a[c][k]];
      }
    }
    return [for (final r in a) r.sublist(n)];
  }

  static List<List<Frac>> _mul(List<List<Frac>> a, List<List<Frac>> b) {
    if (a.first.length != b.length) throw const MathFail(MathError.mismatch);
    return [
      for (var i = 0; i < a.length; i++)
        [
          for (var j = 0; j < b.first.length; j++)
            [for (var k = 0; k < b.length; k++) a[i][k] * b[k][j]].fold(Frac.zero, (x, y) => x + y),
        ],
    ];
  }

  static List<MathLine> _multiply(List<List<Frac>> a, List<List<Frac>> b) {
    final c = _mul(a, b);
    final lines = <MathLine>[_same('A × B'), ..._show(a), _same('   ×'), ..._show(b)];
    final steps = <MathLine>[
      (
        'Row × column: c₁₁ = ${[for (var k = 0; k < b.length; k++) '(${a[0][k].short()})(${b[k][0].short()})'].join(' + ')} = ${c[0][0].short()}',
        'Row × column: c₁₁ = ${[for (var k = 0; k < b.length; k++) '(${a[0][k].short()})(${b[k][0].short()})'].join(' + ')} = ${c[0][0].short()}',
      ),
      ('Same for every row and column', 'Ganoon din sa bawat row at column'),
    ];
    return [...lines, ..._numbered(steps), _same('✅ A × B ='), ..._show(c)];
  }

  static List<MathLine> _addSub(List<List<Frac>> a, List<List<Frac>> b, String op) {
    if (a.length != b.length || a.first.length != b.first.length) throw const MathFail(MathError.mismatch);
    final c = [
      for (var i = 0; i < a.length; i++)
        [for (var j = 0; j < a.first.length; j++) op == '+' ? a[i][j] + b[i][j] : a[i][j] - b[i][j]],
    ];
    return [
      _same('A $op B'),
      ..._numbered([('Entry by entry', 'Bawat entry')]),
      _same('✅ A $op B ='),
      ..._show(c),
    ];
  }

  static List<MathLine> _transpose(List<List<Frac>> m) {
    final t = [
      for (var j = 0; j < m.first.length; j++) [for (var i = 0; i < m.length; i++) m[i][j]],
    ];
    return [
      ('Transpose of', 'Transpose ng'),
      ..._show(m),
      ..._numbered([('Rows become columns', 'Ang mga row ay nagiging column')]),
      _same('✅ Aᵀ ='),
      ..._show(t),
    ];
  }

  // ───────────────────────── derivative ─────────────────────────

  static final _derivWords = RegExp(r"\bd/d[a-z]\b|\bderivative\b|\bdifferentiate\b|\bderivatibo\b|\bslope of\b");

  static List<MathLine>? _derivative(String s) {
    var body = s
        .replaceAll(RegExp(r"^(?:find |what is |ano ang |get |solve )?(?:the )?"), '')
        .replaceAll(RegExp(r"\b(?:derivative of|derivative|differentiate|derivatibo ng|derivatibo|slope of|of)\b"), ' ')
        .replaceAll(RegExp(r"^\s*(?:ang|the)\s+"), ' ')
        .trim();
    final dv = RegExp(r'd/d([a-z])').firstMatch(body);
    var v = dv?[1];
    body = body.replaceAll(RegExp(r'd/d[a-z]'), ' ').trim();
    // "at x = 3", "at 3", "sa x = 3"
    String? atSrc;
    final at = RegExp(r'\b(?:at|sa|when|kapag)\s+(?:([a-z])\s*=\s*)?(.+)$').firstMatch(body);
    if (at != null) {
      v ??= at[1];
      atSrc = at[2]!.trim();
      body = body.substring(0, at.start).trim();
    }
    body = _unwrap(body.replaceAll(RegExp(r'^f\s*\(\s*[a-z]\s*\)\s*=\s*|^y\s*=\s*'), '').trim());
    if (body.isEmpty) return null;
    v ??= _guessVar(body);
    final atVal = atSrc == null ? null : _evalNumber(atSrc);
    if (atSrc != null && atVal == null) return null;
    final shown = 'd/d$v [${_pretty(body)}]';
    // Polynomial → eksakto, may power rule bawat term.
    Poly? p;
    try {
      p = PolyParser(body.replaceAll(' ', ''), v).parse();
    } on MathFail {
      p = null;
    } on FormatException {
      p = null;
    }
    if (p != null) {
      final d = _diff(p);
      final steps = <MathLine>[
        (
          'Power rule: d/d$v(a·$v^n) = n·a·$v^(n-1)',
          'Power rule: d/d$v(a·$v^n) = n·a·$v^(n-1)',
        ),
        for (final k in (p.powers.toList()..sort((a, b) => b.compareTo(a))))
          _same('d/d$v(${Poly({k: p[k]}).show(v)}) = ${Poly({k - 1: p[k] * Frac.from(k)}).show(v)}'),
      ];
      final lines = <MathLine>[_same(shown), ..._numbered(steps), _same("✅ f'($v) = ${d.show(v)}")];
      if (atVal != null) {
        final x = _toFrac(atVal);
        final val = x != null ? d.at(x).show() : MathCalc.fmt(d.atD(atVal));
        lines.add(_same("✅ f'(${MathCalc.fmt(atVal)}) = $val"));
      }
      return lines;
    }
    // May function → numerical sa isang punto.
    final node = MathCalc.parse(body, v);
    if (node == null) return null;
    if (atVal == null) {
      return [
        _same(shown),
        (
          "For functions (sin, ln, e^x…) tell me the point: 'derivative of sin(x) at x = 0'. Exact formulas are for polynomials.",
          "Para sa may function (sin, ln, e^x…), sabihin kung saan: 'derivative of sin(x) at x = 0'. Polynomial lang ang may eksaktong formula.",
        ),
      ];
    }
    const h = 1e-5;
    final f1 = MathCalc.eval(node, atVal + h), f0 = MathCalc.eval(node, atVal - h);
    if (!f1.isFinite || !f0.isFinite) throw const MathFail(MathError.domain);
    final slope = (f1 - f0) / (2 * h);
    final rounded = (slope * 1e6).roundToDouble() / 1e6;
    return [
      _same(shown),
      ..._numbered([
        (
          "Central difference: f'(a) ≈ [f(a + h) - f(a - h)] / 2h, h = 0.00001 (radians)",
          "Central difference: f'(a) ≈ [f(a + h) - f(a - h)] / 2h, h = 0.00001 (radians)",
        ),
      ]),
      _same("✅ f'(${MathCalc.fmt(atVal)}) ≈ ${MathCalc.fmt(rounded)}"),
    ];
  }

  static Poly _diff(Poly p) => Poly({
        for (final k in p.powers)
          if (k > 0) k - 1: p[k] * Frac.from(k),
      });

  // ───────────────────────── integral ─────────────────────────

  static final _integralWords = RegExp(r'∫|\bintegral\b|\bintegrate\b|\bantiderivative\b|\bintegrasyon\b');

  static List<MathLine>? _integral(String s) {
    var body = s
        .replaceAll('∫', ' integral ')
        .replaceAll(RegExp(r"^(?:find |what is |ano ang |solve |get )?(?:the )?"), '')
        .replaceAll(RegExp(r'\b(?:definite |indefinite )?(?:integral of|integral|integrate|antiderivative of|antiderivative|integrasyon ng)\b'), ' ')
        .trim();
    String? aSrc, bSrc;
    final from = RegExp(r'\b(?:from|mula)\s+(\S+)\s+(?:to|hanggang)\s+(\S+)').firstMatch(body);
    if (from != null) {
      aSrc = from[1];
      bSrc = from[2];
      body = body.replaceRange(from.start, from.end, ' ');
    } else {
      // "integral 0 to 2 x^2 dx"
      final lead = RegExp(r'^\s*(\S+)\s+(?:to|hanggang)\s+(\S+)\s+').firstMatch(body);
      if (lead != null && _evalNumber(lead[1]!) != null) {
        aSrc = lead[1];
        bSrc = lead[2];
        body = body.substring(lead.end);
      }
    }
    final dv = RegExp(r'\bd([a-z])\b').firstMatch(body);
    var v = dv?[1];
    body = body.replaceAll(RegExp(r'\bd[a-z]\b'), ' ').replaceAll(RegExp(r'^\s*of\s+'), '').trim();
    body = _unwrap(body);
    if (body.isEmpty) return null;
    v ??= _guessVar(body);
    final a = aSrc == null ? null : _evalNumber(aSrc), b = bSrc == null ? null : _evalNumber(bSrc);
    if ((aSrc != null && a == null) || (bSrc != null && b == null)) return null;
    final shown = aSrc == null ? '∫ ${_pretty(body)} d$v' : '∫ from ${_pretty(aSrc)} to ${_pretty(bSrc!)} of ${_pretty(body)} d$v';
    final shownTl = aSrc == null ? shown : '∫ mula ${_pretty(aSrc)} hanggang ${_pretty(bSrc!)} ng ${_pretty(body)} d$v';
    Poly? p;
    try {
      p = PolyParser(body.replaceAll(' ', ''), v).parse();
    } on MathFail {
      p = null;
    } on FormatException {
      p = null;
    }
    if (p != null) {
      final big = Poly({for (final k in p.powers) k + 1: p[k] / Frac.from(k + 1)});
      final steps = <MathLine>[
        ('Power rule: ∫a·$v^n d$v = a·$v^(n+1) / (n+1)', 'Power rule: ∫a·$v^n d$v = a·$v^(n+1) / (n+1)'),
        for (final k in (p.powers.toList()..sort((x, y) => y.compareTo(x))))
          _same('∫${Poly({k: p[k]}).show(v)} d$v = ${Poly({k + 1: p[k] / Frac.from(k + 1)}).show(v)}'),
      ];
      if (a == null) {
        return [(shown, shownTl), ..._numbered(steps), _same('✅ F($v) = ${big.show(v)} + C')];
      }
      final fa = _toFrac(a), fb = _toFrac(b!);
      final String fbS, faS, total;
      if (fa != null && fb != null) {
        final vb = big.at(fb), va = big.at(fa);
        fbS = vb.short();
        faS = va.short();
        total = (vb - va).show();
      } else {
        final vb = big.atD(b), va = big.atD(a);
        fbS = MathCalc.fmt(vb);
        faS = MathCalc.fmt(va);
        total = MathCalc.fmt(vb - va);
      }
      steps.add((
        'F(b) - F(a) = F(${MathCalc.fmt(b)}) - F(${MathCalc.fmt(a)}) = $fbS - ($faS)',
        'F(b) - F(a) = F(${MathCalc.fmt(b)}) - F(${MathCalc.fmt(a)}) = $fbS - ($faS)',
      ));
      return [(shown, shownTl), ..._numbered(steps), _same('✅ = $total')];
    }
    final node = MathCalc.parse(body, v);
    if (node == null) return null;
    if (a == null || b == null) {
      return [
        (shown, shownTl),
        (
          "For functions (sin, ln, e^x…) give the limits: 'integral of sin(x) from 0 to pi'. Exact antiderivatives are for polynomials.",
          "Para sa may function (sin, ln, e^x…), ibigay ang hangganan: 'integral of sin(x) from 0 to pi'. Polynomial lang ang may eksaktong antiderivative.",
        ),
      ];
    }
    // Simpson's rule, 2000 na hati (radians).
    const n = 2000;
    final hh = (b - a) / n;
    var sum = MathCalc.eval(node, a) + MathCalc.eval(node, b);
    for (var i = 1; i < n; i++) {
      sum += (i.isOdd ? 4 : 2) * MathCalc.eval(node, a + i * hh);
    }
    final val = sum * hh / 3;
    if (!val.isFinite) throw const MathFail(MathError.domain);
    final rounded = (val * 1e6).roundToDouble() / 1e6;
    return [
      (shown, shownTl),
      ..._numbered([
        (
          "Simpson's rule (2000 strips, radians): ∫ ≈ h/3 · [f(a) + 4f(…) + 2f(…) + … + f(b)]",
          "Simpson's rule (2000 hati, radians): ∫ ≈ h/3 · [f(a) + 4f(…) + 2f(…) + … + f(b)]",
        ),
      ]),
      _same('✅ ≈ ${MathCalc.fmt(rounded)}'),
    ];
  }

  // ───────────────────────── statistics ─────────────────────────

  static const _statFiller = {
    'mean', 'average', 'avg', 'karaniwan', 'median', 'mode', 'moda', 'range', 'variance', 'std', 'dev', 'stdev',
    'standard', 'deviation', 'stats', 'statistics', 'summary', 'of', 'the', 'find', 'what', 'is', 'get', 'compute',
    'calculate', 'and', 'ng', 'ang', 'mga', 'sa', 'ano', 'para', 'data', 'numbers', 'set', 'population', 'sample',
  };

  static String? _statKind(String s) {
    final nums = RegExp(r'-?\d+(?:\.\d+)?').allMatches(s).length;
    if (nums < 2) return null;
    final m = RegExp(
      r'\b(mean|average|avg|karaniwan|median|mode|moda|range|variance|std ?dev|stdev|standard deviation|stats|statistics|summary)\b',
    ).firstMatch(s);
    if (m == null) return null;
    // purong listahan lang: salitang pang-stats + pantulong na salita + numero
    final words = RegExp(r'[a-z]+').allMatches(s).map((w) => w[0]!);
    if (words.any((w) => !_statFiller.contains(w))) return null;
    final rest = s.replaceAll(RegExp(r'[a-z]+'), ' ').replaceAll(RegExp(r'[\s,;:]+'), ' ').trim();
    if (!RegExp(r'^-?\d+(?:\.\d+)?(?: -?\d+(?:\.\d+)?)*$').hasMatch(rest)) return null;
    final k = m[1]!.replaceAll(' ', '');
    return switch (k) {
      'average' || 'avg' || 'karaniwan' => 'mean',
      'moda' => 'mode',
      'stdev' || 'standarddeviation' => 'stddev',
      'statistics' || 'summary' => 'stats',
      _ => k,
    };
  }

  static List<MathLine> _stats(String s, String kind) {
    final xs = [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s)) _num(m[0]!)];
    final n = xs.length;
    final sum = xs.fold(Frac.zero, (a, b) => a + b);
    final mean = sum / Frac.from(n);
    final sorted = [...xs]..sort();
    final list = xs.map((x) => x.short()).join(', ');
    final header = _same('{$list} (n = $n)');
    final sumLine = _same('Sum = ${xs.map((x) => x.short()).join(' + ').replaceAll('+ -', '- ')} = ${sum.short()}');
    final meanLine = _same('Mean = ${sum.short()} / $n = ${_nice(mean)}');
    final mid = n ~/ 2;
    final median = n.isOdd ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / Frac.from(2);
    final sortedLine = (
      'Sorted: ${sorted.map((x) => x.short()).join(', ')}',
      'Ayos: ${sorted.map((x) => x.short()).join(', ')}',
    );
    final medianLine = _same(n.isOdd
        ? 'Median = middle value = ${_nice(median)}'
        : 'Median = (${sorted[mid - 1].short()} + ${sorted[mid].short()}) / 2 = ${_nice(median)}');
    final freq = <Frac, int>{};
    for (final x in xs) {
      freq[x] = (freq[x] ?? 0) + 1;
    }
    final top = freq.values.reduce(math.max);
    final modes = top == 1 ? <Frac>[] : (freq.entries.where((e) => e.value == top).map((e) => e.key).toList()..sort());
    final modeLine = modes.isEmpty
        ? ('Mode: none (every value appears once)', 'Mode: wala (isang beses lang lumabas ang bawat isa)')
        : _same('Mode = ${modes.map((x) => x.short()).join(', ')} ($top×)');
    final rangeLine = _same('Range = ${sorted.last.short()} - (${sorted.first.short()}) = ${(sorted.last - sorted.first).short()}');
    final ss = xs.fold(Frac.zero, (a, x) => a + (x - mean) * (x - mean));
    final popVar = ss / Frac.from(n);
    final sampVar = n > 1 ? ss / Frac.from(n - 1) : Frac.zero;
    final sdLines = <MathLine>[
      _same('Σ(x - mean)² = ${ss.short()}'),
      (
        'Population: σ² = ${ss.short()} / $n = ${popVar.short()}, σ = √${popVar.short()} = ${MathCalc.fmt(math.sqrt(popVar.toDouble()))}',
        'Population: σ² = ${ss.short()} / $n = ${popVar.short()}, σ = √${popVar.short()} = ${MathCalc.fmt(math.sqrt(popVar.toDouble()))}',
      ),
      (
        'Sample: s² = ${ss.short()} / ${n - 1} = ${sampVar.short()}, s = ${MathCalc.fmt(math.sqrt(sampVar.toDouble()))}',
        'Sample: s² = ${ss.short()} / ${n - 1} = ${sampVar.short()}, s = ${MathCalc.fmt(math.sqrt(sampVar.toDouble()))}',
      ),
    ];
    return switch (kind) {
      'mean' => [header, ..._numbered([sumLine, meanLine]), _same('✅ mean = ${_nice(mean)}')],
      'median' => [header, ..._numbered([sortedLine, medianLine]), _same('✅ median = ${_nice(median)}')],
      'mode' => [
          header,
          ..._numbered([modeLine]),
          modes.isEmpty ? ('✅ no mode', '✅ walang mode') : _same('✅ mode = ${modes.map((x) => x.short()).join(', ')}'),
        ],
      'range' => [header, ..._numbered([sortedLine, rangeLine]), _same('✅ range = ${(sorted.last - sorted.first).short()}')],
      'variance' || 'stddev' => [
          header,
          ..._numbered([sumLine, meanLine, ...sdLines]),
          _same(kind == 'variance'
              ? '✅ σ² = ${popVar.short()} (population) · s² = ${sampVar.short()} (sample)'
              : '✅ σ = ${MathCalc.fmt(math.sqrt(popVar.toDouble()))} (population) · s = ${MathCalc.fmt(math.sqrt(sampVar.toDouble()))} (sample)'),
        ],
      _ => [
          header,
          ..._numbered([meanLine, medianLine, modeLine, rangeLine, ...sdLines.skip(1)]),
          _same('✅ min ${sorted.first.short()} · max ${sorted.last.short()} · mean ${mean.short()} · median ${median.short()}'),
        ],
    };
  }

  // ───────────────────────── formula ─────────────────────────

  /// Pangalan → (formula, paliwanag EN, TL, unit bawat variable).
  static const _named = <String, (String, String, String, Map<String, String>)>{
    "ohm": ('v = i*r', "Ohm's law", 'Batas ni Ohm', {'v': 'V', 'i': 'A', 'r': 'Ω'}),
    'electric power': ('p = v*i', 'Electric power', 'Electric power', {'p': 'W', 'v': 'V', 'i': 'A'}),
    'force': ('f = m*a', "Newton's 2nd law", 'Ikalawang batas ni Newton', {'f': 'N', 'm': 'kg', 'a': 'm/s²'}),
    'kinetic energy': ('k = 0.5*m*v^2', 'Kinetic energy', 'Kinetic energy', {'k': 'J', 'm': 'kg', 'v': 'm/s'}),
    'potential energy': ('u = m*g*h', 'Potential energy (g = 9.81)', 'Potential energy (g = 9.81)', {'u': 'J', 'm': 'kg', 'h': 'm'}),
    'density': ('d = m/v', 'Density', 'Density', {'d': 'kg/m³', 'm': 'kg', 'v': 'm³'}),
    'speed': ('v = d/t', 'Speed', 'Bilis', {'v': 'm/s', 'd': 'm', 't': 's'}),
    'velocity': ('v = d/t', 'Speed', 'Bilis', {'v': 'm/s', 'd': 'm', 't': 's'}),
    'pressure': ('p = f/a', 'Pressure', 'Presyon', {'p': 'Pa', 'f': 'N', 'a': 'm²'}),
    'work': ('w = f*d', 'Work', 'Work', {'w': 'J', 'f': 'N', 'd': 'm'}),
    'hooke': ('f = k*x', "Hooke's law", 'Batas ni Hooke', {'f': 'N', 'k': 'N/m', 'x': 'm'}),
    'ideal gas': ('p*v = n*8.314*t', 'Ideal gas law (R = 8.314)', 'Ideal gas law (R = 8.314)', {'p': 'Pa', 'v': 'm³', 'n': 'mol', 't': 'K'}),
    'simple interest': ('i = p*r*t', 'Simple interest', 'Simple interest', {'i': '', 'p': '', 'r': '', 't': 'yr'}),
    'compound interest': ('a = p*(1 + r/n)^(n*t)', 'Compound interest', 'Compound interest', {'a': '', 'p': '', 'r': '', 'n': '', 't': 'yr'}),
    'area of circle': ('a = pi*r^2', 'Area of a circle', 'Area ng bilog', {'a': '', 'r': ''}),
    'circumference': ('c = 2*pi*r', 'Circumference', 'Circumference', {'c': '', 'r': ''}),
    'pythagorean': ('c^2 = a^2 + b^2', 'Pythagorean theorem', 'Pythagorean theorem', {'c': '', 'a': '', 'b': ''}),
  };

  static List<MathLine>? _formula(String s) {
    // "ohm's law I = 2, R = 5" · "V = IR, I = 2, R = 5" · "kinetic energy m = 2 kg, v = 3 m/s"
    String? formula;
    var en = 'Formula', tl = 'Formula';
    var units = const <String, String>{};
    var rest = s;
    for (final e in _named.entries) {
      if (RegExp('\\b${e.key}').hasMatch(s)) {
        (formula, en, tl, units) = e.value;
        rest = s.replaceFirst(RegExp("^.*?\\b${e.key}(?:'?s)?(?:\\s+(?:law|formula|equation|theorem))?\\s*[:,]?\\s*"), '');
        break;
      }
    }
    final parts = rest.split(RegExp(r'\s*(?:,|;|\band\b|\bat\b|\bif\b|\bwhere\b|\bkung\b)\s*')).where((p) => p.trim().isNotEmpty).toList();
    final assign = RegExp(r'^([a-z])\s*=\s*(-?\d+(?:\.\d+)?(?:e-?\d+)?)\s*(%|[a-zµΩ°/^0-9²³]*)$');
    final known = <String, double>{};
    final shownKnown = <String>[];
    for (final p in parts) {
      final m = assign.firstMatch(p.trim());
      if (m != null) {
        var val = double.parse(m[2]!);
        if (m[3] == '%') val /= 100;
        known[m[1]!] = val;
        shownKnown.add('${m[1]!.toUpperCase()} = ${m[2]}${m[3]!.isEmpty ? '' : m[3] == '%' ? '%' : ' ${m[3]}'}');
      } else if (formula == null && p.contains('=') && RegExp('[a-z].*[a-z]').hasMatch(p)) {
        formula = p.trim();
      } else {
        return null;
      }
    }
    if (formula == null || known.isEmpty) return null;
    if (formula == 'u = m*g*h') known.putIfAbsent('g', () => 9.81);
    final letters = {
      for (final m in RegExp(r'[a-z]+').allMatches(formula)) ...(_isWord(m[0]!) ? <String>[] : m[0]!.split('')),
    };
    final unknown = letters.difference(known.keys.toSet())..remove('e');
    if (unknown.length != 1) return null;
    final u = unknown.single;
    final substituted = _substitute(formula, known);
    final sides = substituted.split('=');
    if (sides.length != 2) return null;
    final formShown = _pretty(formula).toUpperCase().replaceAll('PI', 'π');
    final steps = <MathLine>[
      _same('$en: $formShown'.replaceFirst(en, en)),
      (
        'Known: ${shownKnown.join(', ')}',
        'Alam: ${shownKnown.join(', ')}',
      ),
      (
        'Substitute: ${_pretty(substituted).replaceAll(RegExp('(?<![a-z])$u(?![a-z])'), u.toUpperCase())}',
        'Ilagay: ${_pretty(substituted).replaceAll(RegExp('(?<![a-z])$u(?![a-z])'), u.toUpperCase())}',
      ),
    ];
    if (tl != en) steps[0] = ('$en: $formShown', '$tl: $formShown');
    final unit = units[u] ?? '';
    // "v = 2*5" (nakahiwalay na ang hinahanap) → direktang kuwenta
    final l = sides[0].trim(), r = sides[1].trim();
    List<double> values;
    if (l == u && !r.contains(RegExp('(?<![a-z])$u(?![a-z])'))) {
      final node = MathCalc.parse(r, null);
      if (node == null) return null;
      values = [MathCalc.eval(node, 0)];
    } else if (r == u && !l.contains(RegExp('(?<![a-z])$u(?![a-z])'))) {
      final node = MathCalc.parse(l, null);
      if (node == null) return null;
      values = [MathCalc.eval(node, 0)];
    } else {
      final res = MathCalc.solve(substituted);
      if (res == null || res.roots.isEmpty) {
        return [
          ..._numbered(steps),
          ('❌ No real solution for ${u.toUpperCase()}.', '❌ Walang real na sagot para sa ${u.toUpperCase()}.'),
        ];
      }
      values = res.roots;
      steps.add(('Solve numerically for ${u.toUpperCase()}', 'Numerical solve para sa ${u.toUpperCase()}'));
      // sa physics, positive ang karaniwang sagot
      final pos = values.where((x) => x > 0).toList();
      if (pos.isNotEmpty && pos.length < values.length) values = pos;
    }
    if (values.any((x) => !x.isFinite)) throw const MathFail(MathError.domain);
    final ans = values.map((x) => '${u.toUpperCase()} = ${MathCalc.fmt(x)}${unit.isEmpty ? '' : ' $unit'}').join(' o ');
    return [..._numbered(steps), ('✅ ${ans.replaceAll(' o ', ' or ')}', '✅ $ans')];
  }

  static bool _isWord(String w) => w == 'pi' || MathCalc.functions.contains(w);

  /// Palitan ng numero ang mga alam na letra ("v = ir", i=2, r=5 → "v = (2)*(5)").
  static String _substitute(String f, Map<String, double> known) {
    final out = StringBuffer();
    for (final m in RegExp(r'[a-z]+|[^a-z]+').allMatches(f)) {
      final t = m[0]!;
      if (!RegExp(r'^[a-z]+$').hasMatch(t) || _isWord(t)) {
        out.write(t);
        continue;
      }
      final pieces = [for (final c in t.split('')) known.containsKey(c) ? '(${_plain(known[c]!)})' : c];
      out.write(pieces.join('*'));
    }
    return out.toString();
  }

  // ───────────────────────── pantulong ─────────────────────────

  /// "(x^2 + 1)" → "x^2 + 1" (kapag isang buong panaklong lang); "sin(x)" ay hindi ginagalaw.
  static String _unwrap(String s) {
    final t = s.trim();
    if (!t.startsWith('(') || !t.endsWith(')')) return t;
    var depth = 0;
    for (var i = 0; i < t.length; i++) {
      if (t[i] == '(') depth++;
      if (t[i] == ')') depth--;
      if (depth == 0 && i < t.length - 1) return t;
    }
    return t.substring(1, t.length - 1).trim();
  }

  /// "2.5", "1/3 (≈ 0.3333)" — decimal kapag eksakto.
  static String _nice(Frac f) {
    final sh = f.short();
    return sh.contains('/') ? f.show() : sh;
  }

  static String _plain(double v) => v == v.roundToDouble() && v.abs() < 1e15 ? '${v.toInt()}' : '$v';

  static String _guessVar(String body) {
    final letters = <String>{};
    for (final m in RegExp(r'[a-z]+').allMatches(body)) {
      final w = m[0]!;
      if (_isWord(w)) continue;
      for (final c in w.split('')) {
        if (c != 'e') letters.add(c);
      }
    }
    return letters.length == 1 ? letters.first : 'x';
  }

  static double? _evalNumber(String src) {
    final node = MathCalc.parse(src.replaceAll(' ', ''), null);
    if (node == null) return null;
    final v = MathCalc.eval(node, 0);
    return v.isFinite ? v : null;
  }

  static Frac? _toFrac(double v) {
    if (v != v.roundToDouble() || v.abs() > 1e12) {
      final r = (v * 1e6).roundToDouble();
      if ((v * 1e6 - r).abs() > 1e-6) return null;
      return Frac(BigInt.from(r), BigInt.from(1000000));
    }
    return Frac.from(v.toInt());
  }

  static const _sup = {'-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹'};

  static String _pretty(String s) => s
      .replaceAll(RegExp(r'\s*\*\s*'), '·')
      .replaceAll(RegExp(r'(?<![a-z])pi(?![a-z])'), 'π')
      .replaceAllMapped(RegExp(r'\^(-?\d+)(?![\d.])'), (m) => m[1]!.split('').map((c) => _sup[c]!).join())
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}