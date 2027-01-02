import 'dart:math' as math;
import 'dart:typed_data';

import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_shorthand.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/stemmer.dart';

/// Isang salita ng tanong + mga kapareho (eksakto, ugat, synonym). Tumatama ang
/// grupo kapag tumama ang KAHIT ISA. "=x" = eksakto; iba = prefix kapag 4+ letra.
class KnowledgeTerm {
  const KnowledgeTerm(this.word, this.alts);
  final String word;
  final List<String> alts;

  @override
  String toString() => alts.length == 1 ? word : '$word(${alts.skip(1).join('|')})';
}

/// Ang hahanapin sa entries_fts + kung aling phrase ang galing sa aling grupo
/// (para mabasa ang matchinfo).
class KnowledgeQuery {
  KnowledgeQuery._(this.terms, this.type, this.match, this.phraseGroup);

  final List<KnowledgeTerm> terms;
  final String? type;

  /// FTS4 MATCH: `photosynthesis* OR halaman* OR =ugat…` (lahat OR).
  final String match;

  /// phrase index (kaliwa → kanan sa [match]) → index ng grupo sa [terms].
  final List<int> phraseGroup;

  bool get isEmpty => terms.isEmpty;

  @override
  String toString() => 'KnowledgeQuery($terms, type: $type)';
}

/// Iskor ng isang row (mula sa matchinfo).
class KnowledgeScore {
  const KnowledgeScore(this.score, this.coverage, this.matched, this.groups, [this.strong = 0]);
  final double score;
  final double coverage;

  /// Coverage sa q + k lang (tanong / keywords), hindi sa ugat o sagot.
  final double strong;
  final int matched;
  final int groups;
}

/// H6b — Paghahanap sa Zoe Knowledge (PURE: walang database dito).
///
///   1. [build]: mga salita ng tanong (walang stopword) → grupo: salita
///      (prefix kapag 4+ letra) + ugat (Stemmer, eksakto) + synonym (EN ↔ TL).
///   2. Ang KnowledgeRepo ang nagpapatakbo ng MATCH at kumukuha ng
///      `matchinfo(entries_fts, 'pcnalx')` bawat row.
///   3. [score]: BM25 bawat grupo (pinakamataas na phrase), may bigat bawat column
///      (q = tanong 1.0 · k = keywords 0.9 · s = ugat 0.7 · a = sagot 0.35) +
///      bonus kapag tugma ang type ("sino" → who). Coverage = bahagi ng mga
///      salita (may bigat ng idf) na tumama.
///   4. [rank] = iskor × coverage² × (1 + bonus ng type).
///   5. [isSure]: coverage ≥ [minCoverage], ranggo ≥ [minScore], at malinaw
///      na lamang sa pangalawa ([clearWinner]) → ipapakita bilang sagot.
///   6. H6+0: ang entry na may KAPAREHONG tanong ([sameQuestion]) ang laging una.
class KnowledgeSearch {
  KnowledgeSearch._();

  /// Pinakamaraming salitang hinahanap.
  static const maxTerms = 8;

  /// Bigat ng column: q, k, s, a (kapareho ng build_knowledge_db.py).
  static const columnWeights = [1.0, 0.9, 0.7, 0.35];
  static const columns = 4;

  static const k1 = 1.2;
  static const b = 0.75;

  /// Tugma ang type ng tanong at ng entry → iskor × (1 + [typeBonus]).
  static const typeBonus = 0.3;

  /// "what" ↔ "define", "how" ↔ "why", "when" ↔ "timeline" (magkalapit).
  static const nearTypeBonus = 0.12;

  /// Ranggo = iskor × coverage^[coverageExp] — mas mahalaga na tumama ang
  /// LAHAT ng salita kaysa isang salitang madalas lumabas.
  static const coverageExp = 2.0;

  /// Para maging "sure" (ipakita bilang sagot).
  static const minCoverage = 0.6;
  static const minScore = 6.0;

  /// Kailangang lamang ang una sa pangalawa nang ×[sureMargin] — o mas
  /// buo ang coverage nito — para maging "sure".
  static const sureMargin = 1.15;

  /// Salitang wala sa buong db (hal. "megamall", "gilas") — mabigat sa
  /// coverage: hindi natin alam ang paksa, kaya hindi "sure".
  static const oovWeight = 3.0;

  /// Bahagi ng salita na dapat nasa tanong/keywords ng entry para "sure".
  static const minStrong = 0.5;

  /// EN ↔ TL na madalas maghalo sa Taglish ("capital ng Japan", "ano ang heart").
  static const _synonyms = <List<String>>[
    ['bansa', 'country', 'nation'],
    ['kabisera', 'capital'],
    ['lungsod', 'siyudad', 'city'],
    ['lalawigan', 'probinsya', 'probinsiya', 'province'],
    ['rehiyon', 'region'],
    ['bulkan', 'volcano'],
    ['lindol', 'earthquake'],
    ['bagyo', 'typhoon', 'cyclone'],
    ['bundok', 'mountain', 'mount'],
    ['ilog', 'river'],
    ['lawa', 'lake'],
    ['dagat', 'karagatan', 'sea', 'ocean'],
    ['pulo', 'isla', 'island', 'islands'],
    ['pera', 'money'],
    ['utang', 'debt', 'loan'],
    ['buwis', 'tax', 'taxes'],
    ['sahod', 'sweldo', 'salary', 'wage', 'pay'],
    ['ipon', 'savings', 'save', 'saving'],
    ['presyo', 'price', 'prices'],
    ['puso', 'heart'],
    ['dugo', 'blood'],
    ['buto', 'bone', 'bones'],
    ['utak', 'brain'],
    ['baga', 'lungs', 'lung'],
    ['halaman', 'plant', 'plants'],
    ['hayop', 'animal', 'animals'],
    ['selula', 'cell', 'cells'],
    ['tubig', 'water'],
    ['hangin', 'air', 'wind'],
    ['apoy', 'fire'],
    ['init', 'heat'],
    ['liwanag', 'ilaw', 'light'],
    ['tunog', 'sound'],
    ['bilis', 'speed'],
    ['lakas', 'puwersa', 'pwersa', 'force'],
    ['enerhiya', 'energy'],
    ['planeta', 'planet', 'planets'],
    ['bituin', 'star', 'stars'],
    ['buwan', 'moon'],
    ['mundo', 'daigdig', 'earth', 'world'],
    ['bayani', 'hero', 'heroes'],
    ['digmaan', 'gera', 'war'],
    ['kalayaan', 'independence', 'freedom'],
    ['rebolusyon', 'himagsikan', 'revolution'],
    ['pangulo', 'presidente', 'president'],
    ['batas', 'law', 'laws'],
    ['karapatan', 'right', 'rights'],
    ['saligang', 'konstitusyon', 'constitution'],
    ['sukat', 'area'],
    ['bilog', 'circle'],
    ['tatsulok', 'triangle'],
    ['parisukat', 'square'],
    ['parihaba', 'rectangle'],
    ['dami', 'volume'],
    ['bahagdan', 'porsiyento', 'porsyento', 'percent', 'percentage'],
    ['praksyon', 'fraction', 'fractions'],
    ['salita', 'word', 'words'],
    ['pangungusap', 'sentence'],
    ['pandiwa', 'verb', 'verbs'],
    ['pangngalan', 'noun', 'nouns'],
    ['panguri', 'adjective'],
    ['kastila', 'espanyol', 'espanya', 'spain', 'spanish', 'spaniards'],
    ['amerikano', 'amerika', 'america', 'american', 'americans'],
    ['hapon', 'japan', 'japanese'],
    ['tao', 'people', 'population', 'populasyon'],
    ['una', 'unang', 'first'],
    ['dumating', 'arrived', 'arrival'],
    ['namatay', 'died', 'death'],
    ['ipinanganak', 'born', 'birth', 'birthday', 'kapanganakan'],
    ['pinakamataas', 'highest', 'tallest'],
    ['pinakamalaki', 'pinakamalaking', 'largest', 'biggest'],
    ['pinakamaliit', 'smallest'],
    ['pinakamahaba', 'pinakamahabang', 'longest'],
    ['pinakamaraming', 'most', 'populous'],
    ['watawat', 'bandila', 'flag'],
    ['pagkain', 'food'],
    ['katawan', 'body'],
    ['araw', 'sun'],
    ['ulan', 'rain'],
    ['nobela', 'novel'],
    ['wika', 'language'],
    ['sakit', 'disease', 'illness'],
    ['lagnat', 'fever'],
    ['kuryente', 'electricity', 'electric'],
    // chat-1
    ['pumutok', 'sumabog', 'pagputok', 'pagsabog', 'erupt', 'erupted', 'eruption'],
    ['wwii', 'ii', 'ww2'],
    ['wwi', 'ww1'],
  ];

  static final Map<String, List<String>> _synIndex = () {
    final m = <String, List<String>>{};
    for (final g in _synonyms) {
      for (final w in g) {
        m[QueryTerms.fold(w)] = g.map(QueryTerms.fold).toList();
      }
    }
    return m;
  }();

  /// Ang hahanapin para sa [ask].
  static KnowledgeQuery build(KnowledgeAsk ask) => buildTerms(ask.terms, type: ask.type);

  /// Mula sa mga salita ([KnowledgeAsk.terms]).
  static KnowledgeQuery buildTerms(List<String> words, {String? type}) {
    final terms = <KnowledgeTerm>[];
    final seenStem = <String>{};
    for (final w in words) {
      final t = QueryTerms.fold(w);
      if (t.isEmpty || Stemmer.isBareAffix(t)) continue;
      final stem = Stemmer.stem(t);
      if (!seenStem.add(stem)) continue;
      final alts = <String>[t];
      // H6+0: eksaktong salita > prefix. Sariling phrase ang "=daga" kaya sarili
      // rin ang idf nito — mas mataas kaysa "daga*" (na tumatama rin sa "dagat").
      if (t.length >= QueryTerms.prefixMin) alts.add('=$t');
      if (stem != t) alts.add('=$stem');
      final syn = _synIndex[t] ?? _synIndex[stem];
      if (syn != null) {
        for (final s in syn) {
          // Eksakto ang synonym (hindi prefix): "cell" ≠ "cellular".
          if (s != t && s != stem && !alts.contains('=$s')) alts.add('=$s');
        }
      }
      terms.add(KnowledgeTerm(t, alts));
      if (terms.length == maxTerms) break;
    }
    final parts = <String>[];
    final phraseGroup = <int>[];
    for (var i = 0; i < terms.length; i++) {
      for (final a in terms[i].alts) {
        parts.add(_fts(a));
        phraseGroup.add(i);
      }
    }
    return KnowledgeQuery._(terms, type, parts.join(' OR '), phraseGroup);
  }

  /// "=kain" → `kain` (eksakto) · "photo" (4+) → `photo*` · "ph" → `ph`.
  static String _fts(String alt) {
    if (alt.startsWith('=')) return alt.substring(1);
    return alt.length >= QueryTerms.prefixMin ? '$alt*' : alt;
  }

  /// Iskor mula sa `matchinfo(entries_fts, 'pcnalx')` (uint32, host order).
  static KnowledgeScore score(Uint8List blob, KnowledgeQuery q) {
    final data = ByteData.sublistView(blob);
    int at(int i) => data.getUint32(i * 4, Endian.host);
    final p = at(0);
    final c = at(1);
    final n = at(2).toDouble();
    final avg = [for (var j = 0; j < c; j++) at(3 + j).toDouble()];
    final len = [for (var j = 0; j < c; j++) at(3 + c + j).toDouble()];
    final xBase = 3 + 2 * c;
    final groups = q.terms.length;
    final best = List<double>.filled(groups, 0);
    final gidf = List<double>.filled(groups, 0);
    final known = List<bool>.filled(groups, false);
    final strongHit = List<bool>.filled(groups, false);
    for (var ph = 0; ph < p && ph < q.phraseGroup.length; ph++) {
      final g = q.phraseGroup[ph];
      var sum = 0.0;
      for (var col = 0; col < c && col < columnWeights.length; col++) {
        final o = xBase + 3 * (ph * c + col);
        final tf = at(o).toDouble();
        final df = at(o + 2).toDouble();
        if (df > 0) {
          known[g] = true;
          final idf = math.log(1 + (n - df + 0.5) / (df + 0.5));
          if (idf > gidf[g]) gidf[g] = idf;
          if (tf > 0) {
            if (col <= 1) strongHit[g] = true;
            final a = avg[col] <= 0 ? 1.0 : avg[col];
            final norm = tf * (k1 + 1) / (tf + k1 * (1 - b + b * len[col] / a));
            sum += columnWeights[col] * idf * norm;
          }
        }
      }
      if (sum > best[g]) best[g] = sum;
    }
    var score = 0.0;
    var matched = 0;
    var wAll = 0.0;
    var wHit = 0.0;
    var wStrong = 0.0;
    for (var g = 0; g < groups; g++) {
      final w = known[g] ? gidf[g].clamp(0.5, 4.0) : oovWeight;
      wAll += w;
      if (best[g] > 0) {
        matched++;
        score += best[g];
        wHit += w;
        if (strongHit[g]) wStrong += w;
      }
    }
    if (wAll == 0) return KnowledgeScore(score, 0, matched, groups);
    return KnowledgeScore(score, wHit / wAll, matched, groups, wStrong / wAll);
  }

  /// Bonus ng type (sino → who, kailan → when…): 0, [nearTypeBonus] o [typeBonus].
  static double typeScore(String? askType, String itemType) {
    if (askType == null) return 0;
    if (askType == itemType) return typeBonus;
    const near = {'what': 'define', 'define': 'what', 'how': 'why', 'why': 'how', 'when': 'timeline', 'timeline': 'when'};
    if (near[askType] == itemType) return nearTypeBonus;
    return 0;
  }

  /// Panghuling ranggo ng isang row.
  static double rank(double score, double coverage, double typeBonusValue) =>
      score * math.pow(coverage, coverageExp) * (1 + typeBonusValue);

  // ── H6+4: entry na para lang sa isang wika ng programming o isang bansa ──
  static final _codeUid = RegExp(r'^te\d+\.(python|javascript|java|c_plus_plus|c_sharp|c|dart|flutter|numpy|pandas)_');
  static final _placeUid = RegExp(r'^(?:hi4\.emergency|li3\.drive|fi3\.bank)_(.+)\.what$');
  static const _codeAlias = {
    'python': ['python', 'py'],
    'javascript': ['javascript', 'js'],
    'c_plus_plus': ['c++', 'cpp', 'plus'],
    'c_sharp': ['c#', 'sharp'],
    'flutter': ['flutter', 'dart'],
    'dart': ['dart', 'flutter'],
    'pandas': ['pandas', 'python'],
    'numpy': ['numpy', 'np', 'python'],
  };
  static const _placeAlias = {
    'united_states': ['us', 'usa', 'america', 'amerika', 'states', 'u.s'],
    'united_kingdom': ['uk', 'england', 'britain', 'london', 'kingdom', 'u.k'],
    'united_arab_emirates': ['uae', 'dubai', 'emirates', 'abu'],
    'south_korea': ['korea', 'korean', 'seoul'],
    'saudi_arabia': ['saudi', 'ksa'],
    'new_zealand': ['nz', 'zealand'],
    'hong_kong': ['hk', 'hongkong', 'hong'],
    'czechia': ['czechia', 'czech'],
    'turkiye': ['turkiye', 'turkey', 'türkiye'],
    't_rkiye': ['turkiye', 'turkey', 'türkiye'],
    'netherlands': ['netherlands', 'holland', 'amsterdam'],
  };
  // H6+5: ang entry ng BOKABULARYO ("dense" = makapal, "ice" = yelo) ay para sa tanong tungkol
  // sa SALITA. "bakit lumulutang ang yelo?" ≠ "ano ang Tagalog ng ice?".
  static final _wordUid = RegExp(r'^la[6789]\.');
  static final _wordCue = RegExp(
    r'\b(?:mean|means|meant|meaning|define|definition|depinisyon|word|words|salita|say|translate|translation|isalin'
    r'|english|ingles|tagalog|filipino|ibig sabihin|kahulugan|kasingkahulugan|synonym|tawag|idioms?|idyoma|sawikain\w*|salawikain\w*|kasabihan|proverbs?|saying|bugtong|riddle|phrasal|phrase|aral)\b',
    caseSensitive: false,
  );
  static final _wordSplit = RegExp(r'[^\p{L}\p{N}+#.]+', unicode: true);

  /// Ranggo ng ganoong entry kapag HINDI nabanggit ang wika, bansa o salin; hindi rin ito "sure".
  static const unnamedFactor = 0.25;

  /// H6+5: BINANGGIT ang bansa ("emergency number sa dubai") → lamang sa pangkalahatang entry.
  static const namedFactor = 1.25;

  /// Ipinaparami sa ranggo ng entry [uid]: [unnamedFactor], [namedFactor] o 1.
  static double scopeFactor(String uid, String asked) =>
      (unnamedScope(uid, asked) ? unnamedFactor : (_placeUid.hasMatch(uid) ? namedFactor : 1)) *
      numberFactor(uid, asked);

  static final _smallNumber = RegExp(r'(?<![\d.,])\d{1,2}(?![\d.,%]|\s*%)');
  static final _topicNumber = RegExp(r'_(\d{1,2})(?=[._])');

  /// Polish 2: "world war 2" ≠ World War 1. Hindi salitang hinahanap ang maliit
  /// na numero, kaya dito tinitingnan: may numero ang tanong at ang paksa ng entry
  /// pero magkaiba → mababa; pareho → lamang.
  static double numberFactor(String uid, String asked) {
    final topic = _topicNumber.firstMatch(uid)?[1];
    if (topic == null) return 1;
    final said = {for (final m in _smallNumber.allMatches(asked)) m[0]!};
    if (said.isEmpty) return 1;
    return said.contains(topic) ? namedFactor : unnamedFactor;
  }

  static final _whatLead = RegExp(
    r"^(?:(?:please|paki|zoe|can you|could you)\s+)*(?:explain|define|describe|ipaliwanag(?: mo)?|i-?explain(?: mo)?|tell me about|teach me(?: about)?|turuan mo ako ng"
    r"|(?:ano|anu)(?: (?:ba|nga|po|naman|bang|ulit|uli))* (?:ang|yung|iyong)?|what(?:'s| is| are)(?: (?:an?|the))?)\s+",
    caseSensitive: false,
  );

  // "how does bluetooth work" / "paano gumagana ang bluetooth": ang kahulugan ang
  // sagot kapag walang sariling "how" ang db.
  static final _works = RegExp(r'^how (?:does|do) (?:(?:an?|the) )?(.{2,40}?) works?$|^paano (?:ba |nga )?gumagana (?:ba )?(?:ang|yung) (.{2,40}?)(?: natin)?$');

  /// Polish 2: "explain gravity" / "ano ba yung gravity" ay kapareho ng "what is
  /// gravity?" at "ano ang gravity?" para sa [exactIds].
  static List<String> plainForms(String query) {
    final q = query.trim();
    // chat-1: "world war 2" / "ww2" = "World War II" sa mga tanong ng db.
    if (KnowledgeShorthand.war(q) case final war?) {
      final roman = KnowledgeShorthand.nameWar(q, war);
      final digit = KnowledgeShorthand.nameWar(q, war.endsWith('ii') ? 'world war 2' : 'world war 1');
      return {roman, digit, ..._forms(roman), ..._forms(digit)}.toList();
    }
    return _forms(q);
  }

  // "what happened in 1986 in the philippines" → "…in the philippines in 1986".
  static final _yearFirst = RegExp(r'^(what happened|(?:ano|anong) (?:ang )?nangyari) (in|noong|nung) (\d{4}) ((?:in|sa) .+)$');
  static final _nangyari = RegExp(r'^(?:ano|anong) (?:ang )?nangyari (?:dito )?(sa .+?) (?:noong|nung) (?:taong )?(\d{4})$');
  // "when did pinatubo erupt", "kailan pumutok ang pinatubo", "when did X start".
  static final _whenDid = RegExp(r'^when did (?:the )?(.+?) (start|begin|happen|end|take place|occur|break out|finish)$');
  static final _kailan = RegExp(r'^kailan (?:ba )?(?:nagsimula|natapos|nangyari|naganap|nag-?umpisa) (?:ang |yung )(.+)$');
  static final _putok = RegExp(r'^kailan (?:ba )?(?:huling )?(?:pumutok|sumabog|nag-?erupt) (?:ang |yung )?(?:bulkan(?:g)? |mt\.? |mount |bundok )?(.+)$');

  static List<String> _forms(String q) {
    if (_yearFirst.firstMatch(q) case final y?) return ['${y[1]} ${y[4]} ${y[2]} ${y[3]}'];
    if (_nangyari.firstMatch(q) case final n?) return ['ano ang nangyari ${n[1]} noong ${n[2]}'];
    if (_whenDid.firstMatch(q) case final w?) return ['when was ${w[1]}', 'when did ${w[1]} start and end', 'when did ${w[1]} happen'];
    if (_putok.firstMatch(q) case final p?) return ['kailan sumabog ang ${p[1]}', 'kailan sumabog ang bulkang ${p[1]}', 'when did ${p[1]} erupt'];
    if (_kailan.firstMatch(q) case final k?) return ['kailan nagsimula at natapos ang ${k[1]}', 'kailan ang ${k[1]}', 'kailan nangyari ang ${k[1]}'];
    final works = _works.firstMatch(q);
    if (works != null) return ['what is ${works[1] ?? works[2]}', 'ano ang ${works[1] ?? works[2]}'];
    final m = _whatLead.firstMatch(q);
    if (m == null) return const [];
    final subject = q.substring(m.end).trim();
    if (subject.isEmpty || subject.split(' ').length > 5) return const [];
    // "ano ang protein" = "What are proteins?" (isahan / maramihan).
    final other = subject.endsWith('s') ? subject.substring(0, subject.length - 1) : '${subject}s';
    return ['what is $subject', 'ano ang $subject', if (subject.length > 3) 'what is $other'];
  }

  /// Pangalan lang ba ng wika ang natirang salita ("ano ang Tagalog ng give up?")?
  static bool onlyLanguageName(KnowledgeQuery q) =>
      q.terms.length == 1 && const {'tagalog', 'english', 'filipino', 'ingles'}.contains(q.terms.first.word);

  /// Para sa isang wika o bansa ba ang entry [uid] pero wala iyon sa [asked]?
  /// "paano gawing fahrenheit ang celsius" ≠ Python · "emergency number" ≠ emergency sa Japan.
  /// Ganoon din ang bokabularyo kapag hindi kahulugan / salin ang tinatanong.
  static bool unnamedScope(String uid, String asked) {
    if (_wordUid.hasMatch(uid)) return !_wordCue.hasMatch(asked);
    List<String>? need;
    if (_codeUid.firstMatch(uid) case final m?) {
      need = _codeAlias[m[1]] ?? [m[1]!];
    } else if (_placeUid.firstMatch(uid) case final m?) {
      final place = m[1]!.replaceFirst('the_', '');
      need = _placeAlias[place] ?? [for (final w in place.split('_')) if (w.length > 3) w];
    }
    if (need == null || need.isEmpty) return false;
    final words = {
      for (final w in asked.toLowerCase().split(_wordSplit)) w.replaceAll(RegExp(r'^\.+|\.+$'), ''),
    };
    return !need.any(words.contains);
  }

  /// Isang salita lang ang tanong → mas mataas na ranggo ang kailangan
  /// ("ano ang selula" oo; "kailan gamit" hindi).
  static const singleTermFactor = 2.0;

  /// Sapat ba ang [rank] + [coverage] para ipakita (bago tingnan ang lamang).
  /// Mahigpit na tanong (personal / opinyon / paksang walang tanong na
  /// salita): lahat ng salita dapat tumama, at sa tanong/keywords mismo.
  static const strictCoverage = 0.75;

  /// Isang salita lang → dapat nasa tanong/keywords mismo ito.
  /// [strict] (paksa / opinyon): ≥ 2 salita, halos lahat tumama.
  /// [personal] (notes muna): pati keywords/tanong ng entry, halos lahat.
  static bool isSure(
    double rank,
    double coverage, {
    int groups = 2,
    double strong = 1,
    bool strict = false,
    bool personal = false,
  }) {
    if (personal) {
      return groups >= 2 && coverage >= strictCoverage && strong >= strictCoverage && rank >= minScore;
    }
    if (strict) {
      return groups >= 2 && coverage >= strictCoverage && strong >= minStrong && rank >= minScore;
    }
    return coverage >= minCoverage &&
        strong >= (groups <= 1 ? 0.99 : minStrong) &&
        rank >= (groups <= 1 ? minScore * singleTermFactor : minScore);
  }

  static final _qSplit = RegExp(r'[^\p{L}\p{N}+#./]+', unicode: true);

  /// Pampalambot na hindi nagbabago ng tanong ("ano ba ang X" = "ano ang X").
  static const _qSkip = {
    'a', 'an', 'the', 'ang', 'ng', 'mga', 'ba', 'po', 'yung', 'ung', 'nga', 'is', 'are', 'please', 'pls', 'zoe',
  };

  static final _joiner = RegExp(r'(?<=[a-z0-9])\+(?=[a-z0-9])|(?<=[a-z])/(?=[a-z])');

  /// "What is a wolf?" → "what wolf" · "Ctrl+C" → "ctrl c" · "C++" → "c++"
  /// (para sa [sameQuestion]).
  static String questionKey(String q) {
    final words = [
      for (final w in QueryTerms.fold(q.toLowerCase().replaceAll("what's", 'what')).replaceAll(_joiner, ' ').split(_qSplit))
        if (!_qSkip.contains(w.replaceAll(RegExp(r'[./]+$'), '')))
          if (w.replaceAll(RegExp(r'^[./]+|[./]+$'), '') case final x when x.isNotEmpty) x,
    ];
    return words.join(' ');
  }

  /// H6+0: ang tanong ng user ba ay KAPAREHO ng isa sa mga tanong ng entry?
  /// ≥ 2 salita (may tanong na salita + paksa) para hindi tumama ang "ano".
  static bool sameQuestion(Iterable<String> asked, List<String> forms) =>
      exactIds(asked, {0: forms.join('\n')}).isNotEmpty;

  /// Alin sa [questions] (id → mga tanong, isa bawat linya) ang may tanong na
  /// kapareho ng [asked]. Ang UNANG [asked] na may tumama ang panalo — ang mismong
  /// tina-type muna, saka ang nilinis ("IEEE" → "ie" sa TextNormalizer).
  static Set<int> exactIds(Iterable<String> asked, Map<int, String> questions) {
    final keys = <String>{
      for (final a in asked)
        if (questionKey(a) case final k when k.contains(' ')) k,
    };
    if (keys.isEmpty || questions.isEmpty) return const {};
    // Isang beses lang gawing maliit na titik ang bawat entry.
    final folded = {for (final e in questions.entries) e.key: QueryTerms.fold(e.value)};
    for (final key in keys) {
      // Mabilis na salaan: LAHAT ng salita ng tanong ay dapat nasa linya, pinakamahaba
      // muna. Ang pumasa lang ang dumadaan sa mas mabagal na [questionKey].
      final words = key.split(' ')..sort((a, b) => b.length.compareTo(a.length));
      final hit = <int>{};
      for (final e in folded.entries) {
        if (!words.every(e.value.contains)) continue;
        for (final line in e.value.split('\n')) {
          if (words.every(line.contains) && questionKey(line) == key) {
            hit.add(e.key);
            break;
          }
        }
      }
      if (hit.isNotEmpty) return hit;
    }
    return const {};
  }

  /// Polish 2b — CHECKER: mas tiyak ba ang entry kaysa sa tinanong? Maikling tanong
  /// lang (≤ 2 salitang paksa): "paano humihinga" ≠ "How do fish breathe?",
  /// "what is tesla" ≠ "What is a Tesla coil?". true = LAHAT ng tanong ng entry ay may
  /// paksang hindi binanggit → "Baka ito…" lang, hindi tiyak na sagot.
  static bool tooSpecific(KnowledgeQuery q, Iterable<String> forms) {
    if (q.terms.isEmpty || q.terms.length > 2) return false;
    final said = <String>{
      for (final t in q.terms)
        for (final a in t.alts) QueryTerms.bare(a),
    };
    bool covered(String w) =>
        KnowledgeDetector.isStop(w) ||
        w.length < 3 ||
        said.contains(w) ||
        said.contains(Stemmer.stem(w)) ||
        said.any((s) => s.length >= QueryTerms.prefixMin && w.startsWith(s));
    var any = false;
    for (final f in forms) {
      if (f.trim().isEmpty) continue;
      any = true;
      if (QueryTerms.tokens(f).every(covered)) return false;
    }
    return any;
  }

  /// Isang pangalan lang ang tinanong ("sino si mama") → buong salita dapat ang
  /// tumama, hindi simula lang ("mama" ≠ "Mamasapano").
  static bool namesWhole(KnowledgeQuery q, Iterable<String> forms) {
    if (q.terms.length != 1) return true;
    final alts = {for (final a in q.terms.single.alts) QueryTerms.bare(a)};
    return forms.any((f) => QueryTerms.tokens(f).any((w) => alts.contains(w) || alts.contains(Stemmer.stem(w))));
  }

  /// Ipinaparami sa ranggo ng entry na [tooSpecific] — nauuna ang pangkalahatan
  /// ("bakit umuulan" ≠ "Why is the internet slow when it rains?").
  static const specificFactor = 0.6;

  /// Malinaw bang panalo ang una kontra sa pangalawa?
  static bool clearWinner(double top, double topCoverage, double? second, double? secondCoverage) {
    if (second == null || secondCoverage == null) return true;
    if (top >= second * sureMargin) return true;
    return topCoverage > secondCoverage + 0.2;
  }
}