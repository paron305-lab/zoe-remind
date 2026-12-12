"""ZoeHope H3a — 3-step templates (section "action", slot steps.<kind>) at
mga pamagat ng paalala (slot title.<...>).

STEPS[kind][lang] = (unang hakbang[], ikalawa[], ikatlo[])
  Bawat kombinasyon (3 × 3 × 3 = 27) ay isang template: "a | b | c".
  Patakaran (check_hope): eksaktong 3, ≤ 40 letra bawat isa, walang numero,
  walang tanong, walang emoji. Walang {item} (pangkalahatan ang template).
  Ang Plus ay may Qwen na gagawa ng mas tugma (H3c); ito ang fallback.

  kind: study · work (report, presentation, email…) · cleaning · workout ·
        errands (grocery, bayad…) · generic
  (Ang ItemGuess ng H3b ang pipili ng kind ayon sa item.)

TITLES[slot][lang] = mga pamagat ng ReminderDraft
  title.reminder.<topic>: may {item} kapag nasa ITEM_ACTIONS ng topic ang
  reminder (overwhelmed, procrastination, comeback); wala kapag hindi
  (work_tired, self_doubt). title.rest / title.break: walang {item}.
"""

STEPS = {
    "study": {
        "english": (
            ["Open your notes", "Clear your desk", "Pick one chapter"],
            ["Read just one page", "Write down what you don't get", "Review the first topic"],
            ["Answer one practice question", "Make a short summary", "Mark where you stopped"],
        ),
        "tagalog": (
            ["Buksan ang notes mo", "Linisin ang mesa mo", "Pumili ng isang kabanata"],
            ["Magbasa ng isang pahina", "Isulat ang hindi mo gets", "Balikan ang unang aralin"],
            ["Sumagot ng isang tanong sa practice", "Gumawa ng maikling buod", "Markahan kung saan ka huminto"],
        ),
        "both": (
            ["Buksan ang notes mo", "Ayusin muna ang desk", "Pumili ng isang chapter"],
            ["Basahin ang isang page lang", "Isulat ang hindi mo gets", "I-review ang unang topic"],
            ["Sagutin ang isang practice question", "Gumawa ng short summary", "Markahan kung saan ka tumigil"],
        ),
    },
    "work": {
        "english": (
            ["Open the file", "Gather what you need", "Write the title"],
            ["Write three main points", "Do the easiest part first", "Fill in one section"],
            ["Read it over once", "Fix one part", "Save the draft"],
        ),
        "tagalog": (
            ["Buksan ang file", "Ipunin ang kailangan mo", "Isulat ang pamagat"],
            ["Isulat ang tatlong pangunahing punto", "Unahin ang pinakamadaling bahagi", "Punan ang isang bahagi"],
            ["Basahin ulit nang isang beses", "Ayusin ang isang bahagi", "I-save ang draft"],
        ),
        "both": (
            ["Buksan ang file", "I-gather ang kailangan mo", "Isulat ang title"],
            ["Isulat ang three main points", "Unahin ang pinakamadaling part", "Punan ang isang section"],
            ["Basahin ulit once", "Ayusin ang isang part", "I-save ang draft"],
        ),
    },
    "cleaning": {
        "english": (
            ["Pick up what's on the floor", "Clear one surface", "Grab a trash bag"],
            ["Put things back where they go", "Wipe the table", "Gather the laundry"],
            ["Sweep one area", "Take out the trash", "Fold one pile of clothes"],
        ),
        "tagalog": (
            ["Pulutin ang nasa sahig", "Linisin ang isang patungan", "Kumuha ng supot ng basura"],
            ["Ibalik ang mga gamit sa lugar", "Punasan ang mesa", "Ipunin ang labahin"],
            ["Walisin ang isang bahagi", "Ilabas ang basura", "Tiklupin ang isang tumpok ng damit"],
        ),
        "both": (
            ["Pulutin ang nasa floor", "I-clear ang isang surface", "Kumuha ng trash bag"],
            ["Ibalik ang gamit sa lugar", "Punasan ang table", "Ipunin ang laundry"],
            ["Walisin ang isang area", "Ilabas ang trash", "Tiklupin ang isang pile ng damit"],
        ),
    },
    "workout": {
        "english": (
            ["Put on your workout clothes", "Fill your water bottle", "Do a short warm-up"],
            ["Do one easy set", "Walk for a bit", "Stretch your arms and legs"],
            ["Cool down and stretch", "Drink some water", "Write down what you did"],
        ),
        "tagalog": (
            ["Isuot ang pang-ehersisyo mo", "Punuin ang bote ng tubig", "Mag-warm up nang sandali"],
            ["Gumawa ng isang madaling set", "Maglakad nang kaunti", "Mag-unat ng braso at binti"],
            ["Magpalamig at mag-unat", "Uminom ng tubig", "Isulat ang nagawa mo"],
        ),
        "both": (
            ["Isuot ang workout clothes mo", "Punuin ang water bottle", "Mag-warm up saglit"],
            ["Isang easy set lang", "Maglakad nang konti", "Mag-stretch ng arms at legs"],
            ["Cool down at stretch", "Uminom ng water", "Isulat ang nagawa mo"],
        ),
    },
    "errands": {
        "english": (
            ["Write a short list", "Check what you need", "Get your wallet and bag"],
            ["Do the nearest stop first", "Pay the most urgent one", "Buy the main items"],
            ["Check the list once more", "Keep the receipts", "Head home and rest"],
        ),
        "tagalog": (
            ["Gumawa ng maikling listahan", "Tingnan kung ano ang kailangan", "Ihanda ang pitaka at bag"],
            ["Unahin ang pinakamalapit", "Bayaran ang pinakaapurahan", "Bilhin ang pangunahing kailangan"],
            ["Tingnan ulit ang listahan", "Itabi ang mga resibo", "Umuwi at magpahinga"],
        ),
        "both": (
            ["Gumawa ng short list", "I-check ang kailangan", "Ihanda ang wallet at bag"],
            ["Unahin ang pinakamalapit", "Bayaran ang pinaka-urgent", "Bilhin ang main items"],
            ["I-check ulit ang list", "Itabi ang mga resibo", "Uwi at pahinga"],
        ),
    },
    "generic": {
        "english": (
            ["Get what you need ready", "Decide the first small part", "Clear a space to work"],
            ["Do the easiest part", "Work on it for a few minutes", "Finish one small piece"],
            ["Check what's left", "Note where you stopped", "Take a short break"],
        ),
        "tagalog": (
            ["Ihanda ang kailangan mo", "Piliin ang unang maliit na bahagi", "Ayusin ang lugar na gagawan"],
            ["Gawin ang pinakamadaling bahagi", "Gawin ito nang ilang minuto", "Tapusin ang isang maliit na piraso"],
            ["Tingnan kung ano pa ang natitira", "Tandaan kung saan ka huminto", "Magpahinga sandali"],
        ),
        "both": (
            ["Ihanda ang kailangan mo", "Piliin ang first small part", "I-clear ang space na gagawan"],
            ["Gawin ang pinakamadaling part", "Gawin ito for a few minutes", "Tapusin ang isang small piece"],
            ["I-check kung ano pa natitira", "Tandaan kung saan ka tumigil", "Short break muna"],
        ),
    },
}

TITLES = {
    "title.reminder.overwhelmed": {
        "english": ["Start: {item}", "First up: {item}", "Just one: {item}", "{item} first", "One thing: {item}"],
        "tagalog": ["Unahin: {item}", "Isa lang: {item}", "Simulan: {item}", "{item} muna", "Isang bagay: {item}"],
        "both": ["Unahin: {item}", "First up: {item}", "Isa lang: {item}", "{item} muna", "One thing lang: {item}"],
    },
    "title.reminder.procrastination": {
        "english": ["Start: {item}, five minutes only", "Five minutes of {item}", "Just begin: {item}",
                    "Open {item}, that's all", "Tiny start: {item}"],
        "tagalog": ["Simulan: {item} — 5 min lang", "5 minuto lang: {item}", "Simulan lang: {item}",
                    "Buksan lang ang {item}", "Konting simula: {item}"],
        "both": ["Simulan: {item} — 5 min lang", "5 mins lang: {item}", "Start lang: {item}",
                 "Buksan lang ang {item}", "Tiny start: {item}"],
    },
    "title.reminder.comeback": {
        "english": ["Back to {item} ✨", "{item}, round two", "Comeback: {item}", "Restart: {item}", "Day one again: {item}"],
        "tagalog": ["Balik-{item} ✨", "Balik sa {item}", "Simula ulit: {item}", "Muli: {item}", "Unang araw ulit: {item}"],
        "both": ["Balik-{item} ✨", "Back to {item}", "Comeback: {item}", "Start ulit: {item}", "Day one ulit: {item}"],
    },
    "title.reminder.work_tired": {
        "english": ["Time to log off", "Work is done for today", "Wrap up and rest", "Close the laptop 🌙", "Clock out now"],
        "tagalog": ["Oras na para huminto", "Tapos na ang trabaho ngayon", "Ligpit na at pahinga",
                    "Isara na ang laptop 🌙", "Uwian na"],
        "both": ["Time to log off na", "Tapos na ang work today", "Wrap up at rest na", "Isara na ang laptop 🌙",
                 "Clock out na"],
    },
    "title.reminder.self_doubt": {
        "english": ["You can do this 💜", "Remember your wins", "One step is enough", "Be kind to yourself today",
                    "You're more capable than you feel"],
        "tagalog": ["Kaya mo 'to 💜", "Alalahanin ang mga panalo mo", "Sapat na ang isang hakbang",
                    "Maging mabait sa sarili ngayon", "Mas kaya mo kaysa sa akala mo"],
        "both": ["Kaya mo 'to 💜", "Remember your wins", "One step is enough", "Be kind sa sarili today",
                 "Mas kaya mo than you feel"],
    },
    "title.rest": {
        "english": ["Time to rest 💜", "Rest now, you earned it", "Off duty 🌙", "Bedtime soon 🌙", "Stop and rest"],
        "tagalog": ["Pahinga na 💜", "Oras na ng pahinga", "Tapos na ang araw 🌙", "Matulog na maya-maya 🌙",
                    "Huminto at magpahinga"],
        "both": ["Pahinga na 💜", "Rest time na", "Off duty na 🌙", "Bedtime soon 🌙", "Stop at rest na"],
    },
    "title.break": {
        "english": ["Break time ☕", "Stand up and stretch", "Water break", "Step away for a bit", "Short break ☕"],
        "tagalog": ["Break muna ☕", "Tumayo at mag-unat", "Uminom ng tubig", "Lumayo sandali", "Maikling pahinga ☕"],
        "both": ["Break muna ☕", "Tayo at stretch", "Water break", "Step away saglit", "Short break muna ☕"],
    },
}