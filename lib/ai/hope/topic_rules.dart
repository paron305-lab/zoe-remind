/// ZoeHope H2a — mga keyword ng TopicDetector (Wave 1: 5 topics).
///
/// PURE (walang database, walang model). Kopya ng sinukat na Python prototype
/// (bench: dev 298/300, held-out 2 = 28/50 na 0 mali-sigurado, walang e5).
///
/// Bawat [TopicRule] ay may timbang:
///   3–4 = malinaw ("overwhelmed", "nag-procrastinate", pagod + trabaho)
///   1–2 = pahiwatig lang ("deadline", "trabaho")
///   firstPerson3 / firstPerson2 = buo lang kapag tungkol sa user ("ako", "I",
///   "ko") at hindi sa ibang tao ("my sister is starting school again" → 1).
class TopicRule {
  TopicRule(String pattern, this.weight) : re = RegExp(pattern);

  final RegExp re;

  /// Timbang. [firstPerson3] / [firstPerson2] = espesyal (tingnan sa itaas).
  final int weight;

  static const firstPerson3 = -3;
  static const firstPerson2 = -2;
}

class TopicRules {
  TopicRules._();

  /// Ang 5 topic ng Wave 1 (pareho ng pagkakasunod sa zoe_hope.db).
  static const topics = ['overwhelmed', 'procrastination', 'work_tired', 'self_doubt', 'comeback'];

  /// Topic → default na tono ng user kapag neutral ang ToneDetector (H2b).
  static const defaultTone = {
    'overwhelmed': 'stressed',
    'procrastination': 'neutral',
    'work_tired': 'tired',
    'self_doubt': 'worried',
    'comeback': 'neutral',
  };

  /// Tungkol sa ibang tao ("my mom", "si kuya", "'yung boss").
  static final other = RegExp(r"\b(my|ang|si|yung|'yung) (sister|brother|kapatid|ate|kuya|friend|kaibigan|anak|mom|dad|nanay|tatay|mama|papa|boss|classmate)\b");

  /// Tungkol sa user mismo.
  static final first = RegExp(r"\b(i|i'?m|i'll|my|ako|ko|akong|kong)\b");

  /// "I'll be back", "back home", "babalik ako mamaya" → hindi comeback.
  static final notComeback = RegExp(r"\b(back home|back in \w+ minutes|be back|back later|babalik (ako )?mamaya)\b");

  static final _stretched = RegExp(r'(\w)\1{2,}');
  static final _junk = RegExp(r"[^\p{L}\p{N}_\s'\-]", unicode: true);
  static final _space = RegExp(r'\s+');

  /// Maliit na titik, "pagooood" → "pagod", walang bantas maliban sa ' at -.
  static String normalize(String text) => text
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAllMapped(_stretched, (m) => m[1]!)
      .replaceAll(_junk, ' ')
      .replaceAll(_space, ' ')
      .trim();

  /// Mga salitang hindi binibilang sa FTS / pagkukumpara ng phrase.
  static const stop = {
    'ako', 'ko', 'ang', 'ng', 'sa', 'na', 'mga', 'ka', 'mo', 'siya', 'kami', 'tayo', 'natin', 'namin',
    'nila', 'sila', 'ito', 'iyan', 'yan', 'yun', "'yung", 'yung', "'to", 'to', 'ni', 'si', 'kay', 'pa',
    'ba', 'lang', 'naman', 'din', 'rin', 'po', 'nga', 'at', 'o', 'kasi', 'pero', 'kung', 'para', 'may',
    'wala', 'ay', 'i', "i'm", 'im', "i'll", "i've", "i'd", 'me', 'my', 'the', "don't", "can't", 'a', 'an',
    'and', 'of', 'in', 'on', 'for', 'is', 'am', 'are', 'was', 'it', 'this', 'that', 'so', 'just',
    'with', 'be', 'been', 'have', 'has', 'had', 'do', 'not', 'too', 'very', 'really', 'today', 'ngayon',
  };

  static final _token = RegExp(r"[\w'\-]+");

  /// Mga salita ng [normalized] (≥ 3 titik, hindi stop word).
  static List<String> tokens(String normalized) => [
        for (final m in _token.allMatches(normalized))
          if (m[0]!.length >= 3 && !stop.contains(m[0]!)) m[0]!,
      ];

  /// Iskor ng bawat topic mula sa keywords. [hits] = mga tumamang salita (debug).
  static Map<String, int> score(String normalized, {Map<String, List<String>>? hits}) {
    final t = normalized;
    final fp = first.hasMatch(t);
    final otherPerson = other.hasMatch(t);
    final out = <String, int>{};
    for (final topic in topics) {
      for (final rule in rules[topic]!) {
        final m = rule.re.firstMatch(t);
        if (m == null) continue;
        var w = rule.weight;
        if (w == TopicRule.firstPerson3 || w == TopicRule.firstPerson2) {
          final full = w == TopicRule.firstPerson3 ? 3 : 2;
          w = fp && !otherPerson ? full : 1;
        }
        out[topic] = (out[topic] ?? 0) + w;
        hits?.putIfAbsent(topic, () => []).add(m[0]!);
      }
    }
    // "my mom is tired from work" — ibang tao lang ang pinag-uusapan → pahiwatig lang.
    final o = other.firstMatch(t);
    if (o != null && !first.hasMatch(t.replaceAll(o[0]!, ''))) {
      out.updateAll((_, v) => v < 2 ? v : 2);
    }
    if (notComeback.hasMatch(t)) out['comeback'] = 0;
    return out;
  }

  /// Mga keyword — galing sa tool/hope/topic/topic_proto.py (RULES). Doon i-edit,
  /// sukatin, saka `python tool/hope/topic/gen_topic_dart.py`.
  static final rules = <String, List<TopicRule>>{
    // ── GENERATED: python tool/hope/topic/gen_topic_dart.py (huwag i-edit dito) ──
    'overwhelmed': [
      TopicRule(r"\b(so much|too much|so many|too many|lots of|a lot of|tons of)( \w+){0,2} (homework|work|things|tasks|exams|papers|assignments|schoolwork|bills|chores|projects|stuff)\b", 3),
      TopicRule(r"\b(ang|sobrang|grabe ang|napaka)? ?(andaming|ang daming|dami ng|daming)( \w+){0,2} (kailangan|pinapagawa|gawain|gagawin|trabaho|assignment|exam|schoolwork|tapusin|aasikasuhin|work|tasks?)", 3),
      TopicRule(r"\b(not enough (hours|time)|kulang (ang |'yung )?oras|pagkakasyahin|no time for everything)", 3),
      TopicRule(r"\b(calendar|schedule|sched|iskedyul)( is| ko)? (completely |super |sobrang )?(full|packed|puno|siksik|punong-puno)", 3),
      TopicRule(r"\b(behind on|behind in|naiiwan na ako sa|napag-?iiwanan sa) (everything|lahat|work|school)", 2),
      TopicRule(r"\boverwhelm\w*", 3),
      TopicRule(r"\b(ang|sobrang|napaka|grabe ang|ang\s+)?dami(ng)? (kong|ko|ng|nang)? ?(kailangang |need |pang )?(gagawin|gawin|gawain|tasks?|deadlines?|to-?dos?|requirements?|assignments?|backlog|pending|reports?|errands|aasikasuhin|inaasikaso|hawak|trabaho|ipasa|i-?submit|utang na gawain|projects?|takdang-aralin|iniisip at gagawin)\b", 3),
      TopicRule(r"\bnapakaraming (deadline|gawain|trabaho)", 3),
      TopicRule(r"\b(tambak|patong-?patong|nagpapatong|nagkakapatong|nagpapatong-?patong|pile[ds]? up|piling up|stacked)\b", 3),
      TopicRule(r"\bsabay-?sabay\b", 2),
      TopicRule(r"\b(too|so|way too) (much|many) (to do|on my plate|going on|things|deadlines|tasks|work)", 3),
      TopicRule(r"\b(so much|so many|tons of|a mountain of|a hundred things|a million things|loads of) .{0,20}(to do|to finish|work|tasks|deadlines|emails|requirements|errands|things)", 3),
      TopicRule(r"\bmy plate is\b|\bplate ko\b|on my plate", 3),
      TopicRule(r"\b(swamped|drowning|buried|overloaded|stretched (too )?thin|juggling|nalulunod|lunod|nakakataranta)\b", 3),
      TopicRule(r"\b(where (do i|to) (even )?(start|begin)|what to do first|alin (ang )?uunahin|uunahin ko|saan (ba )?(ako )?(magsisimula|mag-?start))", 3),
      TopicRule(r"\b(can'?t|cannot) (keep up|keep track|handle (this many|all))", 3),
      TopicRule(r"\b(di|hindi) (ko )?na (ma-?track|masundan|mabilang|mahabol|kayang hawakan|kaya i-?handle)", 3),
      TopicRule(r"\b(to-?do list|workload|listahan ko)\b", 2),
      TopicRule(r"\b(walang katapusan|endless|never ends)\b", 1),
      TopicRule(r"\beverything (is )?(due|happening at once)|lahat (ng .{0,15})?(due|kailangan ngayon)|projects? (are )?due|\d+ projects", 3),
      TopicRule(r"\bdeadlines?\b", 1),
      TopicRule(r"\bpuno(ng-puno)? (na )?(ang |'yung )?(gawain|iskedyul|schedule|plate|listahan)", 3),
      TopicRule(r"\b(a )?hundred things|out of control|on my mind and my list", 3),
      TopicRule(r"\b(\d+|lima|limang|tatlong|dalawang|three|five|two|four) (\w+ )?(projects?|proyekto|deadlines?|exams?)\b", 3),
    ],
    'procrastination': [
      TopicRule(r"\b(supposed to|should be) (be )?(study|studying|work|working|start|doing)", 3),
      TopicRule(r"\bdapat (nag-?aaral|nagtatrabaho|gumagawa|nagre-?review|nag-?\w+) (ako )?(pero|kaso)", 3),
      TopicRule(r"\b(but|pero|kaso) .{0,25}(played|playing|naglalaro|naglaro|nanood|nanonood|watched|scrolled|scrolling|natulog|slept)", 2),
      TopicRule(r"\b(never do|lazy to (start|do)|too lazy to|tamad (ako )?(gawin|gumawa|mag-?\w+))", 3),
      TopicRule(r"\b(tagal|ilang (araw|linggo|days|weeks)).{0,25}(di|hindi) (ko )?(pa )?(ginagawa|nagagawa|ginagalaw)", 3),
      TopicRule(r"\bwala (pa )?(ako )?sa mood", 2),
      TopicRule(r"\bprocrastinat\w*|nag-?procrastinate", 4),
      TopicRule(r"\b(putting|put|keep putting) (it |this |that )?off\b|\bputting off\b", 3),
      TopicRule(r"\bkeep (delaying|postponing|pushing|snoozing|rescheduling|avoiding|watching|scrolling|telling myself|doing everything|saying later)", 3),
      TopicRule(r"\b(delaying|postponing|stalling|avoiding)\b", 3),
      TopicRule(r"\bwala pa (akong|ako) (nagagawa|nasisimulan|ginagawa)|haven'?t done anything yet", 3),
      TopicRule(r"\b(can'?t|cannot|couldn'?t) (make myself|get myself to|bring myself to|get started|seem to start|start|begin)", 3),
      TopicRule(r"\b(haven'?t|have not) (even )?(started|touched)", 3),
      TopicRule(r"\b(di|hindi) (ko |pa |rin |ako )*(ma-?start|masimulan|masimulang|nasisimulan|ma-?simulan|na-?start|nagagalaw|ginagalaw|ginagawa|nauumpisahan|mapilit)", 3),
      TopicRule(r"\b(di|hindi) (ako |pa )*(maka-?start|makapagsimula|makapag-?umpisa|nag-?start|nagsisimula)", 3),
      TopicRule(r"\b(pinapaliban|ipinagpapaliban|nagpaliban|pinagpapaliban|ipagpaliban|inuurong|iniiwasan|ni-?reschedule|na-?delay)\b", 3),
      TopicRule(r"\b(mamaya (ko )?na( lang)?|bukas (ko )?na lang|later na|i'?ll do it (tomorrow|later)|five more minutes|limang minuto pa|five minutes pa|one more video|isang video pa|last minute|huling minuto)", 3),
      TopicRule(r"\binstead (of )?(studying|working|mag-?\w+)|imbes na (mag-?\w+|gumawa|magtrabaho)", 3),
      TopicRule(r"\b(tinatamad|tamad)\b.{0,25}\b(mag-?\w+|simulan|i-?start|gumawa)", 3),
      TopicRule(r"\b(zero|no) (drive|motivation)|walang (drive|gana(ng)? (mag|gumawa))|wala akong (drive|motivation|ganang)", 3),
      TopicRule(r"\bscroll(ing)? lang|puro (phone|cellphone|scroll|tulog)|nood lang|nanonood lang|on my phone instead|done nothing|not doing my task|except (my|'yung) (homework|assignment)|maliban sa", 3),
    ],
    'work_tired': [
      TopicRule(r"\b(so tired|exhausted|drained|pagod|wiped|beat|haggard|bugbog|my body hurts|sakit ng katawan)\b.{0,45}\b(hospital|store|warehouse|teaching|pagtuturo|site|clinic|resto|restaurant|factory|pabrika|call center|internship|ojt|part[- ]time|clients?|deliver(y|ies)|construction|tindahan|ospital)\b", 4),
      TopicRule(r"\b(hospital|store|warehouse|teaching|pagtuturo|site|clinic|resto|restaurant|factory|pabrika|call center|internship|ojt|part[- ]time|clients?|deliver(y|ies)|construction|tindahan|ospital)\b.{0,45}\b(so tired|tired|exhausted|drained|pagod|wiped|beat|haggard|bugbog|my body hurts|ubos)\b", 4),
      TopicRule(r"\b\d+ ?(hrs|hours|oras)\b.{0,30}\b(tired|pagod|drained|exhausted)", 2),
      TopicRule(r"\b(pagod|napagod|pinapagod|nakakapagod|exhausted|exhausting|tired|drained?|draining|na-?drain|ubos|naubos|inubos|nakakaubos|wiped|worn out|fried|burn(?:ed|t)? ?out|burnout|lowbat|lupaypay|hapo|hapong-hapo|lantang gulay|dead|patay na ako|beat|spent|haggard|puyat)\b.{0,40}\b(work|trabaho|shift|office|opisina|duty|boss|amo|overtime|ot|nag-?ot|pinag-?ot|pinag-?overtime|meetings?|pulong|customers?|kostumer|job|calls|commute|biyahe|night shift|panggabing shift)\b", 4),
      TopicRule(r"\b(work|trabaho|shift|office|opisina|duty|boss|amo|overtime|ot|nag-?ot|pinag-?ot|pinag-?overtime|meetings?|pulong|customers?|kostumer|job|calls|commute|biyahe|night shift|panggabing shift)\b.{0,40}\b(pagod|napagod|pinapagod|nakakapagod|exhausted|exhausting|tired|drained?|draining|na-?drain|ubos|naubos|inubos|nakakaubos|wiped|worn out|fried|burn(?:ed|t)? ?out|burnout|lowbat|lupaypay|hapo|hapong-hapo|lantang gulay|dead|patay na ako|beat|spent|haggard|puyat)\b", 4),
      TopicRule(r"\b(double shift|dalawang shift|night shift|panggabing shift|long day (at|sa) (work|the office)|galing (sa )?(trabaho|opisina|office)|from work|after (work|shift)|off work|pag-?uwi galing trabaho)\b", 2),
      TopicRule(r"\b(pinag-?(ot|overtime)|nag-?(ot|overtime)|worked overtime|do overtime|kept me late)\b", 2),
      TopicRule(r"\b(work|trabaho|job|shift)\b", 1),
    ],
    'self_doubt': [
      TopicRule(r"\b(bobo|tanga|dumb|stupid|ang hina ko|hina ko|mahina ako|slow learner)\b", 3),
      TopicRule(r"\b(cut out for|measure up|as good as (them|everyone|others)|better than me|doing better than me|mas magaling (sila|silang|kaysa))", 3),
      TopicRule(r"\b(takot|natatakot|scared|afraid|baka|worried|kinakabahan)\b.{0,30}\b(bumagsak|babagsak|fail|mapahiya|embarrass\w*|mablangko|freeze|disappoint\w*|mabigo|rejected|ma-?reject)", 3),
      TopicRule(r"\b(magaling|capable|enough|sapat|matalino) (ba|nga ba) (talaga )?(ako)?", 3),
      TopicRule(r"\b(not|hindi|di|don'?t feel) (\w+ ){0,2}(?!enough (hours|time))(good|smart|talented|qualified|capable|magaling|sapat|enough|karapat-?dapat|bagay|belong)\b", 3),
      TopicRule(r"\b(not enough|kulang ako|di ako enough|hindi ako sapat)\b", 3),
      TopicRule(r"\b(fraud|impostor|imposter|failure|talunan|incompetent|wala akong kwenta|useless|walang silbi)\b", 3),
      TopicRule(r"\b(what if|paano kung) .{0,20}(fail|not good|not enough|hindi (ako )?sapat|di (ako )?enough|di ko kaya|hindi ko kaya|incompetent)", 3),
      TopicRule(r"\b(scared|afraid|takot)\b.{0,25}\b(fail|bumagsak|mag-?fail|not enough|hindi ako sapat|di ako smart|not smart|ma-?let down|mabigo)", 3),
      TopicRule(r"\b(doubt|doubting|nagdududa|duda)\b", 3),
      TopicRule(r"\b(deserve|karapat-?dapat)\b", 3),
      TopicRule(r"\b(mess (it |this |that |things )?up|ma-?mess up|magkamali)\b", 2),
      TopicRule(r"\b(smarter|mas matalino|mas smart|mas magaling)\b.{0,15}\b(than me|lahat|silang)|everyone is smarter", 3),
      TopicRule(r"\b(i can'?t|i cannot) (do this|pull this off)|pull (this )?off|(di|hindi) ko (yata |talaga )?(kaya|kakayanin)\b(?! (ang|lahat|i-?handle))", 3),
      TopicRule(r"\bbaka (ma-?mess up|magkamali|mapahiya|bumagsak|mag-?fail|di ako|hindi ako|ako ang pinakamahina|ako 'yung pinakamahina|isipin nila)", 3),
      TopicRule(r"\b(worst in my class|pinakamahina|don'?t trust myself|trust sarili|nagtitiwala sa sarili|believe in myself|no idea what i'?m doing|wala akong (alam|idea)|second guessing|faking it|don'?t belong|feel like a failure|going to fail|babagsak ako|mag-?fail ako|i'?ll fail)", 3),
      TopicRule(r"\b(not sure|di ako sure|hindi ko alam) (if |kung )?(i'?m |ako )?(capable|kaya ko)", 3),
      TopicRule(r"\b(get accepted|ma-?accept|tanggapin|ma-?hire|matanggap)\b", 2),
      TopicRule(r"\b(don'?t think i'?ll|baka (di|hindi) ako)\b", 1),
    ],
    'comeback': [
      TopicRule(r"\b(\w+ing|mag-?\w+|mag\w+|magja-?\w+|\w+-?\w+) (\w+ ){0,3}(again|ulit)\b", TopicRule.firstPerson2),
      TopicRule(r"\b(first (day|time|week) back|back at the (gym|office|desk)|first time ko ulit|picking (it|them) up again|getting back into)\b", 3),
      TopicRule(r"\bcomeback\b", 3),
      TopicRule(r"\b(i'?m|i am) back\b|\bback (na|at it|on track|to (my|the|reading|journaling|zero|work after|school))\b|\bback sa\b|\bbalik sa\b|\bback to\b", 3),
      TopicRule(r"\b(get|getting|go|going|went) back (on track|into|to (the|my) (gym|routine|studies|schedule))", 3),
      TopicRule(r"\b(start(ing)?|try(ing)?|restart(ing)?|magsimula|magsisimula)( \S+){0,3} (again|over|ulit)\b|\bstart over\b|\bmag-?start over\b", TopicRule.firstPerson3),
      TopicRule(r"\b(restart\w*|ire-?start|mag-?re-?start|re-?build|rebuild\w*|ire-?rebuild|resum\w+|returning to)\b", 3),
      TopicRule(r"\b(fresh start|bagong simula|panibagong simula|day one (again|ulit))\b", 3),
      TopicRule(r"\b(babalik (na )?ako|bumalik na ako|babalikan ko|bumalik sa)\b(?! (mamaya|later|in))", 3),
      TopicRule(r"\b(sisimulan|uulitin|susubukan|bubuuin|uumpisahan|itutuloy) (ko )?(ulit|ang)", 3),
      TopicRule(r"\b(simula|start|try) ulit|ulit (ang|'yung|ko)\b|\btry ko ulit\b", 3),
      TopicRule(r"\b(another (try|shot)|one more try|isa pang subok|giving .{0,15} another)\b", 3),
      TopicRule(r"\b(picking .{0,20} back up|pick up ko ulit|back at it)\b", 3),
      TopicRule(r"\b(after|pagkatapos ng) .{0,15}(off|break|pahinga|one year|isang taon)\b", 1),
    ],
    // ── END GENERATED ──
  };
}