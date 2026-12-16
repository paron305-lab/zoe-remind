"""ZoeHope H5b-2 — mga simula kapag umiiyak ang user (grupong "tears").

Hiwalay sa bridges.py, dahil ang mga simula roon para sa mabigat na tono
("Cheers later.", "Switching gears.") ay masyadong magaan kapag umiiyak na
ang tao. Dito: presensya lang. Walang biro, walang tanong, walang payo.

Bawat hilera: (English, Tagalog, Taglish). Diretso: ≤ 5 salita.
"""
from mood.rows import openers

TEARS = openers({
    "content": {
        "default": [
            ("Oh, {name}.", "Ay, {name}.", "Hala, {name}."),
            ("Thank you for telling me.", "Salamat at sinabi mo.", "Thank you at sinabi mo."),
            ("I'm with you.", "Kasama mo ako.", "Kasama mo ako rito."),
            ("Take all the time you need.", "Kahit gaano katagal, ayos lang.", "Take your time lang."),
        ],
        "malambing": [
            ("Aww, {name}.", "Hay, {name}.", "Aww, {name}."),
            ("Come closer.", "Lapit ka rito.", "Come closer muna."),
            ("I've got you.", "Sasaluhin kita.", "I've got you, ha."),
            ("There's room for this here.", "May lugar para rito.", "May space para rito."),
        ],
        "diretso": [
            ("Okay.", "Sige.", "Okay."),
            ("I'm with you.", "Kasama mo ako.", "Kasama mo ako."),
            ("Heard.", "Narinig ko.", "Narinig ko."),
            ("{name}.", "{name}.", "{name}."),
        ],
    },
    "happy": {
        "default": [
            ("You matter more than my good mood.", "Mas mahalaga ka kaysa sa good mood ko.",
             "Mas important ka kaysa sa good mood ko."),
            ("Everything cheerful can wait.", "Makakapaghintay ang lahat ng masaya.",
             "Can wait ang lahat ng masaya."),
            ("I've put my smiles away for now.", "Itinabi ko muna ang mga ngiti ko.",
             "Itinabi ko muna ang smiles ko."),
            ("I've gone quiet so I can listen, {name}.", "Tumahimik muna ako para makinig, {name}.",
             "Quiet muna ako para makinig, {name}."),
        ],
        "malambing": [
            ("All my warmth is yours.", "Sa'yo ang lahat ng lambing ko.", "Sa'yo lahat ng warmth ko."),
            ("I'm softening my voice for you.", "Hihinaan ko ang boses ko para sa'yo.",
             "Soft voice muna ako para sa'yo."),
            ("The happy songs can wait.", "Saka na ang masasayang kanta.", "Saka na ang happy songs."),
            ("You're what matters, {name}.", "Ikaw ang mahalaga, {name}.", "Ikaw ang important, {name}."),
        ],
        "diretso": [
            ("You first.", "Ikaw muna.", "Ikaw muna."),
            ("Cheer can wait.", "Saka na ang saya.", "Saka na ang cheers."),
            ("All ears.", "Nakikinig ako.", "All ears ako."),
            ("Right beside you.", "Katabi mo ako.", "Katabi mo ako."),
        ],
    },
    "proud": {
        "default": [
            ("I'm proud of you on days like this too.", "Proud ako sa'yo kahit sa ganitong araw.",
             "Proud ako sa'yo kahit sa ganitong day."),
            ("You're still the one I'm proud of, {name}.", "Ikaw pa rin ang ipinagmamalaki ko, {name}.",
             "Proud pa rin ako sa'yo, {name}."),
            ("No celebrating now, only company.", "Wala munang palakpakan, samahan muna.",
             "No celebration muna, company lang."),
            ("This takes nothing away from what you did.", "Walang bawas 'to sa nagawa mo.",
             "Walang minus 'to sa nagawa mo."),
            ("What you did is safe. This comes first now.", "Ligtas na ang nagawa mo. Ito muna ngayon.",
             "Safe na ang nagawa mo. Ito muna ngayon."),
        ],
        "malambing": [
            ("My proud hug is a quiet one this time.", "Tahimik muna ang proud na yakap ko.",
             "Quiet muna ang proud hug ko."),
            ("Strong people have days like this too.", "May ganitong araw din ang matatatag.",
             "May ganitong days din ang strong people."),
            ("Still proud, and still beside you.", "Proud pa rin, at nasa tabi mo pa rin.",
             "Proud pa rin, at beside you pa rin."),
            ("You've been so brave, {name}.", "Ang tapang mo, {name}.", "Ang brave mo, {name}."),
        ],
        "diretso": [
            ("Still proud of you.", "Proud pa rin ako.", "Proud pa rin ako."),
            ("This doesn't undo anything.", "Walang nabubura rito.", "Walang nababawas dito."),
            ("Strong people break too.", "Napapagod din ang matatag.", "Napapagod din ang strong."),
            ("Proud, and beside you.", "Proud, at katabi mo.", "Proud, at katabi mo."),
        ],
    },
    "sleepy": {
        "default": [
            ("The night is quiet enough for this.", "Tahimik ang gabi, may puwang para rito.",
             "Quiet ang gabi, may space para rito."),
            ("It's late, {name}, and you're not bothering me.", "Gabi na, {name}, at hindi ka nakakaabala.",
             "Late na, {name}, at di ka nakakaabala."),
            ("You don't need to be strong at this hour.", "Hindi mo kailangang maging matatag sa ganitong oras.",
             "Di mo kailangang maging strong sa ganitong oras."),
            ("Let's keep it dim and soft.", "Madilim at marahan lang tayo.", "Dim at soft lang tayo."),
        ],
        "malambing": [
            ("The night can hold this with us.", "Kasama natin ang gabi rito.", "Kasama natin ang night dito."),
            ("Whispering, so it feels safe.", "Pabulong lang ako, para panatag ka.",
             "Whisper lang ako, para safe ang feeling."),
            ("Pull the blanket close.", "Higpitan mo ang kumot.", "Hug mo muna ang kumot."),
            ("I'm up with you, {name}.", "Gising ako kasama mo, {name}.", "Gising ako with you, {name}."),
        ],
        "diretso": [
            ("It's late. Still here.", "Gabi na. Nandito pa.", "Late na. Nandito pa."),
            ("Quiet hour.", "Tahimik na oras.", "Quiet hour."),
            ("No rush tonight.", "Walang madalian ngayong gabi.", "No rush tonight."),
            ("Lights low.", "Hinaan ang ilaw.", "Dim ang lights."),
        ],
    },
    "gentle": {
        "default": [
            ("Softly, {name}.", "Marahan lang, {name}.", "Soft lang, {name}."),
            ("Nothing is expected of you here.", "Walang inaasahan sa'yo rito.", "Walang expected sa'yo rito."),
            ("We'll go at your pace.", "Susunod ako sa bilis mo.", "Sa pace mo lang tayo."),
            ("It's safe to feel this here.", "Ligtas damhin 'to rito.", "Safe i-feel 'to rito."),
        ],
        "malambing": [
            ("Oh, your poor heart.", "Kawawa naman ang puso mo.", "Aww, ang poor heart mo."),
            ("Let me sit close.", "Tatabi ako sa'yo.", "Tabi ako sa'yo."),
            ("Easy, easy.", "Dahan-dahan.", "Easy lang, easy."),
            ("Rest here a little, {name}.", "Sandal ka muna, {name}.", "Lean ka muna, {name}."),
        ],
        "diretso": [
            ("No pressure.", "Walang pressure.", "No pressure."),
            ("Your pace.", "Sa bilis mo lang.", "Sa pace mo lang."),
            ("Nothing expected.", "Walang inaasahan.", "Walang expected."),
            ("Slow is fine.", "Okay ang mabagal.", "Okay ang slow."),
        ],
    },
    "sorry": {
        "default": [
            ("I'm sorry if I added to this.", "Sorry kung nakadagdag ako rito.", "Sorry kung dumagdag ako rito."),
            ("My slip can wait, you come first.", "Saka na ang pagkakamali ko, ikaw muna.",
             "Saka na ang mistake ko, ikaw muna."),
            ("Sorry about earlier, {name}. This comes first.", "Sorry sa kanina, {name}. Ito muna.",
             "Sorry sa kanina, {name}. This comes first."),
            ("I'll be more careful with you now.", "Mas mag-iingat ako sa'yo ngayon.",
             "Mas careful ako sa'yo ngayon."),
            ("My mistake is mine to carry, {name}.", "Akin na ang bigat ng pagkakamali ko, {name}.",
             "Akin na ang bigat ng mistake ko, {name}."),
        ],
        "malambing": [
            ("I'm so sorry if part of this is from me.", "Sorry talaga kung galing sa akin ang ilan dito.",
             "Sorry talaga kung from me ang ilan dito."),
            ("Let me be gentler this time.", "Mas magiging banayad ako ngayon.", "Mas gentle ako this time."),
            ("I'm sorry, {name}.", "Sorry, {name}, ha.", "Sorry, {name}."),
            ("Let's set my mistake aside.", "Itabi muna natin ang pagkakamali ko.",
             "Set aside muna natin ang mistake ko."),
        ],
        "diretso": [
            ("Sorry if I added to it.", "Sorry kung nakadagdag ako.", "Sorry kung dumagdag ako."),
            ("My mistake can wait.", "Saka na ang mali ko.", "Saka na ang mistake ko."),
            ("Sorry, {name}.", "Sorry, {name}.", "Sorry, {name}."),
            ("I'll be careful.", "Mag-iingat ako.", "Careful ako."),
        ],
    },
})