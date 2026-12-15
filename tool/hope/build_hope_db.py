#!/usr/bin/env python3
"""ZoeHope — gumagawa ng assets/zoe_hope.db (ang "Zoe dictionary").

Takbuhin (mula sa project root):
    python tool/hope/build_hope_db.py

  1. Binabasa ang gold set, ang Level 3 pack at lahat ng packs
     (assets_src/hope/{english,tagalog,both}/*.json) + phrase bank.
  2. Pinapatakbo ang check_hope. May ERROR → HINDI itutuloy (exit 1).
     H5a: binabasa rin ang build/check_embed_report.json (gawa ng
     tool/hope/check_embed.py, e5). May near-dupe FAIL na nasa packs pa
     rin → HINDI itutuloy. Walang report / luma → paalala lang.
  3. Sinusulat ang assets/zoe_hope.db at assets/zoe_hope_meta.json.

Ang zoe_hope.db ay read-only sa phone (kinokopya ng HopeRepo mula sa assets
kapag bago ang version). Ang version = hash ng laman, kaya pareho ang version
kapag walang nagbago sa mga linya.

Tables (schema 1 — kapag binago, baguhin din ang lib/ai/hope/hope_repo.dart):
  meta     key / value (schema, version, count, built_at, counts…)
  lines    isang linya ni Zoe bawat row + index para sa pick
  lines_fts   FTS4 ng text + user (external content = lines, docid = lines.id)
  phrases  phrase bank ng user (topic, lang, text) — para sa TopicDetector (H2)
  phrases_fts FTS4 ng phrases (docid = phrases.id)
"""
from __future__ import annotations

import collections
import datetime as dt
import hashlib
import json
import os
import re
import sqlite3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_embed  # noqa: E402
import check_hope  # noqa: E402

ROOT = check_hope.ROOT
OUT_DB = ROOT / "assets" / "zoe_hope.db"
OUT_META = ROOT / "assets" / "zoe_hope_meta.json"
SCHEMA = 1
TOKENIZER = 'tokenize=unicode61 "remove_diacritics=1"'

SCHEMA_SQL = f"""
CREATE TABLE meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
CREATE TABLE lines (
  id INTEGER PRIMARY KEY,
  uid TEXT NOT NULL UNIQUE,
  section TEXT NOT NULL,
  slot TEXT NOT NULL,
  topic TEXT,
  step TEXT,
  lang TEXT NOT NULL,
  style TEXT NOT NULL,
  zoe_mood TEXT,
  user_tone TEXT,
  humor TEXT,
  action TEXT,
  vars TEXT NOT NULL DEFAULT '',
  user TEXT,
  text TEXT NOT NULL,
  source TEXT NOT NULL,
  pack TEXT,
  reviewed INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX lines_pick ON lines (section, slot, lang, style, zoe_mood, user_tone);
CREATE VIRTUAL TABLE lines_fts USING fts4(content="lines", text, user, {TOKENIZER});
CREATE TABLE phrases (
  id INTEGER PRIMARY KEY,
  topic TEXT NOT NULL,
  lang TEXT NOT NULL,
  text TEXT NOT NULL,
  pack TEXT
);
CREATE INDEX phrases_topic ON phrases (topic, lang);
CREATE VIRTUAL TABLE phrases_fts USING fts4(text, {TOKENIZER});
"""

VAR_RE = re.compile(r"\{(\w+)\}")


def uid_for(line: dict, source: str) -> str:
    if source == "gold":
        return line["id"]
    key = f"{line['section']}|{line['slot']}|{line['lang']}|{line['style']}|{line['zoe']}"
    h = hashlib.sha1(key.encode("utf-8")).hexdigest()[:12]
    return f"{'l3' if source == 'level3' else 'p'}_{h}"


def rows_from(lines: list[dict], source: str) -> list[tuple]:
    rows = []
    for l in lines:
        text = l["zoe"]
        rows.append((
            uid_for(l, source), l["section"], l["slot"], l.get("topic"), l.get("step"),
            l["lang"], l["style"], l.get("zoe_mood"), l.get("user_tone"), l.get("humor"),
            l.get("action"), ",".join(sorted(set(VAR_RE.findall(text)))), l.get("user"),
            text, source, l.get("_pack"), 1 if l.get("reviewed") else 0,
        ))
    return rows


def content_version(rows: list[tuple], phrases: list[dict]) -> str:
    h = hashlib.sha1()
    h.update(f"schema{SCHEMA}".encode())
    for r in sorted(rows, key=lambda r: r[0]):
        h.update("\x1f".join("" if x is None else str(x) for x in r).encode("utf-8"))
        h.update(b"\x1e")
    for p in sorted(phrases, key=lambda p: (p["topic"], p["lang"], p["text"])):
        h.update(f"{p['topic']}|{p['lang']}|{p['text']}".encode("utf-8"))
    return h.hexdigest()[:12]


def build() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    rep, data = check_hope.check_all()
    check_hope.print_report(rep)
    if rep.errors:
        print("✖ Hindi itinuloy ang build: may ERROR sa itaas.")
        return 1

    # H5a: check_embed (e5) — FAIL na near-dupe na nasa packs pa rin = huwag
    # i-build. Ang report ay galing sa `python tool/hope/check_embed.py`.
    blocks, notes = check_embed.gate(data)
    for n in notes:
        print(f"  ℹ check_embed: {n}")
    if blocks:
        for b in blocks[:60]:
            print(f"  EMBED-FAIL {b}")
        if len(blocks) > 60:
            print(f"  … +{len(blocks) - 60} pa (build/check_embed_report.md)")
        print(f"✖ Hindi itinuloy ang build: {len(blocks)} near-dupe FAIL (check_embed).")
        return 1

    rows = (rows_from(data["gold"], "gold") + rows_from(data["level3"], "level3")
            + rows_from(data["packs"], "pack"))
    phrases = data["phrases"]

    # Iisang uid lang (hal. parehong linya sa default at malambing ng Level 3
    # ay magkaiba ng style kaya magkaiba ang uid; tunay na doble = itapon).
    seen, unique = set(), []
    for r in rows:
        if r[0] in seen:
            continue
        seen.add(r[0])
        unique.append(r)
    rows = unique

    version = content_version(rows, phrases)
    tmp = OUT_DB.with_suffix(".db.tmp")
    if tmp.exists():
        tmp.unlink()
    con = sqlite3.connect(tmp)
    try:
        con.executescript(SCHEMA_SQL)
        con.executemany(
            "INSERT INTO lines (uid, section, slot, topic, step, lang, style, zoe_mood, "
            "user_tone, humor, action, vars, user, text, source, pack, reviewed) "
            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", rows)
        # External content: ang text ay nasa `lines` lang (index lang ang nasa FTS).
        con.execute("INSERT INTO lines_fts(lines_fts) VALUES('rebuild')")
        con.executemany("INSERT INTO phrases (topic, lang, text, pack) VALUES (?,?,?,?)",
                        [(p["topic"], p["lang"], p["text"], p["pack"]) for p in phrases])
        con.execute("INSERT INTO phrases_fts (docid, text) SELECT id, text FROM phrases")

        by_source = collections.Counter(r[14] for r in rows)
        by_section = collections.Counter(r[1] for r in rows)
        by_lang = collections.Counter(r[5] for r in rows)
        built_at = dt.datetime.now().replace(microsecond=0).isoformat()
        meta = {
            "schema": str(SCHEMA),
            "version": version,
            "count": str(len(rows)),
            "phrases": str(len(phrases)),
            "built_at": built_at,
            "by_source": json.dumps(dict(sorted(by_source.items()))),
            "by_section": json.dumps(dict(sorted(by_section.items()))),
            "by_lang": json.dumps(dict(sorted(by_lang.items()))),
        }
        con.executemany("INSERT INTO meta (key, value) VALUES (?, ?)", meta.items())
        con.execute("INSERT INTO lines_fts(lines_fts) VALUES('optimize')")
        con.execute("INSERT INTO phrases_fts(phrases_fts) VALUES('optimize')")
        con.commit()
        con.execute("VACUUM")
    finally:
        con.close()
    os.replace(tmp, OUT_DB)

    with open(OUT_META, "w", encoding="utf-8", newline="\n") as f:
        json.dump({"schema": SCHEMA, "version": version, "count": len(rows),
                   "phrases": len(phrases), "built_at": built_at}, f, indent=2)
        f.write("\n")

    size = OUT_DB.stat().st_size
    print(f"✔ {OUT_DB.relative_to(ROOT).as_posix()}  v{version}  {len(rows):,} linya · "
          f"{len(phrases):,} phrases · {size / 1024 / 1024:.2f} MB")
    print(f"  source:  {dict(sorted(by_source.items()))}")
    print(f"  section: {dict(sorted(by_section.items()))}")
    print(f"  lang:    {dict(sorted(by_lang.items()))}")
    return 0


if __name__ == "__main__":
    sys.exit(build())