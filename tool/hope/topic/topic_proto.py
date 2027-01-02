"""ZoeHope H2a + H4b — TopicDetector sa Python (keywords + FTS4, walang e5). 14 topics.

H4b: Wave 2 rules (STUDY / DISTRACT / EVENT / OTHERS / BEHIND / BOSS / BAD), ZERO
(topic → 0), TIES (magkalapit na topic), about_other → laging hindi sigurado.
Bench (H4b): dev 842/843 · hold1 141/142 · hold2 114/140 (Wave 2 86/91), 0 mali-sigurado.

Ito ang PINAGMULAN ng mga keyword: i-edit ang RULES dito, sukatin, saka
    python tool/hope/topic/gen_topic_dart.py   → lib/ai/hope/topic_rules.dart (rules) + bench data
Dapat pareho ang numero nito at ng `flutter test test/hope/topic_bench_test.dart`.

    python tool/hope/topic/topic_proto.py        → iskor ng dev / hold1 / hold2
    python tool/hope/topic/topic_proto.py -v     → pati mga mintis
"""
import re, sqlite3, sys, collections
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bench_sets import items, H, H2  # noqa: E402

ROOT = Path(__file__).resolve().parents[3]
DB = str(ROOT / "assets" / "zoe_hope.db")

def norm(t):
    t = t.lower().replace("’", "'")
    t = re.sub(r"(\w)\1{2,}", r"\1", t)
    t = re.sub(r"[^\w\s'\-]", " ", t)
    return re.sub(r"\s+", " ", t).strip()

TIRED = r"(pagod|napagod|pinapagod|nakakapagod|exhausted|exhausting|tired|drained?|draining|na-?drain|ubos|naubos|inubos|nakakaubos|wiped|worn out|fried|burn(?:ed|t)? ?out|burnout|lowbat|lupaypay|hapo|hapong-hapo|lantang gulay|dead|patay na ako|beat|spent|haggard|puyat)"
WORK = r"(work|trabaho|shift|office|opisina|duty|boss|amo|overtime|ot|nag-?ot|pinag-?ot|pinag-?overtime|meetings?|pulong|customers?|kostumer|job|calls|commute|biyahe|night shift|panggabing shift)"

# ── H4b: mga pinagsasaluhang bahagi ng Wave 2 ──
STUDY = r"(study|studying|studies|review|reviewing|reviewer|exam|finals|midterms?|quiz|test|lecture|class|klase|lesson|aralin|module|notes|textbook|libro|book|chapter|kabanata|readings?|binabasa|nagbabasa|thesis|thesis writing|homework|assignment|calculus|math|biology|bio|chemistry|board exam|long test|pag-?aaral|mag-?aral|nag-?aaral|nagre-?review|mag-?review|pagre-?review|pag-?review|mag-?study|nag-?study|study session|textbook)"
DISTRACT = r"(focus\w*|concentrat\w*|nabala|naabala|maituon|ituon|reread\w*|kung saan-?saan|napupunta ang isip|mind goes|gulo ng (isip|utak)|makapag-?focus|maka-?focus|makapag-?concentrate|maka-?concentrate|ma-?concentrate|makatutok|matutok|ma-?focus|distract\w*|nadi-?distract|nadidistract|ma-?distract|naaabala|zon(e|ing) out|zoned out|spac(e|ing) out|daydream\w*|drift\w*|wander\w*|lumilipad|lutang|nalulutang|sink(s|ing)? in|nagsi-?sink in|nothing sticks|absorb\w*|ma-?absorb|ma-?retain|walang pumapasok|pumapasok sa utak|maintindihan|naiintindihan|attention|natutunan|isip ko nasa)"
EVENT = r"(defend\w*|interview|exam|exams|finals|test|defen[cs]e|presentation|present|presenting|pitch|recital|audition|speech|talumpati|magtatalumpati|board exam|boards|licensure|competition|kompetisyon|contest|pageant|first day|unang araw|big meeting|malaking meeting|recitation|oral|practical|capstone|job fair|client call|meet the parents|parents|magulang|ojt|new job|bagong trabaho|long test|magre-?report|magpe-?present|mag-?present|magpi-?pitch|magsa-?speech|driving test|start my new job)"
OTHERS = r"(kanila|sila|scroll\w*|nag-?i-?scroll|instagram|ig|social media|posts|everyone|everybody|everyone's|other people|others|people my age|people younger|my friends|friends ko|friends|kaibigan|my classmates|classmates|kaklase|batch|batchmates|ka-?batch|kasing-?edad|ka-?age|peers|cousins?|pinsan|kasabayan|kasabay|ate ko|kuya ko|my sister|sister|younger brother|bunso|sa iba|ng iba|iba|lahat sila|lahat|barkada|high school|officemates|ex ko|my ex|mga kasama ko|mga bago)"
BEHIND = r"(barely|pasang-?awa|high grades|layo ko|behind|ahead|left behind|naiiwan|naiwan|napag-?iiwanan|nauuna|layo|malayo|further along|far ahead|except me|maliban sa akin|ako wala pa|ako hindi pa|ako hindi|ako nandito pa rin|ako dito pa rin|i'?m (still|nowhere|stuck|not|single)|i have nothing|ako (single|nag-?aaral|stuck|pasang-?awa|parang wala)|stuck (here|dito)|successful|matagumpay|narating|umasenso|have it together|figured out|ayos na|may direksyon|direction|winning|panalo|milestones|achievements|more than me|kaysa sa akin|kesa sa akin|than me|doing (so )?well|doing better|getting (promoted|married)|promoted|na-?promote|married|engaged|kasal|may asawa|own houses|sariling bahay|kotse|cars|earn more|sahod|graduated|graduate|nakapagtapos|traveling|nagbibiyahe|nagta-?travel|managers|good jobs|may trabaho na|everything)"
BOSS = r"(boss|amo|manager|supervisor|team lead|tl|katrabaho|katrabahong|ka-?work|ka-?team|officemate|coworker|co-worker|colleague|kasamahan|workmate|kasama (ko )?sa (trabaho|opisina)|director)"
BAD = r"(scold\w*|yell\w*|shout\w*|humiliat\w*|embarrass\w*|micromanag\w*|criticiz\w*|criticism|talked down|talks? (down|over)|interrupt\w*|rude|unfair|blam\w*|credit|rumou?rs?|gossip\w*|undermin\w*|nitpick\w*|singled me out|picking on|ignored|angry|galit|mad at|argument|fight|snide|rejected|bad (review|eval)|made fun|dumped|annoying|can'?t stand|pinagalitan|napagalitan|pinagsabihan|sinigawan|sinisigawan|pinahiya|napahiya|minaliit|minamaliit|pinakikialaman|binatikos|inaangkin|inangkin|inagawan|kinukuha .{0,10}credit|sinisisi|sinisi|pinag-?initan|pinag-?iinitan|tsismis|chismis|chinichismis|nagkakalat|bastos|hindi patas|di patas|nagtalo|nag-?away|nagagalit|inis|naiinis|nakakainis|nakakabwisit|bwisit|toxic|pinagtawanan|sinisingitan|ipinasa sa akin|pinasa sa akin|pinapasa sa akin|(hindi|di) (ako )?pinansin|hindi .{0,12}pinapahalagahan|never .{0,5}appreciat\w*|sakit sa ulo|target)"

RULES = {
 "overwhelmed": [
  (r"\b(so much|too much|so many|too many|lots of|a lot of|tons of)( \w+){0,2} (homework|work|things|tasks|exams|papers|assignments|schoolwork|bills|chores|projects|stuff)\b", 3),
  (r"\b(ang|sobrang|grabe ang|napaka)? ?(andaming|ang daming|dami ng|daming)( \w+){0,2} (kailangan|pinapagawa|gawain|gagawin|trabaho|assignment|exam|schoolwork|tapusin|aasikasuhin|work|tasks?)", 3),
  (r"\b(not enough (hours|time)|kulang (ang |'yung )?oras|pagkakasyahin|no time for everything)", 3),
  (r"\b(calendar|schedule|sched|iskedyul)( is| ko)? (completely |super |sobrang )?(full|packed|puno|siksik|punong-puno)", 3),
  (r"\b(behind on|behind in|naiiwan na ako sa|napag-?iiwanan sa) (everything|lahat|work|school)", 2),
  (r"\boverwhelm\w*", 3),
  (r"\b(ang|sobrang|napaka|grabe ang|ang\s+)?dami(ng)? (kong|ko|ng|nang)? ?(kailangang |need |pang )?(gagawin|gawin|gawain|tasks?|deadlines?|to-?dos?|requirements?|assignments?|backlog|pending|reports?|errands|aasikasuhin|inaasikaso|hawak|trabaho|ipasa|i-?submit|utang na gawain|projects?|takdang-aralin|iniisip at gagawin)\b", 3),
  (r"\bnapakaraming (deadline|gawain|trabaho)", 3),
  (r"\b(tambak|patong-?patong|nagpapatong|nagkakapatong|nagpapatong-?patong|pile[ds]? up|piling up|stacked)\b", 3),
  (r"\bsabay-?sabay\b", 2),
  (r"\b(too|so|way too) (much|many) (to do|on my plate|going on|things|deadlines|tasks|work)", 3),
  (r"\b(so much|so many|tons of|a mountain of|a hundred things|a million things|loads of) .{0,20}(to do|to finish|work|tasks|deadlines|emails|requirements|errands|things)", 3),
  (r"\bmy plate is\b|\bplate ko\b|on my plate", 3),
  (r"\b(swamped|drowning|buried|overloaded|stretched (too )?thin|juggling|nalulunod|lunod|nakakataranta)\b", 3),
  (r"\b(where (do i|to) (even )?(start|begin)|what to do first|alin (ang )?uunahin|uunahin ko|saan (ba )?(ako )?(magsisimula|mag-?start))", 3),
  (r"\b(can'?t|cannot) (keep up|keep track|handle (this many|all))", 3),
  (r"\b(di|hindi) (ko )?na (ma-?track|masundan|mabilang|mahabol|kayang hawakan|kaya i-?handle)", 3),
  (r"\b(to-?do list|workload|listahan ko)\b", 2),
  (r"\b(walang katapusan|endless|never ends)\b", 1),
  (r"\beverything (is )?(due|happening at once)|lahat (ng .{0,15})?(due|kailangan ngayon)|projects? (are )?due|\d+ projects", 3),
  (r"\bdeadlines?\b", 1),
  (r"\bpuno(ng-puno)? (na )?(ang |'yung )?(gawain|iskedyul|schedule|plate|listahan)", 3),
  (r"\b(a )?hundred things|out of control|on my mind and my list", 3),
  (r"\b(\d+|lima|limang|tatlong|dalawang|three|five|two|four) (\w+ )?(projects?|proyekto|deadlines?|exams?)\b", 3),
 ],
 "procrastination": [
  (r"\b(supposed to|should be) (be )?(study|studying|work|working|start|doing)", 3),
  (r"\bdapat (nag-?aaral|nagtatrabaho|gumagawa|nagre-?review|nag-?\w+) (ako )?(pero|kaso)", 3),
  (r"\b(but|pero|kaso) .{0,25}(played|playing|naglalaro|naglaro|nanood|nanonood|watched|scrolled|scrolling|natulog|slept)", 2),
  (r"\b(never do|lazy to (start|do)|too lazy to|tamad (ako )?(gawin|gumawa|mag-?\w+))", 3),
  (r"\b(tagal|ilang (araw|linggo|days|weeks)).{0,25}(di|hindi) (ko )?(pa )?(ginagawa|nagagawa|ginagalaw)", 3),
  (r"\bwala (pa )?(ako )?sa mood", 2),
  (r"\bprocrastinat\w*|nag-?procrastinate", 4),
  (r"\b(putting|put|keep putting) (it |this |that )?off\b|\bputting off\b", 3),
  (r"\bkeep (delaying|postponing|pushing|snoozing|rescheduling|avoiding|watching|scrolling|telling myself|doing everything|saying later)", 3),
  (r"\b(delaying|postponing|stalling|avoiding)\b", 3),
  (r"\bwala pa (akong|ako) (nagagawa|nasisimulan|ginagawa)|haven'?t done anything yet", 3),
  (r"\b(can'?t|cannot|couldn'?t) (make myself|get myself to|bring myself to|get started|seem to start|start|begin)", 3),
  (r"\b(haven'?t|have not) (even )?(started|touched)", 3),
  (r"\b(di|hindi) (ko |pa |rin |ako )*(ma-?start|masimulan|masimulang|nasisimulan|ma-?simulan|na-?start|nagagalaw|ginagalaw|ginagawa|nauumpisahan|mapilit)", 3),
  (r"\b(di|hindi) (ako |pa )*(maka-?start|makapagsimula|makapag-?umpisa|nag-?start|nagsisimula)", 3),
  (r"\b(pinapaliban|ipinagpapaliban|nagpaliban|pinagpapaliban|ipagpaliban|inuurong|iniiwasan|ni-?reschedule|na-?delay)\b", 3),
  (r"\b(mamaya (ko )?na( lang)?|bukas (ko )?na lang|later na|i'?ll do it (tomorrow|later)|five more minutes|limang minuto pa|five minutes pa|one more video|isang video pa|last minute|huling minuto)", 3),
  (r"\binstead (of )?(studying|working|mag-?\w+)|imbes na (mag-?\w+|gumawa|magtrabaho)", 3),
  (r"\b(tinatamad|tamad)\b.{0,25}\b(mag-?\w+|simulan|i-?start|gumawa)", 3),
  (r"\b(zero|no) (drive|motivation)|walang (drive|gana(ng)? (mag|gumawa))|wala akong (drive|motivation|ganang)", 3),
  (r"\bscroll(ing)? lang|puro (phone|cellphone|scroll|tulog)|nood lang|nanonood lang|on my phone instead|done nothing|not doing my task|except (my|'yung) (homework|assignment)|maliban sa", 3),
 ],
 "work_tired": [
  (r"\b(so tired|exhausted|drained|pagod|wiped|beat|haggard|bugbog|my body hurts|sakit ng katawan)\b.{0,45}\b(hospital|store|warehouse|teaching|pagtuturo|site|clinic|resto|restaurant|factory|pabrika|call center|internship|ojt|part[- ]time|clients?|deliver(y|ies)|construction|tindahan|ospital)\b", 4),
  (r"\b(hospital|store|warehouse|teaching|pagtuturo|site|clinic|resto|restaurant|factory|pabrika|call center|internship|ojt|part[- ]time|clients?|deliver(y|ies)|construction|tindahan|ospital)\b.{0,45}\b(so tired|tired|exhausted|drained|pagod|wiped|beat|haggard|bugbog|my body hurts|ubos)\b", 4),
  (r"\b\d+ ?(hrs|hours|oras)\b.{0,30}\b(tired|pagod|drained|exhausted)", 2),
  (rf"\b{TIRED}\b.{{0,40}}\b{WORK}\b", 4),
  (rf"\b{WORK}\b.{{0,40}}\b{TIRED}\b", 4),
  (r"\b(double shift|dalawang shift|night shift|panggabing shift|long day (at|sa) (work|the office)|galing (sa )?(trabaho|opisina|office)|from work|after (work|shift)|off work|pag-?uwi galing trabaho)\b", 2),
  (r"\b(pinag-?(ot|overtime)|nag-?(ot|overtime)|worked overtime|do overtime|kept me late)\b", 2),
  (r"\b(work|trabaho|job|shift)\b", 1),
 ],
 "self_doubt": [
  (r"\b(bobo|tanga|dumb|stupid|ang hina ko|hina ko|mahina ako|slow learner)\b", 3),
  (r"\b(cut out for|measure up|as good as (them|everyone|others)|better than me|doing better than me|mas magaling (sila|silang|kaysa))", 3),
  (r"\b(takot|natatakot|scared|afraid|baka|worried|kinakabahan)\b.{0,30}\b(bumagsak|babagsak|fail|mapahiya|embarrass\w*|mablangko|freeze|disappoint\w*|mabigo|rejected|ma-?reject)", 3),
  (r"\b(magaling|capable|enough|sapat|matalino) (ba|nga ba) (talaga )?(ako)?", 3),
  (r"\b(not|hindi|di|don'?t feel) (\w+ ){0,2}(?!enough (hours|time))(good|smart|talented|qualified|capable|magaling|sapat|enough|karapat-?dapat|bagay|belong)\b", 3),
  (r"\b(not enough|kulang ako|di ako enough|hindi ako sapat)\b", 3),
  (r"\b(fraud|impostor|imposter|failure|talunan|incompetent|wala akong kwenta|useless|walang silbi)\b", 3),
  (r"\b(what if|paano kung) .{0,20}(fail|not good|not enough|hindi (ako )?sapat|di (ako )?enough|di ko kaya|hindi ko kaya|incompetent)", 3),
  (r"\b(scared|afraid|takot)\b.{0,25}\b(fail|bumagsak|mag-?fail|not enough|hindi ako sapat|di ako smart|not smart|ma-?let down|mabigo)", 3),
  (r"\b(doubt|doubting|nagdududa|duda)\b", 3),
  (r"\b(deserve|karapat-?dapat)\b", 3),
  (r"\b(mess (it |this |that |things )?up|ma-?mess up|magkamali)\b", 2),
  (r"\b(smarter|mas matalino|mas smart|mas magaling)\b.{0,15}\b(than me|lahat|silang)|everyone is smarter", 3),
  (r"\b(i can'?t|i cannot) (do this|pull this off)|pull (this )?off|(di|hindi) ko (yata |talaga )?(kaya|kakayanin)\b(?! (ang|lahat|i-?handle))", 3),
  (r"\bbaka (ma-?mess up|magkamali|mapahiya|bumagsak|mag-?fail|di ako|hindi ako|ako ang pinakamahina|ako 'yung pinakamahina|isipin nila)", 3),
  (r"\b(worst in my class|pinakamahina|don'?t trust myself|trust sarili|nagtitiwala sa sarili|believe in myself|no idea what i'?m doing|wala akong (alam|idea)|second guessing|faking it|don'?t belong|feel like a failure|going to fail|babagsak ako|mag-?fail ako|i'?ll fail)", 3),
  (r"\b(not sure|di ako sure|hindi ko alam) (if |kung )?(i'?m |ako )?(capable|kaya ko)", 3),
  (r"\b(get accepted|ma-?accept|tanggapin|ma-?hire|matanggap)\b", 2),
  (r"\b(don'?t think i'?ll|baka (di|hindi) ako)\b", 1),
 ],
 "comeback": [
  (r"\b(ulit|again)\b.{0,15}\b(bukas|tomorrow|next week|sa lunes|on monday)\b", "fp2"),
  (r"\b(\w+ing|mag-?\w+|mag\w+|magja-?\w+|\w+-?\w+) (\w+ ){0,3}(again|ulit)\b", "fp2"),
  (r"\b(first (day|time|week) back|back at the (gym|office|desk)|first time ko ulit|picking (it|them) up again|getting back into)\b", 3),
  (r"\bcomeback\b", 3),
  (r"\b(i'?m|i am) back\b|\bback (na|at it|on track|to (my|the|reading|journaling|zero|work after|school))\b|\bback sa\b|\bbalik sa\b|\bback to\b", 3),
  (r"\b(get|getting|go|going|went) back (on track|into|to (the|my) (gym|routine|studies|schedule))", 3),
  (r"\b(start(ing)?|try(ing)?|restart(ing)?|magsimula|magsisimula)( \S+){0,3} (again|over|ulit)\b|\bstart over\b|\bmag-?start over\b", "fp3"),
  (r"\b(restart\w*|ire-?start|mag-?re-?start|re-?build|rebuild\w*|ire-?rebuild|resum\w+|returning to)\b", 3),
  (r"\b(fresh start|bagong simula|panibagong simula|day one (again|ulit))\b", 3),
  (r"\b(babalik (na )?ako|bumalik na ako|babalikan ko|bumalik sa)\b(?! (mamaya|later|in))", 3),
  (r"\b(sisimulan|uulitin|susubukan|bubuuin|uumpisahan|itutuloy) (ko )?(ulit|ang)", 3),
  (r"\b(simula|start|try) ulit|ulit (ang|'yung|ko)\b|\btry ko ulit\b", 3),
  (r"\b(another (try|shot)|one more try|isa pang subok|giving .{0,15} another)\b", 3),
  (r"\b(picking .{0,20} back up|pick up ko ulit|back at it)\b", 3),
  (r"\b(after|pagkatapos ng) .{0,15}(off|break|pahinga|one year|isang taon)\b", 1),
 ],

 # ── H4b: Wave 2 ──
 "focus_study": [
  (r"\b(my focus|focus ko|focus is gone|lose focus|losing focus|lost focus|nawawala (ako )?sa focus|wala (na )?(ako )?sa focus|wala na (ang )?focus)\b", 3),
  (r"\b(this page|same page|same paragraph|the same (page|paragraph|line)|reread\w*|paulit-?ulit (ko )?(lang )?(binabasa|binasa))\b", 2),
  (r"\bwala (akong |pa akong )?natutunan\b", 3),
  (r"\b(focus\w*|concentrat\w*|maka-?focus|makapag-?focus|maka-?concentrate|makapag-?concentrate|makatutok)\b.{0,30}\b(ingay|maingay|noise|noisy)\b", 2),
  (r"\b" + DISTRACT + r"\b.{0,40}\b" + STUDY + r"\b", 4),
  (r"\b" + STUDY + r"\b.{0,40}\b" + DISTRACT + r"\b", 4),
  (r"\b(can'?t|cannot|couldn'?t|hard to|di|hindi|ang hirap) (\w+ ){0,2}(focus|concentrate|makapag-?focus|maka-?focus|makapag-?concentrate|maka-?concentrate|mag-?focus|mag-?concentrate|makatutok|ma-?focus|ma-?concentrate)\b", 2),
  (r"\b(lutang|nalulutang|lumilipad (ang )?(isip|utak)|zon(e|ing) out|zoned out|spac(e|ing) out|daydream\w*)\b", 2),
 ],
 "sleep_habits": [
  (r"\b(sleeping past|sleep past|up past|past midnight|until midnight|until \d ?am|hanggang (madaling[- ]?araw|alas-?\w+|hatinggabi|\d ?am))\b", 3),
  (r"\bmy sleep is (all over|a mess|terrible|ruined|so bad)|\bmy sleep has been\b", 3),
  (r"\b(matulog|matutulog|makatulog|natutulog)\b (ako )?(nang |ng )?(maaga|early)\b", 3),
  (r"\b(madaling[- ]araw)\b.{0,15}\b(natutulog|nakakatulog|natulog|matulog)\b", 3),
  (r"\b(sleep(ing)? (schedule|sched|cycle|habits?)|body clock|oras ng (tulog|pagtulog)|ugali ko sa pagtulog|bedtime keeps)\b", 4),
  (r"\b(puyat|napupuyat|nagpupuyat|napuyat|kakapuyat|night owl|sleep deprived|kulang (na kulang )?(sa )?tulog|kulang tulog|late nights?)\b", 3),
  (r"\b(stay(ing|ed)? up|sleep(ing)? (so |too |way |really )?late|sleep at (sunrise|\d)|going to bed at|go to bed at|slept before \d|sleep early|sleep earlier|matulog (nang|ng) maaga|makatulog (nang|ng) maaga|late (na )?(ako )?(matulog|natutulog)|late (na late )?na ako natutulog)\b", 3),
  (r"\b(alas-?\w+|\d ?am|madaling-?araw|lampas hatinggabi|hanggang alas-?\w+)\b.{0,20}\b(natutulog|nakakatulog|natulog|matulog|tulog)\b", 3),
  (r"\b(natutulog|nakakatulog|natulog|matulog|tulog)\b.{0,20}\b(alas-?\w+|\d ?am|madaling-?araw)\b", 3),
  (r"\b(\d+|four|five|apat|limang?) (hours?|oras) (of sleep|lang( ang)? tulog|lang lagi ang tulog)|(hours?|oras) of sleep|full night of sleep|tulog ko\b", "fp2"),
  (r"\b(baligtad|baliktad) na (ang )?tulog\b", 4),
  (r"\bfix my (bedtime|sleep\w*)\b|\bayusin (ang |yung )?(tulog|sleep)\b", 3),
  # chat-1: "i can't sleep", "hindi ako makatulog"
  (r"\b(can'?t|cannot|couldn'?t|can never|trouble|hard to|hard time|struggl\w*) (get to |fall(ing)? (back )?(a)?|go to )?sleep(ing)?\b(?! (well )?(with|without|in) (the light|you|him|her))", 3),
  (r"\b(hindi|di|diko|hirap)( na| pa| rin| talaga)*( ako| akong| ko)?( na| pa| rin| talaga)* (makatulog|makakatulog|makatulug|matulog|nakakatulog|nakatulog)\b|\b(insomnia|gising pa rin ako)\b", 3),
 ],
 "decision": [
  (r"\bwhich (course|school|one|job|path|option|offer|university)\b|\b(di|hindi) ko alam (kung )?(alin|which)\b", 3),
  (r"\b(i should|if i should)\b.{1,30}\bor\b", 3),
  (r"\b(make|making) a (choice|decision)\b|\bboth options\b|\bparehong (okay|maganda)\b|\bpareho silang\b", 3),
  (r"\b(stay|leave|go home|umuwi|uuwi)\b.{0,35}\bor\b", 3),
  (r"\b(dalawang|two) (job )?(offers?|alok|options?|choices?|pagpipilian)\b", 3),
  (r"\bmali (lahat ng )?(choices|pagpipilian|desisyon)|\bwrong (choice|decision)\b", 3),
  (r"\b(decide|deciding|decision|desisyon|magdesisyon|makapagdesisyon|maka-?decide|makapag-?decide|mag-?decide|magpasya|makapagpasya|make up my mind|changing my mind|which path)\b", 3),
  (r"\b(choose|choosing|pick between|pumili|makapili|pipiliin|piliin|pagpili|pagpipilian|torn|back and forth|pabalik-?balik|paiba-?iba ang isip|pabago-?bago (ang )?isip|nag-?aalangan|naguguluhan kung|nalilito kung)\b", 3),
  (r"\b(choices?|options?|offers?|alok)\b", 1),
  (r"\b(should|do) i\b.{1,40}\bor\b", 3),
  (r"\b\w+ ba (ako|ko)\b.{1,45}\b(o|or)\b", 3),
  (r"\b(kung|if) (tatanggapin|lilipat|aalis|babalik|itutuloy|uuwi|kukunin|mag-?resign|magpapatuloy|mananatili)\b", 3),
  (r"\bstuck (between|deciding|choosing|sa pagpili)\b", 3),
  (r"\b(alin|which) (ang |one |should )?(pipiliin|kukunin|pick|choose|i pick)\b|\bkung alin\b", 3),
 ],
 "motivation_low": [
  (r"\b(can'?t find|no|zero|lost|lack of|walang|wala akong|wala na akong|(don'?t|do not) have) (any |the |my )?(motivation|drive|energy)\b", 3),
  (r"\b(wala (talaga |na )?(akong )?ganang|wala(ng| nang) saysay)\b", 3),
  (r"\b(unmotivated|no motivation|zero motivation|lost (my |all )?motivation|motivation (is )?gone|walang motivation|wala (talaga |na )?(akong |na akong )?(motivation|motibasyon)|nawalan (ako )?ng motivation|motibasyon|drained of all motivation)\b", 3),
  (r"\b(walang drive|lost my drive|(my )?drive is (completely )?gone|nawala (na )?(ang |yung )?drive|wala (talaga |na )?(akong )?drive)\b", 3),
  (r"\b(walang gana|wala (talaga |na )?(akong )?gana|nawalan (na )?(ako )?ng gana|nawala (na )?(ang |yung )?gana|gana ko)\b", 3),
  (r"\b(matamlay|tamlay|walang sigla|sigla|lugmok|slump|in a rut|nasa rut|blah|so flat|feel flat|walang lakas|wala akong lakas|no energy|zero energy|low energy|energy is (so |really )?low|walang energy|naubusan .{0,10}sigla)\b", 3),
  (r"\b(don'?t feel like doing anything|feel like doing nothing|ayoko(ng)? (gumawa|kumilos|gumalaw)|ayoko nang bumangon|nothing (feels|excites|gets me)|walang nag-?e-?excite|walang nagpapasaya|pointless|walang saysay|walang worth|worth doing|stay in bed|lie in bed|humiga (buong araw|maghapon)|mag-?higa buong araw)\b", 3),
  (r"\b(lost interest|nawalan .{0,10}interest|don'?t care about (my hobbies|anything)|hobbies|hilig ko dati|gusto ko dati|used to (love|enjoy|have))\b", 2),
  (r"\b(excited|excitement)\b.{0,25}\b(anything|kahit ano|anymore)\b", 3),
 ],
 "big_day_tomorrow": [
  (r"\b" + EVENT + r"\b.{0,45}\b(tomorrow|bukas)\b", 4),
  (r"\b(tomorrow|bukas)\b.{0,45}\b" + EVENT + r"\b", 4),
  (r"\b(big day|malaking araw|nervous about tomorrow|kinakabahan (ako )?sa bukas|first thing (in the morning|tomorrow))\b", 3),
  (r"\b(interview|exam|presentation|defense)\b.{0,30}\b(in the morning|bukas ng umaga|sa umaga)\b", 3),
 ],
 "comparison": [
  # chat-1: "ang galing nila, ako wala pa"
  (r"\b(galing|successful|yaman|ganda ng buhay|asenso|swerte|narating)\b.{0,12}\b(nila|niya|ng iba|nilang lahat|ng mga \w+)\b.{0,30}\bako\b.{0,12}\b(wala|hindi|di|heto|eto|nandito|ganito|pa rin)\b|\b(they|they'?re|everyone'?s?|everybody'?s?)\b.{0,30}\b(successful|rich|ahead|married|winning|doing great)\b.{0,20}\b(i'?m|im|me|i am)\b.{0,12}\b(still|not|stuck|here|nothing|nowhere)\b", 3),

  (r"\b(compar\w*|kumpara|ikumpara|i-?compare|ikinukumpara|kinukumpara)\b.{0,30}\b(myself|my life|sarili|buhay ko|life ko)\b|\b(myself|my life|sarili ko|buhay ko|life ko)\b.{0,30}\b(compar\w*|kumpara|ikumpara|i-?compare)\b", 4),
  (r"\b" + OTHERS + r"\b.{0,55}\b" + BEHIND + r"\b", 3),
  (r"\b" + BEHIND + r"\b.{0,55}\b" + OTHERS + r"\b", 3),
  (r"\b(inggit|naiinggit|nainggit|jealous|envious)\b", 3),
  (r"\b(feel|feeling|pakiramdam ko|feeling ko) (\w+ ){0,2}(left behind|behind|naiiwan|napag-?iiwanan|naiwan)\b", 3),
  (r"\b(except me|maliban sa akin|ako lang ang walang)\b", 2),
 ],
 "lonely": [
  (r"\b((don'?t|do not) know (anyone|anybody)|know nobody|wala akong (kilala|kakilala))\b", 3),
  (r"\b(kahit may kasama|even when i'?m with (people|others|friends))\b", 3),
  (r"\b(sana|i wish i had) (may )?(kasama|someone|kausap|kaibigan)\b", 3),
  (r"\bnaiiwan (ako )?sa (barkada|group|tropa)\b", 3),
  (r"\b(umalis (na )?(ang|yung) (kasama|roommate)|roommate moved out|kahit sino(ng)?)\b", 3),
  (r"\b(lonely|loneliest|loneliness|isolated|nag-?iisa|nalulungkot mag-?isa)\b", 3),
  (r"\b(alone|mag-?isa|by myself)\b", 2),
  (r"\b(alone|mag-?isa|by myself|living alone)\b.{0,45}\b(lungkot|malungkot|sad|lagi|palagi|every|tuwing|always|buong araw|holidays|pasko|weekend|lately|these days|city|getting to me)\b", 2),
  (r"\b(lungkot|malungkot|sad|lagi|palagi|every|tuwing|always|so|feel|feeling|pakiramdam ko|feeling ko|sobrang)\b.{0,25}\b(alone|mag-?isa|by myself)\b", 2),
  (r"\b(no one|nobody|anyone|someone|walang|wala (talaga |man lang )?(akong)?)\b.{0,12}\b(to talk to|to call|to share|to hang out|to eat|makausap|mapagsabihan|mapagkuwentuhan|ma-?kwentuhan|kausap|mashare-?an|kasabay|kasama|kakilala|kaibigan|friends|kahit sino|know anyone|know nobody)\b", 3),
  (r"\b(nobody|no one|walang)\b.{0,6}\b(ever )?(asks|checks|texts|messaged|remembers|invites|reaches|nagtatanong|kumukumusta|nangungumusta|nagme-?message|nagpaparamdam|nagre-?reach out|nakakaalala|nagche-?check|nauunang)\b", 3),
  (r"\b(anyone messaged me|left out|forgotten|nakalimutan (na )?(nila )?ako|disconnected|cut off|stopped inviting|no one reaches back|reaching out|i have no one|have no one|wala akong kahit sino|no friends|walang kaibigan|wala (na )?akong (mga )?kaibigan|totoong kaibigan|malapit na kaibigan)\b", 3),
 ],
 "boss_coworker": [
  (r"\b" + BOSS + r"\b.{0,60}\b" + BAD + r"\b", 4),
  (r"\b" + BAD + r"\b.{0,60}\b" + BOSS + r"\b", 4),
 ],
 "small_win": [
  (r"\b(finished the whole|whole project|(ahead of|before) the deadline|bago ang deadline|before the deadline)\b", 2),
  (r"\b(said|sabi ng \w+ ko|sabi ng)\b.{0,30}\b(excellent|great job|napakahusay|ang galing|well done)\b|\b(praised|pinuri|na-?praise)\b", "fp3"),
  (r"\bnakuha ko (ang |yung )?(una|first|highest|scholarship|trabaho|job|kliyente|client)", 3),
  (r"\bang ganda ng (presentation|performance|grade|score|resulta) ko\b", 2),
  (r"\b(passed(?! by| away| on| out| last \w+)|pumasa|nakapasa|pasado|board passer|aced|na-?ace|na-?hire|hired|promoted|na-?promote|scholarship|dean'?s list(er)?|approved|naaprubahan|published|naipasa ko|nakapasok|pasok ako|accepted|tinanggap|natanggap (ako|ang application)|offered me|na-?offer-?an|inalok (nila )?ako)\b", "fp3"),
  (r"\b(got (the job|a (new |better )?job|my (first )?(license|paycheck|job)|full marks|the highest|my driver'?s license)|license na|lisensya|lisensyado|perfect (score|ako)|full marks|highest grade|first paycheck|unang sweldo|first salary|unang sahod|dream (school|univ\w*)|pangarap kong (paaralan|unibersidad)|paid off|bayad na|nakaipon|naka-?ipon|saved enough|closed my first|na-?close ko)\b", "fp3"),
  (r"\b(i won|we won|won the|nanalo (ako|kami)|ako ang nanalo)\b", 3),
  (r"\b(finally|sa wakas)\b.{0,30}\b(finished|got|paid|submitted|cleaned|natapos|nalinis|may|bayad|na-?submit)\b", 3),
  (r"\b(finished|natapos|nalinis|na-?submit|naipasa)\b.{0,25}\b(finally|sa wakas)\b", "fp3"),
  (r"\b(finished my first|natapos ko (na |rin )?(ang |yung )?(una|first|buong|thesis|course|kurso))", 3),
  (r"\b(i did it|nagawa ko|kinaya ko|so proud|proud ako)\b", 2),
 ],
}
NEG = re.compile(r"(^|\s)(hindi naman|di naman|not really|i'?m not|hindi ako|di ako)\s*$")

# H4b: "kapatid ko" / "boss ko" ay kasama na sa OTHER (ang "ko" ay sa kapatid);
# FIRST ay may "me / akin / sakin / myself" ("my boss yelled at me" = tungkol sa user).
OTHER = re.compile(r"\b(my|ang|si|yung|'yung) (sister|brother|kapatid|ate|kuya|friend|kaibigan|anak|mom|dad|nanay|tatay|mama|papa|classmate|cousin|pinsan|uncle|aunt|tito|tita|lola|lolo|grandma|grandpa|officemate|roommate|neighbor|kapitbahay)( ko| mo)?\b")
FIRST = re.compile(r"\b(i|i'?m|i'll|my|me|myself|ako|ko|akong|kong|akin|sakin)\b")

# H4b — tie-break ng magkalapit na topic (Wave 2). Bawat isa: (panalo, talo, kailangan, bawal).
# Kapag parehong may iskor ang dalawa, tumama ang "kailangan" at hindi ang "bawal" →
# ang talo ay ginagawang 1 (pahiwatig na lang). Isa-isa, ayon sa pagkakasunod.
SELF_STRONG = r"\b(smarter|mas matalino|mas smart|failure|talunan|bobo|tanga|hina ko|ang hina|mahina ako|not (good|smart) enough|di ako enough|hindi ako sapat|deserve|fraud|impostor|imposter|useless|walang kwenta)\b"
# Pagsisimula / pagpapaliban (bokabularyo ng procrastination) → hindi motivation_low.
START = r"\b(start|begin|mag-?start|magsimula|simulan|i-?start|mag-?umpisa|supposed to|dapat|putting|mamaya na|bukas (ko )?na lang|later na|i'?ll do it)\b"
TIES = [
 ("self_doubt", "comparison", SELF_STRONG, None),
 ("comparison", "self_doubt", r"\b" + OTHERS + r"\b", SELF_STRONG),
 ("big_day_tomorrow", "self_doubt", r"\b(tomorrow|bukas)\b", None),
 ("big_day_tomorrow", "overwhelmed", r"\b(tomorrow|bukas)\b", r"\b(everything|lahat|dami|daming|so much|too many|so many)\b"),
 ("procrastination", "motivation_low", START, None),
 ("motivation_low", "procrastination", r".", START),
 ("overwhelmed", "decision", r"\b(uunahin|unahin|first|start|simulan)\b", None),
 ("self_doubt", "small_win", r".", None),
 ("big_day_tomorrow", "small_win", r"\b(tomorrow|bukas)\b", None),
 ("focus_study", "procrastination", r"\b(habang|while|when i study|pag nag-?\w+|nag-?aaral ako pero|studying but|i'?m studying|sinusubukan|trying to)\b", None),
 ("lonely", "comparison", r"\b(left out|naiiwan (ako )?sa (barkada|group)|nakalimutan|stopped inviting)\b", None),
 ("decision", "lonely", r"\b(magdesisyon|decide|pumili|pipiliin)\b", r"\b(lonely|lungkot|malungkot|wala akong (kasama|kausap))\b"),
 ("decision", "self_doubt", r"\b(pumili|choose|decide|desisyon|magdesisyon|pipiliin|mag-?decide)\b", SELF_STRONG),
 ("small_win", "comeback", r".", r"\b(again|ulit|back)\b"),
 ("sleep_habits", "procrastination", r"\b(sleep|matulog|matutulog|puyat|tulog)\b", None),
 ("decision", "comeback", r"\b(kung|if|whether|should i|ba ako)\b", None),
 ("comparison", "small_win", r"\b" + OTHERS + r"\b", r"\b(i|ako) (got|passed|won|pumasa|nakapasa)\b"),
]
TIES_RE = [(w, l, re.compile(need), re.compile(bad) if bad else None) for w, l, need, bad in TIES]

# "mag-isa akong nanood ng sine, ang saya" — masayang pag-iisa ≠ lungkot.
NOT_LONELY = re.compile(r"\b(ang saya|masaya|saya ko|peaceful|enjoy\w*|loved it|nakakarelax|relaxing|me time|refreshing)\b")

# Panalo ng iba ("my friend got promoted, I'm happy for her").
NOT_WIN = re.compile(r"\b(happy for (her|him|them)|proud of (her|him|them|my \w+)|masaya ako para sa|proud ako sa (kanya|kaniya|kapatid|anak))\b")
# "work out" = ehersisyo, hindi trabaho.
NOT_WORK = re.compile(r"\b(work(ing)? out|workout)\b")

# Topic → 0 kapag tumama (hindi talaga iyon ang ibig sabihin).
ZERO = [
 ("comeback", r"\b(back home|back in \w+ minutes|be back|back later|babalik (ako )?mamaya)\b"),
 ("lonely", NOT_LONELY.pattern),
 ("small_win", NOT_WIN.pattern),
 ("work_tired", NOT_WORK.pattern),
]
ZERO_RE = [(t, re.compile(rx)) for t, rx in ZERO]

def about_other(t):
    """Tungkol sa ibang tao lang ("my brother has an exam tomorrow") — walang user."""
    o = OTHER.search(t)
    return bool(o) and not FIRST.search(t.replace(o.group(0), " "))

def tie_break(t, sc):
    for w, l, need, bad in TIES_RE:
        if sc.get(w, 0) > 0 and sc.get(l, 0) > 0 and need.search(t) and not (bad and bad.search(t)):
            sc[l] = min(sc[l], 1)
    return sc

def keyword_scores(t):
    sc = collections.Counter(); hits = collections.defaultdict(list)
    fp = bool(FIRST.search(t))
    for topic, rules in RULES.items():
        for pat, w in rules:
            if w in ("fp3", "fp2"):
                full = 3 if w == "fp3" else 2
                w = full if fp and not OTHER.search(t) else 1
            m = re.search(pat, t)
            if m:
                sc[topic] += w; hits[topic].append(m.group(0))
    return sc, hits

STOP = set("""ako ko ang ng sa na mga ka mo siya kami tayo natin namin nila sila ito iyan yan yun 'yung yung 'to to ni si kay pa ba lang naman din rin po nga at o kasi pero kung para may wala ay ni
i i'm im i'll i've i'd me my the don't can't a an to and of in on at for is am are was it this that so just with be been have has had do not too very really today ngayon
akong kong bukas tomorrow mamaya kanina lately talaga""".split())  # H4b: oras / pandiin (hindi topic)

def tokens(t):
    return [w for w in re.findall(r"[\w'\-]+", t) if len(w) >= 3 and w not in STOP]

con = sqlite3.connect(DB)
PH = {r[0]: (r[1], set(tokens(norm(r[2])))) for r in con.execute("select id, topic, text from phrases")}

def fts_scores(t):
    toks = sorted(set(tokens(t)))
    if not toks: return {}
    q = " OR ".join('"%s"' % w.replace('"', '') for w in toks)
    best = collections.defaultdict(float)
    for (docid,) in con.execute("select docid from phrases_fts where phrases_fts match ?", (q,)):
        topic, ptoks = PH[docid]
        if not ptoks: continue
        inter = len(set(toks) & ptoks)
        if inter < 2: continue
        dice = 2 * inter / (len(set(toks)) + len(ptoks))
        best[topic] = max(best[topic], dice)
    return best

def detect(text):
    t = norm(text)
    kw, hits = keyword_scores(t)
    other = about_other(t)
    if other:
        kw = collections.Counter({k: min(v, 2) for k, v in kw.items()})
    for topic, rx in ZERO_RE:
        if rx.search(t):
            kw[topic] = 0
    kw = tie_break(t, kw)
    ranked = kw.most_common()
    top, s1 = ranked[0] if ranked else (None, 0)
    s2 = ranked[1][1] if len(ranked) > 1 else 0
    if s1 >= 3 and s1 - s2 >= 2 and not other:
        return top, "keyword", hits
    fts = fts_scores(t)
    comb = collections.Counter()
    for k in set(kw) | set(fts):
        comb[k] = kw.get(k, 0) / 4 + fts.get(k, 0)
    r = comb.most_common()
    if r:
        top, c1 = r[0]; c2 = r[1][1] if len(r) > 1 else 0
        # H4b: tungkol sa ibang tao lang → hindi sigurado (kandidato pa rin).
        if c1 >= 0.8 and c1 - c2 >= 0.25 and not other:
            return top, "fts", hits
    return None, "unsure", (r[:2], hits)

if __name__ == "__main__":
    verbose = "-v" in sys.argv
    # -v: mga mintis ng dev + hold1 lang (ang hold2 ay tapat na sukat — huwag tingnan
    # habang nag-tu-tune). -v2: pati hold2 (pagkatapos na lang, para sa ulat).
    show = {"dev", "hold1"} | ({"hold2"} if "-v2" in sys.argv else set())
    W1 = {"overwhelmed", "procrastination", "work_tired", "self_doubt", "comeback"}
    ph = {norm(r[0]) for r in con.execute("select text from phrases")}
    sets = {
        "dev": [(t, w) for t, w, _, cmd in items() if not cmd],
        "hold1": H,
        "hold2": H2,
    }
    leak = [t for s in sets.values() for t, _ in s if norm(t) in ph]
    if leak:
        print(f"⚠ nasa phrase bank din (alisin sa isa): {leak}")
    for name, data in sets.items():
        ok = n = nn = nok = ws = un = 0
        wave = collections.Counter()
        layer = collections.Counter()
        for text, want in data:
            got, how, info = detect(text)
            layer[how] += 1
            if want is None:
                nn += 1
                if got is None:
                    nok += 1
                elif verbose and name in show:
                    print(f"  [{name}] NONE→{got:16} {text!r}")
                continue
            n += 1
            w = "w1" if want in W1 else "w2"
            wave[w + "n"] += 1
            if got == want:
                ok += 1
                wave[w] += 1
            else:
                if got is None:
                    un += 1
                else:
                    ws += 1
                if verbose and name in show:
                    print(f"  [{name}] {want:16}→{str(got):16} [{how}] {text!r}")
        print(f"{name}: topic {ok}/{n} ({ok / n:.1%}) · unsure {un} · mali-sigurado {ws} · "
              f"none {nok}/{nn} · Wave 1 {wave['w1']}/{wave['w1n']} · Wave 2 {wave['w2']}/{wave['w2n']} · "
              f"{dict(layer)}")