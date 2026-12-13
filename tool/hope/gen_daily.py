#!/usr/bin/env python3
"""ZoeHope H4d — Daily companion: gumagawa ng daily pack.

Takbuhin (mula sa project root):
    python tool/hope/gen_daily.py

Isinusulat:
    assets_src/hope/{english,tagalog,both}/daily.json   (section "daily")

Ang laman ay nasa tool/hope/daily/{times,days,special}.py (sinulat nang
kamay). Bawat slot × wika × style ay nagiging ~12 variants (16 sa 6 na oras ng
araw — pinakamadalas lumabas), pareho ang paraan ng gen_smalltalk.expand pero
may sariling mga simula (OPEN sa ibaba).

  id   = dy.<slot>.<en|tl|mix>.<style>.NN
  slot = <slot>  (hal. "morning", "friday_pm", "holiday") — pareho sa gold daily slots

Kailan lumalabas ang bawat slot (oras, araw, holiday, mood ni Zoe) ay sa Dart
DailyContext (H4d-2). Ang `when` sa bawat slot ay para sa review Sheet lang.

REVIEWED = aprubado na ni AC sa Sheet "ZoeHope H4d — Daily".

Pagkatapos: python tool/hope/build_hope_db.py  (dadaan sa check_hope)
"""
from __future__ import annotations

import importlib
import random
import re
import sys
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402
import gen_smalltalk  # noqa: E402
import gen_wave1  # noqa: E402

# Ayon sa module name (hindi `from daily import …`), para walang
# "Import could not be resolved" sa VS Code.
times = importlib.import_module("daily.times")
days = importlib.import_module("daily.days")
special = importlib.import_module("daily.special")

OUT = gen_wave1.OUT
LANGS = ["english", "tagalog", "both"]
STYLES = ["default", "malambing", "diretso"]
LANG_ID = gen_wave1.LANG_ID
PACK = "daily"
TARGET = 12
NAME_MAX = {"default": 0.25, "malambing": 0.3, "diretso": 0.1}
HEART_SHARE = 0.3
REVIEWED = True

KINDS: dict[str, dict] = {**times.KINDS, **days.KINDS, **special.KINDS}

# OPEN[lang][style][fam]. "" = walang simula (laging kasama).
#   hi = karaniwang bati · cheer = masayang araw · soft = gabi / tahimik ·
#   info = agenda · weather = ulan / init
OPEN = {
    "english": {
        "default": {
            "hi": ["", "Hey.", "Hi, {name}!", "Hi!"],
            "cheer": ["", "Yay!", "Hey, {name}!", "Ooh."],
            "soft": ["", "Hey.", "Hi, {name}.", "Mm."],
            "info": ["", "Okay.", "Hey, {name}.", "So."],
            "weather": ["", "Oh.", "Hey, {name}.", "Ooh."],
        },
        "malambing": {
            "hi": ["Hi!", "Hey, {name}!", "Hello, you.", "Hey."],
            "cheer": ["Yay!", "Hey, {name}!", "Aww.", "Hehe."],
            "soft": ["Hey.", "Hi, {name}.", "Mm.", "Hey, you."],
            "info": ["Hey.", "Hi, {name}.", "Okay.", "Mm."],
            "weather": ["Oh.", "Hey, {name}.", "Aww.", "Hey."],
        },
        "diretso": {
            "hi": ["", "Okay.", "{name}.", "Hi."],
            "cheer": ["", "Nice.", "{name}.", "Okay."],
            "soft": ["", "Okay.", "{name}.", "Hey."],
            "info": ["", "Okay.", "{name}.", "Noted."],
            "weather": ["", "Okay.", "{name}.", "Noted."],
        },
    },
    "tagalog": {
        "default": {
            "hi": ["", "Uy.", "Uy, {name}!", "Hello!"],
            "cheer": ["", "Yay!", "Uy, {name}!", "Uy."],
            "soft": ["", "Uy.", "Hi, {name}.", "Hmm."],
            "info": ["", "Sige.", "Uy, {name}.", "Ayan."],
            "weather": ["", "Ay.", "Uy, {name}.", "Hala."],
        },
        "malambing": {
            "hi": ["Uy!", "Hello, {name}!", "Uy, ikaw.", "Hi!"],
            "cheer": ["Yay!", "Uy, {name}!", "Hehe.", "Wow!"],
            "soft": ["Uy.", "Hi, {name}.", "Hmm.", "Uy, ikaw."],
            "info": ["Uy.", "Hi, {name}.", "Sige.", "Ayan."],
            "weather": ["Ay.", "Uy, {name}.", "Hala.", "Uy."],
        },
        "diretso": {
            "hi": ["", "Sige.", "{name}.", "Uy."],
            "cheer": ["", "Ayos.", "{name}.", "Sige."],
            "soft": ["", "Sige.", "{name}.", "Uy."],
            "info": ["", "Sige.", "{name}.", "Ayan."],
            "weather": ["", "Sige.", "{name}.", "Ay."],
        },
    },
    "both": {
        "default": {
            "hi": ["", "Hey.", "Uy, {name}!", "Hi!"],
            "cheer": ["", "Yay!", "Uy, {name}!", "Uy."],
            "soft": ["", "Uy.", "Hi, {name}.", "Hmm."],
            "info": ["", "Okay.", "Uy, {name}.", "Ayan."],
            "weather": ["", "Ay.", "Uy, {name}.", "Hala."],
        },
        "malambing": {
            "hi": ["Hi!", "Hey, {name}!", "Uy, ikaw.", "Uy!"],
            "cheer": ["Yay!", "Uy, {name}!", "Hehe.", "Aww."],
            "soft": ["Uy.", "Hi, {name}.", "Hmm.", "Hey, you."],
            "info": ["Uy.", "Hi, {name}.", "Okay.", "Ayan."],
            "weather": ["Ay.", "Uy, {name}.", "Hala.", "Aww."],
        },
        "diretso": {
            "hi": ["", "Okay.", "{name}.", "Hi."],
            "cheer": ["", "Nice.", "{name}.", "Okay."],
            "soft": ["", "Okay.", "{name}.", "Uy."],
            "info": ["", "Okay.", "{name}.", "Ayan."],
            "weather": ["", "Okay.", "{name}.", "Ay."],
        },
    },
}

_WORD = re.compile(r"[a-z']+")
# Core na nagsisimula na sa bati / sariling simula ("Hi. …", "Yay, …",
# "Gising ka pa? …") → walang dagdag na simula.
_INTERJ = gen_smalltalk._INTERJ | {"hi", "hello", "hey", "yay", "mm"}


# Core na nagsisimula sa bati / oras / araw ("Good morning!", "Lunes na!",
# "Holiday: …") — walang "Okay." / "Sige." bago nito, at walang simula sa diretso.
_HEAD = {
    "good", "morning", "afternoon", "evening", "night", "late", "lunch", "lunchtime",
    "midday", "midweek", "halfway", "monday", "wednesday", "friday", "saturday", "sunday",
    "weekend", "payday", "holiday", "tgif", "happy", "merry", "december", "christmas",
    "new", "last", "day", "today", "today's", "year", "year-end", "it's", "holy", "undas",
    "all", "rain", "rainy", "raining", "hot", "heat", "so", "magandang", "maligayang",
    "manigong", "umaga", "tanghali", "tanghalian", "hapon", "gabi", "lunes", "miyerkules",
    "biyernes", "sabado", "linggo", "sweldo", "pasko", "disyembre", "bagong", "huling",
    "bisperas", "unang", "semana", "araw", "ngayon", "lineup", "load", "umuulan", "ulan",
    "maulan", "ang", "mainit", "init", "grabe",
}
_PLAIN_OPENERS = {"okay", "sige", "ayan", "so", "nice", "ayos", "noted", "mm", "hmm"}


def clash(opener: str, core: str, style: str = "default") -> bool:
    """Pangit na simula + core:
      • "Hi!" + "Hi, kumusta…", "Uy." + "Uy, puyat…" (pareho ng gen_smalltalk.clash,
        kasama ang mga bati hi / hello / hey / yay);
      • "Okay." / "Sige." + "Good morning…" / "Lunes na!" / "Holiday: …";
      • "Hello, you." / "Uy, ikaw." + core na may {name};
      • diretso: walang simula bago ang bati / oras / araw / {item} / "Label:".
    """
    low = core.lower()
    head = _WORD.findall(low)[:3]
    if head and head[0] in _INTERJ:
        return True
    o = set(_WORD.findall(opener.lower().replace("{name}", ""))) - {"'"}
    if any(w in o for w in head):
        return True
    starts_head = low.startswith("{") or (head and head[0] in _HEAD) or \
        (":" in " ".join(low.split()[:2]))
    if style == "diretso" and starts_head:
        return True
    if starts_head and o and o <= _PLAIN_OPENERS:
        return True
    if "{name}" in core and o & {"you", "ikaw"}:
        return True
    return False


def expand(cores: list[tuple], borrowed: list[tuple], openers: list[str], style: str,
           tone: str | None, target: int, seed_key: str, taken: set) -> list[tuple]:
    """Pareho ng gen_smalltalk.expand, pero may sariling target bawat slot."""
    rng = random.Random(zlib.crc32(seed_key.encode("utf-8")))
    non_empty = [o for o in openers if o]
    combos = [(t, gen_wave1.join(o, c)) for t, c in cores for o in non_empty
              if not clash(o, c, style)]
    combos += [(t, gen_wave1.join(o, c)) for t, c in borrowed for o in non_empty
               if not clash(o, c, style)]
    rng.shuffle(combos)

    out, seen, names = [], set(), 0
    max_names = max(1, int(target * NAME_MAX[style]))

    def add(tag, text) -> None:
        nonlocal names
        n = check_hope.norm(text)
        if n in seen or n in taken or not gen_wave1.ok_line(text, style, tone or "neutral", "daily"):
            return
        has_name = "{name}" in text
        if has_name and names >= max_names:
            return
        seen.add(n)
        names += has_name
        out.append((tag, text))

    for tag, text in cores:
        add(tag, text)
    for tag, text in combos:
        if len(out) >= target:
            break
        add(tag, text)
    taken |= seen
    return out


def add_hearts(items: list[tuple], seed_key: str) -> list[tuple]:
    rng = random.Random(zlib.crc32(("heart" + seed_key).encode("utf-8")))
    out = []
    for tag, text in items:
        if not check_hope.emojis(text) and rng.random() < HEART_SHARE:
            t2 = f"{text} 💜"
            if check_hope.words(t2) <= check_hope.MAX_WORDS:
                text = t2
        out.append((tag, text))
    return out


def build(gold: list[dict]) -> dict[str, list[dict]]:
    packs = {lang: [] for lang in LANGS}
    for slot, k in KINDS.items():
        target = k.get("target", TARGET)
        quiet = slot in check_hope.DAILY_QUIET
        for lang in LANGS:
            taken = {check_hope.norm(g["zoe"]) for g in gold
                     if g["section"] == "daily" and g["slot"] == slot and g["lang"] == lang}
            cells = k["lines"][lang]
            for style in STYLES:
                cores = gen_smalltalk.tagged(cells[style])
                borrowed = gen_smalltalk.tagged(cells["default"]) if style == "malambing" else []
                if style == "malambing":
                    borrowed = [(h, t) for h, t in borrowed if h in (None, "wholesome", "corny_hugot")]
                key = f"dy.{slot}.{lang}.{style}"
                items = expand(cores, borrowed, OPEN[lang][style][k["fam"]], style,
                               k["tone"], target, key, taken)
                if style == "malambing":
                    items = add_hearts(items, key)
                if quiet:
                    items = [(None, t) for _, t in items]
                if len(items) < (6 if style == "diretso" else 8):
                    print(f"  ⚠ {key}: {len(items)} lang (kulang ang cores)")
                for i, (tag, text) in enumerate(items, 1):
                    packs[lang].append({
                        "id": f"dy.{slot}.{LANG_ID[lang]}.{style}.{i:02d}",
                        "section": "daily",
                        "slot": slot,
                        "topic": None,
                        "step": None,
                        "user_tone": k["tone"],
                        "zoe_mood": k["mood"],
                        "style": style,
                        "lang": lang,
                        "humor": tag,
                        "action": None,
                        "user": k["user"][lang],
                        "zoe": text,
                        "reviewed": REVIEWED,
                    })
    return packs


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    missing = [s for s in check_hope.DAILY_SLOTS if s not in KINDS]
    extra = [s for s in KINDS if s not in check_hope.DAILY_SLOTS]
    if missing or extra:
        print(f"✗ DAILY_SLOTS ≠ modules — kulang: {missing}, sobra: {extra}")
        return 1
    gold = check_hope.load_gold()
    packs = build(gold)
    total = 0
    for lang in LANGS:
        path = OUT / lang / f"{PACK}.json"
        gen_wave1.write_json(path, {"pack": PACK, "version": 1, "wave": "h4d", "lang": lang,
                                    "lines": packs[lang]})
        total += len(packs[lang])
        print(f"  {path.relative_to(check_hope.ROOT).as_posix()}  {len(packs[lang])} linya")
    print(f"daily: {len(KINDS)} slots · {total} linya")
    rep = check_hope.check_set([l for p in packs.values() for l in p])
    check_hope.print_report(rep)
    return 1 if rep.errors else 0


if __name__ == "__main__":
    sys.exit(main())