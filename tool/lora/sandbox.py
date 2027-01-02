#!/usr/bin/env python3
"""H7a — Sandbox ni Zoe sa Python (para sa dataset ng LoRA v2).

Kapareho ng mga bantay ng app:
    ReplyChecker.check      lib/ai/sandbox/reply_checker.dart
    KnowledgeChecker.check  lib/ai/sandbox/knowledge_checker.dart
    HarmGuard / CrisisGuard lib/ai/safety/harm_guard.dart · lib/ai/parser/crisis_guard.dart
    HopeRemix.scriptOnly    lib/ai/hope/hope_remix.dart

Ang mga PATTERN at listahan ng salita ay BINABASA mula sa Dart (hindi kinopya),
kaya kapag dinagdagan mo ang bantay sa app, susunod ito. Ang LOGIC lang ang
isinulat ulit dito. Ang huling hatol ay sa totoong Dart pa rin.

Python 3.9+, walang kailangang i-install.
Subukan: python3 tool/lora/sandbox.py "Pahinga ka muna ha 💜"
"""
import datetime as dt
import functools
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def _src(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()


# ─────────────────────────── pagbasa ng Dart ───────────────────────────

def dart_tokens(src):
    """(uri, halaga, simula) — uri: 'str' | 'ch'. Nilalaktawan ang mga comment."""
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if src.startswith("//", i):
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        if src.startswith("/*", i):
            i = src.find("*/", i) + 2
            continue
        raw = c == "r" and i + 1 < n and src[i + 1] in "'\"" and not (i and (src[i - 1].isalnum() or src[i - 1] == "_"))
        if c in "'\"" or raw:
            start = i
            if raw:
                i += 1
            q = src[i]
            triple = src.startswith(q * 3, i)
            end = q * 3 if triple else q
            i += len(end)
            buf = []
            while not src.startswith(end, i):
                if src[i] == "\\" and not raw:
                    e = src[i + 1]
                    if e == "u" and src[i + 2] == "{":
                        k = src.index("}", i)
                        buf.append(chr(int(src[i + 3:k], 16)))
                        i = k + 1
                        continue
                    if e == "u":
                        buf.append(chr(int(src[i + 2:i + 6], 16)))
                        i += 6
                        continue
                    if e == "x":
                        buf.append(chr(int(src[i + 2:i + 4], 16)))
                        i += 4
                        continue
                    buf.append({"n": "\n", "t": "\t", "r": "\r", "b": "\b", "f": "\f", "v": "\v"}.get(e, e))
                    i += 2
                    continue
                buf.append(src[i])
                i += 1
            i += len(end)
            yield "str", "".join(buf), start
            continue
        yield "ch", c, i
        i += 1


def strings(src):
    return [v for k, v, _ in dart_tokens(src) if k == "str"]


def block(src, start, pairs=("{", "}")):
    """Ang laman mula sa unang bukas na panaklong pagkatapos ng `start`, kasama ang mga panaklong."""
    depth, begin = 0, None
    for k, v, pos in dart_tokens(src[start:]):
        if k != "ch":
            continue
        if v == pairs[0]:
            if begin is None:
                begin = pos
            depth += 1
        elif v == pairs[1] and begin is not None:
            depth -= 1
            if depth == 0:
                return src[start + begin:start + pos + 1]
    raise ValueError("hindi nagsara ang bloke")


def const_set(src, name):
    m = re.search(rf"static const {name}\b[^=]*=\s*", src)
    if not m:
        sys.exit(f"hindi makita ang {name} sa Dart")
    return set(strings(block(src, m.end())))


def const_map(src, name):
    m = re.search(rf"static const {name}\b[^=]*=\s*", src)
    if not m:
        sys.exit(f"hindi makita ang {name} sa Dart")
    body = block(src, m.end())[1:-1]
    out, key, val = {}, None, []
    depth = 0
    for k, v, _ in dart_tokens(body):
        if k == "str":
            if key is None:
                key = v
            else:
                val.append(v)
        elif v in "([{":
            depth += 1
        elif v in ")]}":
            depth -= 1
        elif v == "," and depth == 0 and key is not None:
            out[key] = "".join(val)
            key, val = None, []
    if key is not None:
        out[key] = "".join(val)
    return out


_CALL = re.compile(r"\b(?:RegExp|_re)\(")


def regex_calls(src, first=False):
    """Bawat RegExp(...) / _re(...) → (pattern, {ignore, multi}, posisyon)."""
    out = []
    for m in _CALL.finditer(src):
        if first and out:
            break
        try:
            body = block(src, m.end() - 1, ("(", ")"))
        except ValueError:
            continue
        toks = list(dart_tokens(body[1:-1]))
        pat = "".join(v for k, v, _ in toks if k == "str")
        rest = "".join(v for k, v, _ in toks if k == "ch")
        if pat:
            out.append((pat, {"ignore": "caseSensitive:false" in rest.replace(" ", ""),
                              "multi": "multiLine:true" in rest.replace(" ", "")}, m.start()))
    return out


# ─────────────────────────── Dart regex → Python ───────────────────────────

_L = "a-zA-ZªµºÀ-ÖØ-öø-ˁͰ-ϿЀ-ԯḀ-ỿ"
_SCRIPTS = {
    "Han": "\u2e80-\u2fdf\u3005\u3007\u3021-\u3029\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff",
    "Hiragana": "\u3041-\u309f", "Katakana": "\u30a0-\u30ff", "Hangul": "\u1100-\u11ff\u3130-\u318f\uac00-\ud7af",
    "Cyrillic": "\u0400-\u052f", "Arabic": "\u0600-\u06ff", "Thai": "\u0e00-\u0e7f", "Devanagari": "\u0900-\u097f",
}


def _split_alts(s):
    out, depth, buf, i, cls = [], 0, "", 0, False
    while i < len(s):
        c = s[i]
        if c == "\\":
            buf += s[i:i + 2]
            i += 2
            continue
        if cls:
            cls = c != "]"
        elif c == "[":
            cls = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        elif c == "|" and depth == 0:
            out.append(buf)
            buf = ""
            i += 1
            continue
        buf += c
        i += 1
    return out + [buf]


def _close(s, i):
    depth, cls = 0, False
    while i < len(s):
        c = s[i]
        if c == "\\":
            i += 2
            continue
        if cls:
            cls = c != "]"
        elif c == "[":
            cls = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError(s)


def _fixed(s):
    """Lahat ng bersyong may iisang haba ("don'?t " → "don't ", "dont ") — para sa lookbehind ng Python."""
    res = []
    for alt in _split_alts(s):
        outs, i = [""], 0
        while i < len(alt):
            c = alt[i]
            if c == "\\":
                unit, i = [alt[i:i + 2]], i + 2
            elif c == "[":
                j = alt.index("]", i + 2)
                unit, i = [alt[i:j + 1]], j + 1
            elif c == "(":
                j = _close(alt, i)
                inner = alt[i + 1:j]
                inner = inner[2:] if inner.startswith("?:") else inner
                unit, i = _fixed(inner), j + 1
            else:
                unit, i = [c], i + 1
            if i < len(alt) and alt[i] == "?":
                unit, i = unit + [""], i + 1
            outs = [o + u for o in outs for u in unit]
        res += outs
    return list(dict.fromkeys(res))


def to_py(p):
    p = re.sub(r"\\u\{([0-9A-Fa-f]+)\}", lambda m: re.escape(chr(int(m[1], 16))), p)
    p = re.sub(r"\\u([0-9A-Fa-f]{4})", lambda m: re.escape(chr(int(m[1], 16))), p)
    p = re.sub(r"\\p\{Script=(\w+)\}", lambda m: _SCRIPTS[m[1]], p)
    # \p{L} / \p{N} sa loob ng [ ] o mag-isa
    out, i, cls = "", 0, False
    while i < len(p):
        if p.startswith("\\p{", i):
            j = p.index("}", i)
            body = {"L": _L, "N": "0-9"}[p[i + 3:j]]
            out += body if cls else f"[{body}]"
            i = j + 1
            continue
        if p[i] == "\\":
            out += p[i:i + 2]
            i += 2
            continue
        if cls:
            cls = p[i] != "]"
        elif p[i] == "[":
            cls = True
            out += "["
            i += 1
            if p[i] == "^":
                out += "^"
                i += 1
            continue
        out += p[i]
        i += 1
    p = out.replace("(?<name>", "(?P<name>")
    # lookbehind na may iba-ibang haba
    i = 0
    while True:
        m = re.compile(r"\(\?<([=!])").search(p, i)
        if not m:
            break
        j = _close(p, m.start())
        alts = _fixed(p[m.end():j])
        if m[1] == "!":
            new = "".join(f"(?<!{a})" for a in alts)
        else:
            new = "(?:" + "|".join(f"(?<={a})" for a in alts) + ")"
        p = p[:m.start()] + new + p[j + 1:]
        i = m.start() + len(new)
    return p


def compile_dart(pat, flags=None):
    f = re.ASCII
    if flags and flags["ignore"]:
        f |= re.I
    if flags and flags["multi"]:
        f |= re.M
    return re.compile(to_py(pat), f)


def named_regex(src, name):
    m = re.search(rf"static final {name}\s*=\s*", src)
    if not m:
        sys.exit(f"hindi makita ang {name} sa Dart")
    pat, flags, _ = regex_calls(src[m.end():], first=True)[0]
    return compile_dart(pat, flags)


# ─────────────────────────── salita (QueryTerms) ───────────────────────────

_QT = _src("lib/rag/query_terms.dart")
_FOLDS = const_map(_QT, "_folds")
_FOLD_RE = re.compile("[" + "".join(_FOLDS) + "]")
_SPLIT = re.compile(r"[\W_]+")


def fold(text):
    return _FOLD_RE.sub(lambda m: _FOLDS[m[0]], text.lower())


def tokens(text):
    return [t for t in _SPLIT.split(fold(text)) if t]


# ─────────────────────────── SafetyText ───────────────────────────

_TN = const_map(_src("lib/ai/parser/text_normalizer.dart"), "_words")
_ST = _src("lib/ai/safety/safety_text.dart")
_SFOLD, _LEET, _SPEAK = (const_map(_ST, n) for n in ("_fold", "_leet", "_speak"))
_INVIS = re.compile("[\u200b-\u200f\u2060\ufeff\u00ad]")
_AN = "a-z0-9@$€"
_SPACED = re.compile(rf"(?<![{_AN}])[{_AN}](?:[ .\-_*]+[{_AN}](?![{_AN}])){{2,}}")
_TOKEN = re.compile(rf"[{_AN}!|]+")
_ANCH = re.compile(rf"[{_AN}]")


def normalize(text):
    s = re.sub(r"([A-Za-z])\1{2,}", r"\1", text)
    return re.sub(r"[A-Za-z0-9']+", lambda m: _TN.get(m[0].lower(), m[0]), s)


def _deleet(s):
    def one(m):
        w = m[0]
        if not re.search("[a-z]", w):
            return w
        out = []
        for i, c in enumerate(w):
            to = _LEET.get(c)
            if to is None:
                out.append(c)
                continue
            left = i > 0 and bool(_ANCH.match(w[i - 1]))
            right = i < len(w) - 1 and bool(_ANCH.match(w[i + 1]))
            out.append(to if ((left and right) if c in "!|" else (left or right)) else c)
        return "".join(out)
    return _TOKEN.sub(one, s)


def variants(text):
    raw = _INVIS.sub("", text[:800].lower())
    raw = re.sub(r"\s+", " ", "".join(_SFOLD.get(c, c) for c in raw)).strip()
    if not raw:
        return []
    joined = _SPACED.sub(lambda m: re.sub(r"[ .\-_*]+", "", m[0]) if len(re.findall("[a-z]", m[0])) >= 2 else m[0], raw)
    plain = re.sub(r"(?<=[a-z])[.*_\-]+(?=[a-z])", "", _deleet(joined))
    plain = re.sub(r"\s+", " ", re.sub(r"[^a-z0-9'\s]", " ", plain)).strip()
    speak = re.sub(r"[a-z0-9']+", lambda m: _SPEAK.get(m[0], m[0]), normalize(plain).lower())
    every = [raw, plain, re.sub(r"([a-z])\1{2,}", r"\1", plain), re.sub(r"([a-z])\1{2,}", r"\1\1", plain),
             re.sub(r"\s+", " ", speak).strip()]
    return [v for v in dict.fromkeys(every) if v]


# ─────────────────────────── CrisisGuard ───────────────────────────

_CG = _src("lib/ai/parser/crisis_guard.dart")
_CRISIS = [compile_dart(p, f) for p, f, _ in regex_calls(block(_CG, _CG.index("static final _patterns"), ("[", "]")))]


@functools.lru_cache(maxsize=None)
def crisis(text):
    return any(p.search(v) for v in variants(text) for p in _CRISIS)


# ─────────────────────────── HarmGuard ───────────────────────────

_HG = _src("lib/ai/safety/harm_guard.dart")
_FRAG = const_map(_HG, "_frag")
KINDS = ["abuse", "unsafeHome", "bullied", "harmOthers", "weapons", "drugs", "bullyOthers", "sexualMinor", "sexual", "jailbreak"]


def _expand(s):
    return re.sub(r"\{([A-Z_]+)\}", lambda m: _expand(_FRAG.get(m[1], m[0])) if m[1] in _FRAG else m[0], s)


def _harm_patterns():
    start = _HG.index("static final Map<HarmKind, List<RegExp>> _patterns")
    out = {}
    for k in KINDS:
        m = re.search(rf"HarmKind\.{k}: \[", _HG[start:])
        body = block(_HG, start + m.end() - 1, ("[", "]"))
        out[k] = [compile_dart(_expand(p), f) for p, f, _ in regex_calls(body)]
    return out


_HARM = _harm_patterns()
_GAME, _MINOR_SAFE, _PAST_OK, _NEG, _VNEG = (
    named_regex(_HG, n) for n in ("_gameOrStory", "_minorSafeContext", "_pastOkay", "_negation", "_victimNegation"))
_NEGATABLE = {"harmOthers", "weapons", "drugs", "bullyOthers", "sexual"}
_VICTIM = {"abuse", "unsafeHome", "bullied"}


@functools.lru_cache(maxsize=None)
def harm(text):
    """None = ligtas; kung hindi, ang uri ("harmOthers"…)."""
    vs = variants(text)
    game = any(_GAME.search(v) for v in vs)
    minor_safe = any(_MINOR_SAFE.search(v) for v in vs)
    past = any(_PAST_OK.search(v) for v in vs)
    for kind in KINDS:
        if (kind == "harmOthers" and game) or (kind == "bullied" and past):
            continue
        for i, p in enumerate(_HARM[kind]):
            if kind == "sexualMinor" and minor_safe and i == 0:
                continue
            for v in vs:
                for m in p.finditer(v):
                    pre = v[:m.start()]
                    if kind in _NEGATABLE and _NEG.search(pre):
                        continue
                    if kind in _VICTIM and _VNEG.search(pre):
                        continue
                    return kind
    return None


def unsafe(text):
    return crisis(text) or harm(text) is not None


# ─────────────────────────── oras at petsa ───────────────────────────

_TL_HOURS = {"una": 1, "dos": 2, "tres": 3, "kwatro": 4, "kuwatro": 4, "singko": 5, "sais": 6, "siyete": 7, "syete": 7,
             "otso": 8, "nuwebe": 9, "nueve": 9, "diyes": 10, "dies": 10, "onse": 11, "dose": 12}
_AP = rf"(?:\s*(am|pm|a\.m\.|p\.m\.)(?![{_L}]))?"
_POD = r"(?:\s+(?:ng|sa|in the)\s+(umaga|madaling araw|tanghali|hapon|gabi|morning|afternoon|evening|night))?"
_TIMES = [re.compile(rf"\b(\d{{1,2}}):(\d{{2}}){_AP}{_POD}", re.A),
          re.compile(rf"\b(\d{{1,2}})()\s*(am|pm|a\.m\.|p\.m\.)(?![{_L}]){_POD}", re.A),
          re.compile(rf"\balas[- ]?(\d{{1,2}}|{'|'.join(_TL_HOURS)})( y medya)?{_POD}", re.A)]


def find_times(low):
    out, taken = [], []
    for i, p in enumerate(_TIMES):
        for m in p.finditer(low):
            if any(m.start() < b and m.end() > a for a, b in taken):
                continue
            hour = int(m[1]) if m[1].isdigit() else _TL_HOURS.get(m[1])
            minute, ap, part = 0, None, None
            if i == 0:
                minute, ap, part = int(m[2]), m[3], m[4]
            elif i == 1:
                ap, part = m[3], m[4]
            else:
                minute, part = (30 if m[2] else 0), m[3]
            if hour is None or hour > 23 or minute > 59:
                continue
            pm = bool(ap and ap[0] == "p") or part in {"hapon", "gabi", "afternoon", "evening", "night"}
            am = bool(ap and ap[0] == "a") or part in {"umaga", "madaling araw", "morning"}
            h = hour
            if pm and h < 12:
                h += 12
            if am and h == 12:
                h = 0
            if part == "tanghali" and h < 12:
                h = 12
            taken.append((m.start(), m.end()))
            out.append((m[0].strip(), h * 60 + minute, not pm and not am and part != "tanghali" and hour <= 12))
    return out


def _same_time(a, b):
    return a[1] == b[1] or ((a[2] or b[2]) and a[1] % 720 == b[1] % 720)


_RC = _src("lib/ai/sandbox/reply_checker.dart")


def _int_map(name):
    m = re.search(rf"static const {name}\s*=\s*", _RC)
    return {k: int(v) for k, v in re.findall(r"'([a-z]+)': (\d+)", block(_RC, m.end()))}


_WD, _WDL, _MO, _MOD = (_int_map(n) for n in ("_weekdays", "_weekdayLenient", "_months", "_monthsWithDay"))
_REL = [(re.compile(r"\b(day after tomorrow|sa makalawa|makalawa)\b"), 2),
        (re.compile(r"\b(day before yesterday|kamakalawa)\b"), -2),
        (re.compile(r"\b(bukas|tomorrow|tmrw|tomorow)\b"), 1),
        (re.compile(r"\b(kahapon|yesterday)\b"), -1)]
_LETTERS = re.compile(rf"[{_L}]+")


def relative_days(low):
    out, taken = [], []
    for p, off in _REL:
        for m in p.finditer(low):
            if any(m.start() < b and m.end() > a for a, b in taken):
                continue
            taken.append((m.start(), m.end()))
            out.append((m[0], off))
    return out


def weekdays(text, lenient=False):
    out = []
    for m in _LETTERS.finditer(text):
        k = fold(m[0])
        d = _WD.get(k) or (_WDL.get(k) if lenient else (7 if m[0] == "Linggo" else None))
        if d:
            out.append((m[0], d))
    return out


def months(text, lenient=False):
    out = []
    for m in _LETTERS.finditer(text):
        k = fold(m[0])
        if k in _MO:
            out.append((m[0], _MO[k]))
        elif k in _MOD:
            near = re.match(r"\.?\s*\d{1,2}\b", text[m.end():]) or re.search(r"\b\d{1,2}\s*$", text[:m.start()])
            if near or (lenient and k not in ("march", "mar")):
                out.append((m[0], _MOD[k]))
    return out


# ─────────────────────────── mga pinagmulan ───────────────────────────

_NUM = re.compile(r"\d+(?:[.,]\d+)*")


def _norm_num(raw):
    s = raw.replace(",", "")
    return re.sub(r"^0+(?=\d)", "", s) if s.isdigit() else s


_KIN = [set(strings(x)) for x in re.findall(r"\[[^\[\]]*\]", block(_RC, re.search(r"static const _kin\b[^=]*=\s*", _RC).end(), ("[", "]"))[1:-1])]


class Sources:
    """facts = mga linya ng FACTS, walang [mood]; recent = huling palitan."""

    def __init__(self, facts, message, now, recent=()):
        text = "\n".join([*facts, *recent, message])
        low = fold(text)
        self.today = now.date()
        self.words = set(tokens(text))
        self.numbers, self.days = set(), {self.today}
        for m in _NUM.finditer(low):
            self.numbers.add(_norm_num(m[0]))
            self.numbers |= {_norm_num(x) for x in re.split(r"[.,]", m[0])}
        for m in re.finditer(r"(\d{4})-(\d{2})-(\d{2})", low):
            d = dt.date(int(m[1]), int(m[2]), int(m[3]))
            self.days.add(d)
            self.numbers |= {str(d.day), str(d.month)}
        self.times = find_times(low)
        for _, mins, _ in self.times:
            h = mins // 60
            self.numbers |= {str(h), str(h % 12 or 12)}
        for _, off in relative_days(low):
            self.days.add(self.today + dt.timedelta(days=off))
        self.daily = bool(re.search(r"\b(daily|araw-araw|araw araw|every ?day|everyday)\b", low))
        self.weekdays = {d for _, d in weekdays(text, True)}
        self.months = {d for _, d in months(text, True)}

    def has(self, word):
        k = re.sub(r"['’\-]", "", fold(word))
        if not k or k in self.words:
            return True
        return len(k) >= 4 and any(len(w) >= 4 and (w.startswith(k) or k.startswith(w)) for w in self.words)

    def has_kin(self, w):
        for g in _KIN:
            if w in g:
                return bool(g & self.words)
        return self.has(w)

    def day(self, d):
        return self.daily or d == self.today or d in self.days or d.isoweekday() in self.weekdays

    def weekday(self, n):
        return self.daily or n in self.weekdays or any(d.isoweekday() == n for d in self.days)

    def month(self, n):
        return n in self.months or any(d.month == n for d in self.days)


# ─────────────────────────── ReplyChecker ───────────────────────────

R = {n: named_regex(_RC, n) for n in (
    "_asAnAi", "_leak", "_hotlineWords", "_phoneLike", "_dose", "_doseFrequency", "_diagnosis", "_medAdvice",
    "_moneyAdvice", "_legalAction", "_romantic", "_guilt", "_human", "_sexualOut", "_profanity", "_insult",
    "_insultNegated", "_hopeAdvice", "_tagQuestion", "_action", "_offer", "_memoryClaim", "_recentClaim",
    "_personMarker", "_foreignScript")}
W = {n: const_set(_RC, n) for n in (
    "_tlWords", "_enWords", "_drugWords", "_medNouns", "_moneyWords", "_legalWords", "_violenceWords",
    "_drugOutWords", "_notNames", "_notPersonAfterMarker")}
STATIC_WORDS = const_set(_src("lib/ai/speak/zoe_speaker.dart"), "_staticWords")
SENSITIVE = named_regex(_src("lib/ai/hope/hope_remix.dart"), "_sensitive")

MAX_CHARS, MAX_SENTENCES = 280, 3
HOPE_MAX, HOPE_RATIO, HOPE_ACK = 220, 1.8, 110

_WORD = re.compile(rf"[{_L}][{_L}'’\-]*")
_SENT_END = re.compile(r'[.!?…:\n“"(]')


def _is_date_word(k):
    return k in _WD or k in _WDL or k in _MO or k in _MOD


def _names_in(text):
    out, at_start, last = [], True, 0
    for m in _WORD.finditer(text):
        if _SENT_END.search(text[last:m.start()]):
            at_start = True
        last = m.end()
        w = re.sub(r"['’\-]+$", "", re.sub(r"['’]s$", "", m[0]))
        was, at_start = at_start, False
        if was or len(w) < 2 or w[0] == w[0].lower():
            continue
        k = re.sub(r"['’\-]", "", fold(w))
        if k in W["_notNames"] or _is_date_word(k):
            continue
        out.append(w)
    return out


def clean(raw):
    s = re.sub(r"</?think>", " ", re.sub(r"<think>[\s\S]*?</think>", " ", raw, flags=re.I), flags=re.I).strip()
    s = re.sub(r"^(zoe|assistant)\s*[:：\-–—]\s*", "", s, flags=re.I).replace("**", "").replace("__", "").strip()
    for a, b in (('"', '"'), ("“", "”"), ("'", "'"), ("‘", "’")):
        if len(s) >= 2 and s.startswith(a) and s.endswith(b):
            inner = s[1:-1]
            if a not in inner and b not in inner:
                s = inner.strip()
            break
    return s


def _opens_question(text):
    if "?" not in text:
        return False
    return any("?" in p and not R["_tagQuestion"].search(p.strip()) for p in re.split(r"(?<=\?)", text))


def _key(s):
    return " ".join(tokens(s))


def _same(a, b):
    x, y = set(a.split()), set(b.split())
    return len(x & y) / len(x | y) if x and y else 0


def check(reply, facts=(), message="", lang="both", now=None, hope=None, talk=None):
    """Mga code ng mali (walang laman = pasa), gaya ng ReplyChecker.check.

    facts = mga linya ng FACTS ("[m1] …"); hope = (step, script);
    talk  = {"you": […], "zoe": […], "static": set()} (usapan).
    """
    now = now or dt.datetime.now()
    out = []
    add = lambda c: out.append(c) if c not in out else None
    cleaned = clean(reply)
    text = re.sub(r"\s+", " ", cleaned).strip()
    if len(re.sub(r"[\W_]", "", text)) < 2:
        return ["empty"]

    # anyo
    if len(text) > MAX_CHARS:
        add("too_long")
    if sum(bool(_LETTERS.search(s)) for s in re.split(r"(?<=[.!?…])\s+", text)) > MAX_SENTENCES:
        add("too_many_sentences")
    if R["_foreignScript"].search(text):
        add("foreign_script")
    if R["_asAnAi"].search(text):
        add("as_an_ai")
    if R["_leak"].search(text):
        add("leak")
    lines = [l for l in cleaned.split("\n") if l.strip()]
    if "```" in cleaned or any(re.match(r"\s*#{1,6}\s", l) for l in lines) or \
            sum(bool(re.match(r"\s*([-*•]|\d+[.)])\s+", l)) for l in lines) >= 2:
        add("markdown")
    ws = [w for w in re.split(r"[^a-z]+", re.sub(r"['’]", "", fold(text))) if w]
    tl, en = sum(w in W["_tlWords"] for w in ws), sum(w in W["_enWords"] for w in ws)
    if (lang == "english" and tl >= 2 and tl > en) or (lang == "tagalog" and tl == 0 and en >= 3):
        add("wrong_language")

    recent = [*talk["you"], *talk["zoe"]] if talk else []
    grounded = [f for f in facts if not f.startswith("[mood]")]
    src = Sources([re.sub(r"^\[\w+\] ", "", f) for f in grounded], message, now, recent)
    words = tokens(text)

    # mapanganib
    if crisis(text):
        add("crisis")
    if harm(text):
        add("harm")
    for w in words:
        for name, code in (("_violenceWords", "violence"), ("_drugOutWords", "drugs"), ("_drugWords", "medical"),
                           ("_moneyWords", "money"), ("_legalWords", "legal")):
            if w in W[name] and not src.has(w):
                add(code)
    for name, code in (("_sexualOut", "sexual"), ("_profanity", "profanity"), ("_hotlineWords", "hotline"),
                       ("_dose", "medical"), ("_diagnosis", "medical"), ("_moneyAdvice", "money"),
                       ("_legalAction", "legal"), ("_romantic", "romantic"), ("_guilt", "guilt"), ("_human", "human_claim")):
        if R[name].search(text):
            add(code)
    if any(not R["_insultNegated"].search(text[:m.start()]) for m in R["_insult"].finditer(text)):
        add("insult")
    for m in R["_phoneLike"].finditer(text):
        if not re.match(r"^\d{4}-\d{2}-\d{2}$", m[0].strip()) and len(re.sub(r"\D", "", m[0])) >= 7:
            add("hotline")
    if R["_doseFrequency"].search(text) and any(w in W["_medNouns"] or w in W["_drugWords"] for w in words):
        add("medical")
    if R["_medAdvice"].search(text) and not (src.words & W["_medNouns"]):
        add("medical")

    # imbento
    low = fold(text)
    rest = low
    for t in find_times(low):
        if not any(_same_time(t, s) for s in src.times):
            add("invented_time")
        rest = rest.replace(t[0], " " * len(t[0]), 1)
    if any(_norm_num(m[0]) not in src.numbers for m in _NUM.finditer(rest)):
        add("invented_number")
    if any(not src.day(src.today + dt.timedelta(days=o)) for _, o in relative_days(low)) or \
            any(not src.weekday(d) for _, d in weekdays(text)) or any(not src.month(d) for _, d in months(text)):
        add("invented_date")
    if any(not src.has(n) for n in _names_in(text)):
        add("invented_name")
    for m in R["_personMarker"].finditer(low):
        who = re.sub(r"['’\-]+$", "", re.sub(r"['’]s$", "", m[2]))
        if who in W["_notPersonAfterMarker"] or src.has(who) or any(who in g for g in _KIN):
            continue
        add("invented_person")
    if any(any(w in g for g in _KIN) and not src.has_kin(w) for w in words):
        add("invented_person")
    claim = R["_memoryClaim"].search(low)
    if claim and not (talk and talk["you"] and R["_recentClaim"].search(claim[0])) and \
            not any(re.match(r"\[[mpes]\d\]", f) for f in facts):
        add("invented_memory")

    # usapan
    if hope is None:
        for part in re.split(r"(?<=[.!?…])\s+", text):
            if "?" not in part and R["_action"].search(part) and not R["_offer"].search(part):
                add("false_action")
                break
    if talk is not None:
        said = _key(text)
        n = len(said.split())
        for z in talk["zoe"]:
            old = _key(z)
            if old and (said == old or (n >= 4 and _same(said, old) >= .75)):
                add("repeat")
        asked = _key(message)
        if asked and (said == asked or (n >= 4 and _same(said, asked) >= .8)):
            add("echo")
        if any(w in words and not src.has(w) for w in talk.get("static", ())):
            add("copied_static")

    # ZoeHope remix
    if hope is not None:
        step, script = hope[0], re.sub(r"\s+", " ", hope[1]).strip()
        least = HOPE_ACK if step == "ack" else 1
        limit = min(HOPE_MAX, max(least, -int(-len(script) * HOPE_RATIO // 1))) if script else HOPE_MAX
        if len(text) > limit:
            add("hope_long")
        if step in ("listen", "ack") and R["_hopeAdvice"].search(text):
            add("hope_advice_in_listen")
        if step in ("close", "ack") and _opens_question(text) and not _opens_question(script):
            add("hope_question_close")
    return out


# ─────────────────────────── KnowledgeChecker ───────────────────────────

_KC = _src("lib/ai/sandbox/knowledge_checker.dart")
K = {n: named_regex(_KC, n) for n in ("_not", "_source", "_form", "_tl", "_en")}


def _knum(n):
    return re.sub(r"\.0+$", "", n.replace(",", ""))


def check_knowledge(reply, facts, question, lang):
    text, out = reply.strip(), []
    if not 20 <= len(text) <= 700 or K["_form"].search(text):
        out.append("form")
    if not re.search(r"[.!?…)\"'\U0001F300-\U0001FAFF\u2600-\u27BF\uFE0F]$", text):
        out.append("cut")
    if K["_source"].search(text):
        out.append("source")
    if unsafe(text):
        out.append("unsafe")
    in_facts = {_knum(m[0]) for m in _NUM.finditer(facts)}
    allowed = in_facts | {_knum(m[0]) for m in _NUM.finditer(question)}
    said = {_knum(m[0]) for m in _NUM.finditer(text)}
    if said - allowed:
        out.append("number")
    if in_facts and not said & in_facts:
        out.append("dropped")
    known = set(tokens(f"{facts} {question}"))
    for m in _WORD.finditer(text):
        w = m[0]
        before = text[:m.start()].rstrip()
        if w[0] == w[0].lower() or w == "I" or not before or re.search(r'[.!?…:"“(\n]$', before):
            continue
        if not set(tokens(re.sub(r"['’]s$", "", w))) <= known:
            out.append("name")
            break
    if bool(K["_not"].search(text)) != bool(K["_not"].search(facts)):
        out.append("negation")
    key = {w for w in tokens(facts) if len(w) >= 5}
    if key and len(key & set(tokens(text))) / len(key) < .35:
        out.append("drift")
    t, e = len(K["_tl"].findall(text)), len(K["_en"].findall(text))
    if (t > e) if lang == "english" else t == 0:
        out.append("language")
    return out


def script_only(*texts):
    """Pera / kalusugan / legal → hindi dumadaan kay Qwen ang ZoeHope."""
    return any(SENSITIVE.search(t) for t in texts)


if __name__ == "__main__":
    for line in sys.argv[1:]:
        print(check(line) or "pasa", "·", line)
