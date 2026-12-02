import 'dart:typed_data';

import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/rag/vector_store.dart';

/// Z4 — saklaw ng episode: isang araw, o isang linggo (roll-up sa Z4d).
enum EpisodeScope {
  day,
  week;

  static EpisodeScope from(String? s) => s == 'week' ? week : day;
}

/// Sino ang gumawa ng buod: ang code (lahat ng phone) o si Qwen (Plus, Z4c).
enum EpisodeSource {
  code,
  qwen;

  static EpisodeSource from(String? s) => s == 'qwen' ? qwen : code;
}

/// Isang nangyari sa araw: "exam", "fight", "passed"…
/// [upcoming] = paparating pa noong araw na iyon ("may exam ako bukas").
class EpisodeEvent {
  const EpisodeEvent(this.key, {this.upcoming = false});

  final String key;
  final bool upcoming;

  /// "exam+" = paparating · "exam" = nangyari na / pinag-usapan.
  String get db => upcoming ? '$key+' : key;

  static EpisodeEvent? fromDb(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final up = s.endsWith('+');
    final key = up ? s.substring(0, s.length - 1) : s;
    return key.isEmpty ? null : EpisodeEvent(key, upcoming: up);
  }

  @override
  bool operator ==(Object other) =>
      other is EpisodeEvent && other.key == key && other.upcoming == upcoming;

  @override
  int get hashCode => Object.hash(key, upcoming);

  @override
  String toString() => db;
}

/// Tono ng user sa araw at gaano kalakas (kabuuan ng strength ng ToneDetector).
class EpisodeMood {
  const EpisodeMood(this.tone, this.score);

  final UserTone tone;
  final int score;

  String get db => '${tone.name}:$score';

  static EpisodeMood? fromDb(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final tone = UserTone.values.asNameMap()[parts[0]];
    final score = int.tryParse(parts[1]) ?? 0;
    if (tone == null || tone == UserTone.neutral || score <= 0) return null;
    return EpisodeMood(tone, score);
  }

  @override
  bool operator ==(Object other) =>
      other is EpisodeMood && other.tone == tone && other.score == score;

  @override
  int get hashCode => Object.hash(tone, score);

  @override
  String toString() => db;
}

/// Z4 — isang row sa `episodes` (DB v20): buod ng usapan ng isang araw.
///
///   day      2026-12-01
///   summary  "Mood: tired. Events: exam (coming up). Talked about: math."
///   moods    tired:3 · events exam+ · topics math
///
/// [summary]: source code → English na buod ng code (para kay Qwen sa Context
/// Pack); source qwen (Z4c) → 1–2 pangungusap ni Qwen sa wika ng user, para sa
/// user ("Nag-away kayo ni mama…"). Ang Tagalog na bersyon ng code ay ginagawa
/// ng EpisodeRules.render mula sa moods / events / topics.
/// Walang laman ang [summary] → walang masabi sa araw na iyon (hindi na
/// inuulit hangga't hindi nagbabago ang bilang ng mensahe).
class Episode {
  const Episode({
    this.id,
    required this.day,
    this.scope = EpisodeScope.day,
    required this.summary,
    this.moods = const [],
    this.events = const [],
    this.topics = const [],
    required this.msgCount,
    this.source = EpisodeSource.code,
    this.importance = 2,
    this.checkedIn = false,
    this.vec,
    this.model,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;

  /// 'yyyy-MM-dd'.
  final String day;
  final EpisodeScope scope;
  final String summary;

  /// Pinakamalakas muna.
  final List<EpisodeMood> moods;
  final List<EpisodeEvent> events;
  final List<String> topics;

  /// Ilang mensahe ng user ang binasa. Nagbago (nabura / nadagdagan) → gagawin ulit.
  final int msgCount;
  final EpisodeSource source;

  /// 2 = karaniwan · 3 = mabigat / mahalaga (may pumanaw, pumasa, malakas na mood…).
  final int importance;

  /// Z4b: naitanong na ba ang "Kumusta na pakiramdam mo after kahapon?"
  final bool checkedIn;

  /// Z4c: e5 ng [summary] ("query: " — pareho sa mensahe, gaya ng Z3).
  final Float32List? vec;
  final String? model;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isEmpty => summary.trim().isEmpty;

  /// Pinakamalakas na tono, o null.
  UserTone? get mood => moods.isEmpty ? null : moods.first.tone;

  /// Down ba ang pinakamalakas na tono (pagod / stressed / malungkot…)?
  bool get down => mood?.isDown ?? false;

  /// [clearVec] = alisin ang vec / model (nagbago ang buod, wala pang bagong vector).
  Episode copyWith({
    int? id,
    String? summary,
    int? msgCount,
    EpisodeSource? source,
    bool? checkedIn,
    Float32List? vec,
    String? model,
    bool clearVec = false,
  }) =>
      Episode(
        id: id ?? this.id,
        day: day,
        scope: scope,
        summary: summary ?? this.summary,
        moods: moods,
        events: events,
        topics: topics,
        msgCount: msgCount ?? this.msgCount,
        source: source ?? this.source,
        importance: importance,
        checkedIn: checkedIn ?? this.checkedIn,
        vec: clearVec ? null : (vec ?? this.vec),
        model: clearVec ? null : (model ?? this.model),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  /// Para sa insert / update (walang id, created_at at updated_at).
  Map<String, Object?> toRow() => {
        'day': day,
        'scope': scope.name,
        'summary': summary,
        'moods': moods.map((m) => m.db).join('|'),
        'events': events.map((e) => e.db).join(','),
        'topics': topics.join('|'),
        'msg_count': msgCount,
        'source': source.name,
        'importance': importance.clamp(1, 5),
        'checked_in': checkedIn ? 1 : 0,
        'vec': vec == null ? null : VectorStore.encode(vec!),
        'model': model,
      };

  static Episode fromRow(Map<String, Object?> r) {
    final blob = r['vec'];
    List<String> split(Object? v, String sep) => ((v as String?) ?? '')
        .split(sep)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return Episode(
      id: r['id'] as int?,
      day: r['day'] as String,
      scope: EpisodeScope.from(r['scope'] as String?),
      summary: (r['summary'] as String?) ?? '',
      moods: [
        for (final s in split(r['moods'], '|'))
          if (EpisodeMood.fromDb(s) case final m?) m,
      ],
      events: [
        for (final s in split(r['events'], ','))
          if (EpisodeEvent.fromDb(s) case final e?) e,
      ],
      topics: split(r['topics'], '|'),
      msgCount: (r['msg_count'] as int?) ?? 0,
      source: EpisodeSource.from(r['source'] as String?),
      importance: (r['importance'] as int?) ?? 2,
      checkedIn: (r['checked_in'] as int?) == 1,
      vec: blob is Uint8List && blob.isNotEmpty ? VectorStore.decode(blob) : null,
      model: r['model'] as String?,
      createdAt: DateTime.tryParse((r['created_at'] as String?) ?? ''),
      updatedAt: DateTime.tryParse((r['updated_at'] as String?) ?? ''),
    );
  }

  @override
  String toString() => 'Episode($day, ${source.name}, $msgCount msg, "$summary")';
}