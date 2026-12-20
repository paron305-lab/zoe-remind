import 'dart:math' as math;

import 'package:zoe_remind/ai/math/math_algebra.dart' show MathLine;
import 'package:zoe_remind/ai/math/math_calc.dart';

/// H6b — Unit conversion ng MathSolver (Antas 2). PURE.
///
///   "25 kPa to psi" · "5 mA to A" · "100 km/h to m/s" · "37 °C to °F"
///   "convert 10 ft to m" · "how many cm in 5 inches" · "ilang kg ang 150 lb"
///
/// Case-sensitive ang simbolo (mA ≠ MA); kapag maliit na titik lahat
/// ("25 kpa to psi"), ang karaniwang gamit ang pinipili (kPa, mA, MHz).
class MathUnits {
  MathUnits._();

  static const _prefixes = <String, double>{
    'p': 1e-12, 'n': 1e-9, 'u': 1e-6, 'µ': 1e-6, 'μ': 1e-6, 'm': 1e-3, //
    'c': 1e-2, 'k': 1e3, 'M': 1e6, 'G': 1e9, 'T': 1e12,
  };

  /// Mga base na puwedeng lagyan ng prefix: simbolo → (uri, factor sa SI).
  static const _bases = <String, (String, double)>{
    'm': ('length', 1), 'g': ('mass', 1e-3), 's': ('time', 1), 'A': ('current', 1), 'V': ('voltage', 1),
    'W': ('power', 1), 'Pa': ('pressure', 1), 'Hz': ('frequency', 1), 'J': ('energy', 1), 'N': ('force', 1),
    'Ω': ('resistance', 1), 'ohm': ('resistance', 1), 'L': ('volume', 1e-3), 'B': ('data', 1),
    'Wh': ('energy', 3600), 'eV': ('energy', 1.602176634e-19), 'F': ('capacitance', 1), 'H': ('inductance', 1),
  };

  /// Kapag maliit na titik ang tinype: mega (M) ang karaniwan sa mga ito, milli (m) sa iba.
  static const _megaFirst = {'Pa', 'Hz', 'B', 'Ω', 'ohm', 'Wh', 'eV'};

  /// Iba pang unit: pangalan → (simbolo, uri, factor sa SI).
  static const _others = <String, (String, String, double)>{
    // length
    'in': ('in', 'length', 0.0254), 'inch': ('in', 'length', 0.0254), 'inches': ('in', 'length', 0.0254),
    'ft': ('ft', 'length', 0.3048), 'foot': ('ft', 'length', 0.3048), 'feet': ('ft', 'length', 0.3048),
    'yd': ('yd', 'length', 0.9144), 'yard': ('yd', 'length', 0.9144), 'yards': ('yd', 'length', 0.9144),
    'mi': ('mi', 'length', 1609.344), 'mile': ('mi', 'length', 1609.344), 'miles': ('mi', 'length', 1609.344),
    'nmi': ('nmi', 'length', 1852), 'meter': ('m', 'length', 1), 'meters': ('m', 'length', 1),
    'metre': ('m', 'length', 1), 'metres': ('m', 'length', 1), 'kilometer': ('km', 'length', 1000),
    'kilometers': ('km', 'length', 1000), 'centimeter': ('cm', 'length', 0.01), 'centimeters': ('cm', 'length', 0.01),
    'millimeter': ('mm', 'length', 0.001), 'millimeters': ('mm', 'length', 0.001),
    // mass
    'lb': ('lb', 'mass', 0.45359237), 'lbs': ('lb', 'mass', 0.45359237), 'pound': ('lb', 'mass', 0.45359237),
    'pounds': ('lb', 'mass', 0.45359237), 'oz': ('oz', 'mass', 0.028349523125), 'ounce': ('oz', 'mass', 0.028349523125),
    'ounces': ('oz', 'mass', 0.028349523125), 't': ('t', 'mass', 1000), 'tonne': ('t', 'mass', 1000),
    'tonnes': ('t', 'mass', 1000), 'kilogram': ('kg', 'mass', 1), 'kilograms': ('kg', 'mass', 1),
    'kilo': ('kg', 'mass', 1), 'kilos': ('kg', 'mass', 1), 'gram': ('g', 'mass', 1e-3), 'grams': ('g', 'mass', 1e-3),
    // time
    'sec': ('s', 'time', 1), 'second': ('s', 'time', 1), 'seconds': ('s', 'time', 1), 'segundo': ('s', 'time', 1),
    'min': ('min', 'time', 60), 'mins': ('min', 'time', 60), 'minute': ('min', 'time', 60),
    'minutes': ('min', 'time', 60), 'minuto': ('min', 'time', 60), 'h': ('h', 'time', 3600),
    'hr': ('h', 'time', 3600), 'hrs': ('h', 'time', 3600), 'hour': ('h', 'time', 3600),
    'hours': ('h', 'time', 3600), 'oras': ('h', 'time', 3600), 'day': ('day', 'time', 86400),
    'days': ('day', 'time', 86400), 'araw': ('day', 'time', 86400), 'week': ('week', 'time', 604800),
    'weeks': ('week', 'time', 604800), 'year': ('year', 'time', 31536000), 'years': ('year', 'time', 31536000),
    // speed
    'm/s': ('m/s', 'speed', 1), 'km/h': ('km/h', 'speed', 1 / 3.6), 'kmh': ('km/h', 'speed', 1 / 3.6),
    'kph': ('km/h', 'speed', 1 / 3.6), 'kmph': ('km/h', 'speed', 1 / 3.6), 'mph': ('mph', 'speed', 0.44704),
    'ft/s': ('ft/s', 'speed', 0.3048), 'knot': ('kn', 'speed', 1852 / 3600), 'knots': ('kn', 'speed', 1852 / 3600),
    'kn': ('kn', 'speed', 1852 / 3600),
    // area
    'm2': ('m²', 'area', 1), 'm^2': ('m²', 'area', 1), 'm²': ('m²', 'area', 1), 'sqm': ('m²', 'area', 1),
    'km2': ('km²', 'area', 1e6), 'km^2': ('km²', 'area', 1e6), 'km²': ('km²', 'area', 1e6),
    'cm2': ('cm²', 'area', 1e-4), 'cm^2': ('cm²', 'area', 1e-4), 'cm²': ('cm²', 'area', 1e-4),
    'mm2': ('mm²', 'area', 1e-6), 'mm²': ('mm²', 'area', 1e-6), 'ft2': ('ft²', 'area', 0.09290304),
    'ft^2': ('ft²', 'area', 0.09290304), 'ft²': ('ft²', 'area', 0.09290304), 'sqft': ('ft²', 'area', 0.09290304),
    'in2': ('in²', 'area', 0.00064516), 'in²': ('in²', 'area', 0.00064516), 'acre': ('acre', 'area', 4046.8564224),
    'acres': ('acre', 'area', 4046.8564224), 'ha': ('ha', 'area', 1e4), 'hectare': ('ha', 'area', 1e4),
    'hectares': ('ha', 'area', 1e4),
    // volume
    'l': ('L', 'volume', 1e-3), 'liter': ('L', 'volume', 1e-3), 'liters': ('L', 'volume', 1e-3),
    'litre': ('L', 'volume', 1e-3), 'litres': ('L', 'volume', 1e-3), 'litro': ('L', 'volume', 1e-3),
    'ml': ('mL', 'volume', 1e-6), 'm3': ('m³', 'volume', 1), 'm^3': ('m³', 'volume', 1), 'm³': ('m³', 'volume', 1),
    'cm3': ('cm³', 'volume', 1e-6), 'cm³': ('cm³', 'volume', 1e-6), 'cc': ('cm³', 'volume', 1e-6),
    'gal': ('gal', 'volume', 0.003785411784), 'gallon': ('gal', 'volume', 0.003785411784),
    'gallons': ('gal', 'volume', 0.003785411784), 'ft3': ('ft³', 'volume', 0.028316846592),
    'ft³': ('ft³', 'volume', 0.028316846592),
    // pressure
    'bar': ('bar', 'pressure', 1e5), 'mbar': ('mbar', 'pressure', 100), 'atm': ('atm', 'pressure', 101325),
    'psi': ('psi', 'pressure', 6894.757293168), 'mmhg': ('mmHg', 'pressure', 133.322387415),
    'torr': ('Torr', 'pressure', 101325 / 760),
    // energy / power / force
    'cal': ('cal', 'energy', 4.184), 'kcal': ('kcal', 'energy', 4184), 'btu': ('BTU', 'energy', 1055.05585262),
    'hp': ('hp', 'power', 745.69987158227), 'lbf': ('lbf', 'force', 4.4482216152605),
    'kgf': ('kgf', 'force', 9.80665), 'coulomb': ('C', 'charge', 1), 'coulombs': ('C', 'charge', 1),
    'volt': ('V', 'voltage', 1), 'volts': ('V', 'voltage', 1), 'amp': ('A', 'current', 1), 'amps': ('A', 'current', 1),
    'watt': ('W', 'power', 1), 'watts': ('W', 'power', 1), 'ohms': ('Ω', 'resistance', 1),
    // data (binary)
    'kib': ('KiB', 'data', 1024), 'mib': ('MiB', 'data', 1048576), 'gib': ('GiB', 'data', 1073741824),
    'kb': ('kB', 'data', 1000), 'bytes': ('B', 'data', 1), 'byte': ('B', 'data', 1),
    // angle
    'deg': ('°', 'angle', math.pi / 180), 'degree': ('°', 'angle', math.pi / 180),
    'degrees': ('°', 'angle', math.pi / 180), 'rad': ('rad', 'angle', 1), 'radian': ('rad', 'angle', 1),
    'radians': ('rad', 'angle', 1),
  };

  static const _temps = {
    'c': 'C', '°c': 'C', 'degc': 'C', 'celsius': 'C', 'f': 'F', '°f': 'F', 'degf': 'F', 'fahrenheit': 'F',
    'k': 'K', 'kelvin': 'K',
  };

  static const _dimNames = <String, (String, String)>{
    'length': ('length', 'haba'), 'mass': ('mass', 'bigat'), 'time': ('time', 'oras'), 'speed': ('speed', 'bilis'),
    'area': ('area', 'area'), 'volume': ('volume', 'volume'), 'pressure': ('pressure', 'presyon'),
    'energy': ('energy', 'enerhiya'), 'power': ('power', 'power'), 'force': ('force', 'puwersa'),
    'current': ('current', 'kuryente (current)'), 'voltage': ('voltage', 'boltahe'), 'resistance': ('resistance', 'resistance'),
    'frequency': ('frequency', 'frequency'), 'capacitance': ('capacitance', 'capacitance'),
    'inductance': ('inductance', 'inductance'), 'charge': ('charge', 'charge'), 'data': ('data', 'data'),
    'angle': ('angle', 'anggulo'), 'temperature': ('temperature', 'temperatura'),
  };

  static final _num = r'(-?\d+(?:[.,]\d+)*(?:e[+-]?\d+)?)';
  static final _unit = r'([°a-zA-Zµμ²³Ω][\wµμ²³Ω/^°]*)';
  static final _forms = [
    // "25 kPa to psi", "convert 10 ft to m", "ano ang 5 km sa miles"
    RegExp('^(?:(?:please |pls )?(?:convert|i-?convert(?: mo)?|what is|what\'s|ano ang|ilan ang|magkano ang)\\s+)?'
        '$_num\\s*$_unit\\s+(?:to|in|into|sa|->|→|=|patungong|papuntang)\\s+$_unit\\s*\\??\$'),
  ];
  // "how many cm in 5 inches", "ilang kg ang 150 lb", "ilang minuto sa 3 oras"
  static final _howMany = RegExp(
      '^(?:how many|ilang|ilan ang)\\s+$_unit\\s+(?:are |is )?(?:in|ang|sa|is|are)\\s+(?:an? |isang )?$_num?\\s*$_unit\\s*\\??\$');

  /// Unit conversion ba ang [text]? null = hindi.
  static UnitResult? convert(String text) {
    var t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    t = t.replaceAllMapped(RegExp(r'\b(\w+) per (\w+)\b'), (m) => '${m[1]}/${m[2]}');
    t = t.replaceAll('° C', '°C').replaceAll('° F', '°F');
    String? numS, from, to;
    final lowerHead = t.toLowerCase();
    final m1 = _forms.first.firstMatch(t) ?? _forms.first.firstMatch(_lowerKeywords(t));
    if (m1 != null) {
      numS = m1[1];
      from = m1[2];
      to = m1[3];
    } else {
      final m2 = _howMany.firstMatch(_lowerKeywords(t));
      if (m2 == null || !lowerHead.startsWith(RegExp('how many|ilang|ilan ang'))) return null;
      to = m2[1];
      numS = m2[2] ?? '1';
      from = m2[3];
    }
    final value = double.tryParse(numS!.replaceAll(',', ''));
    if (value == null) return null;
    final a = _lookup(from!), b = _lookup(to!);
    if (a == null || b == null) return null;
    if (a.dim != b.dim) {
      return UnitResult.mismatch(a, b);
    }
    final steps = <MathLine>[];
    double out;
    if (a.dim == 'temperature') {
      out = _temp(value, a.symbol.replaceAll('°', ''), b.symbol.replaceAll('°', ''), steps);
    } else {
      final si = value * a.factor;
      final base = _siSymbol(a.dim);
      if (a.factor != 1 && b.factor != 1) {
        final f1 = MathCalc.fmt(a.factor);
        final l1 = '${MathCalc.fmt(value)} ${a.symbol} × ${f1.contains('×') ? '($f1)' : f1} = ${MathCalc.fmt(si)} $base';
        String par(double x) {
          final t = MathCalc.fmt(x);
          return t.contains('×') ? '($t)' : t;
        }
        final l2 = '${MathCalc.fmt(si)} $base ÷ ${par(b.factor)} = ${MathCalc.fmt(si / b.factor)} ${b.symbol}';
        steps
          ..add(('To SI: $l1', 'Gawing SI: $l1'))
          ..add(('To ${b.symbol}: $l2', 'Gawing ${b.symbol}: $l2'));
      } else {
        final ratio = a.factor / b.factor;
        final l = '1 ${a.symbol} = ${MathCalc.fmt(ratio)} ${b.symbol} → ${MathCalc.fmt(value)} × ${MathCalc.fmt(ratio)}';
        steps.add((l, l));
      }
      out = si / b.factor;
    }
    return UnitResult(value, a, out, b, steps);
  }

  /// Maliit na titik ang mga salitang hindi unit ("Convert", "How many").
  static String _lowerKeywords(String t) => t.replaceAllMapped(
      RegExp(r'^(Convert|What is|How many|Ilang|Ano ang)', caseSensitive: false), (m) => m[0]!.toLowerCase());

  static double _temp(double v, String a, String b, List<MathLine> steps) {
    String f(double x) => MathCalc.fmt(x);
    double out;
    String formula;
    final k = switch (a) { 'C' => v + 273.15, 'F' => (v - 32) * 5 / 9 + 273.15, _ => v };
    switch ((a, b)) {
      case ('C', 'F'):
        out = v * 9 / 5 + 32;
        formula = '°F = °C × 9/5 + 32 = ${f(v)} × 9/5 + 32';
      case ('F', 'C'):
        out = (v - 32) * 5 / 9;
        formula = '°C = (°F - 32) × 5/9 = (${f(v)} - 32) × 5/9';
      case ('C', 'K'):
        out = v + 273.15;
        formula = 'K = °C + 273.15 = ${f(v)} + 273.15';
      case ('K', 'C'):
        out = v - 273.15;
        formula = '°C = K - 273.15 = ${f(v)} - 273.15';
      case ('F', 'K'):
        out = k;
        formula = 'K = (°F - 32) × 5/9 + 273.15';
      case ('K', 'F'):
        out = (v - 273.15) * 9 / 5 + 32;
        formula = '°F = (K - 273.15) × 9/5 + 32';
      default:
        out = v;
        formula = '${_tempSym(a)} = ${_tempSym(b)}';
    }
    steps.add((formula, formula));
    return out;
  }

  static String _tempSym(String s) => s == 'K' ? 'K' : '°$s';

  static String _siSymbol(String dim) => const {
        'length': 'm', 'mass': 'kg', 'time': 's', 'speed': 'm/s', 'area': 'm²', 'volume': 'm³',
        'pressure': 'Pa', 'energy': 'J', 'power': 'W', 'force': 'N', 'current': 'A', 'voltage': 'V',
        'resistance': 'Ω', 'frequency': 'Hz', 'capacitance': 'F', 'inductance': 'H', 'charge': 'C',
        'data': 'B', 'angle': 'rad',
      }[dim]!;

  static Unit? _lookup(String raw) {
    final u = raw.replaceAll(RegExp(r'[.?,]$'), '');
    final lower = u.toLowerCase();
    final temp = _temps[lower];
    if (temp != null) return Unit(_tempSym(temp), 'temperature', 1);
    // eksaktong simbolo muna (case-sensitive)
    final exact = _symbol(u);
    if (exact != null) return exact;
    final other = _others[lower] ?? _others[u];
    if (other != null) return Unit(other.$1, other.$2, other.$3);
    // maliit na titik lahat: hulaan ang karaniwan ("kpa" → kPa, "ma" → mA, "mhz" → MHz)
    if (u == lower) {
      for (final base in _bases.keys) {
        final lb = base.toLowerCase();
        if (lower == lb) return _symbol(base);
        if (lower.length == lb.length + 1 && lower.endsWith(lb)) {
          final p = lower[0];
          final prefix = p == 'm' && _megaFirst.contains(base) ? 'M' : (p == 'g' || p == 't' ? p.toUpperCase() : p);
          final s = _symbol('$prefix$base');
          if (s != null) return s;
        }
      }
    }
    return null;
  }

  static Unit? _symbol(String s) {
    final base = _bases[s];
    if (base != null && s != 'F' && s != 'H') return Unit(s == 'ohm' ? 'Ω' : s, base.$1, base.$2);
    if (s.length < 2) return null;
    final p = _prefixes[s[0]];
    if (p == null) return null;
    final rest = s.substring(1);
    final b = _bases[rest];
    if (b == null) return null;
    if (s[0] == 'c' && rest != 'm' && rest != 'L') return null;
    final shown = s[0] == 'u' || s[0] == 'μ' ? 'µ' : s[0];
    return Unit('$shown${rest == 'ohm' ? 'Ω' : rest}', b.$1, b.$2 * p);
  }

  static (String, String) dimName(String dim) => _dimNames[dim] ?? (dim, dim);
}

class Unit {
  const Unit(this.symbol, this.dim, this.factor);
  final String symbol;
  final String dim;
  final double factor;
}

class UnitResult {
  UnitResult(this.value, this.from, this.result, this.to, this.steps) : mismatch = false;
  UnitResult.mismatch(this.from, this.to)
      : value = 0,
        result = 0,
        steps = const [],
        mismatch = true;

  final double value;
  final Unit from;
  final double result;
  final Unit to;
  final List<MathLine> steps;
  final bool mismatch;
}