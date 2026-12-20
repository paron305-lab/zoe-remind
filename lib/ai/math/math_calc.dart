import 'dart:math' as math;

import 'package:zoe_remind/ai/math/math_algebra.dart' show MathLine;

/// H6b — Engineering calculator ng MathSolver (Antas 2). PURE, code lang.
///
///   "sin 30" · "cos(60°)" · "tan(pi/4)"     → trig (degrees maliban kung may π / rad)
///   "log 1000" · "ln(e^2)" · "log2(8)" · "log(8, 2)"
///   "√16 + 3!" · "cbrt(27)" · "abs(-5)" · "exp(1)"
///   "3.2e-6 * 4.5e3" · "6.02 × 10^23 / 2"  → scientific notation
///   "2^x = 50" · "ln(x) = 3" · "sin(x) = 0.5"  → numerical na sagot (bisection)
class MathCalc {
  MathCalc._();

  static const functions = {
    'sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'arcsin', 'arccos', 'arctan', 'sinh', 'cosh', 'tanh', //
    'log', 'ln', 'log2', 'log10', 'sqrt', 'cbrt', 'abs', 'exp',
  };

  static final _word = RegExp(r'[a-zπ√]+');

  /// May function / π / e / scientific notation / "!" ba (→ numeric mode)?
  static bool wants(String s) {
    if (s.contains('π') || s.contains('√') || s.contains('!')) return true;
    if (RegExp(r'\d(?:\.\d+)?e[+-]?\d').hasMatch(s)) return true;
    for (final m in _word.allMatches(s)) {
      final w = m[0]!;
      if (functions.contains(w) || w == 'pi' || w == 'deg' || w == 'rad') return true;
    }
    // "e^x = 10", "e^2" → Euler's number.
    return RegExp(r'(?<![a-z])e\s*\^').hasMatch(s);
  }

  /// Antas 3: basahin ang [src] bilang function ng [v] (calculus, formula).
  /// null = hindi mabasa.
  static CalcNode? parse(String src, String? v) {
    final s = src
        .replaceAllMapped(RegExp(r'(\d(?:\.\d+)?)e([+-]?\d+)'), (m) => '${m[1]}*10^(${m[2]})')
        .replaceAll('°', ' deg ')
        .trim();
    try {
      return _CalcParser(s, v).parse();
    } on FormatException {
      return null;
    }
  }

  /// Halaga ng [n] sa [x] (radians ang trig — pang-calculus).
  static double eval(CalcNode n, double x, {bool radians = true}) => n.eval(x, CalcCtx(radians, null));

  /// Kuwenta o equation (isang variable). null = hindi mabasa.
  static CalcResult? solve(String src) {
    var s = src
        .replaceAllMapped(RegExp(r'(\d(?:\.\d+)?)e([+-]?\d+)'), (m) => '${m[1]}*10^(${m[2]})')
        .replaceAll('°', ' deg ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final radians = RegExp(r'\brad(?:ians?)?\b').hasMatch(s) ||
        (!RegExp(r'\bdeg(?:rees?)?\b').hasMatch(s) && (s.contains('pi') || s.contains('π')));
    s = s.replaceAll(RegExp(r'\brad(?:ians?)?\b'), ' ').replaceAll(RegExp(r'\bdegrees?\b'), ' deg ').trim();
    final sides = s.split('=');
    if (sides.length > 2) return null;
    final vars = <String>{};
    for (final m in _word.allMatches(s)) {
      final w = m[0]!;
      if (w.length == 1 && w != 'e' && w != 'π' && w != '√') vars.add(w);
    }
    if (vars.length > 1) return null;
    final v = vars.isEmpty ? null : vars.first;
    try {
      final left = _CalcParser(sides[0], v).parse();
      if (sides.length == 1) {
        if (v != null) return null;
        final steps = <String>[];
        final value = left.eval(0, CalcCtx(radians, steps));
        return CalcResult.value(value, steps, radians: radians);
      }
      if (v == null) return null;
      final right = _CalcParser(sides[1], v).parse();
      return _equation(left, right, v, radians);
    } on FormatException {
      return null;
    }
  }

  static CalcResult _equation(CalcNode left, CalcNode right, String v, bool radians) {
    final quiet = CalcCtx(radians, null);
    double f(double x) => left.eval(x, quiet) - right.eval(x, quiet);
    final trig = left.hasTrig || right.hasTrig;
    final ranges = <(double, double, int)>[];
    if (trig) {
      ranges.add(radians ? (0, 2 * math.pi, 40000) : (0, 360, 40000));
    } else {
      ranges
        ..add((-10, 10, 40000))
        ..add((-1000, 1000, 40000))
        ..add((1000, 1e6, 20000))
        ..add((-1e6, -1000, 20000))
        ..add((1e6, 1e12, 20000));
    }
    final roots = <double>[];
    for (final (a, b, n) in ranges) {
      var x0 = a, f0 = f(a);
      for (var i = 1; i <= n; i++) {
        final x1 = a + (b - a) * i / n;
        final f1 = f(x1);
        if (f0.isFinite && f1.isFinite) {
          if (f0 == 0) {
            roots.add(x0);
          } else if (f0 * f1 < 0) {
            var lo = x0, hi = x1, flo = f0;
            for (var k = 0; k < 200; k++) {
              final mid = (lo + hi) / 2;
              final fm = f(mid);
              if (!fm.isFinite) break;
              if (flo * fm <= 0) {
                hi = mid;
              } else {
                lo = mid;
                flo = fm;
              }
            }
            final r = (lo + hi) / 2;
            final scale = 1 + left.eval(r, quiet).abs() + right.eval(r, quiet).abs();
            if (f(r).abs() < 1e-7 * scale) roots.add(r);
          }
        }
        x0 = x1;
        f0 = f1;
      }
    }
    roots.sort();
    final unique = <double>[];
    for (final r in roots) {
      if (unique.isNotEmpty && (unique.last - r).abs() < 1e-6 * (1 + r.abs())) continue;
      unique.add(r);
    }
    final steps = <MathLine>[
      (
        'Solve numerically (bisection): find where (left) - (right) = 0'
            '${trig ? (radians ? ' for 0 ≤ $v < 2π' : ' for 0° ≤ $v < 360°') : ''}',
        'Numerical solve (bisection): hanapin kung saan nagiging 0 ang (kaliwa) - (kanan)'
            '${trig ? (radians ? ' sa 0 ≤ $v < 2π' : ' sa 0° ≤ $v < 360°') : ''}',
      ),
    ];
    return CalcResult.equation(unique.take(8).toList(), steps, v, left, right, radians: radians, trig: trig);
  }

  // ───────────────────────── format ─────────────────────────

  static const _sup = {'-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹'};

  /// 6 na significant digit; napakalaki / napakaliit → "3.2 × 10⁻⁶".
  static String fmt(double v) {
    if (v.isNaN) return 'NaN';
    if (v.isInfinite) return v > 0 ? '∞' : '-∞';
    if (v == 0) return '0';
    final a = v.abs();
    if (a >= 1e9 || a < 1e-4) {
      final exp = (math.log(a) / math.ln10).floor();
      var mant = v / math.pow(10.0, exp);
      var e = exp;
      if (double.parse(mant.toStringAsFixed(4)).abs() >= 10) {
        mant /= 10;
        e += 1;
      }
      final m = _trim(mant.toStringAsFixed(4));
      return '$m × 10${'$e'.split('').map((c) => _sup[c]).join()}';
    }
    final digits = (math.log(a) / math.ln10).floor() + 1;
    final dec = (6 - digits).clamp(0, 6);
    final out = _trim(v.toStringAsFixed(dec));
    return out == '-0' ? '0' : out;
  }

  static String _trim(String s) =>
      s.contains('.') ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '') : s;
}

/// Sagot ng [MathCalc.solve].
class CalcResult {
  CalcResult.value(this.value, this.calls, {required this.radians})
      : roots = const [],
        steps = const [],
        variable = null,
        left = null,
        right = null,
        trig = false;
  CalcResult.equation(this.roots, this.steps, this.variable, this.left, this.right, {required this.radians, required this.trig})
      : value = null,
        calls = const [];

  final double? value;

  /// "sin(30°) = 0.5", "√(16) = 4" — mga function na kinuwenta.
  final List<String> calls;
  final List<double> roots;
  final List<MathLine> steps;
  final String? variable;
  final bool radians;
  final bool trig;
  final CalcNode? left;
  final CalcNode? right;

  /// Halaga ng kaliwa at kanan sa [x] (para sa check).
  (double, double) sides(double x) {
    final c = CalcCtx(radians, null);
    return (left!.eval(x, c), right!.eval(x, c));
  }
}

class CalcCtx {
  CalcCtx(this.radians, this.steps);
  final bool radians;
  final List<String>? steps;
}

abstract class CalcNode {
  double eval(double x, CalcCtx c);
  bool get hasTrig => false;
}

class _Num extends CalcNode {
  _Num(this.v);
  final double v;
  @override
  double eval(double x, CalcCtx c) => v;
}

class _Var extends CalcNode {
  @override
  double eval(double x, CalcCtx c) => x;
}

class _Neg extends CalcNode {
  _Neg(this.a);
  final CalcNode a;
  @override
  double eval(double x, CalcCtx c) => -a.eval(x, c);
  @override
  bool get hasTrig => a.hasTrig;
}

class _Bin extends CalcNode {
  _Bin(this.op, this.a, this.b);
  final String op;
  final CalcNode a, b;
  @override
  double eval(double x, CalcCtx c) {
    final l = a.eval(x, c), r = b.eval(x, c);
    return switch (op) {
      '+' => l + r,
      '-' => l - r,
      '*' => l * r,
      '/' => l / r,
      _ => math.pow(l, r).toDouble(),
    };
  }

  @override
  bool get hasTrig => a.hasTrig || b.hasTrig;
}

class _Deg extends CalcNode {
  _Deg(this.a);
  final CalcNode a;
  @override
  double eval(double x, CalcCtx c) => a.eval(x, c) * math.pi / 180;
  @override
  bool get hasTrig => a.hasTrig;
}

class _Fact extends CalcNode {
  _Fact(this.a);
  final CalcNode a;
  @override
  double eval(double x, CalcCtx c) {
    final n = a.eval(x, c);
    if (n < 0 || n != n.roundToDouble() || n > 170) return double.nan;
    var r = 1.0;
    for (var i = 2; i <= n; i++) {
      r *= i;
    }
    c.steps?.add('${MathCalc.fmt(n)}! = ${MathCalc.fmt(r)}');
    return r;
  }
}

class _Fn extends CalcNode {
  _Fn(this.name, this.args, {this.degArg = false});
  final String name;
  final List<CalcNode> args;

  /// Ang argument ay may "°" na (huwag nang i-convert ulit).
  final bool degArg;

  static const _trig = {'sin', 'cos', 'tan'};
  static const _inv = {'asin', 'acos', 'atan', 'arcsin', 'arccos', 'arctan'};

  @override
  bool get hasTrig => _trig.contains(name) || _inv.contains(name) || args.any((a) => a.hasTrig);

  @override
  double eval(double x, CalcCtx c) {
    final raw = args.first.eval(x, c);
    // Trig: degrees maliban kung radians ang mode (o may ° na ang argument).
    final a = _trig.contains(name) && !c.radians && !degArg ? raw * math.pi / 180 : raw;
    double out;
    switch (name) {
      case 'sin':
        out = _clean(math.sin(a));
      case 'cos':
        out = _clean(math.cos(a));
      case 'tan':
        final cs = math.cos(a);
        out = cs.abs() < 1e-12 ? double.nan : _clean(math.tan(a));
      case 'asin' || 'arcsin':
        out = _toDeg(math.asin(raw), c);
      case 'acos' || 'arccos':
        out = _toDeg(math.acos(raw), c);
      case 'atan' || 'arctan':
        out = _toDeg(math.atan(raw), c);
      case 'sinh':
        out = (math.exp(raw) - math.exp(-raw)) / 2;
      case 'cosh':
        out = (math.exp(raw) + math.exp(-raw)) / 2;
      case 'tanh':
        final e2 = math.exp(2 * raw);
        out = (e2 - 1) / (e2 + 1);
      case 'ln':
        out = raw > 0 ? math.log(raw) : double.nan;
      case 'log' || 'log10':
        if (args.length == 2) {
          final base = args[1].eval(x, c);
          out = raw > 0 && base > 0 && base != 1 ? math.log(raw) / math.log(base) : double.nan;
        } else {
          out = raw > 0 ? _clean(math.log(raw) / math.ln10) : double.nan;
        }
      case 'log2':
        out = raw > 0 ? math.log(raw) / math.ln2 : double.nan;
      case 'sqrt':
        out = raw >= 0 ? math.sqrt(raw) : double.nan;
      case 'cbrt':
        out = raw < 0 ? -math.pow(-raw, 1 / 3).toDouble() : math.pow(raw, 1 / 3).toDouble();
        out = _clean(out);
      case 'abs':
        out = raw.abs();
      default: // exp
        out = math.exp(raw);
    }
    if (c.steps != null) {
      final shownArg = _trig.contains(name) && !c.radians ? '${MathCalc.fmt(degArg ? raw * 180 / math.pi : raw)}°' : MathCalc.fmt(raw);
      final label = switch (name) {
        'sqrt' => '√($shownArg)',
        'log' when args.length == 2 => 'log base ${MathCalc.fmt(args[1].eval(x, c))} ($shownArg)',
        _ => '$name($shownArg)',
      };
      c.steps!.add('$label = ${MathCalc.fmt(out)}');
    }
    return out;
  }

  static double _toDeg(double r, CalcCtx c) => c.radians ? r : _clean(r * 180 / math.pi);

  /// 1e-16 → 0, 0.49999999999 → 0.5 (pang-display ng trig).
  static double _clean(double v) {
    final r = (v * 1e10).roundToDouble() / 1e10;
    return (r - v).abs() < 1e-12 ? r : v;
  }
}

/// Parser ng numeric na expression (may function, π, e, °, !).
class _CalcParser {
  _CalcParser(String src, this.v) : _t = _tokens(src);

  final String? v;
  final List<String> _t;
  var _i = 0;

  static List<String> _tokens(String src) {
    final clean = src.replaceAll(' ', '');
    final ms = RegExp(r'\d+(?:\.\d+)?|log2(?=\s*\()|log10(?=\s*\()|[a-z]+|π|√|[+\-*/^()!,|]').allMatches(src).toList();
    if (ms.map((m) => m[0]!).join() != clean) throw const FormatException('token');
    final out = <String>[];
    for (final m in ms) {
      final w = m[0]!;
      // "2pi", "xe" → hatiin ang magkadikit na letra kapag hindi function.
      if (RegExp(r'^[a-z]+$').hasMatch(w) && !MathCalc.functions.contains(w) && w != 'pi' && w != 'deg') {
        out.addAll(_splitWord(w));
      } else {
        out.add(w);
      }
    }
    return out;
  }

  /// "pie" → ["pi", "e"]; "ex" → ["e", "x"]; "sinx" → ["sin", "x"]; iba pang salita → error.
  static List<String> _splitWord(String w) {
    final out = <String>[];
    var i = 0;
    final fns = MathCalc.functions.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final f in fns) {
      if (w.length > f.length && w.startsWith(f)) {
        out.add(f);
        i = f.length;
        break;
      }
    }
    while (i < w.length) {
      if (w.startsWith('pi', i)) {
        out.add('pi');
        i += 2;
      } else {
        out.add(w[i]);
        i++;
      }
    }
    if (out.where((t) => t.length == 1 && t != 'e').toSet().length > 1) throw const FormatException('word');
    return out;
  }

  String? get _peek => _i < _t.length ? _t[_i] : null;
  String _next() => _t[_i++];

  CalcNode parse() {
    final n = _expr();
    if (_i != _t.length) throw const FormatException('trailing');
    return n;
  }

  CalcNode _expr() {
    var n = _term();
    while (_peek == '+' || _peek == '-') {
      final op = _next();
      n = _Bin(op, n, _term());
    }
    return n;
  }

  bool _startsFactor(String? t) =>
      t != null &&
      (t == '(' || t == 'π' || t == '√' || RegExp(r'^[\da-z]').hasMatch(t)) &&
      t != 'deg';

  CalcNode _term() {
    var n = _unary();
    while (true) {
      final t = _peek;
      if (t == '*' || t == '/') {
        _next();
        n = _Bin(t!, n, _unary());
      } else if (_startsFactor(t)) {
        n = _Bin('*', n, _power()); // "2π", "3sin(30)", "2(x+1)"
      } else {
        return n;
      }
    }
  }

  CalcNode _unary() {
    if (_peek == '-') {
      _next();
      return _Neg(_unary());
    }
    if (_peek == '+') {
      _next();
      return _unary();
    }
    return _power();
  }

  CalcNode _power() {
    final base = _postfix();
    if (_peek != '^') return base;
    _next();
    return _Bin('^', base, _unary());
  }

  CalcNode _postfix() {
    var n = _primary();
    while (_peek == '!' || _peek == 'deg') {
      n = _next() == '!' ? _Fact(n) : _Deg(n);
    }
    return n;
  }

  CalcNode _primary() {
    final t = _peek;
    if (t == null) throw const FormatException('end');
    _next();
    if (t == '(') {
      final n = _expr();
      if (_peek != ')') throw const FormatException(')');
      _next();
      return n;
    }
    if (t == '|') {
      final n = _expr();
      if (_peek != '|') throw const FormatException('|');
      _next();
      return _Fn('abs', [n]);
    }
    if (t == 'π' || t == 'pi') return _Num(math.pi);
    if (t == 'e') return _Num(math.e);
    if (t == v) return _Var();
    if (t == '√') return _Fn('sqrt', [_power()]);
    if (MathCalc.functions.contains(t)) {
      if (_peek == '(') {
        _next();
        final args = [_expr()];
        if (_peek == ',') {
          _next();
          args.add(_expr());
        }
        if (_peek != ')') throw const FormatException(')');
        _next();
        final deg = _peek == 'deg';
        if (deg) _next();
        final arg = deg ? _Deg(args.first) : args.first;
        // "cos(60°)" → may ° na sa loob
        return _Fn(t, [arg, ...args.skip(1)], degArg: deg || arg is _Deg);
      }
      // "sin 30", "log 100", "sin 30°"
      final arg = _power();
      return _Fn(t, [arg], degArg: arg is _Deg);
    }
    if (RegExp(r'^\d').hasMatch(t)) return _Num(double.parse(t));
    throw const FormatException('primary');
  }
}