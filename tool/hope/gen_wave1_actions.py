#!/usr/bin/env python3
"""ZoeHope H3a — action lines ng Wave 1 (action bridge).

Takbuhin (mula sa project root):
    python tool/hope/gen_wave1_actions.py

Isinusulat:
    assets_src/hope/{english,tagalog,both}/wave1_actions.json
        section "topic":  <topic>.action_item.<action> · <topic>.action_pick ·
                          <topic>.action_focus · <topic>.action_done.<action> ·
                          <topic>.action_skip
        section "action": steps.<kind> (3-step templates) · title.<...>
    assets_src/hope/answers/h3.json   (sagot ng user sa alok — HINDI sa db)

Ang laman ay nasa tool/hope/actions/ (lines.py, steps.py, answers.py).
Aling action ang kailangan bawat topic = ang mga action tag ng action_offer
lines (wave1_<topic>.json + gold). Ang may tanong ng item = check_hope.ITEM_ACTIONS.

Pareho ang labas bawat takbo (may seed bawat slot), kaya pareho sa PC ni AC.
Pagkatapos: python tool/hope/build_hope_db.py  (dadaan sa check_hope)
"""
from __future__ import annotations

import collections
import importlib
import itertools
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402
import gen_wave1  # noqa: E402
from actions import answers as A  # noqa: E402
from actions import lines as L  # noqa: E402
from actions import steps as S  # noqa: E402

OUT = check_hope.ROOT / "assets_src" / "hope"
TOPICS = gen_wave1.TOPICS
LANGS = gen_wave1.LANGS
LANG_ID = gen_wave1.LANG_ID
STYLES = gen_wave1.STYLES

# Ilang variant bawat slot × wika × style.
TARGET = {"item": 6, "pick": 8, "focus": 8, "done": 6, "skip": 12}
STEP_NAME = {"item": "action_item", "pick": "action_pick", "focus": "action_focus",
             "done": "action_done", "skip": "action_skip"}

# Mga simula para sa action lines. Halos lahat ng done / skip core ay may
# sariling "Okay." / "Sige." / "Saved." sa unahan, kaya pangalan lang ang
# simula (iwas "Sige. Sige." / "Go. Saved."). Ang focus ay walang "Tip:" /
# "Try:" (pangit sa "{item} muna"). Ang pick diretso ay walang "Pili ka."
# (doble sa "Pili ka ng isa."). Wala rito → gen_wave1.OPEN ayon sa family.
_NAME_ONLY = {
    "english": {"default": ["", "Hey, {name}."], "malambing": ["Hey, {name}.", "Aww, {name}."],
                "diretso": [""]},
    "tagalog": {"default": ["", "Uy, {name}."], "malambing": ["Uy, {name}.", "Ay, {name}."],
                "diretso": [""]},
    "both": {"default": ["", "Uy, {name}."], "malambing": ["Uy, {name}.", "Aww, {name}."],
             "diretso": [""]},
}
OPEN_ACTION = {
    "done": _NAME_ONLY,
    "skip": _NAME_ONLY,
    "focus": {
        "english": {"default": ["", "Okay.", "Alright, {name}."], "malambing": ["Okay, {name}.", "Alright."],
                    "diretso": [""]},
        "tagalog": {"default": ["", "Sige.", "O sige, {name}."], "malambing": ["Sige, {name}.", "O sige."],
                    "diretso": [""]},
        "both": {"default": ["", "Okay.", "Sige, {name}."], "malambing": ["Okay, {name}.", "Sige."],
                 "diretso": [""]},
    },
    "pick": {
        "english": {"diretso": ["", "Okay.", "Quick one."]},
        "tagalog": {"diretso": ["", "Sige.", "Mabilis lang."]},
        "both": {"diretso": ["", "Okay.", "Quick one."]},
    },
}

# Na-review ni AC: lahat ✅ sa Sheet "ZoeHope H3a — Actions Review" (2026-12-11).
# Ibalik sa False kapag may binagong core hanggang ma-review ulit.
REVIEWED = True


_base_ok_line = gen_wave1.ok_line
_WORD = re.compile(r"[a-zA-Z'’\-]+")


def ok_action_line(text: str, style: str, tone: str, step: str) -> bool:
    """gen_wave1.ok_line + walang ulit ng unang salita ("Sige. Sige!",
    "Okay. Okay lang", "Dahan-dahan lang… nang dahan-dahan")."""
    if not _base_ok_line(text, style, tone, step):
        return False
    if "okay na okay" in text.lower():  # sinadyang ulit
        return True
    words = [w.lower().strip("'’-") for w in _WORD.findall(text.replace("{name}", " ").replace("{item}", " "))]
    return not (len(words) > 1 and words[0] in words[1:])


def emoji_ok(text: str, tone: str) -> bool:
    """H4a-2: laktawan ang common core na may emoji na bawal sa tono ng topic
    (hal. ☕ / 🌙 sa done.break / done.rest kapag upset ang user —
    boss_coworker). Walang epekto sa Wave 1 / batch 1: pumapasa na sila sa
    check_hope, kaya walang natatanggal (pareho ang labas)."""
    allowed = check_hope.DOWN_EMOJI.get(tone)
    if allowed is None:
        return True
    return all(e in allowed for e in check_hope.emojis(text))


def topic_actions() -> dict[str, set[str]]:
    """topic → mga action ng action_offer (packs + gold)."""
    out: dict[str, set[str]] = collections.defaultdict(set)
    lines = check_hope.load_gold() + check_hope.load_packs()[0]
    for l in lines:
        if l.get("section") == "topic" and l.get("step") == "action_offer" and l.get("action"):
            out[l["topic"]].update(str(l["action"]).split("|"))
    return out


def opener_family(kind: str, flavor: str) -> str:
    if kind in ("item", "pick"):
        return "ask"
    if kind == "focus":
        return "advice"
    return f"close_{flavor}"


def cells_for(kind: str, action: str | None, topic: str) -> dict:
    """{lang: {style: [core]}} = common + extra ng topic."""
    if kind == "item":
        base = L.ITEM[action]
    elif kind == "pick":
        base = L.PICK
    elif kind == "focus":
        base = L.FOCUS
    elif kind == "done":
        base = L.DONE[action]
    else:
        base = L.SKIP
    extra = L.EXTRA.get((topic, kind, action), {})
    # H4a-2: (topic, kind, action) sa L.REPLACE → extra lang, walang common
    # (hal. lonely: "Sino'ng kukumustahin mo?" sa halip na "Which task…?").
    # Wala ang L.REPLACE sa Wave 1, kaya pareho ang labas nito.
    if (topic, kind, action) in getattr(L, "REPLACE", set()):
        base = {lang: {style: [] for style in STYLES} for lang in LANGS}
    return {
        lang: {style: list(extra.get(lang, {}).get(style, [])) + list(base[lang][style])
               for style in STYLES}
        for lang in LANGS
    }


def build_slot(topic: str, kind: str, action: str | None, mod, packs: dict,
               id_prefix: str = "w1a", reviewed: bool | None = None) -> int:
    """[id_prefix] / [reviewed]: para sa gen_wave2_actions.py (w2a, sariling review)."""
    reviewed = REVIEWED if reviewed is None else reviewed
    step = STEP_NAME[kind]
    slot = f"{topic}.{step}" + (f".{action}" if action else "")
    cells = cells_for(kind, action, topic)
    fam = opener_family(kind, mod.FLAVOR)
    gen_wave1.TARGET = TARGET[kind]
    gen_wave1.ok_line = ok_action_line
    n = 0
    for lang in LANGS:
        taken: set[str] = set()
        for style in STYLES:
            cores = [(None, c) for c in cells[lang][style] if emoji_ok(c, mod.TONE)]
            borrowed = ([(None, c) for c in cells[lang]["default"] if emoji_ok(c, mod.TONE)]
                        if style == "malambing" else [])
            key = f"{slot}.{lang}.{style}"
            openers = (OPEN_ACTION.get(kind, {}).get(lang, {}).get(style)
                       or gen_wave1.OPEN[lang][style][fam])
            items = gen_wave1.expand(cores, borrowed, openers, style,
                                     mod.TONE, step, key, taken)
            if style == "malambing":
                items = gen_wave1.add_hearts(items, mod.TONE, key)
            if len(items) < min(4, TARGET[kind]):
                print(f"  ⚠ {key}: {len(items)} lang")
            for i, (_, text) in enumerate(items, 1):
                packs[lang].append({
                    "id": f"{id_prefix}.{slot}.{LANG_ID[lang]}.{style}.{i:02d}",
                    "section": "topic",
                    "slot": slot,
                    "topic": topic,
                    "step": step,
                    "user_tone": mod.TONE,
                    "zoe_mood": mod.MOOD,
                    "style": style,
                    "lang": lang,
                    "humor": None,
                    "action": action,
                    "user": None,
                    "zoe": text,
                    "reviewed": reviewed,
                })
                n += 1
    return n


def action_line(slot: str, lang: str, i: int, text: str, id_prefix: str = "w1a",
                reviewed: bool | None = None) -> dict:
    return {
        "id": f"{id_prefix}.{slot}.{LANG_ID[lang]}.{i:02d}",
        "section": "action",
        "slot": slot,
        "topic": None,
        "step": None,
        "user_tone": None,
        "zoe_mood": None,
        "style": "default",
        "lang": lang,
        "humor": None,
        "action": None,
        "user": None,
        "zoe": text,
        "reviewed": REVIEWED if reviewed is None else reviewed,
    }


def build_action_section(actions: dict[str, set[str]], packs: dict) -> tuple[int, int]:
    steps_n = titles_n = 0
    if any("steps" in a for a in actions.values()):
        for kind, by_lang in S.STEPS.items():
            for lang in LANGS:
                a, b, c = by_lang[lang]
                for i, combo in enumerate(itertools.product(a, b, c), 1):
                    packs[lang].append(action_line(f"steps.{kind}", lang, i, " | ".join(combo)))
                    steps_n += 1
    wanted = set()
    for topic, acts in actions.items():
        if "reminder" in acts:
            wanted.add(f"title.reminder.{topic}")
        if "rest" in acts:
            wanted.add("title.rest")
        if "break" in acts:
            wanted.add("title.break")
    for slot in sorted(wanted):
        for lang in LANGS:
            for i, t in enumerate(S.TITLES[slot][lang], 1):
                packs[lang].append(action_line(slot, lang, i, t))
                titles_n += 1
    return steps_n, titles_n


def build_answers() -> dict:
    intents = {}
    for intent, by_lang in A.INTENTS.items():
        intents[intent] = {}
        for lang in LANGS:
            out, seen = [], set()
            for base in by_lang[lang]:
                for suf in A.SUFFIX[lang]:
                    if suf.strip() and any(w in base.lower().split() for w in A.NO_SUFFIX_WORDS):
                        continue
                    if suf.strip() and base.rstrip().endswith((",", "!", "?")):
                        continue
                    t = f"{base}{suf}"
                    k = check_hope.norm(t)
                    if k in seen:
                        continue
                    seen.add(k)
                    out.append(t)
            intents[intent][lang] = out
    items = []
    for lang in LANGS:
        for prefix in A.ITEM_PREFIX[lang]:
            for x in A.ITEMS[lang]:
                items.append({"lang": lang, "text": prefix.replace("{x}", x), "item": x})
    picks = [{"lang": lang, "text": t, "index": i} for lang in LANGS for t, i in A.PICKS[lang]]
    return {
        "pack": "h3",
        "version": 1,
        "note": "ZoeHope H3a — sagot ng user sa alok ni Zoe. Bench/test data ng OfferReply + "
                "ItemGuess (H3b). Hindi pumapasok sa zoe_hope.db.",
        "intents": intents,
        "items": items,
        "picks": picks,
    }


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    # Wave 1 lang (ang Wave 2 ay nasa gen_wave2_actions.py).
    actions = {t: a for t, a in topic_actions().items() if t in TOPICS}
    packs = {lang: [] for lang in LANGS}
    by_kind = collections.Counter()
    for topic in TOPICS:
        mod = importlib.import_module(f"wave1.{topic}")
        acts = actions.get(topic, set())
        item_acts = check_hope.ITEM_ACTIONS.get(topic, set())
        missing = item_acts - acts
        if missing:
            print(f"✖ {topic}: ITEM_ACTIONS {sorted(missing)} wala sa action_offer")
            return 1
        for a in sorted(item_acts):
            by_kind["item"] += build_slot(topic, "item", a, mod, packs)
        if "task" in acts:
            by_kind["pick"] += build_slot(topic, "pick", None, mod, packs)
            by_kind["focus"] += build_slot(topic, "focus", None, mod, packs)
        for a in sorted(acts):
            by_kind["done"] += build_slot(topic, "done", a, mod, packs)
        by_kind["skip"] += build_slot(topic, "skip", None, mod, packs)
        print(f"  {topic}: actions {sorted(acts)} · item {sorted(item_acts)}")
    steps_n, titles_n = build_action_section(actions, packs)

    total = 0
    for lang, lines in packs.items():
        gen_wave1.write_json(OUT / lang / "wave1_actions.json", {
            "pack": "wave1_actions", "version": 1, "wave": 1, "lang": lang, "lines": lines,
        })
        total += len(lines)
    ans = build_answers()
    gen_wave1.write_json(OUT / "answers" / "h3.json", ans)
    n_int = sum(len(v) for by in ans["intents"].values() for v in by.values())

    print(f"✔ wave1_actions: {total:,} linya — "
          + " · ".join(f"{k} {v}" for k, v in by_kind.items())
          + f" · steps {steps_n} · titles {titles_n}")
    print(f"✔ answers/h3.json: {n_int} sagot · {len(ans['items'])} items · {len(ans['picks'])} picks")
    print("→ Sunod: python tool/hope/build_hope_db.py")
    return 0


if __name__ == "__main__":
    sys.exit(main())