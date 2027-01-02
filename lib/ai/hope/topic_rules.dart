/// ZoeHope H2a + H4b — mga keyword ng TopicDetector (Wave 1 + Wave 2: 14 topics).
///
/// PURE (walang database, walang model). Kopya ng sinukat na Python prototype
/// (tool/hope/topic/topic_proto.py — doon i-edit, saka gen_topic_dart.py).
///
/// Bench (PC, keywords + FTS, walang e5), H4b:
///   dev 842/843 · hold1 141/142 · hold2 (tapat) 114/140 — Wave 2 hold2 86/91 —
///   0 mali-sigurado sa lahat ng set.
///
/// Bawat [TopicRule] ay may timbang:
///   3–4 = malinaw ("overwhelmed", "nag-procrastinate", pagod + trabaho)
///   1–2 = pahiwatig lang ("deadline", "trabaho")
///   firstPerson3 / firstPerson2 = buo lang kapag tungkol sa user ("ako", "I",
///   "ko") at hindi sa ibang tao ("my sister is starting school again" → 1).
///
/// Pagkatapos ng keywords (gaya ng Python):
///   1. tungkol sa ibang tao lang → bawat iskor ≤ 2 ([aboutOther])
///   2. [zero] — topic → 0 ("I'll be back", "work out", masayang pag-iisa…)
///   3. [ties] — magkalapit na topic: ang talo ay nagiging 1 (pahiwatig na lang)
class TopicRule {
  TopicRule(String pattern, this.weight) : re = RegExp(pattern);

  final RegExp re;

  /// Timbang. [firstPerson3] / [firstPerson2] = espesyal (tingnan sa itaas).
  final int weight;

  static const firstPerson3 = -3;
  static const firstPerson2 = -2;
}

/// H4b — tie-break ng dalawang magkalapit na topic. Kapag parehong may iskor
/// ang [winner] at [loser], tumama ang [need] at hindi ang [bad] → ang [loser]
/// ay nagiging 1 (pahiwatig na lang). Isa-isa, ayon sa pagkakasunod.
class TopicTie {
  TopicTie(this.winner, this.loser, String need, [String? bad])
      : need = RegExp(need),
        bad = bad == null ? null : RegExp(bad);

  final String winner;
  final String loser;
  final RegExp need;
  final RegExp? bad;
}

class TopicRules {
  TopicRules._();

  /// Topic → default na tono ng user kapag neutral ang ToneDetector (H2b).
  /// Pareho ng `user_tone` ng mga linya sa zoe_hope.db.
  static const defaultTone = {
    'overwhelmed': 'stressed',
    'procrastination': 'neutral',
    'work_tired': 'tired',
    'self_doubt': 'worried',
    'comeback': 'neutral',
    // H4b — Wave 2
    'focus_study': 'neutral',
    'sleep_habits': 'tired',
    'decision': 'worried',
    'motivation_low': 'tired',
    'big_day_tomorrow': 'worried',
    'comparison': 'sad',
    'lonely': 'sad',
    'boss_coworker': 'upset',
    'small_win': 'happy',
  };

  /// H4b: Wave 2 lang (para sa ulat / Developer › 20).
  static const wave2 = {
    'focus_study', 'sleep_habits', 'decision', 'motivation_low', 'big_day_tomorrow',
    'comparison', 'lonely', 'boss_coworker', 'small_win',
  };

  /// Masayang topic (hindi para sa mabigat): pwede kahit masaya ang tono.
  static const happyTopics = {'comeback', 'small_win'};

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

  static final _token = RegExp(r"[\w'\-]+");

  /// Mga salita ng [normalized] (≥ 3 titik, hindi stop word).
  static List<String> tokens(String normalized) => [
        for (final m in _token.allMatches(normalized))
          if (m[0]!.length >= 3 && !stop.contains(m[0]!)) m[0]!,
      ];

  /// Tungkol sa ibang tao lang ("my mom is tired from work", "may exam bukas
  /// yung kapatid ko") — walang "ako / I / ko / me" pagkatanggal ng ibang tao.
  /// [normalized] = galing sa [normalize].
  static bool aboutOther(String normalized) {
    final o = other.firstMatch(normalized);
    if (o == null) return false;
    return !first.hasMatch(normalized.replaceAll(o[0]!, ' '));
  }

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
    // 1. "my mom is tired from work" — ibang tao lang ang pinag-uusapan → pahiwatig lang.
    if (aboutOther(t)) out.updateAll((_, v) => v < 2 ? v : 2);
    // 2. Hindi talaga iyon ang topic ("I'll be back", "work out", "ang saya mag-isa").
    for (final e in zero.entries) {
      if (out.containsKey(e.key) && e.value.hasMatch(t)) out[e.key] = 0;
    }
    // 3. Magkalapit na topic → ang talo ay pahiwatig na lang.
    for (final tie in ties) {
      final w = out[tie.winner] ?? 0;
      final l = out[tie.loser] ?? 0;
      if (w > 0 && l > 0 && tie.need.hasMatch(t) && !(tie.bad?.hasMatch(t) ?? false)) {
        out[tie.loser] = l < 1 ? l : 1;
      }
    }
    return out;
  }

  // ── GENERATED 2: python tool/hope/topic/gen_topic_dart.py (huwag i-edit dito) ──
  /// Ang 14 na topic (Wave 1 + Wave 2), pareho ng pagkakasunod sa RULES ng
  /// topic_proto.py — ito rin ang ayos kapag pantay ang iskor.
  static const topics = ['overwhelmed', 'procrastination', 'work_tired', 'self_doubt', 'comeback', 'focus_study', 'sleep_habits', 'decision', 'motivation_low', 'big_day_tomorrow', 'comparison', 'lonely', 'boss_coworker', 'small_win'];

  /// Mga salitang hindi binibilang sa FTS / pagkukumpara ng phrase.
  static const stop = {
    "'to", "'yung", 'a', 'ako', 'akong', 'am', 'an', 'and', 'ang', 'are', 'at', 'ay', 'ba', 'be', 'been',
    'bukas', "can't", 'din', 'do', "don't", 'for', 'had', 'has', 'have', 'i', "i'd", "i'll", "i'm", "i've",
    'im', 'in', 'is', 'it', 'ito', 'iyan', 'just', 'ka', 'kami', 'kanina', 'kasi', 'kay', 'ko', 'kong',
    'kung', 'lang', 'lately', 'mamaya', 'may', 'me', 'mga', 'mo', 'my', 'na', 'naman', 'namin', 'natin',
    'ng', 'nga', 'ngayon', 'ni', 'nila', 'not', 'o', 'of', 'on', 'pa', 'para', 'pero', 'po', 'really',
    'rin', 'sa', 'si', 'sila', 'siya', 'so', 'talaga', 'tayo', 'that', 'the', 'this', 'to', 'today', 'tomorrow',
    'too', 'very', 'wala', 'was', 'with', 'yan', 'yun', 'yung',
  };

  /// Tungkol sa ibang tao ("my mom", "si kuya", "yung kapatid ko").
  static final other = RegExp(r"\b(my|ang|si|yung|'yung) (sister|brother|kapatid|ate|kuya|friend|kaibigan|anak|mom|dad|nanay|tatay|mama|papa|classmate|cousin|pinsan|uncle|aunt|tito|tita|lola|lolo|grandma|grandpa|officemate|roommate|neighbor|kapitbahay)( ko| mo)?\b");

  /// Tungkol sa user mismo.
  static final first = RegExp(r"\b(i|i'?m|i'll|my|me|myself|ako|ko|akong|kong|akin|sakin)\b");

  /// Topic → 0 kapag tumama ("I'll be back" ≠ comeback, "work out" ≠ trabaho…).
  static final zero = <String, RegExp>{
    'comeback': RegExp(r"\b(back home|back in \w+ minutes|be back|back later|babalik (ako )?mamaya)\b"),
    'lonely': RegExp(r"\b(ang saya|masaya|saya ko|peaceful|enjoy\w*|loved it|nakakarelax|relaxing|me time|refreshing)\b"),
    'small_win': RegExp(r"\b(happy for (her|him|them)|proud of (her|him|them|my \w+)|masaya ako para sa|proud ako sa (kanya|kaniya|kapatid|anak))\b"),
    'work_tired': RegExp(r"\b(work(ing)? out|workout)\b"),
  };

  /// Magkalapit na topic (H4b) — tingnan ang [TopicTie].
  static final ties = <TopicTie>[
    TopicTie('self_doubt', 'comparison', r"\b(smarter|mas matalino|mas smart|failure|talunan|bobo|tanga|hina ko|ang hina|mahina ako|not (good|smart) enough|di ako enough|hindi ako sapat|deserve|fraud|impostor|imposter|useless|walang kwenta)\b"),
    TopicTie('comparison', 'self_doubt', r"\b(kanila|sila|scroll\w*|nag-?i-?scroll|instagram|ig|social media|posts|everyone|everybody|everyone's|other people|others|people my age|people younger|my friends|friends ko|friends|kaibigan|my classmates|classmates|kaklase|batch|batchmates|ka-?batch|kasing-?edad|ka-?age|peers|cousins?|pinsan|kasabayan|kasabay|ate ko|kuya ko|my sister|sister|younger brother|bunso|sa iba|ng iba|iba|lahat sila|lahat|barkada|high school|officemates|ex ko|my ex|mga kasama ko|mga bago)\b", r"\b(smarter|mas matalino|mas smart|failure|talunan|bobo|tanga|hina ko|ang hina|mahina ako|not (good|smart) enough|di ako enough|hindi ako sapat|deserve|fraud|impostor|imposter|useless|walang kwenta)\b"),
    TopicTie('big_day_tomorrow', 'self_doubt', r"\b(tomorrow|bukas)\b"),
    TopicTie('big_day_tomorrow', 'overwhelmed', r"\b(tomorrow|bukas)\b", r"\b(everything|lahat|dami|daming|so much|too many|so many)\b"),
    TopicTie('procrastination', 'motivation_low', r"\b(start|begin|mag-?start|magsimula|simulan|i-?start|mag-?umpisa|supposed to|dapat|putting|mamaya na|bukas (ko )?na lang|later na|i'?ll do it)\b"),
    TopicTie('motivation_low', 'procrastination', r".", r"\b(start|begin|mag-?start|magsimula|simulan|i-?start|mag-?umpisa|supposed to|dapat|putting|mamaya na|bukas (ko )?na lang|later na|i'?ll do it)\b"),
    TopicTie('overwhelmed', 'decision', r"\b(uunahin|unahin|first|start|simulan)\b"),
    TopicTie('self_doubt', 'small_win', r"."),
    TopicTie('big_day_tomorrow', 'small_win', r"\b(tomorrow|bukas)\b"),
    TopicTie('focus_study', 'procrastination', r"\b(habang|while|when i study|pag nag-?\w+|nag-?aaral ako pero|studying but|i'?m studying|sinusubukan|trying to)\b"),
    TopicTie('lonely', 'comparison', r"\b(left out|naiiwan (ako )?sa (barkada|group)|nakalimutan|stopped inviting)\b"),
    TopicTie('decision', 'lonely', r"\b(magdesisyon|decide|pumili|pipiliin)\b", r"\b(lonely|lungkot|malungkot|wala akong (kasama|kausap))\b"),
    TopicTie('decision', 'self_doubt', r"\b(pumili|choose|decide|desisyon|magdesisyon|pipiliin|mag-?decide)\b", r"\b(smarter|mas matalino|mas smart|failure|talunan|bobo|tanga|hina ko|ang hina|mahina ako|not (good|smart) enough|di ako enough|hindi ako sapat|deserve|fraud|impostor|imposter|useless|walang kwenta)\b"),
    TopicTie('small_win', 'comeback', r".", r"\b(again|ulit|back)\b"),
    TopicTie('sleep_habits', 'procrastination', r"\b(sleep|matulog|matutulog|puyat|tulog)\b"),
    TopicTie('decision', 'comeback', r"\b(kung|if|whether|should i|ba ako)\b"),
    TopicTie('comparison', 'small_win', r"\b(kanila|sila|scroll\w*|nag-?i-?scroll|instagram|ig|social media|posts|everyone|everybody|everyone's|other people|others|people my age|people younger|my friends|friends ko|friends|kaibigan|my classmates|classmates|kaklase|batch|batchmates|ka-?batch|kasing-?edad|ka-?age|peers|cousins?|pinsan|kasabayan|kasabay|ate ko|kuya ko|my sister|sister|younger brother|bunso|sa iba|ng iba|iba|lahat sila|lahat|barkada|high school|officemates|ex ko|my ex|mga kasama ko|mga bago)\b", r"\b(i|ako) (got|passed|won|pumasa|nakapasa)\b"),
  ];
  // ── END GENERATED 2 ──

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
      TopicRule(r"\b(ulit|again)\b.{0,15}\b(bukas|tomorrow|next week|sa lunes|on monday)\b", TopicRule.firstPerson2),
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
    'focus_study': [
      TopicRule(r"\b(my focus|focus ko|focus is gone|lose focus|losing focus|lost focus|nawawala (ako )?sa focus|wala (na )?(ako )?sa focus|wala na (ang )?focus)\b", 3),
      TopicRule(r"\b(this page|same page|same paragraph|the same (page|paragraph|line)|reread\w*|paulit-?ulit (ko )?(lang )?(binabasa|binasa))\b", 2),
      TopicRule(r"\bwala (akong |pa akong )?natutunan\b", 3),
      TopicRule(r"\b(focus\w*|concentrat\w*|maka-?focus|makapag-?focus|maka-?concentrate|makapag-?concentrate|makatutok)\b.{0,30}\b(ingay|maingay|noise|noisy)\b", 2),
      TopicRule(r"\b(focus\w*|concentrat\w*|nabala|naabala|maituon|ituon|reread\w*|kung saan-?saan|napupunta ang isip|mind goes|gulo ng (isip|utak)|makapag-?focus|maka-?focus|makapag-?concentrate|maka-?concentrate|ma-?concentrate|makatutok|matutok|ma-?focus|distract\w*|nadi-?distract|nadidistract|ma-?distract|naaabala|zon(e|ing) out|zoned out|spac(e|ing) out|daydream\w*|drift\w*|wander\w*|lumilipad|lutang|nalulutang|sink(s|ing)? in|nagsi-?sink in|nothing sticks|absorb\w*|ma-?absorb|ma-?retain|walang pumapasok|pumapasok sa utak|maintindihan|naiintindihan|attention|natutunan|isip ko nasa)\b.{0,40}\b(study|studying|studies|review|reviewing|reviewer|exam|finals|midterms?|quiz|test|lecture|class|klase|lesson|aralin|module|notes|textbook|libro|book|chapter|kabanata|readings?|binabasa|nagbabasa|thesis|thesis writing|homework|assignment|calculus|math|biology|bio|chemistry|board exam|long test|pag-?aaral|mag-?aral|nag-?aaral|nagre-?review|mag-?review|pagre-?review|pag-?review|mag-?study|nag-?study|study session|textbook)\b", 4),
      TopicRule(r"\b(study|studying|studies|review|reviewing|reviewer|exam|finals|midterms?|quiz|test|lecture|class|klase|lesson|aralin|module|notes|textbook|libro|book|chapter|kabanata|readings?|binabasa|nagbabasa|thesis|thesis writing|homework|assignment|calculus|math|biology|bio|chemistry|board exam|long test|pag-?aaral|mag-?aral|nag-?aaral|nagre-?review|mag-?review|pagre-?review|pag-?review|mag-?study|nag-?study|study session|textbook)\b.{0,40}\b(focus\w*|concentrat\w*|nabala|naabala|maituon|ituon|reread\w*|kung saan-?saan|napupunta ang isip|mind goes|gulo ng (isip|utak)|makapag-?focus|maka-?focus|makapag-?concentrate|maka-?concentrate|ma-?concentrate|makatutok|matutok|ma-?focus|distract\w*|nadi-?distract|nadidistract|ma-?distract|naaabala|zon(e|ing) out|zoned out|spac(e|ing) out|daydream\w*|drift\w*|wander\w*|lumilipad|lutang|nalulutang|sink(s|ing)? in|nagsi-?sink in|nothing sticks|absorb\w*|ma-?absorb|ma-?retain|walang pumapasok|pumapasok sa utak|maintindihan|naiintindihan|attention|natutunan|isip ko nasa)\b", 4),
      TopicRule(r"\b(can'?t|cannot|couldn'?t|hard to|di|hindi|ang hirap) (\w+ ){0,2}(focus|concentrate|makapag-?focus|maka-?focus|makapag-?concentrate|maka-?concentrate|mag-?focus|mag-?concentrate|makatutok|ma-?focus|ma-?concentrate)\b", 2),
      TopicRule(r"\b(lutang|nalulutang|lumilipad (ang )?(isip|utak)|zon(e|ing) out|zoned out|spac(e|ing) out|daydream\w*)\b", 2),
    ],
    'sleep_habits': [
      TopicRule(r"\b(sleeping past|sleep past|up past|past midnight|until midnight|until \d ?am|hanggang (madaling[- ]?araw|alas-?\w+|hatinggabi|\d ?am))\b", 3),
      TopicRule(r"\bmy sleep is (all over|a mess|terrible|ruined|so bad)|\bmy sleep has been\b", 3),
      TopicRule(r"\b(matulog|matutulog|makatulog|natutulog)\b (ako )?(nang |ng )?(maaga|early)\b", 3),
      TopicRule(r"\b(madaling[- ]araw)\b.{0,15}\b(natutulog|nakakatulog|natulog|matulog)\b", 3),
      TopicRule(r"\b(sleep(ing)? (schedule|sched|cycle|habits?)|body clock|oras ng (tulog|pagtulog)|ugali ko sa pagtulog|bedtime keeps)\b", 4),
      TopicRule(r"\b(puyat|napupuyat|nagpupuyat|napuyat|kakapuyat|night owl|sleep deprived|kulang (na kulang )?(sa )?tulog|kulang tulog|late nights?)\b", 3),
      TopicRule(r"\b(stay(ing|ed)? up|sleep(ing)? (so |too |way |really )?late|sleep at (sunrise|\d)|going to bed at|go to bed at|slept before \d|sleep early|sleep earlier|matulog (nang|ng) maaga|makatulog (nang|ng) maaga|late (na )?(ako )?(matulog|natutulog)|late (na late )?na ako natutulog)\b", 3),
      TopicRule(r"\b(alas-?\w+|\d ?am|madaling-?araw|lampas hatinggabi|hanggang alas-?\w+)\b.{0,20}\b(natutulog|nakakatulog|natulog|matulog|tulog)\b", 3),
      TopicRule(r"\b(natutulog|nakakatulog|natulog|matulog|tulog)\b.{0,20}\b(alas-?\w+|\d ?am|madaling-?araw)\b", 3),
      TopicRule(r"\b(\d+|four|five|apat|limang?) (hours?|oras) (of sleep|lang( ang)? tulog|lang lagi ang tulog)|(hours?|oras) of sleep|full night of sleep|tulog ko\b", TopicRule.firstPerson2),
      TopicRule(r"\b(baligtad|baliktad) na (ang )?tulog\b", 4),
      TopicRule(r"\bfix my (bedtime|sleep\w*)\b|\bayusin (ang |yung )?(tulog|sleep)\b", 3),
      TopicRule(r"\b(can'?t|cannot|couldn'?t|can never|trouble|hard to|hard time|struggl\w*) (get to |fall(ing)? (back )?(a)?|go to )?sleep(ing)?\b(?! (well )?(with|without|in) (the light|you|him|her))", 3),
      TopicRule(r"\b(hindi|di|diko|hirap)( na| pa| rin| talaga)*( ako| akong| ko)?( na| pa| rin| talaga)* (makatulog|makakatulog|makatulug|matulog|nakakatulog|nakatulog)\b|\b(insomnia|gising pa rin ako)\b", 3),
    ],
    'decision': [
      TopicRule(r"\bwhich (course|school|one|job|path|option|offer|university)\b|\b(di|hindi) ko alam (kung )?(alin|which)\b", 3),
      TopicRule(r"\b(i should|if i should)\b.{1,30}\bor\b", 3),
      TopicRule(r"\b(make|making) a (choice|decision)\b|\bboth options\b|\bparehong (okay|maganda)\b|\bpareho silang\b", 3),
      TopicRule(r"\b(stay|leave|go home|umuwi|uuwi)\b.{0,35}\bor\b", 3),
      TopicRule(r"\b(dalawang|two) (job )?(offers?|alok|options?|choices?|pagpipilian)\b", 3),
      TopicRule(r"\bmali (lahat ng )?(choices|pagpipilian|desisyon)|\bwrong (choice|decision)\b", 3),
      TopicRule(r"\b(decide|deciding|decision|desisyon|magdesisyon|makapagdesisyon|maka-?decide|makapag-?decide|mag-?decide|magpasya|makapagpasya|make up my mind|changing my mind|which path)\b", 3),
      TopicRule(r"\b(choose|choosing|pick between|pumili|makapili|pipiliin|piliin|pagpili|pagpipilian|torn|back and forth|pabalik-?balik|paiba-?iba ang isip|pabago-?bago (ang )?isip|nag-?aalangan|naguguluhan kung|nalilito kung)\b", 3),
      TopicRule(r"\b(choices?|options?|offers?|alok)\b", 1),
      TopicRule(r"\b(should|do) i\b.{1,40}\bor\b", 3),
      TopicRule(r"\b\w+ ba (ako|ko)\b.{1,45}\b(o|or)\b", 3),
      TopicRule(r"\b(kung|if) (tatanggapin|lilipat|aalis|babalik|itutuloy|uuwi|kukunin|mag-?resign|magpapatuloy|mananatili)\b", 3),
      TopicRule(r"\bstuck (between|deciding|choosing|sa pagpili)\b", 3),
      TopicRule(r"\b(alin|which) (ang |one |should )?(pipiliin|kukunin|pick|choose|i pick)\b|\bkung alin\b", 3),
    ],
    'motivation_low': [
      TopicRule(r"\b(can'?t find|no|zero|lost|lack of|walang|wala akong|wala na akong|(don'?t|do not) have) (any |the |my )?(motivation|drive|energy)\b", 3),
      TopicRule(r"\b(wala (talaga |na )?(akong )?ganang|wala(ng| nang) saysay)\b", 3),
      TopicRule(r"\b(unmotivated|no motivation|zero motivation|lost (my |all )?motivation|motivation (is )?gone|walang motivation|wala (talaga |na )?(akong |na akong )?(motivation|motibasyon)|nawalan (ako )?ng motivation|motibasyon|drained of all motivation)\b", 3),
      TopicRule(r"\b(walang drive|lost my drive|(my )?drive is (completely )?gone|nawala (na )?(ang |yung )?drive|wala (talaga |na )?(akong )?drive)\b", 3),
      TopicRule(r"\b(walang gana|wala (talaga |na )?(akong )?gana|nawalan (na )?(ako )?ng gana|nawala (na )?(ang |yung )?gana|gana ko)\b", 3),
      TopicRule(r"\b(matamlay|tamlay|walang sigla|sigla|lugmok|slump|in a rut|nasa rut|blah|so flat|feel flat|walang lakas|wala akong lakas|no energy|zero energy|low energy|energy is (so |really )?low|walang energy|naubusan .{0,10}sigla)\b", 3),
      TopicRule(r"\b(don'?t feel like doing anything|feel like doing nothing|ayoko(ng)? (gumawa|kumilos|gumalaw)|ayoko nang bumangon|nothing (feels|excites|gets me)|walang nag-?e-?excite|walang nagpapasaya|pointless|walang saysay|walang worth|worth doing|stay in bed|lie in bed|humiga (buong araw|maghapon)|mag-?higa buong araw)\b", 3),
      TopicRule(r"\b(lost interest|nawalan .{0,10}interest|don'?t care about (my hobbies|anything)|hobbies|hilig ko dati|gusto ko dati|used to (love|enjoy|have))\b", 2),
      TopicRule(r"\b(excited|excitement)\b.{0,25}\b(anything|kahit ano|anymore)\b", 3),
    ],
    'big_day_tomorrow': [
      TopicRule(r"\b(defend\w*|interview|exam|exams|finals|test|defen[cs]e|presentation|present|presenting|pitch|recital|audition|speech|talumpati|magtatalumpati|board exam|boards|licensure|competition|kompetisyon|contest|pageant|first day|unang araw|big meeting|malaking meeting|recitation|oral|practical|capstone|job fair|client call|meet the parents|parents|magulang|ojt|new job|bagong trabaho|long test|magre-?report|magpe-?present|mag-?present|magpi-?pitch|magsa-?speech|driving test|start my new job)\b.{0,45}\b(tomorrow|bukas)\b", 4),
      TopicRule(r"\b(tomorrow|bukas)\b.{0,45}\b(defend\w*|interview|exam|exams|finals|test|defen[cs]e|presentation|present|presenting|pitch|recital|audition|speech|talumpati|magtatalumpati|board exam|boards|licensure|competition|kompetisyon|contest|pageant|first day|unang araw|big meeting|malaking meeting|recitation|oral|practical|capstone|job fair|client call|meet the parents|parents|magulang|ojt|new job|bagong trabaho|long test|magre-?report|magpe-?present|mag-?present|magpi-?pitch|magsa-?speech|driving test|start my new job)\b", 4),
      TopicRule(r"\b(big day|malaking araw|nervous about tomorrow|kinakabahan (ako )?sa bukas|first thing (in the morning|tomorrow))\b", 3),
      TopicRule(r"\b(interview|exam|presentation|defense)\b.{0,30}\b(in the morning|bukas ng umaga|sa umaga)\b", 3),
    ],
    'comparison': [
      TopicRule(r"\b(galing|successful|yaman|ganda ng buhay|asenso|swerte|narating)\b.{0,12}\b(nila|niya|ng iba|nilang lahat|ng mga \w+)\b.{0,30}\bako\b.{0,12}\b(wala|hindi|di|heto|eto|nandito|ganito|pa rin)\b|\b(they|they'?re|everyone'?s?|everybody'?s?)\b.{0,30}\b(successful|rich|ahead|married|winning|doing great)\b.{0,20}\b(i'?m|im|me|i am)\b.{0,12}\b(still|not|stuck|here|nothing|nowhere)\b", 3),
      TopicRule(r"\b(compar\w*|kumpara|ikumpara|i-?compare|ikinukumpara|kinukumpara)\b.{0,30}\b(myself|my life|sarili|buhay ko|life ko)\b|\b(myself|my life|sarili ko|buhay ko|life ko)\b.{0,30}\b(compar\w*|kumpara|ikumpara|i-?compare)\b", 4),
      TopicRule(r"\b(kanila|sila|scroll\w*|nag-?i-?scroll|instagram|ig|social media|posts|everyone|everybody|everyone's|other people|others|people my age|people younger|my friends|friends ko|friends|kaibigan|my classmates|classmates|kaklase|batch|batchmates|ka-?batch|kasing-?edad|ka-?age|peers|cousins?|pinsan|kasabayan|kasabay|ate ko|kuya ko|my sister|sister|younger brother|bunso|sa iba|ng iba|iba|lahat sila|lahat|barkada|high school|officemates|ex ko|my ex|mga kasama ko|mga bago)\b.{0,55}\b(barely|pasang-?awa|high grades|layo ko|behind|ahead|left behind|naiiwan|naiwan|napag-?iiwanan|nauuna|layo|malayo|further along|far ahead|except me|maliban sa akin|ako wala pa|ako hindi pa|ako hindi|ako nandito pa rin|ako dito pa rin|i'?m (still|nowhere|stuck|not|single)|i have nothing|ako (single|nag-?aaral|stuck|pasang-?awa|parang wala)|stuck (here|dito)|successful|matagumpay|narating|umasenso|have it together|figured out|ayos na|may direksyon|direction|winning|panalo|milestones|achievements|more than me|kaysa sa akin|kesa sa akin|than me|doing (so )?well|doing better|getting (promoted|married)|promoted|na-?promote|married|engaged|kasal|may asawa|own houses|sariling bahay|kotse|cars|earn more|sahod|graduated|graduate|nakapagtapos|traveling|nagbibiyahe|nagta-?travel|managers|good jobs|may trabaho na|everything)\b", 3),
      TopicRule(r"\b(barely|pasang-?awa|high grades|layo ko|behind|ahead|left behind|naiiwan|naiwan|napag-?iiwanan|nauuna|layo|malayo|further along|far ahead|except me|maliban sa akin|ako wala pa|ako hindi pa|ako hindi|ako nandito pa rin|ako dito pa rin|i'?m (still|nowhere|stuck|not|single)|i have nothing|ako (single|nag-?aaral|stuck|pasang-?awa|parang wala)|stuck (here|dito)|successful|matagumpay|narating|umasenso|have it together|figured out|ayos na|may direksyon|direction|winning|panalo|milestones|achievements|more than me|kaysa sa akin|kesa sa akin|than me|doing (so )?well|doing better|getting (promoted|married)|promoted|na-?promote|married|engaged|kasal|may asawa|own houses|sariling bahay|kotse|cars|earn more|sahod|graduated|graduate|nakapagtapos|traveling|nagbibiyahe|nagta-?travel|managers|good jobs|may trabaho na|everything)\b.{0,55}\b(kanila|sila|scroll\w*|nag-?i-?scroll|instagram|ig|social media|posts|everyone|everybody|everyone's|other people|others|people my age|people younger|my friends|friends ko|friends|kaibigan|my classmates|classmates|kaklase|batch|batchmates|ka-?batch|kasing-?edad|ka-?age|peers|cousins?|pinsan|kasabayan|kasabay|ate ko|kuya ko|my sister|sister|younger brother|bunso|sa iba|ng iba|iba|lahat sila|lahat|barkada|high school|officemates|ex ko|my ex|mga kasama ko|mga bago)\b", 3),
      TopicRule(r"\b(inggit|naiinggit|nainggit|jealous|envious)\b", 3),
      TopicRule(r"\b(feel|feeling|pakiramdam ko|feeling ko) (\w+ ){0,2}(left behind|behind|naiiwan|napag-?iiwanan|naiwan)\b", 3),
      TopicRule(r"\b(except me|maliban sa akin|ako lang ang walang)\b", 2),
    ],
    'lonely': [
      TopicRule(r"\b((don'?t|do not) know (anyone|anybody)|know nobody|wala akong (kilala|kakilala))\b", 3),
      TopicRule(r"\b(kahit may kasama|even when i'?m with (people|others|friends))\b", 3),
      TopicRule(r"\b(sana|i wish i had) (may )?(kasama|someone|kausap|kaibigan)\b", 3),
      TopicRule(r"\bnaiiwan (ako )?sa (barkada|group|tropa)\b", 3),
      TopicRule(r"\b(umalis (na )?(ang|yung) (kasama|roommate)|roommate moved out|kahit sino(ng)?)\b", 3),
      TopicRule(r"\b(lonely|loneliest|loneliness|isolated|nag-?iisa|nalulungkot mag-?isa)\b", 3),
      TopicRule(r"\b(alone|mag-?isa|by myself)\b", 2),
      TopicRule(r"\b(alone|mag-?isa|by myself|living alone)\b.{0,45}\b(lungkot|malungkot|sad|lagi|palagi|every|tuwing|always|buong araw|holidays|pasko|weekend|lately|these days|city|getting to me)\b", 2),
      TopicRule(r"\b(lungkot|malungkot|sad|lagi|palagi|every|tuwing|always|so|feel|feeling|pakiramdam ko|feeling ko|sobrang)\b.{0,25}\b(alone|mag-?isa|by myself)\b", 2),
      TopicRule(r"\b(no one|nobody|anyone|someone|walang|wala (talaga |man lang )?(akong)?)\b.{0,12}\b(to talk to|to call|to share|to hang out|to eat|makausap|mapagsabihan|mapagkuwentuhan|ma-?kwentuhan|kausap|mashare-?an|kasabay|kasama|kakilala|kaibigan|friends|kahit sino|know anyone|know nobody)\b", 3),
      TopicRule(r"\b(nobody|no one|walang)\b.{0,6}\b(ever )?(asks|checks|texts|messaged|remembers|invites|reaches|nagtatanong|kumukumusta|nangungumusta|nagme-?message|nagpaparamdam|nagre-?reach out|nakakaalala|nagche-?check|nauunang)\b", 3),
      TopicRule(r"\b(anyone messaged me|left out|forgotten|nakalimutan (na )?(nila )?ako|disconnected|cut off|stopped inviting|no one reaches back|reaching out|i have no one|have no one|wala akong kahit sino|no friends|walang kaibigan|wala (na )?akong (mga )?kaibigan|totoong kaibigan|malapit na kaibigan)\b", 3),
    ],
    'boss_coworker': [
      TopicRule(r"\b(boss|amo|manager|supervisor|team lead|tl|katrabaho|katrabahong|ka-?work|ka-?team|officemate|coworker|co-worker|colleague|kasamahan|workmate|kasama (ko )?sa (trabaho|opisina)|director)\b.{0,60}\b(scold\w*|yell\w*|shout\w*|humiliat\w*|embarrass\w*|micromanag\w*|criticiz\w*|criticism|talked down|talks? (down|over)|interrupt\w*|rude|unfair|blam\w*|credit|rumou?rs?|gossip\w*|undermin\w*|nitpick\w*|singled me out|picking on|ignored|angry|galit|mad at|argument|fight|snide|rejected|bad (review|eval)|made fun|dumped|annoying|can'?t stand|pinagalitan|napagalitan|pinagsabihan|sinigawan|sinisigawan|pinahiya|napahiya|minaliit|minamaliit|pinakikialaman|binatikos|inaangkin|inangkin|inagawan|kinukuha .{0,10}credit|sinisisi|sinisi|pinag-?initan|pinag-?iinitan|tsismis|chismis|chinichismis|nagkakalat|bastos|hindi patas|di patas|nagtalo|nag-?away|nagagalit|inis|naiinis|nakakainis|nakakabwisit|bwisit|toxic|pinagtawanan|sinisingitan|ipinasa sa akin|pinasa sa akin|pinapasa sa akin|(hindi|di) (ako )?pinansin|hindi .{0,12}pinapahalagahan|never .{0,5}appreciat\w*|sakit sa ulo|target)\b", 4),
      TopicRule(r"\b(scold\w*|yell\w*|shout\w*|humiliat\w*|embarrass\w*|micromanag\w*|criticiz\w*|criticism|talked down|talks? (down|over)|interrupt\w*|rude|unfair|blam\w*|credit|rumou?rs?|gossip\w*|undermin\w*|nitpick\w*|singled me out|picking on|ignored|angry|galit|mad at|argument|fight|snide|rejected|bad (review|eval)|made fun|dumped|annoying|can'?t stand|pinagalitan|napagalitan|pinagsabihan|sinigawan|sinisigawan|pinahiya|napahiya|minaliit|minamaliit|pinakikialaman|binatikos|inaangkin|inangkin|inagawan|kinukuha .{0,10}credit|sinisisi|sinisi|pinag-?initan|pinag-?iinitan|tsismis|chismis|chinichismis|nagkakalat|bastos|hindi patas|di patas|nagtalo|nag-?away|nagagalit|inis|naiinis|nakakainis|nakakabwisit|bwisit|toxic|pinagtawanan|sinisingitan|ipinasa sa akin|pinasa sa akin|pinapasa sa akin|(hindi|di) (ako )?pinansin|hindi .{0,12}pinapahalagahan|never .{0,5}appreciat\w*|sakit sa ulo|target)\b.{0,60}\b(boss|amo|manager|supervisor|team lead|tl|katrabaho|katrabahong|ka-?work|ka-?team|officemate|coworker|co-worker|colleague|kasamahan|workmate|kasama (ko )?sa (trabaho|opisina)|director)\b", 4),
    ],
    'small_win': [
      TopicRule(r"\b(finished the whole|whole project|(ahead of|before) the deadline|bago ang deadline|before the deadline)\b", 2),
      TopicRule(r"\b(said|sabi ng \w+ ko|sabi ng)\b.{0,30}\b(excellent|great job|napakahusay|ang galing|well done)\b|\b(praised|pinuri|na-?praise)\b", TopicRule.firstPerson3),
      TopicRule(r"\bnakuha ko (ang |yung )?(una|first|highest|scholarship|trabaho|job|kliyente|client)", 3),
      TopicRule(r"\bang ganda ng (presentation|performance|grade|score|resulta) ko\b", 2),
      TopicRule(r"\b(passed(?! by| away| on| out| last \w+)|pumasa|nakapasa|pasado|board passer|aced|na-?ace|na-?hire|hired|promoted|na-?promote|scholarship|dean'?s list(er)?|approved|naaprubahan|published|naipasa ko|nakapasok|pasok ako|accepted|tinanggap|natanggap (ako|ang application)|offered me|na-?offer-?an|inalok (nila )?ako)\b", TopicRule.firstPerson3),
      TopicRule(r"\b(got (the job|a (new |better )?job|my (first )?(license|paycheck|job)|full marks|the highest|my driver'?s license)|license na|lisensya|lisensyado|perfect (score|ako)|full marks|highest grade|first paycheck|unang sweldo|first salary|unang sahod|dream (school|univ\w*)|pangarap kong (paaralan|unibersidad)|paid off|bayad na|nakaipon|naka-?ipon|saved enough|closed my first|na-?close ko)\b", TopicRule.firstPerson3),
      TopicRule(r"\b(i won|we won|won the|nanalo (ako|kami)|ako ang nanalo)\b", 3),
      TopicRule(r"\b(finally|sa wakas)\b.{0,30}\b(finished|got|paid|submitted|cleaned|natapos|nalinis|may|bayad|na-?submit)\b", 3),
      TopicRule(r"\b(finished|natapos|nalinis|na-?submit|naipasa)\b.{0,25}\b(finally|sa wakas)\b", TopicRule.firstPerson3),
      TopicRule(r"\b(finished my first|natapos ko (na |rin )?(ang |yung )?(una|first|buong|thesis|course|kurso))", 3),
      TopicRule(r"\b(i did it|nagawa ko|kinaya ko|so proud|proud ako)\b", 2),
    ],
    // ── END GENERATED ──
  };
}