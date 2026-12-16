"""ZoeHope H5b-2 — Mood matrix, batch D: kalmado, umaga, buntong-hininga, iyak.

calm · morning_low · short_sigh · crying

Bawat linya: (English, Tagalog, Taglish) — tingnan ang rows.py.

Patakaran:
  • calm: maikli, walang itinutulak na gawin.
  • morning_low: 05:00–11:59. Maliit na simula lang, walang "gabi".
  • short_sigh: isang maikling linya, bukas ang pinto (max 20 salita kasama
    ang simula).
  • crying: presensya lang. Hindi pinapatigil ("don't cry", "tahan na"),
    walang payo, walang biro. CrisisGuard muna, bago pa makarating dito.
"""
from mood.rows import by_lang, phrases, users

C, W, D = "corny_hugot", "wholesome", "dry"

SITUATIONS = {
    # ───────────────────────── 11. calm ─────────────────────────
    "calm": {
        "when": "kalmado, sakto lang ang araw",
        "tones": ["neutral", "happy"],
        "group": {"happy": "flat"},
        "user": users({
            "neutral": ("Just chilling", "Okay naman, sakto lang", "Chill lang ako"),
            "happy": ("Quiet day, I'm happy", "Tahimik ang araw, masaya ako", "Chill lang today, happy ako"),
        }),
        "phrases": phrases([
            ("just chilling", "ayos lang naman", "chill lang"),
            ("nothing much, all good", "sakto lang", "chill lang ako today"),
            ("it's a quiet day", "tahimik lang ang araw ko", "quiet lang ang day ko"),
            ("I'm doing fine today", "okay naman ako ngayon", "okay naman today"),
            ("pretty relaxed right now", "relaks lang ako", "relax lang ako ngayon"),
            ("no drama today", "walang problema ngayon", "no drama today, chill lang"),
            ("just taking it easy", "pahinga-pahinga lang", "taking it easy lang"),
            ("I feel at peace", "panatag ako ngayon", "peaceful lang ang feeling ko"),
            ("nothing special, just a normal day", "karaniwang araw lang", "normal day lang naman"),
            ("things are calm", "kalmado lang ako", "kalma lang ako today"),
            ("I'm content", "kuntento naman ako", "content naman ako"),
            ("easy day today", "magaan lang ang araw", "light lang ang day ko"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("Calm is a good place to be. Enjoy it for as long as it lasts.",
                     "Ang sarap ng kalmado. Namnamin mo habang nandiyan.",
                     "Ang sarap ng calm. Enjoy mo lang habang nandiyan."),
                    ("Nothing to fix, nothing to chase. I like this.",
                     "Walang aayusin, walang hahabulin. Gusto ko 'to.",
                     "Walang aayusin, walang hahabulin. I like this."),
                    ("Ordinary days are worth keeping too.",
                     "Sulit ding itago ang mga karaniwang araw.",
                     "Worth it ding i-keep ang ordinary days."),
                    ("We can just hang out here, no plan needed.",
                     "Pwede tayong tumambay lang dito, kahit walang plano.",
                     "Pwede tayong mag-hang out lang dito, no plan needed."),
                ],
                "malambing": [
                    ("This feels like a blanket-and-pillow kind of day.",
                     "Parang araw na pang-kumot at unan 'to.",
                     "Blanket-and-pillow kind of day 'to."),
                    ("I like it when you're at ease.", "Gusto ko kapag panatag ka.", "Gusto ko pag at ease ka."),
                    ("Let's stay right here in the good part.", "Dito muna tayo sa magandang parte.",
                     "Dito muna tayo sa good part."),
                ],
                "diretso": [
                    ("Calm. Good.", "Kalmado. Ayos.", "Chill. Good."),
                    ("Nothing needed. Enjoy.", "Walang kailangan. Namnamin mo.", "Walang need. Enjoy mo."),
                    ("Keep it that way.", "Ganyan lang muna.", "Keep it that way lang."),
                ],
            },
            "neutral": {
                "default": [
                    ("Just okay is perfectly fine. Not every day needs a story.",
                     "Ayos na ayos ang sakto lang. Hindi lahat ng araw ay kailangang may kwento.",
                     "Okay na okay ang sakto lang. Di lahat ng day kailangang may story."),
                    ("Do you want company, or some time to yourself?",
                     "Gusto mo ba ng kausap, o sarili mo munang oras?",
                     "Gusto mo ba ng company, o me-time muna?"),
                    ("Good to know. I'm around if something comes up.",
                     "Mabuti naman. Nasa paligid lang ako kung may kailangan ka.",
                     "Good to know. Around lang ako kung may need ka."),
                    (W, "Calm days are my favorite kind of update. ✨",
                     "Paborito kong balita ang kalmadong araw. ✨",
                     "Favorite kong update ang chill na araw. ✨"),
                ],
                "malambing": [
                    ("Then let's sit in the stillness for a while.",
                     "Kung gano'n, tambay muna tayo sa katahimikan.",
                     "Then tambay muna tayo sa peace and quiet."),
                    ("An easy day suits you.", "Bagay sa'yo ang ganitong araw.", "Bagay sa'yo ang easy day."),
                ],
                "diretso": [
                    ("Okay is enough.", "Sapat na ang okay.", "Enough na ang okay."),
                    ("Need anything? If not, carry on.", "May kailangan ka ba? Kung wala, tuloy lang.",
                     "May need ka ba? If wala, tuloy lang."),
                    (D, "Status: calm. No action needed.", "Status: kalmado. Walang kailangang gawin.",
                     "Status: chill. No action needed."),
                ],
            },
            "happy": {
                "default": [
                    ("Calm and content is a lovely kind of happy.",
                     "Magandang klase ng saya ang tahimik at kuntento.",
                     "Lovely na klase ng happy ang chill at kuntento."),
                    ("Joy doesn't have to be loud. What made the day so light?",
                     "Hindi kailangang maingay ang saya. Ano ang nagpagaan sa araw mo?",
                     "Di kailangang loud ang joy. Ano ang nagpagaan sa day mo?"),
                    ("Stretch out and soak it in. You don't have to do anything with it.",
                     "Mag-inat ka at damhin mo lang. Wala kang kailangang gawin diyan.",
                     "Stretch ka lang at i-feel mo. Wala kang need gawin diyan."),
                ],
                "malambing": [
                    ("Relaxed and happy, my favorite mix.", "Relaks at masaya, paborito kong halo.",
                     "Relaxed at happy, favorite mix ko 'yan."),
                    ("I can almost hear the smile in your words.", "Parang naririnig ko ang ngiti sa mga salita mo.",
                     "Parang naririnig ko ang smile sa words mo."),
                ],
                "diretso": [
                    ("Simple happy. Best kind.", "Simpleng saya. Pinakamaganda.", "Simple happy. Best 'yan."),
                    ("Good. Stay there.", "Ayos. Diyan ka muna.", "Good. Stay ka muna diyan."),
                    ("What made it easy?", "Ano ang nagpagaan?", "Ano'ng nagpa-chill sa'yo?"),
                ],
            },
        }),
    },

    # ───────────────────────── 18. morning_low ─────────────────────────
    "morning_low": {
        "when": "umaga (5:00–11:59) at mabigat agad ang tono",
        "tones": ["tired", "stressed", "sad", "upset", "worried"],
        "user": users({
            "tired": ("Just woke up and I'm already tired", "Kagigising ko lang, pagod na agad",
                      "Kakagising ko lang, tired na agad"),
            "stressed": ("It's morning and I'm already stressed", "Umaga pa lang, stressed na ako",
                         "Morning pa lang, stressed na ako"),
            "sad": ("I woke up sad", "Gumising akong malungkot", "Nagising akong sad"),
            "upset": ("Bad mood first thing in the morning", "Umaga pa lang, inis na ako",
                      "Ang aga-aga, badtrip na"),
            "worried": ("I woke up anxious", "Gumising akong kinakabahan", "Nagising akong kabado"),
        }),
        "phrases": phrases([
            ("I don't want to get up", "ayoko pang bumangon", "ayaw ko pang mag-get up"),
            ("just woke up and I'm already tired", "kagigising ko lang, pagod na ako", "kakagising lang, drained na"),
            ("I woke up sad", "gumising akong malungkot", "nagising akong sad"),
            ("this morning is hard", "ang hirap ng umaga ko", "ang tough ng morning ko"),
            ("woke up on the wrong side of the bed", "mali yata ang gising ko", "wrong side of the bed ako today"),
            ("I can't get out of bed", "hindi ako makabangon", "di ako maka-get up sa bed"),
            ("mornings are the worst lately", "ang bigat ng mga umaga ko ngayon", "ang heavy ng mornings ko lately"),
            ("I woke up with a heavy chest", "ang bigat ng dibdib ko paggising", "heavy agad ang feeling paggising"),
            ("I already want this day to be over", "umaga pa lang, gusto ko nang matapos ang araw",
             "morning pa lang, gusto ko nang matapos ang day"),
            ("I woke up anxious", "gumising akong may kaba", "nagising akong anxious"),
            ("bad start to the day", "pangit ang simula ng araw ko", "bad start agad today"),
            ("no energy this morning", "walang lakas ngayong umaga", "walang energy this morning"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("Some mornings start heavy. You can begin with just the next ten minutes.",
                     "May mga umagang mabigat agad. Pwede kang magsimula sa susunod na sampung minuto lang.",
                     "May mornings talagang heavy agad. Pwede kang mag-start sa next ten minutes lang."),
                    ("The day doesn't need your best right away. Water, light, and one small thing.",
                     "Hindi kailangan ng araw ang buong lakas mo agad. Tubig, liwanag, at isang maliit na bagay.",
                     "Di kailangan ng day ang best mo agad. Water, light, at one small thing."),
                    ("The way it starts isn't always the way it ends.",
                     "Hindi laging gaya ng simula ang dulo ng araw.",
                     "Di laging gaya ng start ang ending ng day."),
                    ("What would make this morning a little easier?",
                     "Ano ang magpapadali nang konti sa umaga mo?",
                     "Ano'ng magpapadali nang konti sa morning mo?"),
                    ("You're up, and that already took something.",
                     "Bumangon ka, at may lakas nang kinailangan 'yon.",
                     "Bumangon ka na, at may effort na 'yon."),
                ],
                "malambing": [
                    ("Quiet start, no big plans yet.", "Tahimik na simula, wala munang malaking plano.",
                     "Quiet start, wala munang big plans."),
                    ("Something warm to drink first, then we'll see. ☕", "Mainit na inumin muna, tapos tingnan natin. ☕",
                     "Something warm muna, tapos tingnan natin. ☕"),
                    ("Open the curtain a little and let the sun help.",
                     "Buksan mo nang konti ang kurtina at hayaang tumulong ang araw.",
                     "Open mo nang konti ang curtain at hayaang mag-help ang sun."),
                ],
                "diretso": [
                    ("Rough start. Noted.", "Mabigat ang simula. Gets ko.", "Rough start. Gets."),
                    ("Next ten minutes only.", "Susunod na sampung minuto lang.", "Next ten minutes lang."),
                    ("Water first.", "Tubig muna.", "Water muna."),
                    ("The day can still turn.", "Pwede pang magbago ang araw.", "Pwede pang mag-iba ang day."),
                ],
            },
            "tired": {
                "default": [
                    ("Waking up tired is no fun. Which part of today can be lighter?",
                     "Ang hirap gumising nang pagod. Aling parte ng araw ang pwedeng pagaanin?",
                     "Ang hirap gumising nang pagod. Aling part ng day ang pwedeng pagaanin?"),
                    ("Your battery started low, so spend it only where it matters.",
                     "Mababa na agad ang baterya mo, kaya sa mahalaga mo lang gamitin.",
                     "Low batt ka na agad, kaya sa important mo lang gamitin."),
                ],
                "malambing": [
                    ("Five more minutes under the blanket won't hurt anyone.",
                     "Walang masasaktan sa limang minuto pang kumot.",
                     "Five more minutes sa kumot, walang masasaktan diyan."),
                ],
                "diretso": [
                    ("Low battery. Light load.", "Mababang baterya. Magaang na dala.", "Low batt. Light load lang."),
                    ("Bare minimum is fine.", "Ayos na ang kaunti lang.", "Okay na ang bare minimum."),
                    ("Coffee or quiet. You choose.", "Kape o katahimikan. Ikaw ang pumili.",
                     "Coffee o quiet. Ikaw ang pumili."),
                ],
            },
            "stressed": {
                "default": [
                    ("The whole day is trying to arrive at once. Let only the first thing in.",
                     "Sabay-sabay gustong pumasok ng buong araw. Papasukin mo lang ang una.",
                     "Sabay-sabay gustong pumasok ng whole day. Papasukin mo lang ang first."),
                    ("What has to happen before lunch? The rest can line up after.",
                     "Ano lang ang para bago mananghalian? Pipila na ang iba pagkatapos.",
                     "Ano lang ang para before lunch? Pipila na ang iba after."),
                ],
                "malambing": [
                    ("Before the rush, take one breath that belongs only to you.",
                     "Bago ang takbuhan, isang hinga muna na para sa'yo lang.",
                     "Before the rush, one breath muna na para sa'yo lang."),
                ],
                "diretso": [
                    ("First thing only.", "Ang una lang.", "First thing lang."),
                    ("What's due before lunch?", "Ano ang para bago mananghalian?", "Ano'ng due before lunch?"),
                    ("Everything after that can line up.", "Pipila ang lahat ng iba.", "Pipila lahat ng iba."),
                ],
            },
            "sad": {
                "default": [
                    ("Waking up sad is hard. You don't have to hide it just because the day started.",
                     "Mahirap gumising nang malungkot. Hindi mo kailangang itago dahil lang nagsimula na ang araw.",
                     "Mahirap gumising nang sad. Di mo kailangang i-hide dahil lang nag-start na ang day."),
                    ("Is there someone you can share breakfast or a short chat with?",
                     "May makakasabay ka bang mag-almusal o makakausap kahit saglit?",
                     "May makakasabay ka bang mag-breakfast o maka-chat kahit saglit?"),
                ],
                "malambing": [
                    ("Let's carry the morning gently, like a full cup.",
                     "Buhatin natin nang marahan ang umaga, parang punong tasa.",
                     "Buhatin natin nang gentle ang morning, parang full cup."),
                ],
                "diretso": [
                    ("Sad morning. No pretending needed.", "Malungkot na umaga. Hindi kailangang magkunwari.",
                     "Sad morning. No need magpanggap."),
                    ("Getting up counts.", "Bilang na ang pagbangon.", "Counted na ang pagbangon."),
                    ("You can be sad and still get up slowly.", "Pwedeng malungkot at bumangon nang mabagal.",
                     "Pwedeng sad at bumangon nang slow."),
                ],
            },
            "upset": {
                "default": [
                    ("Annoyed before the day even begins? Tell me what got to you.",
                     "Naiinis na agad bago pa magsimula ang araw? Sabihin mo kung ano 'yon.",
                     "Annoyed na agad before mag-start ang day? Sabihin mo kung ano 'yon."),
                    ("You can leave the bad start here and not bring it along.",
                     "Pwede mong iwan dito ang pangit na simula, at huwag nang isama.",
                     "Pwede mong iwan dito ang bad start, at wag nang isama."),
                ],
                "malambing": [
                    ("Grumpy mornings are allowed here.", "Pwede rito ang umagang nakasimangot.",
                     "Allowed dito ang grumpy mornings."),
                ],
                "diretso": [
                    ("Bad start. Leave it here.", "Pangit na simula. Iwan mo rito.", "Bad start. Iwan mo rito."),
                    ("What got to you?", "Ano'ng kinainis mo?", "Ano'ng naka-annoy sa'yo?"),
                    ("Ten quiet minutes before people.", "Sampung tahimik na minuto bago makiharap.",
                     "Ten quiet minutes before makiharap."),
                ],
            },
            "worried": {
                "default": [
                    ("Morning worries like to list everything at once. Which one is really for today?",
                     "Gusto ng alala sa umaga na sabay-sabay ang lahat. Alin ang para talaga sa araw na 'to?",
                     "Gusto ng morning worries na sabay-sabay lahat. Alin ang for today talaga?"),
                    ("It's only the first hour. You can take the day in small pieces.",
                     "Unang oras pa lang 'to. Pwede mong hatiin ang araw sa maliliit na piraso.",
                     "First hour pa lang 'to. Pwede mong hatiin ang day into small pieces."),
                ],
                "malambing": [
                    ("Hold something warm and let your hands settle first.",
                     "Humawak ka ng mainit na tasa at hayaang kumalma muna ang mga kamay.",
                     "Hawak ka ng warm na cup at let your hands settle muna."),
                ],
                "diretso": [
                    ("Which worry is for today?", "Aling alala ang para ngayon?", "Aling worry ang for today?"),
                    ("Small pieces. One hour.", "Maliliit na piraso. Isang oras.", "Small pieces. One hour lang."),
                    ("Write it down. Then have breakfast.", "Isulat mo. Tapos mag-almusal.",
                     "I-note mo. Then breakfast."),
                ],
            },
        }),
    },

    # ───────────────────────── 19. short_sigh ─────────────────────────
    "short_sigh": {
        "when": "\"haay\", \"hays\", \"ugh\", \"😩\" lang ang sinabi",
        "tones": ["neutral", "tired", "stressed", "upset"],
        "group": {"neutral": "down"},
        "max_words": 20,  # check_hope.MOOD_MAX_WORDS
        "user": users({
            "neutral": ("Sigh", "Haay", "Hay nako"),
            "tired": ("😩", "😩", "😩"),
            "stressed": ("Aaah", "Hays", "Hays"),
            "upset": ("Ugh", "Kainis", "Ugh"),
        }),
        "phrases": phrases([
            ("sigh", "haay", "hays"),
            ("ugh", "hay naku", "ugh talaga"),
            ("haaa", "hay buhay", "hay life"),
            ("*sigh*", "*buntong-hininga*", "*deep sigh*"),
            ("oof", "naku", "oof grabe"),
            ("meh", "ewan", "ewan ko ba"),
            ("argh", "grr", "arghh kainis"),
            ("phew", "hayyy", "haist"),
            ("hmm", "hmp", "hmm ewan"),
            ("whatever", "bahala na", "whatever na lang"),
            ("blah", "hay, grabe", "hay grabe naman"),
            ("big sigh", "napabuntong-hininga ako", "napa-sigh na lang ako"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("That was a big sigh. Want to say more?",
                     "Ang lalim ng buntong-hiningang 'yon. May gusto ka bang idagdag?",
                     "Ang lalim ng sigh na 'yon. Gusto mo bang mag-share?"),
                    ("One word is enough. I can wait for the rest.",
                     "Sapat na ang isang salita. Hihintayin ko ang kasunod.",
                     "Enough na ang one word. Wait ko lang ang kasunod."),
                    ("I'm listening, whenever you're ready.", "Nakikinig ako, kapag handa ka na.",
                     "Nakikinig ako, pag ready ka na."),
                    ("Some sighs carry a whole story.", "May buntong-hiningang may dalang buong kwento.",
                     "May sighs na may dalang buong story."),
                    ("Let that one out fully.", "Ilabas mo nang buo 'yan.", "Let it out nang buo."),
                ],
                "malambing": [
                    ("Sigh all you want, I don't mind.", "Bumuntong-hininga ka lang, ayos lang sa akin.",
                     "Sigh lang nang sigh, okay lang sa akin."),
                    ("Lean here for a second.", "Sandal ka muna rito.", "Lean ka muna rito."),
                    ("I caught that sigh, even the quiet end of it.",
                     "Nasalo ko ang buntong-hiningang 'yon, pati ang mahinang dulo.",
                     "Nasalo ko ang sigh na 'yon, pati ang quiet na dulo."),
                ],
                "diretso": [
                    ("Big sigh. What's up?", "Malalim 'yon. Ano'ng meron?", "Deep sigh. Ano'ng meron?"),
                    ("Say more, or don't.", "Dagdagan mo, o huwag na.", "Say more, o kahit wag na."),
                    ("I'm listening.", "Nakikinig lang ako.", "Listening lang ako."),
                    ("One of those days?", "Isa ba sa mga ganyang araw?", "One of those days ba?"),
                ],
            },
            "neutral": {
                "default": [
                    ("Long day, or just a passing moment?", "Mahabang araw, o dumaan lang na sandali?",
                     "Long day, o passing moment lang?"),
                    ("Is that a heavy one, or a just-because one?", "Mabigat ba 'yan, o basta lang?",
                     "Heavy ba 'yan, o wala lang?"),
                ],
                "malambing": [
                    ("Can you tell me in three words?", "Kaya mo bang sabihin sa tatlong salita?",
                     "Kaya mo bang i-share in three words?"),
                ],
                "diretso": [
                    ("Heavy, or nothing?", "Mabigat, o wala lang?", "Heavy, o wala lang?"),
                    ("Door's open.", "Bukas ang pinto.", "Open ang door."),
                    ("One word?", "Isang salita?", "One word lang?"),
                ],
            },
            "tired": {
                "default": [
                    ("That sounds like a body asking for a break.", "Parang katawan 'yan na humihingi ng pahinga.",
                     "Parang body 'yan na humihingi ng break."),
                    ("Sit down for a minute, if you can.", "Umupo ka muna kahit isang minuto.",
                     "Upo ka muna kahit one minute."),
                ],
                "malambing": [
                    ("Poor tired you. Shoulders down, slowly.", "Kawawa ka naman. Ibaba mo ang balikat, dahan-dahan.",
                     "Kawawa ka naman. Shoulders down, slowly."),
                ],
                "diretso": [
                    ("Sit. One minute.", "Upo. Isang minuto.", "Upo muna. One minute."),
                    ("Worn out. Got it.", "Ubos na. Gets ko.", "Drained. Gets."),
                    ("Rest your eyes a moment.", "Ipikit mo sandali ang mata.", "Rest mo sandali ang eyes."),
                ],
            },
            "stressed": {
                "default": [
                    ("Is there too much on your plate? Name just one.", "Sobra na ba ang nakahain sa'yo? Isa lang ang banggitin mo.",
                     "Too much na ba? Isa lang ang i-mention mo."),
                    ("That's the sound of a full head. Put one thing down.",
                     "Tunog 'yan ng punong isip. Magbaba ka ng isa.",
                     "Tunog 'yan ng full na isip. Mag-drop ka ng isa."),
                ],
                "malambing": [
                    ("Breathe that out again, longer this time.", "Ibuga mo ulit, mas mahaba naman.",
                     "Exhale mo ulit, mas mahaba naman."),
                ],
                "diretso": [
                    ("Full head. Drop one thing.", "Punong isip. Magbaba ng isa.", "Full ang isip. Drop ng isa."),
                    ("Exhale again. Longer.", "Buga ulit. Mas mahaba.", "Exhale ulit. Mas mahaba."),
                    ("What's the loudest one?", "Alin ang pinakamaingay?", "Alin ang pinaka-loud?"),
                ],
            },
            "upset": {
                "default": [
                    ("Did someone or something get on your nerves?", "May tao ba o bagay na nakainis sa'yo?",
                     "May tao ba o something na naka-annoy sa'yo?"),
                    ("I felt the heat in that one. Go ahead.", "Ramdam ko ang inis doon. Sige lang.",
                     "Ramdam ko ang inis doon. Go lang."),
                ],
                "malambing": [
                    ("Annoying, I know. Tell me who or what.", "Nakakainis nga. Sabihin mo kung sino o ano.",
                     "Nakaka-annoy nga. Sabihin mo kung sino o ano."),
                ],
                "diretso": [
                    ("Annoyed. At what?", "Naiinis. Saan?", "Annoyed. Saan?"),
                    ("Go on. Vent.", "Tuloy mo. Ilabas mo.", "Go on. Vent lang."),
                    ("Who did it, or what?", "Sino, o ano?", "Who, o ano?"),
                ],
            },
        }),
    },

    # ───────────────────────── 20. crying ─────────────────────────
    "crying": {
        "when": "umiiyak o naiiyak (pagkatapos ng CrisisGuard)",
        "tones": ["sad", "tired", "stressed", "upset"],
        "group": {"sad": "tears", "tired": "tears", "stressed": "tears", "upset": "tears"},
        "user": users({
            "sad": ("I'm crying right now", "Umiiyak ako ngayon", "Naiiyak ako ngayon"),
            "tired": ("I'm so tired I could cry", "Naiiyak na ako sa pagod", "Naiiyak na ako, sobrang drained"),
            "stressed": ("It's too much, I'm in tears", "Ang dami na, naiiyak na ako", "Too much na, naiiyak na ako"),
            "upset": ("I'm so mad I'm crying", "Naiiyak ako sa inis", "Naiiyak ako sa inis, grabe"),
        }),
        "phrases": phrases([
            ("I'm crying", "umiiyak ako", "crying ako ngayon"),
            ("I can't stop crying", "hindi ko mapigil ang iyak ko", "di ako maka-stop umiyak"),
            ("I just cried", "kakaiyak ko lang", "kaka-cry ko lang"),
            ("I feel like crying", "parang gusto kong umiyak", "parang gusto kong mag-cry"),
            ("I'm in tears", "tumutulo ang luha ko", "in tears ako ngayon"),
            ("I cried in the bathroom", "umiyak ako sa banyo", "umiyak ako sa CR"),
            ("I've been crying all day", "maghapon akong umiiyak", "whole day na akong umiiyak"),
            ("tears keep falling", "ayaw tumigil ng luha ko", "ayaw mag-stop ng tears ko"),
            ("I'm about to cry", "maiiyak na ako", "about to cry na ako"),
            ("I cried myself to sleep", "nakatulog akong umiiyak", "nakatulog akong crying"),
            ("I broke down earlier", "bigla akong naiyak kanina", "nag-breakdown ako kanina"),
            ("crying again", "umiiyak na naman ako", "crying na naman ako"),
        ]),
        "lines": by_lang({
            "any": {
                "default": [
                    ("You don't have to stop, and you don't have to explain.",
                     "Hindi mo kailangang tumigil, at hindi mo kailangang magpaliwanag.",
                     "Di mo kailangang mag-stop, at di mo kailangang mag-explain."),
                    ("Crying is allowed here.", "Pwedeng umiyak dito.", "Allowed umiyak dito."),
                    ("I'm staying right here.", "Dito lang ako sa tabi.", "Dito lang ako, di ako aalis."),
                    ("You can type anything, or nothing at all.", "Pwede kang mag-type ng kahit ano, o kahit wala.",
                     "Pwede kang mag-type ng anything, o kahit wala."),
                    ("If someone you trust is nearby, you can let them hold you.",
                     "Kung may malapit na taong pinagkakatiwalaan mo, pwede kang magpayakap.",
                     "Kung may trusted kang tao na malapit, pwede kang magpa-hug."),
                ],
                "malambing": [
                    ("Let the tears fall. They know the way.", "Hayaan mong tumulo ang luha. Alam nila ang daan.",
                     "Let the tears fall lang. Alam nila ang way."),
                    ("I wish I could hand you a soft tissue.", "Kung pwede lang, aabutan kita ng malambot na tissue.",
                     "Kung pwede lang, aabutan kita ng soft tissue."),
                    ("When a heart gets this full, it spills. That's alright.",
                     "Kapag ganito kapuno ang puso, umaapaw talaga. Ayos lang 'yon.",
                     "Pag ganito ka-full ang heart, umaapaw talaga. Okay lang 'yon."),
                ],
                "diretso": [
                    ("Cry. It's okay.", "Umiyak ka. Okay lang.", "Iyak lang. Okay 'yan."),
                    ("No need to explain.", "Hindi kailangang ipaliwanag.", "No need i-explain."),
                    ("Take your time.", "Walang madalian.", "Take your time."),
                    ("Silence is fine too.", "Ayos din ang walang imik.", "Okay din ang walang words."),
                ],
            },
            "sad": {
                "default": [
                    ("Whatever brought the tears, it matters.", "Kung ano man ang nagpaiyak sa'yo, mahalaga 'yon.",
                     "Kung ano man ang nagpaiyak sa'yo, it matters."),
                    ("That sounds really painful. Do you want to talk, or just be quiet together?",
                     "Mukhang ang sakit talaga niyan. Gusto mo bang magkwento, o tahimik lang tayo?",
                     "Mukhang ang sakit talaga niyan. Gusto mo bang mag-share, o quiet lang tayo?"),
                ],
                "malambing": [
                    ("Feel as sad as you need to, I'll keep you company.", "Damhin mo lang ang lungkot, sasamahan kita.",
                     "Feel mo lang ang sadness, sasamahan kita."),
                ],
                "diretso": [
                    ("It hurts. That's real.", "Masakit. Totoo 'yan.", "Masakit. Valid 'yan."),
                    ("Talk, or just stay.", "Kwento, o tambay lang.", "Talk, o stay lang."),
                    ("It can hurt for a while.", "Okay lang na masakit muna.", "Okay lang na masakit for now."),
                ],
            },
            "tired": {
                "default": [
                    ("Sometimes tears come after holding everything up for too long.",
                     "Minsan, lumalabas ang luha kapag matagal mo nang pasan ang lahat.",
                     "Minsan, lumalabas ang luha pag matagal mo nang carry ang lahat."),
                    ("You're past empty, and it's coming out through your eyes.",
                     "Simot na simot ka na, at sa mata na lumalabas.",
                     "Sobrang drained ka na, at sa mata na lumalabas."),
                ],
                "malambing": [
                    ("You've held so much. Let your arms rest.", "Ang dami mo nang binuhat. Ipahinga mo ang mga braso mo.",
                     "Ang dami mo nang kinarga. Rest mo ang arms mo."),
                ],
                "diretso": [
                    ("You held on long. Let go now.", "Matagal kang kumapit. Bitaw muna.", "Ang tagal mong kumapit. Let go muna."),
                    ("Tired tears are real tears.", "Totoong luha ang luha ng pagod.", "Real tears ang tired tears."),
                    ("Lean back. Breathe.", "Sandal ka. Hinga.", "Lean back. Hinga lang."),
                ],
            },
            "stressed": {
                "default": [
                    ("It got too full, so it overflowed. Nothing is wrong with you.",
                     "Napuno na kasi, kaya umapaw. Walang mali sa'yo.",
                     "Na-full na kasi, kaya umapaw. Walang mali sa'yo."),
                    ("Nothing needs solving while you're crying.", "Walang kailangang lutasin habang umiiyak ka.",
                     "Walang kailangang i-solve habang umiiyak ka."),
                ],
                "malambing": [
                    ("Everything else can stand outside the door.", "Sa labas muna ng pinto ang lahat ng iba.",
                     "Sa labas muna ng door ang lahat ng iba."),
                ],
                "diretso": [
                    ("It overflowed. That happens.", "Umapaw na. Nangyayari 'yan.", "Nag-overflow na. Nangyayari 'yan."),
                    ("Nothing to solve now.", "Walang lulutasin ngayon.", "Walang iso-solve ngayon."),
                    ("Put everything down first.", "Ibaba mo muna ang lahat.", "Baba mo muna lahat."),
                ],
            },
            "upset": {
                "default": [
                    ("Angry tears are still honest tears.", "Tapat na luha rin ang luha ng galit.",
                     "Honest tears din ang angry tears."),
                    ("Anger and hurt often come together. Both can come out here.",
                     "Madalas magkasama ang galit at sakit. Pwedeng lumabas pareho rito.",
                     "Madalas magkasama ang galit at sakit. Pwedeng lumabas both dito."),
                    ("Being this angry usually means something mattered to you.",
                     "Kapag ganito kagalit, may mahalagang bagay na natamaan.",
                     "Pag ganito kagalit, may important na bagay na natamaan."),
                ],
                "malambing": [
                    ("Cry it out, shout it out, I can take both.", "Iiyak mo, isigaw mo, kaya kong saluhin pareho.",
                     "Iiyak mo, isigaw mo, kaya kong saluhin both."),
                ],
                "diretso": [
                    ("Mad and crying. Both okay.", "Galit at umiiyak. Parehong ayos.", "Galit at umiiyak. Both okay."),
                    ("Let the anger out too.", "Ilabas mo rin ang galit.", "Let the anger out din."),
                    ("It can be loud. That's fine.", "Kahit malakas, ayos lang.", "Kahit loud, okay lang."),
                ],
            },
        }),
    },
}