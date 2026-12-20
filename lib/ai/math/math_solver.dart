import 'package:zoe_remind/ai/math/math_algebra.dart';
import 'package:zoe_remind/ai/math/math_calc.dart';
import 'package:zoe_remind/ai/math/math_core.dart';
import 'package:zoe_remind/ai/math/math_money.dart';
import 'package:zoe_remind/ai/math/math_pro.dart';
import 'package:zoe_remind/ai/math/math_units.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

export 'package:zoe_remind/ai/math/math_core.dart' show Frac, MathError, Poly, Root;

/// H6b — Code na solver ng math (walang Qwen, laging eksakto). PURE.
///
///   "(3 + 4) × 2 - 5"           → 9                     (PEMDAS)
///   "1/3 + 1/6"                 → 1/2 (0.5)              (fraction, eksakto)
///   "2x + 3 = 11"               → x = 4 + hakbang + check
///   "x^2 - 5x + 6 = 0"          → x = 2 o x = 3          (quadratic formula)
///   "x² + 4 = 0"                → complex: x = ± 2i
///   "x³ - 6x² + 11x - 6 = 0"    → x = 1, 2, 3            (rational root test)
///   "2x + 3 > 7"                → x > 2                  (inequality)
///   "x² - 5x + 6 ≤ 0"           → 2 ≤ x ≤ 3
///   "|2x - 1| = 5"              → x = -2 o x = 3         (kaso 1 / kaso 2)
///   "2x + y = 5, x - y = 1"     → x = 2, y = 1           (Cramer's rule)
///   "(x + 2)(x + 3)"            → x² + 5x + 6            (expand)
///   "20% off 1500", "loan 100k at 12% for 24 months" → [MathMoney] (H6c)
///
/// Purong math lang ang mensahe (pagkatapos tanggalin ang "solve", "ano ang"…).
class MathSolver {
  MathSolver._();

  static final _frames = RegExp(
    r"^(?:(?:please|pls|zoe|hi zoe|hey zoe)[\s,]+)?"
    r"(?:(?:can you|could you|pwede mo bang|paki|pakisagot|pa)\s*-?)?"
    r"(?:solve for [a-z](?:\s*(?:and|,)\s*[a-z])*\s*(?:in|if|:)?|find [a-z]\s*(?:in|if|:)?|hanapin ang [a-z]\s*(?:sa|kung|:)?"
    r"|solve|compute|calculate|evaluate|simplify|expand|i-?simplify|i-?expand|i-?solve(?: mo)?|sagutin mo"
    r"|kuwentahin mo|kwentahin mo|what is|what's|whats|how much is|ano ang|ano ba ang|ano|magkano ang|magkano"
    r"|ilan ang|ilan)\s*:?\s*(?:ang\s+|the\s+)?",
  );

  static final _wordOps = <RegExp, String>{
    RegExp(r'\s+(?:times|multiplied by|beses)\s+'): ' * ',
    RegExp(r'\s+(?:divided by|hinati sa)\s+'): ' / ',
    RegExp(r'\s+(?:plus|dagdag)\s+'): ' + ',
    RegExp(r'\s+(?:minus|bawas)\s+'): ' - ',
    RegExp(r'\s+(?:to the power of|raised to)\s+'): ' ^ ',
    RegExp(r'\s+squared\b'): '^2',
    RegExp(r'\s+cubed\b'): '^3',
    RegExp(r'\s+(?:equals|is equal to|ay katumbas ng)\s+'): ' = ',
    RegExp(r'\s+(?:is greater than or equal to|at least)\s+'): ' >= ',
    RegExp(r'\s+(?:is less than or equal to|at most)\s+'): ' <= ',
    RegExp(r'\s+(?:is greater than|greater than|mas malaki sa)\s+'): ' > ',
    RegExp(r'\s+(?:is less than|less than|mas maliit sa)\s+'): ' < ',
    // dalawang equation: "x + y = 5 and x - y = 1", "… at …"
    RegExp(r'(?<=\d|[a-z)])\s+(?:and|at)\s+(?=[\d(a-z-])'): ', ',
  };

  /// Basahin at lutasin ang [text]. null = hindi purong math.
  static MathResult? solve(String text) {
    if (text.trim().isEmpty || text.length > 160) return null;
    // H6c (K2): porsyento, diskwento, VAT, tip, utang, ipon, tubo.
    final money = MathMoney.solve(text);
    if (money != null) return MathResult._(money.isPercent ? MathKind.percent : MathKind.money, money.lines, number: money.number);
    // Antas 2: "25 kPa to psi" (case-sensitive ang unit, kaya bago mag-lowercase).
    final unit = MathUnits.convert(text);
    if (unit != null) return _units(unit);
    // Antas 3: matrix, derivative, integral, statistics, formula.
    final pro = MathPro.solve(text);
    if (pro != null) return MathResult._(MathKind.pro, pro);
    var s = text.toLowerCase().trim();
    s = s
        .replaceAll('×', '*')
        .replaceAll('·', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('⁴', '^4')
        .replaceAll('≤', '<=')
        .replaceAll('≥', '>=')
        .replaceAll('=<', '<=')
        .replaceAll('=>', '>=')
        .replaceAll('**', '^');
    for (var i = 0; i < 2; i++) {
      s = s.replaceFirst(_frames, '');
    }
    for (final e in _wordOps.entries) {
      s = s.replaceAll(e.key, e.value);
    }
    s = s
        .replaceAll(RegExp(r'\s+(?:for [a-z](?:\s*(?:and|,)\s*[a-z])*)\s*$'), '')
        .replaceAll(RegExp(r'\?+'), '')
        .replaceAll(RegExp(r'(?<![\d)])!+'), '')
        .replaceAllMapped(RegExp(r'(\d),(\d{3})\b'), (m) => '${m[1]}${m[2]}')
        .replaceAll(RegExp(r'\s*;\s*'), ', ')
        .trim();
    s = s.replaceFirst(RegExp(r'[,.]\s*$'), '').trim();
    // "7 + 8 =" / "7 + 8 = ?" → kuwenta lang.
    s = s.replaceFirst(RegExp(r'=\s*$'), '').trim();
    if (s.isEmpty) return null;
    // Antas 2: may function / π / e / scientific notation → numeric.
    if (MathCalc.wants(s)) return _calc(s);
    if (!RegExp(r'^[0-9a-z+\-*/^().=<>|,\s]+$').hasMatch(s)) return null;
    if (RegExp(r'[a-z]{2,}').hasMatch(s)) return null; // may salita pa
    if (!RegExp(r'\d').hasMatch(s)) return null;
    // "0917-123-4567" (phone number), "007" → hindi math.
    if (RegExp(r'(?<![\d.])0\d').hasMatch(s)) return null;

    try {
      if (s.contains(',')) return _system(s);
      if (RegExp('[<>]').hasMatch(s)) return _inequality(s);
      if ('='.allMatches(s).length > 1) return null;
      final equation = s.contains('=');
      // "7 x 8" (walang =) → times; "2x + 3 = 11" → variable.
      if (!equation) {
        s = s.replaceAllMapped(RegExp(r'([\d)])\s*x\s*(?=[\d(])'), (m) => '${m[1]}*');
      }
      final v = _singleVar(s);
      if (v == '') return null; // dalawang variable na walang sistema
      if (!RegExp(r'[+\-*/^=|]').hasMatch(s) && !RegExp(r'\d\s*[a-z(]|\)\s*[\d(a-z]').hasMatch(s)) return null;
      if (!equation) {
        final left = PolyParser(s, v).parse();
        if (v == null) return _value(s, left.constant);
        // "3x", "5k" → walang gagawin (hindi tanong).
        if (left.show(v).replaceAll(' ', '') == pretty(s).replaceAll(' ', '')) return null;
        final out = '${pretty(s)} = ${left.show(v)}';
        return MathResult._(MathKind.simplified, [(out, out)]);
      }
      if (v == null) return null; // "2 + 2 = 4" → walang hinahanap
      final sides = s.split('=');
      final bar = RegExp(r'^\s*\|([^|]+)\|\s*$');
      if (sides.any((x) => (bar.firstMatch(x)?[1] ?? '').contains(v))) return _absolute(s, sides, v);
      final left = PolyParser(sides[0], v).parse();
      final right = PolyParser(sides[1], v).parse();
      return _equation(s, v, left, right);
    } on MathFail catch (e) {
      // "2^x = 50", "x^x = 100" → hindi polynomial → numerical (Antas 2).
      if (e.kind == MathError.unsupported && !s.contains(',') && !s.contains('|')) {
        final calc = _calc(s);
        if (calc != null) return calc;
      }
      return MathResult._error(e.kind);
    } on FormatException {
      return null;
    }
  }

  /// Ang nag-iisang variable, null kung wala, '' kung higit sa isa.
  static String? _singleVar(String s) {
    final letters = {for (final m in RegExp('[a-z]').allMatches(s)) m[0]!};
    if (letters.length > 1) return '';
    return letters.isEmpty ? null : letters.first;
  }

  // ───────────────────────── mga uri ─────────────────────────

  static MathResult _value(String s, Frac v) {
    // "0.1 + 0.2" → 0.3 (decimal ang tanong → decimal ang sagot kung eksakto).
    final sh = v.short();
    var shown = s.contains('.') && !sh.contains('/') ? sh : v.show();
    final d = v.toDouble();
    if (v.isInt && d.abs() >= 1e9) shown = '$shown (${MathCalc.fmt(d)})';
    if (s.contains('.') && d != 0 && d.abs() >= 1e9) shown = MathCalc.fmt(d);
    final out = '${pretty(s)} = $shown';
    return MathResult._(MathKind.value, [(out, out)], value: v);
  }

  static MathResult _equation(String source, String v, Poly left, Poly right) {
    final p = left - right;
    final d = p.degree;
    final src = pretty(source);
    if (d > Poly.maxDegree) throw const MathFail(MathError.tooHigh);
    if (d <= 0) {
      final line = p.isZero
          ? ('Both sides are always equal — every value of $v works. ✅', 'Laging magkapareho ang dalawang panig — kahit anong $v ay tama. ✅')
          : ('No value of $v makes this true — no solution. ❌', 'Walang $v na magpapatotoo nito — walang sagot. ❌');
      return MathResult._(MathKind.equation, [(src, src), line], identity: p.isZero);
    }
    if (d == 1) {
      final a = left[1] - right[1];
      final c = right[0] - left[0];
      final x = c / a;
      // "x = 5" → wala nang ililipat.
      if (a == Frac.one && left.degree == 1 && left[1] == Frac.one && left[0].isZero && right.isConstant) {
        final out = '✅ $v = ${x.show()}';
        return MathResult._(MathKind.equation, [(out, out)], roots: [Root.exact(x)]);
      }
      final steps = <MathLine>[
        (
          'Put $v on one side, numbers on the other: ${_term(a, v)} = ${c.short()}',
          'Ilipat ang $v sa isang panig, ang numero sa kabila: ${_term(a, v)} = ${c.short()}',
        ),
        if (a != Frac.one) ('Divide by ${a.short()}: $v = ${c.short()} ÷ ${a.short()}', 'Hatiin sa ${a.short()}: $v = ${c.short()} ÷ ${a.short()}'),
      ];
      final check = 'Check: ${left.at(x).short()} = ${right.at(x).short()} ✓';
      return MathResult._(
        MathKind.equation,
        [(src, src), ..._numbered(steps), ('✅ $v = ${x.show()}', '✅ $v = ${x.show()}'), (check, check)],
        roots: [Root.exact(x)],
      );
    }
    final r = MathAlgebra.rootsOf(p, v);
    final lines = <MathLine>[(src, src), ..._numbered(r.steps)];
    if (r.complex != null) {
      final (re, im) = r.complex!;
      final reS = re.isZero ? '' : '${re.short()} ';
      final approx = im.exact == null;
      final imS = im.short().replaceAll('≈ ', '');
      final c = '$v ${approx ? '≈' : '='} $reS± ${imS == '1' ? '' : imS}i';
      lines.add((
        'The discriminant is negative, so there is no real solution. Complex: $c',
        'Negative ang discriminant, kaya walang real na sagot. Complex: $c',
      ));
    }
    if (r.roots.isNotEmpty) {
      lines.add(_answer(r.roots, v));
      final exact = r.roots.where((x) => x.exact != null).toList();
      if (exact.isNotEmpty && exact.length == r.roots.length && d >= 3 && !right.isZero) {
        final chk = 'Check: ${exact.map((x) => '${left.at(x.exact!).short()} = ${right.at(x.exact!).short()}').join(' · ')} ✓';
        lines.add((chk, chk));
      }
    } else if (r.complex == null) {
      lines.add(('No real solution. ❌', 'Walang real na sagot. ❌'));
    }
    return MathResult._(MathKind.equation, lines, roots: r.roots);
  }

  static MathLine _answer(List<Root> roots, String v) {
    final parts = [for (final r in roots) r.equals(v)];
    return ('✅ ${parts.join(' or ')}', '✅ ${parts.join(' o ')}');
  }

  static MathResult _inequality(String s) {
    final m = RegExp(r'^(.+?)(<=|>=|<|>)(.+)$').firstMatch(s);
    if (m == null || RegExp('[<>=]').hasMatch(m[3]!)) return MathResult._error(MathError.unsupported);
    final v = _singleVar(s);
    if (v == '') return MathResult._error(MathError.unsupported);
    if (v == null) {
      // "5 > 3" → totoo ba?
      final a = PolyParser(m[1]!, null).parse().constant, b = PolyParser(m[3]!, null).parse().constant;
      final c = a.compareTo(b);
      final ok = switch (m[2]!) { '<' => c < 0, '<=' => c <= 0, '>' => c > 0, _ => c >= 0 };
      final src = pretty(s);
      return MathResult._(MathKind.inequality, [
        ('$src → ${ok ? 'true ✅' : 'false ❌'}', '$src → ${ok ? 'totoo ✅' : 'hindi totoo ❌'}'),
      ]);
    }
    final left = PolyParser(m[1]!, v).parse();
    final right = PolyParser(m[3]!, v).parse();
    if ((left - right).degree > Poly.maxDegree) throw const MathFail(MathError.tooHigh);
    final r = MathAlgebra.inequality(left, right, m[2]!, v);
    final src = pretty(s);
    final lines = <MathLine>[(src, src), ..._numbered(r.steps)];
    if (r.all) {
      lines.add(('✅ every value of $v works', '✅ kahit anong $v ay tama'));
    } else if (r.answer == null) {
      lines.add(('No value of $v works. ❌', 'Walang $v na tama. ❌'));
    } else {
      lines.add(('✅ ${r.answer!.$1}', '✅ ${r.answer!.$2}'));
    }
    return MathResult._(MathKind.inequality, lines);
  }

  static MathResult _absolute(String s, List<String> sides, String v) {
    final bar = RegExp(r'^\s*\|([^|]+)\|\s*$');
    final l = bar.firstMatch(sides[0]), r = bar.firstMatch(sides[1]);
    final String innerSrc, rhsSrc;
    if (l != null && !sides[1].contains('|')) {
      innerSrc = l[1]!;
      rhsSrc = sides[1];
    } else if (r != null && !sides[0].contains('|')) {
      innerSrc = r[1]!;
      rhsSrc = sides[0];
    } else {
      return MathResult._error(MathError.unsupported);
    }
    final inner = PolyParser(innerSrc, v).parse();
    final rhs = PolyParser(rhsSrc, v).parse();
    final res = MathAlgebra.absolute(inner, rhs, v);
    final src = pretty(s);
    final lines = <MathLine>[(src, src), ..._numbered(res.steps)];
    if (res.roots.isEmpty) {
      lines.add(('No solution. ❌', 'Walang sagot. ❌'));
    } else {
      lines.add(_answer(res.roots, v));
      final exact = res.roots.where((x) => x.exact != null).toList();
      if (exact.length == res.roots.length) {
        final chk = 'Check: ${exact.map((x) => '|${inner.at(x.exact!).short()}| = ${rhs.at(x.exact!).short()}').join(' · ')} ✓';
        lines.add((chk, chk));
      }
    }
    return MathResult._(MathKind.absolute, lines, roots: res.roots);
  }

  static MathResult? _system(String s) {
    final parts = [
      for (final p in s.split(',')) if (p.trim().isNotEmpty) p.trim(),
    ];
    if (parts.length < 2 || parts.length > 3) return null;
    if (parts.any((p) => '='.allMatches(p).length != 1 || RegExp('[<>|]').hasMatch(p))) return null;
    final eqs = <(Lin, Lin)>[];
    for (final p in parts) {
      final sides = p.split('=');
      eqs.add((LinParser(sides[0]).parse(), LinParser(sides[1]).parse()));
    }
    final res = MathAlgebra.system(eqs);
    final src = parts.map(pretty).join(',  ');
    final lines = <MathLine>[(src, src), ..._numbered(res.steps)];
    final values = res.values;
    if (values == null) {
      lines.add(res.infinite
          ? ('✅ infinitely many solutions', '✅ walang hanggang dami ng sagot')
          : ('❌ no solution', '❌ walang sagot'));
      return MathResult._(MathKind.system, lines);
    }
    final ans = '✅ ${res.vars.map((v) => '$v = ${values[v]!.show()}').join(', ')}';
    lines.add((ans, ans));
    final chk = 'Check: ${[for (final (l, r) in eqs) '${l.at(values).short()} = ${r.at(values).short()}'].join(' · ')} ✓';
    lines.add((chk, chk));
    return MathResult._(MathKind.system, lines, values: values);
  }

  // ───────────────────────── Antas 2 ─────────────────────────

  static MathResult? _calc(String s) {
    var src = s;
    if (!src.contains('=')) {
      src = src.replaceAllMapped(RegExp(r'([\d)])\s*x\s*(?=[\d(])'), (m) => '${m[1]}*');
    }
    if (!RegExp(r'^[0-9a-zπ√+\-*/^().=|,!°\s]+$').hasMatch(src)) return null;
    if (RegExp(r'(?<![\d.])0\d').hasMatch(src)) return null;
    final r = MathCalc.solve(src);
    if (r == null) return null;
    final shown = prettyCalc(src);
    if (r.value != null) {
      final v = r.value!;
      if (!v.isFinite) return MathResult._error(MathError.domain);
      final out = '$shown = ${MathCalc.fmt(v)}';
      if (r.calls.isEmpty) return MathResult._(MathKind.calc, [(out, out)], number: v);
      // "sin 30" → "sin(30°) = 0.5" (kita ang degrees)
      if (r.calls.length == 1 && r.calls.single.endsWith(' = ${MathCalc.fmt(v)}') && !RegExp(r'[+×/^-]').hasMatch(shown)) {
        return MathResult._(MathKind.calc, [(r.calls.single, r.calls.single)], number: v);
      }
      return MathResult._(
        MathKind.calc,
        [(shown, shown), ..._numbered([for (final c in r.calls) (c, c)]), ('✅ $out', '✅ $out')],
        number: v,
      );
    }
    final v = r.variable!;
    final deg = r.trig && !r.radians ? '°' : '';
    String show(double x) {
      // Malapit sa maikling decimal (0.5, 30, 2.25) → "=", kung hindi "≈".
      final near = (x * 1e4).roundToDouble() / 1e4;
      final exact = (x - near).abs() < 1e-9 * (1 + x.abs());
      return '$v ${exact ? '=' : '≈'} ${MathCalc.fmt(exact ? near : x)}$deg';
    }

    final lines = <MathLine>[(shown, shown), ..._numbered(r.steps)];
    if (r.roots.isEmpty) {
      lines.add((
        '❌ No real solution found in the range I searched.',
        '❌ Walang nahanap na real na sagot sa sinubukang saklaw.',
      ));
      return MathResult._(MathKind.calc, lines);
    }
    final parts = [for (final x in r.roots) show(x)];
    lines.add(('✅ ${parts.join(' or ')}', '✅ ${parts.join(' o ')}'));
    final (l, rr) = r.sides(r.roots.first);
    final chk = 'Check (${show(r.roots.first)}): ${MathCalc.fmt(l)} ≈ ${MathCalc.fmt(rr)} ✓';
    lines.add((chk, chk));
    return MathResult._(MathKind.calc, lines, numbers: r.roots);
  }

  static MathResult _units(UnitResult u) {
    if (u.mismatch) {
      final (aEn, aTl) = MathUnits.dimName(u.from.dim);
      final (bEn, bTl) = MathUnits.dimName(u.to.dim);
      return MathResult._(MathKind.units, [
        (
          "Can't convert ${u.from.symbol} ($aEn) to ${u.to.symbol} ($bEn) — different kinds of unit. 📏",
          'Hindi ma-convert ang ${u.from.symbol} ($aTl) sa ${u.to.symbol} ($bTl) — magkaibang uri. 📏',
        ),
      ]);
    }
    final f = MathCalc.fmt;
    final src = '${f(u.value)} ${u.from.symbol} → ${u.to.symbol}';
    final ans = '✅ ${f(u.value)} ${u.from.symbol} = ${f(u.result)} ${u.to.symbol}';
    final back = MathUnits.convert('${u.result} ${_plain(u.to.symbol)} to ${_plain(u.from.symbol)}');
    final lines = <MathLine>[(src, src), ..._numbered(u.steps), (ans, ans)];
    if (back != null && !back.mismatch) {
      final chk = 'Check: ${f(u.result)} ${u.to.symbol} = ${f(back.result)} ${u.from.symbol} ✓';
      lines.add((chk, chk));
    }
    return MathResult._(MathKind.units, lines, number: u.result);
  }

  /// "°C" → "°C", "m²" → "m2" (para mabasa ulit sa check).
  static String _plain(String sym) => sym.replaceAll('²', '2').replaceAll('³', '3');

  static List<MathLine> _numbered(List<MathLine> steps) => [
        for (var i = 0; i < steps.length; i++) ('${i + 1}. ${steps[i].$1}', '${i + 1}. ${steps[i].$2}'),
      ];

  static String _term(Frac a, String v) {
    if (a == Frac.one) return v;
    if (a == -Frac.one) return '-$v';
    final sh = a.short();
    return sh.contains('/') ? '($sh)$v' : '$sh$v';
  }

  // ───────────────────────── linya ─────────────────────────

  /// Ang sagot ni Zoe para sa [r].
  static String say(MathResult r, ZoeLanguage lang) {
    if (r.error != null) {
      final (en, tl) = switch (r.error!) {
        MathError.divideByZero => ("Can't divide by 0. 🙂", 'Hindi puwedeng hatiin sa 0. 🙂'),
        MathError.tooHigh => (
            'That goes past power 6 — too big for me for now. 📐',
            'Lampas na sa power 6 — hindi ko pa kaya iyan. 📐',
          ),
        MathError.nonlinear => (
            'For systems I can do linear equations only (no x·y or x²). 📐',
            'Sa sistema ng equation, linear lang ang kaya ko (walang x·y o x²). 📐',
          ),
        MathError.domain => (
            'Out of the domain — e.g. ln or √ of a negative number, or tan(90°). 📐',
            'Wala sa domain — hal. ln o √ ng negative, o tan(90°). 📐',
          ),
        MathError.mismatch => (
            'I need as many equations as variables (2 or 3). 📐',
            'Kailangan ng kasing-daming equation at variable (2 o 3). 📐',
          ),
        MathError.unsupported => (
            "I can't solve that form yet — try something like 2x + 3 = 11 or x² - 5x + 6 = 0. 📐",
            'Hindi ko pa kaya ang ganyang anyo — subukan ang tulad ng 2x + 3 = 11 o x² - 5x + 6 = 0. 📐',
          ),
      };
      return lang == ZoeLanguage.english ? en : tl;
    }
    return [for (final l in r.lines) lang == ZoeLanguage.english ? l.$1 : l.$2].join('\n');
  }

  /// "2*x+3=11" → "2x + 3 = 11".
  static String pretty(String s) => s
      .replaceAll(RegExp(r'\s+'), '')
      .replaceAllMapped(RegExp(r'(\d)\*([a-z(])'), (m) => '${m[1]}${m[2]}')
      .replaceAll('*', ' × ')
      .replaceAll('+', ' + ')
      .replaceAllMapped(RegExp(r'(?<=[\w)])-'), (_) => ' - ')
      .replaceAll('<=', ' ≤ ')
      .replaceAll('>=', ' ≥ ')
      .replaceAllMapped(RegExp(r'(?<![≤≥])([<>])(?!=)'), (m) => ' ${m[1]} ')
      .replaceAll('=', ' = ')
      .replaceAllMapped(RegExp(r'\^(-?\d+)(?![\d.])'), (m) => m[1]!.split('').map((c) => _sup[c]!).join())
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static const _sup = {'-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹'};

  /// Pang-display ng Antas 2 (pinananatili ang espasyo: "sin 30", "log 1000").
  static String prettyCalc(String s) => s
      .replaceAllMapped(RegExp(r'(\d(?:\.\d+)?)e([+-]?\d+)'), (m) => '${m[1]} × 10^${m[2]}')
      .replaceAll(RegExp(r'\s*\*\s*'), ' × ')
      .replaceAll(RegExp(r'\s*/\s*'), '/')
      .replaceAll(RegExp(r'\s*\+\s*'), ' + ')
      .replaceAll(RegExp(r'\s*=\s*'), ' = ')
      .replaceAll(RegExp(r'(?<![a-z])pi(?![a-z])'), 'π')
      .replaceAll(RegExp(r'\bsqrt\s*'), '√')
      .replaceAllMapped(RegExp(r'\^\(?(-?\d+)\)?(?![\d.])'), (m) => m[1]!.split('').map((c) => _sup[c]!).join())
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

enum MathKind { value, simplified, equation, inequality, absolute, system, calc, units, pro, percent, money, error }

/// Sagot ng [MathSolver.solve].
class MathResult {
  MathResult._(
    this.kind,
    this.lines, {
    this.value,
    this.roots = const [],
    this.values,
    this.identity = false,
    this.number,
    this.numbers = const [],
  }) : error = null;
  MathResult._error(MathError this.error)
      : kind = MathKind.error,
        lines = const [],
        value = null,
        roots = const [],
        values = null,
        identity = false,
        number = null,
        numbers = const [];

  final MathKind kind;

  /// Mga linya (EN, TL).
  final List<MathLine> lines;
  final Frac? value;
  final List<Root> roots;
  final Map<String, Frac>? values;
  final bool identity;
  final MathError? error;

  /// Antas 2: numeric na sagot (kuwenta / unit) at mga numerical na root.
  final double? number;
  final List<double> numbers;
}