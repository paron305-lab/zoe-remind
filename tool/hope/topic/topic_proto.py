"""ZoeHope H2a — TopicDetector sa Python (keywords + FTS4, walang e5).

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
}
NEG = re.compile(r"(^|\s)(hindi naman|di naman|not really|i'?m not|hindi ako|di ako)\s*$")

OTHER = re.compile(r"\b(my|ang|si|yung|'yung) (sister|brother|kapatid|ate|kuya|friend|kaibigan|anak|mom|dad|nanay|tatay|mama|papa|boss|classmate)\b")
FIRST = re.compile(r"\b(i|i'?m|i'll|my|ako|ko|akong|kong)\b")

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
i i'm im i'll i've i'd me my the don't can't a an to and of in on at for is am are was it this that so just with be been have has had do not too very really today ngayon""".split())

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
    if OTHER.search(t) and not FIRST.search(t.replace(OTHER.search(t).group(0), "")):
        kw = collections.Counter({k: min(v, 2) for k, v in kw.items()})
    if re.search(r"\b(back home|back in \w+ minutes|be back|back later|babalik (ako )?mamaya)\b", t):
        kw["comeback"] = 0
    ranked = kw.most_common()
    top, s1 = ranked[0] if ranked else (None, 0)
    s2 = ranked[1][1] if len(ranked) > 1 else 0
    if s1 >= 3 and s1 - s2 >= 2:
        return top, "keyword", hits
    fts = fts_scores(t)
    comb = collections.Counter()
    for k in set(kw) | set(fts):
        comb[k] = kw.get(k, 0) / 4 + fts.get(k, 0)
    r = comb.most_common()
    if r:
        top, c1 = r[0]; c2 = r[1][1] if len(r) > 1 else 0
        if c1 >= 0.8 and c1 - c2 >= 0.25:
            return top, "fts", hits
    return None, "unsure", (r[:2], hits)

if __name__ == "__main__":
    verbose = "-v" in sys.argv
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
        layer = collections.Counter()
        for text, want in data:
            got, how, info = detect(text)
            layer[how] += 1
            if want is None:
                nn += 1
                if got is None:
                    nok += 1
                elif verbose:
                    print(f"  [{name}] NONE→{got:16} {text!r}")
                continue
            n += 1
            if got == want:
                ok += 1
            else:
                if got is None:
                    un += 1
                else:
                    ws += 1
                if verbose:
                    print(f"  [{name}] {want:16}→{str(got):16} [{how}] {text!r}")
        print(f"{name}: topic {ok}/{n} ({ok / n:.1%}) · unsure {un} · mali-sigurado {ws} · "
              f"none {nok}/{nn} · {dict(layer)}")