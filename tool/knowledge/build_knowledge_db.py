#!/usr/bin/env python3
"""Zoe Knowledge — gumagawa ng assets/zoe_knowledge.db.

Takbuhin (mula sa project root):
    python tool/knowledge/build_knowledge_db.py

  1. Binabasa ang assets_src/knowledge/sources.json + {subject}/{pack}.json.
  2. Pinapatakbo ang check_knowledge. May ERROR → HINDI itutuloy (exit 1).
  3. Sinusulat ang assets/zoe_knowledge.db at assets/zoe_knowledge_meta.json.

Read-only sa phone (kinokopya ng KnowledgeRepo kapag bago ang version, gaya ng
HopeRepo). Ang version = hash ng laman.

Tables (schema 1 — kapag binago, baguhin din ang lib/ai/knowledge/knowledge_repo.dart):
  meta        key / value (schema, version, count, built_at, by_subject, stemmer, cutoff…)
  sources     id, title, author, url, license, tier
  entries     isang sagot bawat row (EN + TL, dagdag, source, as_of, status)
  entries_fts FTS4, contentless (docid = entries.id) — index lang, walang text:
                q = mga tanong (EN + TL)          k = keywords + topic
                s = ugat ng q + k (Python stemmer = Dart Stemmer)
                a = sagot EN + TL + ugat nito
"""
from __future__ import annotations

import collections
import datetime as dt
import hashlib
import json
import os
import sqlite3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_knowledge  # noqa: E402
import stemmer  # noqa: E402

ROOT = check_knowledge.ROOT
OUT_DB = ROOT / 'assets' / 'zoe_knowledge.db'
OUT_META = ROOT / 'assets' / 'zoe_knowledge_meta.json'
SCHEMA = 1
TOKENIZER = 'tokenize=unicode61 "remove_diacritics=1"'

SCHEMA_SQL = f"""
CREATE TABLE meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
CREATE TABLE sources (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  author TEXT,
  url TEXT,
  license TEXT NOT NULL,
  tier TEXT NOT NULL
);
CREATE TABLE entries (
  id INTEGER PRIMARY KEY,
  uid TEXT NOT NULL UNIQUE,
  subject TEXT NOT NULL,
  pack TEXT NOT NULL,
  topic TEXT NOT NULL,
  type TEXT NOT NULL,
  a_en TEXT NOT NULL,
  a_tl TEXT NOT NULL,
  more_en TEXT,
  more_tl TEXT,
  keywords TEXT NOT NULL DEFAULT '',
  questions TEXT NOT NULL DEFAULT '',
  years TEXT,
  src TEXT NOT NULL,
  as_of TEXT,
  status TEXT
);
CREATE INDEX entries_topic ON entries (topic, type);
CREATE VIRTUAL TABLE entries_fts USING fts4(content="", q, k, s, a, {TOKENIZER});
"""


def stems_of(texts: list[str]) -> str:
    """Mga ugat na iba sa token (walang ulit) — gaya ng Stemmer.stemText (Dart)."""
    out: dict[str, None] = {}
    for t in texts:
        for tok in stemmer.tokens(t):
            s = stemmer.stem(tok)
            if s != tok:
                out[s] = None
    return ' '.join(out)


def index_row(e: dict) -> tuple[str, str, str, str]:
    forms = e['q'].get('en', []) + e['q'].get('tl', [])
    q = ' . '.join(forms)
    keys = list(e.get('keywords', [])) + [e['topic'].replace('_', ' ')]
    k = ' . '.join(keys)
    s = stems_of(forms + keys)
    answers = [e['a']['en'], e['a']['tl']]
    a = ' . '.join(answers) + ' . ' + stems_of(answers)
    return q, k, s, a


def entry_row(e: dict) -> tuple:
    more = e.get('more') or {}
    years = e.get('years')
    return (
        e['id'], e['_subject'], e['_pack'], e['topic'], e['type'],
        e['a']['en'].strip(), e['a']['tl'].strip(),
        (more.get('en') or '').strip() or None, (more.get('tl') or '').strip() or None,
        ' | '.join(e.get('keywords', [])),
        # Mga tanong (EN + TL, isa bawat linya) — para sa KnowledgeMemoryIndex
        # kapag walang FTS4 ang SQLite (`flutter test` sa Windows).
        '\n'.join(e['q'].get('en', []) + e['q'].get('tl', [])),
        None if years is None else ','.join(str(y) for y in years),
        ','.join(e['src']), e.get('as_of'), e.get('status'),
    )


def content_version(rows: list[tuple], idx: list[tuple], sources: dict) -> str:
    h = hashlib.sha1()
    h.update(f'schema{SCHEMA}|stemmer{stemmer.VERSION}'.encode())
    for r, x in sorted(zip(rows, idx), key=lambda p: p[0][0]):
        h.update('\x1f'.join('' if v is None else str(v) for v in r + x).encode('utf-8'))
        h.update(b'\x1e')
    for sid in sorted(sources):
        s = sources[sid]
        h.update('|'.join(str(s.get(k, '')) for k in ('id', 'title', 'author', 'url', 'license', 'tier')).encode())
    return h.hexdigest()[:12]


def build() -> int:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    rep, data = check_knowledge.check_all()
    check_knowledge.print_report(rep)
    if rep.errors:
        print('✖ Hindi itinuloy ang build: may ERROR sa itaas.')
        return 1
    entries = sorted(data['entries'], key=lambda e: e['id'])
    sources = data['sources']
    rows = [entry_row(e) for e in entries]
    idx = [index_row(e) for e in entries]
    version = content_version(rows, idx, sources)
    cutoffs = sorted(p['cutoff'] for p in data['packs'] if p.get('cutoff'))

    OUT_DB.parent.mkdir(parents=True, exist_ok=True)
    tmp = OUT_DB.with_suffix('.db.tmp')
    if tmp.exists():
        tmp.unlink()
    con = sqlite3.connect(tmp)
    try:
        con.executescript(SCHEMA_SQL)
        con.executemany('INSERT INTO sources (id, title, author, url, license, tier) VALUES (?,?,?,?,?,?)',
                        [(s['id'], s['title'], s.get('author'), s.get('url'), s['license'], s['tier'])
                         for s in sources.values()])
        con.executemany(
            'INSERT INTO entries (uid, subject, pack, topic, type, a_en, a_tl, more_en, more_tl, keywords, '
            'questions, years, src, as_of, status) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)', rows)
        ids = dict(con.execute('SELECT uid, id FROM entries'))
        con.executemany('INSERT INTO entries_fts (docid, q, k, s, a) VALUES (?,?,?,?,?)',
                        [(ids[r[0]], *x) for r, x in zip(rows, idx)])
        by_subject = collections.Counter(e['_subject'] for e in entries)
        by_type = collections.Counter(e['type'] for e in entries)
        built_at = dt.datetime.now().replace(microsecond=0).isoformat()
        meta = {
            'schema': str(SCHEMA),
            'version': version,
            'count': str(len(entries)),
            'sources': str(len(sources)),
            'built_at': built_at,
            'stemmer': str(stemmer.VERSION),
            'cutoff': cutoffs[-1] if cutoffs else '',
            'by_subject': json.dumps(dict(sorted(by_subject.items()))),
            'by_type': json.dumps(dict(sorted(by_type.items()))),
            'as_of': str(sum(1 for e in entries if e.get('as_of'))),
        }
        con.executemany('INSERT INTO meta (key, value) VALUES (?, ?)', meta.items())
        con.execute("INSERT INTO entries_fts(entries_fts) VALUES('optimize')")
        con.commit()
        con.execute('VACUUM')
    finally:
        con.close()
    os.replace(tmp, OUT_DB)

    with open(OUT_META, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'schema': SCHEMA, 'version': version, 'count': len(entries),
                   'sources': len(sources), 'built_at': built_at}, f, indent=2)
        f.write('\n')

    size = OUT_DB.stat().st_size
    per = size / max(1, len(entries))
    print(f'✔ {OUT_DB.relative_to(ROOT).as_posix()}  v{version}  {len(entries):,} entries · '
          f'{len(sources)} sources · {size / 1024 / 1024:.2f} MB ({per / 1024:.2f} KB/entry)')
    print(f'  subject: {dict(sorted(by_subject.items()))}')
    print(f'  type:    {dict(sorted(by_type.items()))}')
    return 0


if __name__ == '__main__':
    sys.exit(build())