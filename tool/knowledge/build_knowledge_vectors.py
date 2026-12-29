#!/usr/bin/env python3
"""Polish 2b — e5 vectors ng Zoe Knowledge (paghahanap ayon sa KAHULUGAN).

Takbuhin (mula sa project root, sa PC ni AC, pagkatapos ng build_knowledge_db.py):
    python tool/knowledge/build_knowledge_vectors.py

  1. Binabasa ang assets/zoe_knowledge.db (hindi binabago).
  2. Vectors ng bawat entry (multilingual-e5-small, pareho sa phone): tanong +
     sagot, at tanong lang; EN at TL. Naka-cache ayon sa hash ng text, kaya ang
     nagbago lang ang kinukuwenta sa susunod na takbo.
  3. Sinusubok ang ilang paraan (isa o dalawang vector bawat entry; may bawas o
     wala para sa mga entry na "malapit sa lahat") sa semantic_bench.tsv.
  4. Pinipili ang paraan sa KALAHATI ng bench; ang iniuulat at pinagbabatayan ng
     pasa / bagsak ay ang KABILANG kalahati (hindi nakita sa pagpili).
  5. Threshold: mula sa mga tanong na walang sagot at sa kuwentuhan (zoe_hope.db).
  6. Isinusulat: assets/knowledge_vec/vectors.bin + info.json. Hindi pumasa →
     "enabled": false at WALANG vectors.bin (para hindi lumaki ang app).

Hindi kasama: bokabularyo, bugtong, salawikain, banghay ng pandiwa, at listahan
ng bansa / lungsod / tao — pangalan ang hanap doon, at nakakagulo sa kahulugan.

vectors.bin (little-endian): "ZKV2" · int32 n · int32 dims · int32 id[n] ·
float32 scale[n] · float32 bias[n] · int8 v[n][dims].
Puntos = (tanong · v) × scale − bias. Puwedeng dalawang row ang isang id.

--quick = pang-test ng format (hindi e5): dumadaan sa lahat, laging "enabled": false.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sqlite3
import struct
import sys
import time
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
DB = ROOT / 'assets' / 'zoe_knowledge.db'
HOPE = ROOT / 'assets' / 'zoe_hope.db'
BENCH = Path(__file__).with_name('semantic_bench.tsv')
OUT = ROOT / 'assets' / 'knowledge_vec'
CACHE = ROOT / 'tool' / 'hope' / '.embed_cache'   # nasa .gitignore na (H5a)
MODEL = 'intfloat/multilingual-e5-small'
MODEL_ID = 'me5-small-q8'      # EmbedModels.e5Small.id sa app
DIMS = 384
SKIP = re.compile(r'^(?:la[346789]b?|ge[12378])\.|^la2\.aspekto_|^la1\.(?:verb|plural)_|^ge4\.peak_'
                  r'|^ge6\.\w+_(?:hemisphere|landlocked)\.')
KEEP = re.compile(r'^(?:ge1\.(?:most|largest|smallest)_|la4\.sanga)')
MIN_SHOWN, MIN_RIGHT = 0.25, 0.70   # ipinapakita / tama sa mga ipinapakita (kabilang kalahati)

# Pareho sa KnowledgeVectors.worth (Dart): alin ang dumadaan sa e5.
PERSONAL = re.compile(
    r"""\b(?:i|im|ive|me|my|mine|myself|u|ur|ako|akong|ko|kong|akin|aking|sakin|kami|namin|kita|ikaw|ka|kang|mo|mong|sayo|kayo|niyo|ninyo|zoe|siya|sya|she|her|haha\w*|hehe\w*|huhu\w*|lol|omg|hays?|haays?|grabe|sana|pala|naman|nga|beh|bes|eh|po|opo|salamat|thanks?|sorry|please|pls|today|tonight|tomorrow|yesterday|lately|ngayon|kanina|bukas|kahapon|mamaya|tapos|lahat)\b|\b[a-z]+['’](?:m|ve|ll|d|re)\b|\bna-""", re.I)
TASTE = re.compile(
    r"""\b(?:best|better|favou?rite|fave|funniest|coolest|cutest|recommend\w*|suggest\w*|masarap|maganda(?:ng)?|pinakamagandang?|pinakagwapo\w*|murang?|mura|sulit|cheap(?:est)?|presyo|price|magkano|recipe|near me|malapit dito|lyrics|jokes?|rhyme|caption|pick ?up lines?|compatible|horoscope|kapalaran)\b""", re.I)
MAX_CHARS = 600                # EmbedModelSpec.maxChars


def rows():
    con = sqlite3.connect(f'file:{DB}?mode=ro', uri=True)
    version = con.execute("SELECT value FROM meta WHERE key='version'").fetchone()[0]
    out = [r for r in con.execute('SELECT id, uid, a_en, a_tl, questions FROM entries ORDER BY id')
           if KEEP.match(r[1]) or not SKIP.match(r[1])]
    con.close()
    return version, out


TL = re.compile(r'\b(?:ang|ng|ano|sino|kailan|saan|bakit|paano|ilan|gaano|mga)\b', re.I)


def worth(q, asked):
    return not TASTE.search(q) and (asked or (len(q.split()) >= 3 and not PERSONAL.search(q)))


def passages(rs):
    en, tl, q1, q2 = [], [], [], []
    for _, _, a_en, a_tl, qs in rs:
        q = [x for x in qs.split('\n') if x.strip()]
        q_tl = next((x for x in q if TL.search(x)), '')
        q_en = next((x for x in q if not TL.search(x)), '')
        en.append(f'passage: {q_en} {a_en}'.replace('  ', ' ')[:MAX_CHARS])
        tl.append(f'passage: {q_tl} {a_tl}'.replace('  ', ' ')[:MAX_CHARS])
        q1.append(f'passage: {q_en or q_tl}')
        q2.append(f'passage: {q_tl or q_en}')
    return en, tl, q1, q2


class Encoder:
    def __init__(self, quick: bool, batch: int):
        self.quick, self.batch, self.model = quick, batch, None

    def __call__(self, texts, label):
        if self.quick:
            return self._quick(texts)
        CACHE.mkdir(exist_ok=True)
        path = CACHE / 'knowledge_e5.npz'
        have = {}
        if path.exists():
            z = np.load(path)
            have = dict(zip(z['keys'].tolist(), z['vecs']))
        keys = [hashlib.sha1(t.encode()).hexdigest() for t in texts]
        todo = [i for i, k in enumerate(keys) if k not in have]
        if todo:
            if self.model is None:
                from sentence_transformers import SentenceTransformer
                self.model = SentenceTransformer(MODEL, device='cpu')
            print(f'  {label}: {len(todo)} bago ({len(texts) - len(todo)} naka-cache)…', flush=True)
            v = self.model.encode([texts[i] for i in todo], batch_size=self.batch,
                                  normalize_embeddings=True, show_progress_bar=len(todo) > 500)
            for i, x in zip(todo, v):
                have[keys[i]] = x.astype(np.float32)
            if len(todo) > 200:
                np.savez(path, keys=np.array(list(have)), vecs=np.stack(list(have.values())))
        return np.stack([have[k] for k in keys])

    @staticmethod
    def _quick(texts):
        out = np.zeros((len(texts), DIMS), np.float32)
        for i, t in enumerate(texts):
            t = re.sub(r'^\w+: ', '', t.lower())
            for w in re.findall(r'\w+', t):
                for j in range(max(1, len(w) - 2)):
                    out[i, int(hashlib.md5(w[j:j + 3].encode()).hexdigest()[:8], 16) % DIMS] += 1
        return out / np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-9)


def norm(x):
    return x / np.maximum(np.linalg.norm(x, axis=1, keepdims=True), 1e-9)


def topk(q, m, bias, ids, k=3):
    """(z ng una, mga index ng entry na una hanggang k) bawat tanong — gaya ng Dart."""
    s = q @ m.T - bias
    z = (s - s.mean(1, keepdims=True)) / np.maximum(s.std(1, keepdims=True), 1e-9)
    tops, best = [], []
    for row in z:
        seen = []
        for j in np.argsort(-row)[:k * 4]:
            if ids[j] not in seen:
                seen.append(int(ids[j]))
            if len(seen) == k:
                break
        tops.append(seen)
        best.append(float(row.max()))
    return np.array(best), tops


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--quick', action='store_true')
    ap.add_argument('--batch', type=int, default=64)
    a = ap.parse_args()
    t0 = time.time()
    version, rs = rows()
    uids = [r[1] for r in rs]
    n = len(rs)
    print(f'zoe_knowledge.db v{version}: {n} entry ang may vector')
    enc = Encoder(a.quick, a.batch)
    en, tl, q1, q2 = passages(rs)
    full = norm(enc(en, 'EN') + enc(tl, 'TL'))
    v1, v2 = enc(q1, 'tanong EN'), enc(q2, 'tanong TL')
    ask = norm(v1 + v2)
    one = np.arange(n)
    shapes = {
        'isa': (full, one),
        'isa+tanong': (norm(full + ask), one),
        'dalawa': (np.concatenate([full, ask]), np.concatenate([one, one])),
    }

    pos, neg = [], []
    for line in BENCH.read_text(encoding='utf-8').splitlines():
        if not line.strip() or line.startswith('#'):
            continue
        q, want, path = line.split('\t')
        asked = path == 'ask'
        if path not in ('ask', 'chat') or not worth(q, asked):
            continue
        if want == '-':
            if asked:
                neg.append(q)
            continue
        ok = {i for i, u in enumerate(uids) if re.search(rf'(?:^|[._])(?:{want})', u)}
        if ok:
            pos.append((q, ok, asked))
        else:
            print(f'  (walang entry na may vector: {q})')
    chat = []
    if HOPE.exists():
        con = sqlite3.connect(f'file:{HOPE}?mode=ro', uri=True)
        chat = [r[0] for r in con.execute('SELECT text FROM phrases ORDER BY id') if worth(r[0], False)]
        con.close()
    q_pos = enc([f'query: {q}' for q, _, _ in pos], 'bench')
    q_neg = enc([f'query: {q}' for q in neg], 'walang sagot')
    q_chat = enc([f'query: {q}' for q in chat], 'kuwentuhan')
    # Background: karaniwang tanong, para malaman kung aling entry ang "malapit sa lahat".
    back = enc([f'query: {(q1 if i % 2 else q2)[i][9:]}' for i in range(0, n, 7)], 'background')
    print(f'Bench: {len(pos)} may sagot · {len(neg)} walang sagot · {len(chat)} kuwentuhan')

    is_ask = np.array([p[2] for p in pos])
    half = np.arange(len(pos)) % 2 == 0      # pagpili; ang iba ay para sa ulat
    results = []
    for shape, (m, ids) in shapes.items():
        near = np.partition(m @ back.T, -10, axis=1)[:, -10:].mean(1)
        for w in (0.0, 0.5, 1.0):
            bias = (w * near).astype(np.float32)
            z, top = topk(q_pos, m, bias, ids)
            zn, _ = topk(q_neg, m, bias, ids)
            zc, _ = topk(q_chat, m, bias, ids)
            z_ask = float(np.quantile(zn, 0.90)) + 0.02
            z_chat = float(np.quantile(zc, 0.98)) + 0.02
            good = np.array([top[i][0] in pos[i][1] for i in range(len(pos))])
            in3 = np.array([any(t in pos[i][1] for t in top[i]) for i in range(len(pos))])
            shown = z >= np.where(is_ask, z_ask, z_chat)

            def stats(mask):
                sh = shown & mask
                return (float(sh.sum() / mask.sum()), float((sh & good).sum() / max(1, sh.sum())),
                        float(good[mask].mean()), float(in3[mask].mean()))

            pick, test = stats(half), stats(~half)
            # Tama na naipakita, may bawas sa maling naipakita.
            score = pick[0] * pick[1] - pick[0] * (1 - pick[1])
            results.append((score, shape, w, z_ask, z_chat, pick, test, m, ids, bias, z, top, good, shown))
            print(f'  {shape:11} bias {w:.1f} · hit@1 {pick[2]:.0%}/{test[2]:.0%} · hit@3 {pick[3]:.0%}/{test[3]:.0%} · '
                  f'ipinapakita {pick[0]:.0%}/{test[0]:.0%} · tama {pick[1]:.0%}/{test[1]:.0%}')
    results.sort(key=lambda r: -r[0])
    _, shape, w, z_ask, z_chat, pick, test, m, ids, bias, z, top, good, shown = results[0]
    passed = bool(test[0] >= MIN_SHOWN and test[1] >= MIN_RIGHT)
    enabled = passed and not a.quick
    print(f'\nPinili: {shape}, bias {w} · z_ask {z_ask:.2f} · z_chat {z_chat:.2f}')
    print(f'Kabilang kalahati (hindi nakita sa pagpili): ipinapakita {test[0]:.0%}, tama {test[1]:.0%} ng mga iyon '
          f'(kailangan ≥ {MIN_SHOWN:.0%} at ≥ {MIN_RIGHT:.0%}) → '
          + ('ENABLED ✅' if enabled else 'HINDI PUMASA — naka-OFF (salita lang ang hanap)'))
    print('Maling naipapakita:')
    for i in np.flatnonzero(shown & ~good)[:20]:
        print(f'   · {pos[i][0]} → {uids[top[i][0]]} ({z[i]:.2f})')
    print('Hindi naipapakita / hindi nahanap:')
    for i in np.flatnonzero(~shown)[:25]:
        print(f'   · {pos[i][0]} → {uids[top[i][0]]} ({z[i]:.2f}){" tama" if good[i] else ""}')

    OUT.mkdir(parents=True, exist_ok=True)
    blob = write_blob(m, ids, bias, rs)
    target = OUT / 'vectors.bin'
    if enabled or a.quick:
        target.write_bytes(blob)
    elif target.exists():
        target.unlink()
    info = {
        'enabled': enabled, 'knowledge': str(version), 'model': MODEL_ID, 'count': int(len(ids)), 'dims': DIMS,
        'mix': f'{shape} b{w}', 'z_ask': round(z_ask, 3), 'z_chat': round(z_chat, 3),
        'shown': round(test[0], 4), 'right': round(test[1], 4),
    }
    (OUT / 'info.json').write_text(json.dumps(info, indent=2) + '\n', encoding='utf-8')
    print(f'→ {OUT} ' + (f'({len(blob) / 1e6:.1f} MB)' if enabled or a.quick else '(info.json lang, walang vectors.bin)')
          + f' · {time.time() - t0:.0f} s')
    return 0


def write_blob(m, ids, bias, rs):
    scale = np.abs(m).max(1) / 127.0
    q8 = np.clip(np.rint(m / scale[:, None]), -127, 127).astype(np.int8)
    row_ids = np.array([rs[i][0] for i in ids], '<i4')
    return (b'ZKV2' + struct.pack('<ii', len(row_ids), DIMS) + row_ids.tobytes() + scale.astype('<f4').tobytes()
            + bias.astype('<f4').tobytes() + q8.tobytes())


if __name__ == '__main__':
    sys.exit(main())