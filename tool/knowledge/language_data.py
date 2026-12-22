"""H6d-7…8 — data ng Language (LA1–LA5). Binabasa ng gen_language.py.

Isang linya = isang entry (hinati ng |). Sariling halimbawa lahat; ang salawikain at bugtong ay kuwentong-bayan.
"""

# base past pp TL-kahulugan (walang go / get / make… — stopword ang mga iyon sa detector; sagot ng k1_language)
IRREGULAR = """
arise arose arisen lumitaw
awake awoke awoken magising
bear bore borne tiisin
beat beat beaten talunin
become became become maging
begin began begun magsimula
bend bent bent ibaluktot
bet bet bet pumusta
bind bound bound itali
bite bit bitten kagatin
bleed bled bled dumugo
blow blew blown umihip
break broke broken masira
breed bred bred magparami
bring brought brought magdala
broadcast broadcast broadcast isahimpapawid
build built built magtayo
burst burst burst pumutok
catch caught caught saluhin
choose chose chosen pumili
cling clung clung kumapit
cost cost cost magkahalaga
creep crept crept gumapang
cut cut cut gupitin
deal dealt dealt makitungo
dig dug dug maghukay
draw drew drawn gumuhit
drink drank drunk uminom
drive drove driven magmaneho
fall fell fallen mahulog
feed fed fed pakainin
feel felt felt makaramdam
fight fought fought lumaban
flee fled fled tumakas
fly flew flown lumipad
forbid forbade forbidden ipagbawal
forget forgot forgotten makalimot
forgive forgave forgiven magpatawad
freeze froze frozen magyelo
grow grew grown lumaki
hang hung hung isabit
hear heard heard marinig
hide hid hidden magtago
hit hit hit tamaan
hold held held hawakan
hurt hurt hurt masaktan
keep kept kept itago
kneel knelt knelt lumuhod
lay laid laid ilapag
lead led led mamuno
leave left left umalis
lend lent lent magpahiram
let let let hayaan
lie lay lain humiga
light lit lit sindihan
lose lost lost mawala
meet met met makipagkita
pay paid paid magbayad
prove proved proven patunayan
quit quit quit huminto
read read read magbasa
ride rode ridden sumakay
ring rang rung tumunog
rise rose risen tumaas
run ran run tumakbo
see saw seen makita
seek sought sought hanapin
sell sold sold magbenta
send sent sent magpadala
set set set itakda
sew sewed sewn manahi
shake shook shaken alugin
shine shone shone sumikat
shoot shot shot barilin
show showed shown ipakita
shrink shrank shrunk lumiit
shut shut shut isara
sing sang sung kumanta
sink sank sunk lumubog
sit sat sat umupo
sleep slept slept matulog
slide slid slid dumulas
speak spoke spoken magsalita
speed sped sped bumilis
spend spent spent gumastos
spin spun spun umikot
split split split hatiin
spread spread spread kumalat
spring sprang sprung lumukso
steal stole stolen magnakaw
stick stuck stuck dumikit
sting stung stung tumusok
strike struck struck hampasin
strive strove striven magsikap
swear swore sworn sumumpa
sweep swept swept magwalis
swell swelled swollen mamaga
swim swam swum lumangoy
swing swung swung umugoy
teach taught taught magturo
think thought thought mag-isip
throw threw thrown ihagis
understand understood understood maintindihan
upset upset upset magalit
wake woke woken gumising
wear wore worn magsuot
weave wove woven maghabi
weep wept wept umiyak
win won won manalo
wind wound wound paikutin
withdraw withdrew withdrawn bawiin
write wrote written sumulat
"""

# isahan maramihan
PLURALS = """
child children
person people
tooth teeth
foot feet
mouse mice
goose geese
ox oxen
leaf leaves
knife knives
wife wives
shelf shelves
wolf wolves
thief thieves
loaf loaves
half halves
sheep sheep
deer deer
fish fish
species species
aircraft aircraft
cactus cacti
fungus fungi
nucleus nuclei
stimulus stimuli
syllabus syllabi
alumnus alumni
analysis analyses
crisis crises
thesis theses
hypothesis hypotheses
oasis oases
parenthesis parentheses
phenomenon phenomena
criterion criteria
bacterium bacteria
curriculum curricula
datum data
medium media
index indices
appendix appendices
potato potatoes
tomato tomatoes
hero heroes
echo echoes
photo photos
piano pianos
baby babies
passerby passersby
mother-in-law mothers-in-law
"""

# a|b|EN|TL
CONFUSE = """
accept|except|"Accept" is a verb: to receive or agree to ("I accept the offer"). "Except" means not including ("everyone except Ben").|Pandiwa ang "accept": tanggapin ("I accept the offer"). Ang "except" ay maliban sa ("everyone except Ben").
advice|advise|"Advice" is a noun ("Thanks for the advice"). "Advise" is a verb ("Please advise me"). "Advices" is not used.|Pangngalan ang "advice", payo ("Thanks for the advice"). Pandiwa ang "advise", magpayo ("Please advise me"). Walang "advices".
lose|loose|"Lose" is a verb: to no longer have ("Don't lose your keys"). "Loose" is an adjective: not tight ("loose shirt").|Pandiwa ang "lose": mawalan ("Don't lose your keys"). Pang-uri ang "loose": maluwag ("loose shirt").
principal|principle|"Principal" is a school head or something main. "Principle" is a rule or belief ("a matter of principle").|Ang "principal" ay punong-guro o pangunahin. Ang "principle" ay prinsipyo o paniniwala ("a matter of principle").
stationary|stationery|"Stationary" means not moving. "Stationery" means paper and writing supplies; think e for envelope.|Ang "stationary" ay hindi gumagalaw. Ang "stationery" ay papel at gamit sa pagsulat; isipin ang e ng envelope.
complement|compliment|"Complement" means to complete or go well with. "Compliment" means praise ("She paid me a compliment").|Ang "complement" ay bumagay o kumumpleto. Ang "compliment" ay papuri ("She paid me a compliment").
desert|dessert|"Desert" is dry, sandy land. "Dessert" is the sweet food after a meal; it has two s's, like "sweet stuff".|Ang "desert" ay disyerto. Ang "dessert" ay panghimagas; dalawa ang s, gaya ng "sweet stuff".
borrow|lend|You "borrow" from someone and "lend" to someone: "Can I borrow your pen?" · "Can you lend me your pen?"|"Borrow" kapag ikaw ang hihiram, "lend" kapag nagpapahiram: "Can I borrow your pen?" · "Can you lend me your pen?"
bring|fetch|"Bring" is to carry something to a place. "Fetch" is to go, get it, and come back; for people, say "pick up".|Ang "bring" ay magdala sa isang lugar. Ang "fetch" ay puntahan, kunin at ibalik; sa tao, "pick up" ang gamit.
beside|besides|"Beside" means next to ("Sit beside me"). "Besides" means in addition to ("Besides math, I like art").|Ang "beside" ay sa tabi ("Sit beside me"). Ang "besides" ay bukod sa ("Besides math, I like art").
farther|further|"Farther" is for real distance ("Baguio is farther"). "Further" is for more of something ("further questions"), though many use it for both.|Ang "farther" ay sa aktuwal na layo ("Baguio is farther"). Ang "further" ay karagdagan ("further questions"), pero ginagamit na ng marami sa dalawa.
who|whom|Use "who" for the doer ("Who called?") and "whom" for the receiver ("To whom did you give it?"). Test: he = who, him = whom.|"Who" sa gumagawa ("Who called?") at "whom" sa tumatanggap ("To whom did you give it?"). Subukan: he = who, him = whom.
whose|who's|"Whose" shows ownership ("Whose bag is this?"). "Who's" is short for "who is" or "who has" ("Who's there?").|Ang "whose" ay pagmamay-ari ("Whose bag is this?"). Ang "who's" ay pinaikling "who is" o "who has" ("Who's there?").
lay|lie|"Lay" needs an object ("Lay the book down"). "Lie" does not ("Lie down"). The past of lie is "lay": "Yesterday I lay in bed".|May layon ang "lay" ("Lay the book down"). Wala ang "lie" ("Lie down"). Ang past ng lie ay "lay": "Yesterday I lay in bed".
rise|raise|"Rise" is to go up by itself ("Prices rise"). "Raise" is to lift something ("Raise your hand").|Ang "rise" ay kusang tumaas ("Prices rise"). Ang "raise" ay itaas ang isang bagay ("Raise your hand").
emigrate|immigrate|You "emigrate" from a country (exit) and "immigrate" to a country (in).|"Emigrate" kapag umaalis sa isang bansa (exit) at "immigrate" kapag pumapasok sa bansa (in).
imply|infer|A speaker "implies" (hints); a listener "infers" (concludes).|Ang nagsasalita ang "nag-i-imply" (nagpapahiwatig); ang nakikinig ang "nag-i-infer" (naghihinuha).
historic|historical|"Historic" means important in history ("a historic win"). "Historical" means about the past ("historical novel").|Ang "historic" ay mahalaga sa kasaysayan ("a historic win"). Ang "historical" ay tungkol sa nakaraan ("historical novel").
economic|economical|"Economic" is about the economy ("economic growth"). "Economical" means saving money ("an economical car").|Ang "economic" ay tungkol sa ekonomiya ("economic growth"). Ang "economical" ay matipid ("an economical car").
sensible|sensitive|"Sensible" means wise and practical. "Sensitive" means easily hurt or affected ("sensitive skin").|Ang "sensible" ay may mabuting pag-iisip. Ang "sensitive" ay maramdamin o madaling maapektuhan ("sensitive skin").
continual|continuous|"Continual" means happening again and again. "Continuous" means without stopping.|Ang "continual" ay paulit-ulit. Ang "continuous" ay tuloy-tuloy na walang hinto.
disinterested|uninterested|"Disinterested" means fair, with nothing to gain. "Uninterested" means bored or not caring.|Ang "disinterested" ay walang kinikilingan. Ang "uninterested" ay walang interes.
elicit|illicit|"Elicit" is a verb: to draw out ("elicit a laugh"). "Illicit" is an adjective: illegal.|Pandiwa ang "elicit": mapalabas ang sagot o reaksiyon. Pang-uri ang "illicit": ilegal.
allusion|illusion|An "allusion" is an indirect reference to something. An "illusion" is a false picture or idea.|Ang "allusion" ay di-tuwirang pagtukoy. Ang "illusion" ay maling nakikita o akala.
eminent|imminent|"Eminent" means famous and respected. "Imminent" means about to happen.|Ang "eminent" ay tanyag at iginagalang. Ang "imminent" ay malapit nang mangyari.
capital|capitol|"Capital" is a city, money or a big letter. "Capitol" is the building where lawmakers or a province's government meet.|Ang "capital" ay kabisera, puhunan o malaking titik. Ang "capitol" ay gusali ng kapitolyo.
council|counsel|A "council" is a group that decides. "Counsel" is advice, or a lawyer.|Ang "council" ay sanggunian o konseho. Ang "counsel" ay payo, o abogado.
weather|whether|"Weather" is rain or sun. "Whether" introduces a choice ("whether you like it or not").|Ang "weather" ay panahon. Ang "whether" ay kung…o hindi ("whether you like it or not").
quiet|quite|"Quiet" means with little noise. "Quite" means fairly or very ("quite good").|Ang "quiet" ay tahimik. Ang "quite" ay medyo o talaga ("quite good").
breath|breathe|"Breath" is a noun ("Take a deep breath"). "Breathe" is the verb ("Breathe slowly").|Pangngalan ang "breath", hininga ("Take a deep breath"). Pandiwa ang "breathe", huminga ("Breathe slowly").
cite|site|"Cite" is to mention a source. "Site" is a place or website. "Sight" is what you see.|Ang "cite" ay banggitin ang pinagkunan. Ang "site" ay lugar o website. Ang "sight" ay paningin o tanawin.
device|devise|"Device" is a noun: a tool or gadget. "Devise" is a verb: to plan or invent.|Pangngalan ang "device": kagamitan. Pandiwa ang "devise": bumuo ng plano o paraan.
assure|ensure|"Assure" is to tell someone so they won't worry. "Ensure" is to make certain. "Insure" is to cover with insurance.|Ang "assure" ay magbigay ng katiyakan sa tao. Ang "ensure" ay tiyakin. Ang "insure" ay ipaseguro.
altogether|all together|"Altogether" means completely or in total. "All together" means everyone in one place.|Ang "altogether" ay lubos o sa kabuuan. Ang "all together" ay sama-sama sa isang lugar.
everyday|every day|"Everyday" is an adjective: ordinary ("everyday clothes"). "Every day" tells how often ("I walk every day").|Pang-uri ang "everyday": pangkaraniwan ("everyday clothes"). Ang "every day" ay araw-araw ("I walk every day").
maybe|may be|"Maybe" means perhaps ("Maybe he knows"). "May be" is a verb phrase ("He may be late").|Ang "maybe" ay siguro ("Maybe he knows"). Ang "may be" ay pariralang pandiwa ("He may be late").
already|all ready|"Already" means before now. "All ready" means fully prepared ("We are all ready").|Ang "already" ay na o tapos na. Ang "all ready" ay handa na lahat ("We are all ready").
among|between|Use "between" for two or for clear separate items, and "among" for a group of three or more.|"Between" sa dalawa o malinaw na magkakahiwalay, at "among" sa pangkat na tatlo o higit pa.
number|amount|Use "number" for things you can count ("number of people") and "amount" for things you can't ("amount of water").|"Number" sa nabibilang ("number of people") at "amount" sa hindi nabibilang ("amount of water").
many|much|"Many" goes with things you can count ("many books"); "much" with things you can't ("much time").|"Many" sa nabibilang ("many books"); "much" sa hindi nabibilang ("much time").
few|a few|"Few" means almost none ("Few came"). "A few" means some ("A few came").|Ang "few" ay halos wala ("Few came"). Ang "a few" ay may ilan ("A few came").
say|tell|"Say" something; "tell" someone something: "She said hello." · "She told me a story." Not "she said me".|"Say" ang sinabi; "tell" kapag may kausap: "She said hello." · "She told me a story." Mali ang "she said me".
hear|listen|You "hear" without trying; you "listen" on purpose, and it takes "to": "Listen to me."|Ang "hear" ay marinig nang hindi sinasadya; ang "listen" ay makinig, at may "to": "Listen to me."
look|watch|"Look at" something for a moment; "watch" something that moves or goes on, like a show.|"Look at" kapag sandaling tiningnan; "watch" kapag gumagalaw o tumatagal, gaya ng palabas.
job|occupation|A "job" is the paid position you hold; an "occupation" is your kind of work. "Work" has no plural in this sense.|Ang "job" ay ang puwestong may sahod; ang "occupation" ay uri ng hanapbuhay. Walang plural ang "work" sa ganitong gamit.
adverse|averse|"Adverse" means harmful ("adverse effects"). "Averse" means unwilling ("averse to risk").|Ang "adverse" ay nakasasama ("adverse effects"). Ang "averse" ay ayaw o umiiwas ("averse to risk").
personal|personnel|"Personal" means private or one's own. "Personnel" means the staff of an office.|Ang "personal" ay pansarili. Ang "personnel" ay mga kawani ng opisina.
"""

# mali|tama|EN|TL
ERRORS = """
discuss about the topic|discuss the topic|"Discuss" already means "talk about", so "about" is not needed.|Ang "discuss" ay "pag-usapan" na, kaya hindi na kailangan ng "about".
open the light|turn on the light|English uses "turn on" and "turn off" for lights and machines; "open" is for doors, boxes and files.|"Turn on" at "turn off" ang gamit sa ilaw at makina; ang "open" ay sa pinto, kahon at file.
cope up with stress|cope with stress|The phrase is "cope with". "Up" is mixed in from "keep up with".|"Cope with" lang ang tama. Galing ang "up" sa "keep up with".
based from the report|based on the report|"Based" always takes "on".|Laging "on" ang kasunod ng "based".
I will go ahead (when leaving)|I'm leaving now|"Go ahead" tells others to proceed. When you leave first, say "I have to go" or "I'm heading out".|Ang "go ahead" ay pagpapauna sa iba. Kapag ikaw ang aalis, "I have to go" o "I'm heading out".
she is more taller|she is taller|Use only one: "-er" for short words, "more" for long ones ("more beautiful").|Isa lang ang gamitin: "-er" sa maiikling salita, "more" sa mahahaba ("more beautiful").
I am agree|I agree|"Agree" is already a verb, so no "am".|Pandiwa na ang "agree", kaya walang "am".
he don't know|he doesn't know|Use "doesn't" with he, she and it, and keep the verb plain: "doesn't know", not "doesn't knows".|"Doesn't" sa he, she at it, at payak ang pandiwa: "doesn't know", hindi "doesn't knows".
did you went|did you go|After "did", use the plain verb: "Did you go?", "I didn't see".|Pagkatapos ng "did", payak ang pandiwa: "Did you go?", "I didn't see".
fill up the form|fill out the form|"Fill out" or "fill in" a form; "fill up" a glass or a gas tank. "Fill up" for forms is common in Philippine English.|"Fill out" o "fill in" sa form; "fill up" sa baso o tangke. Karaniwan ang "fill up the form" sa Philippine English.
equipments|equipment|"Equipment", "furniture", "information", "luggage" and "homework" have no plural form. Say "pieces of equipment".|Walang plural ang "equipment", "furniture", "information", "luggage" at "homework". Sabihin ang "pieces of equipment".
staffs|staff|"Staff" means the whole group. For persons, say "staff members".|Buong grupo na ang "staff". Kung isa-isa, "staff members".
one of my friend|one of my friends|After "one of", the noun is plural because you pick one from many.|Pagkatapos ng "one of", maramihan ang pangngalan dahil pumipili ka ng isa sa marami.
between you and I|between you and me|After a preposition use "me, him, her, us, them".|Pagkatapos ng pang-ukol, "me, him, her, us, them" ang gamit.
could of|could have|"Could've" sounds like "could of", but the right form is "could have". Same for "should have" and "would have".|Katunog ng "could of" ang "could've", pero "could have" ang tama. Ganoon din ang "should have" at "would have".
irregardless|regardless|"Regardless" already means "without regard", so "ir-" is extra.|May kahulugan nang "anuman" ang "regardless", kaya sobra ang "ir-".
for a while (on the phone)|please hold|"For a while" means for some time. To ask someone to wait, say "One moment, please" or "Please hold".|Ang "for a while" ay nang ilang panahon. Kung pinaghihintay ang kausap, "One moment, please" o "Please hold".
return back|return|"Return" already means "go back" or "give back".|Ang "return" ay "bumalik" o "ibalik" na.
repeat again|repeat|"Repeat" already means "do again".|Ang "repeat" ay "ulitin" na.
married with|married to|You are "married to" someone.|"Married to" ang tama.
in the morning of Monday|on Monday morning|Use "on" for days and parts of a named day.|"On" ang gamit sa araw at bahagi ng araw na may pangalan.
the news are|the news is|"News" ends in s but is singular.|Isahan ang "news" kahit may s sa dulo.
each of the students have|each of the students has|"Each" is singular, so the verb is singular.|Isahan ang "each" kaya isahan ang pandiwa.
explain me the lesson|explain the lesson to me|"Explain" takes the thing first, then "to" and the person.|Bagay muna ang kasunod ng "explain", saka "to" at ang tao.
according to me|in my opinion|"According to" is for other people or sources. For your own view, say "I think" or "in my opinion".|Ang "according to" ay sa ibang tao o sanggunian. Sa sariling palagay, "I think" o "in my opinion".
"""

# ugat|uri|pawatas|EN
TL_VERBS = """
kain|um|kumain|to eat
inom|um|uminom|to drink
takbo|um|tumakbo|to run
lakad|um|lumakad|to walk
alis|um|umalis|to leave
dating|um|dumating|to arrive
pasok|um|pumasok|to enter
labas|um|lumabas|to go out
upo|um|umupo|to sit
tayo|um|tumayo|to stand up
bili|um|bumili|to buy
sulat|um|sumulat|to write
basa|um|bumasa|to read
kuha|um|kumuha|to get
punta|um|pumunta|to go
sakay|um|sumakay|to ride
baba|um|bumaba|to go down
akyat|um|umakyat|to climb
uwi|um|umuwi|to go home
balik|um|bumalik|to return
gising|um|gumising|to wake up
tawa|um|tumawa|to laugh
iyak|um|umiyak|to cry
ngiti|um|ngumiti|to smile
kanta|um|kumanta|to sing
sayaw|um|sumayaw|to dance
langoy|um|lumangoy|to swim
talon|um|tumalon|to jump
lipad|um|lumipad|to fly
sagot|um|sumagot|to answer
tanong|mag|magtanong|to ask
tulong|um|tumulong|to help
sama|um|sumama|to come along
sali|um|sumali|to join
sunod|um|sumunod|to follow
tawag|um|tumawag|to call
gawa|um|gumawa|to make
gamit|um|gumamit|to use
hingi|um|humingi|to ask for something
hiram|um|humiram|to borrow
hinto|um|huminto|to stop
higa|um|humiga|to lie down
tingin|um|tumingin|to look
kinig|ma|makinig|to listen
pili|um|pumili|to choose
tanggap|um|tumanggap|to receive
bigay|mag|magbigay|to give
luto|mag|magluto|to cook
laba|mag|maglaba|to do laundry
linis|mag|maglinis|to clean
aral|mag|mag-aral|to study
laro|mag|maglaro|to play
trabaho|mag|magtrabaho|to work
turo|mag|magturo|to teach
salita|mag|magsalita|to speak
usap|mag|mag-usap|to talk with each other
isip|mag|mag-isip|to think
hintay|mag|maghintay|to wait
hanap|mag|maghanap|to search
tago|mag|magtago|to hide
dala|mag|magdala|to bring
bayad|mag|magbayad|to pay
benta|mag|magbenta|to sell
tanim|mag|magtanim|to plant
walis|mag|magwalis|to sweep
simula|mag|magsimula|to begin
bihis|mag|magbihis|to get dressed
suot|mag|magsuot|to wear
sipilyo|mag|magsipilyo|to brush the teeth
pahinga|mag|magpahinga|to rest
dasal|mag|magdasal|to pray
kuwento|mag|magkuwento|to tell a story
maneho|mag|magmaneho|to drive
ingat|mag|mag-ingat|to be careful
sikap|mag|magsikap|to strive
pasalamat|mag|magpasalamat|to thank
alaga|mag|mag-alaga|to take care of
handa|mag|maghanda|to prepare
hugas|mag|maghugas|to wash
tulog|ma|matulog|to sleep
ligo|ma|maligo|to bathe
nood|ma|manood|to watch
galit|ma|magalit|to get angry
takot|ma|matakot|to be afraid
tuwa|ma|matuwa|to be glad
gutom|ma|magutom|to get hungry
uhaw|ma|mauhaw|to get thirsty
pagod|ma|mapagod|to get tired
hulog|ma|mahulog|to fall
wala|ma|mawala|to get lost
kita|ma|makita|to see
rinig|ma|marinig|to hear
tuto|ma|matuto|to learn
alala|ma|maalala|to remember
sira|ma|masira|to get broken
hiya|ma|mahiya|to be shy
kain|in|kainin|to eat something
inom|in|inumin|to drink something
basa|in|basahin|to read something
bili|in|bilhin|to buy something
luto|in|lutuin|to cook something
gamit|in|gamitin|to use something
gawa|in|gawin|to do something
hanap|in|hanapin|to look for something
kuha|in|kunin|to get something
sabi|in|sabihin|to say something
tawag|in|tawagin|to call someone
mahal|in|mahalin|to love someone
linis|in|linisin|to clean something
sira|in|sirain|to destroy something
tanggap|in|tanggapin|to accept something
isip|in|isipin|to think about something
ayos|in|ayusin|to fix something
bilang|in|bilangin|to count something
sulat|in|sulatin|to write something
yakap|in|yakapin|to hug someone
bigay|i|ibigay|to give something
luto|i|iluto|to cook something
sulat|i|isulat|to write something down
sara|i|isara|to close something
bukas|an|buksan|to open something
tago|i|itago|to hide something
lagay|i|ilagay|to put something
turo|i|ituro|to teach or point to something
balik|i|ibalik|to give back something
tapon|i|itapon|to throw something away
kuwento|i|ikuwento|to tell a story about something
hugas|an|hugasan|to wash something
bayad|an|bayaran|to pay for something
punta|an|puntahan|to go to a place or person
tingin|an|tingnan|to look at something
hawak|an|hawakan|to hold something
laba|an|labhan|to launder something
bigay|an|bigyan|to give to someone
palit|an|palitan|to replace something
bantay|an|bantayan|to watch over something
hingi|an|hingan|to ask something from someone
"""

# TL|EN|uri|halimbawa TL|halimbawa EN
VOCAB = """
abala|busy; bother|pang-uri|Abala siya sa trabaho.|She is busy with work.
abot-tanaw|horizon|pangngalan|Lumubog ang araw sa abot-tanaw.|The sun sank at the horizon.
adhikain|aspiration; ideal|pangngalan|May adhikain siyang makatulong.|He has an aspiration to help.
agam-agam|doubt; misgiving|pangngalan|Nawala ang agam-agam ko.|My misgivings went away.
alaala|memory|pangngalan|Masaya ang alaala ng tag-init.|Summer is a happy memory.
alamat|legend|pangngalan|Binasa namin ang alamat ng pinya.|We read the legend of the pineapple.
alinlangan|hesitation; doubt|pangngalan|Sumagot siya nang walang alinlangan.|She answered without hesitation.
alituntunin|rule; guideline|pangngalan|Sundin ang alituntunin ng paaralan.|Follow the school rules.
aliw|comfort; amusement|pangngalan|Aliw niya ang musika.|Music is his comfort.
ambag|contribution|pangngalan|Malaki ang ambag niya sa proyekto.|His contribution to the project was big.
ambon|drizzle|pangngalan|Umambon kaninang umaga.|It drizzled this morning.
anyaya|invitation|pangngalan|Tinanggap ko ang anyaya.|I accepted the invitation.
antok|sleepiness|pangngalan|Inabot ako ng antok.|Sleepiness caught up with me.
aplaya|beach|pangngalan|Naglakad kami sa aplaya.|We walked on the beach.
asal|manners; behavior|pangngalan|Mabuti ang asal ng bata.|The child has good manners.
balak|plan; intention|pangngalan|Balak kong mag-aral ulit.|I plan to study again.
balakid|obstacle|pangngalan|Nalampasan niya ang bawat balakid.|She got past every obstacle.
balat|skin|pangngalan|Sensitibo ang balat ko.|My skin is sensitive.
bantog|famous; renowned|pang-uri|Bantog siyang manunulat.|He is a renowned writer.
barkada|group of close friends|pangngalan|Kasama ko ang barkada.|I'm with my group of friends.
batid|known; aware of|pang-uri|Batid niya ang totoo.|She knows the truth.
batikan|expert; veteran|pang-uri|Batikan siyang guro.|He is a veteran teacher.
bihira|rare; seldom|pang-abay|Bihira siyang magalit.|He seldom gets angry.
biyaya|blessing; grace|pangngalan|Salamat sa biyaya.|Thank you for the blessing.
bugtong|riddle|pangngalan|Sagutin mo ang bugtong.|Answer the riddle.
bukal|spring water|pangngalan|Malamig ang tubig sa bukal.|The spring water is cold.
bulong|whisper|pangngalan|Narinig ko ang bulong niya.|I heard her whisper.
busilak|pure; pure white|pang-uri|Busilak ang puso niya.|She has a pure heart.
busog|full (after eating)|pang-uri|Busog na ako.|I'm full.
daing|moan; complaint; dried fish|pangngalan|Narinig ang daing ng maysakit.|The sick man's moan was heard.
dalampasigan|seashore|pangngalan|Malinis ang dalampasigan.|The seashore is clean.
dalisay|pure; clean|pang-uri|Dalisay ang tubig.|The water is pure.
damdamin|feelings; emotion|pangngalan|Iniingatan ko ang damdamin niya.|I am careful with her feelings.
dangal|honor; dignity|pangngalan|May dangal ang bawat trabaho.|Every job has dignity.
dapithapon|dusk; late afternoon|pangngalan|Umuwi kami ng dapithapon.|We went home at dusk.
daluyong|storm surge; big wave|pangngalan|Mapanganib ang daluyong.|A storm surge is dangerous.
delikado|dangerous|pang-uri|Delikado ang daan sa gabi.|The road is dangerous at night.
dukha|poor; needy|pang-uri|Tumulong siya sa mga dukha.|He helped the poor.
duyan|hammock; cradle|pangngalan|Natulog ang bata sa duyan.|The child slept in the hammock.
gabay|guide|pangngalan|Gabay ko ang payo ni Lola.|Grandma's advice is my guide.
galak|joy; delight|pangngalan|Naiyak siya sa galak.|She cried with joy.
galang|respect|pangngalan|May galang siya sa matatanda.|He has respect for elders.
gantimpala|prize; reward|pangngalan|Nanalo siya ng gantimpala.|She won a prize.
gulat|surprise; shock|pangngalan|Napasigaw siya sa gulat.|He shouted in surprise.
guniguni|hallucination; imagination|pangngalan|Guniguni mo lang iyon.|It was only your imagination.
gunita|recollection; memory|pangngalan|Nanatili siya sa gunita ko.|He stayed in my memory.
hadlang|hindrance|pangngalan|Hindi hadlang ang edad.|Age is not a hindrance.
haka-haka|speculation; guess|pangngalan|Haka-haka lang ang balita.|The news is only speculation.
halakhak|loud laughter|pangngalan|Malakas ang halakhak niya.|His laughter is loud.
halaga|value; price|pangngalan|Alam ko ang halaga ng oras.|I know the value of time.
hamon|challenge|pangngalan|Tinanggap niya ang hamon.|She accepted the challenge.
hangarin|goal; desire|pangngalan|Mabuti ang hangarin niya.|His intention is good.
harana|serenade|pangngalan|Nakikinig siya sa harana.|She listens to the serenade.
hilig|hobby; inclination|pangngalan|Hilig ko ang pagguhit.|Drawing is my hobby.
himala|miracle|pangngalan|Isang himala ang paggaling niya.|His recovery was a miracle.
himig|melody; tune|pangngalan|Maganda ang himig ng kanta.|The melody of the song is beautiful.
hinagpis|grief; anguish|pangngalan|Ramdam ang hinagpis ng ina.|The mother's grief was felt.
hinuha|inference|pangngalan|Tama ang hinuha mo.|Your inference is right.
hiwaga|mystery|pangngalan|May hiwaga sa lumang bahay.|There is a mystery in the old house.
hudyat|signal; cue|pangngalan|Hintayin ang hudyat.|Wait for the signal.
hukay|pit; hole|pangngalan|Malalim ang hukay.|The pit is deep.
ingay|noise|pangngalan|Hindi ako makatulog sa ingay.|I can't sleep because of the noise.
inggit|envy|pangngalan|Iwasan ang inggit.|Avoid envy.
inip|boredom; impatience|pangngalan|Inip na inip ako sa pila.|I was so bored in line.
irog|beloved; sweetheart|pangngalan|Sumulat siya sa kaniyang irog.|He wrote to his beloved.
kabuluhan|sense; meaning|pangngalan|May kabuluhan ang sinabi niya.|What she said has meaning.
kabutihan|goodness; kindness|pangngalan|Salamat sa kabutihan mo.|Thank you for your kindness.
kagubatan|forest|pangngalan|Alagaan ang kagubatan.|Take care of the forest.
kaibigan|friend|pangngalan|Matagal ko na siyang kaibigan.|She has long been my friend.
kakulangan|shortage; lack|pangngalan|May kakulangan sa bigas.|There is a shortage of rice.
kalat|mess; scattered|pangngalan|Linisin ang kalat.|Clean up the mess.
kalikasan|nature|pangngalan|Mahalin ang kalikasan.|Love nature.
kaluluwa|soul|pangngalan|Ipinagdasal ang kaniyang kaluluwa.|They prayed for his soul.
kapalaran|fate; destiny|pangngalan|Hawak mo ang iyong kapalaran.|You hold your own fate.
kapayapaan|peace|pangngalan|Hangad namin ang kapayapaan.|We wish for peace.
kapitbahay|neighbor|pangngalan|Mabait ang kapitbahay namin.|Our neighbor is kind.
karunungan|wisdom; knowledge|pangngalan|Yaman ang karunungan.|Knowledge is wealth.
katahimikan|silence|pangngalan|Gusto ko ang katahimikan ng gabi.|I like the silence of the night.
katarungan|justice|pangngalan|Humingi sila ng katarungan.|They asked for justice.
katotohanan|truth|pangngalan|Sabihin mo ang katotohanan.|Tell the truth.
kislap|sparkle|pangngalan|May kislap ang mata niya.|There is a sparkle in her eyes.
kuripot|stingy|pang-uri|Kuripot siya sa sarili.|He is stingy with himself.
kusang-loob|voluntary; of one's own will|pang-abay|Tumulong siya nang kusang-loob.|He helped of his own will.
kutob|hunch; gut feeling|pangngalan|May kutob akong darating siya.|I have a hunch she will come.
lakambini|muse; noble lady|pangngalan|Siya ang lakambini ng pista.|She is the muse of the fiesta.
lamay|funeral wake; vigil|pangngalan|Pumunta kami sa lamay.|We went to the wake.
lambing|tenderness; affection|pangngalan|May lambing ang boses niya.|There is tenderness in her voice.
lihim|secret|pangngalan|Iniingatan ko ang lihim mo.|I keep your secret.
likas|natural|pang-uri|Likas sa kaniya ang pagtulong.|Helping is natural to her.
lingkod|servant; service|pangngalan|Lingkod-bayan siya.|He is a public servant.
liham|letter|pangngalan|Sumulat ako ng liham.|I wrote a letter.
lubos|complete; utter|pang-uri|Lubos ang tiwala ko sa iyo.|I trust you completely.
lumbay|sorrow; loneliness|pangngalan|Binalot siya ng lumbay.|Sorrow wrapped around him.
lungkot|sadness|pangngalan|Lilipas din ang lungkot.|Sadness will pass.
maalinsangan|humid; muggy|pang-uri|Maalinsangan ang hapon.|The afternoon is humid.
maamo|gentle; tame|pang-uri|Maamo ang aso nila.|Their dog is gentle.
maaliwalas|bright and airy; clear|pang-uri|Maaliwalas ang silid.|The room is bright and airy.
mabagal|slow|pang-uri|Mabagal ang internet.|The internet is slow.
mabango|fragrant|pang-uri|Mabango ang sampagita.|Sampagita is fragrant.
mabigat|heavy|pang-uri|Mabigat ang bag.|The bag is heavy.
madasalin|prayerful|pang-uri|Madasalin si Lola.|Grandma is prayerful.
madilim|dark|pang-uri|Madilim na sa labas.|It's dark outside.
magalang|polite; respectful|pang-uri|Magalang siyang sumagot.|He answered politely.
magiliw|affectionate; friendly|pang-uri|Magiliw siya sa bisita.|She is friendly to guests.
magulo|messy; chaotic|pang-uri|Magulo ang mesa.|The table is messy.
mahinahon|calm; composed|pang-uri|Mahinahon siyang magsalita.|She speaks calmly.
mahinhin|modest; demure|pang-uri|Mahinhin siyang kumilos.|She moves modestly.
mahiyain|shy|pang-uri|Mahiyain ang bunso.|The youngest is shy.
makabayan|patriotic|pang-uri|Makabayan ang awit.|The song is patriotic.
makasarili|selfish|pang-uri|Huwag kang makasarili.|Don't be selfish.
makulit|persistent; naughty|pang-uri|Makulit ang pamangkin ko.|My nephew is naughty.
malambot|soft|pang-uri|Malambot ang unan.|The pillow is soft.
malamig|cold|pang-uri|Malamig ang tubig.|The water is cold.
malawak|wide; vast|pang-uri|Malawak ang bukid.|The field is vast.
malikhain|creative|pang-uri|Malikhain ang mga bata.|Children are creative.
malinaw|clear|pang-uri|Malinaw ang paliwanag.|The explanation is clear.
mangmang|ignorant|pang-uri|Walang mangmang sa gustong matuto.|No one who wants to learn stays ignorant.
mapagbigay|generous|pang-uri|Mapagbigay ang mag-asawa.|The couple is generous.
mapagkumbaba|humble|pang-uri|Mapagkumbaba siya kahit sikat.|She is humble even if famous.
mapagpatawa|humorous|pang-uri|Mapagpatawa si Tito.|Uncle is humorous.
mapanganib|risky; dangerous|pang-uri|Mapanganib ang bagyo.|The storm is dangerous.
mapanuri|critical; discerning|pang-uri|Maging mapanuri sa balita.|Be critical of the news.
marangal|honorable; decent|pang-uri|Marangal ang trabaho niya.|His work is honorable.
marangya|luxurious|pang-uri|Marangya ang kasal.|The wedding was luxurious.
marilag|splendid; lovely|pang-uri|Marilag ang tanawin.|The view is splendid.
marupok|fragile; weak|pang-uri|Marupok ang lumang upuan.|The old chair is fragile.
masigasig|diligent; persistent|pang-uri|Masigasig siyang mag-aral.|She studies with persistence.
masipag|hardworking|pang-uri|Masipag ang tatay ko.|My father is hardworking.
masungit|grumpy; harsh|pang-uri|Masungit siya kapag gutom.|He is grumpy when hungry.
matalino|intelligent|pang-uri|Matalino ang kapatid ko.|My sibling is intelligent.
matamlay|listless; lacking energy|pang-uri|Matamlay ang pusa.|The cat is listless.
matapang|brave; strong (coffee)|pang-uri|Matapang ang bumbero.|The firefighter is brave.
matapat|honest; loyal|pang-uri|Matapat siyang kaibigan.|He is a loyal friend.
matatag|stable; strong|pang-uri|Matatag ang pamilya nila.|Their family is strong.
matatas|fluent|pang-uri|Matatas siyang mag-Ingles.|She is fluent in English.
matiyaga|patient; persevering|pang-uri|Matiyaga ang guro.|The teacher is patient.
matipid|thrifty|pang-uri|Matipid si Nanay.|Mother is thrifty.
mayabang|boastful; arrogant|pang-uri|Ayoko ng mayabang.|I don't like boastful people.
mithiin|dream; goal|pangngalan|Abutin mo ang iyong mithiin.|Reach your goal.
mungkahi|suggestion|pangngalan|Maganda ang mungkahi mo.|Your suggestion is good.
nakakainip|boring|pang-uri|Nakakainip ang pila.|The line is boring.
ngiti|smile|pangngalan|Maganda ang ngiti mo.|Your smile is beautiful.
ninuno|ancestor|pangngalan|Mandaragat ang mga ninuno natin.|Our ancestors were sailors.
opisyal|official|pang-uri|Opisyal na ang resulta.|The result is official.
paalam|goodbye; permission|pangngalan|Hindi siya nagpaalam.|He didn't say goodbye.
pabaya|careless; negligent|pang-uri|Huwag maging pabaya.|Don't be careless.
pag-asa|hope|pangngalan|May pag-asa pa.|There is still hope.
pagkakataon|opportunity; chance|pangngalan|Bigyan mo ako ng pagkakataon.|Give me a chance.
pagkukulang|shortcoming|pangngalan|Aminado ako sa aking pagkukulang.|I admit my shortcoming.
paghanga|admiration|pangngalan|Malaki ang paghanga ko sa iyo.|I have great admiration for you.
pagsisisi|regret|pangngalan|Nasa huli ang pagsisisi.|Regret comes at the end.
pahimakas|last farewell|pangngalan|Binasa ang kaniyang pahimakas.|His last farewell was read.
pakiusap|request; plea|pangngalan|May pakiusap ako.|I have a request.
palagay|opinion|pangngalan|Ano ang palagay mo?|What is your opinion?
pamahiin|superstition|pangngalan|Naniniwala siya sa pamahiin.|He believes in superstition.
pamana|heritage; inheritance|pangngalan|Pamana ito ni Lolo.|This is an inheritance from Grandpa.
panaginip|dream (while asleep)|pangngalan|Kakaiba ang panaginip ko.|My dream was strange.
pananagutan|responsibility; accountability|pangngalan|May pananagutan tayo sa isa't isa.|We have a responsibility to each other.
pangako|promise|pangngalan|Tinupad niya ang pangako.|She kept her promise.
pangarap|dream; ambition|pangngalan|Pangarap kong maging doktor.|My dream is to be a doctor.
panghihinayang|feeling of waste or regret|pangngalan|Ramdam ko ang panghihinayang.|I feel the regret.
paniniwala|belief|pangngalan|Igalang ang paniniwala ng iba.|Respect other people's beliefs.
paraluman|muse; guiding star|pangngalan|Siya ang paraluman ng makata.|She is the poet's muse.
pasensiya|patience|pangngalan|Salamat sa pasensiya.|Thank you for your patience.
pasiya|decision|pangngalan|Igalang ang pasiya niya.|Respect her decision.
patnubay|guidance|pangngalan|Kailangan ng bata ang patnubay.|A child needs guidance.
payapa|peaceful|pang-uri|Payapa ang baryo.|The village is peaceful.
pighati|deep sorrow|pangngalan|Ibinahagi niya ang kaniyang pighati.|She shared her deep sorrow.
pinagmulan|origin|pangngalan|Alamin ang pinagmulan ng salita.|Learn the origin of the word.
pook|place; site|pangngalan|Makasaysayan ang pook na ito.|This place is historic.
puna|criticism; remark|pangngalan|Tanggapin ang puna.|Accept the criticism.
puri|honor; praise|pangngalan|Ipinagtanggol niya ang kaniyang puri.|She defended her honor.
pusok|impulsiveness; intensity|pangngalan|Dala ng pusok ng kabataan.|It was the impulsiveness of youth.
salamin|mirror; glass|pangngalan|Tumingin siya sa salamin.|She looked in the mirror.
salapi|money; currency|pangngalan|Mag-ingat sa pekeng salapi.|Beware of fake currency.
sambayanan|the nation; community|pangngalan|Para sa sambayanan ang proyekto.|The project is for the nation.
sandigan|support; someone to lean on|pangngalan|Ikaw ang sandigan ko.|You are the one I lean on.
sanggol|infant|pangngalan|Tulog ang sanggol.|The infant is asleep.
sanhi|cause|pangngalan|Alamin ang sanhi ng sunog.|Find out the cause of the fire.
sapat|enough|pang-uri|Sapat na ang tulog ko.|My sleep is enough.
sigla|energy; liveliness|pangngalan|Bumalik ang sigla niya.|Her energy came back.
silakbo|outburst of feeling|pangngalan|Dala ng silakbo ng damdamin.|It came from an outburst of emotion.
silid|room|pangngalan|Malinis ang silid.|The room is clean.
siklab|sudden blaze; spark|pangngalan|Nakita ang siklab ng apoy.|The blaze of fire was seen.
simoy|breeze|pangngalan|Malamig ang simoy ng hangin.|The breeze is cool.
sining|art|pangngalan|Mahilig siya sa sining.|She is fond of art.
sulyap|glance|pangngalan|Isang sulyap lang.|Just one glance.
sumpa|curse; oath|pangngalan|May sumpa raw ang lugar.|They say the place has a curse.
taglay|possessed; having|pang-uri|Taglay niya ang talino.|He has intelligence.
tahanan|home|pangngalan|Masaya ang tahanan nila.|Their home is happy.
takdang-aralin|homework|pangngalan|Tapos na ang takdang-aralin ko.|My homework is done.
takipsilim|twilight; dusk|pangngalan|Umuwi siya bago magtakipsilim.|He went home before twilight.
talambuhay|biography|pangngalan|Binasa ko ang talambuhay ni Mabini.|I read Mabini's biography.
talata|paragraph|pangngalan|Sumulat ng isang talata.|Write one paragraph.
talinghaga|metaphor; parable|pangngalan|Puno ng talinghaga ang tula.|The poem is full of metaphors.
tamad|lazy|pang-uri|Hindi siya tamad, pagod lang.|He isn't lazy, just tired.
tanawin|view; scenery|pangngalan|Ang ganda ng tanawin!|What a beautiful view!
tanyag|famous; popular|pang-uri|Tanyag ang kanta.|The song is popular.
tapang|courage|pangngalan|Hinangaan ang tapang niya.|His courage was admired.
tiwala|trust|pangngalan|May tiwala ako sa iyo.|I have trust in you.
tukso|temptation; teasing|pangngalan|Iwasan ang tukso.|Avoid temptation.
tuldok|period (punctuation); dot|pangngalan|Lagyan ng tuldok ang dulo.|Put a period at the end.
tulin|speed; swiftness|pangngalan|Bawasan ang tulin.|Reduce your speed.
tungkulin|duty|pangngalan|Gampanan ang tungkulin.|Do your duty.
ugali|habit; character|pangngalan|Maganda ang ugali niya.|He has a good character.
ulap|cloud|pangngalan|Puti ang ulap.|The cloud is white.
ulila|orphan|pangngalan|Kinupkop nila ang ulila.|They took in the orphan.
unawa|comprehension; understanding|pangngalan|Humihingi ako ng unawa.|I ask for understanding.
usok|smoke|pangngalan|Makapal ang usok.|The smoke is thick.
walang-hanggan|eternal; endless|pang-uri|Walang-hanggan ang pasasalamat ko.|My gratitude is endless.
yabag|footstep sound|pangngalan|Narinig ko ang yabag sa hagdan.|I heard footsteps on the stairs.
yaman|wealth|pangngalan|Kalusugan ang tunay na yaman.|Health is true wealth.
yapak|footprint; footstep|pangngalan|Sinundan niya ang yapak ng ama.|He followed his father's footsteps.
"""

# EN salita|EN kahulugan|TL|halimbawa
ENGLISH_WORDS = """
abundant|more than enough; plentiful|sagana|Rice is abundant this season.
accurate|correct and exact|tumpak|Check that the figures are accurate.
adequate|enough for what is needed|sapat|We have adequate time to finish.
advocate|to support a cause in public; a person who does this|magtaguyod; tagapagtaguyod|She is an advocate for clean water.
ambiguous|having more than one possible meaning|malabo; may dalawang kahulugan|His answer was ambiguous.
ambitious|having a strong wish to succeed|mapangarapin|She is ambitious and works hard.
anticipate|to expect and prepare for|asahan|We anticipate heavy traffic.
anxious|worried and nervous|balisa|He felt anxious before the exam.
apathy|lack of interest or concern|kawalang-malasakit|Voter apathy is a problem.
arrogant|thinking you are better than others|mayabang|Nobody likes an arrogant boss.
authentic|real; not fake|tunay|This is an authentic Ifugao carving.
benevolent|kind and generous|mapagkawanggawa|A benevolent donor paid the bill.
bias|unfair leaning toward one side|pagkiling|The report shows bias.
candid|honest and direct|tapat; prangka|Thank you for your candid reply.
cautious|careful to avoid danger|maingat|Be cautious on wet roads.
coherent|clear and logical|malinaw at magkakaugnay|Write a coherent paragraph.
collaborate|to work together|magtulungan|The two teams collaborate well.
compassion|care for people who suffer|habag; malasakit|Nurses show compassion.
compromise|an agreement where each side gives up something|kompromiso; pagbibigayan|They reached a compromise.
concise|short and clear|maikli at malinaw|Keep your email concise.
consensus|general agreement|pinagkaisahan|The group reached a consensus.
consistent|always the same in quality or behavior|di-pabago-bago|Be consistent with your savings.
controversial|causing public argument|kontrobersiyal|The plan is controversial.
credible|able to be believed|kapani-paniwala|Use credible sources.
curious|wanting to know or learn|mausisa|Children are naturally curious.
deceive|to make someone believe something false|manlinlang|Scammers deceive people.
dedicated|giving much time and effort|tapat sa gawain|He is a dedicated teacher.
deteriorate|to become worse|lumala|The road began to deteriorate.
diligent|hardworking and careful|masigasig|A diligent student reviews daily.
diverse|made up of many different kinds|sari-sari|We have a diverse class.
eager|wanting something very much|sabik|She is eager to learn.
efficient|working well without waste|episyente; mabisa|This fan is energy efficient.
eloquent|speaking or writing in a moving way|mahusay magsalita|His speech was eloquent.
empathy|the ability to feel what others feel|pakikiramdam sa kapwa|Listen with empathy.
endeavor|a serious effort|pagsisikap|Good luck in your new endeavor.
enhance|to make better|pagandahin; paghusayin|Salt can enhance the flavor.
ephemeral|lasting a very short time|panandalian|Fame can be ephemeral.
essential|absolutely needed|mahalaga; kailangan|Water is essential to life.
evident|easy to see|halata|Her joy was evident.
exaggerate|to make something seem bigger than it is|magpalabis|Don't exaggerate the story.
feasible|possible to do|magagawa|Is the plan feasible?
flourish|to grow well|yumabong|Small shops flourish here.
frugal|careful with money|matipid|A frugal family saves more.
genuine|real; sincere|tunay; tapat|He gave a genuine apology.
hinder|to make it hard to happen|hadlangan|Noise can hinder study.
hypocrite|a person who does not do what he preaches|ipokrito|Don't be a hypocrite.
impartial|fair; not taking sides|walang kinikilingan|A judge must be impartial.
impulsive|acting without thinking first|padalos-dalos|Avoid impulsive buying.
inevitable|sure to happen|di-maiiwasan|Change is inevitable.
innovative|using new ideas|makabago|They built an innovative app.
integrity|being honest and having strong principles|integridad|A leader needs integrity.
meticulous|very careful about details|metikuloso; masinop|She is meticulous with records.
mundane|ordinary and not exciting|pangkaraniwan|He did mundane chores.
negligent|not taking proper care|pabaya|The driver was negligent.
nostalgia|a warm longing for the past|pananabik sa nakaraan|Old songs bring nostalgia.
objective|based on facts, not feelings; a goal|walang kinikilingan; layunin|Stay objective when judging.
obsolete|no longer used|laos na|Floppy disks are obsolete.
obstinate|refusing to change one's mind|matigas ang ulo|The obstinate goat won't move.
optimistic|expecting good things|positibo ang pananaw|I am optimistic about tomorrow.
perseverance|continuing even when it is hard|tiyaga|Perseverance made her pass.
persuade|to make someone agree|manghikayat|He tried to persuade me.
pessimistic|expecting bad things|negatibo ang pananaw|Don't be so pessimistic.
plausible|seeming likely to be true|kapani-paniwala|That is a plausible reason.
pragmatic|practical; based on what works|praktikal|She took a pragmatic view.
procrastinate|to delay doing something|magpaliban|I procrastinate when I'm tired.
profound|very deep or great|malalim|The book had a profound effect.
prudent|wise and careful|maingat; mabuting magpasiya|It is prudent to save.
redundant|more than needed; repeated|paulit-ulit; sobra|Remove redundant words.
relevant|connected to the topic|may kaugnayan|Give relevant examples.
reliable|able to be trusted|maaasahan|He is a reliable friend.
reluctant|not willing|nag-aatubili|She was reluctant to speak.
rigorous|very strict and thorough|mahigpit; masusi|The training is rigorous.
skeptical|having doubts|nag-aalinlangan|I am skeptical of the offer.
spontaneous|done without planning|biglaan; kusang-loob|We took a spontaneous trip.
subtle|not obvious; delicate|di-halata|There is a subtle change.
sufficient|enough|sapat|One cup is sufficient.
superficial|only on the surface|mababaw|It is only a superficial cut.
sympathy|feeling sorry for someone's trouble|pakikiramay|Please accept my sympathy.
tedious|long, slow and boring|nakakainip|Encoding can be tedious.
tentative|not final|pansamantala; di pa tiyak|This is a tentative schedule.
thorough|complete and careful|masusi|Do a thorough check.
tolerant|accepting of differences|mapagparaya|Be tolerant of other views.
transparent|clear; open and honest|malinaw; bukas|The budget is transparent.
trivial|not important|walang gaanong halaga|Don't fight over trivial things.
ubiquitous|found everywhere|nasa lahat ng dako|Phones are ubiquitous.
unanimous|with everyone agreeing|nagkakaisa ang lahat|The vote was unanimous.
urgent|needing action right away|apurahan|This is an urgent message.
versatile|able to do many things|maraming kayang gawin|She is a versatile actress.
viable|able to work or succeed|maaaring magtagumpay|Is the business viable?
vigilant|watching carefully for danger|mapagbantay|Stay vigilant against scams.
vivid|bright; very clear in the mind|matingkad|I have a vivid memory of it.
vulnerable|easily hurt|madaling masaktan|Children are vulnerable in floods.
zealous|full of strong energy for a cause|masigasig|He is a zealous supporter.
"""

# sawikain|EN|TL
SAWIKAIN = """
agaw-buhay|between life and death|naghihingalo; malapit nang mamatay
alilang-kanin|a servant paid only with food|katulong na pagkain lang ang bayad
anak-dalita|born poor|ipinanganak na mahirap
anak-pawis|a laborer or working-class person|manggagawa; karaniwang tao
asal-hayop|behaving cruelly, like a beast|masama o malupit ang ugali
bagong-tao|a young single man|binata
bahag ang buntot|cowardly|duwag
balat-kalabaw|thick-skinned; not easily shamed|makapal ang mukha; hindi tinatablan ng hiya
balitang-kutsero|unreliable news; gossip|balitang hindi totoo o hindi tiyak
basang-sisiw|looking pitiful and helpless|kaawa-awa
buto't balat|very thin; skin and bones|payat na payat
buwaya sa katihan|a greedy lender or grabber|ganid; nagpapautang nang napakalaki ang tubo
dalawa ang bibig|a very talkative person|napakadaldal
dalawa ang mukha|two-faced|kabila-kabila; hindi tapat
di-makabasag-pinggan|very gentle and prim|mahinhing kumilos
galit sa pera|a big spender|gastador
ginintuang puso|a heart of gold; very kind|napakabuti ng loob
hampaslupa|a vagabond; a lazy poor person (insulting)|palaboy; tamad na mahirap (nakaiinsulto)
haba ng buhok|proud because someone is courting or adoring you|feeling maganda dahil may nanliligaw
hawak sa leeg|under someone's control|sunud-sunuran sa iba
hulog ng langit|a blessing; heaven-sent|biyaya; dumating sa tamang oras
ikapitong langit|great happiness|labis na kaligayahan
isang kahig, isang tuka|living hand to mouth|sapat lang sa araw-araw ang kinikita
isulat sa tubig|forget it; don't count on it|kalimutan na; huwag nang asahan
itaga sa bato|mark my words; remember it well|tandaan at asahang matutupad
kabiyak ng dibdib|spouse; better half|asawa
kapit sa patalim|forced into danger by need|gagawin kahit mapanganib dahil gipit
kumukulo ang dugo|very angry|galit na galit
kumukulo ang tiyan|hungry|gutom na gutom
lumaki ang ulo|became conceited|yumabang
lumagay sa tahimik|to get married and settle down|nag-asawa
mababa ang luha|cries easily|iyakin
mababaw ang kaligayahan|easy to please|madaling pasayahin
mabigat ang dugo|disliking someone|hindi gusto ang isang tao
magaan ang dugo|liking someone at once|palagay agad ang loob
magaan ang kamay|quick to hit|madaling manakit
magbatak ng buto|to work hard|magtrabaho nang mabuti
mahaba ang pisi|patient|mapagpasensiya
maikli ang pisi|short-tempered|madaling magalit
mainit ang ulo|in a bad mood; angry|galit; masama ang timpla
makapal ang bulsa|rich; with a lot of money|maraming pera
makapal ang mukha|shameless|walang hiya
makati ang dila|unable to keep secrets; gossipy|madaldal; tsismoso
makati ang paa|loves to wander|gala; mahilig umalis
makitid ang utak|narrow-minded|hindi bukas ang isip
malaki ang ulo|boastful; conceited|mayabang
malakas ang loob|courageous|matapang
malamig ang ulo|calm|kalmado
malawak ang isip|open-minded; understanding|madaling umunawa
malayo sa bituka|a wound that is not serious|hindi malubha ang sugat
malikot ang kamay|light-fingered; tends to steal|kumukuha ng hindi kaniya
manipis ang mukha|shy; easily embarrassed|mahiyain
matalas ang dila|sharp-tongued|masakit magsalita
matalas ang ulo|smart|matalino
matalas ang tainga|has sharp hearing|malinaw ang pandinig
matamis ang dila|a smooth talker|mahusay mambola
matigas ang ulo|stubborn|ayaw makinig o sumunod
may gatas pa sa labi|still young and inexperienced|bata pa at walang karanasan
may krus ang dila|whatever one says comes true|nagkakatotoo ang sinasabi
may tainga ang lupa|someone may be listening|may nakaririnig na iba
mukhang pera|greedy for money|laging pera ang iniisip
mahangin ang ulo|boastful|mayabang
naniningalang-pugad|courting; looking for a partner|nanliligaw
nagsusunog ng kilay|studying very hard|nag-aaral nang mabuti
nakahiga sa salapi|very rich|napakayaman
nagpuputok ang butse|furious|galit na galit
namuti ang mata|waited too long|nainip sa kahihintay
ningas-kugon|enthusiastic only at the start|masigasig lang sa simula
pabalat-bunga|insincere; said only to be polite|hindi taos sa loob
pagputi ng uwak|never|hindi mangyayari kailanman
parang aso't pusa|always fighting|laging nag-aaway
pantay ang mga paa|dead|patay na
patay-gutom|a glutton or very hungry person (insulting)|sobrang gutom o matakaw (nakaiinsulto)
samaing-palad|unlucky|malas
sanga-sangang dila|a liar|sinungaling
saling-pusa|allowed to join but not counted|kasali pero hindi binibilang
sira ang ulo|crazy; foolish|loko-loko
suntok sa hangin|a useless effort|walang saysay na gawa
taingang-kawali|pretending not to hear|nagbibingi-bingihan
takipsilim ng buhay|old age|katandaan
tulak ng bibig|just talk, not sincere|salita lang, hindi totoo sa loob
utang na loob|a debt of gratitude|pagtanaw sa kabutihang tinanggap
walang bait sa sarili|out of one's mind|wala sa katinuan
usad-pagong|very slow|napakabagal
"""

# salawikain|EN|TL
SALAWIKAIN = """
Aanhin pa ang damo kung patay na ang kabayo|Help that comes too late is useless.|Walang silbi ang tulong na huli na.
Ang bayaning nasugatan, nag-iibayo ang tapang|A true hero grows braver when hurt.|Lalong tumatapang ang tunay na bayani kapag nasaktan.
Ang hipong tulog, tinatangay ng agos|If you are idle or careless, chances pass you by.|Napag-iiwanan ang pabaya at walang ginagawa.
Ang lumalakad nang matulin, kung matinik ay malalim|Rushing leads to worse mistakes.|Mas malaki ang pagkakamali ng nagmamadali.
Ang kalusugan ay kayamanan|Health is wealth.|Mas mahalaga ang malusog na katawan kaysa pera.
Ang maglakad nang marahan, matinik man ay mababaw|Going slowly and carefully lessens harm.|Kaunti lang ang pinsala kapag maingat.
Ang sakit ng kalingkingan, damdam ng buong katawan|The pain of one is felt by the whole family or group.|Ramdam ng lahat ang problema ng isa.
Ang taong nagigipit, sa patalim kumakapit|A desperate person will take risky help.|Kahit mapanganib, papasukin ng taong gipit.
Ang tunay na kaibigan, sa gipit nasusubukan|A true friend is known in times of need.|Makikilala ang tunay na kaibigan sa oras ng pangangailangan.
Bago ka bumati ng sa ibang uling, uling mo muna ang iyong pahirin|Fix your own faults before pointing out others'.|Ayusin muna ang sariling mali bago pumuna.
Batu-bato sa langit, ang tamaan huwag magalit|A remark is not aimed at anyone, but if it fits you, don't be angry.|Walang pinatatamaan, pero kung totoo sa iyo, huwag magdamdam.
Daig ng maagap ang masipag|The one who is early beats the one who is only hardworking.|Mas nakalalamang ang kumikilos agad.
Habang maikli ang kumot, matutong mamaluktot|Live within your means.|Magtipid at magkasya sa kung ano ang mayroon.
Habang may buhay, may pag-asa|While there is life, there is hope.|Huwag mawalan ng pag-asa habang buhay.
Huli man daw at magaling, naihahabol din|Something good is still welcome even if late.|Tanggap pa rin ang mabuti kahit nahuli.
Kapag binato ka ng bato, batuhin mo ng tinapay|Answer harm with kindness.|Gantihan ng kabutihan ang masama.
Kung ano ang puno, siya ang bunga|Children take after their parents.|Mana ang anak sa magulang.
Kung ano ang itinanim, siya ring aanihin|You reap what you sow.|Babalik sa iyo ang ginawa mo.
Kung hindi ukol, hindi bubukol|If it is not meant for you, it won't happen.|Hindi mapapasaiyo ang hindi para sa iyo.
Kung may isinuksok, may madudukot|If you save, you'll have something to use later.|May magagamit ang marunong mag-ipon.
Kung may usok, may apoy|There is usually some truth behind a rumor.|May pinagmumulan ang bawat usap-usapan.
Madaling maging tao, mahirap magpakatao|It is easy to be born human, but hard to live as a good one.|Kailangang pagsikapan ang mabuting pagkatao.
Magbiro ka na sa lasing, huwag lang sa bagong gising|Don't tease someone who just woke up.|Mainitin ang ulo ng bagong gising.
Matalino man ang matsing, napaglalamangan din|Even clever people can be fooled.|Naiisahan din kahit ang matalino.
Nasa Diyos ang awa, nasa tao ang gawa|God helps those who help themselves.|Samahan ng gawa ang dasal.
Nasa huli ang pagsisisi|Regret always comes too late.|Mag-isip muna bago kumilos.
Pagkahaba-haba man daw ng prusisyon, sa simbahan din ang tuloy|However long it takes, a couple will still end up married.|Sa kasal din mauuwi ang mahabang pag-iibigan.
Sa taong walang takot, walang mataas na bakod|Nothing can stop a brave person.|Walang hadlang sa matapang.
Tikatik man kung panay ang ulan, malalim mang ilog ay aapaw|Small, steady efforts bring big results.|Malaki ang nagagawa ng kaunti pero tuloy-tuloy.
Ubos-ubos biyaya, bukas nakatunganga|If you spend everything now, you'll have nothing tomorrow.|Mawawalan bukas ang waldas ngayon.
Walang mahirap na gawa kapag dinaan sa tiyaga|No job is too hard with patience.|Kaya ang lahat kapag matiyaga.
Ang pag-aasawa ay hindi biro, 'di tulad ng kaning isusubo|Marriage is serious; you can't spit it out like hot rice.|Seryoso ang pag-aasawa at hindi basta maaatras.
Ang tubig na tahimik, malalim|Still waters run deep; quiet people may have deep thoughts.|Madalas malalim mag-isip ang tahimik.
Walang matimtimang birhen sa matiyagang manalangin|Persistence wins even the hardest heart.|Napapasagot din ng matiyaga ang pihikan.
"""

# bugtong|sagot TL|EN ng sagot
BUGTONG = """
Isang prinsesa, nakaupo sa tasa|kasoy|cashew
Dalawang batong itim, malayo ang nararating|mata|eyes
Bumbong kung liwanag, kung gabi ay dagat|banig|sleeping mat
Heto na si Kaka, bubuka-bukaka|gunting|scissors
Isang butil ng palay, sikip sa buong bahay|ilaw|light or lamp
Hindi pari, hindi hari, nagdadamit ng sari-sari|sampayan|clothesline
Maliit na bahay, puno ng mga patay|posporo|matchbox
Buto't balat, lumilipad|saranggola|kite
Nagtago si Pedro, labas ang ulo|pako|nail
May puno, walang bunga; may dahon, walang sanga|sandok|ladle
Ako ay may kaibigan, kasama ko kahit saan|anino|shadow
Baboy ko sa pulo, ang balahibo ay pako|langka|jackfruit
Kung kailan mo pinatay, saka pa humaba ang buhay|kandila|candle
Hinila ko ang baging, sumigaw ang matsing|kampana|bell
Dala mo, dala ka, dala ka ng iyong dala|sapatos|shoes
Isa ang pasukan, tatlo ang labasan|kamiseta|shirt
Malambot na parang ulap, kasama ko sa pangarap|unan|pillow
Isang balong malalim, puno ng patalim|bibig|mouth
"""

# idyoma|EN|TL
EN_IDIOMS = """
a blessing in disguise|something that seems bad but turns out good|kabutihang nagmukhang malas sa simula
a drop in the bucket|a very small part of what is needed|napakaliit na bahagi ng kailangan
actions speak louder than words|what you do matters more than what you say|mas mahalaga ang gawa kaysa salita
add insult to injury|to make a bad situation worse|palalain pa ang masama na
all ears|listening with full attention|nakikinig nang mabuti
an arm and a leg|a very high price|napakamahal
at the drop of a hat|at once, without waiting|agad-agad
back to square one|starting over from the beginning|balik sa umpisa
back to the drawing board|time to make a new plan|gumawa ulit ng bagong plano
barking up the wrong tree|looking in the wrong place or blaming the wrong person|maling tao o lugar ang tinitingnan
beat around the bush|to avoid saying the main point|magpaligoy-ligoy
bite off more than you can chew|to take on more than you can handle|kumuha ng higit sa kaya
bite the bullet|to face something hard bravely|tiisin at harapin ang mahirap
break the ice|to start a conversation and ease tension|basagin ang katahimikan
burn bridges|to ruin a relationship for good|sirain ang ugnayan nang tuluyan
burn the midnight oil|to work or study late at night|magpuyat sa trabaho o aral
butterflies in my stomach|feeling nervous|kinakabahan
by the skin of your teeth|only just; barely|muntik nang hindi umabot
call it a day|to stop working for now|tapusin na muna ang trabaho
cat got your tongue|asked when someone is silent|tanong sa hindi nagsasalita
caught red-handed|caught while doing something wrong|nahuli sa akto
cost a fortune|to be very expensive|napakamahal
cry over spilled milk|to be upset about what can't be changed|manghinayang sa tapos na
cut corners|to do something poorly to save time or money|mag-shortcut kahit bumaba ang kalidad
cut to the chase|to get to the point|dumiretso sa punto
devil's advocate|someone who argues the other side for discussion|kumokontra para masubok ang ideya
don't judge a book by its cover|don't decide based on looks|huwag humusga sa itsura
elephant in the room|an obvious problem no one talks about|halatang problemang ayaw pag-usapan
every cloud has a silver lining|there is something good in every bad event|may mabuti sa likod ng masama
face the music|to accept the results of what you did|harapin ang bunga ng ginawa
fish out of water|someone uncomfortable in a new place|naninibago; hindi sanay sa lugar
get cold feet|to become too nervous to go on|umurong dahil sa kaba
get something off your chest|to finally say what bothers you|ilabas ang kinikimkim
give the benefit of the doubt|to believe someone without proof|paniwalaan muna
go the extra mile|to do more than expected|gumawa nang higit sa inaasahan
have a change of heart|to change your opinion or feeling|magbago ang isip o loob
hit the books|to study hard|mag-aral nang mabuti
hit the nail on the head|to say exactly what is right|tamang-tama ang sinabi
hit the sack|to go to bed|matulog na
in hot water|in trouble|nasa gulo
in the same boat|in the same difficult situation|pareho ng kalagayan
it takes two to tango|both sides are responsible|dalawa ang may gawa
jump on the bandwagon|to join what is popular|makiuso
jump to conclusions|to decide without knowing all the facts|humusga agad
keep an eye on|to watch carefully|bantayan
kill two birds with one stone|to do two things with one action|dalawang bagay sa isang kilos
last straw|the final problem that makes you lose patience|huling nakaubos ng pasensiya
leave no stone unturned|to try everything possible|gawin ang lahat ng paraan
let sleeping dogs lie|don't bring up old trouble|huwag nang ungkatin ang nakaraan
let the cat out of the bag|to tell a secret by accident|nadulas at nasabi ang lihim
miss the boat|to lose a chance|mapalampas ang pagkakataon
no pain, no gain|you must work hard to succeed|walang tagumpay kung walang hirap
on cloud nine|very happy|nasa ikapitong langit; tuwang-tuwa
on the fence|undecided|hindi pa makapagpasiya
on the same page|in agreement; with the same understanding|magkaintindihan
on thin ice|in a risky position|nasa alanganin
once in a blue moon|very rarely|bihirang-bihira
pull someone's leg|to joke or tease|binibiro lang
put all your eggs in one basket|to risk everything on one thing|itaya ang lahat sa iisa
rain cats and dogs|to rain very hard|umulan nang napakalakas
read between the lines|to find the hidden meaning|unawain ang di-sinasabi
rome wasn't built in a day|great things take time|matagal bago mabuo ang malaking bagay
rule of thumb|a general guide, not an exact rule|karaniwang gabay
save for a rainy day|to keep money for hard times|mag-ipon para sa oras ng gipit
sit tight|wait patiently|maghintay lang
speak of the devil|said when the person you mention arrives|bukambibig, biglang dumating
spill the beans|to reveal a secret|ibunyag ang lihim
steal someone's thunder|to take attention meant for another|agawan ng pansin
take it with a grain of salt|don't believe it completely|huwag paniwalaan agad
the ball is in your court|it is your turn to act or decide|ikaw na ang magpapasiya
the best of both worlds|the good parts of two things at once|parehong magandang bahagi ng dalawa
the tip of the iceberg|a small part of a bigger problem|maliit na bahagi lang ng malaking problema
think outside the box|to think in a new, creative way|mag-isip nang kakaiba
through thick and thin|in good times and bad|sa hirap at ginhawa
throw in the towel|to give up|sumuko
time flies|time passes quickly|ang bilis ng panahon
turn a blind eye|to pretend not to notice|magbulag-bulagan
turn over a new leaf|to start fresh and behave better|magbagong-buhay
up in the air|not yet decided|hindi pa tiyak
walk on eggshells|to be very careful not to upset someone|mag-ingat na huwag makasakit ng loob
wear your heart on your sleeve|to show feelings openly|lantad ang damdamin
when pigs fly|never|kapag pumuti ang uwak
wild goose chase|a useless search|walang saysay na paghahanap
your guess is as good as mine|I don't know either|hindi ko rin alam
"""

# pack|slug|type|Q EN ; …|Q TL ; …|A EN|A TL|keywords
TOPICS = """
la1|noun_types|what|What are the kinds of nouns? ; What is a proper noun? ; What is a collective noun?|Ano ang mga uri ng noun? ; Ano ang proper noun?|A noun names a person, place, thing or idea. Common: any (city). Proper: specific (Manila). Concrete nouns can be sensed; abstract nouns are ideas (love). Collective nouns name a group (team). Count nouns have plurals; mass nouns (water) do not.|Ang noun ay ngalan ng tao, lugar, bagay o ideya. Common noun: pangkalahatan (city). Proper noun: tiyak (Manila). Concrete: nahahawakan; abstract: ideya (love). Collective: pangkat (team). May plural ang count noun; wala ang mass noun (water).|proper noun; common noun; abstract noun; collective noun; mass noun
la1|pronouns|what|What are the kinds of pronouns? ; What is a relative pronoun? ; What is a reflexive pronoun?|Ano ang mga uri ng pronoun? ; Ano ang reflexive pronoun?|Personal (I, me, she), possessive (mine, hers), reflexive (myself), demonstrative (this, those), relative (who, which, that), interrogative (who? what?) and indefinite (someone, each).|Personal (I, me, she), possessive (mine, hers), reflexive (myself), demonstrative (this, those), relative (who, which, that), interrogative (who? what?) at indefinite (someone, each).|pronoun; panghalip; personal pronoun; relative pronoun; reflexive
la1|simple_tenses|what|What are the simple tenses in English? ; What is simple present tense? ; What is simple past tense?|Ano ang simple tenses sa English? ; Ano ang simple present tense?|Simple present: habits and facts ("I walk"). Simple past: finished actions ("I walked"). Simple future: later actions ("I will walk"). With he, she or it, the present adds -s: "She walks."|Simple present: gawi at katotohanan ("I walk"). Simple past: tapos na ("I walked"). Simple future: mangyayari pa ("I will walk"). Sa he, she, it, may -s ang present: "She walks."|simple present; simple past; simple future; verb tense; 12 tenses
la1|progressive_tense|what|What is the present continuous tense? ; When do you use the progressive tense? ; What is past continuous?|Ano ang present continuous tense? ; Kailan ginagamit ang progressive tense?|Progressive tenses use a form of "be" + verb-ing for an action in progress: "I am eating", "I was eating when you called", "I will be eating at 7". Verbs like "know" and "want" usually don't take it.|Gumagamit ang progressive ng "be" + pandiwang -ing para sa nagaganap na kilos: "I am eating", "I was eating when you called", "I will be eating at 7". Karaniwang hindi ito ginagamit sa "know" at "want".|present continuous; progressive; ing form; past continuous
la1|perfect_tense|what|What is the present perfect tense? ; What is the past perfect tense? ; What is the difference between past and present perfect?|Ano ang present perfect tense? ; Ano ang past perfect tense?|Present perfect (have/has + past participle) links the past to now: "I have finished." Past perfect (had + past participle) shows what came first of two past actions: "She had left when I arrived."|Present perfect (have/has + past participle): may kaugnayan pa sa kasalukuyan: "I have finished." Past perfect (had + past participle): naunang nangyari sa dalawang nakaraan: "She had left when I arrived."|present perfect; past perfect; have has had; past participle
la1|articles_the|when|When do you use the article the? ; When is no article needed? ; How do you use the in English?|Kailan ginagamit ang article na the? ; Kailan walang article sa English?|Use "the" for something specific or already known ("the book I lent you"), for only one of its kind ("the sun") and with superlatives ("the tallest"). Use none for general plurals: "Dogs are loyal."|"The" kapag tiyak o alam na ("the book I lent you"), nag-iisa ("the sun") at sa superlative ("the tallest"). Walang article sa pangkalahatang maramihan: "Dogs are loyal."|article; definite article; indefinite article; determiner
la1|in_on_at|compare|What are the prepositions of time and place? ; How do you use prepositions in English?|Ano ang prepositions of time at place? ; Paano gamitin ang prepositions sa English?|From big to small. In: months, years, cities ("in May", "in Cebu"). On: days, dates, streets, surfaces ("on Monday", "on Rizal Street"). At: exact times and points ("at 3 p.m.", "at the door").|Mula malaki papaliit. In: buwan, taon, lungsod ("in May", "in Cebu"). On: araw, petsa, kalye, ibabaw ("on Monday", "on Rizal Street"). At: eksaktong oras at punto ("at 3 p.m.", "at the door").|preposition; pang-ukol; prepositions of time; prepositions of place
la1|conjunctions|what|What are conjunctions? ; What does FANBOYS stand for? ; What are subordinating conjunctions?|Ano ang conjunction? ; Ano ang FANBOYS?|Conjunctions join words or clauses. Coordinating ones are FANBOYS: for, and, nor, but, or, yet, so. Subordinating ones (because, although, if, when) start a dependent clause. Correlative ones come in pairs: either–or.|Pinag-uugnay ng conjunction ang salita o sugnay. Coordinating: FANBOYS (for, and, nor, but, or, yet, so). Subordinating: because, although, if, when. Correlative: magkapares gaya ng either–or.|FANBOYS; pangatnig; coordinating conjunction; correlative
la1|adjective_degrees|what|What are the degrees of comparison? ; What is the superlative form?|Ano ang degrees of comparison sa English? ; Ano ang superlative?|Adjectives describe nouns. Positive (tall), comparative (taller, for two) and superlative (tallest, for three or more). Long adjectives use more and most: "more careful". Irregular: good–better–best, bad–worse–worst.|Naglalarawan ng noun ang adjective. Positive (tall), comparative (taller, sa dalawa) at superlative (tallest, sa tatlo o higit pa). More at most sa mahahabang salita: "more careful". Irregular: good–better–best, bad–worse–worst.|comparative; superlative; better best; worse worst; pahambing
la1|conditionals|what|What are the types of conditional sentences? ; What is the second conditional? ; How do you use if clauses?|Ano ang mga uri ng conditional sentence? ; Paano gamitin ang if clause?|Zero: facts ("If you heat ice, it melts"). First: likely ("If it rains, I will stay"). Second: unreal now ("If I were rich, I would travel"). Third: unreal past ("If I had studied, I would have passed").|Zero: katotohanan ("If you heat ice, it melts"). First: malamang ("If it rains, I will stay"). Second: hindi totoo sa kasalukuyan ("If I were rich, I would travel"). Third: hindi nangyari ("If I had studied, I would have passed").|if clause; conditional; second conditional; subjunctive; if I were
la1|reported_speech|how|How do you change direct speech to indirect speech? ; What is reported speech? ; Direct vs indirect speech|Paano gawing indirect ang direct speech? ; Ano ang reported speech?|Drop the quotation marks, change the pronoun and move the verb one step back in time. Direct: She said, "I am tired." Indirect: She said that she was tired. "Tomorrow" becomes "the next day".|Alisin ang panipi, palitan ang panghalip at iurong ang panahunan. Direct: She said, "I am tired." Indirect: She said that she was tired. Nagiging "the next day" ang "tomorrow".|direct speech; indirect speech; reported speech; quotation
la1|gerund_infinitive|compare|What is the difference between a gerund and an infinitive? ; What is a gerund? ; What is an infinitive?|Ano ang pagkakaiba ng gerund at infinitive? ; Ano ang gerund?|A gerund is a verb with -ing used as a noun ("Swimming is fun"). An infinitive is "to" + verb ("I want to swim"). Some verbs take only one: "enjoy swimming", "decide to swim".|Ang gerund ay pandiwang -ing na gamit bilang noun ("Swimming is fun"). Ang infinitive ay "to" + pandiwa ("I want to swim"). May pandiwang isa lang ang tinatanggap: "enjoy swimming", "decide to swim".|gerund; infinitive; verbals; participle
la1|modal_verbs|what|What are modal verbs? ; When do you use can, could, may and might?|Ano ang modal verbs? ; Ano ang halimbawa ng modal verbs?|Modals come before a plain verb. Can: ability. Could: polite or past ability. May: permission or possibility. Might: smaller chance. Should: advice. Must: duty or strong certainty. Never add "to": "must go".|Nasa unahan ng payak na pandiwa ang modal. Can: kakayahan. Could: magalang. May: pahintulot o posibilidad. Might: mas maliit na tsansa. Should: payo. Must: tungkulin. Walang "to": "must go".|modals; auxiliary; must; might; should
la1|comma_rules|how|What are the rules for using commas? ; When do you use a comma? ; What is a comma splice?|Kailan ginagamit ang comma? ; Ano ang mga tuntunin sa comma?|Use a comma in lists, after an opening clause ("When it rained, we left"), before FANBOYS joining two sentences, around extra details and before a quote. Joining two sentences with only a comma is a comma splice.|Gumamit ng comma sa listahan, pagkatapos ng panimulang sugnay ("When it rained, we left"), bago ang FANBOYS na nagdurugtong ng dalawang pangungusap, at sa dagdag na detalye. Mali ang comma splice.|comma; punctuation; comma splice; kuwit; bantas
la1|semicolon_colon|compare|What is the difference between a semicolon and a colon? ; When do you use a semicolon? ; When do you use a colon?|Ano ang pagkakaiba ng semicolon at colon? ; Kailan ginagamit ang semicolon?|A semicolon joins two related full sentences: "It rained; we stayed home." A colon introduces a list or explanation after a full sentence: "Bring three things: water, food and a light."|Pinagdurugtong ng semicolon ang dalawang buong pangungusap: "It rained; we stayed home." Ipinakikilala ng colon ang listahan o paliwanag: "Bring three things: water, food and a light."|semicolon; colon; tuldok-kuwit; tutuldok; punctuation
la1|apostrophe|how|How do you use an apostrophe? ; Where do you put the apostrophe in plural possessives? ; What is a contraction?|Paano gamitin ang apostrophe sa English? ; Ano ang contraction?|Use it for missing letters (don't) and for owners: "the girl's bag" (one girl), "the girls' bags" (many), "the children's toys". Not for plurals ("photos"), and "its" (owner) has none; "it's" = it is.|Gamitin sa nawawalang titik (don't) at sa may-ari: "the girl's bag" (isa), "the girls' bags" (marami), "the children's toys". Wala sa plural ("photos") at sa "its" (may-ari); "it's" = it is.|apostrophe; possessive; contraction; kudlit
la1|fragment_runon|what|What is a sentence fragment? ; What is a run-on sentence? ; How do you fix a run-on sentence?|Ano ang sentence fragment? ; Ano ang run-on sentence?|A fragment lacks a subject, a verb or a full thought: "Because I was late." A run-on joins sentences with no proper mark: "I was late I ran." Fix it with a period, a semicolon or a conjunction.|Kulang ang fragment sa simuno, pandiwa o buong diwa: "Because I was late." Pinagdugtong nang walang bantas ang run-on: "I was late I ran." Ayusin gamit ang tuldok, semicolon o pangatnig.|fragment; run-on; sentence error; incomplete sentence
la1|figures_of_speech|what|What are the figures of speech? ; What is the difference between a simile and a metaphor? ; What is personification?|Ano ang figures of speech? ; Ano ang pagkakaiba ng simile at metaphor?|Simile compares with like or as ("brave as a lion"). Metaphor says one thing is another ("Time is gold"). Personification gives human traits ("the wind whispered"). Hyperbole exaggerates ("I could eat a horse").|Simile: may like o as ("brave as a lion"). Metaphor: tuwiran ("Time is gold"). Personification: ugaling tao sa bagay ("the wind whispered"). Hyperbole: labis-labis ("I could eat a horse").|figurative language; simile; metaphor; personification; hyperbole; irony; onomatopoeia
la1|affixes_english|what|What are prefixes and suffixes? ; What does the prefix un- mean? ; Examples of suffixes|Ano ang prefix at suffix? ; Ano ang halimbawa ng suffix?|A prefix goes before a root and changes its meaning: un- (not), re- (again), pre- (before), mis- (wrongly). A suffix goes after: -ful (full of), -less (without), -er (one who), -tion (makes a noun).|Nasa unahan ang prefix: un- (hindi), re- (ulit), pre- (bago), mis- (mali). Nasa hulihan ang suffix: -ful (puno ng), -less (wala), -er (gumagawa), -tion (nagiging pangngalan).|prefix; suffix; root word; unlapi; hulapi
la1|synonym_antonym|define|What is the difference between a synonym and an antonym? ; What is a homonym? ; What is a homophone?|Ano ang pagkakaiba ng synonym at antonym? ; Ano ang homophone?|Synonyms have nearly the same meaning (big, large). Antonyms are opposites (hot, cold). Homophones sound alike but differ in meaning (sea, see). Homonyms share spelling or sound (bat the animal, bat for baseball).|Synonym: magkasingkahulugan (big, large). Antonym: magkasalungat (hot, cold). Homophone: magkatunog pero iba ang kahulugan (sea, see). Homonym: magkapareho ang baybay o tunog (bat).|synonym; antonym; homophone; homonym; kasingkahulugan; kasalungat
la1|subject_predicate|what|What are the subject and predicate of a sentence? ; What is a direct object? ; What is a predicate?|Ano ang subject at predicate? ; Ano ang direct object?|The subject is who or what the sentence is about; the predicate says what it does or is. In "Maria reads books", Maria is the subject, "reads books" the predicate and "books" the direct object.|Ang subject ang pinag-uusapan; ang predicate ang nagsasabi tungkol dito. Sa "Maria reads books", si Maria ang subject, "reads books" ang predicate at "books" ang direct object.|subject; predicate; direct object; indirect object; simuno; panaguri
la1|tag_questions|how|What are tag questions? ; How do you make a tag question?|Ano ang tag question? ; Paano gumawa ng tag question?|A tag question turns a statement into a question by adding a short one with the opposite sign: "You're coming, aren't you?" · "She doesn't smoke, does she?" Use the same helping verb.|Ginagawang tanong ng tag question ang pahayag gamit ang maikling tanong na kabaligtaran: "You're coming, aren't you?" · "She doesn't smoke, does she?" Pareho ang helping verb.|tag question; question tag; isn't it; aren't you
la1|capitalization|when|What are the rules of capitalization? ; When do you use capital letters?|Kailan ginagamit ang capital letter sa English? ; Ano ang mga tuntunin sa capitalization?|Capitalize the first word of a sentence, the word "I", names of people, places, days, months, holidays, languages and brands, and the main words of titles. Don't capitalize seasons or directions (summer, north).|Malaking titik sa unang salita ng pangungusap, sa "I", pangalan ng tao, lugar, araw, buwan, holiday, wika at brand, at sa pamagat. Maliit sa panahon at direksiyon (summer, north).|capital letter; capitalization; uppercase; malaking titik
la1|british_american|compare|What is the difference between British and American English? ; Is it color or colour?|Ano ang pagkakaiba ng British at American English? ; Color ba o colour?|American: color, center, organize, apartment, elevator. British: colour, centre, organise, flat, lift. Both are correct; use one style throughout. Schools in the Philippines mostly follow American spelling.|American: color, center, organize, apartment, elevator. British: colour, centre, organise, flat, lift. Parehong tama; huwag lang paghaluin. American spelling ang karaniwan sa Pilipinas.|British English; American English; colour; spelling
la2|pangungusap_uri|what|What are the four kinds of sentences in Filipino by use? ; What is pasalaysay?|Ano ang mga uri ng pangungusap ayon sa gamit? ; Ano ang pasalaysay, patanong, pautos at padamdam?|By use, Filipino sentences are pasalaysay (statement, ends in a period), patanong (question), pautos or pakiusap (command or request) and padamdam (strong feeling, ends in an exclamation point).|Ayon sa gamit: pasalaysay (nagsasabi, may tuldok), patanong (nagtatanong, may tandang pananong), pautos o pakiusap (nag-uutos) at padamdam (matinding damdamin, may tandang padamdam).|pasalaysay; patanong; pautos; padamdam; uri ng pangungusap
la2|pangungusap_kayarian|what|What are the types of Filipino sentences by structure? ; What is hugnayan?|Ano ang mga uri ng pangungusap ayon sa kayarian? ; Ano ang payak, tambalan, hugnayan at langkapan?|Payak has one complete thought. Tambalan joins two with at, o, pero. Hugnayan has a main clause and a dependent one (dahil, kung, kapag). Langkapan combines tambalan and hugnayan.|Payak: isang buong diwa. Tambalan: dalawang diwang pinagdugtong ng at, o, pero. Hugnayan: isang malaya at isang di-malayang sugnay (dahil, kung, kapag). Langkapan: pinagsamang tambalan at hugnayan.|payak; tambalan; hugnayan; langkapan; sugnay; kayarian ng pangungusap
la2|simuno_panaguri|what|What are simuno and panaguri? ; What is karaniwang ayos?|Ano ang simuno at panaguri? ; Ano ang karaniwan at di-karaniwang ayos ng pangungusap?|The simuno is the topic; the panaguri tells about it. In the usual order the panaguri comes first: "Masipag si Ana." In the inverted order the simuno comes first with "ay": "Si Ana ay masipag."|Ang simuno ang pinag-uusapan; ang panaguri ang nagsasabi tungkol dito. Karaniwang ayos: una ang panaguri, "Masipag si Ana." Di-karaniwan: una ang simuno at may "ay", "Si Ana ay masipag."|simuno; panaguri; paksa; karaniwang ayos; ay
la2|kayarian_salita|what|What are the four word structures in Filipino? ; What is maylapi?|Ano ang kayarian ng salita? ; Ano ang payak, maylapi, inuulit at tambalan na salita?|Payak is a root word (bahay). Maylapi has an affix (kabahayan). Inuulit repeats all or part (bahay-bahay). Tambalan joins two words (bahay-kubo).|Payak: salitang-ugat (bahay). Maylapi: may panlapi (kabahayan). Inuulit: inulit ang buo o bahagi (bahay-bahay). Tambalan: pinagsamang dalawang salita (bahay-kubo).|kayarian ng salita; maylapi; inuulit; tambalan; salitang-ugat
la2|pangngalan_uri|what|What is pantangi and pambalana?|Ano ang mga uri ng pangngalan? ; Ano ang pantangi at pambalana?|Pantangi is a proper noun with a capital letter (Rizal, Cebu). Pambalana is a common noun (bayani, lungsod): tahas (concrete), basal (abstract, e.g. pag-ibig) or lansakan (group, e.g. kawan).|Pantangi: tiyak na ngalan, malaking titik (Rizal, Cebu). Pambalana: karaniwang ngalan (bayani, lungsod) na maaaring tahas (nahahawakan), basal (pag-ibig) o lansakan (kawan).|pantangi; pambalana; tahas; basal; lansakan; uri ng pangngalan
la2|kasarian_pangngalan|what|What are the genders of Filipino nouns? ; What is di-tiyak in Filipino grammar?|Ano ang kasarian ng pangngalan? ; Ano ang panlalaki, pambabae, di-tiyak at walang kasarian?|Four: panlalaki (tatay), pambabae (nanay), di-tiyak, which can be either (guro, pinsan), and walang kasarian for things (mesa).|Apat: panlalaki (tatay), pambabae (nanay), di-tiyak na puwedeng alinman (guro, pinsan), at walang kasarian sa mga bagay (mesa).|kasarian; panlalaki; pambabae; di-tiyak; walang kasarian
la2|panghalip_uri|what|What are the types of panghalip? ; What is panghalip panao?|Ano ang mga uri ng panghalip? ; Ano ang panghalip panao?|Panao: people (ako, ikaw, siya). Pamatlig: pointing (ito, iyan, iyon). Pananong: asking (sino, ano). Panaklaw: amount or whole (lahat, sinuman). Pamanggit: linking (na).|Panao: tao (ako, ikaw, siya). Pamatlig: itinuturo (ito, iyan, iyon). Pananong: nagtatanong (sino, ano). Panaklaw: dami o kabuuan (lahat, sinuman). Pamanggit: nag-uugnay (na).|panghalip; panao; pananong; panaklaw; pronoun
la2|ito_iyan_iyon|compare|What are the demonstrative pronouns in Tagalog? ; What is panghalip pamatlig?|Ano ang panghalip pamatlig? ; Ano ang mga halimbawa ng pamatlig?|Ito is near the speaker, iyan is near the person spoken to, and iyon is far from both. The same goes for dito, diyan, doon and nito, niyan, niyon.|Ang ito ay malapit sa nagsasalita, iyan ay malapit sa kausap, at iyon ay malayo sa dalawa. Ganoon din ang dito, diyan, doon at nito, niyan, niyon.|ito; iyan; iyon; pamatlig; dito diyan doon
la2|tayo_kami|compare|What are the inclusive and exclusive forms of we in Tagalog? ; What is inclusive we in Tagalog?|Ano ang inclusive at exclusive na panghalip sa Tagalog? ; Ano ang exclusive na tayo at kami?|Tayo includes the person you are talking to; kami leaves them out. "Kumain tayo" invites you. "Kumain kami" means we ate, without you. The same for natin and namin.|Kasama ang kausap sa tayo; hindi kasama sa kami. "Kumain tayo" ay paanyaya sa iyo. "Kumain kami" ay kami lang, wala ka. Ganoon din ang natin at namin.|tayo; kami; natin; namin; atin; amin; inclusive
la2|pang_uri_antas|what|What are the degrees of pang-uri? ; What is pasukdol?|Ano ang kaantasan ng pang-uri? ; Ano ang lantay, pahambing at pasukdol?|A pang-uri describes a noun. Lantay describes with no comparison (maganda). Pahambing compares two (mas maganda, kasingganda). Pasukdol is the highest (pinakamaganda, napakaganda).|Naglalarawan ng pangngalan ang pang-uri. Lantay: walang pinaghahambingan (maganda). Pahambing: dalawa ang inihahambing (mas maganda, kasingganda). Pasukdol: pinakamataas (pinakamaganda, napakaganda).|lantay; pahambing; pasukdol; kaantasan; pinaka
la2|pang_abay_uri|what|What are the types of pang-abay? ; What is pamaraan?|Ano ang mga uri ng pang-abay? ; Ano ang pamanahon, panlunan at pamaraan?|Pamanahon tells when (kahapon), panlunan where (sa bahay), pamaraan how (mabilis), pang-agam doubt (siguro), panang-ayon yes (oo), pananggi no (hindi) and panggaano how much (kaunti).|Pamanahon: kailan (kahapon). Panlunan: saan (sa bahay). Pamaraan: paano (mabilis). Pang-agam: di-tiyak (siguro). Panang-ayon: oo. Pananggi: hindi. Panggaano: dami (kaunti).|pang-abay; pamanahon; panlunan; pamaraan; pang-agam; adverb
la2|pokus_pandiwa|what|What is verb focus in Filipino? ; What is pokus sa layon?|Ano ang pokus ng pandiwa? ; Ano ang pokus sa tagaganap at pokus sa layon?|Focus shows what the "ang" word is. Tagaganap: the doer ("Bumili ang bata ng tinapay"). Layon: the object ("Binili ng bata ang tinapay"). There is also ganapan (place), tagatanggap (receiver) and gamit (tool).|Ipinakikita ng pokus kung ano ang "ang". Tagaganap: ang gumawa ("Bumili ang bata ng tinapay"). Layon: ang bagay ("Binili ng bata ang tinapay"). Mayroon ding ganapan, tagatanggap at kagamitan.|pokus; tagaganap; layon; ganapan; actor focus; object focus
la2|pangatnig|what|What are pangatnig in Filipino? ; Examples of Filipino conjunctions|Ano ang pangatnig? ; Ano ang mga halimbawa ng pangatnig?|Pangatnig link words, phrases or clauses: at (and), o (or), pero, ngunit, subalit (but), dahil, sapagkat (because), kung, kapag (if, when), upang, para (so that) and kaya (so).|Nag-uugnay ang pangatnig ng salita, parirala o sugnay: at, o, pero, ngunit, subalit, dahil, sapagkat, kung, kapag, upang, para at kaya.|pangatnig; ngunit; subalit; sapagkat; dahil; conjunction
la2|pang_angkop|what|What is pang-angkop? ; When do you use na, -ng and -g?|Ano ang pang-angkop? ; Ano ang mga halimbawa ng pang-angkop?|Pang-angkop links a word to its describer. After a consonant use "na" (mataas na puno); after a vowel add "-ng" (malaking bahay); after n add "-g" (hanging malamig).|Pinag-uugnay ng pang-angkop ang salita at ang naglalarawan dito. "Na" pagkatapos ng katinig (mataas na puno); "-ng" pagkatapos ng patinig (malaking bahay); "-g" pagkatapos ng n (hanging malamig).|pang-angkop; ligature; linker; na ng g
la2|pang_ukol|what|What is pang-ukol? ; What are Filipino prepositions?|Ano ang pang-ukol? ; Ano ang mga halimbawa ng pang-ukol?|Pang-ukol links a noun to other words: sa, ng, kay, ni, para sa, para kay, ayon sa, ayon kay, tungkol sa, laban sa. Use "kay" and "ni" before a person's name and "sa" and "ng" before other nouns.|Iniuugnay ng pang-ukol ang pangngalan sa ibang salita: sa, ng, kay, ni, para sa, para kay, ayon sa, ayon kay, tungkol sa, laban sa. "Kay" at "ni" sa pangalan ng tao; "sa" at "ng" sa iba.|pang-ukol; ayon sa; ayon kay; para sa; preposition
la2|gitling|when|When do you use a hyphen in Filipino? ; What are the rules for gitling?|Kailan ginagamit ang gitling? ; Ano ang mga tuntunin sa gitling?|Use a gitling for repeated words (araw-araw), between a consonant prefix and a vowel (mag-aral), before a proper name (taga-Cebu), with numbers (ika-10) and in many compounds (bahay-kubo). Not in "nakakain".|Gamitin ang gitling sa inuulit (araw-araw), panlaping nagtatapos sa katinig + patinig (mag-aral), bago ang pangngalang pantangi (taga-Cebu), sa bilang (ika-10) at sa maraming tambalan (bahay-kubo).|gitling; hyphen; mag-aral; ika-; tuntunin sa baybay
la2|subukin_subukan|compare|What is the difference between subukin and subukan? ; When do you use subukan?|Ano ang pagkakaiba ng subukin at subukan? ; Kailan ginagamit ang subukin?|In formal Filipino "subukin" means to try or test ("Subukin mo ang bagong gamot sa kalawang") and "subukan" means to spy on. In everyday talk "subukan" is used for "try".|Sa pormal na Filipino, "subukin" ang tikman o suriin kung mabisa, at "subukan" ang manmanan nang palihim. Sa karaniwang usapan, "subukan" na ang ginagamit sa "try".|subukin; subukan; wastong gamit ng salita
la2|pahirin_pahiran|compare|What is the difference between pahirin and pahiran? ; When do you use pahiran?|Ano ang pagkakaiba ng pahirin at pahiran? ; Kailan ginagamit ang pahirin?|"Pahirin" means to wipe off ("Pahirin mo ang luha"). "Pahiran" means to apply or put on ("Pahiran ng mantikilya ang tinapay"). The same pattern: walisin (the dirt), walisan (the place).|Ang "pahirin" ay alisin ("Pahirin mo ang luha"). Ang "pahiran" ay lagyan ("Pahiran ng mantikilya ang tinapay"). Ganito rin ang walisin (ang dumi) at walisan (ang lugar).|pahirin; pahiran; walisin; walisan; wastong gamit
la2|sundin_sundan|compare|What is the difference between sundin and sundan? ; When do you use sundan?|Ano ang pagkakaiba ng sundin at sundan? ; Kailan ginagamit ang sundin?|"Sundin" means to obey ("Sundin mo ang payo niya"). "Sundan" means to follow someone or something ("Sundan mo ang ate mo").|Ang "sundin" ay tumupad sa utos o payo ("Sundin mo ang payo niya"). Ang "sundan" ay sumunod sa pupuntahan o gayahin ("Sundan mo ang ate mo").|sundin; sundan; wastong gamit
la2|iwan_iwanan|compare|What is the difference between iwan and iwanan? ; When do you use iwanan?|Ano ang pagkakaiba ng iwan at iwanan? ; Kailan ginagamit ang iwanan?|"Iwan" means to leave something or someone behind ("Iwan mo ang bag dito"). "Iwanan" means to leave something for someone ("Iwanan mo ako ng pagkain").|Ang "iwan" ay huwag isama ("Iwan mo ang bag dito"). Ang "iwanan" ay bigyan ng maiiwan ("Iwanan mo ako ng pagkain").|iwan; iwanan; wastong gamit
la2|spelling_common|what|What are common Filipino spelling mistakes? ; Is it iba't iba or iba't-iba?|Ano ang mga karaniwang mali sa baybay ng Filipino? ; Iba't iba ba o iba't-iba?|Preferred spellings: kumusta (not kamusta), iba't iba and sari-sari, "siya" not "sya", "mayroon" not "meron" in formal writing, "pa rin" as two words, "nang" vs "ng", and "kaniya" (KWF) for "kanya".|Mas tama: kumusta (hindi kamusta), iba't iba, "siya" hindi "sya", "mayroon" sa pormal na sulatin, "pa rin" na dalawang salita, at "kaniya" ayon sa KWF.|baybay; kumusta; kamusta; spelling; ispeling; iba't iba
la2|tayutay|what|What are tayutay? ; What is pagtutulad?|Ano ang tayutay? ; Ano ang pagtutulad, pagwawangis at pagsasatao?|Tayutay are figures of speech. Pagtutulad: simile with "parang" or "tulad ng". Pagwawangis: metaphor. Pagsasatao: personification. Pagmamalabis: hyperbole. Pag-uyam: sarcasm.|Tayutay ang matalinghagang pahayag. Pagtutulad: may "parang" o "tulad ng". Pagwawangis: tuwirang paghahambing. Pagsasatao: ugaling tao sa bagay. Pagmamalabis: labis-labis. Pag-uyam: pangungutya.|tayutay; pagtutulad; pagwawangis; pagsasatao; pagmamalabis; pag-uyam
la2|ponema_morpema|define|What is a ponema and a morpema? ; What is ponolohiya?|Ano ang ponema at morpema? ; Ano ang ponolohiya at morpolohiya?|A ponema is the smallest sound that changes meaning (baka, paka). A morpema is the smallest unit with meaning (ma-, ganda). Ponolohiya studies sounds, morpolohiya word building and sintaks sentence structure.|Ponema: pinakamaliit na tunog na nagpapabago ng kahulugan. Morpema: pinakamaliit na yunit na may kahulugan (ma-, ganda). Ponolohiya: pag-aaral ng tunog; morpolohiya: ng salita; sintaks: ng pangungusap.|ponema; morpema; ponolohiya; morpolohiya; sintaks; palatunugan
la2|diptonggo_klaster|define|What is a diptonggo? ; What is a klaster in Filipino? ; What is pares minimal?|Ano ang diptonggo? ; Ano ang klaster o kambal-katinig?|A diptonggo is a vowel plus w or y in one syllable: araw, bahay, aliw. A klaster is two consonants together in one syllable: plato, trabaho. Pares minimal are word pairs that differ in one sound: pala, bala.|Diptonggo: patinig at w o y sa isang pantig, gaya ng araw, bahay, aliw. Klaster: dalawang katinig sa isang pantig, gaya ng plato, trabaho. Pares minimal: iisang tunog ang pagkakaiba, gaya ng pala at bala.|diptonggo; klaster; kambal-katinig; pares minimal; diphthong
la2|diin_tuldik|what|What are the stress marks in Filipino? ; What is malumay, malumi, mabilis and maragsa?|Ano ang mga diin sa Filipino? ; Ano ang malumay, malumi, mabilis at maragsa?|Malumay: stress on the second to the last syllable, no mark (buhay, "life"). Malumi: same with a glottal stop (batà). Mabilis: stress on the last (buháy, "alive"). Maragsa: last with a glottal stop (dukhâ).|Malumay: diin sa ikalawa sa huli, walang tuldik (buhay). Malumi: ganoon din pero may impit (batà). Mabilis: diin sa huli (buháy). Maragsa: huli at may impit (dukhâ).|diin; malumay; malumi; mabilis; maragsa; tuldik; pahilis; paiwa; pakupya
la2|numbers_tagalog|what|How do you count from 1 to 10 in Tagalog? ; What are the numbers in Tagalog? ; How do you say 100 in Tagalog?|Paano magbilang sa Tagalog? ; Ano ang isa hanggang sampu sa Tagalog?|Isa, dalawa, tatlo, apat, lima, anim, pito, walo, siyam, sampu. 11 labing-isa, 20 dalawampu, 21 dalawampu't isa, 100 isandaan, 1,000 isang libo. For time and prices many use Spanish forms: uno, dos, tres.|Isa, dalawa, tatlo, apat, lima, anim, pito, walo, siyam, sampu. 11 labing-isa, 20 dalawampu, 21 dalawampu't isa, 100 isandaan, 1,000 isang libo. Sa oras at presyo, madalas Espanyol: uno, dos, tres.|bilang; numero; numbers; labing-isa; dalawampu; isandaan; uno dos tres
la2|days_months_tagalog|what|What are the days of the week in Tagalog? ; What are the months in Tagalog?|Ano ang mga araw ng linggo sa Tagalog? ; Ano ang Enero hanggang Disyembre sa English?|Days: Lunes, Martes, Miyerkoles, Huwebes, Biyernes, Sabado, Linggo. Months: Enero, Pebrero, Marso, Abril, Mayo, Hunyo, Hulyo, Agosto, Setyembre, Oktubre, Nobyembre, Disyembre.|Araw: Lunes, Martes, Miyerkoles, Huwebes, Biyernes, Sabado, Linggo. Buwan: Enero, Pebrero, Marso, Abril, Mayo, Hunyo, Hulyo, Agosto, Setyembre, Oktubre, Nobyembre, Disyembre.|days of the week; months; Lunes; Miyerkoles; Enero; Disyembre
la2|colors_tagalog|what|What are the colors in Tagalog? ; What is blue in Tagalog? ; What is red in Tagalog?|Ano ang mga kulay sa Tagalog? ; Ano ang Tagalog ng blue?|Red pula, blue asul or bughaw, yellow dilaw, green berde or luntian, white puti, black itim, brown kayumanggi, orange kahel or dalandan, violet lila, gray abo, pink rosas.|Red pula, blue asul o bughaw, yellow dilaw, green berde o luntian, white puti, black itim, brown kayumanggi, orange kahel o dalandan, violet lila, gray abo, pink rosas.|kulay; colors; asul; bughaw; luntian; kayumanggi; lila
la2|family_tagalog|what|What are the family members in Tagalog? ; What do ate and kuya mean? ; What is cousin in Tagalog?|Ano ang tawag sa mga miyembro ng pamilya sa Tagalog? ; Ano ang ibig sabihin ng ate at kuya?|Ama/tatay (father), ina/nanay (mother), kuya (older brother), ate (older sister), bunso (youngest), panganay (eldest), lolo, lola, tito, tita, pinsan (cousin), pamangkin (niece or nephew), biyenan (parent-in-law).|Ama/tatay, ina/nanay, kuya (nakatatandang kapatid na lalaki), ate (nakatatandang babae), bunso (pinakabata), panganay (pinakamatanda), lolo, lola, tito, tita, pinsan, pamangkin, biyenan.|ate; kuya; bunso; panganay; pinsan; pamangkin; biyenan; hipag; bayaw
la3|greetings_tagalog|how|How do you greet someone in Tagalog? ; How do you say good morning in Tagalog? ; How do you say how are you in Tagalog?|Paano bumati sa Tagalog? ; Ano ang Tagalog ng good morning?|Magandang umaga (good morning), magandang tanghali (noon), magandang hapon (afternoon), magandang gabi (evening), kumusta ka? (how are you?), paalam (goodbye), ingat (take care). Add "po" to be polite.|Magandang umaga (good morning), magandang tanghali, magandang hapon, magandang gabi (good evening), kumusta ka? (how are you?), paalam (goodbye), ingat (take care). Dagdagan ng "po" para magalang.|magandang umaga; kumusta; greetings; bati; paalam; ingat
la3|travel_phrases|what|What are useful Tagalog phrases for travelers? ; How do you say how much is this in Tagalog? ; How do you say where is the restroom in Tagalog?|Ano ang mga kapaki-pakinabang na pariralang Tagalog? ; Ano ang Tagalog ng how much is this?|Magkano po ito? (How much is this?) · Nasaan po ang CR? (Where is the restroom?) · Bayad po (Here's my fare) · Para po (Please stop here) · Tulong! (Help!) · Hindi ko po naiintindihan (I don't understand).|Magkano po ito? (How much is this?) · Nasaan po ang CR? (Where is the restroom?) · Bayad po (Here's my fare) · Para po (Please stop here) · Tulong! (Help!) · Hindi ko po naiintindihan (I don't understand).|magkano; nasaan; bayad po; para po; travel phrases
la3|philippine_languages|what|How many languages are there in the Philippines? ; What are the major languages of the Philippines? ; What are Philippine dialects?|Ilan ang katutubong wika sa Pilipinas? ; Ano ang mga pangunahing wika sa Pilipinas?|KWF counts about 135 languages; other lists give 170 to 180 or more. The largest include Tagalog, Cebuano, Ilocano, Hiligaynon, Bikol, Waray, Kapampangan and Pangasinan. They are languages, not dialects of one another.|Mga 135 wika ang bilang ng KWF; 170 hanggang 180 o higit pa sa ibang listahan. Kabilang sa pinakamalaki ang Tagalog, Cebuano, Ilokano, Hiligaynon, Bikol, Waray, Kapampangan at Pangasinan. Wika ang mga ito, hindi diyalekto.|Cebuano; Ilokano; Hiligaynon; Waray; Bikol; Kapampangan; diyalekto; dialect
la3|taglish_what|what|What is Taglish? ; Why do Filipinos mix English and Tagalog? ; What is code-switching?|Ano ang Taglish? ; Bakit pinaghahalo ang Tagalog at English?|Taglish is mixing Tagalog and English in one talk or sentence: "Mag-meeting tayo bukas." It is a form of code-switching, common in cities, media and online. In formal writing it is better to use one language.|Ang Taglish ay paghahalo ng Tagalog at English sa isang usapan: "Mag-meeting tayo bukas." Isang uri ito ng code-switching na karaniwan sa lungsod, media at online. Sa pormal na sulatin, mas mabuting iisang wika.|Taglish; code-switching; Konyo; mix
la5|business_letter|how|How do you write an application letter? ; How do you write a cover letter? ; What should a cover letter include?|Paano gumawa ng application letter? ; Ano ang laman ng cover letter?|1) Name the job and where you saw it. 2) Give two or three skills or results that fit it. 3) Say why you like the company. 4) Ask for an interview and thank them. Keep it to one page and address a real person if you can.|1) Sabihin ang posisyon at saan mo nakita. 2) Magbigay ng dalawa o tatlong kakayahang tugma rito. 3) Sabihin kung bakit gusto mo ang kompanya. 4) Humiling ng interview at magpasalamat. Isang pahina lang.|application letter; cover letter; job application; aplikasyon; trabaho
la5|resignation_letter|how|How do you write a resignation letter? ; What should a resignation letter say?|Paano gumawa ng resignation letter? ; Ano ang ilalagay sa resignation letter?|State that you are resigning, your position and your last day, thank the company and offer to help turn over your work. Keep it short and polite. In the Philippines, the usual notice is 30 days.|Sabihing magbibitiw ka, ang posisyon at huling araw mo, magpasalamat at mag-alok ng maayos na turnover. Maikli at magalang. Sa Pilipinas, 30 araw ang karaniwang abiso.|resignation letter; resign; magbitiw; 30 days notice
la5|excuse_letter|how|How do you write an excuse letter? ; What is the format of an excuse letter for school?|Paano gumawa ng excuse letter? ; Ano ang format ng excuse letter sa school?|Write the date, the teacher's or boss's name, the days missed, the honest reason and how you will catch up. Attach a medical certificate if needed. For students, a parent signs it.|Isulat ang petsa, pangalan ng guro o boss, araw na lumiban, totoong dahilan at paano ka hahabol. Maglakip ng medical certificate kung kailangan. Sa estudyante, magulang ang pumipirma.|excuse letter; absent; liban; school; medical certificate
la5|complaint_letter|how|How do you write a complaint letter? ; How do you complain politely in writing?|Paano gumawa ng liham ng reklamo? ; Paano magreklamo nang magalang sa sulat?|State what you bought or what happened, with date and receipt number. Explain the problem in facts, not insults. Say what you want (repair, refund) and by when. Keep copies of everything.|Sabihin ang binili o nangyari, may petsa at numero ng resibo. Ilahad ang problema gamit ang totoo, hindi insulto. Sabihin ang gusto mo (ayos, refund) at hanggang kailan. Magtago ng kopya.|complaint letter; reklamo; refund; liham
la5|paragraph_writing|how|How do you write a good paragraph? ; What is a topic sentence? ; What are the parts of a paragraph?|Paano sumulat ng maayos na talata? ; Ano ang topic sentence o paksang pangungusap?|A paragraph has one main idea. Start with a topic sentence, add two to four sentences of facts or examples, and close by linking back to the idea. Start a new paragraph for a new idea.|Isang pangunahing ideya bawat talata. Magsimula sa paksang pangungusap, magdagdag ng dalawa hanggang apat na detalye o halimbawa, at isara nang may kaugnayan sa ideya. Bagong talata para sa bagong ideya.|paragraph; talata; topic sentence; paksang pangungusap
la5|transition_words|what|What are transition words? ; Examples of transition words for essays|Ano ang transition words? ; Ano ang mga halimbawa ng transition words?|They connect ideas. Adding: also, in addition. Contrast: however, on the other hand. Result: therefore, as a result. Order: first, next, finally. Example: for instance. Closing: in short.|Nag-uugnay ng ideya. Dagdag: also, in addition. Salungat: however, on the other hand. Bunga: therefore, as a result. Ayos: first, next, finally. Halimbawa: for instance. Wakas: in short.|transition words; however; therefore; connectors; pang-ugnay
la5|thesis_parts|what|What are the parts of a research paper? ; What are the chapters of a thesis? ; What goes in chapter 1 of a thesis?|Ano ang mga bahagi ng research paper? ; Ano ang mga kabanata ng thesis?|Usual Philippine format: 1) the problem and its background, 2) related literature and studies, 3) methodology, 4) results and discussion, 5) summary, conclusions and recommendations, then references. Follow your school's guide.|Karaniwang ayos: 1) suliranin at kaligiran, 2) kaugnay na literatura, 3) metodolohiya, 4) resulta at pagtalakay, 5) buod, konklusyon at rekomendasyon, saka sanggunian. Sundin ang gabay ng paaralan.|research paper; thesis; RRL; methodology; pananaliksik; kabanata
la5|citation_apa|how|How do you cite in APA format? ; What is the difference between APA and MLA? ; How do you cite a website?|Paano mag-cite sa APA? ; Ano ang pagkakaiba ng APA at MLA?|APA uses author and year: (Cruz, 2024). A website entry: Author. (Year, Month Day). Title. Site. URL. MLA uses author and page: (Cruz 15). APA is common in social sciences, MLA in literature.|Awtor at taon ang APA: (Cruz, 2024). Sa website: Author. (Year, Month Day). Title. Site. URL. Awtor at pahina ang MLA: (Cruz 15). Karaniwan ang APA sa social sciences at MLA sa panitikan.|APA; MLA; citation; references; sanggunian; bibliography
la5|abstract_writing|how|How do you write an abstract? ; What is an abstract in research?|Paano sumulat ng abstract? ; Ano ang abstract sa pananaliksik?|An abstract is a short summary, usually 150 to 250 words, of the purpose, method, main results and conclusion. Write it last. Leave out citations and new information.|Ang abstract ay maikling buod, karaniwang 150 hanggang 250 salita, ng layunin, paraan, pangunahing resulta at konklusyon. Isulat ito sa huli. Walang citation at bagong impormasyon.|abstract; research summary; buod ng pananaliksik; abstrak
la5|speech_writing|how|How do you write a speech? ; How do you start a speech? ; Tips for a short speech|Paano gumawa ng talumpati? ; Paano simulan ang isang talumpati?|Open with a question, short story or strong fact. Give one main message with two or three points. Use short sentences and speak to "you". End by repeating the message or calling for action. Practice aloud and time it.|Magsimula sa tanong, maikling kuwento o malakas na datos. Isang mensahe na may dalawa o tatlong punto. Maiikling pangungusap. Tapusin sa pag-uulit ng mensahe o panawagan. Magsanay nang malakas at orasan.|speech; talumpati; public speaking; oration
la5|minutes_meeting|how|How do you write minutes of a meeting? ; What should meeting minutes include?|Paano gumawa ng minutes of the meeting? ; Ano ang laman ng katitikan ng pulong?|Record the date, time, place, who came, the agenda, what was decided, and each task with its owner and deadline. Write decisions, not every word. Send it within a day so people can correct it.|Itala ang petsa, oras, lugar, dumalo, agenda, napagpasiyahan, at bawat gawain kung sino at hanggang kailan. Desisyon ang isulat, hindi bawat salita. Ipadala agad para maitama.|minutes of the meeting; katitikan ng pulong; agenda; meeting notes
la5|proofreading|how|How do you proofread your writing? ; How do I check my grammar? ; Tips for editing an essay|Paano i-proofread ang sinulat? ; Paano mag-edit ng sanaysay?|Rest first, then read aloud slowly. Check one thing at a time: ideas, then sentences, then spelling and punctuation. Read from the last line up to catch typos. Look twice at names, dates and numbers.|Magpahinga muna, saka basahin nang malakas at dahan-dahan. Isa-isang suriin: ideya, pangungusap, baybay at bantas. Basahin mula huli para makita ang typo. Doblehin ang tingin sa pangalan, petsa at numero.|proofread; editing; typo; grammar check; pagwawasto
la5|poem_tula|what|What are the elements of a poem? ; What is sukat at tugma? ; What is a stanza?|Ano ang mga elemento ng tula? ; Ano ang sukat at tugma? ; Ano ang saknong at taludtod?|Taludtod is a line and saknong a stanza. Sukat is the number of syllables per line, often 8, 12 or 16. Tugma is rhyme. Other elements are talinghaga (figurative meaning), larawang-diwa (imagery) and tono (tone).|Taludtod ang linya at saknong ang pangkat ng mga linya. Sukat ang bilang ng pantig bawat taludtod, madalas 8, 12 o 16. Tugma ang magkatunog na dulo. Kasama rin ang talinghaga, larawang-diwa at tono.|tula; saknong; taludtod; sukat; tugma; talinghaga; stanza
la5|short_story_elements|what|What are the elements of a short story? ; What are the parts of a plot? ; What is the climax of a story?|Ano ang mga elemento ng maikling kuwento? ; Ano ang banghay? ; Ano ang kasukdulan?|Characters, setting, plot, conflict, theme and point of view. The plot goes from the beginning, rising action and climax (the highest point) to falling action and ending.|Tauhan, tagpuan, banghay, tunggalian, tema at pananaw. Ang banghay ay mula simula, saglit na kasiglahan, kasukdulan (pinakamataas na tensiyon), kakalasan at wakas.|maikling kuwento; banghay; tauhan; tagpuan; kasukdulan; plot; climax
la5|panitikan_uri|what|What are the types of Philippine literature? ; What is the difference between alamat, pabula and parabula? ; What is a pabula?|Ano ang mga uri ng panitikan? ; Ano ang pagkakaiba ng alamat, pabula at parabula?|Two main forms: prose (tuluyan) and poetry (patula). Alamat explains where things came from, pabula has animal characters and a lesson, parabula is a lesson story like those in the Bible, and epiko tells of a hero.|Dalawang anyo: tuluyan at patula. Alamat: pinagmulan ng bagay. Pabula: hayop ang tauhan at may aral. Parabula: kuwentong may aral, gaya ng nasa Bibliya. Epiko: kabayanihan ng bayani.|panitikan; alamat; pabula; parabula; epiko; literature; mitolohiya
la5|text_types|what|What are the types of text in writing? ; What is the difference between narrative and expository writing? ; What is persuasive writing?|Ano ang mga uri ng teksto? ; Ano ang tekstong naratibo, deskriptibo at argumentatibo?|Narrative tells a story, descriptive paints a picture, expository or informative explains facts, persuasive wins the reader over, argumentative proves a claim with evidence, and procedural gives steps.|Naratibo: nagkukuwento. Deskriptibo: naglalarawan. Impormatibo: nagbibigay ng datos. Persuweysib: nanghihikayat. Argumentatibo: nangangatwiran na may ebidensiya. Prosidyural: nagtuturo ng hakbang.|narrative; expository; persuasive; argumentative; naratibo; impormatibo; persuweysib; prosidyural
"""
