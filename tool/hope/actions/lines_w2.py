"""ZoeHope H4a — action lines ng Wave 2 (sinulat nang kamay).

Dinadagdag ng gen_wave2_actions.py sa actions/lines.py (sa takbo lang na iyon,
hindi binabago ang Wave 1):
  ITEM["note"], DONE["note"]  — bagong action: note card (pros / cons, "isulat muna")
  EXTRA[(topic, step, action)] — dagdag na linya para sa Wave 2 topics
STEPS["prep"]                  — 3-step na paghahanda para bukas (big_day_tomorrow)
TITLES                         — title.reminder.<topic> + title.note.<topic>

Pareho ng patakaran ng lines.py: walang emoji sa cores (💜 ng malambing ay
galing sa generator), walang biro, walang catchphrase. Walang {item} sa item /
skip. Sa note: ang card ay may pamagat (title.note.<topic>) at listahan sa
loob — ang linya ni Zoe ay hindi nagsasabi kung alin ang piliin.
"""

# ───────────────────────── note (bagong action) ─────────────────────────
ITEM = {
    "note": {
        "english": {
            "default": [
                "What's the choice you're stuck on?",
                "What should I write at the top of the note?",
                "Tell me the decision in a few words.",
                "What are we writing down?",
            ],
            "malambing": [
                "What's the thing you keep going back and forth on?",
                "Tell me what's on your mind, and I'll put it on paper for you.",
                "What should we write down together?",
            ],
            "diretso": [
                "What's the decision?",
                "Note title?",
                "What are we writing?",
            ],
        },
        "tagalog": {
            "default": [
                "Ano 'yung pagpipilian na pinag-iisipan mo?",
                "Ano ang isusulat ko sa itaas ng note?",
                "Sabihin mo ang desisyon sa ilang salita.",
                "Ano 'yung isusulat natin?",
            ],
            "malambing": [
                "Ano 'yung paulit-ulit mong iniisip?",
                "Sabihin mo kung ano'ng nasa isip mo, isusulat ko para sa'yo.",
                "Ano ang isusulat natin nang magkasama?",
            ],
            "diretso": [
                "Ano ang desisyon?",
                "Pamagat ng note?",
                "Ano ang isusulat?",
            ],
        },
        "both": {
            "default": [
                "Ano 'yung choice na pinag-iisipan mo?",
                "Ano ilalagay ko sa title ng note?",
                "Sabihin mo 'yung decision in a few words.",
                "Ano 'yung isusulat natin?",
            ],
            "malambing": [
                "Ano 'yung paulit-ulit mong iniisip?",
                "Sabihin mo lang, isusulat ko for you.",
                "Ano isusulat natin together?",
            ],
            "diretso": [
                "Ano ang decision?",
                "Title ng note?",
                "Ano isusulat?",
            ],
        },
    },
}

DONE = {
    "note": {
        "english": {
            "default": [
                "Saved. It's in your notes, ready when you are.",
                "Done. Your note on {item} is saved.",
                "It's written down now, so your head can rest a little.",
                "Saved. Seeing it on paper often makes it clearer.",
            ],
            "malambing": [
                "All saved. It's out of your head and on paper now.",
                "There. Your note on {item} is safe.",
                "Done. You can look at it again with fresh eyes later.",
            ],
            "diretso": [
                "Saved to notes.",
                "Note on {item} saved.",
                "Done. It's in notes.",
            ],
        },
        "tagalog": {
            "default": [
                "Na-save na. Nasa notes mo na, buksan mo kapag handa ka.",
                "Ayan, naka-save na ang note mo tungkol sa {item}.",
                "Nakasulat na, kaya makakapagpahinga na nang konti ang isip mo.",
                "Na-save na. Kadalasan, mas malinaw kapag nakasulat.",
            ],
            "malambing": [
                "Naka-save na lahat. Nasa papel na, wala na sa isip mo lang.",
                "Ayan. Ligtas na ang note mo tungkol sa {item}.",
                "Tapos. Pwede mo itong balikan mamaya nang may bagong tingin.",
            ],
            "diretso": [
                "Na-save sa notes.",
                "Naka-save ang note sa {item}.",
                "Ayos. Nasa notes na.",
            ],
        },
        "both": {
            "default": [
                "Saved na. Nasa notes mo na, open mo pag ready ka.",
                "Ayan, saved na ang note mo about {item}.",
                "Nakasulat na, kaya makakapag-rest na nang konti ang isip mo.",
                "Saved na. Usually mas clear pag nakasulat.",
            ],
            "malambing": [
                "Saved na lahat. Nasa paper na, wala na sa isip mo lang.",
                "Ayan. Safe na ang note mo about {item}.",
                "Done. Pwede mo siyang balikan later with fresh eyes.",
            ],
            "diretso": [
                "Saved sa notes.",
                "Saved ang note sa {item}.",
                "Done. Nasa notes na.",
            ],
        },
    },
}

# ───────────────────────── Dagdag bawat topic ─────────────────────────
# (topic, step, action) → {lang: {style: [linya]}}
EXTRA = {
    # ── focus_study ──
    ("focus_study", "item", "task"): {
        "english": {"default": ["Which subject are we focusing on first?"],
                    "malambing": ["Which subject should we give our attention to first?"],
                    "diretso": ["Which subject?"]},
        "tagalog": {"default": ["Aling subject ang uunahin natin?"],
                    "malambing": ["Aling aralin ang bibigyan natin ng pansin muna?"],
                    "diretso": ["Aling subject?"]},
        "both": {"default": ["Aling subject ang uunahin natin?"],
                 "malambing": ["Aling subject ang bibigyan natin ng focus muna?"],
                 "diretso": ["Which subject?"]},
    },
    ("focus_study", "item", "steps"): {
        "english": {"default": ["What are you studying? I'll make it three short rounds."],
                    "malambing": ["Tell me the lesson, and we'll make it bite-sized."],
                    "diretso": ["What lesson?"]},
        "tagalog": {"default": ["Ano'ng inaaral mo? Gagawin kong tatlong maikling bahagi."],
                    "malambing": ["Sabihin mo ang aralin, hahatiin natin nang pakonti-konti."],
                    "diretso": ["Anong aralin?"]},
        "both": {"default": ["Ano'ng sinusubukan mong i-study? Gagawin kong three short parts."],
                 "malambing": ["Sabihin mo 'yung lesson, gagawin nating bite-sized."],
                 "diretso": ["Anong lesson?"]},
    },
    ("focus_study", "done", "break"): {
        "english": {"default": ["Break set. Study until then, and only until then."],
                    "malambing": ["Your break is waiting for you. Focus a little until then."],
                    "diretso": ["Break set. Focus till then."]},
        "tagalog": {"default": ["Naka-set na ang break. Mag-aral hanggang doon, hanggang doon lang."],
                    "malambing": ["Naghihintay na ang break mo. Konting focus hanggang doon."],
                    "diretso": ["May break na. Focus hanggang doon."]},
        "both": {"default": ["Set na ang break. Study hanggang doon, 'yun lang."],
                 "malambing": ["Naghihintay na ang break mo. Konting focus hanggang doon."],
                 "diretso": ["Break set. Focus hanggang doon."]},
    },
    ("focus_study", "skip", None): {
        "english": {"default": ["That's fine. Sometimes the best study tip is a short rest."],
                    "malambing": ["Okay. Your brain is working hard, even when it wanders."],
                    "diretso": ["Okay. Study your way."]},
        "tagalog": {"default": ["Ayos lang. Minsan, maikling pahinga ang pinakamagandang tip sa pag-aaral."],
                    "malambing": ["Sige. Nagsisikap ang isip mo, kahit naglalakbay ito minsan."],
                    "diretso": ["Sige. Sa paraan mo."]},
        "both": {"default": ["Ayos lang. Minsan, short rest ang best study tip."],
                 "malambing": ["Sige. Nag-e-effort ang utak mo, kahit lumilipad minsan."],
                 "diretso": ["Okay. Your way lang."]},
    },
    # ── sleep_habits ──
    ("sleep_habits", "done", "rest"): {
        "english": {"default": ["Set. When it rings, that's your cue to start winding down."],
                    "malambing": ["Set. When it rings, be gentle with yourself and slow down."],
                    "diretso": ["Set. Wind down when it rings."]},
        "tagalog": {"default": ["Naka-set na. Pagtunog, senyales na 'yon para magpahinga na."],
                    "malambing": ["Naka-set na. Pagtunog, dahan-dahan ka na, ha."],
                    "diretso": ["Set na. Pahinga pagtunog."]},
        "both": {"default": ["Set na. Pag tumunog, cue mo na 'yon para mag-wind down."],
                 "malambing": ["Set na. Pag tumunog, dahan-dahan ka na, ha."],
                 "diretso": ["Set na. Wind down pag tumunog."]},
    },
    ("sleep_habits", "done", "reminder"): {
        "english": {"default": ["Saved. I'll nudge you before it gets too late."],
                    "malambing": ["Saved. I'll gently remind you to put the day away."],
                    "diretso": ["Saved. I'll nudge you."]},
        "tagalog": {"default": ["Na-save na. Paalalahanan kita bago gumabi nang husto."],
                    "malambing": ["Na-save na. Dahan-dahan kitang paalalahanan na ligpitin ang araw."],
                    "diretso": ["Na-save. Paalalahanan kita."]},
        "both": {"default": ["Saved na. I-nudge kita bago masyadong gumabi."],
                 "malambing": ["Saved na. I-remind kita gently na ligpitin na ang araw."],
                 "diretso": ["Saved. I-nudge kita."]},
    },
    ("sleep_habits", "skip", None): {
        "english": {"default": ["Okay. Rest will come. One calm night at a time."],
                    "malambing": ["That's okay. Be gentle with yourself tonight."],
                    "diretso": ["Okay. Rest when you can."]},
        "tagalog": {"default": ["Sige. Darating din ang pahinga. Isang kalmadong gabi muna."],
                    "malambing": ["Okay lang. Dahan-dahan sa sarili ngayong gabi."],
                    "diretso": ["Sige. Pahinga kapag kaya."]},
        "both": {"default": ["Sige. Darating din ang rest. Isang calm na gabi muna."],
                 "malambing": ["Okay lang. Be gentle sa sarili tonight."],
                 "diretso": ["Okay. Rest pag kaya."]},
    },
    # ── decision ──
    ("decision", "item", "reminder"): {
        "english": {"default": ["What should I remind you to think about?"],
                    "malambing": ["What would you like to come back to when you're calmer?"],
                    "diretso": ["Think about what?"]},
        "tagalog": {"default": ["Ano'ng ipapaalala kong pag-isipan mo?"],
                    "malambing": ["Ano'ng gusto mong balikan kapag mas kalmado ka na?"],
                    "diretso": ["Pag-isipan ang ano?"]},
        "both": {"default": ["Ano'ng ire-remind ko na pag-isipan mo?"],
                 "malambing": ["Ano'ng gusto mong balikan pag mas calm ka na?"],
                 "diretso": ["Pag-isipan ang ano?"]},
    },
    ("decision", "done", "reminder"): {
        "english": {"default": ["Saved. You don't have to decide tonight."],
                    "malambing": ["Saved. Give yourself time. The answer can wait a little."],
                    "diretso": ["Saved. Decide later."]},
        "tagalog": {"default": ["Na-save na. Hindi mo kailangang magdesisyon ngayong gabi."],
                    "malambing": ["Na-save na. Bigyan mo ng oras ang sarili mo. Makakapaghintay ang sagot."],
                    "diretso": ["Na-save. Mamaya na magdesisyon."]},
        "both": {"default": ["Saved na. Di mo kailangang mag-decide tonight."],
                 "malambing": ["Saved na. Bigyan mo ng time ang sarili mo. Makakapaghintay ang sagot."],
                 "diretso": ["Saved. Decide later na."]},
    },
    ("decision", "skip", None): {
        "english": {"default": ["Okay. It's your call, and you can take your time."],
                    "malambing": ["That's okay. Whatever you choose, I'm on your side."],
                    "diretso": ["Okay. Your call."]},
        "tagalog": {"default": ["Sige. Ikaw ang bahala, at pwede kang maglaan ng oras."],
                    "malambing": ["Okay lang. Anuman ang piliin mo, kakampi mo ako."],
                    "diretso": ["Sige. Ikaw ang bahala."]},
        "both": {"default": ["Sige. Ikaw bahala, at pwede kang mag-take ng time."],
                 "malambing": ["Okay lang. Kahit ano piliin mo, kakampi mo ako."],
                 "diretso": ["Okay. Ikaw bahala."]},
    },
    # ── motivation_low ──
    ("motivation_low", "item", "task"): {
        "english": {"default": ["What's one small thing you could do today?"],
                    "malambing": ["What's the gentlest little thing we can start with?"],
                    "diretso": ["One small thing?"]},
        "tagalog": {"default": ["Ano 'yung isang maliit na bagay na kaya mo ngayon?"],
                    "malambing": ["Ano 'yung pinakamagaan na pwede nating simulan?"],
                    "diretso": ["Isang maliit na bagay?"]},
        "both": {"default": ["Ano 'yung isang small thing na kaya mo today?"],
                 "malambing": ["Ano 'yung pinaka-light na pwede nating i-start?"],
                 "diretso": ["One small thing?"]},
    },
    ("motivation_low", "done", "task"): {
        "english": {"default": ["Saved. Small is perfect for days like this."],
                    "malambing": ["Saved. Even one small thing counts today."],
                    "diretso": ["Saved. Small counts."]},
        "tagalog": {"default": ["Na-save na. Sakto ang maliit sa ganitong araw."],
                    "malambing": ["Na-save na. Bilang ang kahit isang maliit na bagay ngayon."],
                    "diretso": ["Na-save. Bilang ang maliit."]},
        "both": {"default": ["Saved na. Perfect ang small sa ganitong araw."],
                 "malambing": ["Saved na. Counted kahit isang small thing today."],
                 "diretso": ["Saved. Counted ang small."]},
    },
    ("motivation_low", "skip", None): {
        "english": {"default": ["That's okay. Some days are for going slow."],
                    "malambing": ["Okay. Rest is not giving up. I'm still here."],
                    "diretso": ["Okay. Slow is fine."]},
        "tagalog": {"default": ["Okay lang. May mga araw talaga na para sa mabagal."],
                    "malambing": ["Sige. Hindi pagsuko ang magpahinga. Nandito pa rin ako."],
                    "diretso": ["Sige. Okay ang mabagal."]},
        "both": {"default": ["Okay lang. May days talaga na para sa slow."],
                 "malambing": ["Sige. Hindi giving up ang mag-rest. Nandito pa rin ako."],
                 "diretso": ["Okay. Fine ang slow."]},
    },
    # ── big_day_tomorrow ──
    ("big_day_tomorrow", "item", "steps"): {
        "english": {"default": ["What's happening tomorrow? I'll make a short prep list."],
                    "malambing": ["Tell me about tomorrow, and we'll get you ready together."],
                    "diretso": ["What's tomorrow?"]},
        "tagalog": {"default": ["Ano'ng meron bukas? Gagawa ako ng maikling listahan ng paghahanda."],
                    "malambing": ["Ikwento mo ang bukas, ihahanda natin nang magkasama."],
                    "diretso": ["Ano'ng meron bukas?"]},
        "both": {"default": ["Ano'ng meron bukas? Gagawa ako ng short prep list."],
                 "malambing": ["Kwento mo 'yung bukas, ire-ready natin together."],
                 "diretso": ["Ano'ng meron bukas?"]},
    },
    ("big_day_tomorrow", "item", "reminder"): {
        "english": {"default": ["What's the big thing tomorrow? I'll set the reminder."],
                    "malambing": ["What's tomorrow's big moment? I'll make sure you're ready."],
                    "diretso": ["What's tomorrow?"]},
        "tagalog": {"default": ["Ano 'yung malaki bukas? Ako na ang magse-set ng paalala."],
                    "malambing": ["Ano 'yung mahalagang sandali bukas? Sisiguraduhin kong handa ka."],
                    "diretso": ["Ano 'yung bukas?"]},
        "both": {"default": ["Ano 'yung big thing bukas? Ako na mag-set ng reminder."],
                 "malambing": ["Ano 'yung big moment bukas? Sisiguraduhin kong ready ka."],
                 "diretso": ["Ano 'yung bukas?"]},
    },
    ("big_day_tomorrow", "done", "steps"): {
        "english": {"default": ["Prep list saved. Do these tonight, then rest."],
                    "malambing": ["All set. Get ready a little, then give yourself a good rest."],
                    "diretso": ["Prep saved. Then rest."]},
        "tagalog": {"default": ["Naka-save na ang paghahanda. Gawin ngayong gabi, tapos pahinga."],
                    "malambing": ["Ayos na. Konting paghahanda, tapos magpahinga ka nang maayos."],
                    "diretso": ["Prep saved. Tapos pahinga."]},
        "both": {"default": ["Saved na ang prep list. Gawin tonight, tapos rest."],
                 "malambing": ["All set. Konting prep, tapos good rest ka, ha."],
                 "diretso": ["Prep saved. Then rest."]},
    },
    ("big_day_tomorrow", "done", "reminder"): {
        "english": {"default": ["Set. Tomorrow you'll have one less thing to remember."],
                    "malambing": ["Set. I'll be there in the morning, cheering for you."],
                    "diretso": ["Set. One less thing."]},
        "tagalog": {"default": ["Naka-set na. Bukas, isang bagay na mas kaunti ang aalalahanin mo."],
                    "malambing": ["Naka-set na. Nandiyan ako sa umaga, nagche-cheer para sa'yo."],
                    "diretso": ["Set na. Isang mas kaunti."]},
        "both": {"default": ["Set na. Bukas, isang less na kailangan mong tandaan."],
                 "malambing": ["Set na. Nandiyan ako sa umaga, cheering for you."],
                 "diretso": ["Set na. One less thing."]},
    },
    ("big_day_tomorrow", "skip", None): {
        "english": {"default": ["Okay. You know yourself best. You'll do great."],
                    "malambing": ["That's okay. I'm cheering for you either way."],
                    "diretso": ["Okay. You've got this."]},
        "tagalog": {"default": ["Sige. Ikaw ang pinakakilala sa sarili mo. Kaya mo 'yan."],
                    "malambing": ["Okay lang. Nagche-cheer pa rin ako para sa'yo."],
                    "diretso": ["Sige. Kaya mo 'yan."]},
        "both": {"default": ["Sige. Ikaw ang pinaka-kilala sa sarili mo. Kaya mo 'yan."],
                 "malambing": ["Okay lang. Cheering pa rin ako for you."],
                 "diretso": ["Okay. Kaya mo 'yan."]},
    },
    # ── diretso done (dagdag para ≥ 4 variants) ──
    ("focus_study", "done", "task"): {
        "english": {"diretso": ["Saved. One subject at a time."]},
        "tagalog": {"diretso": ["Na-save. Isang subject muna."]},
        "both": {"diretso": ["Saved. One subject muna."]},
    },
    ("focus_study", "done", "steps"): {
        "english": {"diretso": ["Three study rounds saved."]},
        "tagalog": {"diretso": ["Tatlong round ng aral, na-save."]},
        "both": {"diretso": ["Three study rounds, saved."]},
    },
    ("decision", "done", "note"): {
        "english": {"diretso": ["Written down. Decide later."]},
        "tagalog": {"diretso": ["Nakasulat na. Mamaya na magpasya."]},
        "both": {"diretso": ["Nakasulat na. Decide later."]},
    },
    ("motivation_low", "done", "reminder"): {
        "english": {"diretso": ["Set. Five minutes, later."]},
        "tagalog": {"diretso": ["Set na. Limang minuto mamaya."]},
        "both": {"diretso": ["Set na. Five minutes later."]},
    },
    ("motivation_low", "done", "steps"): {
        "english": {"diretso": ["Saved. Step one only."]},
        "tagalog": {"diretso": ["Na-save. Unang hakbang lang."]},
        "both": {"diretso": ["Saved. Step one lang."]},
    },
    ("big_day_tomorrow", "done", "rest"): {
        "english": {"diretso": ["Set. Rest beats cramming."]},
        "tagalog": {"diretso": ["Set na. Pahinga muna."]},
        "both": {"diretso": ["Set na. Rest muna."]},
    },
}

# ───────────────────────── steps.prep ─────────────────────────
# Paghahanda para bukas (interview, exam, presentation, unang araw…).
STEPS = {
    "prep": {
        "english": (
            ["Lay out your clothes", "Pack your bag now", "Check the time and place"],
            ["Review your key points once", "Charge your phone", "Set two alarms"],
            ["Sleep a little earlier", "Put everything by the door", "Plan when to leave"],
        ),
        "tagalog": (
            ["Ihanda ang damit mo", "Iayos na ang bag mo", "Alamin ang oras at lugar"],
            ["Balikan ang mga punto nang isang beses", "I-charge ang phone mo", "Mag-set ng dalawang alarm"],
            ["Matulog nang mas maaga", "Ilagay lahat malapit sa pinto", "Planuhin kung kailan aalis"],
        ),
        "both": (
            ["I-ready ang damit mo", "I-pack na ang bag mo", "I-check ang oras at lugar"],
            ["I-review ang key points once", "I-charge ang phone mo", "Mag-set ng two alarms"],
            ["Matulog nang mas maaga", "Ilagay lahat malapit sa pinto", "I-plan kung kailan aalis"],
        ),
    },
}

# ───────────────────────── Mga pamagat ─────────────────────────
TITLES = {
    "title.reminder.sleep_habits": {
        "english": ["Start winding down 🌙", "Phone down soon", "Screens off soon", "Get ready for bed", "Slow down for tonight"],
        "tagalog": ["Magpahinga na 🌙", "Bitawan na ang phone", "Patayin na ang screen maya-maya", "Maghanda nang matulog",
                    "Dahan-dahan na ngayong gabi"],
        "both": ["Wind down na 🌙", "Phone down na soon", "Screens off na maya-maya", "Ready na for bed",
                 "Slow down na tonight"],
    },
    "title.reminder.decision": {
        "english": ["Think about: {item}", "Revisit: {item}", "Fresh look: {item}", "Decide later: {item}", "Pros and cons: {item}"],
        "tagalog": ["Pag-isipan: {item}", "Balikan: {item}", "Bagong tingin: {item}", "Mamaya na: {item}",
                    "Mabuti at hindi: {item}"],
        "both": ["Pag-isipan: {item}", "Balikan: {item}", "Fresh look: {item}", "Decide later: {item}",
                 "Pros at cons: {item}"],
    },
    "title.reminder.motivation_low": {
        "english": ["Tiny step: {item}", "Just a little: {item}", "Five minutes: {item}", "Small start: {item}", "Gentle start: {item}"],
        "tagalog": ["Maliit na hakbang: {item}", "Konti lang: {item}", "Limang minuto: {item}", "Simula lang: {item}",
                    "Dahan-dahan: {item}"],
        "both": ["Tiny step: {item}", "Konti lang: {item}", "5 mins lang: {item}", "Small start: {item}",
                 "Dahan-dahan: {item}"],
    },
    "title.reminder.big_day_tomorrow": {
        "english": ["Today: {item} ✨", "Big day: {item}", "You're ready: {item}", "Go time: {item}", "{item}, you've got this"],
        "tagalog": ["Ngayon: {item} ✨", "Malaking araw: {item}", "Handa ka: {item}", "Oras na: {item}", "{item}, kaya mo 'to"],
        "both": ["Today: {item} ✨", "Big day: {item}", "Ready ka: {item}", "Go time: {item}", "{item}, kaya mo 'to"],
    },
    "title.note.decision": {
        "english": ["Pros and cons: {item}", "Thinking about: {item}", "Choices: {item}", "My options: {item}", "Weighing: {item}"],
        "tagalog": ["Mabuti at hindi: {item}", "Pinag-iisipan: {item}", "Mga pagpipilian: {item}", "Mga opsyon ko: {item}",
                    "Tinitimbang: {item}"],
        "both": ["Pros at cons: {item}", "Pinag-iisipan: {item}", "Choices: {item}", "Options ko: {item}",
                 "Tinitimbang: {item}"],
    },
}