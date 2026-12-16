#!/usr/bin/env python3
"""ZoeHope H5b — Mood matrix: gumagawa ng mood pack.

Takbuhin (mula sa project root):
    python tool/hope/gen_mood.py

Isinusulat (dalawang pack: mood_h5b1 = sitwasyon 1–10, mood_h5b2 = 11–20):
    assets_src/hope/{english,tagalog,both}/<pack>.json   (section "mood")
    assets_src/hope/phrases/<pack>.json   (phrase bank; "active": false —
        ang `phrases` table ay binabasa ng TopicDetector, at hindi topic ang
        mga ito. Gagamitin sa follow-up / mood bench at LoRA v2.)

Ang laman ay nasa tool/hope/mood/ (sinulat nang kamay):
    bridges.py  mga simula ayon sa mood ni Zoe × tono ng user
    heavy.py    vent_general · masking · mixed · self_blame · missing_someone
    light.py    unwell · bored · excited · nervous · grateful
    events.py   down_streak · back_after_gone · late_night · after_zoe_mistake ·
                done_but_tired · overdue_pile
    quiet.py    calm · morning_low · short_sigh · crying
    tears.py    mga simula kapag umiiyak (grupong "tears")
    rows.py     katulong: (English, Tagalog, Taglish) na magkakatabi

Bawat sitwasyon × mood ni Zoe × tono ng user × wika × style ay may sariling
mga linya:  simula (mood) + core (sitwasyon + tono).

  id   = md.<sitwasyon>.<mood>.<tono>.<en|tl|mix>.<style>.NN
  slot = <sitwasyon>; ang mood at tono ay nasa zoe_mood / user_tone, kaya
         gumagana ang fallback ng HopeRepo (exact → no_tone → no_mood …)

⚠ Para sa H5d picker: ang zoe_mood dito ay ang mood ni Zoe BAGO ang mensahe
ng user. Sa ChatPreviewBrain.reply, ginagawang gentle ang _mood kapag mabigat
ang tono — kung iyon ang ipapasa, gentle lang ang lalabas. focused → content.

H5b-2: hindi lahat ng sitwasyon ay may anim na mood (check_hope.MOOD_MOODS).
Hal. ang late_night ay walang content (sleepy na si Zoe sa oras na iyon).
Kapag wala sa listahan ang mood ni Zoe, ang UNANG mood sa listahan ang
gagamitin ng H5d picker.

"reviewed" sa PACKS = aprubado na ni AC sa review Sheet ng pack na iyon.

Pagkatapos: check_embed.py, tapos build_hope_db.py (dadaan sa check_hope)
"""
from __future__ import annotations

import collections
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

# Ayon sa module name, para walang "Import could not be resolved" sa VS Code.
bridges = importlib.import_module("mood.bridges")
heavy = importlib.import_module("mood.heavy")
light = importlib.import_module("mood.light")
events = importlib.import_module("mood.events")
quiet = importlib.import_module("mood.quiet")
tears = importlib.import_module("mood.tears")

OUT = gen_wave1.OUT
LANGS = ["english", "tagalog", "both"]
STYLES = ["default", "malambing", "diretso"]
LANG_ID = gen_wave1.LANG_ID
TARGET = {"default": 11, "malambing": 11, "diretso": 9}
NAME_MAX = {"default": 0.25, "malambing": 0.3, "diretso": 0.12}
HEART_SHARE = 0.3

# Mga simula: bridges.py (down / flat / up) + tears.py (tears).
OPEN = {lang: {st: {mood: {**groups, "tears": tears.TEARS[lang][st][mood]}
                    for mood, groups in bridges.OPEN[lang][st].items()}
               for st in STYLES}
        for lang in LANGS}
SITUATIONS: dict[str, dict] = {**heavy.SITUATIONS, **light.SITUATIONS,
                               **events.SITUATIONS, **quiet.SITUATIONS}
# Ayos ayon sa plan (H5 §2).
PACKS = [
    {"pack": "mood_h5b1", "wave": "h5b1", "reviewed": True,
     "order": ["vent_general", "masking", "mixed", "unwell", "bored", "excited", "nervous",
               "self_blame", "missing_someone", "grateful"]},
    {"pack": "mood_h5b2", "wave": "h5b2", "reviewed": True,
     "order": ["calm", "down_streak", "back_after_gone", "late_night", "after_zoe_mistake",
               "done_but_tired", "overdue_pile", "morning_low", "short_sigh", "crying"]},
]

GROUP = {"happy": "up", "neutral": "flat"}      # iba pa = down
NO_HUMOR_MOODS = check_hope.MOOD_NO_HUMOR       # gentle / sorry: walang biro

_WORD = re.compile(r"[a-z'\-]+")
# Karaniwang salita na okay lang maulit sa simula at core.
_STOP = {
    "the", "and", "you", "your", "that", "this", "with", "for", "its", "it's", "i'm", "are",
    "but", "can", "here", "have", "what", "even", "just", "one", "me", "my", "to", "a", "of",
    "ang", "mga", "ako", "ikaw", "ka", "mo", "ko", "sa", "na", "at", "pero", "lang", "pa",
    "rin", "din", "'to", "'yan", "kahit", "dito", "rito", "natin", "tayo", "akin", "akong",
    "kang", "kita", "hindi", "kung", "pag", "may", "ng", "sa'yo", "siya", "ito", "niyan",
    "so", "like", "nito", "will", "still", "about", "isang", "pwedeng", "pwede", "wala",
    "walang", "muna", "more", "ngayon",
}


def _stem(w: str) -> str:
    return w.strip("-'")[:6]


def content_words(text: str) -> set[str]:
    return {_stem(w) for w in _WORD.findall(text.lower().replace("{name}", ""))
            if w not in _STOP and len(w) > 2}


def clash(opener: str, core: str) -> bool:
    """Parehong salita sa simula at core ("Rest a bit." + "Rest …") = pangit."""
    if opener and "{name}" in opener and "{name}" in core:
        return True
    return bool(content_words(opener) & content_words(core))


def tagged(xs: list) -> list[tuple]:
    return [(x[0], x[1]) if isinstance(x, tuple) else (None, x) for x in xs]


def group_of(sit: dict, tone: str) -> str:
    return sit.get("group", {}).get(tone) or GROUP.get(tone, "down")


def cell(sit: dict, lang: str, style: str, tone: str) -> list[tuple]:
    """[(prio, humor, core)] — 0 = sariling tono, 1 = lahat ng tono, 2 = hiram
    ng malambing sa default."""
    lines = sit["lines"][lang]
    out = [(0, h, t) for h, t in tagged(lines[tone][style])]
    out += [(1, h, t) for h, t in tagged(lines["any"][style])]
    if style == "malambing":
        for src in (tone, "any"):
            out += [(2, h, t) for h, t in tagged(lines[src]["default"])
                    if h in (None, "wholesome", "corny_hugot")]
    # Malungkot / inis / kinakabahan: 💜 (🌙) lang — alisin ang ☕ / ✨ ng "any".
    ok = check_hope.DOWN_EMOJI.get(tone)
    if ok is not None:
        out = [(p, h, t if all(e in ok for e in check_hope.emojis(t))
                else check_hope.EMOJI_RE.sub("", t).strip()) for p, h, t in out]
    return out


def pick_pair(key: str, cores: list[tuple], openers: list[str], style: str, tone: str,
              taken: set, target: int, max_words: int) -> list[tuple]:
    """Pipili ng [target] na simula + core, na pantay-pantay ang gamit ng bawat
    simula at core. Laging pareho ang labas (may seed)."""
    rng = random.Random(zlib.crc32(key.encode("utf-8")))
    max_names = max(1, int(target * NAME_MAX[style]))
    pool = []
    for o in openers:
        for prio, humor, core in cores:
            if not o and prio == 2:
                continue        # ang hiram ay laging may simula
            if o and clash(o, core):
                continue
            text = gen_wave1.join(o, core)
            if (gen_wave1.ok_line(text, style, tone, "mood")
                    and check_hope.words(text) <= max_words):
                pool.append((rng.random(), prio, humor, o, core, text))
    core_use: collections.Counter = collections.Counter()
    open_use: collections.Counter = collections.Counter()
    out, names = [], 0
    while pool and len(out) < target:
        pool.sort(key=lambda p: (core_use[p[4]] + (0.5 * p[1]) + open_use[p[3]] * 0.6, p[0]))
        _, _, humor, o, core, text = pool.pop(0)
        n = check_hope.norm(text)
        if n in taken:
            continue
        if "{name}" in text:
            if names >= max_names:
                continue
            names += 1
        taken.add(n)
        core_use[core] += 1
        open_use[o] += 1
        out.append((humor, text))
    return out


def add_hearts(items: list[tuple], key: str) -> list[tuple]:
    rng = random.Random(zlib.crc32(("heart" + key).encode("utf-8")))
    out = []
    for humor, text in items:
        if not check_hope.emojis(text) and rng.random() < HEART_SHARE:
            t2 = f"{text} 💜"
            if check_hope.words(t2) <= check_hope.MAX_WORDS:
                text = t2
        out.append((humor, text))
    return out


def build(pack: dict) -> dict[str, list[dict]]:
    packs: dict[str, list[dict]] = {lang: [] for lang in LANGS}
    for name in pack["order"]:
        sit = SITUATIONS[name]
        max_words = sit.get("max_words", check_hope.MAX_WORDS)
        for lang in LANGS:
            # Iisang slot ang buong sitwasyon: walang doble kahit iba ang mood / tono.
            taken: set = set()
            for style in STYLES:
                target = sit.get("target", TARGET)[style]
                for mood in check_hope.moods_of(name):
                    for tone in sit["tones"]:
                        key = f"md.{name}.{mood}.{tone}.{lang}.{style}"
                        cores = cell(sit, lang, style, tone)
                        if mood in NO_HUMOR_MOODS:
                            cores = [c for c in cores if c[1] is None]
                        if mood == "sleepy" and name in check_hope.MOOD_NIGHT_SLOTS:
                            cores = [c for c in cores
                                     if not check_hope.MOOD_NIGHT_SKIP.search(c[2].lower())]
                        items = pick_pair(key, cores, OPEN[lang][style][mood][group_of(sit, tone)],
                                          style, tone, taken, target, max_words)
                        if style == "malambing":
                            items = add_hearts(items, key)
                        for i, (humor, text) in enumerate(items, 1):
                            packs[lang].append({
                                "id": f"md.{name}.{mood}.{tone}.{LANG_ID[lang]}.{style}.{i:02d}",
                                "section": "mood",
                                "slot": name,
                                "topic": None,
                                "step": None,
                                "user_tone": tone,
                                "zoe_mood": mood,
                                "style": style,
                                "lang": lang,
                                "humor": humor,
                                "action": None,
                                "user": sit["user"][lang][tone],
                                "zoe": text,
                                "reviewed": pack["reviewed"],
                            })
    return packs


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    tones = {n: list(s["tones"]) for n, s in SITUATIONS.items()}
    order = [n for p in PACKS for n in p["order"]]
    if tones != check_hope.MOOD_SITUATIONS or sorted(order) != sorted(SITUATIONS):
        print("✗ check_hope.MOOD_SITUATIONS ≠ mood modules / PACKS")
        return 1
    everything: list[dict] = []
    for p in PACKS:
        pack, packs = p["pack"], build(p)
        total = 0
        for lang in LANGS:
            path = OUT / lang / f"{pack}.json"
            gen_wave1.write_json(path, {"pack": pack, "version": 1, "wave": p["wave"], "lang": lang,
                                        "lines": packs[lang]})
            total += len(packs[lang])
            everything += packs[lang]
            print(f"  {path.relative_to(check_hope.ROOT).as_posix()}  {len(packs[lang]):,} linya")
        ph = {n: SITUATIONS[n]["phrases"] for n in p["order"]}
        gen_wave1.write_json(OUT / "phrases" / f"{pack}.json",
                             {"pack": pack, "version": 1, "active": False, "topics": ph})
        nph = sum(len(v) for langs in ph.values() for v in langs.values())
        pairs = sum(len(tones[n]) * len(check_hope.moods_of(n)) for n in p["order"])
        print(f"{pack}: {len(p['order'])} sitwasyon · {pairs} mood × tono · {total:,} linya · "
              f"{nph} phrases (hindi pa active)"
              + ("" if p["reviewed"] else "  ← HINDI PA APRUBADO"))
    print(f"mood: {len(everything):,} linya lahat")
    rep = check_hope.check_set(everything)
    rep.merge(check_hope.check_mood_coverage(everything))
    check_hope.print_report(rep)
    return 1 if rep.errors else 0


if __name__ == "__main__":
    sys.exit(main())