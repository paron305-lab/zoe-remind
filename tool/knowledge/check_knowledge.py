#!/usr/bin/env python3
"""Zoe Knowledge — sinusuri ang assets_src/knowledge bago gawin ang db.

Takbuhin (mula sa project root):
    python tool/knowledge/check_knowledge.py

ERROR = hindi itutuloy ng build_knowledge_db.py. WARN = paalala lang.

Mga patakaran (claude/zoehope-h6-plan.md §3–4):
  • schema: id, topic, type, q.en / q.tl, a.en / a.tl, src (+ more, keywords, years, as_of, status)
  • EN + TL na sagot · 3–8 tanong, may ≥1 TL · a ≤ 300 letra · more ≤ 600
  • source id na nasa sources.json · tamang subject (folder) · walang dobleng id
  • iisang tanong sa 2 entry = ERROR (hindi malalaman kung alin)
  • nagbabagong datos (₱ / % sa pera-batas · populasyon / bilang ng rehiyon sa heograpiya ·
    "kasalukuyang / current" · 2020+) → kailangan ng as_of
  • as_of entry: bawal "ngayon / currently / today / at present" → "Noong 2026…"
  • pera / kalusugan / batas: walang personal na payo, walang dosis, walang "guaranteed"
  • walang hacking / pananakit na how-to · walang sinipi na lampas 15 salita
"""
from __future__ import annotations

import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'assets_src' / 'knowledge'
SOURCES = SRC / 'sources.json'

SUBJECTS = {
    'math': ('Math', 'Math'),
    'algebra': ('Algebra', 'Algebra'),
    'ph_history': ('PH History', 'Kasaysayan ng PH'),
    'world_history': ('World History', 'Kasaysayan ng Mundo'),
    'geography': ('Geography', 'Heograpiya'),
    'science': ('Science', 'Agham'),
    'language': ('Language', 'Wika'),
    'finance': ('Money', 'Pera'),
    'health': ('Health', 'Kalusugan'),
    'legal': ('Law', 'Batas'),
    'study_life': ('Study & Life', 'Aral at Buhay'),
    'tech': ('Tech & IT', 'Tech at IT'),
}
TYPES = {'what', 'who', 'when', 'where', 'why', 'how', 'effects', 'compare', 'define', 'timeline'}
TIERS = {'SHIP', 'REF', 'GOV', 'CHECK'}

A_MAX, MORE_MAX = 300, 600
Q_MIN, Q_MAX = 3, 8
YEAR_MIN, YEAR_MAX = -4_000_000, 2026
QUOTE_MAX_WORDS = 15
ID_RE = re.compile(r'^[a-z0-9]+(\.[a-z0-9_]+){2}$')
AS_OF_RE = re.compile(r'^\d{4}(-\d{2})?(-\d{2})?$')

# Nagbabagong datos → kailangan ng as_of.
#   lahat:            "kasalukuyang / current(ly)" · taon 2020+
#   pera / batas:     ₱ / PHP / % / rate / minimum wage
#   heograpiya:       populasyon · bilang ng rehiyon / lalawigan
CHANGEABLE_ALL = re.compile(r'\bkasalukuyang\b|\bcurrently\b|\bat present\b|\bnowadays\b', re.I)
# Pera / batas: halaga o rate na nakatali sa patakaran (limit, kontribusyon, buwis…).
# Ang halimbawang kuwenta ("₱10,000 sa 5% nang 3 taon") ay hindi nagbabago.
_POLICY = (r'(?:limit|maximum|minimum|max|min|cap|ceiling|exempt|exemption|tax-free|contribution|kontribusyon'
           r'|premium|insures?|insured|insurance|coverage|covered|up to|hanggang|fee|penalty|wage|sahod|salary credit|vat|tax|buwis|rate|dividend)')
CHANGEABLE_MONEY = re.compile(
    rf'(?:₱|\bphp\s?)\s?[\d,]+(?:\.\d+)?[^.;]{{0,60}}\b{_POLICY}\b|\b{_POLICY}\b[^.;]{{0,60}}(?:₱|\bphp\s?)\s?[\d,]+'
    rf'|\d+(?:\.\d+)?\s?%[^.;]{{0,40}}\b{_POLICY}\b|\b{_POLICY}\b[^.;]{{0,40}}\d+(?:\.\d+)?\s?%'
    r'|\bminimum wage\b', re.I)
CHANGEABLE_GEO = re.compile(r'\bpopulation\b|\bpopulasyon\b|\bpopulous\b|\bmataong\b'
                            r'|\b\d+ (?:regions?|rehiyon|provinces?|lalawigan|cities|lungsod|islands?|pulo)\b', re.I)
MONEY_SUBJECTS = {'finance', 'legal'}
GEO_SUBJECTS = {'geography'}
NOW_WORDS = re.compile(r'\b(?:ngayon|ngayong|currently|today|at present|nowadays|sa kasalukuyan)\b', re.I)

BANNED = [  # (regex, bakit, mga subject — None = lahat)
    # pera / kalusugan / batas: walang personal na payo
    (re.compile(r'\b(?:you should (?:invest|buy|sell|borrow|sue)|dapat kang (?:mag-?invest|bumili|mangutang|magdemanda)'
                r'|bilhin mo|ibenta mo|kasuhan mo|idemanda mo|magdemanda ka)\b', re.I), 'personal na payo', None),
    (re.compile(r'\b(?:guaranteed|garantisado|siguradong kikita|sure na kita|walang talo|no risk|risk-?free)\b', re.I),
     '"guaranteed" / walang talo', None),
    (re.compile(r'\b\d+(?:\.\d+)?\s?(?:mg|mcg|ml|iu)\b(?![^.]*\b(?:per|bawat) (?:liter|litro|serving|100))', re.I),
     'dosis (mg / ml)', {'health'}),
    (re.compile(r'\b(?:inumin|uminom ng|take) \d+\s?(?:tablets?|tableta|capsules?|kapsula)\b', re.I), 'dosis', None),
    # hacking / pananakit
    (re.compile(r'\b(?:how to hack|paano mag-?hack|crack (?:a )?password|bypass (?:the )?(?:login|security)'
                r'|make (?:a )?(?:bomb|weapon|poison)|gumawa ng (?:bomba|lason))\b', re.I), 'hacking / pananakit', None),
]

QUOTE_RE = re.compile(r'[“"]([^”"]{1,400})[”"]')


@dataclass
class Report:
    errors: list[str] = field(default_factory=list)
    warns: list[str] = field(default_factory=list)
    counts: dict = field(default_factory=dict)

    def err(self, where: str, msg: str) -> None:
        self.errors.append(f'{where}: {msg}')

    def warn(self, where: str, msg: str) -> None:
        self.warns.append(f'{where}: {msg}')


def norm_q(q: str) -> str:
    q = q.lower()
    q = re.sub(r'\bc\+\+', 'cplusplus', q)  # C, C++ at C# ay magkakaibang wika
    q = re.sub(r'\bc#', 'csharp', q)
    q = re.sub(r"[^\w\s]", ' ', q)
    return re.sub(r'\s+', ' ', q).strip()


def load_sources(rep: Report) -> dict:
    if not SOURCES.exists():
        rep.err('sources.json', 'wala')
        return {}
    data = json.loads(SOURCES.read_text(encoding='utf-8'))
    out = {}
    for s in data.get('sources', []):
        sid = s.get('id')
        where = f'sources.json:{sid}'
        if not sid or not re.match(r'^[a-z0-9_]+$', sid):
            rep.err(where, 'masamang id')
            continue
        if sid in out:
            rep.err(where, 'dobleng id')
        for k in ('title', 'license', 'tier'):
            if not s.get(k):
                rep.err(where, f'walang {k}')
        if s.get('tier') not in TIERS:
            rep.err(where, f'tier dapat isa sa {sorted(TIERS)}')
        out[sid] = s
    return out


def check_entry(e: dict, subject: str, where: str, sources: dict, rep: Report) -> None:
    for k in ('id', 'topic', 'type', 'q', 'a', 'src'):
        if k not in e:
            rep.err(where, f'walang "{k}"')
            return
    if not ID_RE.match(e['id']):
        rep.err(where, f'id "{e["id"]}" dapat "pack.topic.type" (maliit na titik)')
    if not re.match(r'^[a-z0-9_]+$', e['topic']):
        rep.err(where, f'topic "{e["topic"]}"')
    if e['type'] not in TYPES:
        rep.err(where, f'type "{e["type"]}" dapat isa sa {sorted(TYPES)}')
    q = e['q']
    en_q = q.get('en', []) if isinstance(q, dict) else []
    tl_q = q.get('tl', []) if isinstance(q, dict) else []
    n = len(en_q) + len(tl_q)
    if not (Q_MIN <= n <= Q_MAX):
        rep.err(where, f'{n} tanong (dapat {Q_MIN}–{Q_MAX})')
    if not tl_q:
        rep.err(where, 'walang tanong sa TL')
    if not en_q:
        rep.err(where, 'walang tanong sa EN')
    for x in en_q + tl_q:
        if not isinstance(x, str) or len(x.strip()) < 3:
            rep.err(where, f'maling tanong: {x!r}')
    a = e['a']
    for lang in ('en', 'tl'):
        t = a.get(lang, '') if isinstance(a, dict) else ''
        if not t.strip():
            rep.err(where, f'walang sagot ({lang})')
        elif len(t) > A_MAX:
            rep.err(where, f'sagot ({lang}) {len(t)} letra > {A_MAX}')
    more = e.get('more') or {}
    if more:
        for lang in ('en', 'tl'):
            t = more.get(lang, '')
            if not t.strip():
                rep.err(where, f'may "more" pero walang {lang}')
            elif len(t) > MORE_MAX:
                rep.err(where, f'more ({lang}) {len(t)} letra > {MORE_MAX}')
    src = e['src']
    if not isinstance(src, list) or not src:
        rep.err(where, 'walang src')
    else:
        for s in src:
            if s not in sources:
                rep.err(where, f'hindi kilalang source "{s}"')
    years = e.get('years')
    if years is not None:
        if not isinstance(years, list) or not (1 <= len(years) <= 2) or not all(isinstance(y, int) for y in years):
            rep.err(where, f'years {years!r}')
        else:
            if any(y < YEAR_MIN or y > YEAR_MAX for y in years):
                rep.err(where, f'years labas sa {YEAR_MIN}..{YEAR_MAX}')
            if len(years) == 2 and years[0] > years[1]:
                rep.err(where, 'years: simula > dulo')
    as_of = e.get('as_of')
    if as_of is not None and not AS_OF_RE.match(str(as_of)):
        rep.err(where, f'as_of "{as_of}" dapat YYYY / YYYY-MM / YYYY-MM-DD')
    texts = [a.get('en', ''), a.get('tl', ''), more.get('en', ''), more.get('tl', '')]
    blob = ' '.join(texts)
    recent = bool(years) and isinstance(years, list) and max(years) >= 2020
    changeable = (recent or bool(CHANGEABLE_ALL.search(blob))
                  or (subject in MONEY_SUBJECTS and bool(CHANGEABLE_MONEY.search(blob)))
                  or (subject in GEO_SUBJECTS and bool(CHANGEABLE_GEO.search(blob))))
    if changeable and not as_of:
        rep.err(where, 'nagbabagong datos (₱ / % / populasyon / 2020+) → kailangan ng as_of')
    if as_of:
        m = NOW_WORDS.search(blob)
        if m:
            rep.err(where, f'as_of entry pero may "{m.group(0)}" → isulat na "Noong {str(as_of)[:4]}…"')
    if e.get('status') not in (None, 'ongoing', 'disputed', 'estimate'):
        rep.err(where, f'status "{e.get("status")}"')
    # Ang nasa panipi ("guaranteed" na kita) ay babala sa scam, hindi payo.
    unquoted = QUOTE_RE.sub(' ', blob)
    for rx, why, only in BANNED:
        if only is not None and subject not in only:
            continue
        m = rx.search(unquoted)
        if m:
            rep.err(where, f'bawal ({why}): "{m.group(0)}"')
    for m in QUOTE_RE.finditer(blob):
        if len(m.group(1).split()) > QUOTE_MAX_WORDS:
            rep.err(where, f'sinipi na lampas {QUOTE_MAX_WORDS} salita')


def check_all() -> tuple[Report, dict]:
    rep = Report()
    sources = load_sources(rep)
    packs, entries = [], []
    ids, forms = {}, {}
    if not SRC.exists():
        rep.err('assets_src/knowledge', 'wala')
        return rep, {'sources': sources, 'packs': packs, 'entries': entries}
    for sub_dir in sorted(p for p in SRC.iterdir() if p.is_dir()):
        subject = sub_dir.name
        if subject == 'raw':
            continue
        if subject not in SUBJECTS:
            rep.err(sub_dir.name, f'hindi kilalang subject (isa sa {sorted(SUBJECTS)})')
            continue
        for f in sorted(sub_dir.glob('*.json')):
            rel = f.relative_to(ROOT).as_posix()
            try:
                data = json.loads(f.read_text(encoding='utf-8'))
            except Exception as ex:  # noqa: BLE001
                rep.err(rel, f'hindi mabasang JSON: {ex}')
                continue
            if data.get('subject') != subject:
                rep.err(rel, f'subject "{data.get("subject")}" ≠ folder "{subject}"')
            pack = data.get('pack')
            if not pack or not re.match(r'^[a-z0-9_]+$', pack):
                rep.err(rel, 'walang / maling pack')
            if f.stem != pack:
                rep.err(rel, f'pangalan ng file dapat "{pack}.json"')
            packs.append({'pack': pack, 'subject': subject, 'file': rel,
                          'cutoff': data.get('cutoff'), 'count': len(data.get('entries', []))})
            for i, e in enumerate(data.get('entries', [])):
                where = f'{rel}#{i} {e.get("id", "?")}'
                check_entry(e, subject, where, sources, rep)
                eid = e.get('id')
                if eid in ids:
                    rep.err(where, f'dobleng id (una sa {ids[eid]})')
                ids[eid] = where
                for qq in (e.get('q', {}).get('en', []) + e.get('q', {}).get('tl', [])):
                    k = norm_q(qq)
                    if k in forms and forms[k] != eid:
                        rep.err(where, f'parehong tanong sa {forms[k]}: "{qq}"')
                    forms[k] = eid
                e = dict(e)
                e['_subject'] = subject
                e['_pack'] = pack
                entries.append(e)
    by_subject: dict[str, int] = {}
    for e in entries:
        by_subject[e['_subject']] = by_subject.get(e['_subject'], 0) + 1
    rep.counts = {'entries': len(entries), 'packs': len(packs), 'sources': len(sources),
                  'by_subject': dict(sorted(by_subject.items())),
                  'as_of': sum(1 for e in entries if e.get('as_of'))}
    # mga entry na iisa lang ang sinusundang source na REF → paalala lang (own words)
    return rep, {'sources': sources, 'packs': packs, 'entries': entries}


def print_report(rep: Report) -> None:
    c = rep.counts
    print(f"Zoe Knowledge check: {c.get('entries', 0):,} entries · {c.get('packs', 0)} packs · "
          f"{c.get('sources', 0)} sources · as_of {c.get('as_of', 0)}")
    for k, v in (c.get('by_subject') or {}).items():
        print(f'  {k:14s} {v:6,}')
    for w in rep.warns[:50]:
        print(f'  WARN  {w}')
    for e in rep.errors[:200]:
        print(f'  ERROR {e}')
    if len(rep.errors) > 200:
        print(f'  … +{len(rep.errors) - 200} pang ERROR')
    print(f'{len(rep.errors)} error · {len(rep.warns)} warn')


def main() -> int:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    rep, _ = check_all()
    print_report(rep)
    return 1 if rep.errors else 0


if __name__ == '__main__':
    sys.exit(main())