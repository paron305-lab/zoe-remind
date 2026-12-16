"""ZoeHope H5b-2 — Mood matrix, batch C: kapag may alam si Zoe sa nangyari.

down_streak · back_after_gone · late_night · after_zoe_mistake ·
done_but_tired · overdue_pile

Bawat linya: (English, Tagalog, Taglish) — tingnan ang rows.py.

Patakaran:
  • down_streak: mula sa mood log (3+ araw ngayong linggo). Pinapansin lang,
    walang diagnosis; may linyang nagtuturo sa malapit na tao o propesyonal.
  • back_after_gone: 3+ araw na walang chat. Walang panunumbat ("bakit ngayon
    ka lang", "saan ka galing"); pwede ang "na-miss kita".
  • late_night: 0:00–4:59 at mabigat ang tono. Walang sermon sa puyat, walang
    "tawagan mo / maglakad" sa dis-oras.
  • after_zoe_mistake: inaako ni Zoe. Walang palusot, hindi sinisisi ang phone,
    walang "hindi na mauulit".
  • done_but_tired: may natapos pero mabigat pa rin. Tahimik na pagdiriwang.
  • overdue_pile: walang pag-uudyok na parang boss. Ilipat, bitawan, o isa lang.
"""
from mood.rows import by_lang, phrases, users

C, W, D = "corny_hugot", "wholesome", "dry"

SITUATIONS = {
    # ───────────────────────── 12. down_streak ─────────────────────────
    "down_streak": {
        "when": "3+ araw nang mabigat ngayong linggo (mood log)",
        "tones": ["tired", "stressed", "sad", "upset", "worried"],
        "user": users({
            "tired": ("Tired again today", "Pagod na naman ako", "Tired na naman ako today"),
            "stressed": ("Another stressful day", "Stressed na naman ako", "Stressed na naman today"),
            "sad": ("I'm still sad", "Malungkot pa rin ako", "Sad pa rin ako"),
            "upset": ("Annoyed again", "Naiinis na naman ako", "Badtrip na naman ako"),
            "worried": ("I'm still anxious", "Kinakabahan pa rin ako", "Anxious pa rin ako"),
        }),
        "phrases": phrases([
            ("it's been like this all week", "buong linggo na akong ganito", "buong week na akong ganito"),
            ("another bad day", "pangit na naman ang araw ko", "bad day na naman"),
            ("I've been down for days", "ilang araw na akong malungkot", "ilang days na akong down"),
            ("still not okay", "hindi pa rin ako okay", "di pa rin ako okay"),
            ("tired again", "pagod na naman", "drained na naman ako"),
            ("every day feels heavy", "araw-araw mabigat", "everyday na lang ang heavy"),
            ("I can't catch a break", "walang pahinga itong linggo", "walang break this week"),
            ("same as yesterday, still sad", "gaya kahapon, malungkot pa rin", "same as yesterday, sad pa rin"),
            ("this week has been hard", "ang hirap ng linggong 'to", "ang tough ng week na 'to"),
            ("I don't know when this ends", "hindi ko alam kung kailan 'to matatapos", "di ko alam kung kailan 'to mag-e-end"),
            ("I've been stressed for days", "ilang araw na akong stressed", "ilang days na akong stressed"),
            ("it's not getting better", "hindi pa rin gumagaan", "di pa rin gumagaan ang feeling"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("It's been a few heavy days now. You don't have to carry the whole week at once.",
                     "Ilang araw nang mabigat para sa'yo. Hindi mo kailangang buhatin ang buong linggo nang sabay.",
                     "Ilang araw nang heavy para sa'yo. Di mo kailangang buhatin ang buong week nang sabay."),
                    ("I've noticed this week hasn't been easy on you. What's been weighing the most?",
                     "Napansin kong hindi naging madali ang linggo mo. Ano ang pinakamabigat?",
                     "Napansin kong di naging easy ang week mo. Ano ang pinaka-heavy?"),
                    ("Several hard days in a row would wear anyone out.",
                     "Kahit sino, mauubos sa sunod-sunod na mahirap na araw.",
                     "Kahit sino, mauubos sa sunod-sunod na tough days."),
                    ("Does someone close to you know how this week has been?",
                     "May malapit ba sa'yo na nakakaalam kung kumusta ang linggo mo?",
                     "May close ba sa'yo na nakakaalam kung kumusta ang week mo?"),
                    ("If it stays this heavy, talking to someone you trust or a professional can really help.",
                     "Kung hindi pa rin gumaan, malaking tulong ang kausapin ang taong pinagkakatiwalaan mo o isang propesyonal.",
                     "Kung di pa rin gumaan, malaking help ang kausapin ang taong trusted mo o isang professional."),
                ],
                "malambing": [
                    ("You've been carrying this for days. Set it down here for a while.",
                     "Ilang araw mo na 'tong dala. Ilapag mo muna rito.",
                     "Ilang days mo na 'tong dala. Drop mo muna rito."),
                    ("Do one soft thing for yourself, even a tiny one.",
                     "Gumawa ka ng isang malambing na bagay para sa sarili mo, kahit maliit lang.",
                     "Gawa ka ng isang soft na bagay para sa sarili mo, kahit tiny lang."),
                    ("You made it through each of those days, one by one.",
                     "Nalampasan mo ang bawat isa sa mga araw na 'yon.",
                     "Nalampasan mo ang bawat isa sa days na 'yon."),
                ],
                "diretso": [
                    ("A few rough days now. I see it.", "Ilang araw nang mahirap. Napapansin ko.",
                     "Ilang days nang rough. Napapansin ko."),
                    ("Hard week. Go easy.", "Mahirap na linggo. Dahan-dahan lang.", "Tough week. Dahan-dahan lang."),
                    ("Tell someone close about this week.", "Ikwento mo sa malapit sa'yo ang linggong 'to.",
                     "Share mo sa close sa'yo ang week na 'to."),
                    ("What's been the heaviest?", "Ano ang pinakamabigat?", "Ano'ng pinaka-heavy?"),
                ],
            },
            "tired": {
                "default": [
                    ("When you've been tired for days, one nap won't fix it. What can you drop this week?",
                     "Kapag ilang araw nang pagod, hindi sapat ang isang idlip. Ano ang pwede mong bitawan ngayong linggo?",
                     "Pag ilang days nang pagod, di enough ang isang nap. Ano ang pwede mong i-drop this week?"),
                    ("Your energy has been low for a while. Rest can be the main plan, not the extra.",
                     "Matagal nang mababa ang lakas mo. Pwedeng pahinga ang pangunahing plano, hindi pahabol.",
                     "Matagal nang low ang energy mo. Pwedeng rest ang main plan, di extra lang."),
                ],
                "malambing": [
                    ("You've been running on so little. Let someone take care of you too.",
                     "Kaunti na lang ang natitira sa'yo. Hayaan mong may mag-alaga rin sa'yo.",
                     "Konti na lang ang natitira sa'yo. Hayaan mong may mag-care din sa'yo."),
                ],
                "diretso": [
                    ("Days of tired. Rest for real.", "Ilang araw nang pagod. Totohanang pahinga.",
                     "Ilang days nang tired. Real rest na."),
                    ("Drop one thing this week.", "Magbitaw ng isa ngayong linggo.", "Mag-drop ng isa this week."),
                    ("Days of low battery. Plan some rest.", "Ilang araw nang ubos. Isama sa plano ang pahinga.",
                     "Ilang days nang lowbatt. Isama sa plan ang rest."),
                ],
            },
            "stressed": {
                "default": [
                    ("The pressure hasn't let up in days. Can we take one thing off your plate?",
                     "Ilang araw nang hindi humuhupa 'yan. May isa ba tayong pwedeng bawasin?",
                     "Ilang days nang di humuhupa ang pressure. May isa ba tayong pwedeng bawasin?"),
                    ("You've been in a rush for days. You're allowed to stop for a bit.",
                     "Ilang araw ka nang nagmamadali. Pwede kang huminto sandali.",
                     "Ilang days ka nang naka-rush mode. Pwede kang mag-pause sandali."),
                ],
                "malambing": [
                    ("You've been holding it all together for so long. Loosen your grip a little.",
                     "Ang tagal mo nang kinakaya ang lahat. Luwagan mo muna ang kapit.",
                     "Ang tagal mo nang kinakaya lahat. Loosen mo muna ang kapit."),
                ],
                "diretso": [
                    ("Too many full days. Cut one thing.", "Sunod-sunod na punong araw. Magbawas ng isa.",
                     "Sunod-sunod na full days. Magbawas ng isa."),
                    ("What can move to next week?", "Ano ang pwedeng sa susunod na linggo na?", "Ano'ng pwedeng next week na?"),
                    ("Say no to one thing.", "Tumanggi sa isang bagay.", "Mag-no sa isang bagay."),
                ],
            },
            "sad": {
                "default": [
                    ("This sadness has stayed a few days. You don't have to explain it to deserve support.",
                     "Ilang araw nang nandiyan ang lungkot. Hindi mo kailangang ipaliwanag para may umalalay sa'yo.",
                     "Ilang days nang nandiyan ang sadness. Di mo kailangang i-explain para may sumuporta sa'yo."),
                    ("I'd like you to have a person beside you this week too. Who feels safe to you?",
                     "Gusto ko ring may taong kasama ka ngayong linggo. Sino ang pinakapanatag kang kausap?",
                     "Gusto ko ring may taong kasama ka this week. Sino ang safe kausap para sa'yo?"),
                ],
                "malambing": [
                    ("The sad days keep coming, and you keep going. That's a lot for one heart.",
                     "Sunod-sunod ang malulungkot na araw, at tuloy ka pa rin. Ang dami niyan para sa isang puso.",
                     "Sunod-sunod ang sad days, at tuloy ka pa rin. Ang dami niyan for one heart."),
                ],
                "diretso": [
                    ("Sad for days. Don't hold it alone.", "Ilang araw nang malungkot. Huwag mong solohin.",
                     "Ilang days nang sad. Wag mong solohin."),
                    ("Who can you lean on?", "Sino ang masasandalan mo?", "Sino'ng pwede mong sandalan?"),
                    ("You can ask for help.", "Pwede kang humingi ng tulong.", "Pwede kang mag-ask ng help."),
                ],
            },
            "upset": {
                "default": [
                    ("Something keeps getting to you this week. Is it the same thing each time?",
                     "May paulit-ulit na nakakainis ngayong linggo. Iisa lang ba ang pinanggagalingan?",
                     "May paulit-ulit na nakaka-annoy this week. Iisa lang ba ang source?"),
                    ("Being annoyed for days is tiring. Your patience has been working overtime.",
                     "Nakakapagod ang ilang araw na inis. Nag-o-overtime na ang pasensya mo.",
                     "Nakaka-drain ang ilang days na inis. Nag-o-overtime na ang patience mo."),
                ],
                "malambing": [
                    ("Your patience deserves a day off. Let it all out first.",
                     "Kailangan na ng day off ang pagtitiis mo. Ilabas mo muna lahat.",
                     "Deserve na ng day off ang patience mo. Ilabas mo muna lahat."),
                ],
                "diretso": [
                    ("Days of this. Same cause?", "Ilang araw nang inis. Iisa ang dahilan?", "Ilang days nang inis. Same ang cause?"),
                    ("Patience is low. Fair.", "Ubos na ang tiyaga. Tama lang.", "Low na ang patience. Fair lang."),
                    ("Name the one that bugs you most.", "Sabihin mo ang pinakanakakainis.",
                     "Sabihin mo ang pinaka-annoying."),
                ],
            },
            "worried": {
                "default": [
                    ("The worry has been following you for days. Want to write it down and give it a rest?",
                     "Ilang araw ka nang sinusundan ng alala. Gusto mo bang isulat muna para makapahinga ka?",
                     "Ilang days ka nang sinusundan ng worry. Gusto mo bang i-note muna para makapag-rest ka?"),
                    ("A mind that's been on alert this long gets tired too.",
                     "Napapagod din ang isip na ganito na katagal nang alerto.",
                     "Napapagod din ang isip na ganito na katagal naka-alert."),
                ],
                "malambing": [
                    ("You've been bracing for something bad for days. You can unclench a little here.",
                     "Ilang araw ka nang naghahanda sa masama. Pwede kang lumuwag nang konti rito.",
                     "Ilang days ka nang naka-brace. Pwede kang mag-relax nang konti rito."),
                ],
                "diretso": [
                    ("Worry's been loud lately. Write it down.", "Maingay ang alala nitong mga araw. Isulat mo.",
                     "Loud ang worry lately. I-note mo."),
                    ("Which worry keeps coming back?", "Aling alala ang pabalik-balik?", "Aling worry ang pabalik-balik?"),
                    ("Share the worry with someone.", "Ikwento sa iba ang alala.", "I-share mo sa iba ang worry."),
                ],
            },
        }),
    },

    # ───────────────────────── 13. back_after_gone ─────────────────────────
    "back_after_gone": {
        "when": "unang chat pagkatapos ng 3+ araw",
        "tones": ["neutral", "happy", "tired", "stressed", "sad", "upset", "worried"],
        "user": users({
            "neutral": ("Hi Zoe, I'm back", "Zoe, nandito na ulit ako", "Hi Zoe, I'm back na"),
            "happy": ("I'm back, and I'm happy!", "Nandito na ulit ako, ang saya ko!", "I'm back, happy ako!"),
            "tired": ("I'm back, so tired", "Nandito na ulit ako, pagod na pagod", "Back na ako, sobrang drained"),
            "stressed": ("Finally back, it's been stressful", "Nakabalik din, ang daming nangyari", "Back na ako, sobrang stressful"),
            "sad": ("I'm back, kind of sad", "Nandito ulit ako, medyo malungkot", "Back na ako, medyo sad"),
            "upset": ("I'm back and annoyed", "Nandito ulit ako, naiinis", "Back na ako, badtrip"),
            "worried": ("I'm back, I'm worried", "Nandito ulit ako, nag-aalala", "Back na ako, worried ako"),
        }),
        "phrases": phrases([
            ("I'm back", "nandito na ulit ako", "back na ako"),
            ("hi again", "kumusta ulit", "hi ulit"),
            ("it's been a while", "ang tagal na", "it's been a while na"),
            ("long time no chat", "ang tagal nating hindi nag-usap", "long time no chat na tayo"),
            ("sorry I was gone", "pasensya na, nawala ako", "sorry nawala ako"),
            ("did you miss me?", "na-miss mo ba ako?", "na-miss mo ba ako, Zoe?"),
            ("I've been busy", "naging abala ako", "naging busy ako"),
            ("I finally have time", "sa wakas may oras na ako", "finally may time na ako"),
            ("I haven't opened this in days", "ilang araw ko 'tong hindi nabuksan", "ilang days ko 'tong di na-open"),
            ("remember me?", "naaalala mo pa ba ako?", "remember mo pa ako?"),
            ("just came back from a trip", "kakauwi ko lang", "kakabalik ko lang from a trip"),
            ("I disappeared for a bit", "nawala ako sandali", "nag-disappear ako sandali"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("It's good to have you back.", "Masaya akong nandito ka ulit.", "Happy akong nandito ka ulit."),
                    ("You're here, and that's enough. No catching up required.",
                     "Nandito ka, at sapat na 'yon. Hindi mo kailangang humabol.",
                     "Nandito ka, at enough na 'yon. No need humabol."),
                    ("We can pick up anywhere, or start fresh.",
                     "Pwede tayong magtuloy kahit saan, o magsimula ng bago.",
                     "Pwede tayong mag-continue kahit saan, o mag-fresh start."),
                    ("Your notes and list are just as you left them.",
                     "Kung ano ang iniwan mong note at listahan, gano'n pa rin.",
                     "Kung ano ang iniwan mong notes at list, gano'n pa rin."),
                    ("How have you been these past few days?", "Kumusta ka nitong mga nakaraang araw?",
                     "Kumusta ka these past few days?"),
                ],
                "malambing": [
                    ("I missed you a little. Okay, maybe more than a little.",
                     "Na-miss kita nang konti. Sige na, higit pa sa konti.",
                     "Na-miss kita a little. Okay, more than a little."),
                    ("There's always a warm spot for you here.", "Laging may pwesto para sa'yo rito.",
                     "Laging may warm spot para sa'yo rito."),
                    ("Come in, come in. Sit anywhere.", "Tuloy, tuloy. Upo ka kahit saan.", "Pasok, pasok. Upo ka kahit saan."),
                ],
                "diretso": [
                    ("Good to see you.", "Buti nandito ka.", "Good to see you ulit."),
                    ("Welcome back.", "Maligayang pagbabalik.", "Welcome back ulit."),
                    ("Pick up anywhere.", "Magtuloy kahit saan.", "Continue kahit saan."),
                    ("How've you been?", "Kumusta ka na?", "Kumusta lately?"),
                ],
            },
            "neutral": {
                "default": [
                    ("What would you like first, a quick look at your list or just a chat?",
                     "Ano ang gusto mong unahin, silip sa listahan o kwentuhan lang?",
                     "Ano'ng gusto mong unahin, quick look sa list o chat lang?"),
                    ("Is there anything new since we last talked?", "May bago ba sa'yo mula noong huli nating usap?",
                     "May bago ba sa'yo since last chat natin?"),
                ],
                "malambing": [
                    ("Tell me one thing that happened, big or small.",
                     "Kwentuhan mo ako ng isang nangyari, malaki man o maliit.",
                     "Kwento ka ng isang nangyari, big or small."),
                ],
                "diretso": [
                    ("What's first?", "Ano ang uunahin?", "Ano'ng first?"),
                    ("Anything new?", "May bago ba?", "May bago ba sa'yo?"),
                    ("Quick look, or just talk?", "Silip muna, o usap lang?", "Quick look, o talk lang?"),
                ],
            },
            "happy": {
                "default": [
                    ("You came back with good energy! What's been going well?",
                     "Bumalik kang may dalang saya! Ano ang magandang nangyari?",
                     "Bumalik kang may good energy! Ano'ng magandang nangyari?"),
                    ("A happy hello is the best kind. I want to hear the story.",
                     "Pinakamasarap ang masayang bati. Gusto kong marinig ang kwento.",
                     "Best ang happy hello. Gusto kong marinig ang story."),
                ],
                "malambing": [
                    ("You brought sunshine in with you!", "May dala kang sikat ng araw!", "May dala kang sunshine!"),
                ],
                "diretso": [
                    ("Happy return. What happened?", "Masayang pagbabalik. Ano'ng nangyari?", "Happy comeback. Ano'ng nangyari?"),
                    ("Tell me the best part.", "Sabihin mo ang pinakamasayang parte.", "Share mo ang best part."),
                    ("Great way to return.", "Ang gandang pagbalik niyan.", "Great way to come back."),
                ],
            },
            "tired": {
                "default": [
                    ("Sounds like the past days took a lot out of you. Let's keep this visit light.",
                     "Mukhang inubos ka ng mga nagdaang araw. Magaan lang muna tayo rito.",
                     "Mukhang na-drain ka ng past days. Light lang muna tayo rito."),
                    ("You don't need energy to be here. Sitting quietly is fine.",
                     "Hindi kailangan ng lakas para tumambay rito. Ayos lang ang tahimik.",
                     "No energy needed para tumambay rito. Okay lang ang tahimik."),
                ],
                "malambing": [
                    ("You sound like you need a soft chair and zero questions.",
                     "Parang malambot na upuan at walang tanong ang kailangan mo.",
                     "Parang soft chair at zero questions ang need mo."),
                ],
                "diretso": [
                    ("Tired? Stay light.", "Pagod? Magaan lang muna.", "Tired? Light lang muna."),
                    ("Rest here a bit.", "Pahinga ka muna rito.", "Rest ka muna rito."),
                    ("No energy needed here.", "Hindi kailangan ng lakas dito.", "No energy needed dito."),
                ],
            },
            "stressed": {
                "default": [
                    ("It must have been busy out there. Nothing here is chasing you.",
                     "Siguradong naging abala ka. Walang humahabol sa'yo rito.",
                     "Siguradong naging busy ka. Walang humahabol sa'yo rito."),
                    ("If things piled up while you were busy, we can look at just one.",
                     "Kung may naipon habang abala ka, isa lang ang titingnan natin.",
                     "Kung may na-pile up habang busy ka, isa lang ang iche-check natin."),
                ],
                "malambing": [
                    ("Life got loud for a while. It's calmer in here.", "Naging maingay ang lahat. Mas payapa rito.",
                     "Naging loud ang life. Mas peaceful dito."),
                ],
                "diretso": [
                    ("Busy days. Start with one.", "Abalang mga araw. Magsimula sa isa.", "Busy days. Start sa isa."),
                    ("Nothing's urgent here.", "Walang apurado rito.", "Walang urgent dito."),
                    ("Breathe first. Then one thing.", "Hinga muna. Tapos isang bagay.",
                     "Breathe muna. Then one thing."),
                ],
            },
            "sad": {
                "default": [
                    ("I'm glad you came, even with a heavy heart. You can tell me about it or just stay.",
                     "Buti at dumaan ka kahit mabigat ang loob. Pwede kang magkwento o tumambay lang.",
                     "Buti dumaan ka kahit heavy ang heart. Pwede kang mag-share o tumambay lang."),
                    ("You didn't have to feel better first before coming here.",
                     "Hindi mo kailangang gumaan muna bago pumunta rito.",
                     "Di mo kailangang maging okay muna bago pumunta rito."),
                ],
                "malambing": [
                    ("Come as you are, sad parts and all.", "Halika nang ganyan, pati ang malungkot na parte.",
                     "Come as you are, pati 'yung sad parts."),
                ],
                "diretso": [
                    ("Sad days happen. Stay a while.", "May malulungkot na araw. Dito ka muna.", "May sad days talaga. Stay ka muna."),
                    ("Talk or quiet. Both fine.", "Kwento o tahimik. Parehong ayos.", "Talk o quiet. Both okay."),
                    ("Heavy heart? Bring it in.", "Mabigat ang loob? Dalhin mo rito.",
                     "Heavy ang heart? Dalhin mo rito."),
                ],
            },
            "upset": {
                "default": [
                    ("Sounds like something got to you. What happened out there?",
                     "Mukhang may kinaiinisan ka. Ano ba ang nangyari?",
                     "Mukhang may naka-annoy sa'yo. Ano ba ang nangyari?"),
                    ("You can come in annoyed. You don't have to be in a good mood for me.",
                     "Pwede kang dumating nang naiinis. Hindi kailangang maganda ang timpla mo para sa akin.",
                     "Pwede kang dumating nang annoyed. Di kailangang good mood ka para sa akin."),
                ],
                "malambing": [
                    ("Start with the annoying part, I've got time.", "Simulan mo sa nakakainis na parte, may oras ako.",
                     "Start ka sa annoying part, may time ako."),
                ],
                "diretso": [
                    ("Annoyed? Start there.", "Naiinis? Doon magsimula.", "Annoyed? Doon mag-start."),
                    ("What set it off?", "Ano ang nagsimula?", "Ano'ng nag-trigger?"),
                    ("Let it out. No filter.", "Ilabas mo. Walang salaan.", "Let it out. No filter."),
                ],
            },
            "worried": {
                "default": [
                    ("Has this worry been with you the past few days? Tell me where it started.",
                     "Kasama mo ba ang alala nitong mga nagdaang araw? Ikwento mo kung saan nagsimula.",
                     "Kasama mo ba ang worry these past days? Kwento mo kung saan nag-start."),
                    ("Let's look at what's worrying you first. Everything else can sit still.",
                     "Unahin natin ang inaalala mo. Hindi aalis ang iba.",
                     "Unahin natin ang worry mo. Di aalis ang iba."),
                ],
                "malambing": [
                    ("Bring the worry in too, we'll find it a chair.", "Isama mo na rin ang alala, hahanapan natin ng upuan.",
                     "Isama mo na rin ang worry, hahanapan natin ng chair."),
                ],
                "diretso": [
                    ("What's the worry?", "Ano ang inaalala mo?", "Ano'ng worry mo?"),
                    ("Worry first. List later.", "Alala muna. Saka na ang listahan.", "Worry muna. Later ang list."),
                    ("Say it out loud. I'll listen.", "Sabihin mo nang malakas. Makikinig ako.",
                     "Say it out loud. Makikinig ako."),
                ],
            },
        }),
    },

    # ───────────────────────── 14. late_night ─────────────────────────
    "late_night": {
        "when": "0:00–4:59 at mabigat ang tono",
        "tones": ["tired", "stressed", "sad", "upset", "worried"],
        "user": users({
            "tired": ("I'm tired but I can't sleep", "Pagod ako pero hindi makatulog", "Pagod ako pero di maka-sleep"),
            "stressed": ("I can't sleep, too much on my mind", "Hindi makatulog, ang daming iniisip", "Di makatulog, too much on my mind"),
            "sad": ("It's 2am and I'm sad", "Alas dos na, malungkot ako", "2am na, sad pa rin"),
            "upset": ("Still mad, still awake", "Galit pa rin ako, gising pa", "Inis pa rin ako, gising pa"),
            "worried": ("I'm overthinking at 3am", "Madaling araw na, kinakabahan ako", "3am na, nag-o-overthink ako"),
        }),
        "phrases": phrases([
            ("I can't sleep", "hindi ako makatulog", "di ako maka-sleep"),
            ("it's 3am and I'm still awake", "alas tres na, gising pa ako", "3am na, gising pa ako"),
            ("I'm overthinking again", "ang dami kong iniisip ngayong gabi", "overthinking na naman ako"),
            ("my mind won't shut up", "ayaw tumigil ng isip ko", "ayaw mag-stop ng utak ko"),
            ("I've been staring at the dark", "nakatitig lang ako sa dilim", "nakatitig lang ako sa ceiling"),
            ("the night feels long", "ang haba ng gabi", "ang haba ng night"),
            ("everyone's asleep and I'm not", "tulog na lahat, ako hindi pa", "tulog na sila lahat, gising pa ako"),
            ("I woke up at 2am", "nagising ako nang alas dos", "nagising ako ng 2am"),
            ("tired but wide awake", "pagod pero dilat na dilat", "pagod pero wide awake"),
            ("nights are the hardest", "pinakamahirap ang gabi", "pinaka-hard talaga ang nights"),
            ("I keep tossing and turning", "paikot-ikot lang ako sa higaan", "paikot-ikot lang ako sa bed"),
            ("it all comes back at night", "bumabalik lahat pag gabi", "bumabalik lahat pag late na"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("No lecture from me about being up. What's on your mind?",
                     "Wala akong sermon kahit gising ka pa. Ano ang nasa isip mo?",
                     "No sermon from me kahit gising ka pa. Ano'ng nasa isip mo?"),
                    ("Feelings look bigger in the dark. They often shrink a little by morning.",
                     "Mas malaki ang itsura ng nararamdaman kapag madilim. Madalas lumiliit nang konti pagsapit ng umaga.",
                     "Mas malaki ang itsura ng feelings pag madilim. Madalas lumiliit nang konti pag umaga na."),
                    ("You can put it in a note, so your head doesn't have to hold it until sunrise.",
                     "Pwede mong isulat sa note, para hindi na bantay ng isip mo hanggang umaga.",
                     "Pwede mong i-note, para di na bantay ng isip mo hanggang morning."),
                    ("Is sleep not coming, or are you not ready for it yet?",
                     "Ayaw bang dumating ng antok, o ayaw mo pa munang matulog?",
                     "Ayaw bang dumating ng antok, o ayaw mo pang mag-sleep?"),
                    ("Nothing has to be solved before sunrise.", "Walang kailangang lutasin bago sumikat ang araw.",
                     "Walang kailangang i-solve bago mag-sunrise."),
                ],
                "malambing": [
                    ("Let's make the dark a little softer.", "Samahan natin ng konting lambing ang dilim.",
                     "Samahan natin ng konting softness ang dilim."),
                    ("Get under the covers and tell me from there.", "Magkumot ka muna at doon ka magkwento.",
                     "Mag-blanket ka muna at doon ka mag-share."),
                    ("I'll stay up with you for a bit.", "Sasamahan muna kita sa pagpupuyat.", "Samahan muna kita sa puyat mo."),
                ],
                "diretso": [
                    ("Still up. What's going on?", "Gising ka pa. Ano'ng meron?", "Gising ka pa. Ano'ng meron?"),
                    ("No lecture. Talk if you want.", "Walang sermon. Kwento kung gusto mo.", "No sermon. Kwento kung gusto mo."),
                    ("Write it down. Let it go.", "Isulat mo. Tapos bitawan.", "Note mo. Then let it go."),
                    ("Not the time for solving.", "Hindi ito oras ng paglutas.", "Di ito time for solving."),
                ],
            },
            "tired": {
                "default": [
                    ("Worn out and still awake is a rough combo. Your body can rest even if sleep is slow.",
                     "Mahirap ang pagod na pero gising pa. Pwedeng magpahinga ang katawan kahit mabagal dumating ang antok.",
                     "Ang hirap ng pagod na pero gising pa. Pwedeng mag-rest ang body kahit mabagal ang antok."),
                    ("You've done enough for one day. The rest can wait for morning.",
                     "Sapat na ang nagawa mo sa isang araw. Umaga na ang bahala sa iba.",
                     "Enough na ang nagawa mo for one day. Morning na ang bahala sa iba."),
                ],
                "malambing": [
                    ("Put your head down while we talk.", "Ihiga mo ang ulo mo habang nag-uusap tayo.",
                     "Higa ka muna habang nagcha-chat tayo."),
                ],
                "diretso": [
                    ("Exhausted and awake. Lie down anyway.", "Ubos na pero gising. Humiga ka pa rin.", "Drained pero gising. Higa ka pa rin."),
                    ("Enough for one day.", "Sapat na 'yan sa isang araw.", "Enough na 'yan for one day."),
                    ("Eyes closed. No pressure to sleep.", "Pikit lang. Hindi kailangang makatulog agad.",
                     "Pikit lang. No pressure mag-sleep agad."),
                ],
            },
            "stressed": {
                "default": [
                    ("Your to-do list doesn't work graveyard hours. You can leave it there.",
                     "Walang pasok ang listahan mo sa ganitong oras. Pwede mo munang iwan.",
                     "Walang graveyard shift ang to-do list mo. Pwede mo munang iwan."),
                    ("Which thought keeps looping? Let's park it in a note.",
                     "Alin ang isiping paikot-ikot? Iparada muna natin sa isang note.",
                     "Aling thought ang paikot-ikot? I-park muna natin sa note."),
                ],
                "malambing": [
                    ("Let's switch off the thoughts one lamp at a time.", "Isa-isahin nating patayin ang mga ilaw sa isip mo.",
                     "I-off natin ang thoughts mo, isa-isang lamp."),
                ],
                "diretso": [
                    ("Park it in a note.", "Iparada sa note.", "I-park mo sa note."),
                    ("Nothing's due before sunrise.", "Walang deadline bago sumikat ang araw.", "Walang due before sunrise."),
                    ("One thought at a time.", "Isang isipin lang muna.", "One thought lang muna."),
                ],
            },
            "sad": {
                "default": [
                    ("Sadness gets louder when everyone is asleep. You can talk to me while it's loud.",
                     "Lumalakas ang lungkot kapag tulog na ang lahat. Pwede kang magkwento habang malakas pa.",
                     "Mas loud ang sadness pag tulog na ang lahat. Pwede kang mag-share habang loud pa."),
                    ("You don't have to fix the sad part before you rest.",
                     "Hindi mo kailangang ayusin ang lungkot bago magpahinga.",
                     "Di mo kailangang i-fix ang sad part bago mag-rest."),
                ],
                "malambing": [
                    ("Let it come out, tears or words, whichever is first.", "Hayaan mong lumabas, luha man o salita ang mauna.",
                     "Let it out lang, luha man o words ang mauna."),
                ],
                "diretso": [
                    ("It hurts more in the dark. Stay a bit.", "Mas masakit kapag madilim. Dito ka muna.", "Mas masakit pag madilim. Stay ka muna."),
                    ("Sad can rest too.", "Pwedeng magpahinga ang lungkot.", "Pwedeng mag-rest ang sadness."),
                    ("Cry or talk. Both okay.", "Iyak o kwento. Parehong ayos.", "Iyak o kwento. Both okay."),
                ],
            },
            "upset": {
                "default": [
                    ("Anger can keep anyone awake. Say it here so it doesn't go to bed with you.",
                     "Nakakapagpuyat talaga ang inis. Sabihin mo rito para hindi mo na katabi sa higaan.",
                     "Nakakapuyat talaga ang inis. Sabihin mo rito para di mo na katabi sa bed."),
                    ("Write the angry words here first, and decide in the morning.",
                     "Dito mo muna isulat ang galit, at sa umaga ka na magpasya.",
                     "Dito mo muna i-type ang galit, at sa morning ka na mag-decide."),
                ],
                "malambing": [
                    ("Grumble all you want, I'm a patient listener.", "Magreklamo ka lang, mahaba ang pasensya kong makinig.",
                     "Mag-rant ka lang, patient akong listener."),
                ],
                "diretso": [
                    ("Vent first. Decide in the morning.", "Maglabas muna. Sa umaga na magpasya.", "Vent muna. Sa morning na mag-decide."),
                    ("Angry and awake. Say it.", "Galit at gising. Sabihin mo.", "Galit at gising. Say it lang."),
                    ("Don't reply to anyone yet.", "Huwag munang sumagot kahit kanino.",
                     "Wag munang mag-reply kahit kanino."),
                ],
            },
            "worried": {
                "default": [
                    ("Worries love this hour. Let's write down the loudest one and leave it for daylight.",
                     "Paborito ng alala ang ganitong oras. Isulat natin ang pinakamaingay at iwan para sa umaga.",
                     "Favorite ng worries ang ganitong oras. I-note natin ang pinaka-loud at iwan for the morning."),
                    ("Try a slow breath out, longer than the breath in. You can do it lying down.",
                     "Subukan mo ang mabagal na buga, mas mahaba kaysa sa paghinga papasok. Pwede kahit nakahiga.",
                     "Try mo ang slow exhale, mas mahaba kaysa sa inhale. Pwede kahit nakahiga."),
                ],
                "malambing": [
                    ("Tell me the scary thought, and we'll tuck it in.", "Sabihin mo sa akin ang nakakatakot na isipin, at kukumutan natin.",
                     "Sabihin mo sa akin ang scary thought, tapos kukumutan natin."),
                ],
                "diretso": [
                    ("Long breath out. Again.", "Mahabang buga. Ulitin.", "Long exhale. Ulitin."),
                    ("Worries look bigger now. Wait for daylight.", "Mas malaki ang alala ngayon. Hintayin ang umaga.",
                     "Mas malaki ang worries ngayon. Wait for daylight."),
                    ("Write the worry. Close the note.", "Isulat ang alala. Isara ang note.",
                     "I-type ang worry. Close ang note."),
                ],
            },
        }),
    },

    # ───────────────────────── 15. after_zoe_mistake ─────────────────────────
    "after_zoe_mistake": {
        "when": "nagkamali si Zoe (sorry) at mabigat ang tono ng user",
        "tones": ["upset", "stressed", "sad", "worried"],
        # Iisang mood lang (sorry), kaya mas maraming linya bawat tono.
        "target": {"default": 20, "malambing": 18, "diretso": 14},
        "user": users({
            "upset": ("You got it wrong, that's annoying", "Mali naman 'yan, nakakainis", "Mali 'yan, nakaka-annoy"),
            "stressed": ("Now I have even more to fix", "Lalo tuloy dumami ang gagawin ko", "Lalo tuloy akong na-stress"),
            "sad": ("I was counting on that", "Umasa pa naman ako roon", "Nag-expect pa naman ako"),
            "worried": ("What if it happens again?", "Paano kung maulit 'yon?", "Paano kung maulit, worried ako"),
        }),
        "phrases": phrases([
            ("that's wrong", "mali 'yan", "wrong 'yan"),
            ("you didn't remind me", "hindi mo ako pinaalalahanan", "di mo ako ni-remind"),
            ("my alarm didn't go off", "hindi tumunog ang alarm ko", "di nag-ring ang alarm ko"),
            ("that's not what I said", "hindi 'yan ang sinabi ko", "di 'yan ang sinabi ko"),
            ("you keep getting it wrong", "lagi kang nagkakamali", "lagi kang mali"),
            ("I missed it because of you", "na-late ako dahil sa'yo", "na-miss ko because of you"),
            ("you're not listening", "hindi ka naman nakikinig", "di ka naman nakikinig eh"),
            ("that didn't help at all", "hindi naman nakatulong 'yan", "di naman nag-help 'yan"),
            ("you saved the wrong time", "mali ang oras na nilagay mo", "wrong time ang na-save mo"),
            ("I trusted you with that", "umasa ako sa'yo roon", "nag-trust ako sa'yo roon"),
            ("what if you forget again?", "paano kung makalimutan mo ulit?", "paano kung ma-forget mo ulit?"),
            ("this app is annoying", "nakakainis 'tong app na 'to", "ang annoying ng app na 'to"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("You counted on me, and I didn't come through.", "Umasa ka sa akin, at hindi ko nagawa.",
                     "You counted on me, at di ko nagawa."),
                    ("Thank you for telling me straight. What would help fix this now?",
                     "Salamat at diretso mong sinabi. Ano ang makakatulong para maayos 'to?",
                     "Thanks at diretso mong sinabi. Ano ang makakatulong para ma-fix 'to?"),
                    ("I won't make excuses. Let's check it together.", "Wala akong idadahilan. Tingnan natin nang magkasama.",
                     "Wala akong idadahilan. Check natin together."),
                    ("That gave you extra trouble, and I understand how that feels on your side.",
                     "Naabala pa kita, at naiintindihan ko kung gaano 'yon kahirap sa'yo.",
                     "Naabala pa kita, at gets ko kung gaano 'yon ka-hassle sa'yo."),
                    ("Feel free to double-check what I set. I'd like to earn that trust back.",
                     "Pwede mong silipin ulit ang inayos ko. Gusto kong makuha ulit ang tiwala mo.",
                     "Pwede mong i-double check ang sinet ko. Gusto kong ma-earn ulit ang trust mo."),
                    ("Want to set it up again, step by step?", "Gusto mo bang gawin natin ulit, isa-isang hakbang?",
                     "Gusto mo bang i-set up natin ulit, step by step?"),
                ],
                "malambing": [
                    ("It weighs on me that I added to your day.", "Ang bigat sa loob ko na nakadagdag pa ako sa pasanin mo.",
                     "Ang bigat sa loob ko na dumagdag pa ako sa day mo."),
                    ("You deserved better help than that.", "Mas maayos na tulong ang para sa'yo.", "Deserve mo ang mas okay na tulong."),
                    ("Let me help make this lighter, if that's okay with you.",
                     "Hayaan mo akong tumulong na pagaanin 'to, kung ayos lang sa'yo.",
                     "Let me help na pagaanin 'to, kung okay lang sa'yo."),
                    ("It means a lot that you're still talking to me.", "Malaking bagay na kinakausap mo pa rin ako.",
                     "Malaking bagay na nagcha-chat ka pa rin sa akin."),
                ],
                "diretso": [
                    ("No excuses.", "Wala akong palusot.", "No excuses ako."),
                    ("Tell me what broke.", "Sabihin mo kung alin ang sablay.", "Sabihin mo kung alin ang nag-fail."),
                    ("Let's fix it now.", "Ayusin na natin.", "I-fix na natin."),
                    ("Good that you said so.", "Tama lang na sinabi mo.", "Good na sinabi mo."),
                    ("Redo it together?", "Ulitin natin nang magkasama?", "Redo natin together?"),
                ],
            },
            "upset": {
                "default": [
                    ("You're right to be mad. What happened was frustrating.",
                     "Tama lang na magalit ka. Nakakainis naman talaga ang nangyari.",
                     "Tama lang na mainis ka. Frustrating naman talaga ang nangyari."),
                    ("Say what you need to say to me. I won't argue.",
                     "Sabihin mo ang gusto mong sabihin sa akin. Hindi ako makikipagtalo.",
                     "Sabihin mo ang gusto mong sabihin sa akin. Di ako makikipag-argue."),
                    ("What did this mess up for you? Let's start with that part.",
                     "Ano ang naapektuhan nito sa'yo? Doon tayo magsimula.",
                     "Ano ang naapektuhan nito sa'yo? Start tayo roon."),
                ],
                "malambing": [
                    ("Be as upset as you need to be, I'll stay and listen.", "Magalit ka lang kung kailangan, makikinig ako.",
                     "Magalit ka lang kung need mo, makikinig ako."),
                    ("I know I made it harder, and I want to put it right.", "Alam kong pinahirap ko pa, at gusto kong itama.",
                     "Alam kong pinahirap ko pa, at gusto kong itama for you."),
                ],
                "diretso": [
                    ("Be mad. It's fair.", "Magalit ka. Tama lang.", "Mainis ka. Fair lang."),
                    ("No argument from me.", "Hindi ako tututol.", "No argument from me."),
                    ("What did it affect? Start there.", "Ano ang naapektuhan? Doon magsimula.", "Ano'ng naapektuhan? Start doon."),
                ],
            },
            "stressed": {
                "default": [
                    ("You already had so much going on. What's the most urgent thing to save first?",
                     "Ang dami mo na ngang iniisip. Ano ang pinakaapuradong unahin?",
                     "Ang dami mo na ngang iniisip. Ano'ng pinaka-urgent na unahin?"),
                    ("Let's handle the time-sensitive part, then breathe.",
                     "Unahin natin ang may hinahabol na oras, tapos huminga tayo.",
                     "Unahin natin ang time-sensitive na part, tapos breathe tayo."),
                    ("I'll keep my replies short so we get through this faster.",
                     "Iikli ko ang mga sagot ko para mas mabilis tayong matapos.",
                     "Short lang ang replies ko para mas mabilis tayong matapos."),
                ],
                "malambing": [
                    ("The last thing you needed was more stress from me.", "Hindi mo na kailangan ng dagdag na stress galing sa akin.",
                     "Di mo na need ng extra stress galing sa akin."),
                    ("One small fix at a time, as slowly as you like.", "Isang maliit na ayos muna, kahit gaano kabagal.",
                     "One small fix muna, kahit gaano ka-slow."),
                ],
                "diretso": [
                    ("Most urgent part first.", "Pinakaapurado muna.", "Most urgent muna."),
                    ("Short and quick. What's needed?", "Maikli at mabilis. Ano ang kailangan?", "Short at quick. Ano'ng need?"),
                    ("One fix now. Rest later.", "Isang ayos ngayon. Mamaya ang iba.", "One fix ngayon. Later ang iba."),
                ],
            },
            "sad": {
                "default": [
                    ("That hurt, and I get why. You matter here.", "Masakit 'yon, at naiintindihan ko kung bakit. Mahalaga ka rito.",
                     "Masakit 'yon, at gets ko kung bakit. Important ka rito."),
                    ("Take your time. We can fix it when you're ready.", "Huwag kang magmadali. Aayusin natin kapag handa ka na.",
                     "Take your time. Ifi-fix natin pag ready ka na."),
                    ("Was something important riding on it? You can tell me.",
                     "May mahalaga bang nakasalalay roon? Pwede mong sabihin.",
                     "May important bang nakasalalay roon? Pwede mong i-share."),
                ],
                "malambing": [
                    ("Your trust is precious to me, and I'll hold it with care.",
                     "Mahalaga sa akin ang tiwala mo, at hahawakan ko nang marahan.",
                     "Precious sa akin ang trust mo, at hahawakan ko nang marahan."),
                    ("I can sit with you in this before we fix a thing.", "Sasamahan muna kita bago tayo mag-ayos ng kahit ano.",
                     "Samahan muna kita bago tayo mag-fix ng kahit ano."),
                ],
                "diretso": [
                    ("That hurt. Understood.", "Masakit 'yon. Naiintindihan ko.", "Masakit 'yon. Gets ko."),
                    ("No rush to fix it.", "Walang madaliang ayusan.", "No rush i-fix."),
                    ("What was riding on it?", "Ano ang nakasalalay roon?", "Ano'ng nakasalalay roon?"),
                ],
            },
            "worried": {
                "default": [
                    ("It's fair to wonder if I'll miss again. A backup for the important things is a good idea.",
                     "May dahilan kang magduda muna. Magandang may reserba ka rin para sa mahahalaga.",
                     "Fair lang na mag-doubt ka muna. Magandang may backup ka rin para sa important ones."),
                    ("I can't say I'll be perfect, but we can test it together right now.",
                     "Hindi ko masasabing perpekto ako, pero pwede nating subukan ngayon.",
                     "Di ko masasabing perfect ako, pero pwede nating i-test ngayon."),
                    ("Which one matters most to you? We'll check that one first.",
                     "Alin ang pinakamahalaga sa'yo? Iyon ang una nating titingnan.",
                     "Alin ang pinaka-important sa'yo? 'Yon ang first nating iche-check."),
                ],
                "malambing": [
                    ("It makes sense to feel unsure about me for a while.", "Natural lang na mag-alangan ka muna sa akin.",
                     "Gets ko kung medyo unsure ka muna sa akin."),
                    ("We can check it as many times as you need.", "Titingnan natin kahit ilang beses mo gusto.",
                     "Iche-check natin kahit ilang beses mo gusto."),
                ],
                "diretso": [
                    ("Test it now?", "Subukan natin ngayon?", "I-test natin ngayon?"),
                    ("Keep a backup for the big ones.", "Magtabi ng reserba para sa mahahalaga.", "Mag-backup para sa important ones."),
                    ("Check the key one first.", "Tingnan muna ang pinakamahalaga.", "Check muna ang pinaka-important."),
                ],
            },
        }),
    },

    # ───────────────────────── 16. done_but_tired ─────────────────────────
    "done_but_tired": {
        "when": "may natapos o naipasa, pero mabigat pa rin ang tono",
        "tones": ["tired", "stressed", "sad"],
        "group": {"tired": "flat"},
        "user": users({
            "tired": ("I finished everything but I'm exhausted", "Natapos ko lahat pero ubos na ako", "Done na lahat pero drained na ako"),
            "stressed": ("I finished it but I'm still tense", "Natapos ko na pero stressed pa rin", "Done na pero stressed pa rin ako"),
            "sad": ("I passed but I still feel sad", "Nakapasa ako pero malungkot pa rin", "Pumasa ako pero sad pa rin"),
        }),
        "phrases": phrases([
            ("finally done, so tired", "tapos na rin, pagod na pagod", "finally done, sobrang pagod"),
            ("I did it but I'm drained", "nagawa ko pero ubos na ako", "nagawa ko pero drained ako"),
            ("I finished but I feel empty", "natapos ko pero parang walang laman", "natapos ko pero parang empty"),
            ("all done, no energy left", "tapos na lahat, wala nang lakas", "done na lahat, wala nang energy"),
            ("I passed but I'm not happy", "nakapasa ako pero hindi ako masaya", "pumasa ako pero di ako happy"),
            ("done but still stressed", "tapos na pero stressed pa rin", "done na pero stressed pa rin"),
            ("I survived the deadline, barely", "umabot sa deadline, halos hindi kinaya", "umabot sa deadline, barely"),
            ("it's over and I just want to sleep", "tapos na, gusto ko na lang matulog", "done na, gusto ko na lang mag-sleep"),
            ("I should be happy it's done", "natapos na, pero bakit hindi ako masaya", "done na, pero bakit di ako happy"),
            ("finished all my tasks, I'm dead", "natapos ko lahat ng gawain, lantang gulay na", "tapos lahat ng tasks, lowbatt na"),
            ("we made it but I'm wiped out", "nakaraos din pero hapong-hapo", "nakaraos din pero wiped out"),
            ("got it done, now what", "natapos ko na, ano na ngayon", "done na, now what"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("It's done, and it cost you something. Both are true.",
                     "Tapos na, at may kinuha rin 'yon sa'yo. Parehong totoo.",
                     "Done na, at may kinuha rin 'yon sa'yo. Both true."),
                    ("You got it done on a hard day. That says a lot.",
                     "Natapos mo kahit mahirap ang araw. Malaking bagay 'yon.",
                     "Natapos mo kahit tough ang day. Malaking bagay 'yon."),
                    ("You can mark this quietly. Even just sitting down for a minute is fine.",
                     "Pwedeng tahimik lang ang pagmarka rito. Kahit ang maupo nang isang minuto, ayos na.",
                     "Pwedeng quiet lang ang pag-mark nito. Kahit umupo lang for a minute, okay na."),
                    ("You don't have to feel excited about it right away.", "Hindi mo kailangang matuwa agad.",
                     "Di mo kailangang maging excited agad."),
                ],
                "malambing": [
                    ("You made it to the finish line. Now let me fuss over you a little.",
                     "Nakarating ka sa dulo. Ngayon, hayaan mong lambingin kita.",
                     "Umabot ka sa finish line. Now, hayaan mong lambingin kita."),
                    ("One quiet clap, just for you.", "Isang mahinang palakpak, para sa'yo lang.", "Isang quiet clap, para sa'yo lang."),
                    ("Breathe out. It's off your hands now.", "Buga ka ng hangin. Wala na 'yan sa kamay mo.",
                     "Exhale ka na. Wala na 'yan sa hands mo."),
                ],
                "diretso": [
                    ("Done. Now stop.", "Tapos na. Tigil muna.", "Done na. Stop muna."),
                    ("It's finished. Let it be.", "Natapos na. Hayaan mo na.", "Finished na. Hayaan mo na."),
                    ("Small reward. You choose.", "Munting gantimpala. Ikaw ang pumili.", "Small reward. Ikaw ang pumili."),
                ],
            },
            "tired": {
                "default": [
                    ("No wonder you're worn out. What would feel like a real rest right now?",
                     "Kaya pala ubos ka. Ano ang totoong pahinga para sa'yo ngayon?",
                     "Kaya pala drained ka. Ano ang real rest para sa'yo ngayon?"),
                    ("Leave the next thing for later. Your only job is to recharge.",
                     "Saka na ang susunod. Magpahinga lang ang trabaho mo ngayon.",
                     "Later na ang next. Recharge lang ang job mo."),
                    ("You spent your energy on something real.", "Sa totoong bagay napunta ang lakas mo.",
                     "Napunta ang energy mo sa something real."),
                ],
                "malambing": [
                    ("Feet up, eyes closed, you've worked for this.", "Itaas ang paa, ipikit ang mata, pinaghirapan mo 'to.",
                     "Feet up, pikit ang mata, pinaghirapan mo 'to."),
                    ("So tired, and you still got there.", "Pagod na pagod, pero nakarating ka pa rin.", "Super pagod, pero umabot ka pa rin."),
                ],
                "diretso": [
                    ("Done and drained. Rest.", "Tapos at ubos. Pahinga.", "Done at drained. Rest na."),
                    ("No next task yet.", "Wala munang susunod na gawain.", "Wala munang next task."),
                    (D, "Task: done. Battery: low. Plan: couch.", "Gawain: tapos. Baterya: ubos. Plano: higa.",
                     "Task: done. Battery: low. Plan: higa."),
                ],
            },
            "stressed": {
                "default": [
                    ("One thing is finished, even if your mind is already on the next. Stay on this one for a minute.",
                     "May isa nang natapos, kahit nasa susunod na ang isip mo. Dito muna tayo kahit isang minuto.",
                     "May isa nang done, kahit nasa next na ang isip mo. Dito muna tayo for a minute."),
                    ("What's still making noise in your head even though it's over?",
                     "Ano pa ang maingay sa isip mo kahit tapos na?",
                     "Ano pa ang loud sa isip mo kahit done na?"),
                    ("The tension takes a while to notice that it can leave.",
                     "Matagal bago malaman ng tensyon na pwede na siyang umalis.",
                     "Matagal bago ma-realize ng tension na pwede na siyang umalis."),
                ],
                "malambing": [
                    ("Let your shoulders get the news that it's over.", "Ibalita mo sa balikat mo na tapos na.",
                     "Sabihan mo ang shoulders mo na done na."),
                ],
                "diretso": [
                    ("One down. Pause before the next.", "Bawas na ng isa. Hinto muna.", "One down. Pause muna."),
                    ("Still tense? That fades.", "Tensyonado pa? Huhupa rin 'yan.", "Tense pa? Huhupa rin 'yan."),
                ],
            },
            "sad": {
                "default": [
                    ("Sometimes finishing feels empty instead of happy. It doesn't erase what you did.",
                     "Minsan, parang walang laman ang pakiramdam pagkatapos. Hindi niyan binubura ang nagawa mo.",
                     "Minsan, empty ang feeling pag natapos na. Di niyan binubura ang nagawa mo."),
                    ("You did it, and you can still be sad. Want to talk about the sad part?",
                     "Nagawa mo, at pwede ka pa ring malungkot. Gusto mo bang pag-usapan ang lungkot?",
                     "Nagawa mo, at pwede ka pa ring maging sad. Gusto mo bang pag-usapan ang sad part?"),
                ],
                "malambing": [
                    ("We can skip the confetti and just sit together.", "Huwag na muna ang confetti, magkatabi lang muna tayo.",
                     "Skip muna ang confetti, tambay lang muna tayo."),
                ],
                "diretso": [
                    ("Done and sad. Both real.", "Tapos at malungkot. Parehong totoo.", "Done at sad. Both real."),
                    ("Good result, heavy heart. It happens.", "Magandang resulta, mabigat na loob. Nangyayari.",
                     "Good result, heavy heart. Nangyayari."),
                ],
            },
        }),
    },

    # ───────────────────────── 17. overdue_pile ─────────────────────────
    "overdue_pile": {
        "when": "3+ na lampas sa petsa ang nasa listahan",
        "tones": ["neutral", "happy", "tired", "stressed", "sad", "upset", "worried"],
        "user": users({
            "neutral": ("What's on my list?", "Ano'ng nasa listahan ko?", "Ano'ng nasa list ko?"),
            "happy": ("I'm in a good mood today", "Maganda ang gising ko", "Good mood ako today"),
            "tired": ("So tired, and the list is long", "Pagod na ako, ang haba pa ng listahan", "Pagod na ako, ang haba pa ng list"),
            "stressed": ("So many things are late", "Ang daming naipon", "Ang daming na-pile up"),
            "sad": ("I haven't finished anything", "Wala akong natapos, nakakalungkot", "Wala akong natapos, ang sad"),
            "upset": ("This list is annoying me", "Nakakainis ang listahang 'to", "Nakaka-annoy 'tong list"),
            "worried": ("I'm worried about the late ones", "Kinakabahan ako sa mga nahuli", "Worried ako sa mga late na"),
        }),
        "phrases": phrases([
            ("I'm so behind", "ang dami ko nang naiwan", "super behind na ako"),
            ("everything is overdue", "lampas na lahat sa petsa", "overdue na lahat"),
            ("my list is a mess", "ang gulo ng listahan ko", "ang messy ng list ko"),
            ("I keep moving the dates", "lagi ko na lang nililipat ang petsa", "lagi ko na lang mino-move ang date"),
            ("I can't catch up", "hindi ako makahabol", "di ako maka-catch up"),
            ("too many late tasks", "ang daming huling gawain", "ang daming late na tasks"),
            ("I'm scared to open my list", "natatakot akong buksan ang listahan ko", "scared akong i-open ang list ko"),
            ("I missed all of them", "na-miss ko lahat", "na-miss ko silang lahat"),
            ("where do I even start", "saan ba ako magsisimula", "saan ba ako mag-start"),
            ("the list keeps growing", "humahaba lang ang listahan", "humahaba lang ang list ko"),
            ("I still haven't done it", "hindi ko pa rin nagagawa", "di ko pa rin nado-do"),
            ("I gave up on my list", "sinukuan ko na ang listahan ko", "ni-give up ko na ang list ko"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("Those items waited, and they can wait a bit more. Which one still matters to you?",
                     "Naghintay ang mga 'yan, at kaya pang maghintay. Alin ang mahalaga pa sa'yo?",
                     "Naghintay ang mga 'yan, at kaya pang mag-wait. Alin ang mahalaga pa sa'yo?"),
                    ("Some of them may not need doing anymore. Letting go is also finishing.",
                     "Baka may ilan diyang hindi na kailangan. Pagtatapos din ang pagbitaw.",
                     "Baka may ilan diyang di na need. Finishing din ang pag-let go."),
                    ("We can move the dates, and nothing bad happens to the list.",
                     "Pwede nating ilipat ang mga petsa, at walang masamang mangyayari sa listahan.",
                     "Pwede nating i-move ang dates, at walang masamang mangyayari sa list."),
                    ("A pile is just a few small things standing close together.",
                     "Ang tambak, ilang maliliit na bagay lang 'yan na nagsisiksikan.",
                     "Ang pile, ilang small things lang 'yan na nagsisiksikan."),
                    ("Nobody is keeping score here.", "Walang nagbibilang ng puntos dito.", "Walang nagke-keep ng score dito."),
                ],
                "malambing": [
                    ("That pile isn't a grade on you.", "Hindi grado sa'yo ang tambak na 'yan.", "Di grade sa'yo ang pile na 'yan."),
                    ("I'll hold on to the late ones while you catch your breath.",
                     "Hawak ko muna ang mga nahuli habang humihinga ka.",
                     "Hawak ko muna ang mga late habang humihinga ka."),
                    ("Pick the friendliest one, and leave the others with me.",
                     "Piliin mo ang pinakamadali, at iwan mo muna sa akin ang iba.",
                     "Pick mo ang pinaka-easy, at iwan mo muna sa akin ang iba."),
                ],
                "diretso": [
                    ("Keep, move, or drop. Your pick.", "Ituloy, ilipat, o bitawan. Ikaw ang pumili.", "Keep, move, o drop. Ikaw ang pumili."),
                    ("One is enough.", "Sapat na ang isa.", "Enough na ang isa."),
                    ("Old dates can change.", "Pwedeng palitan ang lumang petsa.", "Pwedeng palitan ang old dates."),
                    ("No blame here.", "Walang sisihan dito.", "No blame dito."),
                ],
            },
            "neutral": {
                "default": [
                    ("A few things are past their date. Want to sort them with me, or leave them for now?",
                     "May ilang lampas na sa petsa. Ayusin natin, o hayaan muna?",
                     "May ilang past due na. Sort natin, o hayaan muna?"),
                    ("Whenever you feel like it, we can tidy things up in two minutes.",
                     "Kapag gusto mo na, kaya nating magligpit sa loob ng dalawang minuto.",
                     "Pag feel mo na, kaya nating mag-tidy up in two minutes."),
                ],
                "malambing": [
                    ("We can clean it up together over a drink. ☕", "Linisin natin nang magkasama habang may iniinom ka. ☕",
                     "Linisin natin together habang may drink ka. ☕"),
                ],
                "diretso": [
                    ("Sort now or later?", "Ayusin ngayon o mamaya?", "Sort ngayon o later?"),
                    ("Two-minute cleanup, if you like.", "Dalawang minutong ligpit, kung gusto mo.", "Two-minute cleanup, kung gusto mo."),
                    ("Start with the oldest, or the easiest.", "Unahin ang pinakaluma, o ang pinakamadali.",
                     "Start sa oldest, o sa easiest."),
                ],
            },
            "happy": {
                "default": [
                    ("Enjoy the good mood first. The old items aren't going anywhere.",
                     "Namnamin mo muna ang saya. Hindi aalis ang mga lumang gawain.",
                     "Enjoy mo muna ang good mood. Di aalis ang old items."),
                    ("If you want to use this energy, one small item is waiting. If not, that's fine too.",
                     "Kung gusto mong gamitin ang siglang 'yan, may isang maliit na gawain diyan. Kung hindi, ayos lang din.",
                     "Kung gusto mong gamitin ang energy na 'yan, may isang small item diyan. Kung hindi, okay lang din."),
                ],
                "malambing": [
                    ("Your smile goes first, the list goes second.", "Una ang ngiti mo, pangalawa ang listahan.",
                     "First ang smile mo, second ang list."),
                ],
                "diretso": [
                    ("Enjoy first. List after.", "Saya muna. Listahan pagkatapos.", "Enjoy muna. List after."),
                    ("Got energy? Pick one.", "May sigla? Pumili ng isa.", "May energy? Pick ng isa."),
                    ("Good mood stays. List can sit.", "Saya muna ang bida. Upo muna ang listahan.",
                     "Good mood ang bida. Upo muna ang list."),
                ],
            },
            "tired": {
                "default": [
                    ("With this little energy, moving one date is already a full effort.",
                     "Sa ganitong kababang lakas, malaking bagay na ang maglipat ng isang petsa.",
                     "Sa ganitong low energy, malaking bagay na ang mag-move ng isang date."),
                    ("Rest first. The list looks shorter to someone who has slept.",
                     "Pahinga muna. Mas maikli ang listahan sa mata ng nakatulog.",
                     "Rest muna. Mas short ang list sa mata ng nakatulog."),
                ],
                "malambing": [
                    ("Let the list nap, and you nap too.", "Patulugin muna natin ang listahan, at umidlip ka rin.",
                     "Patulugin muna natin ang list, at mag-nap ka rin."),
                ],
                "diretso": [
                    ("Rest now. Dates can move.", "Pahinga ngayon. Ililipat ang petsa.", "Rest ngayon. Move ang dates."),
                    ("Too tired to sort? Skip it.", "Pagod mag-ayos? Laktawan muna.", "Pagod mag-sort? Skip muna."),
                    ("Sleep beats sorting.", "Mas mahalaga ang tulog kaysa sa pag-aayos.",
                     "Sleep muna bago mag-sort."),
                ],
            },
            "stressed": {
                "default": [
                    ("Hide the long list for a minute. Which one would make you breathe easier once it's gone?",
                     "Itago muna ang mahabang listahan. Alin diyan ang magpapaluwag sa'yo kapag nawala?",
                     "Hide muna ang long list. Alin diyan ang magpapaluwag sa'yo pag nawala?"),
                    ("Three groups can help: now, later, never.", "Tatlong grupo ang makakatulong: ngayon, mamaya, hindi na.",
                     "Three groups ang makakatulong: now, later, never."),
                ],
                "malambing": [
                    ("We'll untangle it one thread at a time.", "Kakalagin natin nang isa-isang hibla.", "Ia-untangle natin, one thread at a time."),
                ],
                "diretso": [
                    ("Now, later, never. Split them.", "Ngayon, mamaya, hindi na. Hatiin.", "Now, later, never. Hatiin natin."),
                    ("Look at just one.", "Isa lang ang tingnan.", "Isa lang ang i-check."),
                    ("Cut it in half. Then again.", "Hatiin sa dalawa. Tapos hatiin ulit.",
                     "Hatiin sa half. Then hatiin ulit."),
                ],
            },
            "sad": {
                "default": [
                    ("On a sad day, a long list can look like proof of something. It isn't.",
                     "Kapag malungkot, parang may pinatutunayan ang mahabang listahan. Wala naman.",
                     "Pag sad ang day, parang may pinu-prove ang long list. Wala naman."),
                    ("How you feel matters more than any of those items. What's hurting?",
                     "Mas mahalaga ang nararamdaman mo kaysa sa alinman diyan. Ano ang masakit?",
                     "Mas important ang nararamdaman mo kaysa sa alinman diyan. Ano ang masakit?"),
                ],
                "malambing": [
                    ("Leave the list by the door and come sit.", "Iwan mo ang listahan sa may pinto at umupo ka muna.",
                     "Iwan mo ang list sa may door at upo ka muna."),
                ],
                "diretso": [
                    ("You first. List last.", "Ikaw muna. Huli ang listahan.", "Ikaw muna. Last ang list."),
                    ("A list can't measure you.", "Hindi ka masusukat ng listahan.", "Di ka masusukat ng list."),
                    ("Close the list. Talk to me.", "Isara ang listahan. Magkwento ka.",
                     "Close ang list. Kwento ka."),
                ],
            },
            "upset": {
                "default": [
                    ("It's annoying when things stack up like that. Want to delete one just for the relief?",
                     "Nakakainis kapag nagpapatong-patong. Gusto mo bang magbura ng isa para gumaan?",
                     "Nakakainis pag nagpapatong-patong. Gusto mo bang mag-delete ng isa para gumaan?"),
                    ("Be mad at the list, not at yourself. It can take it.",
                     "Sa listahan ka mainis, hindi sa sarili mo. Kaya niya 'yan.",
                     "Sa list ka mainis, di sa sarili mo. Kaya niya 'yan."),
                ],
                "malambing": [
                    ("That list has been testing you. I'm on your side, not the list's.",
                     "Sinusubok ka ng listahang 'yan. Sa'yo ako kampi, hindi sa kanya.",
                     "Tine-test ka ng list na 'yan. Sa'yo ako kampi, di sa kanya."),
                ],
                "diretso": [
                    ("Delete one. Feel the relief.", "Magbura ng isa. Gagaan 'yan.", "Delete ng isa. Gagaan 'yan."),
                    ("Annoying pile. Agreed.", "Nakakainis na tambak. Sang-ayon ako.", "Annoying na pile. Agree ako."),
                    ("Drop the one you hate most.", "Bitawan ang pinakaayaw mo.", "I-drop ang pinaka-hate mo."),
                ],
            },
            "worried": {
                "default": [
                    ("Is there one with a real consequence? We look at that, and let the others be.",
                     "May isa ba diyang may totoong epekto? Iyon ang titingnan natin, hayaan muna ang iba.",
                     "May isa ba diyang may real na effect? 'Yon ang iche-check natin, hayaan muna ang iba."),
                    ("Many late things can still be fixed with a short note or a new date.",
                     "Marami sa nahuli ang naaayos pa ng maikling paliwanag o bagong petsa.",
                     "Marami sa late ang naaayos pa ng short explanation o new date."),
                ],
                "malambing": [
                    ("Let's peek at it together, it may be smaller than it feels.",
                     "Silipin natin nang magkasama, baka mas maliit kaysa sa pakiramdam mo.",
                     "Silipin natin together, baka mas maliit kaysa sa feeling mo."),
                ],
                "diretso": [
                    ("Which one is truly urgent?", "Alin ang totoong apurado?", "Alin ang truly urgent?"),
                    ("Late can still be fixed.", "Naaayos pa ang nahuli.", "Fixable pa ang late."),
                    ("Check one date. Then decide.", "Tingnan ang isang petsa. Saka magpasya.",
                     "Check ng isang date. Then decide."),
                ],
            },
        }),
    },
}