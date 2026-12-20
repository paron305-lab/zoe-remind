import 'dart:math' as math;

/// H6b — Mga bahagi ng MathSolver: eksaktong fraction ([Frac]), polynomial sa
/// isang variable ([Poly]), linear na may ilang variable ([Lin]), at ang mga
/// parser. PURE.


/// Isang sagot: eksakto (fraction) o tantiya (may √ na hindi buo).
class Root {
  const Root.exact(Frac this.exact) : approx = null;
  const Root.approx(double this.approx) : exact = null;
  final Frac? exact;
  final double? approx;

  double get value => exact?.toDouble() ?? approx!;

  String show() => exact?.show() ?? '≈ ${Frac.decimal(approx!)}';

  /// Maikli: "4", "2.5", "1/3", "≈ 1.4142".
  String short() => exact?.short() ?? '≈ ${Frac.decimal(approx!)}';

  /// "x = 4" / "x ≈ 1.4142".
  String equals(String v) => exact != null ? '$v = ${exact!.show()}' : '$v ≈ ${Frac.decimal(approx!)}';
}

/// Hindi malutas (hatiin sa 0, masyadong mataas, hindi pa kaya).
class MathFail implements Exception {
  const MathFail(this.kind);
  final MathError kind;
}

enum MathError { divideByZero, tooHigh, unsupported, nonlinear, mismatch, domain }

/// Eksaktong fraction (BigInt).
class Frac implements Comparable<Frac> {
  factory Frac(BigInt n, BigInt d) {
    if (d == BigInt.zero) throw const MathFail(MathError.divideByZero);
    if (d.isNegative) {
      n = -n;
      d = -d;
    }
    final g = n.gcd(d);
    return g == BigInt.zero || g == BigInt.one ? Frac._(n, d) : Frac._(n ~/ g, d ~/ g);
  }
  const Frac._(this.n, this.d);

  factory Frac.from(int v) => Frac._(BigInt.from(v), BigInt.one);

  /// "2.5" → 5/2.
  factory Frac.parse(String s) {
    final dot = s.indexOf('.');
    if (dot < 0) return Frac._(BigInt.parse(s), BigInt.one);
    final digits = s.length - dot - 1;
    return Frac(BigInt.parse(s.replaceFirst('.', '')), BigInt.from(10).pow(digits));
  }

  static final zero = Frac._(BigInt.zero, BigInt.one);
  static final one = Frac._(BigInt.one, BigInt.one);

  final BigInt n;
  final BigInt d;

  bool get isZero => n == BigInt.zero;
  Frac get abs => isNegative ? -this : this;
  bool get isNegative => n.isNegative;
  bool get isInt => d == BigInt.one;

  Frac operator +(Frac o) => Frac(n * o.d + o.n * d, d * o.d);
  Frac operator -(Frac o) => Frac(n * o.d - o.n * d, d * o.d);
  Frac operator *(Frac o) => Frac(n * o.n, d * o.d);
  Frac operator /(Frac o) => Frac(n * o.d, d * o.n);
  Frac operator -() => Frac._(-n, d);
  bool operator <(Frac o) => compareTo(o) < 0;

  @override
  int compareTo(Frac o) => (n * o.d).compareTo(o.n * d);

  @override
  bool operator ==(Object other) => other is Frac && other.n == n && other.d == d;

  @override
  int get hashCode => Object.hash(n, d);

  double toDouble() => n.toDouble() / d.toDouble();

  /// √ kapag buo ang ugat ng numerator at denominator; null kung hindi.
  Frac? sqrtExact() {
    if (isNegative) return null;
    final a = _isqrt(n), b = _isqrt(d);
    if (a * a != n || b * b != d) return null;
    return Frac(a, b);
  }

  static BigInt _isqrt(BigInt x) {
    if (x < BigInt.two) return x;
    var r = BigInt.from(_sqrtD(x.toDouble()));
    while (r * r > x) {
      r -= BigInt.one;
    }
    while ((r + BigInt.one) * (r + BigInt.one) <= x) {
      r += BigInt.one;
    }
    return r;
  }

  static double _sqrtD(double x) => math.sqrt(x);

  /// Maikli (para sa mga hakbang): "4", "2.5", "1/3".
  String short() {
    if (isInt) return '$n';
    final v = toDouble();
    final dec = decimal(v);
    return double.tryParse(dec) == v ? dec : '$n/$d';
  }

  /// "4", "-3", "7/2 (3.5)", "1/3 (≈ 0.3333)".
  String show() {
    if (isInt) return '$n';
    final v = toDouble();
    final dec = decimal(v);
    final exact = double.tryParse(dec) == v;
    return '$n/$d (${exact ? '' : '≈ '}$dec)';
  }

  /// Hanggang 4 na decimal, walang sobrang 0.
  static String decimal(double v) {
    var s = v.toStringAsFixed(4);
    if (s.contains('.')) s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    return s == '-0' ? '0' : s;
  }

  @override
  String toString() => show();
}

/// Polynomial sa isang variable: power → coefficient.
class Poly {
  /// Pinakamataas na power na tinatanggap (expand / equation).
  static const maxDegree = 6;

  Poly(Map<int, Frac> terms) : _t = {for (final e in terms.entries) if (!e.value.isZero) e.key: e.value};
  Poly.constant(Frac c) : this({0: c});

  final Map<int, Frac> _t;

  Frac operator [](int power) => _t[power] ?? Frac.zero;

  int get degree => _t.isEmpty ? 0 : _t.keys.reduce((a, b) => a > b ? a : b);
  bool get isZero => _t.isEmpty;
  bool get isConstant => _t.keys.every((k) => k == 0);
  Frac get constant => this[0];

  Poly operator +(Poly o) => Poly({
        for (final k in {..._t.keys, ...o._t.keys}) k: this[k] + o[k],
      });
  Poly operator -(Poly o) => Poly({
        for (final k in {..._t.keys, ...o._t.keys}) k: this[k] - o[k],
      });
  Poly operator -() => Poly({for (final e in _t.entries) e.key: -e.value});
  Poly operator *(Poly o) {
    final out = <int, Frac>{};
    for (final a in _t.entries) {
      for (final b in o._t.entries) {
        final k = a.key + b.key;
        if (k > Poly.maxDegree) throw const MathFail(MathError.tooHigh);
        out[k] = (out[k] ?? Frac.zero) + a.value * b.value;
      }
    }
    return Poly(out);
  }

  /// Halaga (double) kapag ang variable = [x].
  double atD(double x) {
    var sum = 0.0;
    for (final e in _t.entries) {
      sum += e.value.toDouble() * math.pow(x, e.key);
    }
    return sum;
  }

  /// Mga power na may laman.
  Iterable<int> get powers => _t.keys;

  /// Hatiin sa (x − r) (synthetic division). [r] ay root kaya walang tira.
  Poly divideByRoot(Frac r) {
    final d = degree;
    final out = <int, Frac>{};
    var carry = Frac.zero;
    for (var k = d; k >= 1; k--) {
      carry = carry * r + this[k];
      out[k - 1] = carry;
    }
    return Poly(out);
  }

  /// Halaga kapag ang variable = [x].
  Frac at(Frac x) {
    var sum = Frac.zero;
    for (final e in _t.entries) {
      var p = Frac.one;
      for (var i = 0; i < e.key; i++) {
        p = p * x;
      }
      sum = sum + e.value * p;
    }
    return sum;
  }

  /// "x² + 5x + 6".
  String show(String v) {
    if (_t.isEmpty) return '0';
    final keys = _t.keys.toList()..sort((a, b) => b.compareTo(a));
    final b = StringBuffer();
    for (final k in keys) {
      final c = _t[k]!;
      final neg = c.isNegative;
      final abs = neg ? -c : c;
      final coef = abs.isInt ? '${abs.n}' : '(${abs.n}/${abs.d})';
      final varPart = switch (k) {
        0 => '',
        1 => v,
        2 => '$v²',
        3 => '$v³',
        4 => '$v⁴',
        5 => '$v⁵',
        6 => '$v⁶',
        _ => '$v^$k',
      };
      final body = k == 0 ? coef : (abs == Frac.one ? varPart : '$coef$varPart');
      if (b.isEmpty) {
        b.write(neg ? '-$body' : body);
      } else {
        b.write(neg ? ' - $body' : ' + $body');
      }
    }
    return b.toString();
  }
}

/// Recursive descent: expr → term → unary → power → primary.
class PolyParser {
  PolyParser(String src, this.v) : _toks = _tokenize(src, v);

  final String? v;
  final List<String> _toks;
  var _i = 0;

  static List<String> _tokenize(String src, String? v) {
    final raw = RegExp(r'\d+(?:\.\d+)?|[a-z]|[+\-*/^()|]').allMatches(src.replaceAll(' ', '')).map((m) => m[0]!).toList();
    if (raw.join() != src.replaceAll(' ', '')) throw const FormatException('token');
    // Implicit na multiply: 2x, 3(…), (…)(…), (…)2, (…)x, x(…)
    final out = <String>[];
    for (final t in raw) {
      if (out.isNotEmpty) {
        final p = out.last;
        final pEnd = RegExp(r'^[\d.]+$').hasMatch(p) || p == ')' || p == v;
        final tStart = t == '(' || t == v || RegExp(r'^\d').hasMatch(t);
        // "x2" (variable bago numero) → hindi tinatanggap
        if (p == v && RegExp(r'^\d').hasMatch(t)) throw const FormatException('x2');
        if (pEnd && tStart) out.add('*');
      }
      out.add(t);
    }
    if (out.isEmpty) throw const FormatException('empty');
    return out;
  }

  String? get _peek => _i < _toks.length ? _toks[_i] : null;
  String _next() => _toks[_i++];

  Poly parse() {
    final p = _expr();
    if (_i != _toks.length) throw const FormatException('trailing');
    return p;
  }

  Poly _expr() {
    var p = _term();
    while (_peek == '+' || _peek == '-') {
      final op = _next();
      final q = _term();
      p = op == '+' ? p + q : p - q;
    }
    return p;
  }

  Poly _term() {
    var p = _unary();
    while (_peek == '*' || _peek == '/') {
      final op = _next();
      final q = _unary();
      if (op == '*') {
        p = p * q;
      } else {
        if (!q.isConstant) throw const MathFail(MathError.unsupported);
        if (q.constant.isZero) throw const MathFail(MathError.divideByZero);
        p = p * Poly.constant(Frac.one / q.constant);
      }
    }
    return p;
  }

  Poly _unary() {
    if (_peek == '-') {
      _next();
      return -_unary();
    }
    if (_peek == '+') {
      _next();
      return _unary();
    }
    return _power();
  }

  Poly _power() {
    final base = _primary();
    if (_peek != '^') return base;
    _next();
    final e = _unary();
    if (!e.isConstant || !e.constant.isInt || e.constant.isNegative) {
      // 2^-1 o 2^(1/2): para sa numero lang
      if (base.isConstant && e.isConstant && e.constant.isInt) {
        final k = -e.constant.n.toInt();
        if (k > 20) throw const MathFail(MathError.unsupported);
        var r = Frac.one;
        for (var i = 0; i < k; i++) {
          r = r * base.constant;
        }
        return Poly.constant(Frac.one / r);
      }
      throw const MathFail(MathError.unsupported);
    }
    final k = e.constant.n.toInt();
    if (base.isConstant) {
      if (k > 60) throw const MathFail(MathError.unsupported);
      var r = Frac.one;
      for (var i = 0; i < k; i++) {
        r = r * base.constant;
      }
      return Poly.constant(r);
    }
    if (k > Poly.maxDegree) throw const MathFail(MathError.tooHigh);
    var r = Poly.constant(Frac.one);
    for (var i = 0; i < k; i++) {
      r = r * base;
    }
    return r;
  }

  Poly _primary() {
    final t = _peek;
    if (t == null) throw const FormatException('end');
    _next();
    if (t == '(') {
      final p = _expr();
      if (_peek != ')') throw const FormatException(')');
      _next();
      return p;
    }
    if (t == '|') {
      // |…| ng numero lang; may variable → MathSolver (kaso 1 / kaso 2).
      final p = _expr();
      if (_peek != '|') throw const FormatException('|');
      _next();
      if (!p.isConstant) throw const MathFail(MathError.unsupported);
      final c = p.constant;
      return Poly.constant(c.isNegative ? -c : c);
    }
    if (t == v) return Poly({1: Frac.one});
    if (RegExp(r'^\d').hasMatch(t)) return Poly.constant(Frac.parse(t));
    throw const FormatException('primary');
  }
}


/// Linear na may ilang variable: Σ aᵢ·vᵢ + c (para sa sistema ng equation).
class Lin {
  Lin(Map<String, Frac> coef, this.c) : coef = {for (final e in coef.entries) if (!e.value.isZero) e.key: e.value};
  Lin.constant(Frac c) : this(const {}, c);

  final Map<String, Frac> coef;
  final Frac c;

  bool get isConstant => coef.isEmpty;
  Frac operator [](String v) => coef[v] ?? Frac.zero;

  Lin operator +(Lin o) => Lin({for (final k in {...coef.keys, ...o.coef.keys}) k: this[k] + o[k]}, c + o.c);
  Lin operator -(Lin o) => Lin({for (final k in {...coef.keys, ...o.coef.keys}) k: this[k] - o[k]}, c - o.c);
  Lin operator -() => Lin({for (final e in coef.entries) e.key: -e.value}, -c);
  Lin scale(Frac k) => Lin({for (final e in coef.entries) e.key: e.value * k}, c * k);

  Frac at(Map<String, Frac> values) {
    var sum = c;
    for (final e in coef.entries) {
      sum = sum + e.value * (values[e.key] ?? Frac.zero);
    }
    return sum;
  }
}

/// Parser ng linear na may ilang variable (isang letra bawat variable).
/// "2x + 3y - z" · "3(x - 2y)" · "x/2" — bawal ang x·y o x² (nonlinear).
class LinParser {
  LinParser(String src) : _toks = _tokenize(src);

  final List<String> _toks;
  var _i = 0;

  static List<String> _tokenize(String src) {
    final clean = src.replaceAll(' ', '');
    final raw = RegExp(r'\d+(?:\.\d+)?|[a-z]|[+\-*/^()]').allMatches(clean).map((m) => m[0]!).toList();
    if (raw.join() != clean) throw const FormatException('token');
    final out = <String>[];
    bool isVar(String t) => RegExp(r'^[a-z]$').hasMatch(t);
    for (final t in raw) {
      if (out.isNotEmpty) {
        final p = out.last;
        final pEnd = RegExp(r'^[\d.]+$').hasMatch(p) || p == ')' || isVar(p);
        final tStart = t == '(' || isVar(t) || RegExp(r'^\d').hasMatch(t);
        if (isVar(p) && RegExp(r'^\d').hasMatch(t)) throw const FormatException('x2');
        if (pEnd && tStart) out.add('*');
      }
      out.add(t);
    }
    if (out.isEmpty) throw const FormatException('empty');
    return out;
  }

  String? get _peek => _i < _toks.length ? _toks[_i] : null;
  String _next() => _toks[_i++];

  Lin parse() {
    final p = _expr();
    if (_i != _toks.length) throw const FormatException('trailing');
    return p;
  }

  Lin _expr() {
    var p = _term();
    while (_peek == '+' || _peek == '-') {
      final op = _next();
      final q = _term();
      p = op == '+' ? p + q : p - q;
    }
    return p;
  }

  Lin _term() {
    var p = _unary();
    while (_peek == '*' || _peek == '/') {
      final op = _next();
      final q = _unary();
      if (op == '*') {
        if (!p.isConstant && !q.isConstant) throw const MathFail(MathError.nonlinear);
        p = p.isConstant ? q.scale(p.c) : p.scale(q.c);
      } else {
        if (!q.isConstant) throw const MathFail(MathError.nonlinear);
        if (q.c.isZero) throw const MathFail(MathError.divideByZero);
        p = p.scale(Frac.one / q.c);
      }
    }
    return p;
  }

  Lin _unary() {
    if (_peek == '-') {
      _next();
      return -_unary();
    }
    if (_peek == '+') {
      _next();
      return _unary();
    }
    final base = _primary();
    if (_peek != '^') return base;
    _next();
    final e = _unary();
    if (!base.isConstant || !e.isConstant || !e.c.isInt || e.c.isNegative) {
      throw const MathFail(MathError.nonlinear);
    }
    var r = Frac.one;
    for (var i = 0; i < e.c.n.toInt() && i < 60; i++) {
      r = r * base.c;
    }
    return Lin.constant(r);
  }

  Lin _primary() {
    final t = _peek;
    if (t == null) throw const FormatException('end');
    _next();
    if (t == '(') {
      final p = _expr();
      if (_peek != ')') throw const FormatException(')');
      _next();
      return p;
    }
    if (RegExp(r'^[a-z]$').hasMatch(t)) return Lin({t: Frac.one}, Frac.zero);
    if (RegExp(r'^\d').hasMatch(t)) return Lin.constant(Frac.parse(t));
    throw const FormatException('primary');
  }
}