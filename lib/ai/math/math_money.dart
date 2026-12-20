import 'dart:math' as math;

import 'package:zoe_remind/ai/math/math_algebra.dart' show MathLine;

/// H6c (K2) — Porsyento at pera. PURE, code lang (walang Qwen, laging eksakto).
///
/// Porsyento (buong mensahe = kuwenta lang):
///   "20% of 500" · "ilan ang 20% ng 500?"         → 100
///   "what percent is 30 of 120" · "ilang % ang 30 sa 120" → 25%
///   "25 is 20% of what?"                            → 125
///   "% increase from 40 to 50" · "mula 40 naging 50 ilang %" → +25%
///   "1500 less 20%" · "20% off 1500" · "20% discount sa 1500" → ₱1,200
///   "1000 + 12% VAT" · "VAT ng 1000" · "1120 VAT inclusive" → VAT 12%
///   "10% tip on 850 split 4"                         → ₱935, ₱233.75 bawat isa
///   "500 + 20%" · "bawasan ng 10% ang 800"
///
/// Pera (kailangan ng tanong / "magkano" / "compute"…):
///   Utang:  "loan 100k at 12% for 24 months magkano monthly?" (diminishing)
///           "utang 50k 1.5% a month add-on 12 months magkano hulog?" (add-on + paghahambing)
///   Ipon:   "ipon 50k in 10 months magkano kada buwan?" · "save 2000 a month how long to 50k?"
///           "save 2000 a month for 5 years at 4%, magkano?" · "ipon 100k in 3 years at 5%, magkano monthly?"
///   Tubo:   "simple interest 10k 5% 3 years" · "compound interest 10k 5% 3 years monthly"
///
/// Walang personal na payo: kuwenta lang + paalala na pagtataya ito.
/// Rate na walang "a month / a year" → per year (sinasabi ni Zoe).
class MathMoney {
  MathMoney._();

  /// Basahin ang [text]. null = hindi porsyento / pera.
  static MoneyAnswer? solve(String text) {
    if (text.trim().isEmpty || text.length > 160) return null;
    final n = _Norm.of(text);
    // "i = p*r*t, p = 1000…" → formula ng Antas 3, hindi dito.
    if (RegExp(r'\b[a-z]\s*=\s*-?\d').hasMatch(n.s)) return null;
    if (!RegExp(r'\d').hasMatch(n.s)) return null;
    // "remind me to pay my loan 5000 bukas" → paalala, hindi kuwenta.
    if (_notCalc.hasMatch(n.s)) return null;
    try {
      if (_loanWords.hasMatch(n.s)) return _loan(n);
      if (_saveWords.hasMatch(n.s)) {
        final r = _savings(n);
        if (r != null) return r;
      }
      if (_interestWords.hasMatch(n.s)) {
        final r = _interest(n);
        if (r != null) return r;
      }
      return _percent(n);
    } on _NotMine {
      return null;
    }
  }

  // ───────────────────────── mga salita ─────────────────────────

  static final _loanWords = RegExp(
    r'\b(?:loan|loans|utang|umutang|uutang|hiram|hihiram|humiram|borrow|borrowed|amortization|amortisasyon'
    r'|hulog|hulugan|huhulugan|installment|instalment|mortgage|lending|add-?on)\b|\bmonthly payment\b',
  );
  static final _saveWords = RegExp(r'\b(?:save|saving|savings|ipon|mag-?ipon|makaipon|maka-ipon|ipunin|iipunin|mag-?save)\b');
  static final _interestWords = RegExp(
    r'\b(?:interest|interes|tubo|tutubo|compound|compounded|compounding|time deposit|deposit|invest|investment|ilagay ko)\b',
  );

  /// Tanong / utos na kuwentahin (para hindi kunin ang kuwento: "nakaipon na ako ng 5k in 2 months").
  static final _ask = RegExp(
    r'\?|\b(?:magkano|how much|how long|ilan|ilang|gaano|kailan|when|compute|calculate|kuwentahin|kwentahin|kuwenta|compute mo'
    r'|estimate|monthly|buwanan|hulog|amortization|payment|bayad|babayaran|need|kailangan|dapat|total|what|ano)\b',
  );

  /// Malinaw na humihingi ng kuwenta (para sa utang).
  static final _strongAsk = RegExp(
    r'\?|\b(?:magkano|how much|how long|gaano|ilan|ilang|compute|calculate|kuwentahin|kwentahin|estimate|monthly|buwanan'
    r'|amortization|kada buwan|per month)\b',
  );

  /// Paalala / gawain / araw → hindi kuwenta.
  static final _notCalc = RegExp(
    r'\b(?:remind|reminder|paalala|ipaalala|paalalahanan|alarm|tomorrow|bukas|mamaya|mamayang|tonight|later|due|deadline'
    r'|lunes|martes|miyerkules|huwebes|biyernes|sabado|monday|tuesday|wednesday|thursday|friday|saturday|sunday'
    r'|task|note|notes|isulat|tandaan|remember|on the \d+)\b',
  );

  /// Nagsisimula sa paksa ("loan 100k…", "ipon 50k in 10 months") → kuwenta rin kahit walang tanong.
  static final _lead = RegExp(
    r'^(?:(?:zoe|hi zoe|hey zoe)[\s,]+)?(?:loan|utang|save|ipon|mag-?ipon|mag-?save|simple interest|compound interest|interest|interes)\b',
  );

  static final _addOnWords = RegExp(r'\b(?:add-?on|flat|patong|lending app)\b');

  // ───────────────────────── utang ─────────────────────────

  static MoneyAnswer? _loan(_Norm n) {
    final strong = _strongAsk.hasMatch(n.s);
    if (!strong && !_lead.hasMatch(n.s)) return null;
    final amounts = n.amounts;
    if (amounts.isEmpty) return null;
    final p = amounts.map((a) => a.value).reduce(math.max);
    if (p <= 0) return null;
    final rate = n.rates.isEmpty ? null : n.rates.first;
    final span = n.spans.isEmpty ? null : n.spans.first;
    final months = span?.months;
    final addOn = _addOnWords.hasMatch(n.s);

    if (rate == null || months == null) {
      // "utang ko kay mama 5000" → kuwento, hindi tanong.
      if (!strong) return null;
      // May utang + halaga pero kulang → itanong ang kulang (isang linya).
      final missEn = [if (rate == null) 'the interest rate (e.g. 12% a year)', if (months == null) 'how many months to pay'];
      final missTl = [if (rate == null) 'ang interest (hal. 12% a year)', if (months == null) 'ilang buwan ang hulugan'];
      return MoneyAnswer.money([
        (
          'For a loan of ${_peso(p)} I still need ${missEn.join(' and ')}. Try: "loan ${_plain(p)} at 12% a year for 24 months, how much monthly?" 🧮',
          'Para sa utang na ${_peso(p)}, kailangan ko pa ${missTl.join(' at ')}. Subukan: "utang ${_plain(p)} 12% a year 24 months magkano monthly?" 🧮',
        ),
      ]);
    }
    if (months < 1 || months > 600 || months != months.roundToDouble()) {
      return MoneyAnswer.money([
        ('The loan term should be whole months (1 to 600). 🧮', 'Buong buwan dapat ang hulugan (1 hanggang 600). 🧮'),
      ]);
    }
    final nMonths = months.round();
    final monthly = rate.monthly; // fraction per buwan
    final lines = <MathLine>[];
    final rateEn = rate.showEn, rateTl = rate.showTl;

    // Diminishing balance (bangko).
    final dimPay = _amort(p, monthly, nMonths);
    final dimTotal = dimPay * nMonths;

    if (addOn) {
      final interest = p * monthly * nMonths;
      final total = p + interest;
      final pay = total / nMonths;
      final eff = _effectiveMonthly(p, pay, nMonths);
      final head = 'Loan ${_peso(p)} · $rateEn add-on · $nMonths ${_months(nMonths)}';
      final headTl = 'Utang ${_peso(p)} · $rateTl add-on · $nMonths buwan';
      lines.add((head, headTl));
      lines.addAll(_numbered([
        (
          'Interest = ${_plain(p)} × ${_pctNum(monthly * 100)}% × $nMonths months = ${_peso(interest)}',
          'Interest = ${_plain(p)} × ${_pctNum(monthly * 100)}% × $nMonths buwan = ${_peso(interest)}',
        ),
        ('Total = ${_plain(p)} + ${_plain(interest)} = ${_peso(total)}', 'Kabuuan = ${_plain(p)} + ${_plain(interest)} = ${_peso(total)}'),
        ('Monthly = ${_plain(total)} ÷ $nMonths', 'Buwanang hulog = ${_plain(total)} ÷ $nMonths'),
      ]));
      lines.add(('✅ Monthly payment ≈ ${_peso(pay)}', '✅ Buwanang hulog ≈ ${_peso(pay)}'));
      lines.add((
        'Diminishing balance at the same rate: ${_peso(dimPay)}/month (total interest ${_peso(dimTotal - p)})',
        'Kung diminishing balance sa parehong rate: ${_peso(dimPay)}/buwan (kabuuang interest ${_peso(dimTotal - p)})',
      ));
      if (eff != null && monthly > 0) {
        lines.add((
          '⚠️ Effective rate ≈ ${_pctNum(eff * 100)}% a month (≈ ${_pctNum(eff * 1200)}% a year) — add-on costs more than its rate looks.',
          '⚠️ Totoong rate ≈ ${_pctNum(eff * 100)}% kada buwan (≈ ${_pctNum(eff * 1200)}% kada taon) — mas mahal ang add-on kaysa sa itsura ng rate.',
        ));
      }
    } else {
      final head = 'Loan ${_peso(p)} · $rateEn · $nMonths ${_months(nMonths)} (diminishing balance)';
      final headTl = 'Utang ${_peso(p)} · $rateTl · $nMonths buwan (diminishing balance)';
      lines.add((head, headTl));
      if (monthly == 0) {
        lines.addAll(_numbered([('0% interest → ${_plain(p)} ÷ $nMonths', '0% interest → ${_plain(p)} ÷ $nMonths')]));
      } else {
        final r = _num(monthly, 6);
        lines.addAll(_numbered([
          if (!rate.perMonth)
            (
              'Monthly rate r = ${_pctNum(rate.percent)}% ÷ 12 = ${_pctNum(monthly * 100)}% ($r)',
              'Buwanang rate r = ${_pctNum(rate.percent)}% ÷ 12 = ${_pctNum(monthly * 100)}% ($r)',
            )
          else
            ('Monthly rate r = ${_pctNum(monthly * 100)}% ($r)', 'Buwanang rate r = ${_pctNum(monthly * 100)}% ($r)'),
          (
            'Monthly = P × r ÷ (1 − (1 + r)^−n) = ${_plain(p)} × $r ÷ (1 − ${_num(1 + monthly, 6)}^−$nMonths)',
            'Hulog = P × r ÷ (1 − (1 + r)^−n) = ${_plain(p)} × $r ÷ (1 − ${_num(1 + monthly, 6)}^−$nMonths)',
          ),
        ]));
      }
      lines.add(('✅ Monthly payment ≈ ${_peso(dimPay)}', '✅ Buwanang hulog ≈ ${_peso(dimPay)}'));
      lines.add((
        'Total paid ${_peso(dimTotal)} · Total interest ${_peso(dimTotal - p)}',
        'Kabuuang bayad ${_peso(dimTotal)} · Kabuuang interest ${_peso(dimTotal - p)}',
      ));
      // Unang 3 buwan.
      var bal = p;
      for (var m = 1; m <= math.min(3, nMonths); m++) {
        final i = bal * monthly;
        final princ = dimPay - i;
        bal = math.max(0, bal - princ);
        lines.add((
          'Month $m: interest ${_peso(i)} · principal ${_peso(princ)} · balance ${_peso(bal)}',
          'Buwan $m: interest ${_peso(i)} · principal ${_peso(princ)} · natitira ${_peso(bal)}',
        ));
      }
      if (monthly > 0) {
        lines.add((
          '💡 If it\'s an add-on (flat) loan, say "add-on" — the monthly is higher.',
          '💡 Kung add-on (flat) ang utang, sabihin ang "add-on" — mas mataas ang hulog.',
        ));
      }
    }
    if (rate.assumedYear) lines.add(_assumedYear(rate));
    lines.add(_careLoan);
    return MoneyAnswer.money(lines, number: addOn ? (p + p * monthly * nMonths) / nMonths : dimPay);
  }

  /// Buwanang hulog (diminishing balance).
  static double _amort(double p, double r, int n) => r == 0 ? p / n : p * r / (1 - math.pow(1 + r, -n));

  /// Rate kada buwan na magbibigay ng [pay] kung diminishing (bisection).
  static double? _effectiveMonthly(double p, double pay, int n) {
    if (pay * n <= p) return 0;
    var lo = 0.0, hi = 1.0;
    if (_amort(p, hi, n) < pay) return null;
    for (var i = 0; i < 200; i++) {
      final mid = (lo + hi) / 2;
      if (_amort(p, mid, n) < pay) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return (lo + hi) / 2;
  }

  // ───────────────────────── ipon ─────────────────────────

  static MoneyAnswer? _savings(_Norm n) {
    if (!_ask.hasMatch(n.s) && !_lead.hasMatch(n.s)) return null;
    final amounts = n.amounts;
    if (amounts.isEmpty || amounts.length > 2) return null;
    final deposit = amounts.where((a) => a.per != null).toList();
    final goals = amounts.where((a) => a.per == null).toList();
    if (deposit.length > 1 || goals.length > 1) return null;
    final rate = n.rates.isEmpty ? null : n.rates.first;
    final span = n.spans.isEmpty ? null : n.spans.first;
    final lines = <MathLine>[];

    // (a) Layunin + panahon (+ rate) → magkano kada buwan/linggo/araw.
    if (deposit.isEmpty && goals.length == 1 && span != null) {
      final goal = goals.single.value;
      if (goal <= 0 || span.value <= 0) return null;
      final per = span.unit == _Unit.year ? _Unit.month : span.unit;
      final periods = span.inUnit(per);
      if (periods < 1) return null;
      if (rate != null && rate.annual > 0) {
        final i = rate.annual / per.perYear;
        final k = periods.round();
        final need = goal * i / (math.pow(1 + i, k) - 1);
        lines.add((
          'Goal ${_peso(goal)} in ${span.showEn} at ${rate.showEn}',
          'Layunin ${_peso(goal)} sa ${span.showTl} sa ${rate.showTl}',
        ));
        lines.addAll(_numbered([
          (
            'Rate per ${per.en} i = ${_pctNum(rate.annual * 100)}% ÷ ${per.perYear} = ${_num(i, 6)}, $k deposits',
            'Rate kada ${per.tl} i = ${_pctNum(rate.annual * 100)}% ÷ ${per.perYear} = ${_num(i, 6)}, $k hulog',
          ),
          (
            'Deposit = Goal × i ÷ ((1 + i)^n − 1) = ${_plain(goal)} × ${_num(i, 6)} ÷ (${_num(1 + i, 6)}^$k − 1)',
            'Hulog = Layunin × i ÷ ((1 + i)^n − 1) = ${_plain(goal)} × ${_num(i, 6)} ÷ (${_num(1 + i, 6)}^$k − 1)',
          ),
        ]));
        lines.add(('✅ Save ≈ ${_peso(need)} per ${per.en}', '✅ Mag-ipon ≈ ${_peso(need)} kada ${per.tl}'));
        lines.add((
          'You put in ${_peso(need * k)} · interest ≈ ${_peso(goal - need * k)}',
          'Ilalagay mo ${_peso(need * k)} · tubo ≈ ${_peso(goal - need * k)}',
        ));
        if (rate.assumedYear) lines.add(_assumedYear(rate));
        lines.add(_careSave);
        return MoneyAnswer.money(lines, number: need);
      }
      final each = goal / periods;
      lines.add(('Goal ${_peso(goal)} in ${span.showEn}', 'Layunin ${_peso(goal)} sa ${span.showTl}'));
      lines.addAll(_numbered([
        (
          '${_plain(goal)} ÷ ${_num(periods, 2)} ${per.enPlural}',
          '${_plain(goal)} ÷ ${_num(periods, 2)} ${per.tlPlural}',
        ),
      ]));
      lines.add(('✅ Save ${_peso(each)} per ${per.en}', '✅ Mag-ipon ng ${_peso(each)} kada ${per.tl}'));
      final extra = <(String, String)>[];
      if (per == _Unit.month) {
        extra.add(('≈ ${_peso(each * 12 / 52)} a week', '≈ ${_peso(each * 12 / 52)} kada linggo'));
        extra.add(('≈ ${_peso(each * 12 / 365)} a day', '≈ ${_peso(each * 12 / 365)} kada araw'));
      } else if (per == _Unit.week) {
        extra.add(('≈ ${_peso(each / 7)} a day', '≈ ${_peso(each / 7)} kada araw'));
      }
      if (extra.isNotEmpty) {
        lines.add((extra.map((e) => e.$1).join(' · '), extra.map((e) => e.$2).join(' · ')));
      }
      lines.add(_careSave);
      return MoneyAnswer.money(lines, number: each);
    }

    // (b) Hulog + layunin → gaano katagal.
    if (deposit.length == 1 && goals.length == 1 && span == null) {
      final d = deposit.single, goal = goals.single.value;
      if (d.value <= 0 || goal <= 0) return null;
      final per = d.per!;
      final k = (goal / d.value - 1e-9).ceil();
      lines.add((
        'Save ${_peso(d.value)} per ${per.en} until ${_peso(goal)}',
        'Mag-ipon ng ${_peso(d.value)} kada ${per.tl} hanggang ${_peso(goal)}',
      ));
      lines.addAll(_numbered([
        ('${_plain(goal)} ÷ ${_plain(d.value)} = ${_num(goal / d.value, 2)} → round up', '${_plain(goal)} ÷ ${_plain(d.value)} = ${_num(goal / d.value, 2)} → i-round up'),
      ]));
      final (en, tl) = _howLong(k, per);
      lines.add(('✅ $en', '✅ $tl'));
      lines.add(('Check: $k × ${_plain(d.value)} = ${_peso(k * d.value)} ✓', 'Check: $k × ${_plain(d.value)} = ${_peso(k * d.value)} ✓'));
      lines.add(_careSave);
      return MoneyAnswer.money(lines, number: k.toDouble());
    }

    // (c) Hulog + panahon (+ rate) → magkano ang maiipon.
    if (deposit.length == 1 && goals.isEmpty && span != null) {
      final d = deposit.single;
      final per = d.per!;
      final k = span.inUnit(per).round();
      if (k < 1 || d.value <= 0) return null;
      final put = d.value * k;
      if (rate != null && rate.annual > 0) {
        final i = rate.annual / per.perYear;
        final fv = d.value * (math.pow(1 + i, k) - 1) / i;
        lines.add((
          'Save ${_peso(d.value)} per ${per.en} for ${span.showEn} at ${rate.showEn}',
          'Mag-ipon ng ${_peso(d.value)} kada ${per.tl} sa ${span.showTl} sa ${rate.showTl}',
        ));
        lines.addAll(_numbered([
          (
            'Rate per ${per.en} i = ${_pctNum(rate.annual * 100)}% ÷ ${per.perYear} = ${_num(i, 6)}, $k deposits',
            'Rate kada ${per.tl} i = ${_pctNum(rate.annual * 100)}% ÷ ${per.perYear} = ${_num(i, 6)}, $k hulog',
          ),
          (
            'Total = D × ((1 + i)^n − 1) ÷ i = ${_plain(d.value)} × (${_num(1 + i, 6)}^$k − 1) ÷ ${_num(i, 6)}',
            'Kabuuan = D × ((1 + i)^n − 1) ÷ i = ${_plain(d.value)} × (${_num(1 + i, 6)}^$k − 1) ÷ ${_num(i, 6)}',
          ),
        ]));
        lines.add(('✅ Total ≈ ${_peso(fv)}', '✅ Kabuuan ≈ ${_peso(fv)}'));
        lines.add((
          'You put in ${_peso(put)} · interest ≈ ${_peso(fv - put)}',
          'Inilagay mo ${_peso(put)} · tubo ≈ ${_peso(fv - put)}',
        ));
        if (rate.assumedYear) lines.add(_assumedYear(rate));
        lines.add(_careSave);
        return MoneyAnswer.money(lines, number: fv);
      }
      lines.add((
        'Save ${_peso(d.value)} per ${per.en} for ${span.showEn}',
        'Mag-ipon ng ${_peso(d.value)} kada ${per.tl} sa ${span.showTl}',
      ));
      lines.addAll(_numbered([('${_plain(d.value)} × $k ${per.enPlural}', '${_plain(d.value)} × $k ${per.tlPlural}')]));
      lines.add(('✅ Total ${_peso(put)}', '✅ Kabuuan ${_peso(put)}'));
      lines.add(_careSave);
      return MoneyAnswer.money(lines, number: put);
    }
    return null;
  }

  static (String, String) _howLong(int k, _Unit per) {
    if (per == _Unit.month && k >= 12) {
      final y = k ~/ 12, m = k % 12;
      final en = '$k months (${y == 1 ? '1 year' : '$y years'}${m == 0 ? '' : ' $m ${m == 1 ? 'month' : 'months'}'})';
      final tl = '$k buwan ($y taon${m == 0 ? '' : ' at $m buwan'})';
      return (en, tl);
    }
    return ('$k ${k == 1 ? per.en : per.enPlural}', '$k ${per.tlPlural}');
  }

  // ───────────────────────── tubo ─────────────────────────

  static MoneyAnswer? _interest(_Norm n) {
    if (!_ask.hasMatch(n.s) && !RegExp(r'\b(?:simple|compound|compounded)\b').hasMatch(n.s)) return null;
    final amounts = n.amounts;
    if (amounts.length != 1 || n.rates.length != 1 || n.spans.length != 1) return null;
    final p = amounts.single.value;
    final rate = n.rates.single;
    final span = n.spans.single;
    final t = span.years;
    if (p <= 0 || t <= 0) return null;
    final r = rate.annual;
    final simple = RegExp(r'\bsimple\b').hasMatch(n.s);
    final compound = RegExp(r'\b(?:compound|compounded|compounding)\b').hasMatch(n.s);
    final lines = <MathLine>[];
    final si = p * r * t;
    final (freq, fEn, fTl, freqSaid) = _frequency(n.s);

    if (simple && !compound) {
      lines.add((
        'Simple interest: ${_peso(p)} · ${rate.showEn} · ${span.showEn}',
        'Simple interest: ${_peso(p)} · ${rate.showTl} · ${span.showTl}',
      ));
      lines.addAll(_numbered([
        ('I = P × r × t = ${_plain(p)} × ${_num(r, 6)} × ${_num(t, 4)} = ${_peso(si)}', 'I = P × r × t = ${_plain(p)} × ${_num(r, 6)} × ${_num(t, 4)} = ${_peso(si)}'),
        ('Total = ${_plain(p)} + ${_plain(si)}', 'Kabuuan = ${_plain(p)} + ${_plain(si)}'),
      ]));
      lines.add(('✅ Interest ${_peso(si)} · Total ${_peso(p + si)}', '✅ Tubo ${_peso(si)} · Kabuuan ${_peso(p + si)}'));
    } else {
      final k = freq * t;
      final a = p * math.pow(1 + r / freq, k);
      lines.add((
        'Compound interest: ${_peso(p)} · ${rate.showEn} · ${span.showEn} · compounded $fEn',
        'Compound interest: ${_peso(p)} · ${rate.showTl} · ${span.showTl} · compounded $fTl',
      ));
      lines.addAll(_numbered([
        (
          'A = P(1 + r/n)^(n·t) = ${_plain(p)} × (1 + ${_num(r, 6)}/$freq)^${_num(k, 4)}',
          'A = P(1 + r/n)^(n·t) = ${_plain(p)} × (1 + ${_num(r, 6)}/$freq)^${_num(k, 4)}',
        ),
      ]));
      lines.add(('✅ Total ≈ ${_peso(a)} · Interest ≈ ${_peso(a - p)}', '✅ Kabuuan ≈ ${_peso(a)} · Tubo ≈ ${_peso(a - p)}'));
      if (t == t.roundToDouble() && t >= 2 && t <= 5) {
        final rows = [for (var y = 1; y <= t; y++) (y, p * math.pow(1 + r / freq, freq * y))];
        lines.add((
          rows.map((e) => 'Year ${e.$1}: ${_peso(e.$2)}').join(' · '),
          rows.map((e) => 'Taon ${e.$1}: ${_peso(e.$2)}').join(' · '),
        ));
      }
      if (!compound) {
        lines.add((
          'Simple interest instead: ${_peso(si)} → total ${_peso(p + si)}',
          'Kung simple interest: ${_peso(si)} → kabuuan ${_peso(p + si)}',
        ));
      } else if (!freqSaid) {
        lines.add((
          'ℹ️ Assumed compounded yearly — say "monthly" or "quarterly" if different.',
          'ℹ️ Inakalang yearly ang compounding — sabihin kung "monthly" o "quarterly".',
        ));
      }
    }
    if (rate.assumedYear) lines.add(_assumedYear(rate));
    lines.add(_careSave);
    return MoneyAnswer.money(lines, number: simple && !compound ? p + si : p * math.pow(1 + r / freq, freq * t));
  }

  static (int, String, String, bool) _frequency(String s) {
    if (RegExp(r'\b(?:compounded |compound )?(?:daily|araw-araw|kada araw)\b').hasMatch(s)) return (365, 'daily', 'daily', true);
    if (RegExp(r'\b(?:compounded |compound )?(?:monthly|buwan-buwan|kada buwan|buwanan)\b').hasMatch(s) && RegExp(r'\bcompound').hasMatch(s)) {
      return (12, 'monthly', 'monthly', true);
    }
    if (RegExp(r'\bquarterly\b').hasMatch(s)) return (4, 'quarterly', 'quarterly', true);
    if (RegExp(r'\bsemi-?annual(?:ly)?\b').hasMatch(s)) return (2, 'semi-annually', 'semi-annually', true);
    if (RegExp(r'\b(?:annually|yearly|taon-taon)\b').hasMatch(s)) return (1, 'yearly', 'yearly', true);
    return (1, 'yearly', 'yearly', false);
  }

  // ───────────────────────── porsyento ─────────────────────────

  /// Mga salitang puwede sa purong porsyento na tanong (lahat ng iba → hindi akin).
  static final _pctAllowed = RegExp(
    r'^(?:of|ng|sa|on|for|from|to|is|ang|ay|the|a|an|what|whats|how|much|many|ilan|ilang|magkano|ano|anong|compute|calculate'
    r'|kuwentahin|kwentahin|mo|po|nga|ba|naman|lang|please|pls|zoe|hi|hey|can|you|pwede|bang|paki|pakisagot|find|get|solve'
    r'|less|minus|plus|add|dagdag|dagdagan|bawas|bawasan|off|discount|diskwento|disc|sale|with|na|may|w|vat|evat|tip|service|charge'
    r'|split|hatiin|hati|between|among|into|in|people|persons|person|tao|ways|percent|percentage|porsyento|porsiyento|pursyento'
    r'|out|over|change|increase|decrease|increased|decreased|growth|by|mula|hanggang|naging|taasan|tinaas|itinaas|bumaba|binaba'
    r'|pagtaas|pagbaba|tumaas|remove|tanggalin|alisin|exclude|excluding|without|inclusive|incl|included|including|kasama|net'
    r'|total|price|presyo|final|after|then|at|and|it|si|which|number|numero|bawat|isa|each|per|pesos|peso|piso)$',
  );

  static MoneyAnswer? _percent(_Norm n) {
    var s = n.s.replaceAll(RegExp(r'[?!.,]+(?=\s|$)'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    // Hati: "split 4", "hatiin sa 4 tao".
    int? split;
    final sp = RegExp(r'\b(?:split|hatiin|hati)\s*(?:(?:between|among|into|in|sa)\s+)?(\d+)\s*(?:people|persons|tao|ways)?').firstMatch(s);
    if (sp != null) {
      split = int.tryParse(sp[1]!);
      if (split == null || split < 2 || split > 100) return null;
      s = s.replaceRange(sp.start, sp.end, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    // Lahat ng salita dapat nasa listahan; mga numero / % / + - × / lang ang iba.
    final tokens = s.split(RegExp(r'[\s/]+')).where((t) => t.isNotEmpty);
    for (final t in tokens) {
      if (RegExp(r'^(?:\d+(?:\.\d+)?%?|[+\-*x×%]|₱)$').hasMatch(t)) continue;
      final w = t.replaceAll(RegExp(r"^[\-']+|[\-':]+$"), '');
      if (w.isEmpty) continue;
      if (!_pctAllowed.hasMatch(w)) return null;
    }
    final pcts = [for (final m in RegExp(r'(\d+(?:\.\d+)?)%').allMatches(s)) double.parse(m[1]!)];
    final nums = [
      for (final m in RegExp(r'(?<![\d.])(\d+(?:\.\d+)?)(?![\d.]*%)(?![\d.])').allMatches(s)) double.parse(m[1]!),
    ];
    bool has(String re) => RegExp('\\b(?:$re)\\b').hasMatch(s);
    final pctWord = has('percent|percentage|porsyento|porsiyento|pursyento') || RegExp(r'(?<!\d)%').hasMatch(s);
    final money = n.peso;

    // Tip
    if (has('tip|service charge')) {
      if (pcts.length != 1 || nums.length != 1) return null;
      final bill = nums.single, p = pcts.single;
      final tip = bill * p / 100, total = bill + tip;
      final lines = <MathLine>[
        ('${_peso(bill)} + ${_pctNum(p)}% tip', '${_peso(bill)} + ${_pctNum(p)}% tip'),
        ..._numbered([
          ('Tip = ${_plain(bill)} × ${_pctNum(p)}% = ${_peso(tip)}', 'Tip = ${_plain(bill)} × ${_pctNum(p)}% = ${_peso(tip)}'),
          if (split != null) ('Total = ${_plain(bill)} + ${_plain(tip)} = ${_peso(total)}', 'Kabuuan = ${_plain(bill)} + ${_plain(tip)} = ${_peso(total)}'),
          if (split != null) ('${_plain(total)} ÷ $split', '${_plain(total)} ÷ $split'),
        ]),
        if (split == null)
          ('✅ Total ${_peso(total)} (tip ${_peso(tip)})', '✅ Kabuuan ${_peso(total)} (tip ${_peso(tip)})')
        else
          ('✅ ${_peso(total / split)} each ($split people) · total ${_peso(total)}', '✅ ${_peso(total / split)} bawat isa ($split tao) · kabuuan ${_peso(total)}'),
      ];
      return MoneyAnswer.percent(lines, number: split == null ? total : total / split);
    }

    // VAT (PH 12% kung walang sinabi)
    if (has('e?vat')) {
      if (pcts.length > 1 || nums.length != 1) return null;
      final amt = nums.single;
      final p = pcts.isEmpty ? 12.0 : pcts.single;
      final r = p / 100;
      final lines = <MathLine>[];
      if (has('inclusive|incl|included|including|kasama|remove|tanggalin|alisin|exclude|excluding|without|net|less|minus|bawas|bawasan')) {
        final net = amt / (1 + r), vat = amt - net;
        lines.add(('${_peso(amt)} with ${_pctNum(p)}% VAT included', '${_peso(amt)} na kasama na ang ${_pctNum(p)}% VAT'));
        lines.addAll(_numbered([
          ('Price before VAT = ${_plain(amt)} ÷ ${_num(1 + r, 4)} = ${_peso(net)}', 'Presyo bago VAT = ${_plain(amt)} ÷ ${_num(1 + r, 4)} = ${_peso(net)}'),
          ('VAT = ${_plain(amt)} − ${_plain(net)} = ${_peso(vat)}', 'VAT = ${_plain(amt)} − ${_plain(net)} = ${_peso(vat)}'),
        ]));
        lines.add(('✅ Before VAT ${_peso(net)} · VAT ${_peso(vat)}', '✅ Bago VAT ${_peso(net)} · VAT ${_peso(vat)}'));
        if (pcts.isEmpty) lines.add(_vatNote);
        return MoneyAnswer.percent(lines, number: net);
      }
      final vat = amt * r, total = amt + vat;
      // "VAT ng 1120" / "vat on 1120" → hindi sinabi kung kasama na → parehong sagot.
      if (!has('plus|add|dagdag|dagdagan|with|na may|w|total') && !RegExp(r'\+').hasMatch(s)) {
        final net = amt / (1 + r);
        lines.add(('${_pctNum(p)}% VAT on ${_peso(amt)}', '${_pctNum(p)}% VAT sa ${_peso(amt)}'));
        lines.addAll(_numbered([
          (
            'If VAT is not yet included: ${_plain(amt)} × ${_pctNum(p)}% = ${_peso(vat)} → total ${_peso(total)}',
            'Kung hindi pa kasama ang VAT: ${_plain(amt)} × ${_pctNum(p)}% = ${_peso(vat)} → kabuuan ${_peso(total)}',
          ),
          (
            'If VAT is already included: ${_plain(amt)} ÷ ${_num(1 + r, 4)} = ${_peso(net)} → VAT ${_peso(amt - net)}',
            'Kung kasama na ang VAT: ${_plain(amt)} ÷ ${_num(1 + r, 4)} = ${_peso(net)} → VAT ${_peso(amt - net)}',
          ),
        ]));
        lines.add((
          '✅ VAT ${_peso(vat)} (added) · or ${_peso(amt - net)} (already inside the price)',
          '✅ VAT ${_peso(vat)} (idadagdag) · o ${_peso(amt - net)} (kasama na sa presyo)',
        ));
        if (pcts.isEmpty) lines.add(_vatNote);
        return MoneyAnswer.percent(lines, number: vat);
      }
      lines.add(('${_peso(amt)} + ${_pctNum(p)}% VAT', '${_peso(amt)} + ${_pctNum(p)}% VAT'));
      lines.addAll(_numbered([
        ('VAT = ${_plain(amt)} × ${_pctNum(p)}% = ${_peso(vat)}', 'VAT = ${_plain(amt)} × ${_pctNum(p)}% = ${_peso(vat)}'),
        ('Total = ${_plain(amt)} + ${_plain(vat)}', 'Kabuuan = ${_plain(amt)} + ${_plain(vat)}'),
      ]));
      lines.add(('✅ VAT ${_peso(vat)} · Total ${_peso(total)}', '✅ VAT ${_peso(vat)} · Kabuuan ${_peso(total)}'));
      if (pcts.isEmpty) lines.add(_vatNote);
      return MoneyAnswer.percent(lines, number: total);
    }

    // Pagbabago: "from 40 to 50", "mula 40 naging 50", "40 to 50 % increase"
    if (pcts.isEmpty && nums.length == 2 && (has('change|increase|decrease|increased|decreased|growth|tinaas|itinaas|bumaba|binaba|pagtaas|pagbaba|tumaas') || (pctWord && has('from|mula')))) {
      final a = nums[0], b = nums[1];
      if (a == 0) return null;
      final ch = (b - a) / a * 100;
      final up = ch >= 0;
      final lines = <MathLine>[
        ('${_n(a)} → ${_n(b)}', '${_n(a)} → ${_n(b)}'),
        ..._numbered([
          ('Change = ${_n(b)} − ${_n(a)} = ${_n(b - a)}', 'Pagbabago = ${_n(b)} − ${_n(a)} = ${_n(b - a)}'),
          ('${_n(b - a)} ÷ ${_n(a)} × 100', '${_n(b - a)} ÷ ${_n(a)} × 100'),
        ]),
        (
          '✅ ${up ? 'Increase' : 'Decrease'} of ${_pctShow(ch.abs())}',
          '✅ ${up ? 'Tumaas' : 'Bumaba'} ng ${_pctShow(ch.abs())}',
        ),
      ];
      return MoneyAnswer.percent(lines, number: ch);
    }

    // "Ilang % ang 30 sa 120", "30 is what percent of 120", "30 out of 120 in percent"
    if (pcts.isEmpty && nums.length == 2 && pctWord) {
      final a = nums[0], b = nums[1];
      if (b == 0) return null;
      final p = a / b * 100;
      final lines = <MathLine>[
        ('${_n(a)} out of ${_n(b)} in percent', '${_n(a)} sa ${_n(b)} sa porsyento'),
        ..._numbered([('${_n(a)} ÷ ${_n(b)} × 100', '${_n(a)} ÷ ${_n(b)} × 100')]),
        ('✅ ${_pctShow(p)}', '✅ ${_pctShow(p)}'),
      ];
      return MoneyAnswer.percent(lines, number: p);
    }

    if (pcts.length != 1 || nums.length != 1) return null;
    final p = pcts.single, x = nums.single;
    final show = money ? _peso : _n;

    // "25 is 20% of what", "20% of what is 25", "20% ng anong numero ay 25"
    if (has('of what|ng ano|ng anong|of which|ng aling')) {
      if (p == 0) return null;
      final whole = x / (p / 100);
      final lines = <MathLine>[
        ('${_n(x)} is ${_pctNum(p)}% of ?', '${_n(x)} ay ${_pctNum(p)}% ng ?'),
        ..._numbered([('${_n(x)} ÷ ${_pctNum(p)}% = ${_n(x)} ÷ ${_num(p / 100, 6)}', '${_n(x)} ÷ ${_pctNum(p)}% = ${_n(x)} ÷ ${_num(p / 100, 6)}')]),
        ('✅ ${show(whole)}', '✅ ${show(whole)}'),
        ('Check: ${_pctNum(p)}% of ${_n(whole)} = ${_n(whole * p / 100)} ✓', 'Check: ${_pctNum(p)}% ng ${_n(whole)} = ${_n(whole * p / 100)} ✓'),
      ];
      return MoneyAnswer.percent(lines, number: whole);
    }

    // Diskwento / bawas
    final discount = has('off|discount|diskwento|disc|sale');
    final minus = has('less|minus|bawas|bawasan|decrease|decreased') || RegExp(r'\d\s*-\s*\d+(?:\.\d+)?%').hasMatch(s);
    if (discount || minus) {
      final cut = x * p / 100, left = x - cut;
      final shown = discount ? _peso : show;
      final label = discount ? ('− ${_pctNum(p)}% off', '− ${_pctNum(p)}% discount') : ('− ${_pctNum(p)}%', '− ${_pctNum(p)}%');
      final lines = <MathLine>[
        ('${shown(x)} ${label.$1}', '${shown(x)} ${label.$2}'),
        ..._numbered([
          ('${discount ? 'Discount' : 'Cut'} = ${_plain(x)} × ${_pctNum(p)}% = ${shown(cut)}', '${discount ? 'Discount' : 'Bawas'} = ${_plain(x)} × ${_pctNum(p)}% = ${shown(cut)}'),
          ('${_plain(x)} − ${_plain(cut)}', '${_plain(x)} − ${_plain(cut)}'),
        ]),
        (
          '✅ ${shown(left)}${discount ? ' (you save ${shown(cut)})' : ''}',
          '✅ ${shown(left)}${discount ? ' (tipid ${shown(cut)})' : ''}',
        ),
      ];
      return MoneyAnswer.percent(lines, number: left);
    }

    // Dagdag: "500 + 20%", "add 20% to 500", "increase 500 by 20%"
    if (has('plus|add|dagdag|dagdagan|increase|increased|taasan') || RegExp(r'\d\s*\+\s*\d+(?:\.\d+)?%').hasMatch(s)) {
      final up = x * p / 100, total = x + up;
      final lines = <MathLine>[
        ('${show(x)} + ${_pctNum(p)}%', '${show(x)} + ${_pctNum(p)}%'),
        ..._numbered([
          ('${_pctNum(p)}% of ${_plain(x)} = ${show(up)}', '${_pctNum(p)}% ng ${_plain(x)} = ${show(up)}'),
          ('${_plain(x)} + ${_plain(up)}', '${_plain(x)} + ${_plain(up)}'),
        ]),
        ('✅ ${show(total)}', '✅ ${show(total)}'),
      ];
      return MoneyAnswer.percent(lines, number: total);
    }

    // "20% of 500", "20% ng 500", "20% x 500"
    if (has('of|ng|sa') || RegExp(r'%\s*[*x×]\s*\d').hasMatch(s)) {
      final v = x * p / 100;
      final lines = <MathLine>[
        ('${_pctNum(p)}% of ${show(x)}', '${_pctNum(p)}% ng ${show(x)}'),
        ..._numbered([('${_pctNum(p)} ÷ 100 × ${_plain(x)}', '${_pctNum(p)} ÷ 100 × ${_plain(x)}')]),
        ('✅ ${show(v)}', '✅ ${show(v)}'),
      ];
      return MoneyAnswer.percent(lines, number: v);
    }
    return null;
  }

  // ───────────────────────── mga linya ─────────────────────────

  static MathLine _assumedYear(_Rate r) => (
        'ℹ️ I assumed ${_pctNum(r.percent)}% per year — say "a month" if it\'s a monthly rate.',
        'ℹ️ Inakala kong ${_pctNum(r.percent)}% kada taon — sabihin ang "a month" kung buwanan ang rate.',
      );

  static const MathLine _careLoan = (
    '📌 Estimate only, not personal advice — fees, insurance and charges vary. Ask the lender for the exact amount.',
    '📌 Pagtataya lang ito, hindi personal na payo — iba-iba ang fees, insurance at singil. Tanungin ang lender para sa eksaktong halaga.',
  );

  static const MathLine _careSave = (
    '📌 Estimate only, not personal advice — before tax and fees; actual rates change.',
    '📌 Pagtataya lang ito, hindi personal na payo — bago ang tax at fees; nagbabago ang aktuwal na rate.',
  );

  static const MathLine _vatNote = (
    'ℹ️ Used the PH VAT of 12% (as of 2026). Say another % if different.',
    'ℹ️ Ginamit ang 12% VAT ng PH (noong 2026). Sabihin kung ibang % ang kailangan.',
  );

  static List<MathLine> _numbered(List<MathLine> steps) => [
        for (var i = 0; i < steps.length; i++) ('${i + 1}. ${steps[i].$1}', '${i + 1}. ${steps[i].$2}'),
      ];

  static String _months(int n) => n == 1 ? 'month' : 'months';

  // ───────────────────────── format ─────────────────────────

  /// 1200 → "₱1,200", 4707.3472 → "₱4,707.35".
  static String _peso(double v) {
    final neg = v < 0;
    final cents = (v.abs() * 100).round();
    final whole = cents ~/ 100, c = cents % 100;
    final out = '₱${_group(whole)}${c == 0 ? '' : '.${c.toString().padLeft(2, '0')}'}';
    return neg ? '−$out' : out;
  }

  /// Walang ₱: 100000 → "100,000", 1500.5 → "1,500.5".
  static String _plain(double v) {
    final r = (v * 100).roundToDouble() / 100;
    final neg = r < 0;
    final a = r.abs();
    final whole = a.floor();
    final dec = ((a - whole) * 100).round();
    var out = _group(whole);
    if (dec != 0) out += '.${dec.toString().padLeft(2, '0')}'.replaceFirst(RegExp(r'0$'), '');
    return neg ? '-$out' : out;
  }

  static String _n(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return _plain(v);
    final r = (v * 10000).roundToDouble() / 10000;
    if ((r - v).abs() > 1e-12) return '≈ ${_num(v, 4)}';
    return _num(v, 4);
  }

  static String _group(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  /// Hanggang [dec] na decimal, walang sobrang 0.
  static String _num(double v, int dec) {
    final s = v.toStringAsFixed(dec);
    return s.contains('.') ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '') : s;
  }

  static String _pctNum(double p) => _num(p, 2);

  /// 25 → "25%", 33.3333 → "≈ 33.33%".
  static String _pctShow(double p) {
    final r = (p * 100).roundToDouble() / 100;
    return (r - p).abs() > 1e-9 ? '≈ ${_num(p, 2)}%' : '${_num(p, 2)}%';
  }
}

/// Sagot ng [MathMoney.solve].
class MoneyAnswer {
  MoneyAnswer.percent(this.lines, {this.number}) : isPercent = true;
  MoneyAnswer.money(this.lines, {this.number}) : isPercent = false;

  /// true = porsyento (diskwento, VAT, tip…), false = pera (utang, ipon, tubo).
  final bool isPercent;
  final List<MathLine> lines;

  /// Pangunahing sagot (hal. buwanang hulog), para sa test.
  final double? number;
}

class _NotMine implements Exception {}

enum _Unit {
  day('day', 'days', 'araw', 'araw', 365),
  week('week', 'weeks', 'linggo', 'linggo', 52),
  month('month', 'months', 'buwan', 'buwan', 12),
  year('year', 'years', 'taon', 'taon', 1);

  const _Unit(this.en, this.enPlural, this.tl, this.tlPlural, this.perYear);
  final String en, enPlural, tl, tlPlural;
  final int perYear;

  static _Unit? of(String w) {
    if (RegExp(r'^(?:days?|araw)$').hasMatch(w)) return day;
    if (RegExp(r'^(?:weeks?|wks?|linggo)$').hasMatch(w)) return week;
    if (RegExp(r'^(?:months?|mos?|buwan)$').hasMatch(w)) return month;
    if (RegExp(r'^(?:years?|yrs?|taon)$').hasMatch(w)) return year;
    return null;
  }
}

/// Panahon: "24 months", "3 taon", "10 weeks".
class _Span {
  _Span(this.value, this.unit);
  final double value;
  final _Unit unit;

  double get years => value / unit.perYear;
  double? get months => unit == _Unit.month ? value : unit == _Unit.year ? value * 12 : null;
  double inUnit(_Unit u) => value * u.perYear / unit.perYear;

  String get showEn => '${MathMoney._num(value, 2)} ${value == 1 ? unit.en : unit.enPlural}';
  String get showTl => '${MathMoney._num(value, 2)} ${unit.tlPlural}';
}

/// Halaga: "50k", "₱2,000 a month".
class _Amount {
  _Amount(this.value, this.per);
  final double value;

  /// Kung may "a month / kada linggo…" pagkatapos → hulog kada [per].
  final _Unit? per;
}

/// Rate: "12%", "1.5% a month".
class _Rate {
  _Rate(this.percent, {required this.perMonth, required this.assumedYear});
  final double percent;
  final bool perMonth;

  /// Walang sinabing "a month / a year" → per year (sinasabi ni Zoe).
  final bool assumedYear;

  double get annual => perMonth ? percent * 12 / 100 : percent / 100;
  double get monthly => perMonth ? percent / 100 : percent / 1200;

  String get showEn => '${MathMoney._num(percent, 4)}% a ${perMonth ? 'month' : 'year'}';
  String get showTl => '${MathMoney._num(percent, 4)}% kada ${perMonth ? 'buwan' : 'taon'}';
}

/// Inayos na mensahe: lowercase, "50k" → 50000, "₱1,500" → 1500, "12 percent" → 12%.
class _Norm {
  _Norm._(this.s, this.peso, this.amounts, this.rates, this.spans);

  final String s;
  final bool peso;
  final List<_Amount> amounts;
  final List<_Rate> rates;
  final List<_Span> spans;

  static const _perRe = r'(?:a|an|per|kada|bawat|every|each|/)?\s*(day|araw|week|linggo|month|buwan|mo|year|taon|yr)\b'
      r'|(daily|araw-araw|weekly|lingguhan|linggo-linggo|monthly|buwanan|buwan-buwan|yearly|annually|taon-taon|p\.?a\.?|per annum)';

  static _Norm of(String text) {
    var s = text.toLowerCase().trim();
    final peso = RegExp(r'₱|\bphp\b|\bpesos?\b|\bpiso\b|\bp(?=\d)').hasMatch(s);
    s = s
        .replaceAll('₱', ' ')
        .replaceAll(RegExp(r'\bphp\b'), ' ')
        .replaceAll(RegExp(r'\bp(?=\d)'), ' ')
        .replaceAll('−', '-')
        .replaceAll('–', '-');
    for (var i = 0; i < 4; i++) {
      s = s.replaceAllMapped(RegExp(r'(\d),(\d{3})(?!\d)'), (m) => '${m[1]}${m[2]}');
    }
    String plain(double v) => MathMoney._num(v, 4);
    s = s
        .replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)k\b'), (m) => plain(double.parse(m[1]!) * 1e3))
        .replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)m\b'), (m) => plain(double.parse(m[1]!) * 1e6))
        .replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*(?:thousand|libo)\b'), (m) => plain(double.parse(m[1]!) * 1e3))
        .replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*(?:million|milyon)\b'), (m) => plain(double.parse(m[1]!) * 1e6))
        .replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*(?:percent|per cent|porsyento|porsiyento|pursyento|porsento)\b'), (m) => '${m[1]}%')
        .replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s+%'), (m) => '${m[1]}%')
        .replaceAllMapped(RegExp(r'(\d)-(year|month|week|day|taon|buwan)'), (m) => '${m[1]} ${m[2]}')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Rates
    final rates = <_Rate>[];
    for (final m in RegExp('(\\d+(?:\\.\\d+)?)%\\s*(?:interest\\s*|interes\\s*|add-?on\\s*|flat\\s*)?(?:$_perRe)?').allMatches(s)) {
      final w = (m[2] ?? m[3] ?? '').toLowerCase();
      final perMonth = RegExp(r'^(?:month|buwan|mo|monthly|buwanan|buwan-buwan)$').hasMatch(w);
      final perYear = RegExp(r'^(?:year|taon|yr|yearly|annually|taon-taon|p\.?a\.?|per annum)$').hasMatch(w);
      rates.add(_Rate(double.parse(m[1]!), perMonth: perMonth, assumedYear: !perMonth && !perYear));
    }
    final spec = RegExp(r'\b(?:monthly rate|buwanang interes|per month interest|interest per month)\b').hasMatch(s);
    if (spec && rates.length == 1 && rates.first.assumedYear) {
      rates[0] = _Rate(rates.first.percent, perMonth: true, assumedYear: false);
    }

    // Panahon: "24 months" (hindi kasama ang "a month" na walang numero).
    final spans = <_Span>[];
    final spanRe = RegExp(r'(?<![\d.%])(\d+(?:\.\d+)?)\s*(days?|araw|weeks?|wks?|linggo|months?|mos?|buwan|years?|yrs?|taon)\b');
    for (final m in spanRe.allMatches(s)) {
      spans.add(_Span(double.parse(m[1]!), _Unit.of(m[2]!)!));
    }

    // Halaga: lahat ng numero na hindi % at hindi panahon.
    final amounts = <_Amount>[];
    final amtRe = RegExp('(?<![\\d.])(\\d+(?:\\.\\d+)?)(?![\\d.])(?!%)(?!\\s*(?:days?|araw|weeks?|wks?|linggo|months?|mos?|buwan|years?|yrs?|taon)\\b)'
        '(?:\\s*(?:pesos?|piso))?(?:\\s*(?:$_perRe))?');
    for (final m in amtRe.allMatches(s)) {
      final w = (m[2] ?? m[3] ?? '').toLowerCase();
      _Unit? per;
      if (w.isNotEmpty) {
        per = switch (w) {
          'day' || 'araw' || 'daily' || 'araw-araw' => _Unit.day,
          'week' || 'linggo' || 'weekly' || 'lingguhan' || 'linggo-linggo' => _Unit.week,
          'month' || 'buwan' || 'mo' || 'monthly' || 'buwanan' || 'buwan-buwan' => _Unit.month,
          _ => _Unit.year,
        };
      }
      amounts.add(_Amount(double.parse(m[1]!), per));
    }
    return _Norm._(s, peso, amounts, rates, spans);
  }
}