#!/usr/bin/env python3
"""ZoeHope H1b — Wave 1: gumagawa ng packs para sa 5 topics.

Takbuhin (mula sa project root):
    python tool/hope/gen_wave1.py                # lahat ng 5 topics
    python tool/hope/gen_wave1.py overwhelmed    # isang topic lang (isang batch)

Isinusulat:
    assets_src/hope/{english,tagalog,both}/wave1_<topic>.json
    assets_src/hope/phrases/wave1.json   (phrase bank ng user, lahat ng topics)

Ang laman ay nasa tool/hope/wave1/<topic>.py (sinulat nang kamay):
  LINES[step][lang][style] = mga "core" na linya
    • lighten:      (humor, linya)
    • action_offer: (action, linya)
  PHRASES[lang] = paano sinasabi ng user ang topic

Bawat slot (topic.step × lang × style) ay nagiging ~27 variants:
  core lang  +  [simula] + core  (simula ayon sa step at style, sa ibaba)
  malambing: kasama rin ang mga default core na may malambing na simula,
             at ~1 sa 3 ay may 💜 sa dulo (kapag walang emoji pa).
Laging pareho ang labas (may seed bawat slot), kaya pareho ang packs sa PC
ni AC at dito.

Pagkatapos: python tool/hope/build_hope_db.py  (dadaan sa check_hope)
"""
from __future__ import annotations

import importlib
import json
import random
import re
import sys
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402

ROOT = check_hope.ROOT
OUT = ROOT / "assets_src" / "hope"
TOPICS = ["overwhelmed", "procrastination", "work_tired", "self_doubt", "comeback"]
STEPS = check_hope.STEPS
LANGS = ["english", "tagalog", "both"]
LANG_ID = {"english": "en", "tagalog": "tl", "both": "mix"}
STYLES = ["default", "diretso", "malambing"]

TARGET = 27          # variants bawat slot
NAME_MAX = {"default": 0.25, "malambing": 0.3, "diretso": 0.12}
HEART_SHARE = 0.34   # malambing: bahagi na may 💜 sa dulo

# Aprubado ni AC ang Wave 1 (2026-12-08): 4,311 / 4,311 ✅ sa Sheet
# "ZoeHope H1b — Wave 1 Review" (buo ang ask / action_offer / close, ~15% sample
# ng iba). Kapag binago ang isang core, gawing False ulit hanggang ma-review.
REVIEWED = True

# ───────────────────────── Mga simula (openers) ─────────────────────────
# OPEN[lang][style][family]. "" = walang simula (laging kasama, nasa unahan).
# family: ack_down / ack_neutral / ack_up, ask, listen, advice, lighten, offer,
#         close_down / close_neutral / close_up
OPEN = {
    "english": {
        "default": {
            "ack_down": ["", "Hey.", "Oh, {name}.", "I hear you."],
            "ack_neutral": ["", "Hey.", "Okay, {name}.", "I get it."],
            "ack_up": ["", "Hey!", "Oh, {name}!", "Look at you."],
            "ask": ["", "Okay.", "So, {name}.", "Your call."],
            "listen": ["", "Okay.", "Go on.", "I'm here, {name}."],
            "advice": ["", "Here's an idea.", "Try this, {name}.", "Small idea."],
            "lighten": ["", "Okay, here's one.", "Hear me out.", "Real talk."],
            "offer": ["", "Okay.", "Here's what I can do.", "{name}, one idea."],
            "close_down": ["", "Okay.", "Alright, {name}.", "Hey."],
            "close_neutral": ["", "Okay.", "Alright, {name}.", "Deal."],
            "close_up": ["", "Okay!", "Alright, {name}!", "Nice."],
        },
        "malambing": {
            "ack_down": ["Aww.", "Oh, {name}…", "Hey, come here.", "Oh no."],
            "ack_neutral": ["Aww.", "Hey, {name}.", "Oh, I know.", "Mm, I get it."],
            "ack_up": ["Aww!", "Oh, {name}!", "Hey, you!", "Yay!"],
            "ask": ["Hey, {name}.", "No rush.", "Take your time.", "Only if you want."],
            "listen": ["Take your time.", "I'm right here.", "No rush, {name}.", "Slowly."],
            "advice": ["Here's a gentle idea.", "Maybe this helps, {name}.", "Just a thought.", "Softly now."],
            "lighten": ["Hehe.", "Psst, {name}.", "Okay, a little smile.", "Wait, wait."],
            "offer": ["No pressure, {name}.", "I can help.", "Only if it helps.", "Here for you."],
            "close_down": ["Hey, {name}.", "Okay.", "Always here.", "Rest easy."],
            "close_neutral": ["Hey, {name}.", "Okay.", "Psst.", "You know what?"],
            "close_up": ["Aww, {name}.", "Okay!", "Yay.", "So proud."],
        },
        "diretso": {
            "ack_down": ["", "Okay.", "Got it.", "{name}."],
            "ack_neutral": ["", "Okay.", "Got it.", "Noted."],
            "ack_up": ["", "Nice.", "Good.", "{name}."],
            "ask": ["", "Okay.", "Quick one.", "Pick one."],
            "listen": ["", "Okay.", "Go.", "Listening."],
            "advice": ["", "Tip:", "Next:", "Try:"],
            "lighten": ["", "Okay.", "Honestly.", "Real talk."],
            "offer": ["", "Okay.", "Quick offer.", "Idea."],
            "close_down": ["", "Okay.", "Noted.", "{name}."],
            "close_neutral": ["", "Okay.", "Go.", "Noted."],
            "close_up": ["", "Nice.", "Good.", "{name}."],
        },
    },
    "tagalog": {
        "default": {
            "ack_down": ["", "Uy.", "Hay, {name}.", "Naiintindihan kita."],
            "ack_neutral": ["", "Uy.", "Sige, {name}.", "Gets ko."],
            "ack_up": ["", "Uy!", "Ay, {name}!", "Tingnan mo nga naman."],
            "ask": ["", "Sige.", "O, {name}.", "Ikaw ang bahala."],
            "listen": ["", "Sige.", "Tuloy lang.", "Nandito ako, {name}."],
            "advice": ["", "Subukan natin 'to.", "Ito, {name}.", "Maliit na ideya."],
            "lighten": ["", "Teka, may naisip ako.", "Pakinggan mo 'to.", "Seryoso 'to."],
            "offer": ["", "Sige.", "Ito ang kaya kong gawin.", "{name}, may ideya ako."],
            "close_down": ["", "Sige.", "O sige, {name}.", "Uy."],
            "close_neutral": ["", "Sige.", "O sige, {name}.", "Usapan 'yan."],
            "close_up": ["", "Ayos!", "O sige, {name}!", "Galing."],
        },
        "malambing": {
            "ack_down": ["Uy, {name}…", "Hay.", "Halika nga.", "Naku."],
            "ack_neutral": ["Uy.", "Hay, {name}.", "Alam ko 'yan.", "Gets na gets kita."],
            "ack_up": ["Uy!", "Ay, {name}!", "Grabe ka!", "Ang saya ko."],
            "ask": ["Uy, {name}.", "Walang madalian.", "Dahan-dahan lang.", "Kung gusto mo lang."],
            "listen": ["Dahan-dahan lang.", "Nandito lang ako.", "Walang madalian, {name}.", "Sige lang."],
            "advice": ["Ito, baka makatulong.", "Kung okay lang sa'yo, {name}.", "Mungkahi lang.", "Dahan-dahan lang."],
            "lighten": ["Hehe.", "Psst, {name}.", "Teka lang.", "Ngiti muna tayo nang konti."],
            "offer": ["Walang pressure, {name}.", "Tutulungan kita.", "Kung makakatulong lang.", "Dahan-dahan lang."],
            "close_down": ["Uy, {name}.", "Sige.", "Nandito lang ako.", "Pahinga ka, ha."],
            "close_neutral": ["Uy, {name}.", "Sige.", "Alam mo?", "Psst."],
            "close_up": ["Ay, {name}.", "Sige!", "Yehey.", "Proud ako."],
        },
        "diretso": {
            "ack_down": ["", "Sige.", "Gets.", "{name}."],
            "ack_neutral": ["", "Sige.", "Gets.", "Okay."],
            "ack_up": ["", "Ayos.", "Galing.", "{name}."],
            "ask": ["", "Sige.", "Mabilis lang.", "Pili ka."],
            "listen": ["", "Sige.", "Tuloy.", "Nakikinig ako."],
            "advice": ["", "Tip:", "Sunod:", "Subukan:"],
            "lighten": ["", "Sige.", "Totoo lang.", "Seryoso."],
            "offer": ["", "Sige.", "Alok lang.", "Ideya."],
            "close_down": ["", "Sige.", "Okay.", "{name}."],
            "close_neutral": ["", "Sige.", "Tara.", "Okay."],
            "close_up": ["", "Ayos.", "Galing.", "{name}."],
        },
    },
    "both": {
        "default": {
            "ack_down": ["", "Uy.", "Hala, {name}.", "Gets kita."],
            "ack_neutral": ["", "Uy.", "Okay, {name}.", "Gets ko 'yan."],
            "ack_up": ["", "Uy!", "Wow, {name}!", "Look at you."],
            "ask": ["", "Okay.", "So, {name}.", "Ikaw bahala."],
            "listen": ["", "Sige.", "Go lang.", "Nandito ako, {name}."],
            "advice": ["", "Try natin 'to.", "Ito, {name}.", "Small idea lang."],
            "lighten": ["", "Wait, may naisip ako.", "Hear me out.", "Real talk."],
            "offer": ["", "Okay.", "Ito kaya ko.", "{name}, idea lang."],
            "close_down": ["", "Okay.", "Sige, {name}.", "Uy."],
            "close_neutral": ["", "Okay.", "Sige, {name}.", "Deal."],
            "close_up": ["", "Nice!", "Sige, {name}!", "Ayos."],
        },
        "malambing": {
            "ack_down": ["Aww, {name}…", "Hay.", "Uy, come here.", "Gets na gets kita."],
            "ack_neutral": ["Aww.", "Uy, {name}.", "Alam ko 'yan.", "Same feels."],
            "ack_up": ["Aww!", "Uy, {name}!", "Grabe ka!", "Kilig ako for you."],
            "ask": ["Uy, {name}.", "No rush.", "Dahan-dahan lang.", "Kung gusto mo lang."],
            "listen": ["Take your time.", "Nandito lang ako.", "No rush, {name}.", "Sige lang."],
            "advice": ["Gentle idea lang.", "Baka makatulong, {name}.", "Suggestion lang.", "Dahan-dahan lang."],
            "lighten": ["Hehe.", "Psst, {name}.", "Wait lang.", "Smile ka muna nang konti."],
            "offer": ["No pressure, {name}.", "Tutulungan kita.", "Kung makakatulong lang.", "Dahan-dahan lang."],
            "close_down": ["Uy, {name}.", "Okay.", "Nandito lang ako.", "Rest ka, ha."],
            "close_neutral": ["Uy, {name}.", "Okay.", "Alam mo?", "Psst."],
            "close_up": ["Aww, {name}.", "Okay!", "Yay.", "So proud."],
        },
        "diretso": {
            "ack_down": ["", "Okay.", "Gets.", "{name}."],
            "ack_neutral": ["", "Okay.", "Gets.", "Noted."],
            "ack_up": ["", "Nice.", "Ayos.", "{name}."],
            "ask": ["", "Okay.", "Quick one.", "Pili ka."],
            "listen": ["", "Sige.", "Go.", "Listening."],
            "advice": ["", "Tip:", "Next:", "Try:"],
            "lighten": ["", "Okay.", "Real talk.", "Honestly."],
            "offer": ["", "Okay.", "Offer lang.", "Idea."],
            "close_down": ["", "Okay.", "Sige.", "{name}."],
            "close_neutral": ["", "Okay.", "Go.", "Sige."],
            "close_up": ["", "Nice.", "Ayos.", "{name}."],
        },
    },
}

FAMILY = {"ask": "ask", "listen": "listen", "advice": "advice", "lighten": "lighten",
          "action_offer": "offer"}


def family(step: str, flavor: str) -> str:
    if step in ("ack", "close"):
        return f"{step}_{flavor}"
    return FAMILY[step]


# ───────────────────────── Paggawa ─────────────────────────

def join(opener: str, core: str) -> str:
    if not opener:
        return core
    if opener.endswith(":"):
        # "Tip:" + "Write it down." → "Tip: Write it down."
        return f"{opener} {core}"
    return f"{opener} {core}"


def ok_line(text: str, style: str, tone: str, step: str) -> bool:
    em = check_hope.emojis(text)
    if len(em) > 1:
        return False
    if style == "diretso" and em:
        return False
    cap = check_hope.MAX_WORDS_DIRETSO if style == "diretso" else check_hope.MAX_WORDS
    if check_hope.words(text) > cap:
        return False
    if text.count("?") > 1:
        return False
    if text.count("{name}") > 1:
        return False
    return True


def expand(cores: list, borrowed: list, openers: list[str], style: str, tone: str,
           step: str, seed_key: str, taken: set) -> list[tuple]:
    """cores / borrowed = [(tag, text)]. Ibinabalik ang [(tag, text)] na ~TARGET.

    [taken] = norm ng mga linyang nagamit na sa slot na ito (gold + ibang
    style), para walang doble sa iisang topic.step × wika.
    """
    rng = random.Random(zlib.crc32(seed_key.encode("utf-8")))
    non_empty = [o for o in openers if o]
    plain = [(t, c) for t, c in cores]
    combos = [(t, join(o, c)) for t, c in cores for o in non_empty]
    # Ang hiram (default core sa malambing) ay laging may simula.
    combos += [(t, join(o, c)) for t, c in borrowed for o in non_empty]
    rng.shuffle(combos)

    out, seen = [], set()
    names = 0
    max_names = int(TARGET * NAME_MAX[style])

    def add(tag, text) -> bool:
        nonlocal names
        n = check_hope.norm(text)
        if n in seen or n in taken:
            return False
        if not ok_line(text, style, tone, step):
            return False
        has_name = "{name}" in text
        if has_name and names >= max_names:
            return False
        seen.add(n)
        names += has_name
        out.append((tag, text))
        return True

    for tag, text in plain:
        add(tag, text)
    for tag, text in combos:
        if len(out) >= TARGET:
            break
        add(tag, text)
    taken |= seen
    return out


def add_hearts(items: list[tuple], tone: str, seed_key: str) -> list[tuple]:
    """Malambing: ~1/3 ng walang emoji ay may 💜 sa dulo."""
    rng = random.Random(zlib.crc32(("heart" + seed_key).encode("utf-8")))
    out = []
    for tag, text in items:
        if not check_hope.emojis(text) and rng.random() < HEART_SHARE:
            t2 = f"{text} 💜"
            if check_hope.words(t2) <= check_hope.MAX_WORDS:
                text = t2
        out.append((tag, text))
    return out


def load_topic(topic: str, package: str = "wave1"):
    return importlib.import_module(f"{package}.{topic}")


def build_topic(topic: str, gold: list[dict], package: str = "wave1",
                id_prefix: str = "w1", reviewed: bool | None = None) -> tuple[dict, dict]:
    """[package] = folder ng topic modules (wave1 / wave2); [id_prefix] = simula
    ng id (w1 / w2); [reviewed] = None → REVIEWED ng Wave 1. Ginagamit din ng
    gen_wave2.py."""
    reviewed = REVIEWED if reviewed is None else reviewed
    mod = load_topic(topic, package)
    packs = {lang: [] for lang in LANGS}
    # H4a-2: pwedeng may sariling STEPS ang module (hal. small_win: walang
    # advice / lighten). Wala → lahat ng STEPS (pareho ang labas ng Wave 1).
    for step in getattr(mod, "STEPS", STEPS):
        for lang in LANGS:
            taken = {check_hope.norm(g["zoe"]) for g in gold
                     if g["slot"] == f"{topic}.{step}" and g["lang"] == lang}
            cells = mod.LINES[step][lang]
            for style in STYLES:
                def tagged(xs):
                    if step in ("lighten", "action_offer"):
                        return [(a, b) for a, b in xs]
                    return [(None, x) for x in xs]

                cores = tagged(cells[style])
                borrowed = tagged(cells["default"]) if style == "malambing" else []
                if step == "lighten":
                    # Malambing: wholesome / malambot na corny lang (Character Bible §2).
                    borrowed = [(h, t) for h, t in borrowed if h in ("wholesome", "corny_hugot")]
                fam = family(step, mod.FLAVOR)
                openers = mod.OPEN_OVERRIDE.get((step, lang, style)) if hasattr(mod, "OPEN_OVERRIDE") else None
                openers = openers or OPEN[lang][style][fam]
                key = f"{topic}.{step}.{lang}.{style}"
                items = expand(cores, borrowed, openers, style, mod.TONE, step, key, taken)
                if style == "malambing":
                    items = add_hearts(items, mod.TONE, key)
                if len(items) < 20:
                    print(f"  ⚠ {key}: {len(items)} lang (kulang ang cores)")
                mood = mod.LIGHTEN_MOOD if step == "lighten" else mod.MOOD
                for i, (tag, text) in enumerate(items, 1):
                    packs[lang].append({
                        "id": f"{id_prefix}.{topic}.{step}.{LANG_ID[lang]}.{style}.{i:02d}",
                        "section": "topic",
                        "slot": f"{topic}.{step}",
                        "topic": topic,
                        "step": step,
                        "user_tone": mod.TONE,
                        "zoe_mood": mood,
                        "style": style,
                        "lang": lang,
                        "humor": tag if step == "lighten" else None,
                        "action": tag if step == "action_offer" else None,
                        "user": None,
                        "zoe": text,
                        "reviewed": reviewed,
                    })
    return packs, mod.PHRASES


def write_json(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
        f.write("\n")


def main(argv: list[str]) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    topics = argv or TOPICS
    for t in topics:
        if t not in TOPICS:
            print(f"Hindi kilalang topic: {t}  (pwede: {', '.join(TOPICS)})")
            return 2
    gold = check_hope.load_gold()

    phrases_path = OUT / "phrases" / "wave1.json"
    phrases = {"pack": "wave1", "version": 1, "topics": {}}
    if phrases_path.exists():
        phrases = check_hope.load_json(phrases_path)

    total = 0
    for topic in topics:
        packs, ph = build_topic(topic, gold)
        n = 0
        for lang, lines in packs.items():
            write_json(OUT / lang / f"wave1_{topic}.json", {
                "pack": f"wave1_{topic}", "version": 1, "wave": 1, "lang": lang, "lines": lines,
            })
            n += len(lines)
        phrases["topics"][topic] = ph
        nph = sum(len(v) for v in ph.values())
        print(f"✔ {topic}: {n:,} linya · {nph} phrases")
        total += n
    # ayos ng topics = ayos ng TOPICS
    phrases["topics"] = {t: phrases["topics"][t] for t in TOPICS if t in phrases["topics"]}
    write_json(phrases_path, phrases)
    print(f"→ {total:,} linya. Sunod: python tool/hope/build_hope_db.py")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))