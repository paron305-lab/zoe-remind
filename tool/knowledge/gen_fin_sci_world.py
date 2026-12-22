#!/usr/bin/env python3
"""H6d-9…10 + H6e — gumagawa ng Finance, Science at World history packs.

    python tool/knowledge/gen_fin_sci_world.py

Mula sa finance_data.py, science_data.py, world_history_data.py. Lalabas:
  finance/fl1…fl9 · science/sc1…sc6 · world_history/wh1…wh11 (hindi ginagalaw ang mga k1_*.json)
Ang tanong na nasa ibang entry na ay inaalis; kapag kulang na sa 3, laktaw ang entry (nakalista sa dulo).
Sagot na lampas 300 letra: ang huling pangungusap ay napupunta sa "more" (Dagdag pa →).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_knowledge as C  # noqa: E402
import finance_data as F  # noqa: E402
import science_data as S  # noqa: E402
import world_history_data as W  # noqa: E402

PACKS = {
    'finance': {'fl1': 'fl1_budgeting', 'fl2': 'fl2_banking', 'fl3': 'fl3_credit', 'fl4': 'fl4_investing', 'fl5': 'fl5_protection',
                'fl6': 'fl6_scams', 'fl7': 'fl7_economics', 'fl8': 'fl8_pay_tax', 'fl9': 'fl9_world_finance'},
    'science': {'sc1': 'sc1_biology', 'sc2': 'sc2_chemistry', 'sc3': 'sc3_physics', 'sc4': 'sc4_earth', 'sc5': 'sc5_astronomy',
                'sc6': 'sc6_scientists'},
    'world_history': {'wh1': 'wh1_prehistory', 'wh2': 'wh2_ancient', 'wh3': 'wh3_medieval', 'wh4': 'wh4_asia', 'wh5': 'wh5_exploration',
                      'wh6': 'wh6_revolutions', 'wh7': 'wh7_imperialism_ww1', 'wh8': 'wh8_interwar_ww2', 'wh9': 'wh9_cold_war',
                      'wh10': 'wh10_1970_1999', 'wh11': 'wh11_since_2000'},
}
AS_OF = '2026-12'
# Simbolong galing sa Latin (o German) na pangalan.
LATIN = {'Na': 'natrium', 'K': 'kalium', 'Fe': 'ferrum', 'Cu': 'cuprum', 'Ag': 'argentum', 'Sn': 'stannum', 'Sb': 'stibium', 'W': 'wolfram', 'Au': 'aurum',
         'Hg': 'hydrargyrum', 'Pb': 'plumbum'}
MONTHS = dict(zip('January February March April May June July August September October November December'.split(),
                  'Enero Pebrero Marso Abril Mayo Hunyo Hulyo Agosto Setyembre Oktubre Nobyembre Disyembre'.split()))
OUT: dict[str, list] = {p: [] for ps in PACKS.values() for p in ps}
TAKEN: dict[str, str] = {}
IDS: set[str] = set()
SKIPPED: list[str] = []

_dart = (C.ROOT / 'lib/ai/knowledge/knowledge_detector.dart').read_text(encoding='utf-8')
STOP = set(re.findall(r"'([^'\s]+)'", _dart.split('static const _stop = {', 1)[1].split('};', 1)[0]))


def load_taken() -> None:
    mine = {v + '.json' for ps in PACKS.values() for v in ps.values()}
    for f in sorted(C.SRC.glob('*/*.json')):
        if f.name in mine or f.parent.name == 'raw':
            continue
        for e in json.loads(f.read_text(encoding='utf-8'))['entries']:
            IDS.add(e['id'])
            for q in e['q'].get('en', []) + e['q'].get('tl', []):
                TAKEN[C.norm_q(q)] = e['id']


def cap(s: str) -> str:
    return s[:1].upper() + s[1:]


def bare(s: str) -> str:
    return re.sub(r'^(?:an?|the) ', '', s)


def dedup(xs):
    seen, out = set(), []
    for x in xs:
        x = re.sub(r'\s+', ' ', x).strip()
        k = C.norm_q(x)
        if k and k not in seen:
            seen.add(k)
            out.append(x)
    return out


_SENT = re.compile(r'(?<=[.!?")])\s+(?=[A-ZÀ-Ý0-9"$₱Éé])')


def split_long(en: str, tl: str):
    """≤300 letra ang sagot; ang sobra (huling pangungusap ng dalawang wika) → more."""
    a, b, ma, mb = _SENT.split(en), _SENT.split(tl), [], []
    while len(' '.join(a)) > C.A_MAX or len(' '.join(b)) > C.A_MAX:
        if len(a) < 2 or len(b) < 2:
            raise SystemExit(f'masyadong mahaba, hindi mahati: {en[:80]}')
        ma.insert(0, a.pop())
        mb.insert(0, b.pop())
    return ' '.join(a), ' '.join(b), (' '.join(ma), ' '.join(mb)) if ma else None


def add(pack, topic, typ, q_en, q_tl, a_en, a_tl, kw, src, as_of=None, years=None, status=None):
    eid = f'{pack}.{topic}.{typ}'
    if eid in IDS:
        raise SystemExit(f'dobleng id: {eid}')

    def free(qs):
        return [q for q in dedup(qs) if C.norm_q(q) not in TAKEN and any(w not in STOP for w in C.norm_q(q).split())]
    q_en = free(q_en)[:4]
    seen = {C.norm_q(q) for q in q_en}
    q_tl = [q for q in free(q_tl) if C.norm_q(q) not in seen][:4]
    if not q_en or not q_tl or len(q_en) + len(q_tl) < C.Q_MIN:
        SKIPPED.append(eid)
        return
    IDS.add(eid)
    for q in q_en + q_tl:
        TAKEN[C.norm_q(q)] = eid
    a_en, a_tl, more = split_long(a_en.strip(), a_tl.strip())
    e = {'id': eid, 'topic': topic, 'type': typ, 'q': {'en': q_en, 'tl': q_tl}, 'a': {'en': a_en, 'tl': a_tl}}
    if more:
        e['more'] = {'en': more[0], 'tl': more[1]}
    e['keywords'] = dedup(kw)
    if years:
        e['years'] = years
        if max(years) >= 2020:
            as_of = as_of or AS_OF
    e['src'] = src
    if as_of:
        e['as_of'] = as_of
    if status:
        e['status'] = status
    OUT[pack].append(e)


# ── Mga linyang "pack|slug|type|…" (finance at science) ──
# Natural na tanong kung hindi bagay ang karaniwang anyo.
NATURAL = {
    'minimum_payment': ('Why is it bad to pay only the minimum on a credit card?', 'Bakit masama ang minimum payment lang sa credit card?'),
    'sky_blue': ('Why is the sky blue?', 'Bakit asul ang langit?'),
    'buoyancy': ('Why do ships float?', 'Bakit lumulutang ang barko?'),
    'lightning_thunder': ('Why does lightning cause thunder?', 'Bakit kumukulog pagkatapos ng kidlat?'),
    'tides': ('Why are there tides?', 'Bakit may high tide at low tide?'),
    'dinosaur_extinction': ('Why did the dinosaurs die out?', 'Bakit naubos ang mga dinosaur?'),
    'sec_check': ('How do I check if an investment company is legit?', 'Paano malalaman kung legit ang investment company?'),
    'scammed_what_to_do': ('How do I report a bank or e-wallet scam?', 'Paano mag-report ng scam sa bangko o e-wallet?'),
    'payslip': ('How do you read a payslip?', 'Paano basahin ang payslip?'),
    'remittance_cost': ('How much does it really cost to send money abroad?', 'Paano malalaman ang tunay na gastos ng remittance?'),
    'rainbow': ('How does a rainbow form?', 'Paano nabubuo ang bahaghari?'),
    'earthquake_drill': ('How do you do duck, cover and hold?', 'Paano gawin ang duck, cover and hold?'),
    'punnett_square': ('How do you make a Punnett square?', 'Paano gumawa ng Punnett square?'),
    'star_life_cycle': ('How do stars form and die?', 'Paano nabubuo at namamatay ang bituin?'),
}


def forms(typ, en, tl, slug):
    be = 'is'
    if en.startswith('~'):
        en, be = en[1:], 'are'
    b = bare(en)
    if typ in ('why', 'how'):
        if slug in NATURAL:
            qe, qt = NATURAL[slug]
            return [qe, f'{cap(typ)} {b}?', f'Explain {b}'], [qt, f'{"Bakit" if typ == "why" else "Ano ang"} {tl}?']
        return [f'How does {en} work?', f'What is {en}?', f'Explain {b}'], [f'Paano gumagana ang {tl}?', f'Ano ang {tl}?']
    if typ == 'compare':
        pair = b.split(' and ')
        qe = [f'What is the difference between {en}?'] + ([f'{pair[0]} vs {pair[1]}'] if len(pair) == 2 and ',' not in b else [f'Compare {b}'])
        return qe, [f'Ano ang pagkakaiba ng {tl}?', f'Ano ang {tl}?']
    if typ == 'effects':
        return [f'What is the effect of {en}?', f'What is the impact of {b}?'], [f'Ano ang epekto ng {tl}?', f'Paano nakaaapekto ang {tl}?']
    if typ == 'who':
        return [f'Who was {en}?', f'What is {en} known for?', f'What did {en} do?'], [f'Sino si {tl}?', f'Bakit kilala si {tl}?']
    if typ == 'define':
        return [f'What {be} {en}?', f'What does {b} mean?'], [f'Ano ang {tl}?', f'Ano ang ibig sabihin ng {tl}?']
    return [f'What {be} {en}?', f'Explain {b}'], [f'Ano ang {tl}?', f'Ipaliwanag ang {tl}']


def entries(text: str) -> None:
    lines = [ln for ln in text.strip().splitlines() if ln.strip()]
    i = 0
    while i < len(lines):
        parts = lines[i].split('|')
        if len(parts) not in (9, 10):
            raise SystemExit(f'{len(parts)} bahagi: {lines[i][:90]}')
        pack, slug, typ, en, tl, a_en, a_tl, kw, src = parts[:9]
        as_of = parts[9] if len(parts) == 10 else None
        i += 1
        xe, xt = [], []
        while i < len(lines) and lines[i].startswith('q '):
            l, r = lines[i][2:].split('||')
            xe += [x.strip() for x in l.split(' ; ')]
            xt += [x.strip() for x in r.split(' ; ')]
            i += 1
        qe, qt = forms(typ, en, tl, slug)
        name = bare(en.lstrip('~'))
        add(pack, slug, typ, qe[:1] + xe + qe[1:], qt[:1] + xt + qt[1:], a_en, a_tl, [name, tl] + kw.split(';'), src.split(','), as_of)


def rows(text):
    return [ln.split('|') for ln in text.strip().splitlines()]


# ── Finance: pera, bangko sentral, index ──
def world_finance() -> None:
    for code, en, tl, c_en, c_tl, sym in rows(F.CURRENCIES):
        c = bare(c_en)
        the = '' if code == 'UAE' else 'the '
        add('fl9', f'cur_{code.lower()}', 'define', [f'What currency is {code}?', f'What does {code} stand for?', f'What is the currency code of {c_en}?'],
            [f'Anong pera ang {code}?', f'Ano ang currency code ng {c_tl}?', f'Ano ang ibig sabihin ng {code}?'],
            f'{code} is the code of {the}{en}, the money of {c_en}. Its usual sign is {sym}. The three-letter codes follow the ISO 4217 standard.',
            f'{code} ang code ng {tl}, ang pera ng {c_tl}. Karaniwang simbolo nito ang {sym}. Sumusunod sa ISO 4217 ang tatlong-letrang code.',
            [code, en, tl, 'currency code', 'ISO 4217', c], ['wikipedia'])
    for slug, bank, c_en, c_tl, city in rows(F.CENTRAL_BANKS):
        add('fl9', f'cb_{slug}', 'what', [f'What is the central bank of {c_en}?', f'What is the {bank}?'] + ([f'Where is the {bank}?'] if slug != 'boc' else []),
            [f'Ano ang bangko sentral ng {c_tl}?', f'Ano ang {bank}?'],
            f'The central bank of {c_en} is the {bank}, based in {city}. It sets key interest rates or exchange-rate policy and issues or manages the currency.',
            f'Ang bangko sentral ng {c_tl} ay ang {bank}, na nasa {city.replace(" and ", " at ")}. Ito ang nagtatakda ng pangunahing interes o patakaran sa palitan at namamahala sa pera.',
            [bank, 'central bank', 'bangko sentral', c_tl], ['wikipedia'])
    for slug, name, en, tl, kw in rows(F.INDEXES):
        add('fl4', slug, 'what', [f'What is the {name}?', f'What does the {name} track?'], [f'Ano ang {name}?', f'Ano ang sinusundan ng {name}?'],
            f'The {name} is a stock market index that follows {en}. When it rises, the prices of those shares went up overall.',
            f'Ang {name} ay stock market index na sumusunod sa {tl}. Kapag tumaas ito, tumaas sa kabuuan ang presyo ng mga share na iyon.',
            [name, 'stock index', 'index'] + kw.split(';'), ['openstax_finance', 'wikipedia'])


# ── Science: 118 elemento, 8 planeta ──
CAT_TL = {'nonmetal': 'nonmetal', 'unknown': 'hindi pa tiyak ang uri'}
STATE = {'s': ('solid', 'solid'), 'l': ('liquid', 'likido'), 'g': ('a gas', 'gas')}


def credit_tl(by: str) -> str:
    return (by.replace(' and team', ' at ang pangkat').replace(' and ', ' at ').replace('teams at ', 'mga pangkat sa ').replace('scientists at Dubna, Russia', 'mga siyentipiko sa Dubna, Russia').replace(
            'Dubna and Livermore scientists', 'mga siyentipiko ng Dubna at Livermore').replace(' scientists', '').replace(' (isolated)', '').replace(' (described)', '').replace('the RIKEN team in Japan', 'pangkat ng RIKEN sa Hapon'))


def elements() -> None:
    for z, sym, en, tl, mass, cat, st, year, by, use_en, use_tl in rows(S.ELEMENTS):
        low, tlow = en.lower(), tl.lower()
        slug = f'el_{low}'
        heavy = int(z) >= 99
        an = 'an' if cat[0] in 'aeiou' else 'a'
        plain = [] if low in ('mercury', 'lead') else [f'What is {low}?']
        if cat == 'unknown':
            kind_en, kind_tl = 'a very heavy, lab-made element whose properties are not yet well known', 'napakabigat na elementong gawa sa laboratoryo at hindi pa gaanong kilala ang katangian'
        else:
            kind_en = f'{an} {cat}' + (f' that is {STATE[st][0]} at room temperature' if st != 'u' else ' made only in labs')
            kind_tl = f'{cat}' + (f' na {STATE[st][1]} sa karaniwang temperatura' if st != 'u' else ' na sa laboratoryo lang nagagawa')
        if heavy:
            who_tl = credit_tl(by)
            add('sc2', slug, 'define', [f'What is the element {low}?', f'What is the symbol of {low}?', f'What is the atomic number of {low}?', f'Who discovered {low}?'],
                [f'Ano ang elementong {tlow}?', f'Ano ang simbolo ng {tlow}?', f'Sino ang nakatuklas ng {tlow}?'],
                f'{en} ({sym}) is element number {z}, {kind_en}. Its discovery is credited to {by}, in {year}. It is used for {use_en}.',
                f'Ang {tlow} ({sym}) ang elementong bilang {z}, {kind_tl}. Kinikilalang nakatuklas: {who_tl}, noong {year}. Gamit: {use_tl}.',
                [low, sym, 'chemical element', 'elemento', 'lab-made element'], ['openstax_chemistry', 'wikipedia'], None, [int(year)])
            continue
        add('sc2', slug, 'what', [f'What is the element {low}?', f'What is {low if low != "lead" else "the element lead"} used for?'] + plain,
            [f'Ano ang elementong {tlow}?', f'Para saan ginagamit ang elementong {tlow}?'] + ([] if low in ('mercury', 'tin') else [f'Ano ang {tlow}?']),
            f'{en} ({sym}) is {kind_en}. Uses and notes: {use_en}.', f'Ang {tlow} ({sym}) ay {kind_tl}. Gamit at tala: {use_tl}.',
            [low, tlow, 'element', 'elemento', cat], ['openstax_chemistry', 'wikipedia'])
        origin_en = f' The symbol comes from {LATIN[sym]}, its old name.' if sym in LATIN else ''
        origin_tl = f' Galing ang simbolo sa lumang pangalang {LATIN[sym]}.' if sym in LATIN else ''
        by_sym = [f'What element is {sym}?'] if len(sym) > 1 and sym != 'Ra' and sym.lower() not in STOP else []
        add('sc2', slug + '_symbol', 'define', [f'What is the symbol of {low}?', f'What is the atomic number of {low}?', f'What is the atomic mass of {low}?'] + by_sym,
            [f'Ano ang simbolo ng {tlow}?', f'Ano ang atomic number ng {tlow}?'],
            f'The symbol of {low} is {sym}. Its atomic number is {z}, so each atom has {z} proton{"s" if z != "1" else ""}. Its atomic mass is about {mass}.' + origin_en,
            f'Ang simbolo ng {tlow} ay {sym}. Ang atomic number nito ay {z}, kaya may {z} proton ang bawat atom. Mga {mass} ang atomic mass.' + origin_tl,
            [low, tlow, sym, 'chemical symbol', 'simbolo', 'atomic number'], ['openstax_chemistry', 'wikipedia'])
        if year != '-':
            by_tl = credit_tl(by)
            verb_en = 'isolated' if '(isolated)' in by else 'described' if '(described)' in by else 'credited to'
            name_en = re.sub(r' \((?:isolated|described)\)', '', by)
            fact_en = f'{en} was {verb_en} by {name_en} in {year}.'
            if verb_en == 'credited to':
                fact_en = f'The discovery of {low} is credited to {name_en}, in {year}.'
            add('sc2', slug + '_discovery', 'when', [f'When was {low} discovered?', f'Who discovered {low}?'], [f'Kailan natuklasan ang {tlow}?', f'Sino ang nakatuklas ng {tlow}?'],
                fact_en, f'Kinikilalang nakatuklas ng {tlow}: {by_tl}, noong {year}.', [low, tlow, 'discovery', 'pagkatuklas', name_en], ['openstax_chemistry', 'wikipedia'], None, [int(year)])


def planets() -> None:
    for slug, en, tl, n, diam, day_en, day_tl, yr_en, yr_tl, moon_en, moon_tl, f_en, f_tl in rows(S.PLANETS):
        nth = {'1': 'first', '2': 'second', '3': 'third', '4': 'fourth', '5': 'fifth', '6': 'sixth', '7': 'seventh', '8': 'eighth'}[n]
        ika = {'1': 'unang', '2': 'ikalawang', '3': 'ikatlong', '4': 'ikaapat na', '5': 'ikalimang', '6': 'ikaanim na', '7': 'ikapitong', '8': 'ikawalong'}[n]
        src = ['openstax_astronomy', 'nasa']
        count = ' (as of April 2026)' if n in '5678' else ''
        bilang = ' (bilang noong Abril 2026)' if n in '5678' else ''
        add('sc5', f'planet_{slug}', 'what', [f'What is the planet {en}?', f'What is the {nth} planet from the Sun?', f'How many moons does {en} have?', f'Facts about the planet {en}'],
            [f'Ano ang planetang {tl}?', f'Ano ang {ika} planeta mula sa Araw?', f'Ilan ang buwan ng planetang {tl}?'],
            f'{en} is the {nth} planet from the Sun, about {diam} km wide. It is {f_en}. It has {moon_en}{count}.',
            f'Ang {tl} ang {ika} planeta mula sa Araw, mga {diam} km ang lapad. Katangian: {f_tl}. ' + ('Wala itong buwan.' if moon_tl.startswith('walang') else f'Buwan nito: {moon_tl}{bilang}.'), [en, tl, 'planet', 'planeta', 'solar system'], src,
            '2026-04' if n in '5678' else None)
        if slug != 'earth':
            add('sc5', f'planet_{slug}_day', 'what', [f'How long is a day on {en}?', f'How long is a year on {en}?', f'How long does {en} take to orbit the Sun?'],
                [f'Gaano kahaba ang isang araw sa {tl}?', f'Gaano kahaba ang isang taon sa {tl}?'],
                f'One turn of {en} on its axis takes {day_en}. One trip around the Sun takes {yr_en} in Earth time.',
                f'Ang isang ikot ng {tl} sa sarili ay {day_tl}. Ang isang ikot sa Araw ay {yr_tl} sa bilang ng Earth.', [en, 'day length', 'orbit', 'taon sa planeta'], src)


# ── World history ──
def tl_date(s: str) -> str:
    for en, tl in MONTHS.items():
        s = re.sub(rf'\b{en}\b', tl, s)
    return s


def when(date: str):
    """(EN, TL) na may pang-ukol: 'on June 7, 1494' / 'noong Hunyo 7, 1494' · 'from 1756 to 1763'."""
    same_month = re.match(r'[A-Z]\w+ \d+–\d+, \d{4}$', date)
    if '–' in date and not same_month:
        a, b = date.split('–', 1)
        return f'from {a} to {b}', f'mula {tl_date(a)} hanggang {tl_date(b)}'
    day = same_month or re.match(r'[A-Z]\w+ \d+, \d{4}$', date)
    return ('on ' if day else 'in ') + date, 'noong ' + tl_date(date)


def years_of(date: str):
    s = re.sub(r'\b[A-Z][a-z]+ \d{1,2}(?=[,–])', '', date)
    s = re.sub(r'–\d{1,2},', '', s)
    ys = [int(y) for y in re.findall(r'\d{2,4}', s)]
    if 'BC' in date:
        ys = [-y for y in ys]
        if 'AD' in date:
            ys[-1] = -ys[-1]
    return sorted({min(ys), max(ys)}) if ys else None


VERB = {'ev': ('took place', 'Nangyari'), 'es': ('began', 'Nagsimula'), 'si': ('was signed', 'Nilagdaan')}


def wh_src(pack: str):
    n = int(pack[2:])
    return ['wikipedia'] if n == 11 else ['openstax_world_history_1' if n <= 5 else 'openstax_world_history_2', 'wikipedia']


def topics() -> None:
    blocks, cur = [], None
    for ln in W.TOPICS.strip().splitlines():
        if ln.startswith('T '):
            cur = {'T': ln[2:].split('|')}
            blocks.append(cur)
        else:
            cur[ln[0]] = [x.strip() for x in ln[2:].split('||')]
    for b in blocks:
        t = b['T'] + [''] * (9 - len(b['T']))
        pack, slug, en, tl, verb, date, kw, src, status = t[:9]
        src = src.split(',') if src else wh_src(pack)
        kws = [bare(en), tl] + [k.strip() for k in kw.split(';')]
        ys = years_of(date) if date else None
        be = 'were' if re.search(r"(?:s|causes of World War II?)$", en) and re.match(r"the (?:causes|Crusades|Vikings|Phoenicians|\w+ Wars|first modern humans|Tang|Allied|wars|Nuremberg|2023)|prehistoric|Egyptian", en) else 'was'
        xe, xt = ([x.split(' ; ') for x in b['q']] if 'q' in b else ([], []))
        d_en, d_tl = when(date) if date else ('', '')
        w_en, w_tl = b['w']
        add(pack, slug, 'what', [f'What {be} {en}?'] + xe + [f'Explain {bare(en)}', f'What happened in {en}?' if verb == 'ev' else f'Tell me about {bare(en)}'],
            [f'Ano ang {tl}?'] + xt + [f'Ipaliwanag ang {tl}'], w_en, w_tl, kws, src, None, ys, status or None)
        if verb != '-':
            v_en, v_tl = VERB[verb]
            q2 = {'ev': (f'When did {en} happen?', f'Kailan nangyari ang {tl}?'), 'es': (f'When did {en} begin?', f'Kailan nagsimula ang {tl}?'),
                  'si': (f'When was {en} signed?', f'Kailan nilagdaan ang {tl}?')}[verb]
            add(pack, slug, 'when', [f'When {be} {en}?' if verb == 'ev' else f'When was {en} founded?' if verb == 'es' else f'What year was {en}?', q2[0], f'What year {be} {en}?'],
                [f'Kailan ang {tl}?', q2[1], f'Anong taon ang {tl}?'],
                f'{cap(en)} {v_en} {d_en}.', f'{v_tl} ang {tl} {d_tl}.', kws, src, None, ys, status or None)
        if 'y' in b:
            add(pack, slug, 'why', [f'Why did {en} happen?', f'What caused {en}?', f'What were the reasons for {en}?'], [f'Bakit nangyari ang {tl}?', f'Ano ang sanhi ng {tl}?'],
                *b['y'], kws + ['cause', 'sanhi'], src, None, ys)
        if 'e' in b:
            add(pack, slug, 'effects', [f'What were the effects of {en}?', f'What was the impact of {en}?'], [f'Ano ang epekto ng {tl}?', f'Ano ang naging bunga ng {tl}?'],
                *b['e'], kws + ['effects', 'epekto'], src, None, ys)


def people() -> None:
    for pack, slug, name, span, en, tl, kw, *extra in rows(W.PEOPLE):
        plural = name.startswith('the ')
        ys = [int(y) for y in re.findall(r'\b\d{4}\b', span)] if 'BC' not in span else None
        ys = sorted({min(ys), max(ys)}) if ys else None
        n_tl = bare(name)
        s_tl = tl_span(span)
        add(pack, slug, 'who', [f'Who {"were" if plural else "was"} {name}?', f'What {"are" if plural else "is"} {name} known for?', f'What did {name} do?'] + extra[:1],
            ([f'Sino ang {n_tl}?', f'Bakit kilala ang {n_tl}?'] + extra[1:] if plural else [f'Sino si {name}?', f'Bakit kilala si {name}?', f'Ano ang ginawa ni {name}?']),
            f'{cap(name)} ({span}) {en}.', f'{"Ang" if plural else "Si"} {n_tl} ({s_tl}) ay {tl}.', [n_tl] + kw.split(';'), wh_src(pack), None, ys)


def tl_span(s: str) -> str:
    return (s.replace('about 8th century BC', 'mga ika-8 siglo BC').replace('died about', 'namatay mga').replace('died', 'namatay').replace('born', 'ipinanganak')
            .replace('missing', 'nawala').replace('about', 'mga'))


def year_lists() -> None:
    for y, en, tl in rows(W.YEARS):
        add('wh11', f'year_{y}', 'what', [f'What happened in the world in {y}?', f'Major world events in {y}'],
            [f'Ano ang nangyari sa mundo noong {y}?', f'Mga pangyayari sa mundo noong {y}'],
            f'Major world events of {y}: {en}.', f'Malalaking pangyayari sa mundo noong {y}: {tl}.', [str(y), 'world events', 'pangyayari sa mundo'],
            ['news_world_2026', 'wikipedia'] if y == '2026' else ['wikipedia'], None, [int(y)])


NOTE = 'Generated by tool/knowledge/gen_fin_sci_world.py. Own words; src = where to verify, not proof that it was read line by line.'


def main() -> None:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    load_taken()
    entries(F.ENTRIES)
    world_finance()
    entries(S.ENTRIES)
    elements()
    planets()
    topics()
    people()
    year_lists()
    total = 0
    for subject, packs in PACKS.items():
        n = 0
        for p, name in packs.items():
            data = {'pack': name, 'subject': subject, 'cutoff': AS_OF, 'note': NOTE, 'entries': OUT[p]}
            (C.SRC / subject / f'{name}.json').write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
            print(f'{name:22s} {len(OUT[p]):5d}')
            n += len(OUT[p])
        print(f'  {subject}: {n}')
        total += n
    print('kabuuan', total, '· laktaw', len(SKIPPED), SKIPPED)


if __name__ == '__main__':
    main()
