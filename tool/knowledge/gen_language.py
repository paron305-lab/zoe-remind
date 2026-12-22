#!/usr/bin/env python3
"""H6d-7…8 — gumagawa ng Language packs mula sa language_data.py.

    python tool/knowledge/gen_language.py

Lalabas: assets_src/knowledge/language/la1_english.json … la5_writing.json
Hindi ginagalaw ang k1_language.json (ang pilot, may bench).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_knowledge as C  # noqa: E402
import language_data as D  # noqa: E402

PACKS = {'la1': 'la1_english', 'la2': 'la2_filipino', 'la3': 'la3_vocabulary', 'la4': 'la4_idioms', 'la5': 'la5_writing'}
OUT: dict[str, list] = {p: [] for p in PACKS}
TAKEN: dict[str, str] = {}
IDS: set[str] = set()
SKIPPED: list[str] = []
WIKT = ['wikipedia']      # Wiktionary / Wikipedia = CHECK tier
KWF = ['kwf']


# Mga salitang hindi hinahanap (stopword ng KnowledgeDetector) + mga salitang nasa halos lahat ng tanong dito.
# Kapag ito lang ang laman ng isang tanong, sa ibang entry mapupunta ang sagot → tinatanggal ang tanong.
_dart = (C.ROOT / 'lib/ai/knowledge/knowledge_detector.dart').read_text(encoding='utf-8')
STOP = set(re.findall(r"'([^'\s]+)'", _dart.split('static const _stop = {', 1)[1].split('};', 1)[0]))
COMMON = {'tagalog', 'filipino', 'english', 'past', 'tense', 'participle', 'plural', 'form', 'maramihan', 'idiom', 'sawikaing', 'correct', 'mali',
          'aspekto', 'perpektibo', 'conjugate', 'ibig', 'word', 'does'}
# Pandiwa / pangngalang umaagaw ng tanong ng ibang subject (sinukat sa bench).
HOT = {'speed', 'wind', 'light', 'write', 'cost', 'freeze', 'read', 'speed', 'hypothesis', 'thesis', 'species', 'person', 'parenthesis', 'nucleus', 'bacterium'}
USED: set[str] = set()     # salita sa tanong / keywords ng ibang subject (k1): hindi dapat agawin


def useful(q: str) -> bool:
    ws = [w for w in C.norm_q(q).split() if w not in STOP and w not in COMMON and len(w) > 1]
    return bool(ws)


def load_taken() -> None:
    mine = {v + '.json' for v in PACKS.values()}
    for f in C.SRC.glob('*/*.json'):
        if f.name in mine or f.parent.name == 'raw':
            continue
        for e in json.loads(f.read_text(encoding='utf-8'))['entries']:
            if f.name.startswith('k1_') and f.parent.name not in ('language', 'ph_history', 'geography'):
                USED.update(w for t in e['q']['en'] + e['q']['tl'] + e.get('keywords', []) for w in C.norm_q(t).split() if len(w) > 3)
            IDS.add(e['id'])
            for q in e['q'].get('en', []) + e['q'].get('tl', []):
                TAKEN[C.norm_q(q)] = e['id']


def slug(s: str) -> str:
    s = s.lower().replace('ñ', 'n')
    return re.sub(r'[^a-z0-9]+', '_', s.replace("'", '')).strip('_')[:48].strip('_')


def dedup(xs):
    seen, out = set(), []
    for x in xs:
        k = C.norm_q(x)
        if k and k not in seen:
            seen.add(k)
            out.append(x.strip())
    return out


def add(pack, topic, typ, q_en, q_tl, a_en, a_tl, kw, src):
    eid = f'{pack}.{topic}.{typ}'
    if eid in IDS:
        SKIPPED.append(eid + ' (id)')
        return
    q_en = [q for q in dedup(q_en) if C.norm_q(q) not in TAKEN and useful(q)][:4]
    q_tl = [q for q in dedup(q_tl) if C.norm_q(q) not in TAKEN and C.norm_q(q) not in {C.norm_q(x) for x in q_en} and useful(q)][:4]
    if not q_en or not q_tl or len(q_en) + len(q_tl) < 3:
        SKIPPED.append(eid)
        return
    IDS.add(eid)
    for q in q_en + q_tl:
        TAKEN[C.norm_q(q)] = eid
    OUT[pack].append({'id': eid, 'topic': topic, 'type': typ, 'q': {'en': q_en, 'tl': q_tl}, 'a': {'en': a_en, 'tl': a_tl},
                      'keywords': dedup(kw), 'src': src})


def rows(text):
    return [ln.split('|') for ln in text.strip().splitlines()]


# ── LA1 ──
def english() -> None:
    for ln in D.IRREGULAR.strip().splitlines():
        b, p, pp, tl = ln.split(' ', 3)
        if b in HOT:
            SKIPPED.append(f'verb_{b} (gamit na)')
            continue
        same = b == p == pp
        a_en = f'"{b.capitalize()}" is irregular. Past tense: {p}. Past participle: {pp}. Forms: {b} – {p} – {pp}. It means {tl!r} in Tagalog.'.replace("'", '"')
        a_tl = f'Irregular ang "{b}" ({tl}). Past tense: {p}. Past participle: {pp}. Mga anyo: {b} – {p} – {pp}.'
        if same:
            a_en = a_en.replace(' It means', ' All three forms are the same. It means')
            a_tl += ' Magkakapareho ang tatlo.'
        add('la1', f'verb_{b}', 'what', [f'What is the past tense of {b}?', f'What is the past participle of {b}?', f'{b} {p} {pp}' if not same else f'Irregular verb forms of {b}'],
            [f'Ano ang past tense ng {b}?', f'Ano ang past participle ng {b}?'], a_en, a_tl, [b, p, pp, 'past tense'], WIKT)
    for ln in D.PLURALS.strip().splitlines():
        s, pl = ln.split()
        if s in HOT or pl in HOT:
            SKIPPED.append(f'plural_{s} (gamit na)')
            continue
        same = s == pl
        add('la1', f'plural_{slug(s)}', 'what', [f'What is the plural of {s}?', f'What is the plural form of {s}?'],
            [f'Ano ang plural ng {s}?', f'Ano ang maramihan ng {s}?'],
            f'The plural of "{s}" is "{pl}".' + (' The word does not change: one ' + s + ', two ' + pl + '.' if same else f' Example: one {s}, two {pl}.' if s != 'datum' else ' In everyday use "data" is often treated as singular.'),
            f'Ang plural ng "{s}" ay "{pl}".' + (' Hindi nagbabago ang salita.' if same else f' Halimbawa: one {s}, two {pl}.' if s != 'datum' else ' Sa karaniwang gamit, madalas ituring na isahan ang "data".'),
            [s, pl, 'plural', 'maramihan'], WIKT)
    for a, b, en, tl in rows(D.CONFUSE):
        add('la1', f'{slug(a)}_{slug(b)}', 'compare', [f'What is the difference between {a} and {b}?', f'{a.capitalize()} or {b}?', f'When do you use {a} and {b}?'],
            [f'Ano ang pagkakaiba ng {a} at {b}?', f'{a.capitalize()} ba o {b}?'], en, tl, [a, b, 'confusing words'], WIKT)
    for bad, good, en, tl in rows(D.ERRORS):
        add('la1', 'error_' + slug(bad)[:38].strip('_'), 'what', [f'Is it correct to say "{bad}"?', f'{bad.capitalize()} or {good}?'],
            [f'Mali ba ang "{bad}" sa English?', f'{good.capitalize()} ba o {bad}?'],
            f'Say "{good}", not "{bad}". {en}', f'"{good[:1].upper() + good[1:]}" ang tama, hindi "{bad}". {tl}', [good, bad, 'common mistakes', 'karaniwang mali'], WIKT)


# ── LA2: aspekto ng pandiwa ──
VOW = 'aeiou'


def onset(w):
    return ('ng' if w.startswith('ng') else '' if w[0] in VOW else w[0])


def redup(w):
    """Unang katinig + unang patinig (KP), hal. basa → ba · alis → a · kuwento → ku."""
    return onset(w) + next(c for c in w if c in VOW)


def infix(w, x):
    o = onset(w)
    return o + x + w[len(o):]


def in_perf(w):
    if w[0] in 'lrwy':
        return 'ni' + w
    return infix(w, 'in')


def conjugate(root, kind, inf):
    hy = '-' if root[0] in VOW else ''
    if root == 'dating':       # d → r sa pagitan ng patinig
        return 'dumating', 'dumarating', 'darating'
    if kind == 'um':
        return inf, infix(redup(root) + root, 'um'), redup(root) + root
    if kind in ('mag', 'ma'):
        stem = inf[len(kind):].lstrip('-')
        pre = {'mag': 'nag', 'ma': 'na'}[kind]
        h = hy if kind == 'mag' else ''
        return pre + h + stem, pre + h + redup(stem) + stem, kind + h + redup(stem) + stem
    if kind == 'in':
        # perpektibo mula sa ugat; kontemplatibo mula sa pawatas (bibilhin, kukunin)
        perf = {'gawa': 'ginawa', 'kuha': 'kinuha', 'bili': 'binili', 'sabi': 'sinabi'}.get(root, in_perf(root))
        return perf, in_perf(redup(root) + root), redup(root) + inf
    if kind == 'i':
        return 'i' + in_perf(root), 'i' + in_perf(redup(root) + root), 'i' + redup(root) + root
    if kind == 'an':
        return in_perf(inf), in_perf(redup(root) + inf), redup(root) + inf
    raise ValueError(kind)


def filipino_verbs() -> None:
    focus = {'um': ('actor focus, -um-', 'pokus sa tagaganap, -um-'), 'mag': ('actor focus, mag-', 'pokus sa tagaganap, mag-'),
             'ma': ('ma- verb', 'pandiwang ma-'), 'in': ('object focus, -in', 'pokus sa layon, -in'), 'i': ('object focus, i-', 'pokus sa layon, i-'),
             'an': ('-an verb', 'pandiwang -an')}
    for root, kind, inf, en in rows(D.TL_VERBS):
        perf, imp, cont = conjugate(root, kind, inf)
        f_en, f_tl = focus[kind]
        add('la2', f'aspekto_{slug(inf)}', 'what', [f'How do you conjugate {inf} in Tagalog?', f'What does {inf} mean in English?', f'What is the past tense of {inf}?'],
            [f'Ano ang aspekto ng {inf}?', f'Ano ang perpektibo ng {inf}?', f'Ano ang English ng {inf}?'],
            f'"{inf.capitalize()}" means "{en}" (root {root}; {f_en}). Completed: {perf}. Ongoing: {imp}. Not yet begun: {cont}.',
            f'"{inf.capitalize()}" = {en} (ugat: {root}; {f_tl}). Perpektibo: {perf}. Imperpektibo: {imp}. Kontemplatibo: {cont}.',
            [inf, perf, imp, cont, 'aspekto'], KWF)


# ── LA3 ──
POS_EN = {'pangngalan': 'noun', 'pang-uri': 'adjective', 'pang-abay': 'adverb'}


def vocabulary() -> None:
    for w, en, pos, ex_tl, ex_en in rows(D.VOCAB):
        first = re.split(r'[;(]', en)[0].strip()
        if w in USED:
            SKIPPED.append(f'{w} (gamit na)')
            continue
        add('la3', slug(w), 'define', [f'What does {w} mean?', f'What is {w} in English?', f'What is {first} in Tagalog?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang English ng {w}?', f'Ano ang Tagalog ng {first}?'],
            f'"{w.capitalize()}" ({POS_EN[pos]}) means {en}. Example: "{ex_tl}" ({ex_en})',
            f'"{w.capitalize()}" ({pos}) = {en} sa English. Halimbawa: "{ex_tl}" ({ex_en})', [w] + [x.strip() for x in en.split(';')], KWF)
    for w, en, tl, ex in rows(D.ENGLISH_WORDS):
        add('la3', f'en_{slug(w)}', 'define', [f'What does {w} mean?', f'What is the meaning of {w}?', f'What is {w} in Tagalog?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang Tagalog ng {w}?'],
            f'"{w.capitalize()}" means {en}. In Tagalog: {tl}. Example: "{ex}"', f'"{w.capitalize()}" = {tl}. Sa English: {en}. Halimbawa: "{ex}"', [w, tl], WIKT)


# ── LA4 ──
def idioms() -> None:
    for w, en, tl in rows(D.SAWIKAIN):
        add('la4', slug(w), 'define', [f'What does {w} mean?', f'What is the meaning of the Filipino idiom {w}?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang kahulugan ng sawikaing {w}?'],
            f'"{w.capitalize()}" is a Filipino idiom. It means: {en}.', f'Sawikain ang "{w}". Kahulugan: {tl}.', [w, 'sawikain', 'idyoma'], KWF)
    for w, en, tl in rows(D.SALAWIKAIN):
        add('la4', 'sal_' + slug(w)[:40].strip('_'), 'define', [f'What does "{w}" mean?', f'Meaning of the proverb {w}'],
            [f'Ano ang ibig sabihin ng "{w}"?', f'Ano ang aral ng salawikaing {w}?'],
            f'"{w}" is a Filipino proverb. Meaning: {en}', f'Salawikain ang "{w}". Kahulugan: {tl}', [w, 'salawikain', 'proverb'], KWF)
    for w, ans, en in rows(D.BUGTONG):
        add('la4', 'bug_' + slug(w)[:40].strip('_'), 'what', [f'What is the answer to the riddle "{w}"?', f'Filipino riddle: {w}'],
            [f'Ano ang sagot sa bugtong na "{w}"?', f'{w}, ano ako?'], f'The answer to this Filipino riddle is {ans} ({en}).', f'Ang sagot sa bugtong ay {ans}.', [w, ans, 'bugtong', 'riddle'], KWF)
    for w, en, tl in rows(D.EN_IDIOMS):
        add('la4', 'en_' + slug(w), 'define', [f'What does {w} mean?', f'What is the meaning of the idiom {w}?'],
            [f'Ano ang ibig sabihin ng {w}?', f'Ano ang Tagalog ng {w}?'],
            f'"{w.capitalize()}" is an English idiom. It means: {en}.', f'English idiom ang "{w}". Ibig sabihin: {tl}.', [w, 'English idiom'], WIKT)


def topics() -> None:
    for pack, s, typ, qe, qt, en, tl, kw in rows(D.TOPICS):
        src = KWF if pack == 'la2' else (['kwf', 'wikipedia'] if s in ('philippine_languages', 'poem_tula', 'panitikan_uri') else WIKT)
        add(pack, s, typ, qe.split(' ; '), qt.split(' ; '), en, tl, kw.split(';'), src)


def main() -> None:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    load_taken()
    topics()
    english()
    filipino_verbs()
    vocabulary()
    idioms()
    for p, name in PACKS.items():
        data = {'pack': name, 'subject': 'language', 'cutoff': '2026-12',
                'note': 'H6d-7…8 — generated by tool/knowledge/gen_language.py from language_data.py. Own words and own examples; proverbs and riddles are traditional.',
                'entries': OUT[p]}
        (C.SRC / 'language' / f'{name}.json').write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
        print(f'{name:16s} {len(OUT[p]):5d}')
    print('kabuuan', sum(map(len, OUT.values())), '· laktaw', len(SKIPPED), SKIPPED)


if __name__ == '__main__':
    main()
