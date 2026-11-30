import 'dart:typed_data';

/// Z3 — isang halimbawa sa example bank: mensahe ng user + sagot ni Zoe na
/// nagustuhan (o seed na sariling linya ni Zoe), at ang FACTS noon.
///
///   user_text: "pagod na ako, may meeting pa bukas"
///   facts:     "[mood] user: tired 1 · zoe: gentle\n[s1] reminder · Meeting kay boss · tomorrow 09:00"
///   reply:     "Pahinga ka muna ha, may meeting ka pa bukas ng 9 💜"
class BankExample {
  const BankExample({
    this.id,
    required this.userText,
    required this.reply,
    this.facts = '',
    this.lang = 'taglish',
    this.source = BankSource.like,
    this.score = 1,
    this.vec,
    this.model,
    this.createdAt,
    this.updatedAt,
  });

  /// Database id. null = seed (nasa code, wala sa database).
  final int? id;

  /// Ang mensahe ng user na sinagot.
  final String userText;

  /// Ang sagot ni Zoe.
  final String reply;

  /// Context Pack noon (pack.toPrompt()). Walang laman = "(none)".
  final String facts;

  /// 'en' / 'tl' / 'taglish'.
  final String lang;

  final BankSource source;

  /// Lakas: 👍 +1, "salamat" +0.3. ≤ 0 → binubura.
  final double score;

  /// e5 vector ng [userText] ("query: "). null = wala pa.
  final Float32List? vec;

  /// Embedding model ng [vec] (hal. 'me5-small-q8').
  final String? model;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isSeed => source == BankSource.seed;

  BankExample copyWith({double? score, Float32List? vec, String? model}) => BankExample(
        id: id,
        userText: userText,
        reply: reply,
        facts: facts,
        lang: lang,
        source: source,
        score: score ?? this.score,
        vec: vec ?? this.vec,
        model: model ?? this.model,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  @override
  String toString() => '${source.name}#${id ?? '-'} "$userText" → "$reply" ($score)';
}

/// Saan galing ang halimbawa.
enum BankSource {
  /// Sariling linya ni Zoe (nasa code) — para may halimbawa sa unang araw.
  seed,

  /// 👍 ng user.
  like,

  /// "salamat" / "haha" / ❤️ pagkatapos ng sagot (mahinang signal).
  implicit;

  static BankSource from(String? name) =>
      BankSource.values.where((s) => s.name == name).firstOrNull ?? BankSource.like;
}