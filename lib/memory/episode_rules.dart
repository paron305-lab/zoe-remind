import 'dart:math' as math;

import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/stemmer.dart';

/// Z4a — buod ng usapan ng isang araw, gawa ng CODE (lahat ng phone, walang
/// Qwen). Pure — walang database → `flutter test test/memory/episode_rules_test.dart`.
///
///   Mga mensahe ng user noong Dec 1:
///     "pagod na ako sa trabaho"
///     "may exam ako sa Math bukas"
///     "nag-away kami ni mama kanina"
///   →
///     moods   tired:1
///     events  exam+ (paparating), fight
///     topics  trabaho, math, mama
///     EN  "Mood: tired. Events: exam (coming up), a fight. Talked about: trabaho, math, mama."
///     TL  "Mood: pagod. Nangyari: exam (paparating), nag-away. Pinag-usapan: trabaho, math, mama."
///
/// Mga hakbang:
///   1. [keep] — inaalis ang crisis (CrisisGuard) at mapanganib (HarmGuard)
///      na mensahe. Hindi sila kailanman napupunta sa episode.
///      KASAMA ang health / pera / legal (desisyon ni AC, Dec 2) — ang payo
///      tungkol dito ay script-only pa rin sa Zoe.
///   2. [moodsOf] — ToneDetector bawat mensahe → kabuuan bawat tono (max 2).
///   3. [eventsIn] — [eventPatterns] (EN / TL / Taglish): exam, interview,
///      away, pumasa, may pumanaw, may sakit, pera, legal… "bukas / tomorrow"
///      sa parehong mensahe → paparating pa (upcoming).
///   4. [topicsOf] — mga salitang paksa: ilang mensahe ang may salita (ugat),
///      +1 kapag kasunod ng "sa / ng / ni / kay / about / my…" o naka-Capital
///      sa gitna ng pangungusap (pangalan). Kailangan ≥ 2 puntos. Max 3.
///   5. [render] — English (para kay Qwen) at Tagalog (para sa user, Z4b).
class EpisodeRules {
  EpisodeRules._();

  /// Ilang mensahe ng user sa isang araw bago gumawa ng episode.
  static const minMessages = 3;

  static const maxMoods = 2;
  static const maxEvents = 3;
  static const maxTopics = 3;

  /// Pinakamahabang buod (letra).
  static const maxSummary = 200;

  // ───────────────────────── 1. Bantay ─────────────────────────

  /// Mga mensaheng puwedeng gamitin (walang crisis / HarmGuard, may laman).
  static List<String> keep(List<String> texts) => [
        for (final t in texts)
          if (t.trim().isNotEmpty && !CrisisGuard.matches(t) && HarmGuard.check(t) == null) t.trim(),
      ];

  // ───────────────────────── 2. Mood ─────────────────────────

  /// Kabuuan ng lakas bawat tono, pinakamalakas muna (max [maxMoods]).
  static List<EpisodeMood> moodsOf(List<String> texts) {
    final sum = <UserTone, int>{};
    for (final t in texts) {
      final r = ToneDetector.detect(t);
      if (r.tone == UserTone.neutral) continue;
      sum[r.tone] = (sum[r.tone] ?? 0) + math.max(1, r.strength);
    }
    final list = [for (final e in sum.entries) EpisodeMood(e.key, e.value)]
      // Pantay → mas mabigat muna (down bago happy).
      ..sort((a, b) {
        final c = b.score.compareTo(a.score);
        if (c != 0) return c;
        return _toneWeight(b.tone).compareTo(_toneWeight(a.tone));
      });
    return list.take(maxMoods).toList();
  }

  static int _toneWeight(UserTone t) => switch (t) {
        UserTone.sad => 6,
        UserTone.worried => 5,
        UserTone.stressed => 4,
        UserTone.upset => 3,
        UserTone.tired => 2,
        UserTone.happy => 1,
        UserTone.neutral => 0,
      };

  // ───────────────────────── 3. Events ─────────────────────────

  static RegExp _re(String src) => RegExp(src, caseSensitive: false);

  /// Mga nangyari. Nauuna ang mas mabigat (para sa [maxEvents]).
  /// Ang susi ([EpisodeEvent.key]) ang naka-save; ang label ay nasa [eventLabel].
  static final eventPatterns = <String, RegExp>{
    // May pumanaw. Hindi ang "namatay yung phone / battery / ilaw".
    'loss': _re(
      r'\bnamatay(?!\s+(?:na\s+)?(?:ang\s+|yung\s+|ung\s+)?(?:phone|cp|cellphone|selpon|battery|batt|ilaw'
      r'|kuryente|wifi|internet|net|makina|kotse|sasakyan|motor|laptop|pc|computer|tv|aircon|ref))\b'
      r'|\b(?:pumanaw|yumao|burol|lamay|libing|nakiramay)\b'
      r'|\bpassed\s+away\b|\b(?:died|funeral)\b',
    ),
    'passed': _re(
      r'\b(?:pumasa|nakapasa|nanalo|na-?hire|na-?promote|nag-?graduate|graduate\s+na)\b'
      r'|\bnatanggap\s+(?:na\s+)?ako\b'
      r'|\bpassed(?!\s+(?:away|on|by|out))\b|\bi\s+won\b|\bwe\s+won\b|\bgraduated\b'
      r'|\bgot\s+(?:hired|promoted|accepted|the\s+job|in)\b',
    ),
    'failed': _re(
      r'\b(?:hindi|di|hinde)\s+(?:ako\s+)?(?:pumasa|nakapasa|natanggap)\b'
      r'|\b(?:bumagsak|bagsak|na-?reject|natalo)\b'
      r"|\b(?:failed|flunked|rejected)\b|\bdidn'?t\s+(?:pass|get\s+(?:in|the\s+job|hired))\b",
    ),
    'breakup': _re(
      r'\b(?:nag-?break|naghiwalay|hiwalay\s+na|break\s*up\s+na)\b'
      r'|\b(?:broke\s+up|breakup|break\s+up)\b',
    ),
    'fight': _re(
      r'\b(?:nag-?away|away\s+kami|nagtalo|nagkatampuhan|tampuhan|nagtampo)\b'
      r'|\b(?:had\s+a\s+fight|got\s+into\s+a\s+fight|fought\s+with|argued\s+with|argument\s+with)\b',
    ),
    'sick': _re(
      r'\b(?:may\s+sakit|nagkasakit|lagnat|nilalagnat|trangkaso|ubo|inuubo|sipon|sinisipon'
      r'|ospital|hospital|sick|fever|flu|headache|migraine|check-?up|doctor|doktor)\b'
      r'|\bmasakit\s+(?:ang\s+|yung\s+|ung\s+)?(?:ulo|tiyan|tyan|ngipin|likod|katawan|lalamunan|dibdib)\b',
    ),
    'money': _re(
      r'\b(?:utang|inutang|umutang|debt|loan|bayarin|bills?|gipit|sweldo|sahod|payday|budget)\b'
      r'|\bwalang\s+pera\b|\bbroke\s+(?:na|ako|ko)\b|\bkulang\s+(?:ang\s+|yung\s+)?pera\b',
    ),
    'legal': _re(
      r'\b(?:kinasuhan|kakasuhan|kasuhan|demanda|idinemanda|idedemanda|abogado|abugado|lawyer'
      r'|court|korte|hearing|pulis|police|notaryo|notary|contract|kontrata)\b'
      r'|\bmay\s+kaso\b',
    ),
    'exam': _re(
      r'\b(?:exams?|quiz(?:zes)?|long\s+test|pagsusulit|midterms?|finals|prelims?)\b',
    ),
    'interview': _re(r'\b(?:interviews?|panayam)\b'),
    'presentation': _re(
      r'\b(?:presentation|defense|mag-?report|reporting|recital|pitch)\b',
    ),
    'deadline': _re(r'\b(?:deadlines?|submission|pasahan)\b'),
    'meeting': _re(r'\b(?:meetings?|miting)\b'),
    'birthday': _re(r'\b(?:birthday|bday|b-day|kaarawan|bertdey)\b'),
    'travel': _re(
      r'\b(?:biyahe|byahe|bumiyahe|bibiyahe|travel|flight|bakasyon|vacation|outing)\b'
      r'|\btrip(?!\s+(?:ko|mo|niya|nya|lang|na\s+trip))\b|\buuwi\s+(?:ako\s+)?sa\s+probinsya\b',
    ),
    'move': _re(
      r'\b(?:lilipat|lumipat|lumilipat)\b|\blipat\s+(?:ng\s+)?bahay\b'
      r'|\b(?:moving\s+(?:out|in|to)|move\s+(?:out|in)|moved\s+(?:out|in|to))\b',
    ),
    'occasion': _re(
      r'\b(?:party|handaan|kasal|wedding|reunion|despedida|binyag|christening|anniversary|monthsary)\b'
      r'|\bdate\s+(?:namin|night|ko)\b',
    ),
  };

  /// Mabibigat — mataas na importance, at nauuna sa listahan.
  static const heavyEvents = {'loss', 'passed', 'failed', 'breakup', 'fight', 'sick'};

  /// Mga event na puwedeng "paparating" (may "bukas" sa mensahe).
  static const _canBeUpcoming = {
    'exam', 'interview', 'presentation', 'deadline', 'meeting', 'birthday', 'travel', 'move',
    'occasion', 'legal', 'money', 'sick',
  };

  static final _future = _re(
    r'\b(?:bukas|tomorrow|mamaya|mamayang|later|tonight|mamayang\s+gabi|upcoming|sa\s+susunod'
    r'|next\s+(?:week|month|monday|tuesday|wednesday|thursday|friday|saturday|sunday)'
    r'|sa\s+(?:lunes|martes|miyerkules|huwebes|biyernes|sabado|linggo)'
    r'|this\s+(?:weekend|monday|tuesday|wednesday|thursday|friday|saturday|sunday)'
    r'|on\s+(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday)'
    r"|(?:will|gonna|going\s+to)\s+have|i'?ll\s+have|magkakaroon|may\s+\w+\s+ako\s+(?:bukas|mamaya))\b",
  );

  /// Mga event sa isang mensahe (walang ulit).
  static List<EpisodeEvent> eventsIn(String text) {
    final t = ToneDetector.normalize(text);
    final found = <String>[];
    for (final e in eventPatterns.entries) {
      if (e.value.hasMatch(t)) found.add(e.key);
    }
    // "hindi ako pumasa" → failed lang, hindi passed.
    if (found.contains('failed')) found.remove('passed');
    // "passed away" → loss lang.
    if (found.contains('loss')) found.remove('passed');
    final soon = _future.hasMatch(t);
    return [
      for (final k in found) EpisodeEvent(k, upcoming: soon && _canBeUpcoming.contains(k)),
    ];
  }

  /// Lahat ng event sa araw. Paparating lang kapag paparating sa LAHAT ng
  /// mensaheng bumanggit. Mabibigat muna, tapos ayon sa unang banggit.
  static List<EpisodeEvent> eventsOf(List<String> texts) {
    final order = <String>[];
    final upcoming = <String, bool>{};
    for (final t in texts) {
      for (final e in eventsIn(t)) {
        if (!upcoming.containsKey(e.key)) order.add(e.key);
        upcoming[e.key] = (upcoming[e.key] ?? true) && e.upcoming;
      }
    }
    final heavy = order.where(heavyEvents.contains);
    final rest = order.where((k) => !heavyEvents.contains(k));
    return [
      for (final k in [...heavy, ...rest].take(maxEvents)) EpisodeEvent(k, upcoming: upcoming[k]!),
    ];
  }

  // ───────────────────────── 4. Topics ─────────────────────────

  /// Mga salitang hindi paksa (bukod sa QueryTerms.stopWords).
  static const chatStopWords = {
    // Tagalog / Taglish
    'hindi', 'hinde', 'oo', 'opo', 'sige', 'salamat', 'haha', 'hahaha', 'hehe', 'talaga',
    'talagang', 'grabe', 'sobra', 'sobrang', 'super', 'parang', 'ganun', 'ganon', 'ganito',
    'ganyan', 'tapos', 'saka', 'pero', 'kaya', 'dahil', 'kung', 'kapag', 'pag', 'sana',
    'gusto', 'ayaw', 'ayoko', 'kailangan', 'dapat', 'baka', 'siguro', 'pwedeng', 'lahat',
    'walang', 'marami', 'madami', 'konti', 'isa', 'dalawa', 'ikaw', 'kami', 'tayo', 'sila',
    'siya', 'sya', 'niya', 'nya', 'nila', 'natin', 'namin', 'atin', 'amin', 'iyo', 'sayo',
    'sakin', 'ngayon', 'kahapon', 'bukas', 'mamaya', 'mamayang', 'kanina', 'araw', 'gabi',
    'umaga', 'hapon', 'tanghali', 'oras', 'linggo', 'buwan', 'taon', 'lagi', 'palagi',
    'minsan', 'muna', 'nalang', 'nlang', 'lng', 'nmn', 'nman', 'yon', 'eto', 'dun', 'jan',
    'diyan', 'paano', 'bakit', 'alin', 'ilan', 'magkano', 'gaano', 'nako', 'naku', 'hay',
    'hays', 'huhu', 'uy', 'oy', 'hmm', 'medyo', 'gaya', 'tulad', 'katulad', 'wag', 'huwag',
    'pang', 'pong', 'nito', 'niyan', 'dati', 'muli', 'gawin', 'ginawa', 'gagawin', 'ginagawa',
    'sabi', 'nasabi', 'tanong', 'sagot', 'nag', 'mag', 'ka', 'kc', 'yata', 'ata',
    'agad', 'ngayong', 'kahit', 'lalo', 'mas', 'pinaka', 'ulit', 'oki', 'okey',
    'kayo', 'nyo', 'ninyo', 'inyo', 'mismo', 'buong', 'bawat', 'iba', 'ibang',
    'dami', 'daming', 'nakakastress', 'nakakapagod', 'nakakainis', 'nakakaiyak', 'nakakatuwa',
    'nakakatakot', 'nakakakaba', 'tapusin', 'matapos', 'natapos', 'bago',
    // Z4c: mga tanong kay Zoe tungkol sa usapan ("ano pinag-usapan natin?") — hindi paksa.
    'pinagusapan', 'napagusapan', 'pinag', 'napag', 'usapan', 'kwento', 'kuwento', 'kwentuhan',
    'pinagkwentuhan', 'nagkwentuhan', 'chat', 'recap', 'summary', 'naalala', 'naaalala',
    'natatandaan', 'remember',
    // English
    'okay', 'ok', 'sure', 'yes', 'yeah', 'yep', 'nope', 'thanks', 'thank', 'ty', 'pls',
    'just', 'really', 'very', 'so', 'too', 'also', 'but', 'because', 'then', 'now', 'today',
    'tomorrow', 'yesterday', 'later', 'tonight', 'morning', 'night', 'day', 'week', 'time',
    'get', 'got', 'go', 'going', 'went', 'want', 'need', 'like', 'feel', 'feeling', 'think',
    'make', 'made', 'doing', 'done', 'will', 'would', 'should', 'been', 'being', 'am', 'im',
    'its', 'dont', 'didnt', 'cant', 'not', 'all', 'some', 'any', 'more', 'much', 'many',
    'lot', 'lots', 'one', 'two', 'thing', 'things', 'something', 'nothing', 'everything',
    'see', 'say', 'said', 'let', 'lets', 'talk', 'talked', 'how', 'why', 'which', 'they',
    'them', 'their', 'she', 'her', 'his', 'him', 'our', 'we', 'us', 'from', 'at', 'by',
    'up', 'out', 'if', 'than', 'well', 'still', 'even', 'only', 'again', 'here', 'there',
    'lol', 'omg', 'idk', 'btw', 'yay', 'yey',
    // Utos sa app (hindi paksa ng usapan)
    'remind', 'reminder', 'reminders', 'paalala', 'ipaalala', 'paalalahanan', 'paremind',
    'alarm', 'task', 'tasks', 'gisingin', 'gising', 'add', 'delete', 'burahin', 'buksan',
  };

  /// Salitang bago ng pangngalan ("sa Math", "ni mama", "about thesis").
  static const _markers = {
    'sa', 'ng', 'ni', 'kay', 'si', 'sina', 'kina', 'yung', 'ung', 'ang', 'mga', 'about',
    'my', 'with', 'the', 'para',
  };

  static final _rawSplit = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static final _digits = RegExp(r'^\d+$');

  /// Mga paksa ng araw (max [maxTopics]). [exclude] = mga salitang nasa
  /// event / tono na (hindi na uulitin bilang paksa).
  static List<String> topicsOf(List<String> texts, {Set<String> exclude = const {}}) {
    final score = <String, int>{};
    final shown = <String, String>{};
    final firstSeen = <String, int>{};
    var order = 0;

    for (final text in texts) {
      final raw = text.split(_rawSplit).where((w) => w.isNotEmpty).toList();
      final seenHere = <String>{};
      for (var i = 0; i < raw.length; i++) {
        final word = QueryTerms.fold(raw[i].toLowerCase());
        if (!_usable(word, exclude)) continue;
        final key = Stemmer.stem(word);
        if (exclude.contains(key)) continue;
        shown.putIfAbsent(key, () => word);
        firstSeen.putIfAbsent(key, () => order++);
        var pts = 0;
        if (seenHere.add(key)) pts++; // isang beses bawat mensahe
        final prev = i > 0 ? QueryTerms.fold(raw[i - 1].toLowerCase()) : '';
        if (_markers.contains(prev)) pts++;
        // Pangalan: naka-Capital at hindi unang salita ("kami ni Bea").
        final first = raw[i].characters0;
        if (i > 0 && first != first.toLowerCase()) pts++;
        score[key] = (score[key] ?? 0) + pts;
      }
    }

    final keys = score.keys.where((k) => score[k]! >= 2).toList()
      ..sort((a, b) {
        final c = score[b]!.compareTo(score[a]!);
        if (c != 0) return c;
        final l = shown[b]!.length.compareTo(shown[a]!.length);
        if (l != 0) return l;
        return firstSeen[a]!.compareTo(firstSeen[b]!);
      });
    return [for (final k in keys.take(maxTopics)) shown[k]!];
  }

  static bool _usable(String w, Set<String> exclude) =>
      w.length >= 3 &&
      !_digits.hasMatch(w) &&
      !QueryTerms.stopWords.contains(w) &&
      !chatStopWords.contains(w) &&
      !exclude.contains(w) &&
      !Stemmer.isBareAffix(w);

  /// Mga salitang tumama sa event / tono → hindi na paksa.
  static Set<String> _covered(List<String> texts) {
    final out = <String>{};
    void addWords(String s) {
      for (final w in QueryTerms.tokens(s)) {
        out
          ..add(w)
          ..add(Stemmer.stem(w));
      }
    }

    for (final t in texts) {
      final n = ToneDetector.normalize(t);
      for (final re in eventPatterns.values) {
        for (final m in re.allMatches(n)) {
          addWords(m[0]!);
        }
      }
      for (final w in ToneDetector.detect(t).matched) {
        addWords(w);
      }
    }
    return out;
  }

  // ───────────────────────── Buo ─────────────────────────

  /// Buod ng isang araw mula sa mga mensahe ng user.
  static EpisodeDraft build(String day, List<String> userTexts) {
    final kept = keep(userTexts);
    final moods = moodsOf(kept);
    final events = eventsOf(kept);
    final topics = topicsOf(kept, exclude: _covered(kept));
    return EpisodeDraft(
      day: day,
      moods: moods,
      events: events,
      topics: topics,
      kept: kept.length,
      dropped: userTexts.where((t) => t.trim().isNotEmpty).length - kept.length,
    );
  }

  // ───────────────────────── 5. Render ─────────────────────────

  static String toneLabel(UserTone t, {required bool tagalog}) => switch (t) {
        UserTone.happy => tagalog ? 'masaya' : 'happy',
        UserTone.tired => tagalog ? 'pagod' : 'tired',
        UserTone.stressed => 'stressed',
        UserTone.sad => tagalog ? 'malungkot' : 'sad',
        UserTone.upset => tagalog ? 'inis' : 'upset',
        UserTone.worried => tagalog ? 'kinakabahan' : 'worried',
        UserTone.neutral => 'okay',
      };

  static String eventLabel(EpisodeEvent e, {required bool tagalog}) {
    final base = switch (e.key) {
      'loss' => tagalog ? 'may pumanaw' : 'someone passed away',
      'passed' => tagalog ? 'magandang balita (pumasa / nanalo)' : 'good news (passed / won)',
      'failed' => tagalog ? 'hindi pumasa / na-reject' : 'did not pass / rejected',
      'breakup' => tagalog ? 'hiwalayan' : 'a breakup',
      'fight' => tagalog ? 'nag-away' : 'a fight',
      'sick' => tagalog ? 'may sakit' : 'feeling sick',
      'money' => tagalog ? 'usaping pera' : 'money matters',
      'legal' => tagalog ? 'usaping legal' : 'a legal matter',
      'exam' => 'exam',
      'interview' => 'interview',
      'presentation' => 'presentation',
      'deadline' => 'deadline',
      'meeting' => 'meeting',
      'birthday' => 'birthday',
      'travel' => tagalog ? 'biyahe' : 'a trip',
      'move' => tagalog ? 'paglipat' : 'moving',
      'occasion' => tagalog ? 'okasyon' : 'an occasion',
      _ => e.key,
    };
    if (!e.upcoming) return base;
    return tagalog ? '$base (paparating)' : '$base (coming up)';
  }

  /// "Mood: tired. Events: exam (coming up). Talked about: math, mama."
  /// Walang laman → ''.
  static String render({
    required List<EpisodeMood> moods,
    required List<EpisodeEvent> events,
    required List<String> topics,
    required bool tagalog,
  }) {
    final parts = <String>[
      if (moods.isNotEmpty) 'Mood: ${moods.map((m) => toneLabel(m.tone, tagalog: tagalog)).join(' + ')}.',
      if (events.isNotEmpty)
        '${tagalog ? 'Nangyari' : 'Events'}: ${events.map((e) => eventLabel(e, tagalog: tagalog)).join(', ')}.',
      if (topics.isNotEmpty) '${tagalog ? 'Pinag-usapan' : 'Talked about'}: ${topics.join(', ')}.',
    ];
    var s = parts.join(' ');
    if (s.length > maxSummary) s = '${s.substring(0, maxSummary - 1).trimRight()}…';
    return s;
  }

  /// Buod ng isang naka-save na episode sa wika ng user.
  static String describe(Episode e, {required bool tagalog}) =>
      render(moods: e.moods, events: e.events, topics: e.topics, tagalog: tagalog);
}

/// Resulta ng [EpisodeRules.build] (hindi pa naka-save).
class EpisodeDraft {
  const EpisodeDraft({
    required this.day,
    required this.moods,
    required this.events,
    required this.topics,
    required this.kept,
    required this.dropped,
  });

  final String day;
  final List<EpisodeMood> moods;
  final List<EpisodeEvent> events;
  final List<String> topics;

  /// Ilang mensahe ang ginamit.
  final int kept;

  /// Ilang mensahe ang inalis (crisis / HarmGuard).
  final int dropped;

  bool get isEmpty => moods.isEmpty && events.isEmpty && topics.isEmpty;

  /// 3 = may mabigat na event o malakas na down na mood · 2 = karaniwan.
  int get importance {
    if (events.any((e) => EpisodeRules.heavyEvents.contains(e.key))) return 3;
    if (moods.isNotEmpty && moods.first.tone.isDown && moods.first.score >= 3) return 3;
    return 2;
  }

  String get summaryEn =>
      EpisodeRules.render(moods: moods, events: events, topics: topics, tagalog: false);

  String get summaryTl =>
      EpisodeRules.render(moods: moods, events: events, topics: topics, tagalog: true);

  /// Ang ise-save. [msgCount] = LAHAT ng mensahe ng user sa araw (kasama ang
  /// inalis), para malaman kung nagbago.
  Episode toEpisode({required int msgCount, bool checkedIn = false}) => Episode(
        day: day,
        summary: isEmpty ? '' : summaryEn,
        moods: moods,
        events: events,
        topics: topics,
        msgCount: msgCount,
        importance: importance,
        checkedIn: checkedIn,
      );
}

extension on String {
  /// Unang letra (o '' kapag walang laman).
  String get characters0 => isEmpty ? '' : this[0];
}