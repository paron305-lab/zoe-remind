#!/usr/bin/env python3
"""H6e part 2–3 + H6f — gumagawa ng mga pack na may dulong "b" (part 2, H6f) at "c" (part 3).

    python tool/knowledge/gen_part2.py

Mula sa science2/3, history2/3, finlang2 at h6f na *_data.py. Hindi ginagalaw ang mga lumang pack.
Kapag ang PANGUNAHING tanong ay nasa ibang entry na, laktaw ang entry (nakalista sa dulo) — walang dobleng sagot.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_knowledge as C  # noqa: E402
import finlang2_data as FL  # noqa: E402
import gen_fin_sci_world as G  # noqa: E402
import h6f_data as H  # noqa: E402
import history2_data as HI  # noqa: E402
import history3_data as HI3  # noqa: E402
import science2_data as S  # noqa: E402
import science3_life_data as L3  # noqa: E402
import science3_physical_data as P3  # noqa: E402

PACKS = {
    'science': {'sc1b': 'sc1b_biology', 'sc2b': 'sc2b_chemistry', 'sc3b': 'sc3b_physics', 'sc4b': 'sc4b_earth', 'sc5b': 'sc5b_astronomy',
                'sc6b': 'sc6b_inventions',
                'sc1c': 'sc1c_biology', 'sc2c': 'sc2c_chemistry', 'sc3c': 'sc3c_physics', 'sc4c': 'sc4c_earth', 'sc5c': 'sc5c_astronomy',
                'sc6c': 'sc6c_inventions', 'sc7c': 'sc7c_animals_plants', 'sc8c': 'sc8c_tools_units'},
    'world_history': {'wh1b': 'wh1b_prehistory', 'wh2b': 'wh2b_ancient', 'wh3b': 'wh3b_medieval', 'wh4b': 'wh4b_asia', 'wh5b': 'wh5b_exploration',
                      'wh6b': 'wh6b_revolutions', 'wh7b': 'wh7b_imperialism_ww1', 'wh8b': 'wh8b_interwar_ww2', 'wh9b': 'wh9b_cold_war',
                      'wh10b': 'wh10b_1970_1999', 'wh12b': 'wh12b_years',
                      **{f'wh{n}c': f'wh{n}c_{x}' for n, x in ((1, 'prehistory'), (2, 'ancient'), (3, 'medieval'), (4, 'asia'), (5, 'exploration'),
                                                              (6, 'revolutions'), (7, 'imperialism_ww1'), (8, 'interwar_ww2'), (9, 'cold_war'),
                                                              (10, '1970_1999'), (12, 'years'))}},
    'ph_history': {'ph1b': 'ph1b_precolonial', 'ph2b': 'ph2b_spanish', 'ph3b': 'ph3b_revolution', 'ph4b': 'ph4b_american', 'ph5b': 'ph5b_wwii',
                   'ph6b': 'ph6b_postwar', 'ph7b': 'ph7b_martial_law', 'ph8b': 'ph8b_since_1986'},
    'finance': {'fl1b': 'fl1b_budgeting', 'fl2b': 'fl2b_banking', 'fl3b': 'fl3b_credit', 'fl4b': 'fl4b_investing', 'fl6b': 'fl6b_scams',
                'fl7b': 'fl7b_economics', 'fl8b': 'fl8b_pay_tax'},
    'language': {'la1b': 'la1b_english', 'la2b': 'la2b_filipino', 'la3b': 'la3b_vocabulary'},
    'math': {'ma1b': 'ma1b_numbers', 'ma2b': 'ma2b_fractions', 'ma3b': 'ma3b_ratio', 'ma4b': 'ma4b_units', 'ma5b': 'ma5b_geometry',
             'ma6b': 'ma6b_statistics', 'ma7b': 'ma7b_everyday'},
    'algebra': {'al1b': 'al1b_expressions', 'al2b': 'al2b_equations', 'al3b': 'al3b_graphs', 'al4b': 'al4b_systems', 'al5b': 'al5b_polynomials',
                'al6b': 'al6b_quadratics', 'al7b': 'al7b_functions'},
    'health': {'he1b': 'he1b_body', 'he2b': 'he2b_habits', 'he3b': 'he3b_terms', 'he4b': 'he4b_first_aid', 'he5b': 'he5b_mental'},
    'legal': {'le1b': 'le1b_government', 'le2b': 'le2b_rights', 'le3b': 'le3b_work', 'le4b': 'le4b_agreements', 'le5b': 'le5b_documents'},
    'study_life': {'sl1b': 'sl1b_study', 'sl2b': 'sl2b_time', 'sl3b': 'sl3b_home', 'sl4b': 'sl4b_tech'},
}
TOPICS: set[str] = set()
DUP: list[str] = []
_SMALL = {'a', 'an', 'the', 'of', 'in', 'and', 'or', 'to', 'on', 'for', 'from', 'with', 'what', 'is'}


def slug_of(en: str) -> str:
    import unicodedata
    s = unicodedata.normalize('NFKD', en).encode('ascii', 'ignore').decode().lower()
    s = re.sub(r"[^a-z0-9]+", ' ', s).split()
    s = [w for w in s if w not in _SMALL] or s
    return '_'.join(s[:5])


def topic_of(slug: str) -> str:
    """Topic na hindi pa gamit sa ibang pack (ang follow-up na "bakit?" ay tumitingin sa topic)."""
    return slug + '_b' if slug in TOPICS else slug


def put(pack, topic, typ, qe, qt, a_en, a_tl, kw, src, as_of=None, years=None):
    if any(C.norm_q(q) in G.TAKEN for q in (qe[0], qt[0])):
        DUP.append(f'{pack}.{topic}.{typ} (nasa {G.TAKEN.get(C.norm_q(qe[0])) or G.TAKEN.get(C.norm_q(qt[0]))})')
        return
    G.add(pack, topic_of(topic), typ, qe, qt, a_en, a_tl, kw, src, as_of, years)


def is_plural(en: str) -> bool:
    return ' and ' in en and not re.search(r'theorem|formula|Newton|and the body|and focus time|and return', en)


def entries(text: str) -> None:
    lines = [ln.rstrip() for ln in text.strip().splitlines() if ln.strip()]
    pack = typ = as_of = ''
    src: list[str] = []
    i = 0
    while i < len(lines):
        ln = lines[i]
        i += 1
        if ln.startswith('@ '):
            _, pack, typ, s, *rest = ln.split()
            src, as_of = s.split(','), rest[0] if rest else None
            continue
        parts = ln.split('|')
        if len(parts) not in (5, 6):
            raise SystemExit(f'{len(parts)} bahagi: {ln[:90]}')
        en, tl, a_en, a_tl, kw = parts[:5]
        when = parts[5].split('=')[1] if len(parts) == 6 else as_of
        plural = en.startswith('~') or is_plural(en)
        en = en.lstrip('~')
        b = G.bare(en)
        tl = b if tl == '=' else tl
        xe, xt, main = [], [], None
        while i < len(lines) and lines[i][:2] == 'q ' or i < len(lines) and lines[i][0] == '!':
            if lines[i][0] == '!':
                main = lines[i][1:].split('|')
            else:
                l, r = lines[i][2:].split('||')
                xe += [x.strip() for x in l.split(' ; ')]
                xt += [x.strip() for x in r.split(' ; ')]
            i += 1
        be = 'are' if plural else 'is'
        if main:
            t = 'compare' if re.search('difference between', main[0]) else {'why': 'why', 'how': 'how', 'who': 'who'}.get(main[0].split()[0].lower(), 'what')
            if typ == 'how' and t == 'what' and re.match(r'What (do|is first|should)', main[0]):
                t = 'how'
            qe, qt = [main[0]] + xe + [f'Explain {b}'], [main[1]] + xt + [f'Ipaliwanag ang {tl}', f'Ano ang dapat malaman tungkol sa {tl}?']
        elif plural and ' and ' in en and ',' not in en:
            t = 'compare'
            pair = b.split(' and ')
            qe = [f'What is the difference between {en}?'] + xe + [f'What are {en}?', f'{pair[0]} vs {G.bare(pair[1])}']
            qt = [f'Ano ang pagkakaiba ng {tl}?'] + xt + [f'Ano ang {tl}?']
        else:
            t = 'define' if typ in ('define', 'who') else 'what'
            qe, qt = [f'What {be} {en}?'] + xe + [f'What does {b} mean?' if not plural else f'What do you know about {b}?', f'Explain {b}'], \
                     [f'Ano ang {tl}?'] + xt + [f'Ano ang ibig sabihin ng {tl}?', f'Ipaliwanag ang {tl}']
        put(pack, slug_of(en), t, qe, qt, a_en, a_tl, [b, tl] + kw.split(';'), src, when)


# ── Science: imbensiyon, siyentipiko ──
def inventions(pack: str, text: str) -> None:
    for slug, en, tl, by_en, by_tl, year, n_en, n_tl in G.rows(text):
        b = G.bare(en)
        put(pack, f'inv_{slug}', 'who', [f'Who invented {en}?', f'When was {b} invented?', f'Who made the first {b}?'],
            [f'Sino ang nag-imbento ng {tl}?', f'Kailan naimbento ang {tl}?', f'Sino ang gumawa ng unang {tl}?'],
            f'{G.cap(en)}: {by_en}, {year}. {n_en}', f'{G.cap(tl)}: {by_tl}, {year}. {n_tl}',
            [b, tl, by_en, 'inventor', 'imbentor'], ['wikipedia'], None, [int(year)])


# ── Science part 3: hayop, halaman, larangan, panukat, yunit ──
def one(b: str) -> str:
    """Pang-isahan: "cats" → "cat" (para sa "what is a cat")."""
    for a, z in (('wolves', 'wolf'), ('butterflies', 'butterfly'), ('flies', 'fly'), ('octopuses', 'octopus'), ('ostriches', 'ostrich'), ('cockroaches', 'cockroach'),
                 ('platypuses', 'platypus'), ('rhinoceroses', 'rhinoceros'), ('hippopotamuses', 'hippopotamus'), ('mosses and ferns', 'moss fern')):
        if b.endswith(a):
            return b[:-len(a)] + z
    return b[:-1] if b.endswith('s') and b != 'cactus' else b


def living(text: str) -> None:
    for en, tl, a_en, a_tl, kw in G.rows(text):
        b = G.bare(en)
        plural = not en.startswith('the ') and (b.endswith('s') and b not in ('cactus', 'bamboo') or b in ('milkfish', 'jellyfish', 'starfish', 'clownfish'))
        tr = tl.lower() not in (b.lower(), one(b).lower())
        uri = 'hayop' if text is L3.ANIMALS else 'halaman'
        # May kaagaw na idiom o lugar (hal. "rain cats and dogs", "Sierra Leone"): dagdag na anyo ng tanong.
        more = b in ('cats', 'carabaos', 'cows', 'crocodiles', 'lions', 'rats', 'flies', 'wolves', 'cactus', 'abaca', 'dogs')
        put('sc7c', slug_of(en), 'define', [f'What {"are" if plural else "is"} {en}?', f'What is {art(one(b))}?' if plural else f'What does {b} mean?', f'Tell me about {b}'] + ([f'What is {tl} in English?'] if tr else []) + ([f'Give me facts about {b}', f'Describe {art(one(b))}', f'What should I know about {b}?'] if more else []),
            [f'Ano ang {tl}?', f'Ano ang mga {tl}?', f'Anong {uri} ang {tl}?'] + ([f'Ano ang Tagalog ng {one(b)}?', f'Ano ang {one(b)} sa Tagalog?'] if tr else []) + ([f'Ano ang alam mo tungkol sa {tl}?', f'Ilarawan ang {tl}', f'Magbigay ng impormasyon tungkol sa {tl}'] if more else []), a_en, a_tl, [b, one(b), f'{one(b)} facts', f'{b} {one(b)}', tl, f'{uri} {tl}', f'{tl} {tl}'] + kw.split(';'), ['openstax_biology', 'wikipedia'])


def studies() -> None:
    for w, en, tl in G.rows(L3.STUDY):
        put('sc8c', f'study_{w}', 'define', [f'What is {w}?', f'What does {w} mean?', f'What is the study of {en} called?'],
            [f'Ano ang {w}?', f'Ano ang ibig sabihin ng {w}?', f'Ano ang tawag sa pag-aaral ng {tl}?'],
            f'{G.cap(w)} is the study of {en}.', f'Ang {w} ay pag-aaral ng {tl}.', [w, f'{w} {w}', 'study', 'pag-aaral'], ['wikipedia'])
    for w, en, tl in G.rows(L3.INSTRUMENTS):
        put('sc8c', 'tool_' + slug_of(w), 'what', [f'What does {art(w)} measure?', f'What is {art(w)}?', f'What is used to measure {en}?'],
            [f'Ano ang sinusukat ng {w}?', f'Ano ang {w}?', f'Ano ang panukat ng {tl}?'],
            f'{G.cap(art(w))} measures {en}.', f'Sinusukat ng {w} ang {tl}.', [w, 'measure', 'panukat'], ['wikipedia'])
    for w, sym, en, tl, x_en, x_tl in G.rows(L3.UNITS):
        put('sc8c', f'unit_{w}', 'define', [f'What is {art(w)}?', f'What does {w} mean?', f'What is the unit of {en}?'],
            [f'Ano ang {w}?', f'Ano ang ibig sabihin ng {w}?', f'Ano ang yunit ng {tl}?'],
            f'The {w} ({sym}) is a unit of {en}. {x_en}', f'Ang {w} ({sym}) ay yunit ng {tl}. {x_tl}', [w, f'{w} {w}', 'unit', 'yunit'], ['openstax_physics'])


def art(w: str) -> str:
    return ('an ' if w[0].lower() in 'aeiou' or w.startswith('hour') else 'a ') + w


def person(pack, slug, name, span, en, tl, kw, src) -> None:
    ys = [int(y) for y in re.findall(r'\b\d{4}\b', span)] if 'BC' not in span else None
    ys = sorted({min(ys), max(ys)}) if ys else None
    alive = en.startswith('is ') and 'born' in span
    be = 'is' if alive else 'was'
    if any(C.norm_q(f'Who {v} {name}?') in G.TAKEN for v in ('is', 'was')):
        DUP.append(f'{pack}.{slug} (may entry na si {name})')
        return
    put(pack, slug, 'who', [f'Who {be} {name}?', f'What is {name} known for?', f'What did {name} do?'],
        [f'Sino si {name}?', f'Bakit kilala si {name}?', f'Ano ang ginawa ni {name}?'],
        f'{name} ({span}) {en}.', f'Si {name} ({G.tl_span(span)}) ay {tl}.', [name] + kw.split(';'), src, None, ys)


# ── Kasaysayan ──
PLURAL3 = {'neanderthals', 'hittites', 'mycenaeans', 'greek_gods', 'gladiators', 'cook_voyages', 'indonesia_1965', 'navajo_code_talkers', 'wars_of_the_roses', 'dark_ages',
           'modern_olympics'}


def history() -> None:
    G.wh_src = lambda p: ['nhcp', 'wikipedia'] if p.startswith('ph') else ['openstax_world_history_1' if int(p[2:].rstrip('bc')) <= 5 else 'openstax_world_history_2', 'wikipedia']
    add = G.add

    def guard(pack, topic, typ, qe, qt, *a, **k):
        if C.norm_q(qe[0]) in G.TAKEN or C.norm_q(qt[0]) in G.TAKEN:
            DUP.append(f'{pack}.{topic}.{typ}')
            return
        if text is HI3.WORLD and (topic in PLURAL3 or qe[0].endswith(('Accords?', 'Lines?', 'knights?', 'castles?', 'aqueducts?', 'mummies?'))):
            qe = [re.sub(r'^(What|When|What year) was ', r'\1 were ', q) for q in qe]
        if ' and ' in qe[0]:
            qe = [q.replace('What was ', 'What were ') for q in qe]
        add(pack, topic_of(topic), typ, qe, qt, *a, **k)
    G.add = guard
    for text in (HI.WORLD, HI.PH, HI3.WORLD):
        G.W.TOPICS = text
        G.topics()
    G.add = add
    for r in G.rows(HI.WORLD_PEOPLE) + G.rows(HI.PH_PEOPLE) + G.rows(HI3.WORLD_PEOPLE):
        person(*r, G.wh_src(r[0]))
    for pack, y, en, tl in [('wh12b', *r) for r in G.rows(HI.YEARS)] + [('wh12c', *r) for r in G.rows(HI3.YEARS)]:
        put(pack, f'world_{y}', 'what', [f'What happened in the world in {y}?', f'Major world events in {y}'],
            [f'Ano ang nangyari sa mundo noong {y}?', f'Mga pangyayari sa mundo noong {y}'],
            f'Major world events of {y}: {en}.', f'Malalaking pangyayari sa mundo noong {y}: {tl}.', [y, 'world events', 'pangyayari sa mundo'], ['wikipedia'], None, [int(y)])


# ── Wika ──
POS_EN = {'pangngalan': 'noun', 'pang-uri': 'adjective'}


def language() -> None:
    src = ['wikipedia']
    for w, en, tl, ex in G.rows(FL.PHRASALS):
        put('la1b', 'pv_' + slug_of(w), 'define', [f'What does {w} mean?', f'What is the meaning of the phrasal verb {w}?', f'Use {w} in a sentence'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang Tagalog ng {w}?'],
            f'"{G.cap(w)}" is a phrasal verb. It means {en}. Example: "{ex}"', f'Phrasal verb ang "{w}". Sa Tagalog: {tl}. Halimbawa: "{ex}"', [w, 'phrasal verb', tl], src)
    for a, en, tl, ex in G.rows(FL.AFFIXES):
        kind = 'prefix' if a.endswith('-') else 'suffix'
        k_tl = 'unlapi' if kind == 'prefix' else 'hulapi'
        w = a.strip('-')
        put('la1b', f'affix_{w}', 'define', [f'What does the {kind} {a} mean?', f'What is the meaning of the {kind} {w}?', f'Words with the {kind} {w}'],
            [f'Ano ang ibig sabihin ng {kind} na {a}?', f'Mga salitang may {kind} na {w}'],
            f'The {kind} {a} means {en}. Examples: {ex}.', f'Ang {kind} ({k_tl}) na {a} ay nangangahulugang {tl}. Halimbawa: {ex}.', [kind, w, k_tl] + ex.split(', '), src)
    for a, full, en, tl in G.rows(FL.ABBR):
        w = a.replace('.', '')
        put('la1b', 'abbr_' + slug_of(a.replace('.', '')), 'define', [f'What does {w} mean?', f'What does {w} stand for?', f'What is {w}?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang {w}?'],
            f'{a} stands for "{full}": {en}.', f'{a} = "{full}": {tl}.', [a, a.replace('.', ''), full, 'abbreviation', 'daglat'], src)
    entries(FL.LANG)
    for w, en, tl, ex in G.rows(FL.WORDS_EN):
        put('la3b', f'en_{slug_of(w)}', 'define', [f'What does {w} mean?', f'What is the meaning of {w}?', f'What is {w} in Tagalog?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang Tagalog ng {w}?'],
            f'"{G.cap(w)}" means {en}. In Tagalog: {tl}. Example: "{ex}"', f'"{G.cap(w)}" = {tl}. Sa English: {en}. Halimbawa: "{ex}"', [w, tl], src)
    for w, en, pos, ex_tl, ex_en in G.rows(FL.WORDS_TL):
        put('la3b', slug_of(w), 'define', [f'What does {w} mean?', f'What is {w} in English?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang English ng {w}?'],
            f'"{G.cap(w)}" ({POS_EN[pos]}) means {en}. Example: "{ex_tl}" ({ex_en})', f'"{G.cap(w)}" ({pos}) = {en} sa English. Halimbawa: "{ex_tl}" ({ex_en})',
            [w] + [x.strip() for x in en.split(';')], ['kwf'])
    for w, syn, ant in G.rows(FL.SYN_TL):
        put('la3b', f'syn_{w}', 'define', [f'What is a Filipino synonym of {w}?', f'What is the opposite of {w} in Filipino?'],
            [f'Ano ang kasingkahulugan ng {w}?', f'Ano ang kasalungat ng {w}?', f'Ano ang kabaligtaran ng {w}?'],
            f'Words close in meaning to "{w}": {syn}. Its opposite is "{ant}".', f'Kasingkahulugan ng "{w}": {syn}. Kasalungat nito ang "{ant}".',
            [w, 'kasingkahulugan', 'kasalungat', 'synonym', 'antonym'], ['kwf'])


NOTE = 'Generated by tool/knowledge/gen_part2.py. Own words; src = where to verify, not proof that it was read line by line.'


def main() -> None:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    G.PACKS = PACKS
    G.OUT = {p: [] for ps in PACKS.values() for p in ps}
    G.load_taken()
    mine = {v + '.json' for ps in PACKS.values() for v in ps.values()}
    for f in C.SRC.glob('*/*.json'):
        if f.name not in mine and f.parent.name != 'raw':
            TOPICS.update(e['topic'] for e in json.loads(f.read_text(encoding='utf-8'))['entries'])
    entries(S.ENTRIES)
    inventions('sc6b', S.INVENTIONS)
    for slug, name, span, en, tl, kw in G.rows(S.SCIENTISTS):
        person('sc6b', slug, name, span, en, tl, kw, ['wikipedia'])
    history()
    entries(FL.FINANCE)
    language()
    for text in (H.MATH, H.ALGEBRA, H.HEALTH, H.LEGAL, H.STUDY):
        entries(text)
    entries(L3.ENTRIES)
    entries(P3.ENTRIES)
    living(L3.ANIMALS)
    living(L3.PLANTS)
    studies()
    inventions('sc6c', P3.INVENTIONS)
    for slug, name, span, en, tl, kw in G.rows(P3.SCIENTISTS):
        person('sc6c', slug, name, span, en, tl, kw, ['wikipedia'])
    total = 0
    for subject, packs in PACKS.items():
        n = 0
        for p, name in packs.items():
            data = {'pack': name, 'subject': subject, 'cutoff': G.AS_OF, 'note': NOTE, 'entries': G.OUT[p]}
            (C.SRC / subject / f'{name}.json').write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
            n += len(G.OUT[p])
        print(f'{subject:14s} {n:5d}')
        total += n
    print('kabuuan', total)
    print('may kapareho na (laktaw)', len(DUP), DUP)
    print('kulang sa tanong (laktaw)', len(G.SKIPPED), G.SKIPPED)


if __name__ == '__main__':
    main()
