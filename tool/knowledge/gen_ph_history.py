#!/usr/bin/env python3
"""H6d-4…6 — gumagawa ng PH history packs mula sa ph_history_data.py.

    python tool/knowledge/gen_ph_history.py

Lalabas: assets_src/knowledge/ph_history/ph1_precolonial.json … ph9_heroes.json
Hindi ginagalaw ang k1_ph_history.json (ang pilot, may bench).
Ang tanong na nasa ibang entry na ay inaalis; kapag kulang na sa 3, laktaw ang entry.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_knowledge as C  # noqa: E402
import ph_history_data as D  # noqa: E402

PACKS = {
    'ph1': 'ph1_precolonial', 'ph2': 'ph2_spanish', 'ph3': 'ph3_revolution', 'ph4': 'ph4_american',
    'ph5': 'ph5_wwii', 'ph6': 'ph6_postwar', 'ph7': 'ph7_martial_law', 'ph8': 'ph8_since_1986', 'ph9': 'ph9_heroes',
}
SRC = {p: ['nhcp', 'wikipedia'] for p in PACKS}
AS_OF = '2026-12'
MONTHS = dict(zip('January February March April May June July August September October November December'.split(),
                  'Enero Pebrero Marso Abril Mayo Hunyo Hulyo Agosto Setyembre Oktubre Nobyembre Disyembre'.split()))
OUT: dict[str, list] = {p: [] for p in PACKS}
TAKEN: dict[str, str] = {}
TAKEN_IDS: set[str] = set()
SKIPPED: list[str] = []


def load_taken() -> None:
    mine = {v + '.json' for v in PACKS.values()}
    for f in C.SRC.glob('*/*.json'):
        if f.name in mine or f.parent.name == 'raw':
            continue
        for e in json.loads(f.read_text(encoding='utf-8'))['entries']:
            TAKEN_IDS.add(e['id'])
            for q in e['q'].get('en', []) + e['q'].get('tl', []):
                TAKEN[C.norm_q(q)] = e['id']


def tl_date(s: str) -> str:
    for en, tl in MONTHS.items():
        s = re.sub(rf'\b{en}\b', tl, s)
    s = s.replace('the last Monday of', 'huling Lunes ng').replace(' to ', ' hanggang ').replace(' and ', ' at ')
    return s


def tl_place(s: str) -> str:
    s = re.sub(r'(?<!Metro )\bManila\b(?! (?:Grand|Bay))', 'Maynila', s)
    for a, b in ((', Spain', ', Espanya'), ('Spain', 'Espanya'), (', Japan', ', Hapon'), (', Italy', ', Italya'), ('Mexico City', 'Lungsod ng Mexico'),
                 ('(now ', '('), ('off Masbate', 'dagat ng Masbate')):
        s = s.replace(a, b)
    return s


def on(date: str) -> str:
    """'on June 7, 1494' · 'in 1834' · 'from 1519 to 1522'."""
    if '–' in date:
        a, b = date.split('–', 1)
        if re.search(r'\d{4}$', a) or (b[:1].isalpha() and not re.search(r'^[A-Z]\w+ \d{4}$', b)):
            return f'from {a} to {b}'
        return ('on ' if re.match(r'[A-Z]\w+ \d+–\d+,', date) else 'in ') + date
    return ('on ' if re.match(r'[A-Z]\w+ \d+, \d{4}$', date) else 'in ') + date


def noong(date: str) -> str:
    d = tl_date(date)
    return f'mula {d.replace("–", " hanggang ", 1)}' if on(date).startswith('from ') else f'noong {d}'


def prep(place: str) -> str:
    if place.startswith(('Manila Grand', 'Barasoain', 'Camp ', 'NAIA', 'PICC', 'Araneta', 'EDSA')):
        return 'at'
    return 'on' if place.startswith(('Mount ', 'Corregidor')) else 'in'


def years_of(date: str):
    ys = [int(y) for y in re.findall(r'\b(\d{4})\b', date)]
    return [min(ys), max(ys)] if len(set(ys)) > 1 else (ys[:1] or None)


def cap(s: str) -> str:
    return s[:1].upper() + s[1:]


def dedup(xs):
    seen, out = set(), []
    for x in xs:
        x = re.sub(r'\s+', ' ', x).strip()
        k = C.norm_q(x)
        if x and k not in seen:
            seen.add(k)
            out.append(x)
    return out


def add(pack, topic, typ, q_en, q_tl, a_en, a_tl, kw, src=None, years=None, as_of=None, status=None, more=None):
    eid = f'{pack}.{topic}.{typ}'
    if eid in TAKEN_IDS:
        raise SystemExit(f'dobleng id: {eid}')
    free = lambda qs: [q for q in dedup(qs) if TAKEN.get(C.norm_q(q), eid) == eid]  # noqa: E731
    q_en, q_tl = free(q_en)[:4], free(q_tl)[:4]
    if not q_en or not q_tl or len(q_en) + len(q_tl) < 3:
        SKIPPED.append(eid)
        return
    for q in q_en + q_tl:
        TAKEN[C.norm_q(q)] = eid
    TAKEN_IDS.add(eid)
    e = {'id': eid, 'topic': topic, 'type': typ, 'q': {'en': q_en, 'tl': q_tl},
         'a': {'en': a_en.strip().replace('..', '.'), 'tl': a_tl.strip().replace('..', '.')}, 'keywords': dedup(kw), 'src': src or SRC[pack]}
    if more:
        e['more'] = {'en': more[0], 'tl': more[1]}
    if years:
        e['years'] = years
    if as_of is None and years and max(years) >= 2020:
        as_of = AS_OF
    if as_of:
        e['as_of'] = as_of
    if status:
        e['status'] = status
    OUT[pack].append(e)


# verb: (EN "was X", TL pandiwa sa sagot at tanong, EN tanong)
VERB = {
    'ev': ('took place', 'Nangyari ang {tl} {d}', 'When was {en}?', 'Kailan ang {tl}?', 'Kailan nangyari ang {tl}?'),
    'es': ('began', 'Itinatag ang {tl} {d}', 'When was {en} founded?', 'Kailan itinatag ang {tl}?', 'Kailan nagsimula ang {tl}?'),
    'pu': ('first came out', 'Lumabas ang {tl} {d}', 'When was {en} published?', 'Kailan inilathala ang {tl}?', 'Kailan lumabas ang {tl}?'),
    'la': ('was signed or approved', 'Pinagtibay ang {tl} {d}', 'When was {en} signed or approved?', 'Kailan ang {tl}?', 'Kailan pinagtibay ang {tl}?'),
    'fo': ('was found', 'Natagpuan ang {tl} {d}', 'When was {en} found?', 'Kailan natagpuan ang {tl}?', 'Saan natagpuan ang {tl}?'),
}
BY_YEAR: dict[int, list[tuple[str, str, str]]] = {}


def topics(text: str, as_of: str | None = None) -> None:
    head, body = None, {}

    def flush():
        if not head:
            return
        f = head.split('|')
        pack, slug, en, tl, verb, date, place, kws = f[:8]
        src = f[8].split(',') if len(f) > 8 else None
        p_en, _, p_tl = place.partition('/')
        p_tl = tl_place(p_tl or p_en)
        kw = [en.removeprefix('the '), tl] + [k.strip() for k in kws.split(';')]
        yrs = years_of(date) if date else None
        plural = bool(re.search(r'\b(mga|at|sina)\b', tl)) and en.endswith('s')
        be = 'were' if plural else ('is' if verb == '-' and as_of else 'was')
        st = body.get('S')
        if 'w' in body:
            a_en, a_tl = body['w'].split(' || ')
            xq_en, xq_tl = (body['q'].split(' || ') if 'q' in body else ('', ''))
            q_en = [q.strip() for q in xq_en.split(' ; ')] + [f'What {be} {en}?', f'What happened during {en}?' if verb == 'ev' else f'Tell me about {en}']
            q_tl = [q.strip() for q in xq_tl.split(' ; ')] + [f'Ano ang {tl}?', f'Ano ang nangyari sa {tl}?' if verb == 'ev' else f'Ipaliwanag ang {tl}']
            add(pack, slug, body.get('K', 'what'), q_en, q_tl, a_en, a_tl, kw, src, yrs, as_of, st)
        if verb != '-' and date:
            v = VERB[verb]
            at_en = f' {prep(p_en)} {p_en}' if p_en else ''
            did = 'hit' if en.startswith(('Typhoon', 'Tropical')) else v[0]
            a_en = f'{cap(re.sub(r" in [0-9]{4}$", "", en))} {did} {on(date)}{at_en}.'
            a_tl = v[1].format(tl=re.sub(r' noong \d{4}$', '', tl), d=noong(date)) + (f' sa {p_tl}' if p_tl else '') + '.'
            a_en = a_en.replace(' was signed', ' were signed').replace(' was found', ' were found') if plural else a_en
            q_en = [v[2].format(en=en), f'What year was {en}?'] + ([f'Where was {en}?'] if p_en else [])
            q_tl = [v[3].format(tl=tl), v[4].format(tl=tl)] + ([f'Saan ang {tl}?'] if p_tl else [])
            add(pack, slug, 'when', q_en, q_tl, a_en, a_tl, kw[:4] + ([p_en] if p_en else []) + ['petsa', 'date'], src, yrs, as_of, st)
            for y in yrs[:1] if verb in ('ev', 'es', 'la') else ():
                BY_YEAR.setdefault(y, []).append((date, en, tl))
        for k, typ, qe, qt in (
            ('y', 'why', [f'Why did {en} happen?', f'What was the reason for {en}?'],
             [f'Bakit nangyari ang {tl}?', f'Ano ang dahilan ng {tl}?']),
            ('e', 'effects', [f'What were the effects of {en}?', f'What was the result of {en}?'],
             [f'Ano ang epekto ng {tl}?', f'Ano ang naging bunga ng {tl}?'])):
            if k in body:
                a_en, a_tl = body[k].split(' || ')
                add(pack, slug, typ, qe, qt, a_en, a_tl, kw, src, yrs, as_of, st)

    for line in text.strip().splitlines():
        if line.startswith('T '):
            flush()
            head, body = line[2:], {}
        elif line.strip():
            body[line[0]] = line[2:].strip()
    flush()


def people() -> None:
    for line in D.PEOPLE.strip().splitlines():
        pack, slug, name, aka, b, bp, d, dp, en, tl = line.split('|')
        b_pl, d_pl = tl_place(bp), tl_place(dp)
        kw = [name] + aka.split(';')
        yb, yd = years_of(b), years_of(d)
        span = f' ({yb[0]}–{yd[0]})' if yb and yd else ''
        first_en, sep, rest = en.partition('. ')
        a_en = f'{name}{span} was {en}.'
        a_tl = f'Si {name}{span} ay {tl}.'
        yrs = [yb[0], yd[0]] if yb and yd and yb != yd else (yd or yb)
        yrs_s = yrs if yrs and max(yrs) < 2020 else None
        q_en = [f'Who was {name}?', f'What did {name} do?', f'What is {name} known for?']
        if slug == 'paciano_rizal':   # hindi dapat umagaw sa "sino si Rizal?"
            q_en[2] = "Who was Rizal's older brother?"
        q_tl = [f'Sino si {name}?', f'Ano ang ginawa ni {name}?', f'Ano ang nagawa ni {name}?']
        src = ['nhcp', 'wikipedia'] if pack in ('ph1', 'ph2', 'ph3', 'ph4') else ['wikipedia']
        add(pack, slug, 'who', q_en, q_tl, a_en, a_tl, kw, src, yrs, AS_OF if yrs and max(yrs) >= 2020 else None)
        en_bits, tl_bits, qe, qt = [], [], [], []
        if b:
            en_bits.append(f'was born {on(b)}' + (f' in {bp}' if bp else ''))
            tl_bits.append(f'Ipinanganak si {name} {noong(b)}' + (f' sa {b_pl}' if bp else ''))
            qe += [f'When was {name} born?', f'Where was {name} born?'] if bp else [f'When was {name} born?']
            qt += [f'Kailan ipinanganak si {name}?', f'Saan ipinanganak si {name}?'] if bp else [f'Kailan ipinanganak si {name}?']
        if d:
            en_bits.append(f'died {on(d)}' + (f' {"" if dp.startswith("off ") else "in "}{dp}' if dp else ''))
            tl_bits.append(('namatay siya ' if b else f'Namatay si {name} ') + noong(d) + (f' sa {d_pl}' if dp else ''))
            qe.append(f'When did {name} die?')
            qt.append(f'Kailan namatay si {name}?')
            if not b and dp:
                qe.append(f'Where did {name} die?')
                qt.append(f'Saan namatay si {name}?')
        if en_bits:
            add(pack, slug, 'when', qe, qt, f'{name} {" and ".join(en_bits)}.', ' at '.join(tl_bits) + '.',
                [], src, yrs)


def presidents() -> None:
    order = []
    for line in D.PRESIDENTS.strip().splitlines():
        slug, name, nick, n_en, n_tl, a, z, born, died, vp, en, tl = line.split('|')
        ya, yz = years_of(a)[0], years_of(z)[0]
        era = {'laurel': 'ph5', 'osmena': 'ph5', 'marcos_sr': 'ph7'}.get(slug, 'ph6' if ya < 1972 else 'ph8')
        order.append((name, ya, yz))
        kw = [name, nick, 'president of the Philippines', 'pangulo', 'presidente', f'{n_en} president', f'{n_tl} na pangulo']
        bd, bpl = re.match(r'(.*?\d{4})(?:, (.*))?$', born).groups()
        living = not died
        rec = AS_OF if yz >= 2020 or (died and years_of(died)[0] >= 2020) else None
        ika = {'ika-12': 'ikalabindalawang', 'ika-13': 'ikalabintatlong', 'ika-14': 'ikalabing-apat na', 'ika-15': 'ikalabinlimang',
               'ika-16': 'ikalabing-anim na'}.get(n_tl)
        num_tl = f'{n_tl} na pangulo' if n_tl[-1] not in 'aeiou' or '-' in n_tl else f'{n_tl}ng pangulo'
        add(era, f'pres_{slug}', 'who', [f'Who was {name}?', f'Who was the {n_en} president of the Philippines?', f'What did President {nick} do?', f'What is {nick} known for as president?'],
            [f'Sino si {name}?', f'Sino ang {ika + " pangulo" if ika else num_tl} ng Pilipinas?', f'Ano ang nagawa ni Pangulong {nick}?'],
            f'{name} was the {n_en} president of the Philippines ({ya}–{yz}). He {en}.' if slug != 'arroyo' else
            f'{name} was the {n_en} president of the Philippines ({ya}–{yz}). She {en}.',
            f'Si {name} ang {num_tl} ng Pilipinas ({ya}–{yz}). Siya ay {tl}.', kw, ['official_gazette', 'wikipedia'], [ya, yz], rec)
        add(era, f'pres_{slug}', 'when', [f'When was {name} president?', f'When did {nick} become president?', f'How long was {name} president?'],
            [f'Kailan naging pangulo si {name}?', f'Hanggang kailan naging pangulo si {name}?'],
            f'{name} was president from {a} to {z}.', f'Naging pangulo si {name} mula {tl_date(a)} hanggang {tl_date(z)}.',
            kw[:3] + ['term', 'termino'], ['official_gazette', 'wikipedia'], [ya, yz], rec)
        life_en = f'{name} was born on {bd}' + (f' in {bpl}' if bpl else '')
        life_tl = f'Ipinanganak si {name} noong {tl_date(bd)}' + (f' sa {tl_place(bpl)}' if bpl else '')
        qe, qt = [f'When was {name} born?', f'Where was {name} born?'], [f'Kailan ipinanganak si {name}?', f'Saan ipinanganak si {name}?']
        if died:
            dd, dpl = re.match(r'(.*?\d{4}), (.*)$', died).groups()
            life_en += f' and died on {dd} in {dpl}'
            life_tl += f' at namatay noong {tl_date(dd)} sa {tl_place(dpl)}'
            qe.append(f'When did {name} die?')
            qt.append(f'Kailan namatay si {name}?')
        add(era, f'pres_{slug}_life', 'when', qe, qt, life_en + '.', life_tl + '.', [name, nick], ['official_gazette', 'wikipedia'],
            None, rec if living or (died and years_of(died)[0] >= 2020) else None)
        if vp != '—':
            # type 'timeline' = walang bonus sa sino/ano → hindi inaagaw ang "sino si Magsaysay?"
            add(era, f'vp_of_{slug}', 'timeline', [f'Who was the vice president of {name}?', f'Who was the vice president under {nick}?'],
                [f'Sino ang bise presidente ni {name}?', f'Sino ang pangalawang pangulo ni {nick}?'],
                f'The vice president under President {name} was {vp}.', f'Ang pangalawang pangulo ni Pangulong {name} ay si {vp.replace(" and ", " at si ")}.',
                ['vice president', 'bise presidente', vp], ['official_gazette', 'wikipedia'], [ya, yz], rec)
    add('ph9', 'presidents_list', 'what',
        ['Who are all the presidents of the Philippines?', 'List of Philippine presidents in order', 'How many presidents has the Philippines had?'],
        ['Listahan ng lahat ng pangulo ng Pilipinas', 'Ilan na ang naging pangulo ng Pilipinas?'],
        'As of December 2026 there have been 17 presidents: Aguinaldo, Quezon, Laurel, Osmeña, Roxas, Quirino, Magsaysay, Garcia, D. Macapagal, F. Marcos Sr., C. Aquino, '
        'Ramos, Estrada, Arroyo, B. Aquino III, R. Duterte and F. Marcos Jr.',
        'Noong Disyembre 2026, 17 na ang naging pangulo: Aguinaldo, Quezon, Laurel, Osmeña, Roxas, Quirino, Magsaysay, Garcia, D. Macapagal, F. Marcos Sr., C. Aquino, '
        'Ramos, Estrada, Arroyo, B. Aquino III, R. Duterte at F. Marcos Jr.',
        ['presidents', 'mga pangulo', 'mga presidente', 'list', 'listahan'], ['official_gazette', 'wikipedia'], None, AS_OF)


def revolts() -> None:
    for line in D.REVOLTS.strip().splitlines():
        slug, en, tl, yrs, place, lead, why_en, why_tl = line.split('|')
        y = years_of(yrs)
        lead_tl = lead.replace('a babaylan', 'isang babaylan').replace(' and ', ' at ').replace('local farmers', 'mga magsasaka roon').replace('Captain', 'Kapitan').replace(
            'datu of', 'datu ng')
        kw = [en, tl, place, lead, 'revolt', 'rebellion', 'pag-aalsa', 'Spanish era']
        add('ph2', f'{slug}_revolt', 'what', [f'What was the {en}?', f'When was the {en}?', f'Who led the {en}?'],
            [f'Ano ang {tl}?', f'Kailan ang {tl}?', f'Sino ang namuno sa {tl}?'],
            f'The {en} was an uprising against Spain in {place} in {yrs}, led by {lead}. Its cause was {why_en}.',
            f'Ang {tl} ay paglaban sa Espanya sa {tl_place(place)} noong {yrs}, sa pamumuno ni {lead_tl}. Sanhi nito ang {why_tl}.'.replace('ni mga', 'ng mga').replace(
                'ni Lakandula at', 'nina Lakandula at'), kw, ['blair_robertson', 'wikipedia'], y)
        add('ph2', f'{slug}_revolt', 'why', [f'Why did the {en} happen?', f'What was the reason for the {en}?'],
            [f'Bakit nangyari ang {tl}?', f'Ano ang dahilan ng {tl}?'],
            f'The {en} was caused by {why_en}.', f'Nangyari ang {tl} dahil sa {why_tl}.', kw, ['blair_robertson', 'wikipedia'], y)


def artists() -> None:
    for line in D.ARTISTS.strip().splitlines():
        f_en, f_tl, rows = line.split('|')
        names = []
        for block in rows.split(';'):
            year, ns = block.split(':')
            for name in ns.split(','):
                names.append(name)
                slug = 'na_' + re.sub(r'[^a-z0-9]+', '_', name.lower().replace('ñ', 'n').replace('"', '')).strip('_')
                add('ph9', slug, 'who', [f'Who is {name}?', f'Who was {name}?', f'What is {name} known for?'], [f'Sino si {name}?', f'Bakit kilala si {name}?'],
                    f'{name} is a National Artist of the Philippines for {f_en}, named in {year}.',
                    f'Si {name} ay Pambansang Alagad ng Sining sa {f_tl}, kinilala noong {year}.',
                    [name, 'National Artist', 'Pambansang Alagad ng Sining', f_en, f_tl], ['wikipedia'], [int(year)])
        s = 'na_list_' + re.sub(r'[^a-z]+', '_', f_en.lower())
        def fit(head, joiner):
            keep = list(names)
            while True:
                t = head + ', '.join(keep) + ('.' if len(keep) == len(names) else f' {joiner}.')
                if len(t) <= 300:
                    return t
                keep.pop()
        add('ph9', s, 'who', [f'Who are the National Artists for {f_en}?', f'List of National Artists for {f_en}'],
            [f'Sino ang mga Pambansang Alagad ng Sining sa {f_tl}?', f'Listahan ng National Artist sa {f_tl}'],
            fit(f'National Artists for {f_en} (as of 2026): ', 'and others'), fit(f'Mga Pambansang Alagad ng Sining sa {f_tl} (hanggang 2026): ', 'at iba pa'),
            ['National Artists', 'Pambansang Alagad ng Sining', f_en, f_tl], ['wikipedia'], None, AS_OF)
    add('ph9', 'national_artist_award', 'what', ['What is the National Artist Award?', 'Who was the first National Artist of the Philippines?', 'Who are the 2026 National Artists?'],
        ['Ano ang Pambansang Alagad ng Sining?', 'Sino ang unang National Artist ng Pilipinas?', 'Sino ang mga bagong National Artist noong 2026?'],
        'The Order of National Artists is the highest state honor for Filipino artists. Painter Fernando Amorsolo was the first, in 1972. Ten were named in 2026, including Patis Tesoro, Bing Lao and Nicanor Tiongson.',
        'Ang Orden ng Pambansang Alagad ng Sining ang pinakamataas na parangal ng estado sa mga alagad ng sining. Una ang pintor na si Fernando Amorsolo noong 1972. Sampu ang kinilala noong 2026, kabilang sina Patis Tesoro, Bing Lao at Nicanor Tiongson.',
        ['National Artist', 'Orden ng Pambansang Alagad ng Sining', 'NCCA', 'CCP', 'Amorsolo'], ['wikipedia'], None, AS_OF)


def justices() -> None:
    for line in D.CHIEF_JUSTICES.strip().splitlines():
        n, name, a, z = line.split('|')
        suf = 'th' if 10 <= int(n) % 100 <= 20 else {1: 'st', 2: 'nd', 3: 'rd'}.get(int(n) % 10, 'th')
        when_en, when_tl = (f'in {a}', f'noong {a}') if a == z else (f'from {a} to {z}', f'mula {a} hanggang {z}')
        slug = 'cj_' + re.sub(r'[^a-z]+', '_', name.lower().replace('ó', 'o').replace('é', 'e').replace('ñ', 'n')).strip('_')
        add('ph9', slug, 'who', [f'Who was {name}?', f'When was {name} chief justice?'] + (['Who was the first Filipino chief justice?'] if n == '1' else []),
            [f'Sino si {name}?', f'Kailan naging punong mahistrado si {name}?'] + (['Sino ang unang punong mahistrado ng Pilipinas?'] if n == '1' else []),
            f'{name} was the {n}{suf} Chief Justice of the Philippines, serving {when_en}.',
            f'Si {name} ang ika-{n} Punong Mahistrado ng Pilipinas, {when_tl}.',
            [name, 'Chief Justice', 'Supreme Court', 'Korte Suprema'], ['wikipedia'], [int(a), int(z)] if a != z else [int(a)])


def holidays() -> None:
    for line in D.HOLIDAYS.strip().splitlines():
        slug, en, tl, date, m_en, m_tl = line.split('|')
        the = '' if en.startswith(('Buwan', 'Labor', 'Philippine', 'Constitution', 'National Heroes', 'National Flag')) else 'the '
        be = 'are' if en.endswith('Days') else 'is'
        d_tl = tl_date(date)
        add('ph9', slug, 'when', [f'When {be} {the}{en}?', f'What is celebrated on {date}?', f'Why do we celebrate {the}{en}?'],
            [f'Kailan ang {tl}?', f'Bakit ipinagdiriwang ang {tl}?'],
            f'{cap(the + en)} {be} on {date}. It marks {m_en}.' if not en.startswith('Buwan') else f'{en} is held every {date} to honor {m_en}.',
            f'{cap(d_tl)} ang {tl}. Ginugunita nito ang {m_tl}.', [en, tl, date, d_tl, 'holiday', 'pista opisyal'], ['official_gazette'])


def timeline() -> None:
    extra: dict[int, tuple[str, str]] = {}
    for line in D.YEAR_EXTRA.strip().splitlines():
        y, en, tl = line.split('|')
        extra[int(y)] = (en, tl)
    for y in sorted(set(BY_YEAR) | set(extra)):
        ev = BY_YEAR.get(y, [])
        bits_en, bits_tl = [], []
        if y in extra:
            bits_en.append(extra[y][0])
            bits_tl.append(extra[y][1])
        for date, en, tl in ev:
            d = re.sub(r',? ?\d{4}$', '', date) if re.search(r'^[A-Z]', date) and '–' not in date else ''
            bits_en.append(en + (f' ({d})' if d else ''))
            bits_tl.append(tl + (f' ({tl_date(d)})' if d else ''))
        order = {m: i for i, m in enumerate(MONTHS)}
        pos = [min([order[m] for m in MONTHS if m in b] or [12]) for b in bits_en]
        idx = sorted(range(len(pos)), key=lambda i: pos[i])
        bits_en, bits_tl = [bits_en[i] for i in idx], [bits_tl[i] for i in idx]
        if len(bits_en) < 2 or y == 1986:   # 1986 = EDSA (nasa k1 na)
            continue
        def fit(head, bits):
            bits = list(bits)
            while len(head + '; '.join(bits)) > 298:
                bits.pop()
            return head + '; '.join(bits) + '.'
        pack = 'ph9'
        add(pack, f'year_{y}', 'timeline', [f'What happened in the Philippines in {y}?', f'Philippine history events in {y}'],
            [f'Ano ang nangyari sa Pilipinas noong {y}?', f'Mga pangyayari sa Pilipinas noong {y}'],
            fit(f'Key events in {y}: ', bits_en), fit(f'Mahahalagang pangyayari noong {y}: ', bits_tl), [str(y)], ['nhcp', 'wikipedia'], [y])


def write() -> None:
    folder = C.SRC / 'ph_history'
    for p, name in PACKS.items():
        data = {'pack': name, 'subject': 'ph_history', 'cutoff': AS_OF,
                'note': 'H6d-4…6 — generated by tool/knowledge/gen_ph_history.py from ph_history_data.py. Own words, facts only; disputed points say so.',
                'entries': OUT[p]}
        (folder / f'{name}.json').write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
        print(f'{name:20s} {len(OUT[p]):5d}')
    print('kabuuan', sum(map(len, OUT.values())), '· laktaw', len(SKIPPED), SKIPPED[:12])


def main() -> None:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    load_taken()
    topics(D.TOPICS)
    topics(D.RECENT, AS_OF)
    people()
    presidents()
    revolts()
    justices()
    holidays()
    artists()
    timeline()
    write()


if __name__ == '__main__':
    main()
