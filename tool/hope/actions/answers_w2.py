"""ZoeHope H4a — sagot ng user sa mga bagong alok ng Wave 2 (phrase bank).

Isinusulat sa assets_src/hope/answers/h4.json — HINDI sa zoe_hope.db (tulad
ng h3.json). Gamit: bench / test data ng OfferReply + ItemGuess sa H4b.

INTENTS["note"][lang] = paano pinipili ng user ang 📝 note ("isulat natin")
ITEM_PREFIX / ITEMS = mga item ng Wave 2 (subject, desisyon, bukas… + H4a-2:
                      tao na kukumustahin, panalo, pamagat ng note, goal)
"""

INTENTS = {
    "note": {
        "english": ["write it down", "let's write it down", "make a note", "note it", "a note please",
                    "pros and cons", "let's list the pros and cons", "list them", "put it in my notes",
                    "save it as a note", "write the options", "I want to see it written",
                    "let me write it first", "I'll write it down before replying"],
        "tagalog": ["isulat natin", "isulat mo", "ilista natin", "gawan mo ng note", "itala mo",
                    "ilista mo ang mabuti at hindi", "isulat ang mga pagpipilian", "ilagay sa notes",
                    "isulat na lang natin", "sige isulat", "isusulat ko muna", "isulat ko muna bago sumagot"],
        "both": ["note na lang", "i-note mo", "isulat na lang", "pros and cons na lang", "i-list natin",
                 "gawin nating note", "save as note", "sulat na lang natin", "list na lang", "i-write down mo",
                 "draft muna sa note", "isulat ko muna before mag-reply"],
    },
}

SUFFIX = {
    "english": ["", "!", " please"],
    "tagalog": ["", "!", " na"],
    "both": ["", "!", " please"],
}

NO_SUFFIX_WORDS = ("please", "po", "na", "lang")

ITEM_PREFIX = {
    "english": ["{x}", "the {x}", "my {x}", "it's about {x}", "probably {x}"],
    "tagalog": ["{x}", "yung {x}", "'yung {x}", "tungkol sa {x}", "siguro yung {x}"],
    "both": ["{x}", "yung {x}", "'yung {x}", "about sa {x}", "siguro yung {x}"],
}

ITEMS = {
    "english": ["math", "biology", "history reading", "chemistry review", "job offer", "moving out",
                "which course to take", "interview", "exam", "presentation", "first day at work",
                "laundry", "replying to emails", "workout",
                # H4a-2: lonely (tao), small_win (panalo), boss_coworker (note), comparison (goal)
                "my best friend", "mom", "my old roommate", "passing the board exam", "my first salary",
                "today's meeting", "what my boss said", "learning to code"],
    "tagalog": ["math", "biology", "pagbasa sa history", "review sa chemistry", "lilipat ng bahay",
                "kursong kukunin", "interview", "exam", "presentation", "unang araw sa trabaho",
                "labahan", "pagsagot sa email", "ehersisyo",
                "mama", "kuya", "dating kaklase", "pagpasa sa board exam", "unang sahod",
                "meeting kanina", "sinabi ng boss ko", "pag-aaral mag-code"],
    "both": ["math", "bio", "history reading", "chem review", "job offer", "paglipat ng apartment",
             "course na kukunin", "interview", "exam", "presentation", "first day sa work", "laundry",
             "pag-reply sa emails", "workout",
             "best friend ko", "mama", "old roommate ko", "pagpasa sa board exam", "first sahod",
             "meeting kanina", "sinabi ng boss ko", "pag-aaral mag-code"],
}