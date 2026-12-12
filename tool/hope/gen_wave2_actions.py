#!/usr/bin/env python3
"""ZoeHope H4a — action lines ng Wave 2 (action bridge).

Takbuhin (mula sa project root), pagkatapos ng gen_wave2.py:
    python tool/hope/gen_wave2_actions.py

Isinusulat:
    assets_src/hope/{english,tagalog,both}/wave2_actions.json
        section "topic":  <topic>.action_item.<action> · action_pick · action_focus ·
                          action_done.<action> · action_skip  (Wave 2 topics lang)
        section "action": steps.prep · title.reminder.<topic> · title.note.<topic>
                          (H4a-2: title.reminder.lonely · title.note.boss_coworker)
    assets_src/hope/answers/h4.json   (sagot ng user sa 📝 note + Wave 2 items — HINDI sa db)

Ginagamit ang parehong paraan ng gen_wave1_actions.py (build_slot), kasama ang
common lines ng actions/lines.py + ang Wave 2 na dagdag sa actions/lines_w2.py
(note, EXTRA, prep, titles). Ang steps.<study…generic>, title.rest at
title.break ay nasa wave1_actions.json na (hindi inuulit dito).

Pareho ang labas bawat takbo, kaya pareho sa PC ni AC.
Pagkatapos: python tool/hope/build_hope_db.py  (dadaan sa check_hope)
"""
from __future__ import annotations

import collections
import importlib
import itertools
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402
import gen_wave1  # noqa: E402
import gen_wave1_actions as G  # noqa: E402
import gen_wave2  # noqa: E402
from actions import answers_w2 as A2  # noqa: E402
from actions import lines as L  # noqa: E402
from actions import lines_w2 as W  # noqa: E402

OUT = gen_wave1.OUT
LANGS = gen_wave1.LANGS
PREFIX = "w2a"

# Wave 2 na dagdag sa common lines (sa takbong ito lang).
L.ITEM.update(W.ITEM)
L.DONE.update(W.DONE)
L.EXTRA.update(W.EXTRA)
L.REPLACE = set(W.REPLACE)  # H4a-2: extra lang, walang common (gen_wave1_actions.cells_for)

# Nasa wave1_actions.json na — hindi ginagawa ulit dito.
WAVE1_TITLES = {"title.rest", "title.break"}


def batch1_ok() -> bool:
    """steps.prep: kasama sa H4a-1 review."""
    return set(gen_wave2.BATCH1) <= gen_wave2.REVIEWED


def build_action_section(actions: dict[str, set[str]], packs: dict) -> tuple[int, int]:
    steps_n = titles_n = 0
    for kind, by_lang in W.STEPS.items():
        for lang in LANGS:
            a, b, c = by_lang[lang]
            for i, combo in enumerate(itertools.product(a, b, c), 1):
                packs[lang].append(G.action_line(f"steps.{kind}", lang, i, " | ".join(combo),
                                                 id_prefix=PREFIX, reviewed=batch1_ok()))
                steps_n += 1
    wanted = set()
    for topic, acts in actions.items():
        if "reminder" in acts:
            wanted.add(f"title.reminder.{topic}")
        if "note" in acts:
            wanted.add(f"title.note.{topic}")
    for slot in sorted(wanted - WAVE1_TITLES):
        if slot not in W.TITLES:
            print(f"✖ walang {slot} sa actions/lines_w2.py TITLES")
            raise SystemExit(1)
        for lang in LANGS:
            for i, t in enumerate(W.TITLES[slot][lang], 1):
                packs[lang].append(G.action_line(slot, lang, i, t, id_prefix=PREFIX,
                                                 reviewed=slot.rsplit(".", 1)[-1] in gen_wave2.REVIEWED))
                titles_n += 1
    return steps_n, titles_n


def build_answers() -> dict:
    intents = {}
    for intent, by_lang in A2.INTENTS.items():
        intents[intent] = {}
        for lang in LANGS:
            out, seen = [], set()
            for base in by_lang[lang]:
                for suf in A2.SUFFIX[lang]:
                    if suf.strip() and any(w in base.lower().split() for w in A2.NO_SUFFIX_WORDS):
                        continue
                    t = f"{base}{suf}"
                    k = check_hope.norm(t)
                    if k in seen:
                        continue
                    seen.add(k)
                    out.append(t)
            intents[intent][lang] = out
    items = [{"lang": lang, "text": prefix.replace("{x}", x), "item": x}
             for lang in LANGS for prefix in A2.ITEM_PREFIX[lang] for x in A2.ITEMS[lang]]
    return {
        "pack": "h4",
        "version": 1,
        "note": "ZoeHope H4a — sagot ng user sa 📝 note + mga item ng Wave 2. Bench/test data ng "
                "OfferReply + ItemGuess (H4b). Hindi pumapasok sa zoe_hope.db.",
        "intents": intents,
        "items": items,
        "picks": [],
    }


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    all_actions = G.topic_actions()
    topics = gen_wave2.available()
    actions = {t: all_actions.get(t, set()) for t in topics}
    packs = {lang: [] for lang in LANGS}
    by_kind = collections.Counter()
    for topic in topics:
        mod = importlib.import_module(f"wave2.{topic}")
        acts = actions[topic]
        if not acts:
            print(f"✖ {topic}: walang action_offer (python tool/hope/gen_wave2.py muna)")
            return 1
        item_acts = check_hope.ITEM_ACTIONS.get(topic)
        if item_acts is None:
            print(f"✖ {topic}: wala sa check_hope.ITEM_ACTIONS")
            return 1
        missing = item_acts - acts
        if missing:
            print(f"✖ {topic}: ITEM_ACTIONS {sorted(missing)} wala sa action_offer")
            return 1
        kw = {"id_prefix": PREFIX, "reviewed": topic in gen_wave2.REVIEWED}
        for a in sorted(item_acts):
            by_kind["item"] += G.build_slot(topic, "item", a, mod, packs, **kw)
        if "task" in acts:
            by_kind["pick"] += G.build_slot(topic, "pick", None, mod, packs, **kw)
            by_kind["focus"] += G.build_slot(topic, "focus", None, mod, packs, **kw)
        for a in sorted(acts):
            by_kind["done"] += G.build_slot(topic, "done", a, mod, packs, **kw)
        by_kind["skip"] += G.build_slot(topic, "skip", None, mod, packs, **kw)
        print(f"  {topic}: actions {sorted(acts)} · item {sorted(item_acts)}")
    steps_n, titles_n = build_action_section(actions, packs)

    total = 0
    for lang, lines in packs.items():
        gen_wave1.write_json(OUT / lang / "wave2_actions.json", {
            "pack": "wave2_actions", "version": 1, "wave": 2, "lang": lang, "lines": lines,
        })
        total += len(lines)
    ans = build_answers()
    gen_wave1.write_json(OUT / "answers" / "h4.json", ans)
    n_int = sum(len(v) for by in ans["intents"].values() for v in by.values())

    print(f"✔ wave2_actions: {total:,} linya — "
          + " · ".join(f"{k} {v}" for k, v in by_kind.items())
          + f" · steps {steps_n} · titles {titles_n}")
    print(f"✔ answers/h4.json: {n_int} sagot · {len(ans['items'])} items")
    print("→ Sunod: python tool/hope/build_hope_db.py")
    return 0


if __name__ == "__main__":
    sys.exit(main())