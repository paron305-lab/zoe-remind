"""ZoeHope H3a — paano sumasagot ang user sa alok ni Zoe (phrase bank).

Isinusulat sa assets_src/hope/answers/h3.json — HINDI pumapasok sa
zoe_hope.db (ang `phrases` table ay para sa TopicDetector lang; kapag
nahalo rito ang "sige / wag na", magiging topic ang mga iyon).
Gamit: bench / test data ng OfferReply + ItemGuess sa H3b.

INTENTS[intent][lang] = mga base na sagot
  yes · no · later · task · steps · reminder · rest · break · save_win
SUFFIX[lang] = dinudugtong sa bawat base ("", "!", " po"…)
ITEM_PREFIX[lang] + ITEMS[lang] → {"text", "item"} (ano ang dapat makuha)
PICKS[lang] = (sagot, index) para sa "Alin ang uunahin?" (index -1 = huli)
"""

INTENTS = {
    "yes": {
        "english": ["yes", "yeah", "yep", "sure", "okay", "ok", "ok sure", "yes please", "go ahead",
                    "do it", "sounds good", "let's do it", "why not", "alright", "sure thing",
                    "that would help", "yes that helps", "definitely", "okay let's go", "go for it"],
        "tagalog": ["oo", "sige", "sige na", "oo sige", "oo naman", "game", "g", "tara", "gawin mo",
                    "gawin natin", "pwede", "pwede 'yan", "ayos", "ayos 'yan", "sige nga", "oo nga",
                    "sige ba", "oo, sige na", "tara na", "gusto ko 'yan"],
        "both": ["sige go", "oo sure", "yes sige", "go lang", "okay sige", "sure sige", "game ako",
                 "g na", "sige, do it", "oo, gawin mo", "go na", "tara go", "sure, sige na",
                 "okay lang, go", "yes go", "oo go", "sige game", "yes, gawin natin"],
    },
    "no": {
        "english": ["no", "nope", "no thanks", "not now", "no need", "I'm okay", "it's fine",
                    "never mind", "skip", "no thank you", "I'll pass", "not really", "nah", "I'm good",
                    "maybe not", "no, just listen", "I just want to talk"],
        "tagalog": ["hindi", "hindi na", "wag na", "huwag na", "ayaw ko", "ayoko", "okay lang",
                    "okay lang ako", "di na", "hindi muna", "wag muna", "huwag muna",
                    "salamat pero hindi na", "kwento lang", "ayos lang", "di na kailangan",
                    "hindi na kailangan"],
        "both": ["no na", "wag na, okay lang", "no thanks, okay lang ako", "skip na", "pass muna",
                 "di na need", "no need na", "okay lang, salamat", "hindi na, thanks", "nah, okay lang",
                 "wag na lang", "chill lang, wag na"],
    },
    "later": {
        "english": ["later", "maybe later", "not right now", "ask me later", "tomorrow maybe",
                    "let me think", "in a bit", "not yet", "some other time", "later today"],
        "tagalog": ["mamaya na", "mamaya na lang", "bukas na lang", "saka na", "saka na lang",
                    "pag-iisipan ko", "mamaya pa", "hindi pa ngayon", "sa susunod na lang", "teka lang muna"],
        "both": ["later na lang", "mamaya na, later", "next time na lang", "bukas na lang siguro",
                 "saka na, not now", "maybe mamaya", "later muna", "not yet, mamaya"],
    },
    "task": {
        "english": ["make it a task", "just a task", "task please", "add it as a task", "save it as a task",
                    "put it on my list", "add to my tasks", "a task is fine", "just save it", "task is better"],
        "tagalog": ["task na lang", "gawain na lang", "ilagay mo sa gawain", "i-save mo na lang",
                    "isulat mo na lang", "ilista mo na lang", "gawin mong gawain", "sa listahan na lang"],
        "both": ["i-task mo na lang", "add mo sa tasks", "save mo as task", "lagay mo sa list ko",
                 "task lang, okay na", "gawing task", "i-add sa tasks ko", "task na lang, please"],
    },
    "steps": {
        "english": ["break it down", "split it", "steps please", "small steps", "break it into steps",
                    "smaller steps", "help me split it", "let's split it up", "tiny steps", "make it smaller"],
        "tagalog": ["hatiin natin", "hati-hatiin natin", "hakbang-hakbang", "paliitin natin", "hatiin mo",
                    "maliliit na hakbang", "pira-piraso", "isa-isang hakbang"],
        "both": ["i-break down natin", "steps na lang", "hatiin natin into steps", "small steps lang",
                 "i-split natin", "break down mo", "paliitin natin, steps", "steps please, hatiin natin"],
    },
    "reminder": {
        "english": ["remind me", "set a reminder", "reminder please", "remind me later", "a reminder is fine",
                    "just remind me", "nudge me", "ping me later"],
        "tagalog": ["paalalahanan mo ako", "ipaalala mo", "paalala na lang", "ipaalala mo mamaya",
                    "paalalahanan mo na lang ako", "pakipaalala"],
        "both": ["remind mo ako", "i-remind mo na lang ako", "reminder na lang", "set ka ng reminder",
                 "remind mo ako mamaya", "pa-remind"],
    },
    "rest": {
        "english": ["rest reminder", "remind me to rest", "tell me to sleep", "bedtime reminder",
                    "remind me to stop working"],
        "tagalog": ["paalala magpahinga", "ipaalala mong magpahinga ako", "sabihan mo akong matulog",
                    "paalala matulog", "paalalahanan mo akong huminto"],
        "both": ["rest reminder na lang", "remind mo ako mag-rest", "sabihan mo akong mag-sleep",
                 "bedtime reminder please", "remind mo akong mag-stop"],
    },
    "break": {
        "english": ["break reminder", "remind me to take a break", "coffee break reminder",
                    "remind me to stretch", "a break please"],
        "tagalog": ["paalala mag-break", "ipaalala mong mag-break ako", "paalala mag-unat",
                    "pahinga sandali mamaya", "sabihan mo akong tumayo"],
        "both": ["break reminder na lang", "remind mo ako mag-break", "remind mo ako mag-stretch",
                 "coffee break reminder po", "break muna mamaya"],
    },
    "save_win": {
        "english": ["save a win", "save my win", "yes, keep my win", "I have a win", "keep it for me",
                    "save it as a win"],
        "tagalog": ["itabi ang panalo", "itabi mo", "may panalo ako", "itabi mo para sa akin",
                    "i-save mo ang panalo ko"],
        "both": ["save mo ang win ko", "itabi mo 'yung win", "may win ako", "keep mo for me", "save as win"],
    },
}

SUFFIX = {
    "english": ["", "!", " please", " thanks"],
    "tagalog": ["", "!", " po", " salamat"],
    "both": ["", "!", " please", " po"],
}

# Hindi dinudugtungan ng " please" / " po" ang mga ito (pangit / doble).
NO_SUFFIX_WORDS = ("please", "po", "thanks", "salamat", "thank you")

ITEM_PREFIX = {
    "english": ["{x}", "the {x}", "my {x}", "probably the {x}", "I guess the {x}",
                "start with the {x}", "the {x} first", "maybe my {x}", "I haven't started the {x}",
                "I need to finish my {x}", "the {x} I keep putting off"],
    "tagalog": ["{x}", "yung {x}", "'yung {x}", "ang {x}", "yung {x} muna", "siguro yung {x}",
                "di ko pa nasisimulan yung {x}", "kailangan kong tapusin ang {x}", "yung {x} na lang",
                "uunahin ko ang {x}"],
    "both": ["yung {x}", "'yung {x} first", "siguro yung {x}", "yung {x} muna",
             "di ko pa na-start yung {x}", "need ko tapusin yung {x}", "the {x} muna", "start tayo sa {x}"],
}

ITEMS = {
    "english": ["report", "thesis", "presentation", "laundry", "email to my boss", "math homework",
                "room", "budget sheet", "grocery list", "workout", "resume", "slides"],
    "tagalog": ["report", "thesis", "labada", "kwarto", "assignment sa math", "presentasyon",
                "listahan ng bibilhin", "resume", "paglilinis ng kusina", "email kay boss",
                "pag-aaral para sa exam", "budget"],
    "both": ["report", "thesis", "presentation", "laundry", "math homework", "kwarto", "slides",
             "resume", "grocery list", "email kay boss", "review para sa exam", "budget"],
}

PICKS = {
    "english": [("the first one", 1), ("first", 1), ("the first", 1), ("the second one", 2),
                ("number two", 2), ("second", 2), ("the third one", 3), ("third", 3),
                ("the last one", -1), ("last", -1)],
    "tagalog": [("yung una", 1), ("una", 1), ("'yung una", 1), ("yung pangalawa", 2),
                ("pangalawa", 2), ("ikalawa", 2), ("yung pangatlo", 3), ("ikatlo", 3),
                ("yung huli", -1), ("huli", -1)],
    "both": [("yung first", 1), ("first one", 1), ("yung una na lang", 1), ("yung second", 2),
             ("second one", 2), ("number 2", 2), ("yung third", 3), ("number 3", 3),
             ("yung last", -1), ("yung huli na lang", -1)],
}