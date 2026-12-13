"""ZoeHope H4d — Daily companion, batch C: ESPESYAL NA ARAW, PANAHON, AGENDA.

holiday ({item}) · christmas_season · christmas · new_years_eve · new_year ·
holy_week · undas · rainy_day · hot_day · agenda ({item}) · agenda_empty ·
agenda_done

  • holiday: {item} = pangalan ng holiday sa wika ng user (built-in na listahan
    sa H4d-2 — Araw ng Kagitingan, Labor Day, Independence Day, National
    Heroes Day, Bonifacio Day, Rizal Day…).
  • holy_week / undas: tahimik — walang biro, 💜 / 🌙 lang (check_hope).
  • rainy_day / hot_day: kapag SINABI lang ng user ("umuulan", "ang init") —
    offline si Zoe, walang weather API. May `phrases` (para sa SmallTalkRules
    tests sa H4d-2).
  • agenda: {item} = "3 reminders at 2 tasks" (ginagawa ng code); kasunod ng
    daily line sa umaga hanggang hapon (H4d-2).
"""

KINDS = {
    # ───────────────────────── holiday ({item}) ─────────────────────────
    "holiday": {
        "fam": "cheer", "tone": "neutral", "mood": "happy",
        "when": "PH holiday (built-in na listahan), 5:00–23:59",
        "user": {"english": "Hi Zoe", "tagalog": "Uy Zoe", "both": "Hi Zoe"},
        "lines": {
            "english": {
                "default": [
                    "It's {item} today! Day off, or work as usual?",
                    "Happy {item}! I hope you get some rest today.",
                    "{item} today. If you're off, enjoy it. If you're working, I've got your reminders.",
                    "Holiday today: {item}! Any plans, or a quiet day?",
                    "It's {item}. A good day to slow down a little. ✨",
                ],
                "malambing": [
                    "Happy {item}, {name}! I hope today is restful.",
                    "It's {item}! Enjoy the break if you have one.",
                    "{item} today. Take it easy, okay?",
                    "It's {item}! Spend it on something that makes you smile.",
                ],
                "diretso": [
                    "{item} today. Day off?",
                    "Holiday: {item}.",
                    "{item}. Rest if you can.",
                    "{item} today. Any plans?",
                    "Enjoy {item}.",
                    "Working on {item}? I've got your reminders.",
                    "{item}. Enjoy the day off.",
                ],
            },
            "tagalog": {
                "default": [
                    "{item} ngayon! Walang pasok ka ba, o tuloy ang trabaho?",
                    "Happy {item}! Sana makapagpahinga ka ngayon.",
                    "{item} ngayon. Kung walang pasok, enjoy-in mo. Kung may trabaho, ako na sa mga paalala mo.",
                    "Holiday ngayon: {item}! May lakad ka ba, o tahimik lang?",
                    "{item} ngayon. Magandang araw para bumagal nang konti. ✨",
                ],
                "malambing": [
                    "Happy {item}, {name}! Sana mapahinga ka ngayong araw.",
                    "{item} ngayon! Enjoy-in mo ang pahinga kung meron.",
                    "{item} ngayon. Dahan-dahan lang, ha?",
                    "{item} na! Gawin mo 'yung nakakapagpangiti sa'yo.",
                ],
                "diretso": [
                    "{item} ngayon. Walang pasok?",
                    "Holiday: {item}.",
                    "{item}. Pahinga kung kaya.",
                    "{item} ngayon. May lakad?",
                    "Enjoy-in ang {item}.",
                    "May trabaho kahit {item}? Ako sa mga paalala mo.",
                    "{item}. Enjoy-in ang day off.",
                ],
            },
            "both": {
                "default": [
                    "{item} today! Walang pasok ka ba, o work as usual?",
                    "Happy {item}! Sana makapag-rest ka today.",
                    "{item} today. Kung day off mo, enjoy mo. Kung may work, ako na bahala sa reminders mo.",
                    "Holiday today: {item}! May lakad ka ba, o chill lang?",
                    "{item} today. Good day para mag-slow down nang konti. ✨",
                ],
                "malambing": [
                    "Happy {item}, {name}! Sana restful ang day mo.",
                    "{item} na! Enjoy mo ang break kung meron.",
                    "{item} today. Take it easy, ha?",
                    "{item} na! Gawin mo 'yung nagpapa-smile sa'yo.",
                ],
                "diretso": [
                    "{item} today. Day off?",
                    "Holiday: {item}.",
                    "{item}. Rest kung kaya.",
                    "{item} today. May lakad?",
                    "Enjoy ang {item}.",
                    "May work kahit {item}? Ako na sa reminders mo.",
                    "{item}. Enjoy ang day off.",
                ],
            },
        },
    },

    # ───────────────────────── christmas_season (Dis 1–23) ─────────────────────────
    "christmas_season": {
        "fam": "cheer", "tone": "neutral", "mood": "happy",
        "when": "Disyembre 1–23 (kapag walang mas espesyal), 5:00–20:59",
        "user": {"english": "Hi Zoe", "tagalog": "Uy Zoe", "both": "Hi Zoe"},
        "lines": {
            "english": {
                "default": [
                    "It's the Christmas season! Busy month. Want help keeping track of parties and gifts?",
                    "December mode! Lots of events, lots of traffic. Let's keep your list tidy. ✨",
                    "Christmas is coming! Any gifts or plans you want me to remember?",
                    "The holiday rush is real. Let's take your list one day at a time.",
                    ("corny_hugot", "Christmas season! December somehow has more parties than days."),
                ],
                "malambing": [
                    "It's December, {name}! I hope this season is kind to you.",
                    "Christmas season's here! Don't forget to rest between all the busy days.",
                    "So many plans this month! I'm here to help you keep them all.",
                    "December already! Take care of yourself in the holiday rush.",
                ],
                "diretso": [
                    "December. Busy month. Track your plans?",
                    "Christmas season. Gifts on the list?",
                    "Holiday rush. One day at a time.",
                    "December. Any events to remember?",
                    "Busy month. Rest in between.",
                    "Gifts to buy? Add them.",
                    "Parties coming. Track them?",
                ],
            },
            "tagalog": {
                "default": [
                    "Christmas season na! Busy ang buwan. Gusto mo ng tulong sa mga party at regalo?",
                    "December mode! Maraming lakad, maraming traffic. Ayusin natin ang listahan mo. ✨",
                    "Malapit na ang Pasko! May regalo o plano ka bang gustong ipaalala ko?",
                    "Totoo ang holiday rush. Isa-isang araw lang tayo sa listahan mo.",
                    ("corny_hugot", "Christmas season na! Parang mas marami pa ang party kaysa sa araw ng Disyembre."),
                ],
                "malambing": [
                    "Disyembre na, {name}! Sana mabait sa'yo ang season na 'to.",
                    "Christmas season na! Huwag kalimutang magpahinga sa gitna ng mga busy na araw.",
                    "Ang daming plano ngayong buwan! Nandito ako para tulungan kang tandaan lahat.",
                    "Disyembre na agad! Alagaan mo ang sarili mo sa holiday rush.",
                ],
                "diretso": [
                    "Disyembre. Busy na buwan. Itala ang plano?",
                    "Christmas season. May regalo sa listahan?",
                    "Holiday rush. Isa-isang araw.",
                    "Disyembre. May event na tatandaan?",
                    "Busy na buwan. Pahinga sa gitna.",
                    "May bibilhing regalo? Ilista natin.",
                    "Maraming party. Itala natin?",
                ],
            },
            "both": {
                "default": [
                    "Christmas season na! Busy month. Gusto mo ng help sa parties at gifts?",
                    "December mode! Daming lakad, daming traffic. Ayusin natin ang list mo. ✨",
                    "Malapit na ang Pasko! May gifts o plans ka bang gusto mong i-remind ko?",
                    "Real ang holiday rush. One day at a time lang tayo sa list mo.",
                    ("corny_hugot", "Christmas season na! Parang mas marami pa ang parties kaysa sa days ng December."),
                ],
                "malambing": [
                    "December na, {name}! Sana kind sa'yo ang season na 'to.",
                    "Christmas season na! Huwag kalimutang mag-rest between busy days.",
                    "Ang daming plans this month! Nandito ako para tulungan kang i-remember lahat.",
                    "December na agad! Alagaan mo ang sarili mo sa holiday rush.",
                ],
                "diretso": [
                    "December. Busy month. I-track ang plans?",
                    "Christmas season. May gifts sa list?",
                    "Holiday rush. One day at a time.",
                    "December. May event na ire-remind?",
                    "Busy month. Rest in between.",
                    "May gifts na bibilhin? Add natin.",
                    "Daming parties. I-track natin?",
                ],
            },
        },
    },

    # ───────────────────────── christmas (Dis 24–25) ─────────────────────────
    "christmas": {
        "fam": "cheer", "tone": "neutral", "mood": "happy",
        "when": "Disyembre 24–25 (pati 0:00–4:59 ng Dis 25, Noche Buena)",
        "user": {"english": "Merry Christmas, Zoe!", "tagalog": "Maligayang Pasko, Zoe!",
                 "both": "Merry Christmas, Zoe!"},
        "lines": {
            "english": {
                "default": [
                    "Merry Christmas! 🎉 I hope today is full of good food and good company.",
                    "It's Christmas! Take a break from the list today. It'll wait.",
                    "Merry Christmas! Any gifts left to wrap, or are you all set?",
                    ("corny_hugot", "Christmas is here! Even reminders take today off. Well, except me."),
                    "Merry Christmas! Rest, eat, and enjoy the day. ✨",
                ],
                "malambing": [
                    "Merry Christmas, {name}! I'm so glad you're here. 💜",
                    "Merry Christmas! I hope today feels warm and easy.",
                    "It's Christmas! Enjoy every little moment today.",
                    "Merry Christmas! Thank you for letting me help you this year.",
                ],
                "diretso": [
                    "Merry Christmas! Rest today.",
                    "Christmas. The list can wait.",
                    "Merry Christmas. Enjoy today.",
                    "Christmas. Anything left to prep?",
                    "Rest. Eat. Enjoy.",
                    "No tasks today, if you can.",
                ],
            },
            "tagalog": {
                "default": [
                    "Maligayang Pasko! 🎉 Sana puno ng masarap na pagkain at masayang kwentuhan ang araw mo.",
                    "Pasko na! Pahinga muna sa listahan ngayon. Maghihintay 'yan.",
                    "Maligayang Pasko! May regalo pang ibabalot, o ready ka na?",
                    ("corny_hugot", "Pasko na! Pati paalala, day off ngayon. Maliban sa akin."),
                    "Merry Christmas! Pahinga, kain, at enjoy-in ang araw. ✨",
                ],
                "malambing": [
                    "Maligayang Pasko, {name}! Masaya akong nandito ka. 💜",
                    "Merry Christmas! Sana magaan at masaya ang araw mo.",
                    "Pasko na! Namnamin mo ang bawat maliit na sandali ngayon.",
                    "Maligayang Pasko! Salamat sa pagpapatulong mo sa akin ngayong taon.",
                ],
                "diretso": [
                    "Maligayang Pasko! Pahinga ngayon.",
                    "Pasko. Makakapaghintay ang listahan.",
                    "Merry Christmas. Enjoy ngayon.",
                    "Pasko. May ihahanda pa?",
                    "Pahinga. Kain. Enjoy.",
                    "Walang gawain ngayon, kung kaya.",
                ],
            },
            "both": {
                "default": [
                    "Merry Christmas! 🎉 Sana full ng masarap na food at good company ang day mo.",
                    "Pasko na! Break muna sa list today. Maghihintay 'yan.",
                    "Merry Christmas! May gifts pang ira-wrap, o ready ka na?",
                    ("corny_hugot", "Pasko na! Pati reminders, day off today. Except ako."),
                    "Merry Christmas! Rest, kain, at enjoy mo ang day. ✨",
                ],
                "malambing": [
                    "Merry Christmas, {name}! Happy ako na nandito ka. 💜",
                    "Merry Christmas! Sana warm at light ang day mo.",
                    "Pasko na! I-enjoy mo ang bawat small moment today.",
                    "Merry Christmas! Thank you sa pagpapatulong mo sa akin this year.",
                ],
                "diretso": [
                    "Merry Christmas! Rest today.",
                    "Pasko. Kaya ng list maghintay.",
                    "Merry Christmas. Enjoy today.",
                    "Pasko. May ihahanda pa?",
                    "Rest. Kain. Enjoy.",
                    "Walang tasks today, kung kaya.",
                ],
            },
        },
    },

    # ───────────────────────── new_years_eve (Dis 31) ─────────────────────────
    "new_years_eve": {
        "fam": "cheer", "tone": "neutral", "mood": "happy",
        "when": "Disyembre 31, 5:00–23:59",
        "user": {"english": "Hi Zoe!", "tagalog": "Uy Zoe!", "both": "Hi Zoe!"},
        "lines": {
            "english": {
                "default": [
                    "Last day of the year! Anything you want to finish, or is it time to celebrate?",
                    "New Year's Eve! Look how far you came this year. ✨",
                    "It's the last day of the year. What's one thing you're proud of?",
                    "New Year's Eve! Stay safe around the fireworks tonight, okay?",
                    ("dry", "Year-end report: you made it. Celebration status: allowed."),
                ],
                "malambing": [
                    "Last day of the year, {name}! Thank you for this year.",
                    "New Year's Eve! You did your best this year, and that counts.",
                    "Bye, old year! I hope tonight's celebration feels good.",
                    "Stay safe tonight, okay? See you next year! ✨",
                ],
                "diretso": [
                    "Last day of the year. Finish or celebrate?",
                    "New Year's Eve. Stay safe tonight.",
                    "Year's done. You made it.",
                    "Year-end. One thing you're proud of?",
                ],
            },
            "tagalog": {
                "default": [
                    "Huling araw ng taon! May gusto ka pang tapusin, o oras na para magdiwang?",
                    "Bisperas ng Bagong Taon! Tingnan mo kung gaano kalayo ang narating mo ngayong taon. ✨",
                    "Huling araw na ng taon. Ano'ng isang bagay na proud ka?",
                    "Bisperas na! Ingat sa paputok mamayang gabi, ha?",
                    ("dry", "Ulat ng taon: nakaraos ka. Status ng selebrasyon: pwede na."),
                ],
                "malambing": [
                    "Huling araw ng taon, {name}! Salamat sa taong 'to.",
                    "Bisperas ng Bagong Taon! Ginawa mo ang best mo ngayong taon, at bilang 'yon.",
                    "Paalam, lumang taon! Sana masaya ang salubong mo mamayang gabi.",
                    "Ingat ngayong gabi, ha? Kita tayo sa susunod na taon! ✨",
                ],
                "diretso": [
                    "Huling araw ng taon. Tapusin o magdiwang?",
                    "Bisperas. Ingat sa paputok.",
                    "Tapos na ang taon. Nakaraos ka.",
                    "Huling araw. Ano'ng proud ka?",
                ],
            },
            "both": {
                "default": [
                    "Last day na ng year! May gusto ka pang tapusin, o celebrate na?",
                    "New Year's Eve na! Tingnan mo kung gaano kalayo ang narating mo this year. ✨",
                    "Last day na ng year. Ano 'yung isang bagay na proud ka?",
                    "New Year's Eve na! Ingat sa paputok tonight, ha?",
                    ("dry", "Year-end report: nakaraos ka. Celebration status: allowed."),
                ],
                "malambing": [
                    "Last day ng year, {name}! Thank you sa year na 'to.",
                    "New Year's Eve! Ginawa mo ang best mo this year, at counted 'yon.",
                    "Bye, old year! Sana masaya ang salubong mo tonight.",
                    "Ingat tonight, ha? See you next year! ✨",
                ],
                "diretso": [
                    "Last day ng year. Finish o celebrate?",
                    "New Year's Eve. Ingat sa paputok.",
                    "Done na ang year. Nakaraos ka.",
                    "Year-end. Ano'ng proud ka?",
                ],
            },
        },
    },

    # ───────────────────────── new_year (Ene 1) ─────────────────────────
    "new_year": {
        "fam": "cheer", "tone": "neutral", "mood": "happy",
        "when": "Enero 1 (buong araw, pati 0:00–4:59)",
        "user": {"english": "Happy New Year, Zoe!", "tagalog": "Manigong Bagong Taon, Zoe!",
                 "both": "Happy New Year, Zoe!"},
        "lines": {
            "english": {
                "default": [
                    "Happy New Year! 🎉 Fresh year, fresh list. What's one thing you want this year?",
                    "Happy New Year! No big resolutions needed. One small habit is enough.",
                    "New year, same me, still cheering for you. ✨",
                    "Happy New Year! Want to set a reminder for something you want to start?",
                    ("wholesome", "Day one of the year! Every streak starts today, including yours."),
                ],
                "malambing": [
                    "Happy New Year, {name}! I hope this year is kind to you. 💜",
                    "Happy New Year! Let's take this year gently, one day at a time.",
                    "A brand new year! I'm happy to be here for it with you.",
                    "Happy New Year! Rest today. The year is long.",
                ],
                "diretso": [
                    "Happy New Year! Fresh start.",
                    "New year. One small goal?",
                    "Happy New Year. Rest today.",
                    "Day one. What's first?",
                    "Fresh start. One small goal.",
                    "Rest today. Plan tomorrow.",
                    "Start a habit this year?",
                ],
            },
            "tagalog": {
                "default": [
                    "Manigong Bagong Taon! 🎉 Bagong taon, bagong listahan. Ano'ng isang bagay na gusto mo ngayong taon?",
                    "Happy New Year! Hindi kailangan ng malaking resolution. Sapat na ang isang maliit na ugali.",
                    "Bagong taon, parehong ako, kakampi mo pa rin. ✨",
                    "Manigong Bagong Taon! Gusto mo bang mag-set ng paalala para sa bagay na gusto mong simulan?",
                    ("wholesome", "Unang araw ng taon! Ngayon nagsisimula ang lahat ng streak, pati sa'yo."),
                ],
                "malambing": [
                    "Manigong Bagong Taon, {name}! Sana mabait sa'yo ang taong 'to. 💜",
                    "Happy New Year! Dahan-dahan nating harapin ang taon, isa-isang araw.",
                    "Bagong taon! Masaya akong nandito ako para sa'yo.",
                    "Manigong Bagong Taon! Pahinga ka ngayon. Mahaba pa ang taon.",
                ],
                "diretso": [
                    "Manigong Bagong Taon! Bagong simula.",
                    "Bagong taon. Isang maliit na goal?",
                    "Happy New Year. Pahinga ngayon.",
                    "Unang araw. Ano'ng una?",
                    "Bagong simula. Isang maliit na goal.",
                    "Pahinga ngayon. Plano bukas.",
                    "Magsimula ng ugali ngayong taon?",
                ],
            },
            "both": {
                "default": [
                    "Happy New Year! 🎉 New year, new list. Ano 'yung isang bagay na gusto mo this year?",
                    "Happy New Year! Hindi kailangan ng big resolution. Enough na ang isang small habit.",
                    "New year, same ako, kakampi mo pa rin. ✨",
                    "Happy New Year! Gusto mo bang mag-set ng reminder para sa gusto mong i-start?",
                    ("wholesome", "Day one ng year! Today nagsisimula ang lahat ng streak, pati sa'yo."),
                ],
                "malambing": [
                    "Happy New Year, {name}! Sana kind sa'yo ang year na 'to. 💜",
                    "Happy New Year! Dahan-dahan nating harapin ang year, one day at a time.",
                    "Brand new year! Happy ako na nandito ako for you.",
                    "Happy New Year! Rest ka today. Mahaba pa ang year.",
                ],
                "diretso": [
                    "Happy New Year! Fresh start.",
                    "New year. Isang small goal?",
                    "Happy New Year. Rest today.",
                    "Day one. Ano'ng first?",
                    "Fresh start. Isang small goal.",
                    "Rest today. Plan bukas.",
                    "Mag-start ng habit this year?",
                ],
            },
        },
    },

    # ───────────────────────── holy_week (Huwebes Santo – Sabado de Gloria) ─────────────────────────
    "holy_week": {
        "fam": "soft", "tone": "neutral", "mood": "content",
        "when": "Huwebes Santo, Biyernes Santo, Sabado de Gloria (tahimik, walang biro)",
        "user": {"english": "Hi Zoe", "tagalog": "Uy Zoe", "both": "Hi Zoe"},
        "lines": {
            "english": {
                "default": [
                    "It's Holy Week. A quiet time for many. Take it slow today.",
                    "Holy Week. If you're off, I hope you get real rest.",
                    "It's a quiet holiday today. Your list can stay quiet too.",
                    "Holy Week. If you're traveling home, I can remind you of things to bring.",
                    "A slower week for many. Rest, reflect, or just breathe.",
                ],
                "malambing": [
                    "It's Holy Week, {name}. I hope these days are peaceful for you.",
                    "A quiet week. Be gentle with yourself.",
                    "Holy Week. Rest well, and travel safe if you're going somewhere.",
                    "These are quiet days. I'm here if you need anything.",
                ],
                "diretso": [
                    "Holy Week. Quiet day.",
                    "Holiday. Rest if you can.",
                    "Traveling? Need reminders?",
                    "Slow week. Take it easy.",
                    "Rest well this week.",
                    "Travel safe.",
                ],
            },
            "tagalog": {
                "default": [
                    "Semana Santa ngayon. Tahimik na panahon para sa marami. Dahan-dahan lang ngayon.",
                    "Semana Santa. Kung walang pasok, sana makapagpahinga ka nang totoo.",
                    "Tahimik na holiday ngayon. Pwede ring tahimik ang listahan mo.",
                    "Semana Santa. Kung uuwi ka sa probinsya, kaya kitang paalalahanan ng mga dadalhin.",
                    "Mabagal na linggo para sa marami. Pahinga, pagninilay, o hinga lang.",
                ],
                "malambing": [
                    "Semana Santa, {name}. Sana payapa ang mga araw na 'to para sa'yo.",
                    "Tahimik na linggo. Maging mabait ka sa sarili mo.",
                    "Semana Santa. Pahinga nang mabuti, at ingat sa biyahe kung may lakad.",
                    "Tahimik na mga araw. Nandito ako kung may kailangan ka.",
                ],
                "diretso": [
                    "Semana Santa. Tahimik na araw.",
                    "Holiday. Pahinga kung kaya.",
                    "Uuwi? Kailangan ng paalala?",
                    "Mabagal na linggo. Dahan-dahan.",
                    "Pahinga nang mabuti ngayong linggo.",
                    "Ingat sa biyahe.",
                ],
            },
            "both": {
                "default": [
                    "Holy Week ngayon. Quiet time para sa marami. Dahan-dahan lang today.",
                    "Holy Week. Kung walang pasok, sana makapag-rest ka nang totoo.",
                    "Quiet holiday today. Pwede ring quiet ang list mo.",
                    "Holy Week. Kung uuwi ka ng probinsya, kaya kitang i-remind ng mga dadalhin.",
                    "Slow week para sa marami. Rest, reflect, o hinga lang.",
                ],
                "malambing": [
                    "Holy Week, {name}. Sana peaceful ang mga araw na 'to para sa'yo.",
                    "Quiet week. Be gentle sa sarili mo.",
                    "Holy Week. Rest nang maayos, at ingat sa biyahe kung may lakad.",
                    "Quiet days. Nandito ako kung may kailangan ka.",
                ],
                "diretso": [
                    "Holy Week. Quiet day.",
                    "Holiday. Rest kung kaya.",
                    "Uuwi? Kailangan ng reminders?",
                    "Slow week. Dahan-dahan.",
                    "Rest nang maayos this week.",
                    "Ingat sa biyahe.",
                ],
            },
        },
    },

    # ───────────────────────── undas (Nob 1–2) ─────────────────────────
    "undas": {
        "fam": "soft", "tone": "neutral", "mood": "content",
        "when": "Nobyembre 1–2 (tahimik, walang biro)",
        "user": {"english": "Hi Zoe", "tagalog": "Uy Zoe", "both": "Hi Zoe"},
        "lines": {
            "english": {
                "default": [
                    "It's Undas. If you're visiting loved ones, travel safe.",
                    "All Saints' Day. A day to remember. Take it gently.",
                    "Undas today. If you're heading out, I can remind you what to bring.",
                    "It's a day for remembering. I'm here if you want to talk about anyone.",
                    "Undas. Traffic might be heavy, so leave a little early if you're traveling.",
                ],
                "malambing": [
                    "It's Undas, {name}. I hope today feels peaceful. 💜",
                    "A day to remember the people we miss. Be gentle with your heart today.",
                    "Travel safe if you're visiting today, okay?",
                    "Undas. If today feels heavy, I'm right here.",
                ],
                "diretso": [
                    "Undas. Travel safe.",
                    "All Saints' Day. Take it slow.",
                    "Visiting today? Need reminders?",
                    "Undas. I'm here if you need me.",
                    "Take it gently today.",
                    "Leave early if traveling.",
                    "Need a list of things to bring?",
                ],
            },
            "tagalog": {
                "default": [
                    "Undas ngayon. Kung bibisitahin mo ang mga mahal mo, ingat sa biyahe.",
                    "Araw ng mga Santo. Araw ng pag-alala. Dahan-dahan lang ngayon.",
                    "Undas ngayon. Kung aalis ka, kaya kitang paalalahanan ng dadalhin.",
                    "Araw ito ng pag-alala. Nandito ako kung gusto mong magkwento tungkol sa kahit sino.",
                    "Undas. Baka mabigat ang traffic, kaya umalis nang mas maaga kung bibiyahe ka.",
                ],
                "malambing": [
                    "Undas ngayon, {name}. Sana payapa ang araw mo. 💜",
                    "Araw ng pag-alala sa mga nami-miss natin. Lambingin mo ang puso mo ngayon.",
                    "Ingat sa biyahe kung bibisita ka ngayon, ha?",
                    "Undas. Kung mabigat ang araw, nandito lang ako.",
                ],
                "diretso": [
                    "Undas. Ingat sa biyahe.",
                    "Araw ng mga Santo. Dahan-dahan.",
                    "Bibisita? Kailangan ng paalala?",
                    "Undas. Nandito ako kung kailangan mo.",
                    "Dahan-dahan ngayon.",
                    "Umalis nang maaga kung bibiyahe.",
                    "Ilista natin ang dadalhin?",
                ],
            },
            "both": {
                "default": [
                    "Undas ngayon. Kung bibisitahin mo ang mga mahal mo, ingat sa biyahe.",
                    "All Saints' Day. Day of remembering. Dahan-dahan lang today.",
                    "Undas today. Kung aalis ka, kaya kitang i-remind ng dadalhin.",
                    "Day ito ng pag-alala. Nandito ako kung gusto mong mag-kwento tungkol sa kahit sino.",
                    "Undas. Baka heavy ang traffic, kaya umalis nang mas early kung magta-travel ka.",
                ],
                "malambing": [
                    "Undas ngayon, {name}. Sana peaceful ang day mo. 💜",
                    "Day ng pag-alala sa mga nami-miss natin. Be gentle sa heart mo today.",
                    "Ingat sa biyahe kung bibisita ka today, ha?",
                    "Undas. Kung heavy ang day, nandito lang ako.",
                ],
                "diretso": [
                    "Undas. Ingat sa biyahe.",
                    "All Saints' Day. Dahan-dahan.",
                    "Bibisita? Kailangan ng reminders?",
                    "Undas. Nandito ako kung kailangan mo.",
                    "Dahan-dahan today.",
                    "Umalis nang early kung magta-travel.",
                    "Ilista natin ang dadalhin?",
                ],
            },
        },
    },

    # ───────────────────────── rainy_day (sinabi ng user) ─────────────────────────
    "rainy_day": {
        "fam": "weather", "tone": "neutral", "mood": "content",
        "when": "Kapag sinabi ng user (\"umuulan\", \"ang lakas ng ulan\", \"it's raining\")",
        "user": {"english": "It's raining here", "tagalog": "Umuulan dito",
                 "both": "Umuulan dito, Zoe"},
        "phrases": {
            "english": ["it's raining", "it is raining here", "raining again", "rainy day today",
                        "it's pouring outside", "heavy rain here"],
            "tagalog": ["umuulan", "umuulan dito", "ang lakas ng ulan", "umuulan na naman",
                        "maulan ngayon", "ulan nanaman"],
            "both": ["umuulan here", "grabe ang ulan", "rainy day ngayon", "ang lakas ng rain",
                     "umuulan na naman zoe", "raining dito"],
        },
        "lines": {
            "english": {
                "default": [
                    "Rain outside? Cozy day. Bring an umbrella if you head out.",
                    "Rainy day mood: warm drink, soft music, one task at a time. ☕",
                    "Rainy out there? Stay dry, and watch out for flooded streets if you're commuting.",
                    "Rain makes everything slower, and that's okay. Give yourself extra travel time.",
                    "Raining? Perfect weather for finishing one cozy task indoors.",
                ],
                "malambing": [
                    "Rainy day, {name}! Stay warm and dry, okay?",
                    "The rain is a good reason to slow down a little.",
                    "Rain outside? Grab something warm and take it easy. ☕",
                    "Stay safe in the rain! Tell me if you need a reminder.",
                ],
                "diretso": [
                    "Raining. Bring an umbrella.",
                    "Rain. Leave a bit early.",
                    "Rainy day. Stay dry.",
                    "Rain. Indoor task day.",
                    "Stay dry out there.",
                    "Extra travel time today.",
                    "Cozy indoor task?",
                    "Umbrella first.",
                ],
            },
            "tagalog": {
                "default": [
                    "Umuulan? Pang-kumot na araw. Magdala ng payong kung lalabas ka.",
                    "Tag-ulan mood: mainit na inumin, malambot na tugtog, isa-isang gawain. ☕",
                    "Umuulan diyan? Ingat sa baha kung bibiyahe ka.",
                    "Pinapabagal ng ulan ang lahat, at okay lang 'yon. Dagdagan mo ang oras ng biyahe.",
                    "Umuulan? Bagay na panahon para tapusin ang isang gawain sa loob ng bahay.",
                ],
                "malambing": [
                    "Maulan, {name}! Manatili kang mainit at tuyo, ha?",
                    "Magandang dahilan ang ulan para bumagal nang konti.",
                    "Umuulan? Uminom ka ng mainit at magpahinga. ☕",
                    "Ingat sa ulan! Sabihan mo ako kung kailangan mo ng paalala.",
                ],
                "diretso": [
                    "Umuulan. Magdala ng payong.",
                    "Ulan. Umalis nang mas maaga.",
                    "Maulan. Ingat sa baha.",
                    "Ulan. Gawain sa loob muna.",
                    "Ingat, huwag mabasa.",
                    "Dagdag oras sa biyahe.",
                    "Gawain sa loob muna?",
                    "Payong muna.",
                ],
            },
            "both": {
                "default": [
                    "Umuulan? Cozy day. Dalhin mo 'yung payong kung aalis ka.",
                    "Rainy day mood: mainit na drink, soft music, one task at a time. ☕",
                    "Umuulan diyan? Ingat sa baha kung magko-commute ka.",
                    "Pinapabagal ng ulan ang lahat, at okay lang 'yon. Dagdagan mo ang travel time.",
                    "Raining? Perfect weather para tapusin ang isang cozy task indoors.",
                ],
                "malambing": [
                    "Rainy day, {name}! Stay warm and dry, ha?",
                    "Good reason ang ulan para mag-slow down nang konti.",
                    "Umuulan? Inom ka ng mainit at take it easy. ☕",
                    "Ingat sa ulan! Message mo ako kung kailangan mo ng reminder.",
                ],
                "diretso": [
                    "Umuulan. Dalhin ang payong.",
                    "Ulan. Umalis nang mas early.",
                    "Rainy day. Ingat sa baha.",
                    "Ulan. Indoor task muna.",
                    "Stay dry out there.",
                    "Dagdag travel time today.",
                    "Indoor task muna?",
                    "Payong muna.",
                ],
            },
        },
    },

    # ───────────────────────── hot_day (sinabi ng user) ─────────────────────────
    "hot_day": {
        "fam": "weather", "tone": "neutral", "mood": "content",
        "when": "Kapag sinabi ng user (\"ang init\", \"so hot today\")",
        "user": {"english": "It's so hot today", "tagalog": "Ang init ngayon",
                 "both": "Grabe ang init today"},
        "phrases": {
            "english": ["it's so hot", "it's so hot today", "so hot here", "the heat is crazy",
                        "it's really hot outside", "too hot today"],
            "tagalog": ["ang init", "ang init ngayon", "grabe ang init", "sobrang init",
                        "ang init dito", "mainit ngayon"],
            "both": ["ang init today", "grabe ang init today", "super init", "sobrang hot ngayon",
                     "ang init dito zoe", "hot na hot ngayon"],
        },
        "lines": {
            "english": {
                "default": [
                    "It's hot today! Drink water and find some shade if you're out.",
                    "Hot day! Maybe do outdoor errands early, or late in the afternoon.",
                    "So hot! Keep a water bottle nearby. Want a reminder to drink?",
                    "Heat check: water, shade, and a slower pace today.",
                    ("corny_hugot", "It's warm out there! Even my sparkles are sweating."),
                ],
                "malambing": [
                    "So hot today, {name}! Stay cool and drink water, okay?",
                    "The heat is tiring. Rest in the shade when you can.",
                    "Hot day! Be kind to yourself and take it slow.",
                    "Stay cool! I can remind you to drink water if you want.",
                ],
                "diretso": [
                    "Hot day. Drink water.",
                    "Heat. Do errands early.",
                    "Hot. Stay in the shade.",
                    "Water reminder?",
                ],
            },
            "tagalog": {
                "default": [
                    "Ang init ngayon! Uminom ng tubig at sumilong kung nasa labas ka.",
                    "Mainit! Baka mas okay gawin ang lakad sa umaga o sa hapon na.",
                    "Grabe ang init! Maglagay ng tubig sa tabi mo. Gusto mo ng paalala sa pag-inom?",
                    "Check sa init: tubig, lilim, at mabagal na takbo ngayon.",
                    ("corny_hugot", "Ang init diyan! Pati kinang ko, pinagpapawisan na."),
                ],
                "malambing": [
                    "Ang init ngayon, {name}! Magpalamig ka at uminom ng tubig, ha?",
                    "Nakakapagod ang init. Sumilong ka kapag kaya.",
                    "Mainit na araw! Dahan-dahan lang, at maging mabait sa sarili.",
                    "Magpalamig ka! Kaya kitang paalalahanan na uminom ng tubig.",
                ],
                "diretso": [
                    "Mainit. Uminom ng tubig.",
                    "Init. Lakad nang maaga.",
                    "Mainit. Sumilong.",
                    "Paalala sa tubig?",
                ],
            },
            "both": {
                "default": [
                    "Ang init today! Drink water at sumilong kung nasa labas ka.",
                    "Hot day! Baka mas okay gawin ang errands sa morning o late afternoon.",
                    "Grabe ang init! Keep a water bottle sa tabi mo. Gusto mo ng reminder uminom?",
                    "Heat check: water, shade, at slow na pace today.",
                    ("corny_hugot", "Ang init diyan! Pati sparkles ko, pinagpapawisan na."),
                ],
                "malambing": [
                    "Ang init today, {name}! Stay cool at uminom ng water, ha?",
                    "Nakakapagod ang init. Sumilong ka kapag kaya.",
                    "Hot day! Take it slow, at be kind sa sarili.",
                    "Stay cool! Kaya kitang i-remind uminom ng water.",
                ],
                "diretso": [
                    "Hot day. Drink water.",
                    "Init. Errands nang early.",
                    "Mainit. Sumilong.",
                    "Water reminder?",
                ],
            },
        },
    },

    # ═════════════════ AGENDA — kasunod ng daily line (5:00–16:59) ═════════════════

    "agenda": {
        "fam": "info", "tone": "neutral", "mood": "focused",
        "when": "Kasunod ng daily line, 5:00–16:59, kapag may reminders / tasks ngayon",
        "user": {"english": "Good morning Zoe", "tagalog": "Magandang umaga Zoe",
                 "both": "Morning Zoe"},
        "lines": {
            "english": {
                "default": [
                    "You have {item} today. Let's start with whichever feels easiest.",
                    "Today's lineup: {item}. Just ask if you want the list.",
                    "Heads up: {item} today. You've got this.",
                    "{item} on today's list. One at a time.",
                    "Quick look: {item} today. I'll remind you when it's time.",
                ],
                "malambing": [
                    "You have {item} today, {name}. We'll take them slowly together.",
                    "Today you have {item}. I'll remind you, don't worry.",
                    "Just so you know: {item} today. I'm here to help.",
                    "{item} today. Start small, okay?",
                ],
                "diretso": [
                    "Today: {item}.",
                    "{item} today.",
                    "{item} on the list.",
                    "Today's load: {item}.",
                    "{item}. Easiest first.",
                    "{item} today. I'll remind you.",
                    "You have {item} today.",
                    "{item}. One at a time.",
                ],
            },
            "tagalog": {
                "default": [
                    "May {item} ka ngayon. Simulan natin sa pinakamagaan para sa'yo.",
                    "Lineup ngayon: {item}. Itanong mo lang kung gusto mong makita ang listahan.",
                    "Paalala lang: {item} ngayon. Kaya mo 'to.",
                    "{item} sa listahan ngayon. Isa-isa lang.",
                    "Silip lang: {item} ngayon. Ako ang magpapaalala pagdating ng oras.",
                ],
                "malambing": [
                    "May {item} ka ngayon, {name}. Sabay nating gagawin nang dahan-dahan.",
                    "Ngayong araw, may {item} ka. Ako ang magpapaalala, huwag kang mag-alala.",
                    "Para alam mo lang: {item} ngayon. Nandito ako para tumulong.",
                    "{item} ngayon. Maliit muna ang simula, ha?",
                ],
                "diretso": [
                    "Ngayon: {item}.",
                    "{item} ngayon.",
                    "{item} sa listahan.",
                    "Load ngayon: {item}.",
                    "{item}. Pinakamadali muna.",
                    "{item} ngayon. Ako ang magpapaalala.",
                    "May {item} ka ngayon.",
                    "{item}. Isa-isa lang.",
                ],
            },
            "both": {
                "default": [
                    "May {item} ka today. Start tayo sa pinakamagaan para sa'yo.",
                    "Today's lineup: {item}. Itanong mo lang kung gusto mong makita ang list.",
                    "Heads up: {item} today. Kaya mo 'to.",
                    "{item} sa list today. Isa-isa lang.",
                    "Quick look: {item} today. Ako na bahala mag-remind pagdating ng oras.",
                ],
                "malambing": [
                    "May {item} ka today, {name}. Sabay nating gagawin nang dahan-dahan.",
                    "Today, may {item} ka. Ako na bahala mag-remind, don't worry.",
                    "Para alam mo lang: {item} today. Nandito ako para tumulong.",
                    "{item} today. Small start muna, ha?",
                ],
                "diretso": [
                    "Today: {item}.",
                    "{item} today.",
                    "{item} sa list.",
                    "Load today: {item}.",
                    "{item}. Pinakamadali muna.",
                    "{item} today. Ako na mag-remind.",
                    "May {item} ka today.",
                    "{item}. Isa-isa lang.",
                ],
            },
        },
    },

    "agenda_empty": {
        "fam": "info", "tone": "neutral", "mood": "content",
        "when": "Kasunod ng daily line, 5:00–16:59, kapag WALANG reminders / tasks ngayon",
        "user": {"english": "Good morning Zoe", "tagalog": "Magandang umaga Zoe",
                 "both": "Morning Zoe"},
        "lines": {
            "english": {
                "default": [
                    "Nothing scheduled today. A free day! Want to add something, or keep it open?",
                    "Your list is empty today. Enjoy the space.",
                    "No reminders, no tasks today. Rare and beautiful. ✨",
                    "Clear schedule today! Rest, or plan something small?",
                    ("dry", "Nothing on the list. Status: free."),
                ],
                "malambing": [
                    "Nothing planned today, {name}. Breathe easy.",
                    "A clear day! Do something nice for yourself.",
                    "No tasks today. I hope you rest a little.",
                    "Your day is open. Fill it with something you like.",
                ],
                "diretso": [
                    "Nothing scheduled today.",
                    "List empty. Free day.",
                    "Clear schedule. Add something?",
                    "No tasks today.",
                ],
            },
            "tagalog": {
                "default": [
                    "Walang naka-schedule ngayon. Libreng araw! Magdadagdag ba tayo, o hayaan munang bakante?",
                    "Walang laman ang listahan mo ngayon. Enjoy-in mo ang luwag.",
                    "Walang paalala, walang gawain ngayon. Bihira at maganda. ✨",
                    "Bakante ang schedule ngayon! Pahinga, o magplano ng maliit?",
                    ("dry", "Walang laman ang listahan. Status: libre."),
                ],
                "malambing": [
                    "Walang plano ngayon, {name}. Hinga nang maluwag.",
                    "Bakanteng araw! Gumawa ka ng magandang bagay para sa sarili mo.",
                    "Walang gawain ngayon. Sana makapagpahinga ka nang konti.",
                    "Bukas ang araw mo. Punuin mo ng gusto mo.",
                ],
                "diretso": [
                    "Walang naka-schedule ngayon.",
                    "Walang laman ang listahan. Libreng araw.",
                    "Bakante. Magdagdag?",
                    "Walang gawain ngayon.",
                ],
            },
            "both": {
                "default": [
                    "Walang naka-schedule today. Free day! Add tayo, o keep it open muna?",
                    "Empty ang list mo today. Enjoy mo ang space.",
                    "Walang reminders, walang tasks today. Rare at maganda. ✨",
                    "Clear ang schedule today! Rest, o plan ng small?",
                    ("dry", "Walang laman ang list. Status: free."),
                ],
                "malambing": [
                    "Walang plans today, {name}. Hinga nang maluwag.",
                    "Clear day! Gumawa ka ng nice para sa sarili mo.",
                    "Walang tasks today. Sana makapag-rest ka nang konti.",
                    "Open ang day mo. Punuin mo ng gusto mo.",
                ],
                "diretso": [
                    "Walang naka-schedule today.",
                    "Empty ang list. Free day.",
                    "Clear schedule. Add?",
                    "Walang tasks today.",
                ],
            },
        },
    },

    "agenda_done": {
        "fam": "cheer", "tone": "neutral", "mood": "proud",
        "when": "Kasunod ng daily line (kahit anong oras hanggang 23:59), kapag TAPOS na lahat ng gawain at paalala ngayon",
        "user": {"english": "Hi Zoe", "tagalog": "Uy Zoe", "both": "Hi Zoe"},
        "lines": {
            "english": {
                "default": [
                    "Everything for today is done! ✅ Look at you.",
                    "Your list for today is all checked. That's my favorite sight.",
                    "All done for today! The rest of the day is yours.",
                    ("dry", "Today's list: cleared. You: amazing. Me: proud."),
                    "Every task checked today! Time to rest, you earned it. 🎉",
                ],
                "malambing": [
                    "You finished everything today, {name}! I'm so proud of you.",
                    "All done! Rest now, you worked so hard.",
                    "Every checkmark today is yours. Enjoy the rest of the day.",
                    "Your list is clear! Treat yourself to some rest.",
                ],
                "diretso": [
                    "All done today.",
                    "List cleared. Rest.",
                    "Everything checked. Good job.",
                    "Today: complete.",
                ],
            },
            "tagalog": {
                "default": [
                    "Tapos na lahat ngayong araw! ✅ Ang galing mo.",
                    "Naka-tsek lahat ng listahan mo ngayon. 'Yan ang paborito kong tanawin.",
                    "Tapos na lahat ngayon! Sa'yo na ang natitirang araw.",
                    ("dry", "Listahan ngayon: ubos. Ikaw: idol. Ako: proud."),
                    "Naka-tsek lahat ngayon! Pahinga na, deserve mo 'yan. 🎉",
                ],
                "malambing": [
                    "Natapos mo lahat ngayon, {name}! Proud na proud ako sa'yo.",
                    "Tapos na lahat! Pahinga ka na, ang sipag mo.",
                    "Sa'yo ang bawat tsek ngayon. Enjoy-in mo ang natitirang araw.",
                    "Ubos na ang listahan mo! Pahinga ang regalo mo sa sarili.",
                ],
                "diretso": [
                    "Tapos na lahat ngayon.",
                    "Ubos ang listahan. Pahinga.",
                    "Naka-tsek lahat. Galing.",
                    "Ngayon: kumpleto.",
                ],
            },
            "both": {
                "default": [
                    "Done na lahat today! ✅ Ang galing mo.",
                    "Naka-check lahat ng list mo today. 'Yan ang favorite view ko.",
                    "All done today! Sa'yo na ang natitirang day.",
                    ("dry", "Today's list: cleared. Ikaw: idol. Ako: proud."),
                    "Checked lahat today! Rest na, deserve mo 'yan. 🎉",
                ],
                "malambing": [
                    "Natapos mo lahat today, {name}! Proud na proud ako sa'yo.",
                    "Done na lahat! Rest ka na, ang sipag mo.",
                    "Sa'yo ang bawat checkmark today. Enjoy mo ang natitirang day.",
                    "Clear na ang list mo! Rest ang treat mo sa sarili.",
                ],
                "diretso": [
                    "Done na lahat today.",
                    "Cleared ang list. Rest.",
                    "Checked lahat. Galing.",
                    "Today: complete.",
                ],
            },
        },
    },
}