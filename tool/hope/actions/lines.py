"""ZoeHope H3a — mga linya ng action bridge (sinulat nang kamay).

COMMON[step][action][lang][style] = mga "core" na linya (pareho sa lahat ng topic)
EXTRA[(topic, step, action)][lang][style] = dagdag na linya para sa isang topic

  step     action      ano
  ───────  ──────────  ──────────────────────────────────────────────────────
  item     task/steps/ tanong kung ano ang item ("Ano 'yung uunahin mo?")
           reminder/   — WALANG {item}
           save_win
  pick     None        "Alin ang uunahin natin?" (may bukas na tasks)
  focus    None        "{item} muna. Isa lang." — LAGING may {item}
  done     bawat       pagkatapos ng Accept (pwedeng may {item})
           action
  skip     None        pagkatapos ng ✖ / Cancel — WALANG {item}

Walang emoji sa cores (ang 💜 ng malambing ay idinadagdag ng generator), walang
biro, walang catchphrase. Ang self_doubt ay "worried": 💜 / 🌙 lang.
"""

# ───────────────────────── item (tanong ng item) ─────────────────────────
ITEM = {
    "task": {
        "english": {
            "default": [
                "What's the one thing you want to do first?",
                "Which one should we start with?",
                "Tell me the one task, and I'll save it.",
                "What should I call the task?",
                "What's the first thing on your mind?",
            ],
            "malambing": [
                "What's the one thing you'd like to start with?",
                "Just tell me one thing, and I'll keep it for you.",
                "Which one feels most important right now?",
            ],
            "diretso": [
                "What's the task?",
                "Which one first?",
                "Name the task.",
                "Task name?",
            ],
        },
        "tagalog": {
            "default": [
                "Ano 'yung uunahin mo?",
                "Alin ang gusto mong simulan?",
                "Sabihin mo lang 'yung isa, ako na ang magtatala.",
                "Ano ang ilalagay kong pangalan ng gawain?",
                "Ano 'yung unang nasa isip mo?",
            ],
            "malambing": [
                "Ano 'yung isang bagay na gusto mong unahin?",
                "Sabihin mo lang 'yung isa, ako na ang bahala.",
                "Alin ang pinakamahalaga sa'yo ngayon?",
            ],
            "diretso": [
                "Ano ang gawain?",
                "Alin ang una?",
                "Pangalan ng gawain?",
                "Anong gawain?",
            ],
        },
        "both": {
            "default": [
                "Ano 'yung uunahin mo?",
                "Which one ang gusto mong i-start?",
                "Sabihin mo lang 'yung isa, ako na mag-save.",
                "Ano ang title ng task?",
                "Ano 'yung first na nasa isip mo?",
            ],
            "malambing": [
                "Ano 'yung isang bagay na gusto mong unahin?",
                "Sabihin mo lang 'yung isa, ako na bahala.",
                "Alin ang pinaka-important sa'yo ngayon?",
            ],
            "diretso": [
                "Ano ang task?",
                "Alin ang una?",
                "Title ng task?",
                "Anong task?",
            ],
        },
    },
    "steps": {
        "english": {
            "default": [
                "What's the big thing we're breaking down?",
                "Which task should we split into steps?",
                "Tell me the thing, and I'll cut it into three small steps.",
                "What feels too big right now?",
            ],
            "malambing": [
                "What's the big scary one? We'll make it small together.",
                "Tell me what feels too big, and we'll cut it up slowly.",
                "Which one should we make tiny?",
            ],
            "diretso": [
                "What are we splitting?",
                "Which task?",
                "Name the big one.",
            ],
        },
        "tagalog": {
            "default": [
                "Ano 'yung malaking gawain na hahatiin natin?",
                "Alin ang hahatiin natin sa maliliit na hakbang?",
                "Sabihin mo, at gagawin kong tatlong maliit na hakbang.",
                "Ano 'yung parang ang laki ngayon?",
            ],
            "malambing": [
                "Ano 'yung nakakatakot na gawain? Paliliitin natin nang magkasama.",
                "Sabihin mo kung ano ang mabigat, hahatiin natin nang dahan-dahan.",
                "Alin ang gagawin nating maliit?",
            ],
            "diretso": [
                "Ano ang hahatiin?",
                "Aling gawain?",
                "Ano 'yung malaki?",
            ],
        },
        "both": {
            "default": [
                "Ano 'yung big task na hahatiin natin?",
                "Alin ang i-break down natin into steps?",
                "Sabihin mo lang, gagawin kong three small steps.",
                "Ano 'yung parang ang laki ngayon?",
            ],
            "malambing": [
                "Ano 'yung scary na task? Paliliitin natin together.",
                "Sabihin mo kung ano ang mabigat, hahatiin natin nang dahan-dahan.",
                "Alin ang gagawin nating tiny?",
            ],
            "diretso": [
                "Ano ang hahatiin?",
                "Which task?",
                "Ano 'yung malaki?",
            ],
        },
    },
    "reminder": {
        "english": {
            "default": [
                "What should I remind you about?",
                "What do you want to start on?",
                "Tell me the thing, and I'll set the reminder.",
                "What should the reminder say?",
            ],
            "malambing": [
                "What would you like me to nudge you about?",
                "Tell me the thing, and I'll gently remind you.",
                "Which task should I remind you of?",
            ],
            "diretso": [
                "Remind you about what?",
                "What's the reminder for?",
                "Reminder for which task?",
            ],
        },
        "tagalog": {
            "default": [
                "Ano ang ipapaalala ko sa'yo?",
                "Ano 'yung gusto mong simulan?",
                "Sabihin mo, at ilalagay ko ang paalala.",
                "Ano ang ilalagay ko sa paalala?",
            ],
            "malambing": [
                "Ano ang gusto mong ipaalala ko sa'yo?",
                "Sabihin mo lang, ako na ang magpapaalala nang malumanay.",
                "Anong gawain ang ipapaalala ko?",
            ],
            "diretso": [
                "Paalala para saan?",
                "Ano ang ipapaalala?",
                "Aling gawain?",
            ],
        },
        "both": {
            "default": [
                "Ano ang i-remind ko sa'yo?",
                "Ano 'yung gusto mong i-start?",
                "Sabihin mo lang, ise-set ko ang reminder.",
                "Ano ilalagay ko sa reminder?",
            ],
            "malambing": [
                "Ano gusto mong i-remind ko sa'yo?",
                "Sabihin mo lang, ako na mag-remind nang gentle.",
                "Anong task ang ire-remind ko?",
            ],
            "diretso": [
                "Reminder para saan?",
                "Ano i-remind ko?",
                "Para sa anong task?",
            ],
        },
    },
    "save_win": {
        "english": {
            "default": [
                "What's one win from lately, big or small?",
                "Tell me one thing you did well recently.",
                "What's something you're proud of, even a small one?",
                "What went right for you lately?",
            ],
            "malambing": [
                "Tell me one thing you did well, even a tiny one. I'll keep it safe.",
                "What's a recent win you're proud of?",
                "What's one good thing you did lately?",
            ],
            "diretso": [
                "One recent win?",
                "What went well lately?",
                "Name one win.",
            ],
        },
        "tagalog": {
            "default": [
                "Ano 'yung isang panalo mo kamakailan, malaki man o maliit?",
                "Ano ang isang bagay na nagawa mo nang maayos kamakailan?",
                "Ano ang ipinagmamalaki mo, kahit maliit?",
                "Ano ang naging maganda para sa'yo nitong mga nakaraan?",
            ],
            "malambing": [
                "Sabihin mo ang isang nagawa mo nang maayos, kahit maliit. Iingatan ko.",
                "Ano 'yung isang panalo mo na ipinagmamalaki mo?",
                "Ano 'yung isang magandang nagawa mo kamakailan?",
            ],
            "diretso": [
                "Isang panalo mo kamakailan?",
                "Ano ang naging maayos?",
                "Isang panalo lang.",
            ],
        },
        "both": {
            "default": [
                "Ano 'yung isang win mo lately, big or small?",
                "Ano 'yung isang bagay na nagawa mo nang maayos recently?",
                "Ano 'yung proud ka, kahit maliit?",
                "Ano 'yung naging okay para sa'yo lately?",
            ],
            "malambing": [
                "Sabihin mo 'yung isang nagawa mo nang maayos, kahit tiny. Iingatan ko.",
                "Ano 'yung recent win na proud ka?",
                "Ano 'yung isang good thing na nagawa mo lately?",
            ],
            "diretso": [
                "Isang win lately?",
                "Ano ang naging okay?",
                "Isang win lang.",
            ],
        },
    },
}

# ───────────────────────── pick (may bukas na tasks) ─────────────────────────
PICK = {
    "english": {
        "default": [
            "Which one should we do first?",
            "Pick one to start with. Just one.",
            "Which of these feels doable right now?",
            "Out of these, which comes first?",
        ],
        "malambing": [
            "Which one would you like to start with? Just one for now.",
            "Pick the one that feels lightest.",
            "Which of these can we do first, together?",
        ],
        "diretso": [
            "Which one first?",
            "Pick one.",
            "Start with which?",
            "Which is first?",
        ],
    },
    "tagalog": {
        "default": [
            "Alin ang uunahin natin?",
            "Pumili ka ng isa. Isa lang muna.",
            "Alin dito ang kaya mo ngayon?",
            "Sa mga ito, alin ang una?",
        ],
        "malambing": [
            "Alin ang gusto mong unahin? Isa lang muna.",
            "Piliin mo 'yung pinakamagaan.",
            "Alin dito ang uunahin natin nang magkasama?",
        ],
        "diretso": [
            "Alin ang una?",
            "Pili ka ng isa.",
            "Saan tayo magsisimula?",
            "Alin muna?",
        ],
    },
    "both": {
        "default": [
            "Alin ang uunahin natin?",
            "Pick one lang. Isa muna.",
            "Alin dito ang kaya mo ngayon?",
            "Sa mga ito, alin ang first?",
        ],
        "malambing": [
            "Alin ang gusto mong unahin? Isa lang muna.",
            "Piliin mo 'yung pinakamagaan.",
            "Alin dito ang uunahin natin together?",
        ],
        "diretso": [
            "Alin ang una?",
            "Pick one.",
            "Saan tayo start?",
            "Alin muna?",
        ],
    },
}

# ───────────────────────── focus ({item} — napiling task) ─────────────────────────
FOCUS = {
    "english": {
        "default": [
            "{item} first. Just that one.",
            "{item} it is. Everything else can wait.",
            "Let's give {item} your attention. The rest can wait.",
            "{item} first. That's the whole plan for now.",
        ],
        "malambing": [
            "{item} first, okay? Just that one for now.",
            "Let's start with {item}. The rest can wait.",
            "Just {item} for now. You can do this.",
        ],
        "diretso": [
            "{item} first.",
            "{item}. Then the rest.",
            "Start with {item}.",
            "Only {item} for now.",
        ],
    },
    "tagalog": {
        "default": [
            "{item} muna. Isa lang.",
            "{item} muna. Makakapaghintay ang iba.",
            "Unahin natin ang {item}. Saka na ang iba.",
            "{item} muna ang hawak mo. Iyan lang.",
        ],
        "malambing": [
            "{item} muna, ha? Isa lang muna.",
            "Simulan natin sa {item}. Makakapaghintay ang iba.",
            "{item} lang muna. Kaya mo 'yan.",
        ],
        "diretso": [
            "{item} muna.",
            "{item}. Saka ang iba.",
            "Unahin ang {item}.",
            "{item} lang muna.",
        ],
    },
    "both": {
        "default": [
            "{item} muna. Isa lang.",
            "{item} muna. Pwedeng maghintay ang iba.",
            "Focus muna tayo sa {item}. Saka na ang iba.",
            "{item} muna ang hawak mo. 'Yan lang.",
        ],
        "malambing": [
            "{item} muna, ha? Isa lang muna.",
            "Start tayo sa {item}. Pwedeng maghintay ang iba.",
            "{item} lang muna. Kaya mo 'yan.",
        ],
        "diretso": [
            "{item} muna.",
            "{item}. Then the rest.",
            "Unahin ang {item}.",
            "{item} lang muna.",
        ],
    },
}

# ───────────────────────── done (pagkatapos ng Accept) ─────────────────────────
DONE = {
    "task": {
        "english": {
            "default": [
                "Saved. It's in your tasks now.",
                "Done. {item} is on your list.",
                "It's in your tasks. Your head can let go of it now.",
                "Got it. One less thing to hold in your head.",
            ],
            "malambing": [
                "All saved. You don't have to carry it in your head anymore.",
                "There. {item} is safe in your tasks.",
                "Done. That's one step already.",
            ],
            "diretso": [
                "Saved to tasks.",
                "{item} is on your list.",
                "Done. It's in tasks.",
            ],
        },
        "tagalog": {
            "default": [
                "Na-save na. Nasa gawain mo na.",
                "Ayan, nasa listahan mo na ang {item}.",
                "Nasa gawain mo na. Pwede mo na itong bitawan sa isip.",
                "Sige, isa nang mas kaunti sa iniisip mo.",
            ],
            "malambing": [
                "Naka-save na. Hindi mo na kailangang dalhin sa isip.",
                "Ayan. Ligtas na ang {item} sa gawain mo.",
                "Tapos. Isang hakbang na 'yan.",
            ],
            "diretso": [
                "Na-save sa gawain.",
                "Nasa listahan na ang {item}.",
                "Ayos. Nasa gawain na.",
            ],
        },
        "both": {
            "default": [
                "Saved na. Nasa tasks mo na.",
                "Ayan, nasa list mo na ang {item}.",
                "Nasa tasks mo na. Pwede mo na siyang bitawan sa isip.",
                "Got it. Isang less na iisipin.",
            ],
            "malambing": [
                "Saved na lahat. Di mo na kailangang dalhin sa isip.",
                "Ayan. Safe na ang {item} sa tasks mo.",
                "Done. One step na 'yan.",
            ],
            "diretso": [
                "Saved sa tasks.",
                "Nasa list na ang {item}.",
                "Done. Nasa tasks na.",
            ],
        },
    },
    "steps": {
        "english": {
            "default": [
                "Three small steps, saved. Start with step one only.",
                "Saved as three tasks. Just do the first one.",
                "Done. Step one is the only one that matters right now.",
                "Split and saved. Smaller already, right?",
            ],
            "malambing": [
                "There, three tiny steps. Step one is all you need for now.",
                "All saved. Look how much smaller it got.",
                "Done. Just step one, nice and easy.",
            ],
            "diretso": [
                "Three steps saved.",
                "Saved. Do step one.",
                "Split and saved.",
            ],
        },
        "tagalog": {
            "default": [
                "Na-save ang tatlong maliliit na hakbang. Unang hakbang lang muna.",
                "Naka-save bilang tatlong gawain. 'Yung una lang ang gawin mo.",
                "Ayan. 'Yung unang hakbang lang ang mahalaga ngayon.",
                "Nahati at na-save na. Mas maliit na, 'di ba?",
            ],
            "malambing": [
                "Ayan, tatlong maliliit na hakbang. 'Yung una lang muna.",
                "Naka-save na lahat. Tingnan mo, lumiit na siya.",
                "Tapos. Unang hakbang lang, dahan-dahan.",
            ],
            "diretso": [
                "Na-save ang tatlong hakbang.",
                "Naka-save. Unang hakbang muna.",
                "Nahati at na-save.",
            ],
        },
        "both": {
            "default": [
                "Saved ang three small steps. Step one lang muna.",
                "Naka-save as three tasks. 'Yung una lang gawin mo.",
                "Ayan. Step one lang ang importante ngayon.",
                "Split at saved na. Mas maliit na, 'di ba?",
            ],
            "malambing": [
                "Ayan, three tiny steps. Step one lang muna.",
                "Saved na lahat. Tingnan mo, lumiit na siya.",
                "Done. Step one lang, easy lang.",
            ],
            "diretso": [
                "Three steps saved.",
                "Saved. Step one muna.",
                "Split at saved.",
            ],
        },
    },
    "reminder": {
        "english": {
            "default": [
                "Reminder set. I'll nudge you when it's time.",
                "Done. I'll remind you, so you can stop holding it.",
                "Set. You don't have to remember it, I will.",
                "Okay, the reminder is in. Until then, breathe.",
            ],
            "malambing": [
                "All set. I'll gently remind you when it's time.",
                "Done. Leave the remembering to me.",
                "Your reminder is ready. I've got this part.",
            ],
            "diretso": [
                "Reminder set.",
                "Set. I'll ping you.",
                "Done. I'll remind you.",
            ],
        },
        "tagalog": {
            "default": [
                "Naka-set na ang paalala. Ipapaalala ko pagdating ng oras.",
                "Ayan, ipapaalala ko, kaya pwede mo na itong bitawan.",
                "Naka-set. Hindi mo na kailangang tandaan, ako na.",
                "Sige, nandiyan na ang paalala. Hinga muna.",
            ],
            "malambing": [
                "Ayos na. Ipapaalala ko sa'yo nang malumanay pagdating ng oras.",
                "Tapos. Ako na ang magpapaalala, huwag ka nang mag-alala.",
                "Handa na ang paalala mo. Ako na ang bahala rito.",
            ],
            "diretso": [
                "Naka-set ang paalala.",
                "Ayos. Ipapaalala ko.",
                "Tapos. Ako na ang magpapaalala.",
            ],
        },
        "both": {
            "default": [
                "Reminder set na. Ire-remind kita pag oras na.",
                "Ayan, ire-remind kita, kaya pwede mo na siyang bitawan.",
                "Set na. Di mo na kailangang tandaan, ako na.",
                "Okay, nandiyan na ang reminder. Breathe muna.",
            ],
            "malambing": [
                "All set na. Ire-remind kita nang gentle pag oras na.",
                "Done. Ako na mag-remember para sa'yo.",
                "Ready na ang reminder mo. Ako na bahala dito.",
            ],
            "diretso": [
                "Reminder set.",
                "Set na. Ire-remind kita.",
                "Done. Ako na mag-remind.",
            ],
        },
    },
    "rest": {
        "english": {
            "default": [
                "Rest reminder set. When it rings, you're off duty.",
                "Done. I'll tell you when it's time to stop.",
                "Set. Tonight, resting is the job.",
                "Okay. When it rings, put everything down.",
            ],
            "malambing": [
                "All set. I'll remind you to rest, you've earned it.",
                "Done. When it rings, be gentle with yourself.",
                "Your rest reminder is ready. Sleep well later. 🌙",
            ],
            "diretso": [
                "Rest reminder set.",
                "Set. Stop when it rings.",
                "Done. Rest at that time.",
            ],
        },
        "tagalog": {
            "default": [
                "Naka-set na ang paalala para magpahinga. Pagtunog nito, tapos na ang trabaho.",
                "Ayan, sasabihan kita kapag oras nang huminto.",
                "Naka-set. Ngayong gabi, pahinga ang trabaho mo.",
                "Sige. Pagtunog niyan, bitawan mo na ang lahat.",
            ],
            "malambing": [
                "Ayos na. Ipapaalala ko na magpahinga ka, deserve mo 'yan.",
                "Tapos. Pagtunog niyan, maging mabait ka sa sarili mo.",
                "Handa na ang paalala mo. Matulog ka nang mahimbing mamaya. 🌙",
            ],
            "diretso": [
                "Naka-set ang pahinga.",
                "Ayos. Huminto pagtunog.",
                "Tapos. Pahinga sa oras na 'yan.",
            ],
        },
        "both": {
            "default": [
                "Rest reminder set na. Pag tumunog, off duty ka na.",
                "Ayan, sasabihan kita pag oras nang mag-stop.",
                "Set na. Tonight, pahinga ang trabaho mo.",
                "Okay. Pag tumunog, bitawan mo na lahat.",
            ],
            "malambing": [
                "All set. Ire-remind kitang mag-rest, deserve mo 'yan.",
                "Done. Pag tumunog, be kind to yourself, ha.",
                "Ready na ang rest reminder mo. Sleep well mamaya. 🌙",
            ],
            "diretso": [
                "Rest reminder set.",
                "Set. Stop pag tumunog.",
                "Done. Rest sa oras na 'yan.",
            ],
        },
    },
    "break": {
        "english": {
            "default": [
                "Break reminder set. Stand up and stretch when it rings.",
                "Done. I'll tell you when it's break time.",
                "Set. Work until then, then a real break.",
                "Okay. When it rings, step away for a bit.",
            ],
            "malambing": [
                "All set. I'll call you for a little break. ☕",
                "Done. When it rings, get some water, okay?",
                "Break reminder ready. Little breaks keep you going.",
            ],
            "diretso": [
                "Break reminder set.",
                "Set. Break when it rings.",
                "Done. Step away then.",
            ],
        },
        "tagalog": {
            "default": [
                "Naka-set na ang break. Tumayo at mag-unat pagtunog nito.",
                "Ayan, sasabihan kita kapag break na.",
                "Naka-set. Trabaho hanggang doon, saka totoong pahinga.",
                "Sige. Pagtunog, lumayo ka muna sandali.",
            ],
            "malambing": [
                "Ayos na. Tatawagin kita para sa maikling break. ☕",
                "Tapos. Pagtunog, uminom ka ng tubig, ha?",
                "Handa na ang paalala. Ang maliliit na pahinga ang nagpapatuloy sa'yo.",
            ],
            "diretso": [
                "Naka-set ang break.",
                "Ayos. Break pagtunog.",
                "Tapos. Lumayo sandali.",
            ],
        },
        "both": {
            "default": [
                "Break reminder set na. Tayo at stretch pag tumunog.",
                "Ayan, sasabihan kita pag break time na.",
                "Set na. Work hanggang doon, tapos real break.",
                "Okay. Pag tumunog, step away ka muna saglit.",
            ],
            "malambing": [
                "All set. Tatawagin kita for a little break. ☕",
                "Done. Pag tumunog, inom ka ng water, ha?",
                "Ready na ang break reminder. Small breaks keep you going.",
            ],
            "diretso": [
                "Break reminder set.",
                "Set. Break pag tumunog.",
                "Done. Step away saglit.",
            ],
        },
    },
    "save_win": {
        "english": {
            "default": [
                "Saved. I'll keep that win for the hard days.",
                "Got it. That one's yours, and I'll remind you of it.",
                "Kept safe. You did that, remember?",
                "Saved. Proof that you can.",
            ],
            "malambing": [
                "I'll hold onto this one for you. 💜",
                "Saved. On hard days, I'll bring it back.",
                "There. Your win is safe with me.",
            ],
            "diretso": [
                "Win saved.",
                "Saved. I'll bring it back.",
                "Kept.",
            ],
        },
        "tagalog": {
            "default": [
                "Na-save na. Itatabi ko ang panalong 'yan para sa mabibigat na araw.",
                "Sige. Sa'yo 'yan, at ipapaalala ko.",
                "Nakatabi na. Ikaw ang gumawa niyan, tandaan mo.",
                "Na-save. Patunay na kaya mo.",
            ],
            "malambing": [
                "Iingatan ko 'to para sa'yo. 💜",
                "Na-save na. Sa mabibigat na araw, ibabalik ko 'to sa'yo.",
                "Ayan. Ligtas sa akin ang panalo mo.",
            ],
            "diretso": [
                "Na-save ang panalo.",
                "Na-save. Ipapaalala ko.",
                "Nakatabi.",
            ],
        },
        "both": {
            "default": [
                "Saved na. Itatabi ko 'yang win para sa hard days.",
                "Got it. Sa'yo 'yan, at ire-remind kita.",
                "Safe na. Ikaw gumawa niyan, remember?",
                "Saved. Proof na kaya mo.",
            ],
            "malambing": [
                "Iingatan ko 'to for you. 💜",
                "Saved na. Sa hard days, ibabalik ko 'to sa'yo.",
                "Ayan. Safe sa akin ang win mo.",
            ],
            "diretso": [
                "Win saved.",
                "Saved. Ire-remind kita.",
                "Nakatabi na.",
            ],
        },
    },
}

# ───────────────────────── skip (✖ / Cancel) ─────────────────────────
SKIP = {
    "english": {
        "default": [
            "That's okay. No action needed.",
            "No problem. Talking it out counts too.",
            "Okay. I'm here if you change your mind.",
            "Fair. We can leave it for now.",
            "Sure. Sometimes just saying it is enough.",
            "No worries. The offer stays open.",
        ],
        "malambing": [
            "That's totally okay. I'm still right here.",
            "No pressure at all. Just talking helps too.",
            "Okay, we'll leave it. You did good just sharing.",
            "Of course. Whenever you're ready.",
        ],
        "diretso": [
            "Okay. No action.",
            "Got it. Leaving it.",
            "Noted. Offer stays open.",
            "Okay. Nothing saved.",
        ],
    },
    "tagalog": {
        "default": [
            "Okay lang 'yan. Hindi kailangang may gawin.",
            "Walang problema. Nakakatulong din ang pagkukwento.",
            "Sige. Nandito lang ako kung magbago ang isip mo.",
            "Patas. Iwan muna natin 'yan.",
            "Sige. Minsan, sapat na ang masabi mo.",
            "Ayos lang. Bukas pa rin ang alok ko.",
        ],
        "malambing": [
            "Okay na okay lang 'yan. Nandito pa rin ako.",
            "Walang pressure. Nakakatulong din ang pagkukwento.",
            "Sige, iwan muna natin. Ang galing mo na nga at nagkwento ka.",
            "Siyempre. Kapag handa ka na.",
        ],
        "diretso": [
            "Sige. Walang gagawin.",
            "Gets. Iwan muna.",
            "Ayos. Bukas pa rin ang alok.",
            "Okay. Walang na-save.",
        ],
    },
    "both": {
        "default": [
            "Okay lang 'yan. Di kailangang may gawin.",
            "No problem. Nakakatulong din ang pagkukwento.",
            "Sige. Nandito lang ako kung magbago isip mo.",
            "Fair. Iwan muna natin 'yan.",
            "Sure. Minsan, enough na ang masabi mo.",
            "No worries. Open pa rin ang offer ko.",
        ],
        "malambing": [
            "Totally okay lang 'yan. Nandito pa rin ako.",
            "No pressure talaga. Nakakatulong din ang pagkukwento.",
            "Sige, iwan muna natin. Galing mo na nga at nag-share ka.",
            "Of course. Pag ready ka na.",
        ],
        "diretso": [
            "Okay. Walang gagawin.",
            "Gets. Iwan muna.",
            "Sige. Open pa rin ang offer.",
            "Okay. Walang na-save.",
        ],
    },
}

# ───────────────────────── Dagdag bawat topic ─────────────────────────
# (topic, step, action) → {lang: {style: [linya]}}
EXTRA = {
    # item
    ("work_tired", "item", "task"): {
        "english": {"default": ["What's on your mind for tomorrow's work? I'll hold it for you."],
                    "malambing": ["What work thought is keeping you up? Give it to me."],
                    "diretso": ["What's for tomorrow?"]},
        "tagalog": {"default": ["Ano 'yung nasa isip mo para bukas? Ako na ang hahawak."],
                    "malambing": ["Anong trabaho ang iniisip mo pa? Ibigay mo na sa akin."],
                    "diretso": ["Ano 'yung para bukas?"]},
        "both": {"default": ["Ano 'yung nasa isip mo for tomorrow? Ako na hahawak."],
                 "malambing": ["Anong work ang iniisip mo pa? Ibigay mo na sa akin."],
                 "diretso": ["Ano 'yung for tomorrow?"]},
    },
    ("procrastination", "item", "task"): {
        "english": {"default": ["What's the thing you keep putting off?"],
                    "malambing": ["What's the one you've been avoiding? No judging."],
                    "diretso": ["What are you putting off?"]},
        "tagalog": {"default": ["Ano 'yung ipinagpapaliban mo?"],
                    "malambing": ["Ano 'yung iniiwasan mo? Walang huhusga."],
                    "diretso": ["Ano ang ipinagpapaliban mo?"]},
        "both": {"default": ["Ano 'yung pinapaliban mo?"],
                 "malambing": ["Ano 'yung iniiwasan mo? No judging."],
                 "diretso": ["Ano ang pinapaliban mo?"]},
    },
    ("procrastination", "item", "reminder"): {
        "english": {"default": ["What do you want to start, just for five minutes?"],
                    "malambing": ["What should I nudge you to start? Just a little."],
                    "diretso": ["Start what?"]},
        "tagalog": {"default": ["Ano ang gusto mong simulan, kahit limang minuto lang?"],
                    "malambing": ["Ano ang sisimulan natin? Konti lang."],
                    "diretso": ["Simulan ang ano?"]},
        "both": {"default": ["Ano gusto mong i-start, kahit five minutes lang?"],
                 "malambing": ["Ano ang i-start natin? Konti lang."],
                 "diretso": ["I-start ang ano?"]},
    },
    ("comeback", "item", "task"): {
        "english": {"default": ["What are you getting back into?"],
                    "malambing": ["What are we coming back to? I'm excited for you."],
                    "diretso": ["Back to what?"]},
        "tagalog": {"default": ["Ano 'yung babalikan mo?"],
                    "malambing": ["Ano ang babalikan natin? Excited ako para sa'yo."],
                    "diretso": ["Babalik sa ano?"]},
        "both": {"default": ["Ano 'yung babalikan mo?"],
                 "malambing": ["Ano ang babalikan natin? Excited ako for you."],
                 "diretso": ["Back sa ano?"]},
    },
    ("comeback", "item", "reminder"): {
        "english": {"default": ["What's the comeback? I'll put it in the reminder."],
                    "malambing": ["What are you restarting? I'll cheer you on with a reminder."],
                    "diretso": ["Restarting what?"]},
        "tagalog": {"default": ["Ano ang sisimulan mo ulit? Ilalagay ko sa paalala."],
                    "malambing": ["Ano ang uulitin mo? Ipapaalala ko, kasama mo ako."],
                    "diretso": ["Sisimulan ulit ang ano?"]},
        "both": {"default": ["Ano ang ire-restart mo? Ilalagay ko sa reminder."],
                 "malambing": ["Ano ang uulitin mo? Ire-remind kita, kasama mo ako."],
                 "diretso": ["I-restart ang ano?"]},
    },
    ("self_doubt", "item", "steps"): {
        "english": {"default": ["What's the thing that scares you a little?"],
                    "malambing": ["What's the thing you're worried you can't do? We'll make it small."],
                    "diretso": ["What scares you?"]},
        "tagalog": {"default": ["Ano 'yung medyo kinakatakutan mong gawin?"],
                    "malambing": ["Ano 'yung inaalala mong hindi mo kaya? Paliliitin natin."],
                    "diretso": ["Ano ang kinakatakutan mo?"]},
        "both": {"default": ["Ano 'yung medyo kinakatakutan mong gawin?"],
                 "malambing": ["Ano 'yung worried ka na di mo kaya? Paliliitin natin."],
                 "diretso": ["Ano ang scary?"]},
    },
    ("overwhelmed", "item", "steps"): {
        "english": {"default": ["Which one on the pile is the biggest?"],
                    "malambing": ["Which one is weighing on you most? Let's shrink it."],
                    "diretso": ["Biggest one?"]},
        "tagalog": {"default": ["Alin sa tambak ang pinakamalaki?"],
                    "malambing": ["Alin ang pinakamabigat sa'yo? Paliitin natin."],
                    "diretso": ["Alin ang pinakamalaki?"]},
        "both": {"default": ["Alin sa pile ang pinakamalaki?"],
                 "malambing": ["Alin ang pinakamabigat sa'yo? Paliitin natin."],
                 "diretso": ["Biggest one?"]},
    },
    # done
    ("comeback", "done", "task"): {
        "english": {"default": ["Saved. Your comeback starts with this one."],
                    "malambing": ["Saved. Welcome back, {name}."],
                    "diretso": ["Saved. Comeback started."]},
        "tagalog": {"default": ["Na-save. Dito magsisimula ang pagbabalik mo."],
                    "malambing": ["Na-save. Maligayang pagbabalik, {name}."],
                    "diretso": ["Na-save. Simula na."]},
        "both": {"default": ["Saved. Dito mag-start ang comeback mo."],
                 "malambing": ["Saved. Welcome back, {name}."],
                 "diretso": ["Saved. Simula na."]},
    },
    ("comeback", "done", "reminder"): {
        "english": {"default": ["Set. Your comeback has a start time now."],
                    "malambing": ["All set. I'll be cheering when it rings."],
                    "diretso": ["Set. Comeback has a time."]},
        "tagalog": {"default": ["Naka-set. May oras na ang pagbabalik mo."],
                    "malambing": ["Ayos na. Ako ang unang magchi-cheer pagtunog nito."],
                    "diretso": ["Naka-set. May oras na."]},
        "both": {"default": ["Set na. May start time na ang comeback mo."],
                 "malambing": ["All set. Ako unang magchi-cheer pag tumunog."],
                 "diretso": ["Set. May oras na."]},
    },
    ("procrastination", "done", "reminder"): {
        "english": {"default": ["Set. When it rings, five minutes is all it asks."],
                    "malambing": ["All set. When it rings, just open it. That's enough."],
                    "diretso": ["Set. Five minutes when it rings."]},
        "tagalog": {"default": ["Naka-set. Pagtunog, limang minuto lang ang hinihingi nito."],
                    "malambing": ["Ayos na. Pagtunog, buksan mo lang. Sapat na 'yon."],
                    "diretso": ["Naka-set. Limang minuto pagtunog."]},
        "both": {"default": ["Set na. Pag tumunog, five minutes lang hinihingi niyan."],
                 "malambing": ["All set. Pag tumunog, buksan mo lang. Enough na 'yon."],
                 "diretso": ["Set. Five minutes pag tumunog."]},
    },
    ("procrastination", "done", "task"): {
        "english": {"default": ["Saved. Now it only needs a start, not a finish."],
                    "malambing": ["Saved. Starting is the hardest part, and you're close."],
                    "diretso": ["Saved. Just start it."]},
        "tagalog": {"default": ["Na-save. Simula lang ang kailangan niyan, hindi tapos."],
                    "malambing": ["Na-save. Ang pagsisimula ang pinakamahirap, at malapit ka na."],
                    "diretso": ["Na-save. Simulan lang."]},
        "both": {"default": ["Saved. Start lang kailangan niyan, hindi finish."],
                 "malambing": ["Saved. Ang start ang pinakamahirap, at malapit ka na."],
                 "diretso": ["Saved. I-start lang."]},
    },
    ("self_doubt", "done", "steps"): {
        "english": {"default": ["Saved. Step one is small enough to prove the doubt wrong."],
                    "malambing": ["There. Not so scary now, right?"],
                    "diretso": ["Saved. Step one first."]},
        "tagalog": {"default": ["Na-save. Sapat na ang unang hakbang para mapatunayang kaya mo."],
                    "malambing": ["Ayan. Hindi na ganoon nakakatakot, 'di ba?"],
                    "diretso": ["Na-save. Unang hakbang muna."]},
        "both": {"default": ["Saved. Enough na ang step one para patunayang kaya mo."],
                 "malambing": ["Ayan. Hindi na ganoon ka-scary, 'di ba?"],
                 "diretso": ["Saved. Step one muna."]},
    },
    ("overwhelmed", "done", "task"): {
        "english": {"default": ["Saved. One thing out of your head, onto the list."],
                    "malambing": ["There. That's one less thing to carry."],
                    "diretso": ["Saved. Out of your head."]},
        "tagalog": {"default": ["Na-save. Isang bagay na ang lumabas sa isip mo."],
                    "malambing": ["Ayan. Isa nang mas kaunti ang bubuhatin mo."],
                    "diretso": ["Na-save. Labas na sa isip."]},
        "both": {"default": ["Saved. Isang bagay na ang lumabas sa isip mo."],
                 "malambing": ["Ayan. Isang less na bubuhatin mo."],
                 "diretso": ["Saved. Labas na sa isip."]},
    },
    # skip (action = None)
    ("overwhelmed", "skip", None): {
        "english": {"default": ["Okay. Just breathe for now."],
                    "malambing": ["That's okay. Let's just breathe for a bit."],
                    "diretso": ["Okay. Breathe first."]},
        "tagalog": {"default": ["Sige. Hinga muna ngayon."],
                    "malambing": ["Okay lang 'yan. Hinga muna tayo sandali."],
                    "diretso": ["Sige. Hinga muna."]},
        "both": {"default": ["Okay. Breathe muna for now."],
                 "malambing": ["Okay lang. Breathe muna tayo saglit."],
                 "diretso": ["Okay. Breathe muna."]},
    },
    ("work_tired", "skip", None): {
        "english": {"default": ["Okay. Then just rest tonight, that's enough."],
                    "malambing": ["That's okay. Just rest, you've done enough today."],
                    "diretso": ["Okay. Just rest."]},
        "tagalog": {"default": ["Sige. Magpahinga ka na lang ngayong gabi, sapat na 'yan."],
                    "malambing": ["Okay lang. Magpahinga ka na, sapat na ang nagawa mo ngayon."],
                    "diretso": ["Sige. Pahinga na lang."]},
        "both": {"default": ["Sige. Rest ka na lang tonight, enough na 'yan."],
                 "malambing": ["Okay lang. Rest ka na, enough na ang nagawa mo today."],
                 "diretso": ["Okay. Rest na lang."]},
    },
    ("self_doubt", "skip", None): {
        "english": {"default": ["That's okay. You're still more capable than you feel."],
                    "malambing": ["Okay. Just remember, you're more capable than you feel."],
                    "diretso": ["Okay. You're still capable."]},
        "tagalog": {"default": ["Okay lang. Mas kaya mo pa rin kaysa sa nararamdaman mo."],
                    "malambing": ["Sige. Tandaan mo lang, mas kaya mo kaysa sa nararamdaman mo."],
                    "diretso": ["Sige. Kaya mo pa rin."]},
        "both": {"default": ["Okay lang. Mas kaya mo pa rin than you feel."],
                 "malambing": ["Sige. Remember lang, mas kaya mo than you feel."],
                 "diretso": ["Okay. Kaya mo pa rin."]},
    },
    ("comeback", "skip", None): {
        "english": {"default": ["No problem. The comeback is still on, reminder or not."],
                    "malambing": ["Okay! I'm still rooting for your comeback."],
                    "diretso": ["Okay. Comeback still on."]},
        "tagalog": {"default": ["Walang problema. Tuloy pa rin ang pagbabalik mo."],
                    "malambing": ["Sige! Ako pa rin ang number one fan ng pagbabalik mo."],
                    "diretso": ["Sige. Tuloy pa rin."]},
        "both": {"default": ["No problem. Tuloy pa rin ang comeback mo."],
                 "malambing": ["Okay! Ako pa rin number one fan ng comeback mo."],
                 "diretso": ["Okay. Tuloy pa rin."]},
    },
    ("procrastination", "skip", None): {
        "english": {"default": ["Okay. When to start is still your call."],
                    "malambing": ["That's fine. Start when it feels right, okay?"],
                    "diretso": ["Okay. Your call."]},
        "tagalog": {"default": ["Sige. Ikaw pa rin ang magpapasya kung kailan magsisimula."],
                    "malambing": ["Okay lang. Magsimula ka kapag handa ka na, ha?"],
                    "diretso": ["Sige. Ikaw ang bahala."]},
        "both": {"default": ["Okay. Ikaw pa rin bahala kung kailan mag-start."],
                 "malambing": ["Okay lang. Start ka pag ready ka na, ha?"],
                 "diretso": ["Okay. Ikaw bahala."]},
    },
}