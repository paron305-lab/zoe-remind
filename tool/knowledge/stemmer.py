"""Zoe Knowledge — Python port ng lib/rag/stemmer.dart (+ en_stemmer + tl_stemmer).

Kailangang PAREHO ang resulta sa Dart, kasi ang ugat ay naka-index sa
zoe_knowledge.db (column `s`) at ang Dart (KnowledgeSearch) ang naghahanap ng
ugat ng tanong. Binabantayan ng test/knowledge/knowledge_db_test.dart:
bawat token sa db → Dart Stemmer.stem(token) == ugat dito.

Kapag binago ang lib/rag/*stemmer.dart → baguhin din ito (at itaas ang VERSION).
"""
from __future__ import annotations

import re

VERSION = 1  # = Stemmer.version (Dart)

# ───────────────────────────── EnStemmer ─────────────────────────────

EN_IRREGULAR = {
    'am': 'be', 'is': 'be', 'are': 'be', 'was': 'be', 'were': 'be', 'been': 'be', 'being': 'be',
    'did': 'do', 'does': 'do', 'doing': 'do', 'done': 'do',
    'has': 'have', 'had': 'have', 'having': 'have',
    'bought': 'buy', 'brought': 'bring', 'paid': 'pay', 'went': 'go', 'gone': 'go',
    'going': 'go', 'goes': 'go', 'eaten': 'eat', 'eating': 'eat', 'kept': 'keep',
    'left': 'leave', 'took': 'take', 'taken': 'take', 'gave': 'give', 'given': 'give',
    'made': 'make', 'sent': 'send', 'met': 'meet', 'told': 'tell', 'said': 'say',
    'found': 'find', 'lost': 'lose', 'sold': 'sell', 'wrote': 'write', 'written': 'write',
    'got': 'get', 'gotten': 'get', 'saw': 'see', 'seen': 'see', 'came': 'come', 'ran': 'run',
    'sat': 'sit', 'stood': 'stand', 'spent': 'spend', 'built': 'build', 'felt': 'feel',
    'held': 'hold', 'heard': 'hear', 'knew': 'know', 'known': 'know', 'meant': 'mean',
    'slept': 'sleep', 'thought': 'think', 'taught': 'teach', 'caught': 'catch',
    'fought': 'fight', 'drove': 'drive', 'driven': 'drive', 'rode': 'ride', 'ridden': 'ride',
    'flew': 'fly', 'flown': 'fly', 'drank': 'drink', 'drunk': 'drink', 'began': 'begin',
    'begun': 'begin', 'broke': 'break', 'broken': 'break', 'chose': 'choose',
    'chosen': 'choose', 'forgot': 'forget', 'forgotten': 'forget', 'wore': 'wear',
    'worn': 'wear', 'woke': 'wake', 'woken': 'wake', 'swam': 'swim', 'threw': 'throw',
    'thrown': 'throw', 'grew': 'grow', 'grown': 'grow', 'fell': 'fall', 'fallen': 'fall',
    'hid': 'hide', 'hidden': 'hide', 'led': 'lead', 'lent': 'lend', 'laid': 'lay',
    'shot': 'shoot', 'understood': 'understand', 'won': 'win', 'fed': 'feed', 'dug': 'dig',
    'stuck': 'stick', 'spoke': 'speak', 'spoken': 'speak', 'stole': 'steal',
    'stolen': 'steal', 'blew': 'blow', 'blown': 'blow', 'drew': 'draw', 'drawn': 'draw',
    'froze': 'freeze', 'frozen': 'freeze', 'shook': 'shake', 'paying': 'pay',
    'using': 'use', 'used': 'use', 'died': 'die', 'dying': 'die', 'lying': 'lie',
    'tied': 'tie', 'lied': 'lie', 'bitten': 'bite', 'hung': 'hang', 'sought': 'seek',
    'borne': 'bear', 'forgave': 'forgive', 'forgiven': 'forgive', 'mistook': 'mistake',
    'withdrew': 'withdraw', 'overslept': 'oversleep', 'rang': 'ring', 'rung': 'ring',
    'children': 'child', 'women': 'woman', 'feet': 'foot', 'teeth': 'tooth',
    'mice': 'mouse', 'wives': 'wife', 'knives': 'knife', 'lives': 'life', 'people': 'person',
    'movies': 'movie', 'cookies': 'cookie', 'calories': 'calorie', 'selfies': 'selfie',
    'hoodies': 'hoodie', 'brownies': 'brownie', 'zombies': 'zombie', 'pies': 'pie',
}

EN_KEEP = {
    'news', 'series', 'species', 'lens', 'physics', 'mathematics', 'always', 'perhaps',
    'thus', 'plus', 'yes', 'this', 'chaos', 'christmas', 'diabetes', 'herpes', 'rabies',
    'morning', 'evening', 'meeting', 'building', 'wedding', 'ceiling', 'thing', 'nothing',
    'something', 'anything', 'everything', 'king', 'ring', 'sing', 'bring', 'spring',
    'string', 'sibling', 'darling', 'during', 'ping', 'wing', 'swing', 'sling', 'pudding',
    'earring', 'icing', 'awning', 'clothing', 'lightning', 'boring',
    'need', 'feed', 'seed', 'speed', 'bleed', 'breed', 'weed', 'indeed', 'hundred',
    'sacred', 'naked', 'wicked', 'beloved', 'kindred', 'shed', 'sled', 'bed', 'red', 'wed',
}

_VOWELS = 'aeiou'
_KEEP_DOUBLE = 'lsz'


def _is_vowel(c: str) -> bool:
    return c in _VOWELS


def _vowel_count(s: str) -> int:
    return sum(1 for c in s if c in _VOWELS)


def en_stem(w: str) -> str:
    irr = EN_IRREGULAR.get(w)
    if irr is not None:
        return irr
    if len(w) < 4 or w in EN_KEEP:
        return w
    if len(w) >= 5 and w.endswith('ies'):
        return w[:-3] + 'y'
    if w.endswith('sses'):
        return w[:-2]
    if len(w) >= 5 and (w.endswith('xes') or w.endswith('ches') or w.endswith('shes') or w.endswith('zzes')):
        return w[:-2]
    if w.endswith('s'):
        before = w[-2]
        if before == 'e' or before == 'y' or (not _is_vowel(before) and before != 's'):
            return w[:-1]
        return w
    if len(w) >= 5 and w.endswith('ing'):
        s = _fix_end(w[:-3])
        if s is not None:
            return s
        return w
    if len(w) >= 5 and w.endswith('ed') and not w.endswith('eed'):
        s = w[:-2]
        if s.endswith('i'):
            return s[:-1] + 'y'
        fixed = _fix_end(s)
        if fixed is not None:
            return fixed
    return w


def _fix_end(s: str) -> str | None:
    if len(s) < 2 or _vowel_count(s) == 0:
        return None
    last = s[-1]
    if len(s) >= 3 and last == s[-2] and not _is_vowel(last) and last not in _KEEP_DOUBLE:
        return s[:-1]
    if (3 <= len(s) <= 4 and _vowel_count(s) == 1 and not _is_vowel(last) and last not in 'wxy'
            and _is_vowel(s[-2]) and not _is_vowel(s[-3])):
        return s + 'e'
    return s if len(s) >= 3 else None


# ───────────────────────────── TlStemmer ─────────────────────────────

TL_MIN = 5

TL_KEEP = {
    'mama', 'papa', 'nanay', 'tatay', 'bahay', 'kotse', 'ingat', 'magkano', 'kanino',
    'ngayon', 'kailan', 'paano', 'nasaan', 'mayroon', 'marami', 'maynilad', 'pamilya',
    'magulang', 'kapatid', 'pangalan', 'umaga', 'tanghali', 'hapon', 'gabi', 'linggo',
    'sinigang', 'tinapay', 'pinoy', 'pinay', 'minsan', 'palengke', 'pasko', 'papaya',
    'pagkain', 'paborito',
    'pahina',
}

TL_ROOTS = {
    'kunin': 'kuha', 'kunan': 'kuha', 'kukunin': 'kuha', 'tingnan': 'tingin',
    'gawin': 'gawa', 'gagawin': 'gawa', 'sundin': 'sunod', 'sundan': 'sunod',
    'inumin': 'inom', 'iinumin': 'inom', 'lagyan': 'lagay', 'darating': 'dating',
    'dumarating': 'dating', 'nanghiram': 'hiram', 'manghiram': 'hiram',
}

TL_SYNCOPE = {
    'bilh': 'bili', 'labh': 'laba', 'dalh': 'dala', 'lagy': 'lagay', 'sund': 'sunod',
    'tingn': 'tingin', 'kun': 'kuha', 'gaw': 'gawa', 'hingh': 'hingi', 'sakh': 'saka',
}

TL_INFIX_LIKE = [
    'linis', 'linaw', 'sinag', 'tinig', 'kinis', 'dinig', 'sinok', 'hinog', 'tinik',
    'sinop', 'pinta', 'kumot', 'humba',
]

TL_PREFIXES = [
    'nakapag', 'makapag', 'nakipag', 'makipag', 'pinaka', 'ipinag', 'nakaka',
    'ipina', 'pinag', 'nagpa', 'magpa', 'napag',
    'naka', 'maka', 'pina', 'napa', 'ipag', 'nang', 'mang', 'pang', 'magka', 'nagka',
    'nag', 'mag', 'pag', 'ipa', 'ika', 'ini',
    'na', 'ma', 'ni', 'pa', 'in', 'um', 'i',
]

TL_SECOND = ['pag', 'pa', 'ka']

TL_BARE_AFFIXES = {
    'nag', 'mag', 'pag', 'naka', 'maka', 'nakapag', 'makapag', 'nakipag', 'makipag',
    'pina', 'pinag', 'ipina', 'ipinag', 'nagpa', 'magpa', 'napa', 'napag', 'ipa', 'ipag',
    'ika', 'mang', 'pang', 'ma', 'ka', 'um', 'pinaka', 'nakaka', 'magka', 'nagka',
    'naki', 'maki', 'mala', 'magsi', 'nagsi',
}

TL_NATIVE_ING = {
    'galing', 'magaling', 'dating', 'huling', 'sariling', 'maling', 'laging', 'sining',
    'hiling', 'daing', 'aling', 'iling', 'tuling', 'kuting', 'gising', 'bating', 'pating',
    'piling', 'baling', 'saling', 'tiling', 'kaling', 'kaibiging', 'nating', 'ating',
    'aking', 'sinding', 'bitling', 'puting', 'iting', 'tuwing', 'kasing', 'duling',
}

TL_CLUSTERS = {
    'bl', 'br', 'dr', 'dy', 'gr', 'gl', 'kl', 'kr', 'pl', 'pr', 'tr', 'ts', 'sh', 'ch',
    'st', 'sp', 'sk', 'sw', 'sm', 'sn', 'sl', 'ng', 'ny', 'ky', 'by', 'py', 'ty', 'sy',
    'fl', 'fr', 'th', 'wh',
}

_FOREIGN = 'cfjqvxz'


def _has_foreign(s: str) -> bool:
    return any(c in _FOREIGN for c in s)


def _valid_start(s: str) -> bool:
    if len(s) < 2:
        return False
    return _is_vowel(s[0]) or _is_vowel(s[1]) or s[:2] in TL_CLUSTERS


def _prefix_ok(p: str, rest: str) -> bool:
    if not _valid_start(rest):
        return False
    nxt = rest[0]
    if p in ('in', 'um'):
        return _is_vowel(nxt) and len(rest) >= 4 and _vowel_count(rest) >= 2
    if not _is_vowel(p[-1]) and _is_vowel(nxt):
        return False
    if p == 'i' and _is_vowel(nxt):
        return False
    if len(p) <= 2 or p == 'ini':
        return len(rest) >= 4 and _vowel_count(rest) >= 2
    if p.endswith('ng'):
        return len(rest) >= 3 and _vowel_count(rest) >= 2
    return len(rest) >= 3 and _vowel_count(rest) >= 1


def _strip_prefix(f: str, lst: list[str]) -> str | None:
    for p in lst:
        if len(f) <= len(p) or not f.startswith(p):
            continue
        rest = f[len(p):]
        if _prefix_ok(p, rest):
            return rest
    return None


def _fix_root(root: str) -> str:
    r = root
    i = len(r) - 1
    while i >= 0 and not _is_vowel(r[i]):
        i -= 1
    if i >= 0 and r[i] == 'u':
        r = r[:i] + 'o' + r[i + 1:]
    if len(r) >= 2 and r.endswith('r') and _is_vowel(r[-2]):
        r = r[:-1] + 'd'
    return r


def tl_stem(w: str) -> str:
    if len(w) < TL_MIN or w in TL_KEEP:
        return w
    known = TL_ROOTS.get(w)
    if known is not None:
        return known
    f = w
    first = _strip_prefix(f, TL_PREFIXES)
    if first is not None:
        used = f[:len(f) - len(first)]
        f = first
        second = _strip_prefix(f, [p for p in TL_SECOND if used.endswith(p)])
        if second is not None:
            f = second
    r1 = TL_ROOTS.get(f)
    if r1 is not None:
        return r1
    if not _has_foreign(f):
        # gitlapi -um- / -in-
        if (len(f) >= TL_MIN and not any(f.startswith(x) for x in TL_INFIX_LIKE)
                and not _is_vowel(f[0]) and (f.startswith('um', 1) or f.startswith('in', 1))
                and _is_vowel(f[3])):
            rest = f[0] + f[3:]
            if len(rest) >= 4 and _vowel_count(rest) >= 2:
                f = rest
        # ulit ng pantig
        if len(f) >= TL_MIN:
            rest = None
            if _is_vowel(f[0]) and f[1] == f[0]:
                rest = f[1:]
            elif not _is_vowel(f[0]) and _is_vowel(f[1]) and f.startswith(f[0:2], 2):
                rest = f[2:]
            if rest is not None and len(rest) >= 4 and _vowel_count(rest) >= 2:
                f = rest
        r2 = TL_ROOTS.get(f)
        if r2 is not None:
            return r2
        # hulapi
        if len(f) >= TL_MIN:
            for sfx in ('han', 'hin', 'an', 'in'):
                if not f.endswith(sfx):
                    continue
                r = f[:len(f) - len(sfx)]
                r = TL_SYNCOPE.get(r, r)
                if len(r) < 3 or _vowel_count(r) < 2:
                    continue
                f = _fix_root(r)
                break
    return TL_ROOTS.get(f, f)


# ───────────────────────────── Stemmer ─────────────────────────────

_DIGIT = re.compile(r'\d')


def stem(t: str) -> str:
    """Ugat ng token (maliit na titik, walang tuldik). = Stemmer.stem (Dart)."""
    if len(t) < 2 or _DIGIT.search(t):
        return t
    irr = EN_IRREGULAR.get(t)
    if irr is not None:
        return irr
    if len(t) < 4:
        return t
    tl = tl_stem(t)
    if tl != t:
        irr2 = EN_IRREGULAR.get(tl)
        if irr2 is not None:
            return irr2
    if tl in TL_NATIVE_ING or tl in TL_KEEP:
        return tl
    en = en_stem(tl)
    return en if len(en) >= 2 else tl


def is_bare_affix(token: str) -> bool:
    return token in TL_BARE_AFFIXES


# ───────────────────────────── tokens ─────────────────────────────

_FOLDS = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
    'ç': 'c',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ñ': 'n',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ý': 'y', 'ÿ': 'y',
}
_SPLIT = re.compile(r'[^\w]+|_+', re.UNICODE)


def fold(text: str) -> str:
    """= QueryTerms.fold: maliit na titik + walang tuldik (Latin lang)."""
    return ''.join(_FOLDS.get(c, c) for c in text.lower())


def tokens(text: str) -> list[str]:
    """= QueryTerms.tokens: letra / numero lang, walang tuldik."""
    return [t for t in _SPLIT.split(fold(text)) if t]


def write_fixture(out_path: str | None = None) -> int:
    """Lahat ng token ng assets_src/knowledge → {token: ugat} para sa
    test/knowledge/knowledge_db_test.dart (Dart Stemmer == Python)."""
    import json
    from pathlib import Path
    root = Path(__file__).resolve().parents[2]
    out = Path(out_path) if out_path else root / 'test' / 'knowledge' / 'stem_fixture.json'
    seen: dict[str, str] = {}
    for path in sorted((root / 'assets_src' / 'knowledge').glob('*/*.json')):
        if path.parent.name == 'raw':
            continue
        with open(path, encoding='utf-8') as f:
            data = json.load(f)
        for e in data.get('entries', []):
            q = e.get('q', {})
            parts = list(q.get('en', [])) + list(q.get('tl', [])) + list(e.get('keywords', []))
            parts.append(e.get('topic', ''))
            for key in ('a', 'more'):
                block = e.get(key) or {}
                parts += [block.get('en', ''), block.get('tl', '')]
            for p in parts:
                for t in tokens(p):
                    if t not in seen:
                        seen[t] = stem(t)
    with open(out, 'w', encoding='utf-8') as f:
        json.dump({'version': VERSION, 'stems': dict(sorted(seen.items()))}, f, ensure_ascii=False, indent=0)
        f.write('\n')
    return len(seen)


if __name__ == '__main__':
    import sys
    if '--fixture' in sys.argv:
        print(f'stem_fixture.json: {write_fixture()} tokens')
    else:
        print('Gamit: python tool/knowledge/stemmer.py --fixture')