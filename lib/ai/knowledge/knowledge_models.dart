import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Zoe Knowledge (H6) — mga datos mula sa `assets/zoe_knowledge.db`.
///
/// Isang [KnowledgeItem] = isang fact / paliwanag, may sagot sa EN + TL, may
/// "Dagdag pa" ([moreEn] / [moreTl]), may source, at may [asOf] kapag
/// nagbabago ang datos (₱, %, bilang ng rehiyon, 2020+…).
class KnowledgeItem {
  const KnowledgeItem({
    required this.id,
    required this.uid,
    required this.subject,
    required this.pack,
    required this.topic,
    required this.type,
    required this.aEn,
    required this.aTl,
    this.moreEn,
    this.moreTl,
    this.keywords = const [],
    this.questions = const [],
    this.years = const [],
    this.src = const [],
    this.asOf,
    this.status,
  });

  /// Row id (= docid ng entries_fts).
  final int id;

  /// Stable na id ("sc1.photosynthesis.what").
  final String uid;
  final String subject;
  final String pack;
  final String topic;

  /// what / who / when / where / why / how / effects / compare / define / timeline
  final String type;
  final String aEn;
  final String aTl;
  final String? moreEn;
  final String? moreTl;
  final List<String> keywords;

  /// Mga tanong na sinasagot nito (EN + TL) — para sa checker (Polish 2b).
  final List<String> questions;
  final List<int> years;

  /// Mga source id (sources table).
  final List<String> src;

  /// "2025-03" — kailan totoo ang datos (null = hindi nagbabago).
  final String? asOf;

  /// null / 'ongoing' / 'disputed' / 'estimate'.
  final String? status;

  /// Sagot sa wika ng user. Tagalog / Taglish → TL.
  String answer(ZoeLanguage lang) => lang == ZoeLanguage.english ? aEn : aTl;

  /// "Dagdag pa" sa wika ng user, o null.
  String? more(ZoeLanguage lang) {
    final m = lang == ZoeLanguage.english ? moreEn : moreTl;
    return m == null || m.trim().isEmpty ? null : m;
  }

  static KnowledgeItem fromRow(Map<String, Object?> r) => KnowledgeItem(
        id: r['id']! as int,
        uid: r['uid']! as String,
        subject: r['subject']! as String,
        pack: r['pack']! as String,
        topic: r['topic']! as String,
        type: r['type']! as String,
        aEn: r['a_en']! as String,
        aTl: r['a_tl']! as String,
        moreEn: r['more_en'] as String?,
        moreTl: r['more_tl'] as String?,
        keywords: _split(r['keywords'] as String?, ' | '),
        questions: _split(r['questions'] as String?, '\n'),
        years: _split(r['years'] as String?, ',').map(int.tryParse).whereType<int>().toList(),
        src: _split(r['src'] as String?, ','),
        asOf: r['as_of'] as String?,
        status: r['status'] as String?,
      );

  static List<String> _split(String? s, String sep) =>
      s == null || s.isEmpty ? const [] : [for (final x in s.split(sep)) if (x.trim().isNotEmpty) x.trim()];

  @override
  String toString() => 'KnowledgeItem($uid)';
}

/// Isang source (OpenStax, PSA, Wikidata…).
class KnowledgeSource {
  const KnowledgeSource({
    required this.id,
    required this.title,
    this.author,
    this.url,
    required this.license,
    required this.tier,
  });

  final String id;
  final String title;
  final String? author;
  final String? url;
  final String license;

  /// SHIP / REF / GOV / CHECK (claude/zoehope-h6-plan.md §2).
  final String tier;

  static KnowledgeSource fromRow(Map<String, Object?> r) => KnowledgeSource(
        id: r['id']! as String,
        title: r['title']! as String,
        author: r['author'] as String?,
        url: r['url'] as String?,
        license: r['license']! as String,
        tier: r['tier']! as String,
      );
}

/// Isang nahanap: ang entry + bakit (para sa Developer › 23 at bench).
class KnowledgeHit {
  const KnowledgeHit({
    required this.item,
    required this.score,
    required this.coverage,
    this.strong = 0,
    required this.matched,
    required this.groups,
    required this.typeMatch,
    required this.sure,
    this.exact = false,
  });

  final KnowledgeItem item;

  /// Ranggo: BM25 (matchinfo) × coverage² × (1 + bonus ng type).
  final double score;

  /// Bahagi ng mga salita ng tanong na tumama (0–1, may bigat ayon sa idf).
  final double coverage;

  /// Bahagi ng mga salita na tumama sa TANONG o KEYWORDS ng entry (hindi
  /// lang sa sagot) — matibay na ebidensiya.
  final double strong;

  /// Ilang grupo ng salita ang tumama / ilan lahat.
  final int matched;
  final int groups;

  /// Tugma ang type ng tanong ("sino" → who) sa type ng entry.
  final bool typeMatch;

  /// Sapat ang tiwala para ipakita bilang sagot.
  final bool sure;

  /// Kapareho ng tanong ng user ang isa sa mga tanong ng entry (H6+0).
  final bool exact;

  @override
  String toString() => '${item.uid} ${score.toStringAsFixed(2)} cov ${coverage.toStringAsFixed(2)} strong ${strong.toStringAsFixed(2)} '
      '$matched/$groups${typeMatch ? ' type' : ''}${exact ? ' EXACT' : ''}${sure ? ' SURE' : ''}';
}

/// Pangalan ng subject sa chip ("📚 Zoe Knowledge · Science").
class KnowledgeSubjects {
  KnowledgeSubjects._();

  static const _labels = <String, (String, String)>{
    'math': ('Math', 'Math'),
    'algebra': ('Algebra', 'Algebra'),
    'ph_history': ('PH History', 'Kasaysayan ng PH'),
    'world_history': ('World History', 'Kasaysayan ng Mundo'),
    'geography': ('Geography', 'Heograpiya'),
    'science': ('Science', 'Agham'),
    'language': ('Language', 'Wika'),
    'finance': ('Money', 'Pera'),
    'health': ('Health', 'Kalusugan'),
    'legal': ('Law', 'Batas'),
    'study_life': ('Study & Life', 'Aral at Buhay'),
    'tech': ('Tech & IT', 'Tech at IT'),
  };

  static List<String> get all => _labels.keys.toList();

  static String label(String subject, ZoeLanguage lang) {
    final l = _labels[subject];
    if (l == null) return subject;
    return lang == ZoeLanguage.english ? l.$1 : l.$2;
  }

  /// Pera / kalusugan / batas → may paalala sa ilalim ("kausapin ang licensed…").
  static bool needsCare(String subject) => subject == 'finance' || subject == 'health' || subject == 'legal';
}