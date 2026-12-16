#!/usr/bin/env python3
"""ZoeHope H5c — Follow-ups: gumagawa ng pack ng mga kasunod na sagot.

Takbuhin (mula sa project root):
    python tool/hope/gen_follow.py

Isinusulat:
    assets_src/hope/{english,tagalog,both}/follow_h5c.json   (section "topic")
    assets_src/hope/phrases/follow_h5c.json   (phrase bank; "active": false —
        ang `phrases` table ay binabasa ng TopicDetector, at hindi topic ang
        mga ito. Para sa FollowUpRules + bench sa H5d, at LoRA v2.)

Ang laman ay nasa tool/hope/follow/ (sinulat nang kamay):
    shared.py  mga simula · linyang pang-lahat (ANY) · phrase bank
    work.py    overwhelmed · procrastination · work_tired · boss_coworker
    mind.py    focus_study · sleep_habits · decision · motivation_low ·
               big_day_tomorrow
    heart.py   self_doubt · comparison · lonely · comeback · small_win

Mga step (pagkatapos ng listen / advice / lighten, sa halip na laging close):
    more_1 · more_2   nagkukuwento pa ang user (ika-1, ika-2 turn)
    more_3            ika-3 turn: ituloy pa, o may susubukan na?  ("any" lang)
    what_if · didnt_help · better · worse · ask_opinion · thanks · reopen

  slot = <topic>.<step>; topic "any" = walang topic (pagkatapos ng linya ng
         Mood matrix), at siya ring fallback kapag walang slot ang topic
  id   = fu.<topic>.<step>.<en|tl|mix>.<style>.NN

⚠ Para sa H5d (HopeFlow):
  • more_3 → laging "any.more_3"; sa small_win, 🏆 save_win ang kasunod ng
    more_2 (gaya ngayon), hindi more_3.
  • didnt_help → chips ng IBANG pagpipilian (wala sa linya kung alin).
  • worse → CrisisGuard muna, gaya ng lahat ng mensahe.
  • ask_opinion → kapag wala pang advice, advice step muna.

REVIEWED = aprubado na ni AC sa Sheet "ZoeHope H5c — Follow-ups" (2026-12-16:
789 linya + 88 simula, lahat OK). Kapag binago ang isang linya, gawing False ulit
hanggang ma-review.

Pagkatapos: check_embed.py, tapos build_hope_db.py (dadaan sa check_hope)
"""
from __future__ import annotations

import importlib
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402
import gen_mood  # noqa: E402
import gen_wave1  # noqa: E402

# Ayon sa module name, para walang "Import could not be resolved" sa VS Code.
shared = importlib.import_module("follow.shared")
work = importlib.import_module("follow.work")
mind = importlib.import_module("follow.mind")
heart = importlib.import_module("follow.heart")

REVIEWED = True

PACK = "follow_h5c"
OUT = gen_wave1.OUT
LANGS = gen_wave1.LANGS
LANG_ID = gen_wave1.LANG_ID
STYLES = ["default", "malambing", "diretso"]
TARGET = {"default": 16, "malambing": 16, "diretso": 12}
STEPS = check_hope.FOLLOW_STEPS
ANY = check_hope.FOLLOW_ANY

TOPICS: dict[str, dict] = {**work.TOPICS, **mind.TOPICS, **heart.TOPICS}
# Ayos ng Wave 1 + Wave 2.
ORDER = ["overwhelmed", "procrastination", "work_tired", "self_doubt", "comeback",
         "focus_study", "sleep_habits", "decision", "motivation_low", "big_day_tomorrow",
         "comparison", "lonely", "boss_coworker", "small_win"]
# Hindi humihiram sa shared.ANY (masaya ang usapan).
OWN_ONLY = {"small_win"}
# Bilang ng hilera → ilan ang default / malambing / diretso.
SHAPE = {5: (2, 1, 2), 8: (3, 2, 3)}
# Unahin ang sariling linya ng topic bago ang linyang pang-lahat.
OWN, GENERAL, BORROWED = 0, 1.6, 2

# Mga simula: [wika][style][grupo] (binabasa rin ng check_embed.follow_openers).
OPEN = {lang: {st: {g: [r[i] for r in rows[st]] for g, rows in shared.OPENERS.items()}
               for st in STYLES}
        for i, lang in enumerate(LANGS)}


def split(rows: list) -> dict[str, list]:
    """Listahan ng hilera → {style: [(en, tl, mix)]}."""
    d, m, x = SHAPE[len(rows)]
    return {"default": rows[:d], "malambing": rows[d:d + m], "diretso": rows[d + m:d + m + x]}


def topic_base(topic: str) -> tuple[str | None, str]:
    """(tono ng user, mood ni Zoe) ng topic, mula sa Wave 1 / Wave 2 module."""
    if topic == ANY:
        return None, "gentle"
    for package in ("wave1", "wave2"):
        if (HERE / package / f"{topic}.py").exists():
            m = importlib.import_module(f"{package}.{topic}")
            return m.TONE, "content" if m.MOOD == "focused" else m.MOOD
    raise KeyError(topic)


def feeling(topic: str, step: str) -> tuple[str | None, str]:
    """(user_tone, zoe_mood) ng isang slot."""
    tone, mood = topic_base(topic)
    if step == "what_if":
        return "worried", "gentle"
    if step == "didnt_help":
        return tone if tone not in (None, "happy") else "neutral", "sorry"
    if step == "better":
        return "happy", "happy"
    if step == "worse":
        return tone if tone in check_hope.DOWN | {"tired", "stressed"} else "sad", "gentle"
    if step == "thanks":
        return "neutral", "content"
    if step == "reopen":
        return "neutral", "content"
    return tone, mood


def cores(topic: str, step: str, i: int, style: str) -> list[tuple]:
    """[(prio, humor, core)] para sa isang cell. [i] = index ng wika."""
    own = split(TOPICS[topic][step]) if topic != ANY else shared.ANY[step]
    general = {} if topic == ANY or topic in OWN_ONLY else shared.ANY[step]
    out = [(OWN, None, r[i]) for r in own[style]]
    out += [(GENERAL, None, r[i]) for r in general.get(style, [])]
    if style == "malambing":        # hiram sa default, laging may malambing na simula
        out += [(BORROWED, None, r[i]) for r in own["default"]]
        out += [(BORROWED, None, r[i]) for r in general.get("default", [])]
    return out


def user_line(topic: str, step: str, i: int) -> str:
    own = TOPICS[topic].get("user", {}) if topic != ANY else {}
    return own.get(step, shared.USER[step])[i]


def steps_of(topic: str) -> list[str]:
    return [s for s in STEPS if topic == ANY or s != check_hope.FOLLOW_ANY_ONLY]


def build() -> dict[str, list[dict]]:
    packs: dict[str, list[dict]] = {lang: [] for lang in LANGS}
    for topic in [ANY, *ORDER]:
        for step in steps_of(topic):
            tone, mood = feeling(topic, step)
            group = shared.GROUP[step]
            for i, lang in enumerate(LANGS):
                taken: set = set()
                for style in STYLES:
                    key = f"fu.{topic}.{step}.{lang}.{style}"
                    items = gen_mood.pick_pair(
                        key, cores(topic, step, i, style), ["", *OPEN[lang][style][group]],
                        style, tone, taken, TARGET[style], check_hope.MAX_WORDS)
                    if style == "malambing":
                        items = gen_mood.add_hearts(items, key)
                    for n, (humor, text) in enumerate(items, 1):
                        packs[lang].append({
                            "id": f"fu.{topic}.{step}.{LANG_ID[lang]}.{style}.{n:02d}",
                            "section": "topic",
                            "slot": f"{topic}.{step}",
                            "topic": topic,
                            "step": step,
                            "user_tone": tone,
                            "zoe_mood": mood,
                            "style": style,
                            "lang": lang,
                            "humor": humor,
                            "action": None,
                            "user": user_line(topic, step, i),
                            "zoe": text,
                            "reviewed": REVIEWED,
                        })
    return packs


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if sorted(ORDER) != sorted(TOPICS) or set(ORDER) != set(check_hope.ITEM_ACTIONS):
        print("✗ ORDER ≠ follow modules / check_hope.ITEM_ACTIONS")
        return 1
    packs = build()
    everything: list[dict] = []
    for lang in LANGS:
        path = OUT / lang / f"{PACK}.json"
        gen_wave1.write_json(path, {"pack": PACK, "version": 1, "wave": "h5c", "lang": lang,
                                    "lines": packs[lang]})
        everything += packs[lang]
        print(f"  {path.relative_to(check_hope.ROOT).as_posix()}  {len(packs[lang]):,} linya")
    ph = {f"follow.{kind}": {lang: [r[i] for r in rows] for i, lang in enumerate(LANGS)}
          for kind, rows in shared.PHRASES.items()}
    gen_wave1.write_json(OUT / "phrases" / f"{PACK}.json",
                         {"pack": PACK, "version": 1, "active": False, "topics": ph})
    nph = sum(len(v) for langs in ph.values() for v in langs.values())
    print(f"{PACK}: {len(ORDER)} topics + any · {len({l['slot'] for l in everything})} slots · "
          f"{len(everything):,} linya · {nph} phrases (hindi pa active)"
          + ("" if REVIEWED else "  ← HINDI PA APRUBADO"))
    rep = check_hope.check_set(everything)
    rep.merge(check_hope.check_follow_coverage(everything))
    check_hope.print_report(rep)
    return 1 if rep.errors else 0


if __name__ == "__main__":
    sys.exit(main())