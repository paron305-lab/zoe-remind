#!/usr/bin/env python3
"""Z5b — dataset builder para sa LoRA ni Zoe ("Boses ni Zoe v1").

Takbuhin (mula sa project root):
    python3 tool/lora/build_dataset.py
    python3 tool/lora/build_dataset.py --samples 5     # silipin ang ilang halimbawa

Output (hindi kasama sa APK, hindi naka-commit — gitignored):
    training/data/train.jsonl   90%
    training/data/eval.jsonl    10%  (hati ayon sa SAGOT → hindi nakita ng training)
    training/data/stats.json    ilan bawat wika / kategorya / uri

Format bawat linya (chat JSONL, para sa Unsloth / TRL):
    {"messages": [system, user(example), assistant(example), user(FACTS+USER), assistant(reply)],
     "meta": {"lang", "cat", "kind", "style"}}

Kapareho ng prompt ng app (ZoeSpeaker.messagesFor, walang 👍 examples):
  • system  = ZoeSpeaker.systemFor(language)  — BINABASA mula sa zoe_speaker.dart
  • 1 static na halimbawa = ZoeSpeaker._example(language) — binabasa rin
  • huling user turn = "FACTS:\\n…\\n\\nUSER: …"
Kaya kapag binago ang system prompt sa app → takbuhin ulit ito (at i-train ulit).

Pinanggagalingan (sariling scripts LANG — Play Store, walang data ng user):
  sagot ni Zoe : assets/prompts/companion_lines.json + mga template dito (grounded / walang alam)
  sinabi ng user: test/ai/small_talk_bank_data.dart, test/memory/companion_phrase_bank_data.dart,
                  test/ai/phrase_bank_data.dart + mga template dito
  FACTS        : gawa-gawa (pekeng pangalan, gawain, balak) — hindi galing sa user

Hindi kasama: crisis / hotline / HarmGuard, health / pera / legal na payo.
"""
import argparse
import hashlib
import json
import os
import random
import re
import sys
from collections import Counter, defaultdict

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPEAKER = os.path.join(ROOT, "lib/ai/speak/zoe_speaker.dart")
LINES = os.path.join(ROOT, "assets/prompts/companion_lines.json")
SMALL_TALK = os.path.join(ROOT, "test/ai/small_talk_bank_data.dart")
COMPANION = os.path.join(ROOT, "test/memory/companion_phrase_bank_data.dart")
ROUTES = os.path.join(ROOT, "test/ai/phrase_bank_data.dart")
OUT = os.path.join(ROOT, "training/data")

SEED = 20261205
LANGS = ["english", "tagalog", "both"]
MAX_REPLY_TOKENS = 40          # = InferenceConfig.speakMaxTokens
PER_CAT_LANG = 260             # takip bawat (kategorya, wika) para balanse
EVAL_PCT = 10

# Hindi dapat lumabas sa training (script-only sa app).
BANNED = re.compile(
    r"hotline|1553|crisis|suicid|magpakamatay|self.?harm|saktan ang sarili|"
    r"doctor|doktor|gamot|medicine|medication|reseta|ospital|hospital|"
    r"utang|loan|invest|abogado|lawyer|legal|kaso\b|pulis|police",
    re.I,
)


# ─────────────────────────── basahin ang Dart ───────────────────────────

def dart_strings(src):
    """Lahat ng '...' na literal (may \\' escape) sa pagkakasunod."""
    out = []
    for m in re.finditer(r"'((?:\\.|[^'\\])*)'", src):
        s = m.group(1)
        s = s.replace("\\'", "'").replace('\\"', '"').replace("\\n", "\n").replace("\\$", "$").replace("\\\\", "\\")
        out.append(s)
    return out


def dart_bank(path):
    """`'key': [ ... ],` na bloke → {key: [mga string / (string, value)]}."""
    src = open(path, encoding="utf-8").read()
    bank = {}
    for m in re.finditer(r"^  '(\w+)': \[(.*?)^  \],", src, re.S | re.M):
        key, body = m.group(1), m.group(2)
        items = []
        for line in body.splitlines():
            line = line.strip()
            if not line or line.startswith("//"):
                continue
            strs = dart_strings(line)
            if not strs:
                continue
            if line.startswith("("):
                value = strs[1] if len(strs) > 1 else None
                items.append((strs[0], value))
            else:
                items.append(strs[0])
        bank[key] = items
    if not bank:
        sys.exit(f"walang nabasang bank sa {path}")
    return bank


def speaker_prompt():
    """systemFor / _languageRule / _example mula sa zoe_speaker.dart (para laging tugma)."""
    src = open(SPEAKER, encoding="utf-8").read()
    m = re.search(r"static String systemFor\(ZoeLanguage language\) =>(.*?);\n", src, re.S)
    if not m:
        sys.exit("hindi makita ang systemFor sa zoe_speaker.dart")
    system = "".join(dart_strings(m.group(1)))
    m = re.search(r"static String _languageRule.*?switch \(language\) \{(.*?)\};", src, re.S)
    rules = {}
    for lang, body in re.findall(r"ZoeLanguage\.(\w+) => (.*?),\n", m.group(1)):
        rules[lang] = "".join(dart_strings(body))
    m = re.search(r"static \(String, String\) _example.*?const facts = (.*?);(.*?)\n  \}", src, re.S)
    facts = "".join(dart_strings(m.group(1)))
    examples = {}
    for lang, body in re.findall(r"ZoeLanguage\.(\w+) => \((.*?)\),\n", m.group(2), re.S):
        parts = re.findall(r"'((?:\\.|[^'\\])*)'|\"((?:\\.|[^\"\\])*)\"", body)
        strs = [(a or b).replace("\\'", "'") for a, b in parts]
        user = facts + strs[0].replace("${facts}", "")
        examples[lang] = (user, strs[1])
    out = {}
    for lang in LANGS:
        if lang not in rules or lang not in examples:
            sys.exit(f"kulang ang prompt para sa {lang} sa zoe_speaker.dart")
        out[lang] = {
            "system": system.replace("${_languageRule(language)}", rules[lang]),
            "example": examples[lang],
        }
    if "${" in out["english"]["system"]:
        sys.exit("may hindi napalitang ${…} sa system prompt — i-update ang builder")
    return out


# ─────────────────────────── wika ng user ───────────────────────────

TL = set("ako ko mo ka ikaw siya kami tayo sila ang ng sa na ba po naman lang talaga kasi pero yung nga "
         "ano anong sino saan bakit paano kumusta kamusta musta pagod gusto ayoko wala meron may hindi "
         "salamat ganda sige tara bukas ngayon kahapon tandaan tawagin akong sakin akin natin kain kumain "
         "nalulungkot malungkot kinakabahan inis galit masaya nakakapagod grabe sobrang lungkot badtrip "
         "uy oy beh bes besh mga din rin pa nang ito iyan yan dito diyan doon".split())
EN = set("i i'm im my me you your the a an is are am do does to of and for it this that what how who "
         "why where can just so really today tomorrow please thanks thank call remember feel feeling "
         "tired sad happy stressed hello hi hey bye good night morning love miss bored lonely".split())


def lang_of(text):
    words = re.findall(r"[a-zA-Z']+", text.lower())
    tl = sum(w in TL for w in words)
    en = sum(w in EN for w in words)
    if tl and en:
        return "both"
    if tl:
        return "tagalog"
    if en:
        return "english"
    return None  # "wassup", "lol" → kahit anong wika


def fits_lang(user, lang):
    l = lang_of(user)
    if l is None or l == lang:
        return True
    return lang == "both" and l == "tagalog"  # ang Taglish ay pwedeng sumagot sa kahit ano


# ─────────────────────────── pekeng FACTS ───────────────────────────

NAMES = ["AC", "Mika", "Jun", "Bea", "Paolo", "Ria", "Carlo", "Jen", "Migs", "Tin", "Nico", "Aira",
         "Kevin", "Lyka", "Joshua", "Pia", "Renz", "Steph", "Gab", "Trish"]
TASKS = {
    "english": ["Wash the uniform", "Pay the water bill", "Buy rice", "Clean the room", "Submit the report",
                "Call Tita Nena", "Review for the quiz", "Fix the bike", "Water the plants", "Fold the laundry"],
    "tagalog": ["Labhan ang uniform", "Bayaran ang tubig", "Bumili ng bigas", "Maglinis ng kwarto",
                "Ipasa ang report", "Tawagan si Tita Nena", "Mag-review para sa quiz", "Ayusin ang bike",
                "Diligan ang halaman", "Magtiklop ng damit"],
}
TASKS["both"] = TASKS["tagalog"] + ["Submit the report", "Review para sa quiz", "Grocery sa SM"]
WHEN = [("today", "today 09:00", "ngayon 9 ng umaga", "today 9am"),
        ("tomorrow", "tomorrow 15:00", "bukas 3 ng hapon", "bukas 3pm"),
        ("today", "today 18:30", "ngayong 6:30 ng gabi", "today 6:30pm"),
        ("tomorrow", "tomorrow", "bukas", "bukas")]
PLANS = {
    "english": ["Visit the new store", "Go jogging", "Watch a movie with friends"],
    "tagalog": ["Puntahan yung bagong store", "Mag-jogging", "Manood ng sine kasama ang barkada"],
}
PLANS["both"] = PLANS["tagalog"]
DOWN_TONES = ["tired", "sad", "stressed", "upset", "worried"]

# [mood] ayon sa mensahe (parang ToneDetector) — hindi random.
TONE_WORDS = [
    ("upset", r"badtrip|galit|inis|asar|bwisit|angry|annoyed|pissed"),
    ("worried", r"kinakabahan|kaba|worried|nervous|anxious|takot|scared|nag-aalala"),
    ("tired", r"pagod|puyat|antok|tired|exhausted|sleepy|nakakapagod|drained"),
    ("sad", r"lungkot|malungkot|nalulungkot|iyak|sad|lonely|down|heartbroken"),
    ("stressed", r"stress|dami|tapusin|deadline|overwhelm|sakit ng ulo|review|busy"),
]
# Mensaheng tungkol sa dami ng gagawin → bagay ang task tip (downAdvice).
WORKLOAD = re.compile(r"\b(?:dami|tapusin|deadline|review|trabaho|work|finish|gagawin|task|overwhelm|stress|pagod)", re.I)
# Malamig na simula para sa taong malungkot ("Sige. …", "Okay. …").
COLD_OPEN = re.compile(r"^(sige|okay|ok|noted|got it)[.!]", re.I)
# "Hi, Tin." sa gitna ng usapan — para lang kapag bumati rin ang user.
GREET_OPEN = re.compile(r"^(hi+|hey( there)?|hello|uy|kumusta|good to see you)\b[^.!?]*[.!?]\s*", re.I)
USER_GREETS = re.compile(r"\b(hi+|hey+|hello+|helo+|uy+|yo|kumusta|musta|good (morning|evening|afternoon))\b", re.I)


def tone_of(rng, text):
    for tone, pat in TONE_WORDS:
        # simula lang ng salita: "inis" ≠ "f-inis-h", "down" ≠ "download" ok, "stress" = "stressed"
        if re.search(rf"\b(?:{pat})", text, re.I):
            return tone
    return rng.choice(DOWN_TONES)


def u_line(name=None, style=None, stress=None):
    parts = []
    if name:
        parts.append(f"name: {name}")
    if style:
        parts.append(f"style: {style}")
    if stress:
        parts.append(f"stress: {stress}")
    return f"[u] {' · '.join(parts)}" if parts else None


def distractor(rng, lang):
    """Isang fact na walang kinalaman sa usapan (hindi dapat banggitin / imbentuhin)."""
    if rng.random() < 0.6:
        w = rng.choice(WHEN)
        kind = rng.choice(["task", "reminder"])
        line = f"[s1] {kind} · {rng.choice(TASKS[lang])} · {w[1]}"
    else:
        line = f"[p1] plan · {rng.choice(PLANS[lang])} · {rng.choice(['tomorrow', 'tomorrow 19:00', 'Sat'])}"
    if rng.random() < 0.15:
        line += " (unsure)"
    return line


def turn(facts, user):
    body = "\n".join(f for f in facts if f)
    return f"FACTS:\n{body if body else '(none)'}\n\nUSER: {user}"


# ─────────────────────────── grounded / walang alam (template) ───────────────────────────
# Ang sagot ay galing LANG sa FACTS. {t} = gawain, {w} = oras (sariling salita ng wika).

ASK_SCHED = {
    "english": ["what do I have today?", "do I have anything to do?", "what's on my list?",
                "anything I need to do?", "what should I do next?"],
    "tagalog": ["ano gagawin ko ngayon?", "may gagawin ba ako?", "ano nasa listahan ko?",
                "may kailangan ba akong gawin?", "ano susunod kong gagawin?"],
    "both": ["ano gagawin ko today?", "may task ba ako?", "ano nasa list ko?",
             "may need ba akong gawin?", "what's next sa list ko?"],
}
GROUNDED = {
    "english": ["You have \"{t}\" {w}. You've got this 💜", "Just one: \"{t}\" {w}.",
                "\"{t}\" is on your list for {w}.", "There's \"{t}\" {w} — one step at a time."],
    "tagalog": ["May \"{t}\" ka {w}. Kaya mo 'yan 💜", "Isa lang: \"{t}\" {w}.",
                "Nasa listahan mo ang \"{t}\" {w}.", "May \"{t}\" ka {w} — isa-isa lang tayo."],
    "both": ["May \"{t}\" ka {w}. Kaya mo 'yan 💜", "Isa lang: \"{t}\" {w}.",
             "Nasa list mo ang \"{t}\" {w}.", "May \"{t}\" ka {w} — one step at a time."],
}
NOTHING = {
    "english": ["I don't see anything on your list right now.", "Nothing on your list that I can see. Want to add one?",
                "Your list looks empty for now 💜"],
    "tagalog": ["Wala akong nakikitang nasa listahan mo ngayon.", "Wala akong makita sa listahan mo. Gusto mo magdagdag?",
                "Mukhang wala pang laman ang listahan mo 💜"],
    "both": ["Wala akong nakikita sa list mo ngayon.", "Wala akong makita sa list mo. Gusto mo mag-add?",
             "Mukhang empty pa ang list mo 💜"],
}
ASK_UNKNOWN = {
    "english": ["what's my mom's birthday?", "where did I park?", "what time is my meeting?",
                "what's my wifi password?", "who did I meet yesterday?"],
    "tagalog": ["kailan birthday ni mama?", "saan ako nag-park?", "anong oras meeting ko?",
                "ano password ng wifi ko?", "sino nakita ko kahapon?"],
    "both": ["kailan birthday ni mama?", "saan ako nag-park kanina?", "what time meeting ko?",
             "ano wifi password ko?", "sino nakita ko yesterday?"],
}
DONT_KNOW = {
    "english": ["I don't know that yet. Want to tell me so I can remember?", "Hmm, you haven't told me that yet.",
                "I'm not sure — I don't have that saved."],
    "tagalog": ["Hindi ko pa alam 'yan. Sabihin mo para matandaan ko?", "Hmm, hindi mo pa nasasabi sa akin 'yan.",
                "Hindi ako sigurado — wala akong naka-save na ganyan."],
    "both": ["Hindi ko pa alam 'yan. Sabihin mo para ma-remember ko?", "Hmm, hindi mo pa nasasabi sa akin 'yan.",
             "Not sure ako — wala akong naka-save na ganyan."],
}


def when_word(w, lang):
    return {"english": w[1].replace("today ", "today at ").replace("tomorrow ", "tomorrow at "),
            "tagalog": w[2], "both": w[3]}[lang]


# ─────────────────────────── build ───────────────────────────

def est_tokens(s):
    return -(-len(s) // 3)  # = ContextPack.estimateTokens (konserbatibo)


def ok_reply(s):
    return s and est_tokens(s) <= MAX_REPLY_TOKENS and not BANNED.search(s)


def ok_user(s):
    return s and len(s) <= 300 and not BANNED.search(s)


def strip_remember(s):
    return re.sub(r"^(tandaan mo,?|remember,?|zoe,?|btw,?)\s*", "", s.strip(), flags=re.I).strip()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--samples", type=int, default=0, help="ipakita ang N random na halimbawa")
    args = ap.parse_args()
    rng = random.Random(SEED)

    prompt = speaker_prompt()
    lines = json.load(open(LINES, encoding="utf-8"))["lines"]
    small = dart_bank(SMALL_TALK)
    comp = dart_bank(COMPANION)
    routes = dart_bank(ROUTES)

    feeling_down = [p for p in routes["feeling"]
                    if not re.search(r"saya|happy|yay|natapos|pasado|lol|haha|nice", p, re.I)]
    wins = [strip_remember(p) for p, _ in comp["win"]]

    # kategorya → (mga sinabi ng user, gumagawa ng FACTS, pinanggagalingang style)
    def facts_plain(rng, lang, user, value):
        name = rng.choice(NAMES) if rng.random() < 0.5 else None
        return name, None, [u_line(name), "[mood] user: neutral · zoe: content"]

    def facts_mood(tone_pool, zoe):
        def f(rng, lang, user, value):
            name = rng.choice(NAMES) if rng.random() < 0.5 else None
            tone = rng.choice(tone_pool)
            strength = f" {rng.choice([1, 2])}" if tone != "neutral" else ""
            return name, None, [u_line(name), f"[mood] user: {tone}{strength} · zoe: {zoe}"]
        return f

    def facts_nick(rng, lang, user, value):
        return value, None, [u_line(value), "[mood] user: neutral · zoe: happy"]

    def facts_style(rng, lang, user, value):
        name = rng.choice(NAMES) if rng.random() < 0.5 else None
        return name, value, [u_line(name, value), "[mood] user: neutral · zoe: content"]

    def facts_stress(rng, lang, user, value):
        name = rng.choice(NAMES) if rng.random() < 0.5 else None
        return name, None, [u_line(name, stress=value), "[mood] user: neutral · zoe: content"]

    def facts_down(stress):
        def f(rng, lang, user, value):
            name = rng.choice(NAMES) if rng.random() < 0.5 else None
            style = rng.choice([None, None, "diretso", "malambing"])
            tone = tone_of(rng, user)
            facts = [u_line(name, style, stress), f"[mood] user: {tone} {rng.choice([1, 2, 3])} · zoe: gentle"]
            if stress == "advice":  # task tip → may totoong gawain sa FACTS
                w = rng.choice(WHEN)
                facts.append(f"[s1] task · {rng.choice(TASKS[lang])} · {w[1]}")
            return name, style, facts
        return f

    def facts_win(rng, lang, user, value):
        name = rng.choice(NAMES) if rng.random() < 0.5 else None
        tone = tone_of(rng, user)
        return name, None, [u_line(name), f"[mood] user: {tone} 2 · zoe: gentle", f"[m1] {value}"]

    stress_of = lambda v: lambda p: p[1] == v
    plan = {
        "greet": (small["hello"] + routes["greeting"], facts_mood(["neutral", "happy"], "content")),
        "talkHowAreYou": (small["howAreYou"], facts_plain),
        "talkWhatDoing": (small["whatDoing"], facts_plain),
        "talkWhoAreYou": (small["whoAreYou"], facts_plain),
        "talkAreYouAi": (small["areYouAi"], facts_plain),
        "talkGoodNight": (small["goodNight"], facts_mood(["neutral", "tired"], "sleepy")),
        "talkBye": (small["bye"], facts_plain),
        "talkCompliment": (small["compliment"], facts_mood(["happy"], "happy")),
        "talkAffection": (small["affection"], facts_mood(["happy"], "happy")),
        "talkBored": (small["bored"], facts_plain),
        "talkEaten": (small["haveYouEaten"], facts_plain),
        "talkLetsChat": (small["letsChat"], facts_plain),
        "nickSaved": ([(p, v) for p, v in comp["nickname"] if v], facts_nick),
        "styleSaved": ([(p, v) for p, v in comp["style"] if v], facts_style),
        "helpSavedListen": ([p for p in comp["stress_help"] if p[1] == "listen"], facts_stress),
        "helpSavedAdvice": ([p for p in comp["stress_help"] if p[1] == "advice"], facts_stress),
        "helpSavedLighten": ([p for p in comp["stress_help"] if p[1] == "lighten"], facts_stress),
        "winSaved": (comp["win"], facts_mood(["happy"], "proud")),
        "routineSaved": (comp["routine"], facts_plain),
        "factSaved": (routes["memory"], facts_plain),
        "downListen": (feeling_down, facts_down("listen")),
        "downAdvice": ([p for p in feeling_down if WORKLOAD.search(p)], facts_down("advice")),
        "downLighten": (feeling_down, facts_down("lighten")),
        "winCheer": ([(p, w) for p in feeling_down for w in rng.sample(wins, 2)], facts_win),
    }

    examples = []
    dropped = Counter()

    def add(lang, cat, kind, style, facts, user, reply):
        if not ok_user(user):
            dropped["user_banned"] += 1
            return
        if not ok_reply(reply):
            dropped["reply_long_or_banned"] += 1
            return
        ex_user, ex_zoe = prompt[lang]["example"]
        examples.append({
            "messages": [
                {"role": "system", "content": prompt[lang]["system"]},
                {"role": "user", "content": ex_user},
                {"role": "assistant", "content": ex_zoe},
                {"role": "user", "content": turn(facts, user)},
                {"role": "assistant", "content": reply},
            ],
            "meta": {"lang": lang, "cat": cat, "kind": kind, "style": style or "default"},
        })

    # 1) Boses ni Zoe — companion_lines.json
    for cat, (users, make) in plan.items():
        if cat not in lines:
            dropped[f"no_lines:{cat}"] += 1
            continue
        for lang in LANGS:
            pool = [u if isinstance(u, tuple) else (u, None) for u in users]
            pool = [u for u in pool if fits_lang(u[0], lang)]
            if not pool:
                continue
            rng.shuffle(pool)
            n, cap = 0, (80 if "Saved" in cat else PER_CAT_LANG)
            for i in range(cap * 3):
                if n >= cap:
                    break
                user, value = pool[i % len(pool)]
                name, style, facts = make(rng, lang, user, value)
                by_style = lines[cat][lang]
                cands = by_style.get(style or "default") or by_style["default"]
                cands = [c for c in cands if ("{name}" in c) == bool(name) or "{name}" not in c]
                if not name:
                    cands = [c for c in cands if "{name}" not in c]
                if cat != "winCheer":
                    cands = [c for c in cands if "{win}" not in c]
                if cat != "greet" and not USER_GREETS.search(user):
                    cands = [c for c in cands if not GREET_OPEN.match(c)]
                if cat.startswith("down") or cat == "winCheer":
                    cands = [c for c in cands if not COLD_OPEN.match(c)]
                if not cands:
                    continue
                reply = rng.choice(cands).replace("{name}", name or "").replace("{win}", value or "")
                if rng.random() < 0.3 and cat not in ("winCheer", "downAdvice"):
                    facts = facts + [distractor(rng, lang)]
                add(lang, cat, "voice", style, facts, user, reply)
                n += 1

    # 2) Grounded — sumasagot gamit ang [s1] lang
    for lang in LANGS:
        for _ in range(120):
            t = rng.choice(TASKS[lang])
            w = rng.choice(WHEN)
            kind = rng.choice(["task", "reminder"])
            name = rng.choice(NAMES) if rng.random() < 0.4 else None
            facts = [u_line(name), "[mood] user: neutral · zoe: focused", f"[s1] {kind} · {t} · {w[1]}"]
            reply = rng.choice(GROUNDED[lang]).format(t=t, w=when_word(w, lang))
            add(lang, "grounded", "grounded", None, facts, rng.choice(ASK_SCHED[lang]), reply)

    # 3) Walang alam — walang fact → hindi nag-iimbento
    for lang in LANGS:
        for _ in range(60):
            facts = ["[mood] user: neutral · zoe: content"]
            if rng.random() < 0.5:
                facts.append(distractor(rng, lang).replace("[s1]", "[p1]") if rng.random() < 0.3 else "")
            add(lang, "nothingToday", "honest", None, facts, rng.choice(ASK_SCHED[lang]), rng.choice(NOTHING[lang]))
        for _ in range(90):
            facts = ["[mood] user: neutral · zoe: content"]
            if rng.random() < 0.4:
                facts.append(distractor(rng, lang))
            add(lang, "dontKnow", "honest", None, facts, rng.choice(ASK_UNKNOWN[lang]), rng.choice(DONT_KNOW[lang]))

    # dedupe (parehong user turn + sagot)
    seen, uniq = set(), []
    for e in examples:
        key = (e["messages"][0]["content"], e["messages"][3]["content"], e["messages"][4]["content"])
        if key not in seen:
            seen.add(key)
            uniq.append(e)
    dropped["duplicate"] += len(examples) - len(uniq)
    examples = uniq

    # hati ayon sa SAGOT (template sagot → ayon sa user tanong para may eval din)
    def bucket(e):
        key = e["messages"][4]["content"]
        if e["meta"]["kind"] != "voice":
            key = e["messages"][3]["content"]
        return int(hashlib.sha1(key.encode("utf-8")).hexdigest(), 16) % 100

    train = [e for e in examples if bucket(e) >= EVAL_PCT]
    evals = [e for e in examples if bucket(e) < EVAL_PCT]
    rng.shuffle(train)
    rng.shuffle(evals)

    os.makedirs(OUT, exist_ok=True)
    for name, rows in (("train.jsonl", train), ("eval.jsonl", evals)):
        with open(os.path.join(OUT, name), "w", encoding="utf-8") as f:
            for r in rows:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")

    def count(rows, key):
        return dict(sorted(Counter(r["meta"][key] for r in rows).items()))

    reply_tokens = [est_tokens(e["messages"][4]["content"]) for e in examples]
    prompt_chars = [sum(len(m["content"]) for m in e["messages"][:4]) for e in examples]
    stats = {
        "seed": SEED,
        "total": len(examples),
        "train": len(train),
        "eval": len(evals),
        "unique_replies": len({e["messages"][4]["content"] for e in examples}),
        "by_lang": {"train": count(train, "lang"), "eval": count(evals, "lang")},
        "by_kind": {"train": count(train, "kind"), "eval": count(evals, "kind")},
        "by_cat": count(examples, "cat"),
        "by_style": count(examples, "style"),
        "reply_tokens_est": {"avg": round(sum(reply_tokens) / len(reply_tokens), 1), "max": max(reply_tokens)},
        "prompt_tokens_est": {"avg": round(sum(prompt_chars) / len(prompt_chars) / 3), "max": max(prompt_chars) // 3},
        "dropped": dict(dropped),
        "system_prompt_english": prompt["english"]["system"],
    }
    with open(os.path.join(OUT, "stats.json"), "w", encoding="utf-8") as f:
        json.dump(stats, f, ensure_ascii=False, indent=2)

    print(f"✅ {len(train)} train · {len(evals)} eval · {stats['unique_replies']} iba-ibang sagot")
    print(f"   wika:  {stats['by_lang']['train']}")
    print(f"   uri:   {stats['by_kind']['train']}")
    print(f"   sagot ≈ {stats['reply_tokens_est']['avg']} tok (max {stats['reply_tokens_est']['max']}) · "
          f"prompt ≈ {stats['prompt_tokens_est']['avg']} tok")
    print(f"   tinanggal: {dict(dropped)}")
    print(f"   → {os.path.relpath(OUT, ROOT)}/train.jsonl, eval.jsonl, stats.json")
    for e in rng.sample(train, min(args.samples, len(train))):
        print("\n────", e["meta"])
        print(e["messages"][3]["content"])
        print("ZOE:", e["messages"][4]["content"])


if __name__ == "__main__":
    main()