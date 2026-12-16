#!/usr/bin/env python3
"""ZoeHope H5a — check_embed: sinusuri ang mga linya ni Zoe gamit ang e5.

Takbuhin (mula sa project root, sa PC ni AC):
    pip install sentence-transformers          # isang beses (kasama ang torch CPU)
    python tool/hope/check_embed.py            # lahat ng linya, multilingual-e5-small

Pareho ang model sa phone (multilingual-e5-small, "query: " na prefix). Sa
unang takbo, dina-download ang model (~470 MB) at kinukuwenta ang lahat;
naka-cache ang vectors ayon sa hash ng text (tool/hope/.embed_cache/), kaya
ang mga bagong linya lang ang kinukuwenta sa susunod.

Ano ang kinukumpara: ang CORE ng bawat linya, hindi ang buong text. Bawat
slot ay ~27 variants na "simula + core" (hal. "Hey. …", "Oh, {name}. …",
"… 💜") — sinadya 'yan at aprubado na. Kaya inaalis muna ang simula (mula sa
OPEN ng mga gen script + mga simulang natutunan sa data, hal. "Noted!" ng
Level 3), ang {name} at ang emoji sa unahan / dulo. Isang vector bawat core.

Tatlong check:
  1. NEAR-DUPE (parehong slot = section / slot / lang / style)
       Sa e5, ~0.95–0.98 na ang magkaibang salita na pareho ang ibig sabihin
       sa iisang slot (paraphrase = variety, okay 'yan). Kaya dalawang sukat:
       e5 (kahulugan) + lex (char 3-gram, halos parehong salita).
       e5 ≥ 0.95 at lex ≥ 0.80 → FAIL  (hal. "Ano ang task?" / "Anong task?")
       e5 ≥ 0.95 at lex ≥ 0.70 → WARN  (tingnan)
       Level 3 (luma, aprubado — gaya ng check_hope): WARN lang.
       Section action (steps.* / title.*): hindi sinusuri — sinadyang may
       parehong hakbang ang mga 3-step na listahan.
  2. WRONG TOPIC (section topic, steps ack / listen / advice / lighten)
       mas malapit ang core sa centroid ng ibang topic kaysa sa sariling topic
       (lampas sa margin 0.025) → WARN (karaniwang maiikling tanong — okay)
  3. OFF-VOICE (bawat wika)
       malayo sa centroid ng gold set + aprubadong packs (z ≤ −3.5) → WARN
       (karaniwang maiikli / fun facts — tingnan lang)

Labas:
  build/check_embed_report.md    (basahin / ipadala kay Claude)
  build/check_embed_report.json  (binabasa ng build_hope_db.py)

Gate: kapag may FAIL pa (parehong dalawang core ay nasa packs pa rin),
hindi itutuloy ng build_hope_db.py ang build. Ang WARN ay hindi humaharang.

Mga option:
  --cos 0.95  --lex-fail 0.80  --lex-warn 0.70  --topic-margin 0.025  --voice-z 3.5
  --batch 64   --model intfloat/multilingual-e5-small
  --quick      pang-test lang (char n-gram, hindi e5) — HINDI tinatanggap ng gate
"""
from __future__ import annotations

import argparse
import collections
import datetime as dt
import hashlib
import json
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_hope  # noqa: E402

ROOT = check_hope.ROOT
OUT_DIR = ROOT / "build"
REPORT_MD = OUT_DIR / "check_embed_report.md"
REPORT_JSON = OUT_DIR / "check_embed_report.json"
CACHE_DIR = HERE / ".embed_cache"

MODEL = "intfloat/multilingual-e5-small"
PREFIX = "query: "          # pareho ng phone (mensahe ↔ mensahe)
# H5a (Dec 15, unang e5 run sa PC ni AC): ang 0.95 lang ay 2,499 FAIL — halos
# lahat paraphrase o 3-step na listahan. Ang tunay na doble (51) ay e5 ≥ 0.95
# AT lex ≥ 0.80.
COS = 0.95
LEX_FAIL = 0.80
LEX_WARN = 0.70
TOPIC_MARGIN = 0.025
VOICE_Z = 3.5
# Hindi sinusuri sa near-dupe (template: 3-step na listahan / pamagat).
SKIP_DUPE_SECTIONS = {"action"}

# Mga step na may sariling laman ng topic (ang ask / close / action_* ay
# halos pare-pareho sa lahat ng topic — sinadya, kaya hindi sinusuri).
TOPIC_STEPS = {"ack", "listen", "advice", "lighten"}

_PALETTE = "|".join(re.escape(e) for e in sorted(check_hope.PALETTE))
_TAIL_EMOJI = re.compile(rf"(\s*(?:{_PALETTE})\s*)+$")
_HEAD_EMOJI = re.compile(rf"^(\s*(?:{_PALETTE})\s*)+")
_SPACES = re.compile(r"\s+")


# ───────────────────────── Core ng linya ─────────────────────────

def _strings(x) -> list[str]:
    if isinstance(x, str):
        return [x]
    if isinstance(x, dict):
        return [s for v in x.values() for s in _strings(v)]
    if isinstance(x, (list, tuple)):
        return [s for v in x for s in _strings(v)]
    return []


_SPLIT = re.compile(r"[.!?…](?=\s)")


def learned_openers(lines: list[dict], min_count: int = 3) -> set[str]:
    """Simula na natutunan mula sa data: "<simula> <linya>" kung saan ang
    <linya> ay nasa parehong slot din (hal. "Noted!", "Hay…" ng Level 3)."""
    texts: dict[str, set[str]] = collections.defaultdict(set)
    for l in lines:
        texts[group_key(l)].add(_clean(l["text"]))
    count: collections.Counter = collections.Counter()
    for g, ts in texts.items():
        for t in ts:
            for m in _SPLIT.finditer(t):
                head = t[:m.end()].strip()
                if len(head.split()) > 4:
                    break
                if t[m.end():].strip() in ts:
                    count[head] += 1
    return {h for h, n in count.items() if n >= min_count}


def openers(lines: list[dict] | None = None) -> list[str]:
    """Lahat ng simula: OPEN ng mga gen script + natutunan sa data
    (pinakamahaba muna)."""
    found: set[str] = set(learned_openers(
        [l for l in lines if not is_matrix(l) and not is_follow(l)])) if lines else set()
    for mod, attrs in (("gen_wave1", ["OPEN"]), ("gen_smalltalk", ["OPEN"]),
                       ("gen_daily", ["OPEN"]), ("gen_wave1_actions", ["OPEN_ACTION"])):
        try:
            m = __import__(mod)
        except Exception as ex:  # noqa: BLE001
            print(f"  (hindi ma-import ang {mod}: {ex} — laktaw ang mga simula nito)")
            continue
        for a in attrs:
            found |= {s.strip() for s in _strings(getattr(m, a, {})) if s.strip()}
    return sorted(found, key=len, reverse=True)


def mood_openers() -> list[str]:
    """H5b: mga simula ng Mood matrix (mood/bridges.py), para sa section "mood"
    LANG. Hiwalay sa [openers], dahil may mga simula roon na totoong linya sa
    ibang section (hal. "Gabi na." sa daily)."""
    try:
        m = __import__("gen_mood")
    except Exception as ex:  # noqa: BLE001
        print(f"  (hindi ma-import ang gen_mood: {ex})")
        return []
    return sorted({s.strip() for s in _strings(m.OPEN) if s.strip()}, key=len, reverse=True)


def follow_openers() -> list[str]:
    """H5c: mga simula ng Follow-ups (follow/shared.py), para sa mga follow-up
    step LANG — pareho ang dahilan ng [mood_openers]."""
    try:
        m = __import__("gen_follow")
    except Exception as ex:  # noqa: BLE001
        print(f"  (hindi ma-import ang gen_follow: {ex})")
        return []
    return sorted({s.strip() for s in _strings(m.OPEN) if s.strip()}, key=len, reverse=True)


def is_follow(l: dict) -> bool:
    """Follow-up na linya ba (<topic>.more_1, any.what_if…)?"""
    return l["section"] == "topic" and l["slot"].rsplit(".", 1)[-1] in check_hope.FOLLOW_STEPS


def opens_for(l: dict, opens: list[str], m_opens: list[str], f_opens: list[str]) -> list[str]:
    """Aling mga simula ang aalisin sa linyang ito."""
    return m_opens if is_matrix(l) else f_opens if is_follow(l) else opens


def is_matrix(l: dict) -> bool:
    """Linya ba ng Mood matrix (hindi ang gold mood)?"""
    return l["section"] == "mood" and l["slot"] in check_hope.MOOD_SITUATIONS


def _no_name(t: str) -> str:
    t = re.sub(r",\s*\{name\}", "", t)
    t = re.sub(r"\{name\},?\s*", "", t)
    return t


def _clean(text: str) -> str:
    t = _SPACES.sub(" ", text).strip()
    t = _HEAD_EMOJI.sub("", t)
    return _TAIL_EMOJI.sub("", t).strip()


def core_of(text: str, opens: list[str]) -> str:
    """Ang core ng linya: walang simula, walang {name}, walang emoji sa
    unahan / dulo."""
    t = _clean(text)
    # Hanggang 3 simula (hal. "Hey, you! Yay! You did it…" at "Yay! You did
    # it…" ay iisang core — minsan nagsisimula rin sa "Yay!" ang core mismo).
    for _ in range(3):
        for o in opens:
            if t.startswith(o + " ") and len(t) > len(o) + 1:
                # "Sige, {name}. 💜 Nakuha ko…" → "Nakuha ko…"
                t = _HEAD_EMOJI.sub("", t[len(o) + 1:])
                break
        else:
            break
    t = _no_name(t).strip()
    t = _TAIL_EMOJI.sub("", t).strip()
    if t and t[0].islower():
        t = t[0].upper() + t[1:]
    return t


def load_lines() -> list[dict]:
    """Gold + Level 3 + packs (pareho ng build_hope_db)."""
    out = []
    for src, lines in (("gold", check_hope.load_gold()), ("level3", check_hope.load_level3()),
                       ("pack", check_hope.load_packs()[0])):
        for l in lines:
            out.append({
                "id": str(l.get("id")), "source": src, "pack": l.get("_pack") or src,
                "section": l["section"], "slot": l["slot"], "topic": l.get("topic"),
                "step": l.get("step"), "lang": l["lang"], "style": l["style"],
                "reviewed": bool(l.get("reviewed")) or src in ("gold", "level3"),
                "text": l["zoe"],
            })
    return out


def group_key(l: dict) -> str:
    return f"{l['section']}|{l['slot']}|{l['lang']}|{l['style']}"


def cores_by_group(lines: list[dict], opens: list[str]) -> dict[str, dict[str, list[dict]]]:
    """group → core → mga linya (variants)."""
    out: dict[str, dict[str, list[dict]]] = collections.defaultdict(
        lambda: collections.defaultdict(list))
    m_opens, f_opens = mood_openers(), follow_openers()
    for l in lines:
        c = core_of(l["text"], opens_for(l, opens, m_opens, f_opens))
        if c:
            out[group_key(l)][c].append(l)
    return out


def content_hash(lines: list[dict]) -> str:
    h = hashlib.sha1()
    for l in sorted(lines, key=lambda l: (group_key(l), l["text"])):
        h.update(f"{group_key(l)}\x1f{l['text']}\x1e".encode("utf-8"))
    return h.hexdigest()[:12]


# ───────────────────────── Embedding ─────────────────────────

def _key(model: str, text: str) -> str:
    return hashlib.sha1(f"{model}\x1f{PREFIX}{text}".encode("utf-8")).hexdigest()


class Cache:
    def __init__(self, model: str):
        import numpy as np
        self.np = np
        self.model = model
        safe = re.sub(r"[^a-zA-Z0-9]+", "_", model)
        self.path = CACHE_DIR / f"{safe}.npz"
        self.vec: dict[str, object] = {}
        if self.path.exists():
            try:
                d = np.load(self.path)
                for k, v in zip(d["keys"], d["vecs"]):
                    self.vec[str(k)] = v
            except Exception as ex:  # noqa: BLE001
                print(f"  (sirang cache, uulitin lahat: {ex})")
                self.vec = {}

    def save(self) -> None:
        np = self.np
        CACHE_DIR.mkdir(parents=True, exist_ok=True)
        keys = list(self.vec)
        vecs = np.stack([self.vec[k] for k in keys]).astype("float32") if keys else \
            np.zeros((0, 384), "float32")
        tmp = self.path.with_name(self.path.stem + ".tmp.npz")
        np.savez(tmp, keys=np.array(keys), vecs=vecs)
        tmp.replace(self.path)


def embed_e5(texts: list[str], model: str, batch: int):
    import numpy as np
    cache = Cache(model)
    todo = [t for t in texts if _key(model, t) not in cache.vec]
    print(f"  {len(texts):,} core · {len(texts) - len(todo):,} naka-cache · "
          f"{len(todo):,} kukuwentahin")
    if todo:
        try:
            from sentence_transformers import SentenceTransformer
        except ImportError:
            print("✖ Walang sentence-transformers. Takbuhin muna:\n"
                  "    pip install sentence-transformers")
            sys.exit(2)
        t0 = time.time()
        st = SentenceTransformer(model, device="cpu")
        step = max(batch * 20, 1000)
        for i in range(0, len(todo), step):
            chunk = todo[i:i + step]
            vecs = st.encode([PREFIX + t for t in chunk], batch_size=batch,
                             normalize_embeddings=True, show_progress_bar=False,
                             convert_to_numpy=True)
            for t, v in zip(chunk, vecs):
                cache.vec[_key(model, t)] = v.astype("float32")
            cache.save()   # may maiipon kahit maputol
            done = min(i + step, len(todo))
            print(f"  … {done:,}/{len(todo):,}  ({time.time() - t0:.0f} s)")
    return np.stack([cache.vec[_key(model, t)] for t in texts]).astype("float32")


def embed_quick(texts: list[str]):
    """Char 3-gram (hashed) — pang-test ng code lang, HINDI e5."""
    import numpy as np
    dim = 4096
    out = np.zeros((len(texts), dim), "float32")
    for i, t in enumerate(texts):
        s = f"  {t.lower()}  "
        for j in range(len(s) - 2):
            out[i, int(hashlib.md5(s[j:j + 3].encode()).hexdigest()[:8], 16) % dim] += 1
    out /= np.linalg.norm(out, axis=1, keepdims=True) + 1e-9
    return out


# ───────────────────────── Checks ─────────────────────────

def _brief(ls: list[dict]) -> dict:
    return {"id": ls[0]["id"], "pack": ls[0]["pack"], "source": ls[0]["source"],
            "variants": len(ls), "example": ls[0]["text"]}


def lex_sim(a: str, b: str) -> float:
    """Gaano kapareho ang mga salita (char 3-gram cosine, 0–1)."""
    v = embed_quick([a, b])
    return float(v[0] @ v[1])


def near_dupes(groups, vec_of, cos: float, lex_fail: float,
               lex_warn: float) -> tuple[list, list]:
    import numpy as np
    fails, warns = [], []
    for g, cores in groups.items():
        if g.split("|", 1)[0] in SKIP_DUPE_SECTIONS:
            continue
        cs = list(cores)
        if len(cs) < 2:
            continue
        m = np.stack([vec_of[c] for c in cs])
        sims = m @ m.T
        for i in range(len(cs)):
            for j in range(i + 1, len(cs)):
                s = float(sims[i, j])
                if s < cos:
                    continue
                lx = lex_sim(cs[i], cs[j])
                if lx < lex_warn:
                    continue        # paraphrase — variety, okay
                legacy = g.startswith("level3|")
                row = {"group": g, "cos": round(s, 4), "lex": round(lx, 3),
                       "a": cs[i], "b": cs[j],
                       "a_line": _brief(cores[cs[i]]), "b_line": _brief(cores[cs[j]])}
                if legacy:
                    row["legacy"] = True
                # Level 3 = luma at aprubado (gaya ng check_hope): WARN lang.
                (fails if lx >= lex_fail and not legacy else warns).append(row)
    fails.sort(key=lambda r: (-r["lex"], -r["cos"]))
    warns.sort(key=lambda r: (-r["lex"], -r["cos"]))
    return fails, warns


def wrong_topic(groups, vec_of, margin: float) -> list:
    import numpy as np
    # lang → topic → {core: lines}
    per: dict[str, dict[str, dict[str, list]]] = collections.defaultdict(
        lambda: collections.defaultdict(dict))
    for g, cores in groups.items():
        section, slot, lang, _ = g.split("|")
        if section != "topic":
            continue
        for c, ls in cores.items():
            l0 = ls[0]
            if l0["step"] in TOPIC_STEPS and l0["topic"]:
                per[lang][l0["topic"]].setdefault(c, []).extend(ls)
    out = []
    for lang, topics in per.items():
        if len(topics) < 2:
            continue
        names = sorted(topics)
        sums = {t: np.sum(np.stack([vec_of[c] for c in topics[t]]), axis=0) for t in names}
        counts = {t: len(topics[t]) for t in names}
        cents = {t: sums[t] / (np.linalg.norm(sums[t]) + 1e-9) for t in names}
        for t in names:
            for c, ls in topics[t].items():
                v = vec_of[c]
                own_sum = sums[t] - v if counts[t] > 1 else sums[t]
                own = float(v @ (own_sum / (np.linalg.norm(own_sum) + 1e-9)))
                best_t, best = max(((o, float(v @ cents[o])) for o in names if o != t),
                                   key=lambda x: x[1])
                if best - own > margin:
                    out.append({"lang": lang, "topic": t, "closer_to": best_t,
                                "own": round(own, 4), "other": round(best, 4),
                                "gap": round(best - own, 4), "core": c,
                                "step": ls[0]["step"], "line": _brief(ls)})
    out.sort(key=lambda r: -r["gap"])
    return out


def off_voice(groups, vec_of, z_cut: float) -> tuple[list, dict]:
    import numpy as np
    per: dict[str, dict[str, list]] = collections.defaultdict(dict)
    for g, cores in groups.items():
        lang = g.split("|")[2]
        for c, ls in cores.items():
            per[lang].setdefault(c, []).extend(ls)
    out, stats = [], {}
    for lang, cores in per.items():
        ref = [c for c, ls in cores.items()
               if any(l["source"] == "gold" or (l["source"] == "pack" and l["reviewed"])
                      for l in ls)]
        if not ref:
            continue
        cen = np.sum(np.stack([vec_of[c] for c in ref]), axis=0)
        cen /= np.linalg.norm(cen) + 1e-9
        cs = list(cores)
        sims = np.stack([vec_of[c] for c in cs]) @ cen
        mu, sd = float(sims.mean()), float(sims.std()) or 1e-9
        stats[lang] = {"cores": len(cs), "ref": len(ref), "mean": round(mu, 4),
                       "std": round(sd, 4)}
        for c, s in zip(cs, sims):
            z = (float(s) - mu) / sd
            if z <= -z_cut:
                ls = cores[c]
                out.append({"lang": lang, "z": round(z, 2), "cos": round(float(s), 4),
                            "core": c, "section": ls[0]["section"], "slot": ls[0]["slot"],
                            "line": _brief(ls)})
    out.sort(key=lambda r: r["z"])
    return out, stats


# ───────────────────────── Report ─────────────────────────

def write_report(rep: dict, max_rows: int) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    with open(REPORT_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(rep, f, ensure_ascii=False, indent=1)
        f.write("\n")

    def cut(s: str, n: int = 90) -> str:
        s = s.replace("|", "/")
        return s if len(s) <= n else s[:n - 1] + "…"

    L = [f"# check_embed — {rep['built_at']}", "",
         f"- model: `{rep['model']}` ({rep['backend']})"
         + ("  ⚠ QUICK — hindi e5, pang-test lang" if rep["backend"] != "e5" else ""),
         f"- content: `{rep['content']}` · {rep['counts']['lines']:,} linya · "
         f"{rep['counts']['cores']:,} core · {rep['counts']['groups']:,} slot",
         f"- thresholds: e5 ≥ {rep['thresholds']['cos']} at lex ≥ {rep['thresholds']['lex_fail']}"
         f" = FAIL (lex ≥ {rep['thresholds']['lex_warn']} = WARN) · topic margin "
         f"{rep['thresholds']['topic_margin']} · voice z ≤ −{rep['thresholds']['voice_z']}",
         f"- **{len(rep['fails'])} FAIL** · {len(rep['warns']['near_dupe'])} near-dupe warn · "
         f"{len(rep['warns']['wrong_topic'])} wrong-topic warn · "
         f"{len(rep['warns']['off_voice'])} off-voice warn", ""]

    by_sec = collections.Counter(r["group"].split("|")[0] for r in rep["fails"])
    L += ["## FAIL — near-dupe (parehong slot, parehong kahulugan at halos parehong salita)", ""]
    if by_sec:
        L += ["Bawat section: " + " · ".join(f"{k} {v}" for k, v in by_sec.most_common()), ""]
    L += ["| e5 | lex | slot | A | B | pack |", "|---|---|---|---|---|---|"]
    for r in rep["fails"][:max_rows]:
        L.append(f"| {r['cos']:.3f} | {r['lex']:.2f} | {r['group']} | {cut(r['a'])} | "
                 f"{cut(r['b'])} | {r['a_line']['pack']} / {r['b_line']['pack']} |")
    if len(rep["fails"]) > max_rows:
        L.append(f"| … | +{len(rep['fails']) - max_rows} pa (nasa JSON) | | | |")

    L += ["", "## WARN — near-dupe", "", "| e5 | lex | slot | A | B |", "|---|---|---|---|---|"]
    for r in rep["warns"]["near_dupe"][:max_rows]:
        L.append(f"| {r['cos']:.3f} | {r['lex']:.2f} | {r['group']} | {cut(r['a'])} | "
                 f"{cut(r['b'])} |")
    if len(rep["warns"]["near_dupe"]) > max_rows:
        L.append(f"| … | +{len(rep['warns']['near_dupe']) - max_rows} pa | | |")

    wt = rep["warns"]["wrong_topic"]
    pairs = collections.Counter(f"{r['topic']} → {r['closer_to']}" for r in wt)
    L += ["", "## WARN — wrong topic", ""]
    if pairs:
        L += ["Pinakamadalas: " + " · ".join(f"{k} ×{v}" for k, v in pairs.most_common(10)), ""]
    L += ["| gap | lang | topic → mas malapit sa | step | core |", "|---|---|---|---|---|"]
    for r in wt[:max_rows]:
        L.append(f"| {r['gap']:.3f} | {r['lang']} | {r['topic']} → {r['closer_to']} | "
                 f"{r['step']} | {cut(r['core'])} |")
    if len(wt) > max_rows:
        L.append(f"| … | +{len(wt) - max_rows} pa | | | |")

    L += ["", "## WARN — off-voice", ""]
    for lang, s in rep["voice_stats"].items():
        L.append(f"- {lang}: {s['cores']:,} core · ref {s['ref']:,} · "
                 f"mean {s['mean']} · sd {s['std']}")
    L += ["", "| z | lang | section / slot | core |", "|---|---|---|---|"]
    for r in rep["warns"]["off_voice"][:max_rows]:
        L.append(f"| {r['z']:.2f} | {r['lang']} | {r['section']} / {r['slot']} | {cut(r['core'])} |")
    if len(rep["warns"]["off_voice"]) > max_rows:
        L.append(f"| … | +{len(rep['warns']['off_voice']) - max_rows} pa | | |")
    REPORT_MD.write_text("\n".join(L) + "\n", encoding="utf-8", newline="\n")


# ───────────────────────── Gate (para sa build_hope_db) ─────────────────────────

def gate(data: dict) -> tuple[list[str], list[str]]:
    """(blocks, notes). blocks = FAIL na nasa packs pa rin → huwag i-build."""
    if not REPORT_JSON.exists():
        return [], ["walang build/check_embed_report.json — patakbuhin ang "
                    "`python tool/hope/check_embed.py` bago i-commit"]
    try:
        rep = json.loads(REPORT_JSON.read_text(encoding="utf-8"))
    except Exception as ex:  # noqa: BLE001
        return [], [f"hindi mabasa ang check_embed report: {ex}"]
    if rep.get("backend") != "e5":
        return [], ["ang check_embed report ay --quick (hindi e5) — hindi binibilang"]

    lines = []
    for src in ("gold", "level3", "packs"):
        for l in data[src]:
            lines.append({"section": l["section"], "slot": l["slot"], "lang": l["lang"],
                          "style": l["style"], "text": l["zoe"]})
    opens = openers(lines)
    m_opens, f_opens = mood_openers(), follow_openers()
    present = {(group_key(l), core_of(l["text"], opens_for(l, opens, m_opens, f_opens)))
               for l in lines}
    # Ang kasalukuyang patakaran ang ginagamit (kahit sa lumang report na
    # walang lex): e5 ≥ COS at lex ≥ LEX_FAIL, hindi Level 3 / action.
    blocks = []
    for r in rep.get("fails", []) + rep.get("warns", {}).get("near_dupe", []):
        if r["group"].split("|", 1)[0] in SKIP_DUPE_SECTIONS or r["group"].startswith("level3|"):
            continue
        if r["cos"] < COS:
            continue
        lx = r["lex"] if r.get("lex") is not None else lex_sim(r["a"], r["b"])
        if lx < LEX_FAIL:
            continue
        if (r["group"], r["a"]) in present and (r["group"], r["b"]) in present:
            blocks.append(f"{r['group']}: \"{r['a']}\"  ≈  \"{r['b']}\"  "
                          f"(e5 {r['cos']} · lex {lx:.2f})")
    notes = []
    if rep.get("content") != content_hash(lines):
        notes.append("may nagbago mula sa huling check_embed — patakbuhin ulit bago i-commit")
    return blocks, notes


# ───────────────────────── Main ─────────────────────────

def main(argv: list[str] | None = None) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description="ZoeHope check_embed (H5a)")
    ap.add_argument("--cos", type=float, default=COS)
    ap.add_argument("--lex-fail", type=float, default=LEX_FAIL)
    ap.add_argument("--lex-warn", type=float, default=LEX_WARN)
    ap.add_argument("--topic-margin", type=float, default=TOPIC_MARGIN)
    ap.add_argument("--voice-z", type=float, default=VOICE_Z)
    ap.add_argument("--model", default=MODEL)
    ap.add_argument("--batch", type=int, default=64)
    ap.add_argument("--max-rows", type=int, default=150)
    ap.add_argument("--quick", action="store_true", help="char n-gram, pang-test lang")
    a = ap.parse_args(argv)

    t0 = time.time()
    lines = load_lines()
    opens = openers(lines)
    groups = cores_by_group(lines, opens)
    all_cores = sorted({c for cores in groups.values() for c in cores})
    print(f"check_embed: {len(lines):,} linya → {len(all_cores):,} core sa "
          f"{len(groups):,} slot ({len(opens)} simula)")

    if a.quick:
        vecs = embed_quick(all_cores)
        backend, model = "quick", "char-3gram-4096"
    else:
        vecs = embed_e5(all_cores, a.model, a.batch)
        backend, model = "e5", a.model
    vec_of = dict(zip(all_cores, vecs))

    fails, nd_warns = near_dupes(groups, vec_of, a.cos, a.lex_fail, a.lex_warn)
    wt = wrong_topic(groups, vec_of, a.topic_margin)
    ov, vstats = off_voice(groups, vec_of, a.voice_z)

    rep = {
        "backend": backend, "model": model,
        "built_at": dt.datetime.now().replace(microsecond=0).isoformat(),
        "content": content_hash(lines),
        "counts": {"lines": len(lines), "cores": len(all_cores), "groups": len(groups)},
        "thresholds": {"cos": a.cos, "lex_fail": a.lex_fail, "lex_warn": a.lex_warn,
                       "topic_margin": a.topic_margin, "voice_z": a.voice_z},
        "fails": fails,
        "warns": {"near_dupe": nd_warns, "wrong_topic": wt, "off_voice": ov},
        "voice_stats": vstats,
    }
    write_report(rep, a.max_rows)
    print(f"→ {len(fails)} FAIL · warn: {len(nd_warns)} near-dupe · {len(wt)} wrong-topic · "
          f"{len(ov)} off-voice  ({time.time() - t0:.0f} s)")
    print(f"→ {REPORT_MD.relative_to(ROOT).as_posix()}  +  "
          f"{REPORT_JSON.relative_to(ROOT).as_posix()}")
    if backend != "e5":
        print("⚠ --quick: hindi e5 — pang-test ng code lang, hindi tinatanggap ng build.")
        return 0
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())    