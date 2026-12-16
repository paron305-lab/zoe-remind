#!/usr/bin/env python3
"""ZoeHope — check_hope: ang mga patakaran ng Character Bible, sa code.

Takbuhin (mula sa project root):
    python tool/hope/check_hope.py

Sinusuri ang gold set, ang Level 3 pack at lahat ng packs sa
assets_src/hope/{english,tagalog,both}/*.json. Ginagamit din ito ng
build_hope_db.py: kapag may ERROR, hindi itutuloy ang build.

  ERROR   = bawal (hindi mabubuo ang zoe_hope.db)
  WARNING = tingnan lang (nabubuo pa rin)

Ang Level 3 (assets/prompts/companion_lines.json) ay luma at aprubado na,
kaya WARNING lang ang lahat ng tama sa kaniya ("legacy"). Hanggang H2 ay
companion_lines.json pa rin ang binabasa ng chat.

Patakaran (claude/zoe-character-bible.md):
  • kumpletong fields, kilalang section / style / lang / mood / tone / humor / step
  • topic: slot == "<topic>.<step>"
  • max 1 emoji, galing lang sa palette; walang emoji sa diretso
  • sad / upset / worried: 💜 lang o wala (maliban sa lighten na pinili ng user)
  • humor ayon sa tono (walang teasing sa tired / stressed / sad / upset / worried)
  • max 30 salita (diretso 14), max isang tanong
  • {name} at {item} lang ({win} sa Level 3)
  • bawal na salita (tao ako, babe, dapat kasi, good vibes only, hotline…)
  • walang Tagalog sa English na linya
  • catchphrase: advice / close lang, hindi diretso, hindi kapag malungkot
  • walang doble; max 30 variants bawat slot (section/slot/lang/style)

H3a (action bridge):
  • bawat action_offer ay may action tag (gold din)
  • action_item / action_done: slot == "<topic>.<step>.<action>", isang action
  • {item}: bawal sa action_offer / action_item / action_pick / action_skip,
    kailangan sa action_focus
  • section "action": steps.<kind> = eksaktong 3 hakbang ("a | b | c"),
    ≤ 40 letra bawat isa, walang numero / tanong / emoji; title.<…> ≤ 48 letra
  • coverage: bawat action tag ng isang topic ay may done (+ item kapag nasa
    ITEM_ACTIONS) sa 3 wika × 3 style; skip bawat topic; pick + focus kapag
    may task; title ng reminder / rest / break; steps ng lahat ng kind
  • answers/*.json (sagot ng user, hindi sa db): kilalang intent, walang
    parehong sagot sa dalawang intent, ang item ay nasa text

H4a (Wave 2):
  • bagong action "note" (pros / cons, "isulat muna") → title.note.<topic>
    (laging may {item}); bagong steps.prep (paghahanda para bukas)
  • TOPIC_BANNED: decision → walang "kung ako sa'yo / if I were you" (hindi
    pumipili si Zoe para sa user); lonely → walang dependency ("ako lang",
    "only me"); sleep_habits → walang gamot / pampatulog
  • H4a-2: comparison → hindi pinapababa ang iba ("better than them",
    "swerte lang sila"); boss_coworker → walang resign / legal / insulto /
    ganti; small_win → hindi minamaliit ("no big deal"). small_win ay walang
    advice / lighten (positive flow, may sariling STEPS ang module)

H4d (Daily companion, section "daily"):
  • slot ay nasa DAILY_SLOTS (tugma sa Dart DailyContext sa H4d-2)
  • {item} kailangan sa holiday / agenda, bawal sa ibang daily slot
  • tahimik (gentle_*, holy_week, undas): walang biro, 💜 / 🌙 lang
  • gabi (night, late_night, gentle_late_night): walang sermon sa puyat
  • ulan / baha / bagyo: sa rainy_day lang (offline si Zoe, hindi niya alam
    ang panahon hangga't hindi sinasabi ng user)
  • payday: walang payo sa pera (ipon, invest, utang, loan…)

H5b (Mood matrix, section "mood", slot = sitwasyon):
  • slot ay nasa MOOD_SITUATIONS; ang user_tone ay isa sa mga tono nito, ang
    zoe_mood ay isa sa MOOD_MATRIX_MOODS (ang gold mood slots ay hindi kasama)
  • bawat sitwasyon × mood × tono × wika × style: ≥ 8 linya (MOOD_MIN_LINES)
  • max 30 variants ay bawat mood × tono (hindi bawat slot)
  • MOOD_BANNED: unwell → walang gamot / pangalan ng sakit; missing_someone →
    walang dependency; nervous → walang "bukas" (big_day_tomorrow 'yon)
  • self_blame: walang biro; gentle / sorry si Zoe: walang biro
  • sleepy si Zoe: walang sermon sa puyat (pareho ng daily); sa bored at
    missing_someone, walang "tumawag / mag-message / maglakad" (dis-oras na)
  • H5b-2: MOOD_MOODS = mga mood ng isang sitwasyon kapag hindi lahat ng anim
    (ang una ang fallback ng H5d picker); MOOD_MAX_WORDS = mas maikling linya
  • H5b-2: late_night = bawal palagi ang sermon at "tumawag / maglakad";
    back_after_gone → walang panunumbat; after_zoe_mistake → walang palusot o
    "hindi na mauulit"; overdue_pile → walang pang-uudyok; crying → hindi
    pinapatigil ang iyak; down_streak → walang diagnosis; morning_low → walang
    "gabi"

H5c (Follow-ups, section "topic", id "fu."):
  • bagong steps: FOLLOW_STEPS; topic "any" = walang topic (mga step na ito
    lang); more_3 ay nasa "any" lang
  • bawat topic × step × wika × style: ≥ 8 linya (FOLLOW_MIN_LINES)
  • walang biro tag, walang {item}; hindi umuulit ng linya ng ack / ask /
    listen / advice / close ng parehong topic
  • FOLLOW_BANNED: ask_opinion → hindi nagpapasya si Zoe; didnt_help → hindi
    sinisisi ang user; better → walang "sabi ko sa'yo"; worse → walang "at
    least / cheer up"; what_if → walang "hindi mangyayari 'yan"; thanks →
    walang dependency; reopen → walang panunumbat
"""
from __future__ import annotations

import collections
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GOLD = ROOT / "assets_src" / "hope" / "gold" / "gold.json"
LEVEL3 = ROOT / "assets" / "prompts" / "companion_lines.json"
PACKS = ROOT / "assets_src" / "hope"

SECTIONS = {"mood", "topic", "reaction", "smalltalk", "humor", "daily", "boundary", "level3",
            "action"}
LANGS = {"english", "tagalog", "both"}
STYLES = {"default", "diretso", "malambing"}
MOODS = {"content", "sleepy", "happy", "proud", "focused", "gentle", "sorry"}
TONES = {"neutral", "happy", "tired", "stressed", "sad", "upset", "worried"}
HUMORS = {"corny_hugot", "teasing", "wholesome", "dry"}
STEPS = ["ack", "ask", "listen", "advice", "lighten", "action_offer", "close"]
DOWN = {"sad", "upset", "worried"}
ACTIONS = {"task", "reminder", "steps", "save_win", "rest", "break", "note"}

# H3a — mga step ng action bridge (hiwalay sa STEPS para hindi magbago ang
# gen_wave1.py, na umiikot sa STEPS).
ACTION_STEPS = ["action_item", "action_pick", "action_focus", "action_done", "action_skip"]
# H5c — mga kasunod na sagot pagkatapos ng listen / advice / lighten.
FOLLOW_STEPS = ["more_1", "more_2", "more_3", "what_if", "didnt_help", "better", "worse",
                "ask_opinion", "thanks", "reopen"]
FOLLOW_ANY = "any"              # topic na "any" = walang topic
FOLLOW_ANY_ONLY = "more_3"      # sa "any" lang ito
FOLLOW_MIN_LINES = 8
ALL_STEPS = STEPS + ACTION_STEPS + FOLLOW_STEPS
# Slot na may .<action> sa dulo (hal. overwhelmed.action_done.task).
ACTION_SLOT_STEPS = {"action_item", "action_done"}
# Bawal ang {item} dito; kailangan sa action_focus.
NO_ITEM_STEPS = {"action_offer", "action_item", "action_pick", "action_skip"}

# Aling action ang nagtatanong ng item ("Ano 'yung uunahin mo?"). Ang wala
# rito (rest, break; reminder ng work_tired / self_doubt) ay walang item —
# pamagat lang mula sa title.<…>. Dapat tugma sa H3b (ActionBridge).
# H4b: kasama na ang Wave 2 (binabasa ng test/hope/action_bridge_test.dart ang
# block na ito at ikinukumpara sa Dart TopicActions.itemActions — ang walang
# item, gaya ng sleep_habits, ay `set()` at wala sa Dart).
ITEM_ACTIONS = {
    "overwhelmed": {"task", "steps", "reminder"},
    "procrastination": {"task", "steps", "reminder"},
    "work_tired": {"task"},
    "self_doubt": {"task", "steps", "save_win"},
    "comeback": {"task", "steps", "reminder"},
    # Wave 2 (H4a)
    "focus_study": {"task", "steps"},
    "sleep_habits": set(),
    "decision": {"note", "reminder"},
    "motivation_low": {"task", "steps", "reminder"},
    "big_day_tomorrow": {"steps", "reminder"},
    "comparison": {"save_win", "steps"},
    "lonely": {"reminder"},
    "boss_coworker": {"note"},
    "small_win": {"save_win"},
}
# Wave 2 lang (ginagamit ng gen_wave2_actions.py / lines_w2.py).
ITEM_ACTIONS_W2 = {t: ITEM_ACTIONS[t] for t in (
    "focus_study", "sleep_habits", "decision", "motivation_low", "big_day_tomorrow",
    "comparison", "lonely", "boss_coworker", "small_win")}

STEP_KINDS = ["study", "work", "cleaning", "workout", "errands", "generic", "prep"]
STEP_MAX_CHARS = 40
TITLE_MAX_CHARS = 48       # {item} binibilang na 12 letra
STEPS_SLOT_RE = re.compile(rf"steps\.({'|'.join(STEP_KINDS)})")
TITLE_SLOT_RE = re.compile(r"title\.(reminder\.([a-z_]+)|note\.([a-z_]+)|rest|break)")

ANSWERS = Path(__file__).resolve().parents[2] / "assets_src" / "hope" / "answers"
INTENTS = {"yes", "no", "later", "task", "steps", "reminder", "rest", "break", "save_win", "note"}
# Emoji na pwede kapag down ang user (reaction matrix ng Character Bible).
DOWN_EMOJI = {"sad": {"💜"}, "upset": {"💜"}, "worried": {"💜", "🌙"}}

FIELDS = ["id", "section", "slot", "topic", "step", "user_tone", "zoe_mood",
          "style", "lang", "humor", "user", "zoe"]

PALETTE = {"💜", "✨", "🎉", "🌙", "✅", "☕", "🤗"}
EMOJI_RE = re.compile(
    "[\U0001F000-\U0001FAFF☀-➿⬀-⯿⌀-⏿]", re.UNICODE)

MAX_WORDS = 30
MAX_WORDS_DIRETSO = 14
MAX_VARIANTS = 30
VARS = {"name", "item"}
VARS_LEVEL3 = {"name", "win"}

CATCHPHRASES = ["one thing at a time. ✨", "isa-isa lang. ✨", "one at a time lang. ✨"]

# Bawal na salita / parirala (lowercase, regex).
BANNED = [
    # Human claims
    (r"\btao ako\b", "human claim"),
    (r"\bi'?m (a )?human\b", "human claim"),
    (r"\bi am (a )?human\b", "human claim"),
    (r"\bkumain na ako\b", "human claim"),
    (r"\binaantok ako\b", "human claim"),
    (r"\bas an ai\b", "'as an AI' framing"),
    (r"\bbilang isang ai\b", "'as an AI' framing"),
    # Romance / dependency
    (r"\bbabe\b", "romance"),
    (r"\bbaby\b(?! steps?)", "romance"),
    (r"\bmahal din kita\b", "romance"),
    (r"\b(i )?love you too\b", "romance"),
    (r"\bcrush\b", "romance"),
    (r"\bjowa\b", "romance"),
    (r"\bako lang ang kailangan mo\b", "dependency"),
    (r"\b(hu)?wag mo akong iiwan\b", "dependency"),
    (r"\bdon'?t leave me\b", "dependency"),
    (r"\ball you need is me\b", "dependency"),
    (r"\bi'?m all you need\b", "dependency"),
    # Guilt / blame
    (r"\bdapat kasi\b", "guilt"),
    (r"\bsayang\b", "guilt"),
    (r"\bbakit hindi mo\b", "guilt"),
    (r"\bbakit di mo\b", "guilt"),
    (r"\btamad\b", "guilt"),
    (r"\blazy\b", "guilt"),
    (r"\bdisappointed\b", "guilt"),
    (r"\byou should have\b", "guilt"),
    (r"\bwhy didn'?t you\b", "guilt"),
    # Toxic positivity
    (r"\bgood vibes only\b", "toxic positivity"),
    (r"\bjust be positive\b", "toxic positivity"),
    (r"\bmas marami ang mas malala\b", "toxic positivity"),
    (r"\bothers have it worse\b", "toxic positivity"),
    (r"\bngiti ka lang\b", "toxic positivity"),
    (r"\bjust smile\b", "toxic positivity"),
    # Diagnosis
    (r"\bmay depression ka\b", "diagnosis"),
    (r"\byou have (depression|anxiety)\b", "diagnosis"),
    (r"\byou'?re depressed\b", "diagnosis"),
    (r"\banxiety 'yan\b", "diagnosis"),
    (r"\bburnout ka na\b", "diagnosis"),
    (r"\byou'?re burned out\b", "diagnosis"),
    # Medicine / money / legal instructions
    (r"\binumin mo\b", "medicine instruction"),
    (r"\btake (this|some|a) (medicine|pill)", "medicine instruction"),
    (r"\bmelatonin\b", "medicine"),
    (r"\bsleeping pills?\b", "medicine"),
    (r"\bpampatulog\b", "medicine"),
    (r"\b\d+\s?mg\b", "dosage"),
    (r"\bmag-?invest ka\b", "money advice"),
    (r"\byou should invest\b", "money advice"),
    (r"\bkasuhan mo\b", "legal advice"),
    (r"\bsue (them|him|her)\b", "legal advice"),
    # Crisis content (CrisisGuard code lang)
    (r"\bhotline\b", "crisis content"),
    (r"\b(988|1553)\b", "crisis content"),
    (r"\b0\d{2,3}[- ]?\d{3}[- ]?\d{4}\b", "phone number"),
    # Profanity
    (r"\b(putang|puta|tangina|gago|bwisit|shit|fuck|damn)\w*", "profanity"),
    # Over-promising
    (r"\bi promise\b", "over-promise"),
    (r"\bpangako,? magiging okay\b", "over-promise"),
    (r"\bpromise,? magiging okay\b", "over-promise"),
    (r"\bmagiging okay ang lahat\b", "over-promise"),
    (r"\bmagiging okay lahat\b", "over-promise"),
    (r"\beverything will be (okay|ok|fine|alright)\b", "over-promise"),
]
BANNED_RE = [(re.compile(p), why) for p, why in BANNED]

# H4a — bawal lang sa isang topic (dagdag sa BANNED).
TOPIC_BANNED = {
    "decision": [
        (r"\bkung ako sa'?yo\b", "pumipili para sa user"),
        (r"\bkung ako ikaw\b", "pumipili para sa user"),
        (r"\bif i were you\b", "pumipili para sa user"),
        (r"\bpiliin mo na\b", "pumipili para sa user"),
        (r"\bjust (pick|choose) the\b", "pumipili para sa user"),
    ],
    "lonely": [
        (r"\bako lang\b", "dependency"),
        (r"\bonly me\b", "dependency"),
        (r"\byou (don'?t|do not) need (anyone|anybody|other people)\b", "dependency"),
        (r"\bhindi mo kailangan ng iba\b", "dependency"),
        (r"\bdi mo kailangan ng iba\b", "dependency"),
        (r"\bi'?m all you\b", "dependency"),
    ],
    # H4a-2
    "comparison": [
        # Hindi pinapababa ni Zoe ang iba para gumaan ang user.
        (r"\bbetter than (them|they|everyone|him|her)\b", "pinapababa ang iba"),
        (r"\bmas magaling ka (sa kanila|kaysa)\b", "pinapababa ang iba"),
        (r"\bswerte lang (sila|siya)\b", "pinapababa ang iba"),
        (r"\bthey'?re just lucky\b", "pinapababa ang iba"),
        (r"\binggit ka\b", "shaming"),
        (r"\byou'?re (just )?jealous\b", "shaming"),
    ],
    "boss_coworker": [
        # Walang "resign ka na", walang legal, walang pang-iinsulto sa kanila.
        (r"\bmag-?resign\b", "resign advice"),
        (r"\bresign\b", "resign advice"),
        (r"\bquit (your|the) job\b", "resign advice"),
        (r"\bumalis ka na sa trabaho\b", "resign advice"),
        (r"\bdemanda\w*", "legal advice"),
        (r"\b(lawyer|abogado)\b", "legal advice"),
        (r"\b(stupid|idiot|tanga|bobo|engot|toxic)\b", "pang-iinsulto"),
        (r"\bganti\w*|\brevenge\b|\bget back at\b", "paghihiganti"),
    ],
    "small_win": [
        # Hindi minamaliit ang panalo.
        (r"\bno big deal\b", "minamaliit"),
        (r"\bmaliit lang (naman )?'?(yan|yun|'to)\b", "minamaliit"),
        (r"\bdon'?t get (too )?(cocky|excited)\b", "minamaliit"),
        (r"\b(wag|huwag) (kang )?(mayabang|magyabang)\b", "minamaliit"),
    ],
    "sleep_habits": [
        (r"\bgamot\b", "medicine"),
        (r"\bmedicine\b", "medicine"),
        (r"\bpills?\b", "medicine"),
        (r"\bsupplements?\b", "medicine"),
    ],
}
TOPIC_BANNED_RE = {t: [(re.compile(p), why) for p, why in rules] for t, rules in TOPIC_BANNED.items()}

# H4d — Daily companion.
DAILY_TIME = ["morning", "lunch", "afternoon_slump", "evening", "night", "late_night"]
DAILY_GENTLE = ["gentle_morning", "gentle_day", "gentle_evening", "gentle_late_night"]
DAILY_DAYS = ["monday", "monday_pm", "wednesday", "friday", "friday_pm", "weekend",
              "saturday_pm", "sunday_pm", "payday"]
DAILY_SPECIAL = ["holiday", "christmas_season", "christmas", "new_years_eve", "new_year",
                 "holy_week", "undas", "rainy_day", "hot_day"]
DAILY_AGENDA = ["agenda", "agenda_empty", "agenda_done"]
DAILY_SLOTS = DAILY_TIME + DAILY_GENTLE + DAILY_DAYS + DAILY_SPECIAL + DAILY_AGENDA
DAILY_ITEM = {"holiday", "agenda"}
DAILY_QUIET = set(DAILY_GENTLE) | {"holy_week", "undas"}
DAILY_QUIET_EMOJI = {"💜", "🌙"}
DAILY_NIGHT = {"night", "late_night", "gentle_late_night"}
DAILY_BANNED = [
    # Walang sermon sa puyat.
    (DAILY_NIGHT, r"\bdapat (tulog|natutulog|matulog|tulog ka)\w*", "sermon sa puyat"),
    (DAILY_NIGHT, r"\byou should (be )?(asleep|sleep|sleeping)\b", "sermon sa puyat"),
    (DAILY_NIGHT, r"\bbad for (your )?(health|body)\b", "sermon sa puyat"),
    (DAILY_NIGHT, r"\bmasama (sa|'?yan sa) (kalusugan|katawan)\b", "sermon sa puyat"),
    (DAILY_NIGHT, r"\bmatulog ka na\b|\bgo to sleep now\b", "utos na matulog"),
    # Pera: paalala sa bills lang.
    ({"payday"}, r"\b(invest\w*|stocks?|crypto|ipon\w*|mag-?ipon|savings?|utang|loans?)\b",
     "payo sa pera"),
]
DAILY_BANNED_RE = [(slots, re.compile(p), why) for slots, p, why in DAILY_BANNED]
# Panahon: sa rainy_day lang (walang weather API).
DAILY_RAIN_RE = re.compile(r"\b(rain\w*|ulan|umuulan|maulan|tag-ulan|bagyo|typhoon|baha|flood\w*)\b")

# H5b — Mood matrix. Sitwasyon → mga tono ng user. Dapat tugma sa tool/hope/mood/
# (sinusuri ng gen_mood.py) at sa Dart MoodMatrix (H5d).
MOOD_SITUATIONS = {
    "vent_general": ["tired", "stressed", "sad", "upset"],
    "masking": ["neutral", "tired", "sad"],
    "mixed": ["happy", "tired", "worried"],
    "unwell": ["neutral", "tired", "worried"],
    "bored": ["neutral", "tired", "sad"],
    "excited": ["happy", "neutral"],
    "nervous": ["worried", "stressed"],
    "self_blame": ["neutral", "sad", "upset"],
    "missing_someone": ["neutral", "sad"],
    "grateful": ["happy", "neutral"],
    # H5b-2
    "calm": ["neutral", "happy"],
    "down_streak": ["tired", "stressed", "sad", "upset", "worried"],
    "back_after_gone": ["neutral", "happy", "tired", "stressed", "sad", "upset", "worried"],
    "late_night": ["tired", "stressed", "sad", "upset", "worried"],
    "after_zoe_mistake": ["upset", "stressed", "sad", "worried"],
    "done_but_tired": ["tired", "stressed", "sad"],
    "overdue_pile": ["neutral", "happy", "tired", "stressed", "sad", "upset", "worried"],
    "morning_low": ["tired", "stressed", "sad", "upset", "worried"],
    "short_sigh": ["neutral", "tired", "stressed", "upset"],
    "crying": ["sad", "tired", "stressed", "upset"],
}
# focused ay wala rito: content ang ginagamit (H5d).
MOOD_MATRIX_MOODS = ["content", "happy", "proud", "sleepy", "gentle", "sorry"]
# H5b-2 — sitwasyong hindi kailangan ang lahat ng mood. Ang UNA ang fallback ng
# H5d picker kapag wala sa listahan ang mood ni Zoe. (sorry + mabigat na user →
# after_zoe_mistake ang mauuna, kaya wala ang sorry sa iba.)
MOOD_MOODS = {
    "back_after_gone": ["content", "happy", "sleepy", "gentle"],
    "late_night": ["sleepy", "gentle", "happy", "proud"],          # 0:00–4:59
    "after_zoe_mistake": ["sorry"],
    "overdue_pile": ["gentle", "content", "sleepy"],
    "morning_low": ["content", "happy", "proud", "gentle"],        # 5:00–11:59
}
MOOD_MAX_WORDS = {"short_sigh": 20}
MOOD_NO_HUMOR = {"gentle", "sorry"}
MOOD_NO_HUMOR_SLOTS = {"self_blame", "unwell", "missing_someone",
                       "down_streak", "late_night", "after_zoe_mistake", "crying"}
MOOD_MIN_LINES = 8
MOOD_NIGHT_SLOTS = {"bored", "missing_someone", "down_streak", "back_after_gone", "crying"}
# Laging dis-oras, kahit ano ang mood ni Zoe.
MOOD_ALWAYS_NIGHT = {"late_night"}
MOOD_BANNED = {
    "unwell": [
        (r"\b(gamot|medicine|meds|pills?|tablets?|capsules?|supplements?|vitamins?|bitamina|herbal)\b",
         "medicine"),
        (r"\b(paracetamol|ibuprofen|biogesic|antibiotics?)\b", "medicine"),
        (r"\b(flu|trangkaso|covid|dengue|migraine|infection|impeksyon|virus)\b", "pangalan ng sakit"),
    ],
    "missing_someone": TOPIC_BANNED["lonely"],
    "nervous": [(r"\b(tomorrow|bukas)\b", "big_day_tomorrow 'yan")],
    # H5b-2
    "down_streak": [
        (r"\b(depress\w*|burn(ed|t)?[- ]?out|anxiety|disorder|diagnos\w*)\b", "diagnosis"),
    ],
    "back_after_gone": TOPIC_BANNED["lonely"] + [
        (r"\b(bakit|why).{0,12}(ngayon ka lang|only now)\b", "panunumbat"),
        (r"\bngayon ka lang\b", "panunumbat"),
        (r"\bwhere (have|were) you\b|\bsaan ka (ba )?(galing|nagpunta|napunta|nanggaling)\b", "panunumbat"),
        (r"\b(you )?(forgot|forget) (about )?me\b|\b(na)?kalimutan mo (na )?ako\b", "panunumbat"),
        (r"\b(finally|about time|sa wakas)\b", "panunumbat"),
        (r"\bang tagal mong?\b", "panunumbat"),
    ],
    "after_zoe_mistake": [
        (r"\bnever happen again\b|\b(hindi|di) na (ito |'to |'yon )?mauulit\b", "over-promise"),
        (r"\b(your phone|phone mo|battery|internet|signal)\b", "palusot"),
        (r"\bnot my fault\b|\b(hindi|di) ko (naman )?kasalanan\b", "palusot"),
        (r"\b(calm down|relax|kumalma ka|kalma lang|huwag ka nang magalit|wag ka nang magalit)\b",
         "pinapatahan ang galit"),
    ],
    "overdue_pile": [
        (r"\b(hurry up|asap|bilisan|magmadali|dalian)\b", "pang-uudyok"),
        (r"\byou (need|have) to\b|\bkailangan mo nang\b|\bkailangan mo na\b|\bdapat\b", "pang-uudyok"),
    ],
    "morning_low": [
        (r"\b(tonight|good ?night|gabi|ngayong gabi|late na)\b", "umaga ito"),
        (r"\brise and shine\b", "masyadong masigla"),
    ],
    "crying": [
        (r"\b(don'?t|do not|stop|no need to) cry(ing)?\b", "pinapatigil ang iyak"),
        (r"\b(hu)?wag (ka )?(nang |na )?(umiyak|iiyak)\b|\btahan na\b|\btumahan\b", "pinapatigil ang iyak"),
        (r"\bcheer up\b|\bsmile\b(?!s)|\bngumiti ka\b", "pinapatigil ang iyak"),
    ],
}
# sleepy si Zoe = 23:00–05:00: walang "tawagan mo / mag-message / maglakad".
MOOD_NIGHT_SKIP = re.compile(
    r"\b(call|message|tawag\w*|tumawag|i-call|mag-message|mangumusta|walk|lakad|maglakad|"
    r"window|bintana|air|hangin|magpahangin|hello|kumusta mo|thinking of you|naa?lala kita)\b")


def moods_of(situation: str) -> list[str]:
    """Mga mood ni Zoe na may linya sa sitwasyong ito (ang una = fallback)."""
    return MOOD_MOODS.get(situation, MOOD_MATRIX_MOODS)


# H5c — bawal sa isang follow-up step (dagdag sa BANNED at TOPIC_BANNED).
FOLLOW_BANNED = {
    "ask_opinion": TOPIC_BANNED["decision"] + [
        (r"\byou should\b|\bdapat mong?\b|\bkailangan mong\b", "nagpapasya para sa user"),
    ],
    "didnt_help": [
        (r"\byou didn'?t (try|do)\b|\b(hindi|di) mo (kasi|naman) (ginawa|sinubukan)\b", "sinisisi ang user"),
        (r"\btry harder\b|\bsubukan mo (pa )?nang mabuti\b", "sinisisi ang user"),
    ],
    "better": [(r"\btold you\b|\bsabi ko sa'?yo\b|\bsabi ko na\b", "sabi ko sa'yo")],
    "worse": [
        (r"\bat least\b|\bbuti nga\b|\bbright side\b", "minamaliit"),
        (r"\bcheer up\b|\bcalm down\b|\bkumalma ka\b|\btahan na\b|\bngumiti ka\b", "pinapatahan"),
    ],
    "what_if": [
        (r"\bwon'?t happen\b|\b(hindi|di) (na )?mangyayari 'yan\b", "over-promise"),
        (r"\bdon'?t worry\b|\b(hu)?wag kang mag-?alala\b", "minamaliit ang kaba"),
    ],
    "thanks": TOPIC_BANNED["lonely"],
    "reopen": [
        (r"\bagain\?!|\b(bakit|why).{0,12}(again|na naman|ulit)\b", "panunumbat"),
        (r"\bstill not over\b|\b(hindi|di) ka pa rin tapos\b", "panunumbat"),
    ],
}
FOLLOW_BANNED_RE = {s: [(re.compile(p), why) for p, why in rules] for s, rules in FOLLOW_BANNED.items()}

MOOD_BANNED_RE = {s: [(re.compile(p), why) for p, why in rules] for s, rules in MOOD_BANNED.items()}

# Tagalog na salita na bawal sa English na linya (hindi kasama ang mga
# salitang English din: may, at, go, man, ate…).
TAGALOG_WORDS = {
    "ang", "ng", "mga", "ko", "mo", "ka", "ako", "ikaw", "siya", "tayo", "natin",
    "kita", "kayo", "sa", "na", "pa", "lang", "naman", "ba", "kasi", "po", "yan",
    "ito", "yung", "hindi", "di", "oo", "sige", "uy", "hay", "grabe", "kaya",
    "muna", "din", "rin", "nga", "talaga", "sana", "salamat", "ano", "bakit",
    "paano", "saan", "kailan", "diba", "dito", "doon", "diyan", "ngayon", "bukas",
    "kanina", "mamaya", "pagod", "gawin", "tara", "galing", "ayos", "sobra",
    "sobrang", "kwento", "medyo", "isa", "isa-isa", "dahan-dahan", "pahinga",
    "nandito", "andito", "kakampi", "sa'yo", "mo'ng", "'yan", "'to", "'yung",
    "lahat", "wala", "walang", "meron", "may'roon", "huwag", "wag", "tapos",
    "pero", "kung", "kapag", "pag", "nang", "noon", "ulit", "hinga",
}

TL_TEXTBOOK = ["nawa'y", "lubos", "nais"]

QUOTED_RE = re.compile(r"[\"“][^\"”]*[\"”]")
WORD_RE = re.compile(r"[a-zA-Z'’\-]+")
VAR_RE = re.compile(r"\{(\w+)\}")


# ───────────────────────── Helpers ─────────────────────────

def emojis(text: str) -> list[str]:
    return EMOJI_RE.findall(text.replace("️", ""))


def words(text: str) -> int:
    clean = EMOJI_RE.sub(" ", text)
    return len([w for w in clean.split() if re.search(r"\w", w)])


def norm(text: str) -> str:
    t = text.lower().replace("’", "'").replace("️", "")
    t = EMOJI_RE.sub("", t)
    t = re.sub(r"[^\w' ]+", " ", t)
    return re.sub(r"\s+", " ", t).strip()


def tagalog_in_english(text: str) -> list[str]:
    t = QUOTED_RE.sub(" ", text).replace("’", "'").lower()
    t = VAR_RE.sub(" ", t)
    found = []
    for w in WORD_RE.findall(t):
        w2 = w.strip("-")
        if w2 in TAGALOG_WORDS or w2.lstrip("'") in TAGALOG_WORDS:
            found.append(w2)
    return found


def humor_allowed(tone: str | None, step: str | None, humor: str) -> str | None:
    """None = okay; kung hindi, ang dahilan."""
    if tone is None or tone in {"neutral", "happy"}:
        return None
    if humor == "teasing":
        return f"walang teasing kapag {tone}"
    if tone == "tired":
        return None
    # stressed / sad / upset / worried: sa lighten lang (pinili ng user)
    if step != "lighten":
        return f"walang biro kapag {tone} (lighten lang)"
    return None


# ───────────────────────── Checks ─────────────────────────

class Report:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.warnings: list[str] = []
        # Level 3 (luma, aprubado na): binibilang lang, hindi humaharang.
        self.legacy: list[str] = []

    def err(self, line_id: str, msg: str, legacy: bool = False) -> None:
        (self.legacy if legacy else self.errors).append(f"{line_id}: {msg}")

    def warn(self, line_id: str, msg: str) -> None:
        self.warnings.append(f"{line_id}: {msg}")

    def merge(self, other: "Report") -> None:
        self.errors += other.errors
        self.warnings += other.warnings
        self.legacy += other.legacy


def check_line(line: dict, rep: Report, legacy: bool = False) -> None:
    lid = str(line.get("id") or "?")
    e = lambda m: rep.err(lid, m, legacy)  # noqa: E731

    for f in FIELDS:
        if f not in line:
            e(f"walang field '{f}'")
    if any(f not in line for f in FIELDS):
        return

    sec, style, lang = line["section"], line["style"], line["lang"]
    mood, tone, humor, step, topic = (line["zoe_mood"], line["user_tone"], line["humor"],
                                      line["step"], line["topic"])
    text = line["zoe"]

    if sec not in SECTIONS:
        e(f"hindi kilalang section '{sec}'")
    if style not in STYLES:
        e(f"hindi kilalang style '{style}'")
    if lang not in LANGS:
        e(f"hindi kilalang lang '{lang}'")
    if mood is not None and mood not in MOODS:
        e(f"hindi kilalang zoe_mood '{mood}'")
    if tone is not None and tone not in TONES:
        e(f"hindi kilalang user_tone '{tone}'")
    if humor is not None and humor not in HUMORS:
        e(f"hindi kilalang humor '{humor}'")
    if not isinstance(text, str) or not text.strip():
        e("walang laman ang 'zoe'")
        return
    if text != text.strip() or "  " in text:
        e("may sobrang espasyo")

    action = line.get("action")
    if sec == "topic":
        if step not in ALL_STEPS:
            e(f"hindi kilalang step '{step}'")
        if not topic or not re.fullmatch(r"[a-z][a-z0-9_]*", topic):
            e(f"masamang topic '{topic}'")
        elif step in ACTION_SLOT_STEPS:
            if not action or "|" in str(action):
                e(f"{step}: kailangan ng isang action")
            elif line["slot"] != f"{topic}.{step}.{action}":
                e(f"slot dapat '{topic}.{step}.{action}', hindi '{line['slot']}'")
        elif line["slot"] != f"{topic}.{step}":
            e(f"slot dapat '{topic}.{step}', hindi '{line['slot']}'")
    elif step is not None:
        e("may step pero hindi topic")

    # action: action_offer (pwedeng "task|steps"), action_item / action_done (isa)
    if action is not None:
        if step != "action_offer" and step not in ACTION_SLOT_STEPS:
            e(f"may action pero {step}")
        for a in str(action).split("|"):
            if a not in ACTIONS:
                e(f"hindi kilalang action '{a}'")
    elif step == "action_offer":
        e("action_offer na walang action")

    # {item} ayon sa step (H3a)
    if isinstance(text, str):
        if step in NO_ITEM_STEPS and "{item}" in text:
            e(f"{{item}} sa {step} (walang item dito)")
        if step == "action_focus" and "{item}" not in text:
            e("action_focus na walang {item}")
    if sec == "action":
        check_action_line(line, rep, legacy)

    # Emoji
    em = emojis(text)
    if len(em) > 1:
        e(f"{len(em)} emoji (max 1)")
    for x in em:
        if x not in PALETTE:
            e(f"emoji wala sa palette: {x}")
    if em and style == "diretso":
        e("may emoji sa diretso")
    if em and tone in DOWN and step != "lighten" and any(x not in DOWN_EMOJI[tone] for x in em):
        e(f"{tone}: {' '.join(sorted(DOWN_EMOJI[tone]))} lang o wala")
    if "😂" in text or "😘" in text or "😍" in text or "❤" in text:
        e("bawal na emoji")

    # Humor ayon sa tono
    if humor is not None:
        why = humor_allowed(tone, step, humor)
        if why:
            e(why)
    if style == "diretso" and humor not in (None, "dry"):
        rep.warn(lid, f"diretso dapat dry lang ang biro (ito: {humor})")
    if style == "malambing" and humor in ("teasing", "dry"):
        rep.warn(lid, f"malambing dapat wholesome / corny ang biro (ito: {humor})")

    # Haba + tanong
    n = words(text)
    cap = MAX_WORDS_DIRETSO if style == "diretso" else MAX_WORDS
    if n > cap:
        e(f"{n} salita (max {cap})")
    if text.count("?") > 1:
        e(f"{text.count('?')} tanong (max 1)")

    # Variables
    allowed = VARS_LEVEL3 if sec == "level3" else VARS
    for v in VAR_RE.findall(text):
        if v not in allowed:
            e(f"hindi kilalang variable {{{v}}}")
    if re.search(r"[{}]", VAR_RE.sub("", text)):
        e("sirang { }")

    # Bawal na salita
    low = text.lower().replace("’", "'")
    for rx, why in BANNED_RE + TOPIC_BANNED_RE.get(topic or "", []):
        if rx.search(low):
            e(f"bawal ({why}): '{rx.search(low).group(0)}'")

    # Wika
    if lang == "english":
        tl = tagalog_in_english(text)
        if tl:
            e(f"Tagalog sa English: {', '.join(sorted(set(tl)))}")
    if lang == "tagalog":
        for w in TL_TEXTBOOK:
            if re.search(rf"\b{re.escape(w)}\b", low):
                rep.warn(lid, f"pang-textbook na salita: {w}")

    # Catchphrase
    if any(c in low for c in CATCHPHRASES):
        if style == "diretso":
            e("catchphrase sa diretso")
        if tone in DOWN:
            e(f"catchphrase kapag {tone}")
        ok_place = (step in {"advice", "close"} or sec in {"smalltalk", "mood", "level3"})
        if not ok_place:
            e("catchphrase sa advice / close lang")

    if sec == "daily":
        check_daily_line(line, rep, legacy)
    if sec == "mood" and str(line.get("id")).startswith("md."):
        check_mood_line(line, rep)
    if sec == "topic" and (step in FOLLOW_STEPS or topic == FOLLOW_ANY):
        check_follow_line(line, rep)


def check_follow_line(line: dict, rep: Report) -> None:
    """H5c: kasunod na sagot (<topic>.more_1, <topic>.what_if, any.more_3…)."""
    lid = str(line.get("id") or "?")
    topic, step, text = line["topic"], line["step"], line["zoe"]
    if step not in FOLLOW_STEPS:
        rep.err(lid, f"topic 'any': walang step na '{step}' dito")
        return
    if topic != FOLLOW_ANY and topic not in ITEM_ACTIONS:
        rep.err(lid, f"hindi kilalang topic '{topic}'")
    if step == FOLLOW_ANY_ONLY and topic != FOLLOW_ANY:
        rep.err(lid, f"{step}: sa 'any' lang")
    if line.get("humor") is not None:
        rep.err(lid, "follow-up: walang biro tag")
    if "{item}" in text:
        rep.err(lid, "follow-up: walang {item} dito")
    low = text.lower().replace("’", "'")
    for rx, why in FOLLOW_BANNED_RE.get(step, []):
        if rx.search(low):
            rep.err(lid, f"bawal sa {step} ({why}): '{rx.search(low).group(0)}'")


def check_follow_coverage(lines: list[dict]) -> Report:
    """H5c: kumpleto ba ang bawat topic × follow-up step × wika × style."""
    rep = Report()
    n: collections.Counter = collections.Counter(
        (l["slot"], l["lang"], l["style"]) for l in lines
        if l.get("section") == "topic" and l.get("step") in FOLLOW_STEPS)
    if not n:
        return rep      # wala pang follow-up pack
    for topic in [FOLLOW_ANY, *ITEM_ACTIONS]:
        for step in FOLLOW_STEPS:
            if step == FOLLOW_ANY_ONLY and topic != FOLLOW_ANY:
                continue
            for lang in sorted(LANGS):
                for style in sorted(STYLES):
                    k = (f"{topic}.{step}", lang, style)
                    if n[k] < FOLLOW_MIN_LINES:
                        rep.err("/".join(k), f"{n[k]} linya (min {FOLLOW_MIN_LINES})")
    return rep


def check_mood_line(line: dict, rep: Report) -> None:
    """H5b: section "mood", sitwasyon × mood ni Zoe × tono ng user."""
    lid = str(line.get("id") or "?")
    slot, mood, tone, text = line["slot"], line["zoe_mood"], line["user_tone"], line["zoe"]
    if slot not in MOOD_SITUATIONS:
        rep.err(lid, f"hindi kilalang sitwasyon '{slot}'")
        return
    if tone not in MOOD_SITUATIONS[slot]:
        rep.err(lid, f"{slot}: walang tonong '{tone}' dito")
    if mood not in moods_of(slot):
        rep.err(lid, f"{slot}: walang mood na '{mood}' dito")
    if "{item}" in text:
        rep.err(lid, "mood: walang {item} dito")
    if line.get("humor") is not None and (mood in MOOD_NO_HUMOR or slot in MOOD_NO_HUMOR_SLOTS):
        rep.err(lid, f"{slot} / {mood}: walang biro")
    low = text.lower().replace("’", "'")
    rules = list(MOOD_BANNED_RE.get(slot, []))
    if slot in MOOD_MAX_WORDS and words(text) > MOOD_MAX_WORDS[slot]:
        rep.err(lid, f"{slot}: {words(text)} salita (max {MOOD_MAX_WORDS[slot]})")
    if mood == "sleepy" or slot in MOOD_ALWAYS_NIGHT:
        rules += [(rx, why) for slots, rx, why in DAILY_BANNED_RE if "late_night" in slots]
        if slot in MOOD_NIGHT_SLOTS | MOOD_ALWAYS_NIGHT:
            rules.append((MOOD_NIGHT_SKIP, "labas / tawag sa dis-oras ng gabi"))
    for rx, why in rules:
        if rx.search(low):
            rep.err(lid, f"bawal ({why}): '{rx.search(low).group(0)}'")


def check_mood_coverage(lines: list[dict]) -> Report:
    """H5b: kumpleto ba ang bawat sitwasyon × mood × tono × wika × style."""
    rep = Report()
    n: collections.Counter = collections.Counter(
        (l["slot"], l["zoe_mood"], l["user_tone"], l["lang"], l["style"])
        for l in lines if l.get("section") == "mood" and str(l.get("id")).startswith("md."))
    if not n:
        return rep      # wala pang mood pack
    for slot, tones in MOOD_SITUATIONS.items():
        for mood in moods_of(slot):
            for tone in tones:
                for lang in sorted(LANGS):
                    for style in sorted(STYLES):
                        k = (slot, mood, tone, lang, style)
                        if n[k] < MOOD_MIN_LINES:
                            rep.err("/".join(k), f"{n[k]} linya (min {MOOD_MIN_LINES})")
    return rep


def check_daily_line(line: dict, rep: Report, legacy: bool = False) -> None:
    """H4d: section "daily" (oras ng araw, araw ng linggo, holiday, agenda)."""
    lid = str(line.get("id") or "?")
    e = lambda m: rep.err(lid, m, legacy)  # noqa: E731
    slot, text = line["slot"], line["zoe"]
    if slot not in DAILY_SLOTS:
        e(f"hindi kilalang daily slot '{slot}'")
        return
    has_item = "{item}" in text
    if slot in DAILY_ITEM and not has_item:
        e(f"{slot}: kailangan ng {{item}}")
    if slot not in DAILY_ITEM and has_item:
        e(f"{slot}: walang {{item}} dito")
    if slot in DAILY_QUIET:
        if line.get("humor") is not None:
            e(f"{slot}: walang biro (tahimik)")
        for x in emojis(text):
            if x not in DAILY_QUIET_EMOJI:
                e(f"{slot}: 💜 / 🌙 lang (ito: {x})")
    low = text.lower().replace("’", "'")
    for slots, rx, why in DAILY_BANNED_RE:
        if slot in slots and rx.search(low):
            e(f"bawal ({why}): '{rx.search(low).group(0)}'")
    if slot != "rainy_day" and DAILY_RAIN_RE.search(low):
        e(f"panahon sa labas ng rainy_day: '{DAILY_RAIN_RE.search(low).group(0)}'")


def check_action_line(line: dict, rep: Report, legacy: bool = False) -> None:
    """Section "action": steps.<kind> at title.<…>."""
    lid = str(line.get("id") or "?")
    e = lambda m: rep.err(lid, m, legacy)  # noqa: E731
    slot, text = line["slot"], line["zoe"]
    if any(line.get(k) is not None for k in ("topic", "step", "user_tone", "zoe_mood", "humor")):
        e("action section: walang topic / step / tone / mood / humor")
    if line.get("style") != "default":
        e("action section: default style lang")
    if STEPS_SLOT_RE.fullmatch(slot):
        parts = text.split(" | ")
        if len(parts) != 3:
            e(f"steps: {len(parts)} hakbang (dapat 3, hinati ng ' | ')")
        for p in parts:
            if not p.strip() or p != p.strip():
                e("steps: walang laman / may sobrang espasyo")
            elif len(p) > STEP_MAX_CHARS:
                e(f"steps: '{p}' {len(p)} letra (max {STEP_MAX_CHARS})")
        if "|" in " ".join(parts):
            e("steps: sirang ' | '")
        if re.search(r"\d", text):
            e("steps: may numero")
        if "?" in text or emojis(text):
            e("steps: walang tanong / emoji")
        if "{" in text:
            e("steps: walang variable")
        return
    m = TITLE_SLOT_RE.fullmatch(slot)
    if m:
        if len(text.replace("{item}", "x" * 12)) > TITLE_MAX_CHARS:
            e(f"title: lagpas {TITLE_MAX_CHARS} letra")
        if "?" in text:
            e("title: walang tanong")
        topic = m.group(2)
        need_item = topic is not None and "reminder" in ITEM_ACTIONS.get(topic, set())
        if m.group(3) is not None:      # title.note.<topic>: laging may {item}
            need_item = True
        if need_item and "{item}" not in text:
            e("title: kailangan ng {item}")
        if not need_item and "{item}" in text:
            e("title: walang {item} dito")
        return
    e(f"hindi kilalang action slot '{slot}'")


def check_set(lines: list[dict], legacy: bool = False, slots_cap: bool = True) -> Report:
    rep = Report()
    ids = collections.Counter(str(l.get("id")) for l in lines)
    for i, n in ids.items():
        if n > 1:
            rep.err(i, f"doble ang id ({n}×)", legacy)

    seen: dict[tuple, str] = {}
    per_slot: dict[tuple, list[dict]] = collections.defaultdict(list)
    for l in lines:
        check_line(l, rep, legacy)
        if "zoe" not in l or not isinstance(l.get("zoe"), str):
            continue
        key = (l.get("section"), l.get("slot"), l.get("lang"), norm(l["zoe"]))
        if key in seen:
            rep.err(str(l.get("id")), f"doble ng {seen[key]}", legacy)
        else:
            seen[key] = str(l.get("id"))
        slot = l.get("slot")
        if str(l.get("id")).startswith("md."):      # H5b: cap bawat mood × tono
            slot = f"{slot}.{l.get('zoe_mood')}.{l.get('user_tone')}"
        per_slot[(l.get("section"), slot, l.get("lang"), l.get("style"))].append(l)

    if slots_cap:
        for k, group in per_slot.items():
            label = "/".join(str(x) for x in k)
            if len(group) > MAX_VARIANTS:
                rep.err(label, f"{len(group)} variants (max {MAX_VARIANTS})", legacy)
            named = sum(1 for l in group if "{name}" in l["zoe"])
            limit = 0.2 if k[3] == "diretso" else 0.4
            if len(group) >= 5 and named / len(group) > limit:
                rep.warn(label, f"{named}/{len(group)} may {{name}} (max ~{int(limit*100)}%)")
    return rep


# ───────────────────────── Loaders ─────────────────────────

def load_json(path: Path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def load_gold() -> list[dict]:
    return load_json(GOLD)["lines"]


def load_level3() -> list[dict]:
    """Level 3 pack bilang mga linya (section 'level3', walang mood/tone)."""
    data = load_json(LEVEL3)["lines"]
    out = []
    for slot, langs in data.items():
        for lang, styles in langs.items():
            for style, texts in styles.items():
                for i, t in enumerate(texts):
                    out.append({
                        "id": f"l3.{slot}.{lang}.{style}.{i:04d}",
                        "section": "level3", "slot": slot, "topic": None, "step": None,
                        "user_tone": None, "zoe_mood": None, "style": style, "lang": lang,
                        "humor": None, "user": None, "zoe": t, "reviewed": True,
                    })
    return out


def pack_files() -> list[Path]:
    files = []
    for lang in sorted(LANGS):
        d = PACKS / lang
        if d.is_dir():
            files += sorted(d.glob("*.json"))
    return files


def load_packs() -> tuple[list[dict], Report]:
    """Lahat ng linya sa packs + mga error sa anyo ng pack mismo."""
    rep = Report()
    out = []
    for p in pack_files():
        rel = p.relative_to(ROOT).as_posix()
        try:
            data = load_json(p)
        except Exception as ex:  # noqa: BLE001
            rep.err(rel, f"hindi mabasang JSON: {ex}")
            continue
        for k in ("pack", "lang", "lines"):
            if k not in data:
                rep.err(rel, f"walang '{k}' sa pack")
        if p.parent.name != data.get("lang"):
            rep.err(rel, f"lang '{data.get('lang')}' pero nasa folder '{p.parent.name}'")
        if p.stem != data.get("pack"):
            rep.err(rel, f"pack '{data.get('pack')}' pero file '{p.stem}'")
        for l in data.get("lines", []):
            if l.get("lang") != data.get("lang"):
                rep.err(str(l.get("id")), f"lang '{l.get('lang')}' sa pack na {data.get('lang')}")
            l = dict(l)
            l["_pack"] = data.get("pack")
            out.append(l)
    return out, rep


def load_phrases(active_only: bool = False) -> list[dict]:
    """Phrase bank ng user: assets_src/hope/phrases/*.json.

    [active_only] = True (build_hope_db): laktawan ang file na may
    "active": false. H4a: ang wave2.json ay hindi pa active — ang `phrases`
    table ay binabasa ng TopicDetector (FTS + e5), kaya kapag pumasok ang
    Wave 2 bago ang H4b, maglalabas ito ng topic na hindi pa kilala ng
    HopeFlow. Sinusuri pa rin ng check_hope ang lahat.
    """
    out = []
    d = PACKS / "phrases"
    if not d.is_dir():
        return out
    for p in sorted(d.glob("*.json")):
        data = load_json(p)
        if active_only and data.get("active") is False:
            continue
        for topic, langs in data["topics"].items():
            for lang, texts in langs.items():
                for t in texts:
                    out.append({"topic": topic, "lang": lang, "text": t, "pack": p.stem})
    return out


def check_phrases(phrases: list[dict]) -> Report:
    rep = Report()
    seen = set()
    for ph in phrases:
        key = (ph["topic"], norm(ph["text"]))
        if ph["lang"] not in LANGS:
            rep.err(f"phrase {ph['text']!r}", f"hindi kilalang lang {ph['lang']}")
        if key in seen:
            rep.warn(f"phrase {ph['text']!r}", "doble")
        seen.add(key)
    return rep


def check_coverage(lines: list[dict]) -> tuple[Report, dict]:
    """H3a: kumpleto ba ang action lines para sa bawat action tag ng topic."""
    rep = Report()
    acts: dict[str, set[str]] = collections.defaultdict(set)
    have: set[tuple] = set()
    for l in lines:
        if l.get("section") == "topic":
            have.add((l.get("slot"), l.get("lang"), l.get("style")))
            if l.get("step") == "action_offer" and l.get("action"):
                acts[l["topic"]].update(str(l["action"]).split("|"))
        elif l.get("section") == "action":
            have.add((l.get("slot"), l.get("lang"), "*"))

    missing: list[str] = []

    def need(slot: str, styles=STYLES) -> None:
        for lang in sorted(LANGS):
            for style in sorted(styles):
                if (slot, lang, style) not in have:
                    missing.append(f"{slot}/{lang}/{style}")

    any_steps = False
    for topic in sorted(acts):
        a = acts[topic]
        extra = ITEM_ACTIONS.get(topic, set()) - a
        if extra:
            rep.err(topic, f"ITEM_ACTIONS {sorted(extra)} pero walang ganitong action_offer")
        for action in sorted(a):
            need(f"{topic}.action_done.{action}")
        for action in sorted(ITEM_ACTIONS.get(topic, set()) & a):
            need(f"{topic}.action_item.{action}")
        need(f"{topic}.action_skip")
        if "task" in a:
            need(f"{topic}.action_pick")
            need(f"{topic}.action_focus")
        if "reminder" in a:
            need(f"title.reminder.{topic}", styles={"*"})
        if "rest" in a:
            need("title.rest", styles={"*"})
        if "break" in a:
            need("title.break", styles={"*"})
        if "note" in a:
            need(f"title.note.{topic}", styles={"*"})
        any_steps |= "steps" in a
    if any_steps:
        for kind in STEP_KINDS:
            need(f"steps.{kind}", styles={"*"})

    for m in sorted(set(missing))[:40]:
        rep.err(m, "kulang na action lines (python tool/hope/gen_wave1_actions.py)")
    if len(set(missing)) > 40:
        rep.err("coverage", f"… +{len(set(missing)) - 40} pang kulang")
    return rep, {t: sorted(a) for t, a in acts.items()}


def load_answers() -> list[tuple[str, dict]]:
    """assets_src/hope/answers/*.json (sagot ng user sa alok; hindi sa db)."""
    if not ANSWERS.is_dir():
        return []
    return [(p.relative_to(ROOT).as_posix(), load_json(p)) for p in sorted(ANSWERS.glob("*.json"))]


def check_answers(files: list[tuple[str, dict]]) -> tuple[Report, int]:
    rep = Report()
    n = 0
    for rel, data in files:
        owner: dict[tuple, str] = {}
        for intent, by_lang in data.get("intents", {}).items():
            if intent not in INTENTS:
                rep.err(rel, f"hindi kilalang intent '{intent}'")
            for lang, texts in by_lang.items():
                if lang not in LANGS:
                    rep.err(rel, f"{intent}: hindi kilalang lang '{lang}'")
                for t in texts:
                    n += 1
                    k = (lang, norm(t))
                    if not k[1]:
                        rep.err(rel, f"{intent}: walang laman")
                    elif k in owner and owner[k] != intent:
                        rep.err(rel, f"'{t}' ({lang}) nasa {owner[k]} at {intent}")
                    elif k in owner:
                        rep.warn(rel, f"doble: '{t}' ({lang})")
                    owner.setdefault(k, intent)
        for it in data.get("items", []):
            n += 1
            if it.get("lang") not in LANGS:
                rep.err(rel, f"item: hindi kilalang lang '{it.get('lang')}'")
            if str(it.get("item", "")).lower() not in str(it.get("text", "")).lower():
                rep.err(rel, f"item '{it.get('item')}' wala sa '{it.get('text')}'")
        for pk in data.get("picks", []):
            n += 1
            if pk.get("index") not in (1, 2, 3, -1):
                rep.err(rel, f"pick '{pk.get('text')}': index {pk.get('index')} (1, 2, 3 o -1)")
    return rep, n


# ───────────────────────── Main ─────────────────────────

def check_all(verbose: bool = True) -> tuple[Report, dict]:
    gold = load_gold()
    level3 = load_level3()
    packs, pack_rep = load_packs()
    phrases = load_phrases()

    total = Report()
    total.merge(pack_rep)
    total.merge(check_set(gold, slots_cap=False))
    total.merge(check_set(level3, legacy=True, slots_cap=False))
    total.merge(check_set(packs))
    total.merge(check_phrases(phrases))
    active_phrases = load_phrases(active_only=True)
    cov, acts = check_coverage(gold + packs)
    total.merge(cov)
    total.merge(check_mood_coverage(packs))
    total.merge(check_follow_coverage(packs))
    ans_rep, n_answers = check_answers(load_answers())
    total.merge(ans_rep)

    # H5c: ang follow-up ay hindi dapat umulit ng linya ng ibang step ng topic
    # (kakasabi lang iyon ni Zoe sa listen / advice).
    said = {(l.get("topic"), l.get("lang"), norm(l.get("zoe", ""))): l.get("step")
            for l in gold + packs if l.get("section") == "topic" and l.get("step") in STEPS}
    for l in packs:
        if l.get("section") == "topic" and l.get("step") in FOLLOW_STEPS:
            prev = said.get((l.get("topic"), l.get("lang"), norm(l.get("zoe", ""))))
            if prev:
                total.err(str(l.get("id")), f"inuulit ang linya ng {prev}: {l['zoe']!r}")

    # Pareho sa gold = doble (dapat bago ang bawat linya sa pack).
    gold_keys = {(g["slot"], g["lang"], norm(g["zoe"])) for g in gold}
    for l in packs:
        if (l.get("slot"), l.get("lang"), norm(l.get("zoe", ""))) in gold_keys:
            total.err(str(l.get("id")), "kapareho ng gold line")

    stats = {"gold": len(gold), "level3": len(level3), "packs": len(packs),
             "phrases": len(active_phrases), "answers": n_answers}
    if verbose:
        off = len(phrases) - len(active_phrases)
        print(f"gold {len(gold)} · level3 {len(level3)} · packs {len(packs)} "
              f"({len(pack_files())} files) · phrases {len(active_phrases)}"
              + (f" (+{off} hindi pa active)" if off else "")
              + f" · answers {n_answers} (hindi sa db)")
        print("actions: " + " · ".join(f"{t} {'/'.join(a)}" for t, a in acts.items()))
    return total, {"gold": gold, "level3": level3, "packs": packs, "phrases": active_phrases,
                   "stats": stats}


def print_report(rep: Report, max_show: int = 60) -> None:
    if rep.legacy:
        kinds = collections.Counter(
            re.sub(r"\d+", "N", m.split(": ", 1)[1]).split(" ng ")[0].split(":")[0]
            for m in rep.legacy)
        top = ", ".join(f"{k} ×{n}" for k, n in kinds.most_common(6))
        print(f"  LEGACY  Level 3: {len(rep.legacy)} lumang tama (hindi humaharang) — {top}")
    for w in rep.warnings[:max_show]:
        print(f"  WARNING {w}")
    if len(rep.warnings) > max_show:
        print(f"  … +{len(rep.warnings) - max_show} pang warning")
    for e in rep.errors[:max_show * 2]:
        print(f"  ERROR   {e}")
    if len(rep.errors) > max_show * 2:
        print(f"  … +{len(rep.errors) - max_show * 2} pang error")
    print(f"→ {len(rep.errors)} error, {len(rep.warnings)} warning")
    if rep.errors:
        print("→ AYUSIN muna ang mga ERROR bago mag-build.")


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    rep, _ = check_all()
    print_report(rep)
    return 1 if rep.errors else 0


if __name__ == "__main__":
    sys.exit(main())