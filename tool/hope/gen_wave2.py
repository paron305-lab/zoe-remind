#!/usr/bin/env python3
"""ZoeHope H4a — Wave 2: gumagawa ng packs para sa 9 na topics.

Takbuhin (mula sa project root):
    python tool/hope/gen_wave2.py                 # lahat ng topics na may module na
    python tool/hope/gen_wave2.py focus_study     # isang topic lang

Isinusulat:
    assets_src/hope/{english,tagalog,both}/wave2_<topic>.json
    assets_src/hope/phrases/wave2.json   (phrase bank ng user, lahat ng Wave 2 topics)

Pareho ang paraan ng Wave 1 (gen_wave1.build_topic): ang laman ay nasa
tool/hope/wave2/<topic>.py (sinulat nang kamay, LINES + PHRASES), at bawat
slot ay nagiging ~27 variants (core + simula). Ang id ay "w2.<topic>.…".

  H4a-1 (batch 1): focus_study, sleep_habits, decision, motivation_low, big_day_tomorrow
  H4a-2 (batch 2): comparison, lonely, boss_coworker, small_win

REVIEWED (sa ibaba) = mga topic na aprubado na ni AC sa review Sheet ng
batch (H4a-1: "ZoeHope H4a-1 — Wave 2 Review", H4a-2: "ZoeHope H4a-2 — Wave 2
Review"). Ginagamit din ng gen_wave2_actions.py para sa action lines ng mga
topic na iyon.

small_win (H4a-2) ay may sariling STEPS: ack · ask · listen · action_offer ·
close (positive flow, walang advice / lighten — desisyon ni AC sa H4 plan).

Pagkatapos: python tool/hope/gen_wave2_actions.py
            python tool/hope/build_hope_db.py  (dadaan sa check_hope)
"""
from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402
import gen_wave1  # noqa: E402

OUT = gen_wave1.OUT
BATCH1 = ["focus_study", "sleep_habits", "decision", "motivation_low", "big_day_tomorrow"]
BATCH2 = ["comparison", "lonely", "boss_coworker", "small_win"]
TOPICS = BATCH1 + BATCH2

# Pumapasok ba sa `phrases` table ng zoe_hope.db (TopicDetector)? False
# hanggang H4b (kapag kilala na ng TopicRules / EmotionFusion / HopeFlow ang
# Wave 2). Ang topic lines ay laging nasa db (slot lang ang query, ligtas).
ACTIVE = False

# Mga topic na aprubado na (reviewed = true sa packs at sa action lines nila).
# H4a-1: aprubado ni AC ang buong batch 1 sa Sheet "ZoeHope H4a-1 — Wave 2
# Review" ("ok nah", 2026-12-12). H4a-2: aprubado rin ang buong batch 2 sa
# Sheet "ZoeHope H4a-2 — Wave 2 Review" (1,737 / 1,737 ✅, "okay natoh",
# 2026-12-12). Kapag binago ang isang core, alisin ang topic hanggang ma-review.
REVIEWED: set[str] = set(BATCH1 + BATCH2)


def available() -> list[str]:
    """Mga topic na may module na sa tool/hope/wave2/."""
    return [t for t in TOPICS if (HERE / "wave2" / f"{t}.py").exists()]


def main(argv: list[str]) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    have = available()
    topics = argv or have
    for t in topics:
        if t not in have:
            print(f"Walang module: {t}  (meron: {', '.join(have)})")
            return 2
    gold = check_hope.load_gold()

    phrases_path = OUT / "phrases" / "wave2.json"
    phrases = {"pack": "wave2", "version": 1, "active": ACTIVE, "topics": {}}
    if phrases_path.exists():
        phrases = check_hope.load_json(phrases_path)
    phrases = {"pack": "wave2", "version": 1, "active": ACTIVE,
               "topics": phrases.get("topics", {})}

    total = 0
    for topic in topics:
        packs, ph = gen_wave1.build_topic(topic, gold, package="wave2", id_prefix="w2",
                                          reviewed=topic in REVIEWED)
        n = 0
        for lang, lines in packs.items():
            gen_wave1.write_json(OUT / lang / f"wave2_{topic}.json", {
                "pack": f"wave2_{topic}", "version": 1, "wave": 2, "lang": lang, "lines": lines,
            })
            n += len(lines)
        phrases["topics"][topic] = ph
        nph = sum(len(v) for v in ph.values())
        print(f"✔ {topic}: {n:,} linya · {nph} phrases")
        total += n
    phrases["topics"] = {t: phrases["topics"][t] for t in TOPICS if t in phrases["topics"]}
    gen_wave1.write_json(phrases_path, phrases)
    print(f"→ {total:,} linya. Sunod: python tool/hope/gen_wave2_actions.py")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))