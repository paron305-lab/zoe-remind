#!/usr/bin/env python3
"""ZoeHope H4c — Small talk 2.0: gumagawa ng smalltalk pack.

Takbuhin (mula sa project root):
    python tool/hope/gen_smalltalk.py

Isinusulat:
    assets_src/hope/{english,tagalog,both}/smalltalk.json   (section "smalltalk")

Ang laman ay nasa tool/hope/smalltalk/{about_zoe,fun_heart}.py (sinulat nang
kamay). Bawat kind × wika × style ay nagiging ~12 variants (core + simula),
pareho ang paraan ng Wave 1/2 (gen_wave1.expand), pero sariling mga simula
(OPEN sa ibaba) dahil iba ang small talk sa topic steps.

  id   = st.<kind>.<en|tl|mix>.<style>.NN
  slot = <kind>  (hal. "joke", "who_made_you") — pareho sa gold smalltalk slots

Ang 11 lumang kinds (kumusta ka, sino ka, tao ka ba, good night, bye, galing mo,
love you, bored, kumain ka na, ano ginagawa mo, kwentuhan tayo) ay nasa
zoe_hope.db na bilang section "level3" (slots talkHowAreYou…, mula sa
companion_lines.json) — hindi na inuulit dito; babasahin sila ng router sa H4c-2.

REVIEWED = aprubado na ni AC sa Sheet "ZoeHope H4c — Small talk".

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
import gen_wave1  # noqa: E402

# Ayon sa module name (hindi `from smalltalk import …`), para walang
# "Import could not be resolved" sa VS Code.
about_zoe = importlib.import_module("smalltalk.about_zoe")
fun_heart = importlib.import_module("smalltalk.fun_heart")

OUT = gen_wave1.OUT
LANGS = ["english", "tagalog", "both"]
STYLES = ["default", "malambing", "diretso"]
LANG_ID = gen_wave1.LANG_ID
PACK = "smalltalk"
TARGET = 12
NAME_MAX = {"default": 0.25, "malambing": 0.3, "diretso": 0.1}
HEART_SHARE = 0.34
REVIEWED = True

# Walang 💜 na idinadagdag sa malambing (boundary / insult — hindi dapat
# magmukhang romantic o nagmamakaawa).
NO_HEARTS = {"be_my_gf", "useless"}

KINDS: dict[str, dict] = {**about_zoe.KINDS, **fun_heart.KINDS}

# Script lang sa Plus (walang Qwen remix) — H4 plan §4 + Character Bible §7.
# Kasama rin ang lumang areYouAi / affection sa H4c-2 (level3 slots).
SCRIPT_ONLY = {"who_made_you", "be_my_gf", "useless"}

# OPEN[lang][style][fam]. "" = walang simula (laging kasama).
#   about = tanong tungkol kay Zoe · fun = biro / fun fact ·
#   warm  = kaibigan / sikreto / sorry · calm = girlfriend / insulto
OPEN = {
    "english": {
        "default": {
            "about": ["", "Ooh.", "Hmm, {name}.", "Good question."],
            "fun": ["", "Okay, here's one.", "Ooh, {name}.", "Listen to this."],
            "warm": ["", "Aww.", "Hey, {name}.", "Oh."],
            "calm": ["", "Okay.", "Hmm.", "I hear you, {name}."],
        },
        "malambing": {
            "about": ["Aww.", "Hehe, {name}.", "Ooh, I love this question.", "Hmm."],
            "fun": ["Hehe.", "Psst, {name}.", "Okay, a little one.", "Ooh."],
            "warm": ["Aww.", "Hey, {name}.", "Hey, you.", "Mm."],
            "calm": ["Hey.", "Oh, {name}.", "Okay.", "Mm."],
        },
        "diretso": {
            "about": ["", "Short answer:", "Okay.", "Easy."],
            "fun": ["", "Okay.", "Here:", "One:"],
            "warm": ["", "Okay.", "Honest answer:", "{name}."],
            "calm": ["", "Okay.", "Noted.", "{name}."],
        },
    },
    "tagalog": {
        "default": {
            "about": ["", "Uy.", "Hmm, {name}.", "Magandang tanong."],
            "fun": ["", "Sige, ito.", "Uy, {name}.", "Pakinggan mo 'to."],
            "warm": ["", "Uy.", "Ay, {name}.", "Hmm."],
            "calm": ["", "Sige.", "Hmm.", "Naririnig kita, {name}."],
        },
        "malambing": {
            "about": ["Uy.", "Hehe, {name}.", "Ay, gusto ko 'yang tanong.", "Hmm."],
            "fun": ["Hehe.", "Psst, {name}.", "Sige, isang maliit.", "Uy."],
            "warm": ["Uy, {name}.", "Ay.", "Hay.", "Uy, ikaw."],
            "calm": ["Uy.", "Ay, {name}.", "Sige.", "Hmm."],
        },
        "diretso": {
            "about": ["", "Maikling sagot:", "Sige.", "Madali."],
            "fun": ["", "Sige.", "Ito:", "Isa:"],
            "warm": ["", "Sige.", "Totoong sagot:", "{name}."],
            "calm": ["", "Sige.", "Noted.", "{name}."],
        },
    },
    "both": {
        "default": {
            "about": ["", "Ooh.", "Hmm, {name}.", "Good question 'yan."],
            "fun": ["", "Game, eto na.", "Uy, {name}.", "Listen to this."],
            "warm": ["", "Uy.", "Aww, {name}.", "Hmm."],
            "calm": ["", "Okay.", "Hmm.", "Gets kita, {name}."],
        },
        "malambing": {
            "about": ["Aww.", "Hehe, {name}.", "Uy, gusto ko 'yang tanong.", "Hmm."],
            "fun": ["Hehe.", "Psst, {name}.", "Okay, isang cute.", "Uy."],
            "warm": ["Aww, {name}.", "Uy.", "Hay.", "Uy, ikaw."],
            "calm": ["Uy.", "Ay, {name}.", "Okay.", "Hmm."],
        },
        "diretso": {
            "about": ["", "Short answer:", "Okay.", "Easy."],
            "fun": ["", "Okay.", "Eto:", "Isa:"],
            "warm": ["", "Okay.", "Honest answer:", "{name}."],
            "calm": ["", "Okay.", "Noted.", "{name}."],
        },
    },
}


def tagged(xs: list) -> list[tuple]:
    return [(x[0], x[1]) if isinstance(x, tuple) else (None, x) for x in xs]


_WORD = re.compile(r"[a-z']+")
# Core na nagsisimula na sa sariling simula ("Hmm, …", "Okay. …") → walang dagdag.
_INTERJ = {"hmm", "aww", "uy", "ay", "oh", "hay", "okay", "sige", "nope", "yay", "hehe",
           "mm", "hey", "honestly", "totoo", "wow", "yes", "oo"}


def clash(opener: str, core: str) -> bool:
    """"Hmm." + "Hmm, ang snooze…", "Okay." + "Okay lang…", "Ay, gusto ko 'yang
    tanong." + "Gusto ko 'yung…" → pareho ang salita sa simula = pangit."""
    o = set(_WORD.findall(opener.lower().replace("{name}", ""))) - {"'"}
    head = _WORD.findall(core.lower())[:3]
    if head and head[0] in _INTERJ:
        return True  # "Uy. Hmm, walang…", "Hey. Okay. I can tell…" → walang simula
    return any(w in o for w in head)


def expand(cores: list[tuple], borrowed: list[tuple], openers: list[str], style: str,
           tone: str, seed_key: str, taken: set) -> list[tuple]:
    """Pareho ng gen_wave1.expand, pero TARGET = 12 at NAME_MAX ng small talk."""
    rng = random.Random(zlib.crc32(seed_key.encode("utf-8")))
    non_empty = [o for o in openers if o]
    combos = [(t, gen_wave1.join(o, c)) for t, c in cores for o in non_empty if not clash(o, c)]
    combos += [(t, gen_wave1.join(o, c)) for t, c in borrowed for o in non_empty if not clash(o, c)]
    rng.shuffle(combos)

    out, seen, names = [], set(), 0
    max_names = max(1, int(TARGET * NAME_MAX[style]))

    def add(tag, text) -> None:
        nonlocal names
        n = check_hope.norm(text)
        if n in seen or n in taken or not gen_wave1.ok_line(text, style, tone, "smalltalk"):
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
        if len(out) >= TARGET:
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
    for kind, k in KINDS.items():
        for lang in LANGS:
            taken = {check_hope.norm(g["zoe"]) for g in gold
                     if g["section"] == "smalltalk" and g["slot"] == kind and g["lang"] == lang}
            cells = k["lines"][lang]
            for style in STYLES:
                cores = tagged(cells[style])
                borrowed = tagged(cells["default"]) if style == "malambing" else []
                if style == "malambing":
                    borrowed = [(h, t) for h, t in borrowed if h in (None, "wholesome", "corny_hugot")]
                key = f"st.{kind}.{lang}.{style}"
                items = expand(cores, borrowed, OPEN[lang][style][k["fam"]], style,
                               k["tone"], key, taken)
                if style == "malambing" and kind not in NO_HEARTS:
                    items = add_hearts(items, key)
                if len(items) < 8:
                    print(f"  ⚠ {key}: {len(items)} lang (kulang ang cores)")
                for i, (tag, text) in enumerate(items, 1):
                    packs[lang].append({
                        "id": f"st.{kind}.{LANG_ID[lang]}.{style}.{i:02d}",
                        "section": "smalltalk",
                        "slot": kind,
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
    gold = check_hope.load_gold()
    packs = build(gold)
    total = 0
    for lang in LANGS:
        path = OUT / lang / f"{PACK}.json"
        gen_wave1.write_json(path, {"pack": PACK, "version": 1, "wave": "h4c", "lang": lang,
                                    "lines": packs[lang]})
        total += len(packs[lang])
        print(f"  {path.relative_to(check_hope.ROOT).as_posix()}  {len(packs[lang])} linya")
    print(f"smalltalk: {len(KINDS)} kinds · {total} linya")
    rep = check_hope.check_set([l for p in packs.values() for l in p])
    check_hope.print_report(rep)
    return 1 if rep.errors else 0


if __name__ == "__main__":
    sys.exit(main())