import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/memory/episode_rollup.dart';

/// Takbuhin:  flutter test test/memory/episode_rollup_test.dart
///
/// Z4d — weekly roll-up (pure, walang database).
void main() {
  // Sabado, Dec 5 2026 → cutoff = Okt 6 (60 araw).
  final now = DateTime(2026, 12, 5, 10, 0);

  Episode day(
    String d, {
    int? id,
    List<EpisodeMood> moods = const [],
    List<EpisodeEvent> events = const [],
    List<String> topics = const [],
    int msgs = 3,
    int importance = 2,
  }) =>
      Episode(
        id: id,
        day: d,
        summary: 'x',
        moods: moods,
        events: events,
        topics: topics,
        msgCount: msgs,
        importance: importance,
      );

  test('weekStart: Lunes ng linggo', () {
    expect(EpisodeRollup.weekStart(DateTime(2026, 10, 4)), DateTime(2026, 9, 28)); // Linggo → Lunes bago
    expect(EpisodeRollup.weekStart(DateTime(2026, 9, 28)), DateTime(2026, 9, 28)); // Lunes
    expect(EpisodeRollup.weekKeyOf('2026-10-01'), '2026-09-28');
  });

  test('dueWeeks: buong linggo lang na tapos bago ang cutoff', () {
    final due = EpisodeRollup.dueWeeks([
      day('2026-09-29'), // linggo ng Sep 28 (Linggo = Okt 4 < Okt 6) → due
      day('2026-10-04'),
      day('2026-10-05'), // linggo ng Okt 5 (Linggo = Okt 11) → hindi pa
      day('2026-11-30'), // bago → hindi
    ], now);
    expect(due.keys.toList(), ['2026-09-28']);
    expect(due['2026-09-28']!.map((e) => e.day).toList(), ['2026-09-29', '2026-10-04']);
  });

  test('dueWeeks: weekly na row ay hindi isinasama', () {
    const week = Episode(day: '2026-09-07', scope: EpisodeScope.week, summary: 'x', msgCount: 9);
    expect(EpisodeRollup.dueWeeks([week], now), isEmpty);
  });

  group('merge', () {
    final days = [
      day(
        '2026-09-07',
        moods: const [EpisodeMood(UserTone.tired, 2)],
        events: const [EpisodeEvent('exam', upcoming: true)],
        topics: const ['thesis', 'mama'],
        msgs: 4,
      ),
      day(
        '2026-09-09',
        moods: const [EpisodeMood(UserTone.tired, 1), EpisodeMood(UserTone.happy, 2)],
        events: const [EpisodeEvent('passed'), EpisodeEvent('exam')],
        topics: const ['Thesis', 'gym'],
        msgs: 5,
        importance: 3,
      ),
      day('2026-09-12', moods: const [EpisodeMood(UserTone.happy, 1)], topics: const ['gym'], msgs: 3),
    ];

    test('moods / events / topics / bilang', () {
      final w = EpisodeRollup.merge('2026-09-07', days);
      expect(w.scope, EpisodeScope.week);
      expect(w.day, '2026-09-07');
      expect(w.moods.map((m) => m.db).toSet(), {'tired:3', 'happy:3'});
      expect(w.events.first.key, 'passed'); // mabigat muna
      expect(w.events, contains(const EpisodeEvent('exam'))); // hindi lahat paparating
      expect(w.topics, ['thesis', 'gym', 'mama']);
      expect(w.msgCount, 12);
      expect(w.importance, 3);
      expect(w.source, EpisodeSource.code);
      expect(w.summary, startsWith('Week of Sep 7 (3 days): Mood:'));
    });

    test('may weekly na → pinagsasama, pareho ang id, dumadami ang araw', () {
      final first = EpisodeRollup.merge('2026-09-07', days.sublist(0, 2));
      final existing = Episode(
        id: 42,
        day: first.day,
        scope: EpisodeScope.week,
        summary: first.summary,
        moods: first.moods,
        events: first.events,
        topics: first.topics,
        msgCount: first.msgCount,
        importance: first.importance,
      );
      final w = EpisodeRollup.merge('2026-09-07', days.sublist(2), existing: existing);
      expect(w.id, 42);
      expect(w.msgCount, 12);
      expect(w.summary, startsWith('Week of Sep 7 (3 days)'));
    });

    test('walang laman → walang buod', () {
      final w = EpisodeRollup.merge('2026-09-07', [day('2026-09-08')]);
      expect(w.summary, '');
      expect(w.isEmpty, isTrue);
    });
  });

  test('sagot: "Linggo ng Sep 7: …" / "Week of Sep 7: …"', () {
    final w = EpisodeRollup.merge('2026-09-07', [
      day('2026-09-07', moods: const [EpisodeMood(UserTone.tired, 2)], topics: const ['thesis', 'mama']),
      day('2026-09-08', topics: const ['thesis']),
    ]);
    final tl = EpisodeRecall.answer(episodes: [w], now: now, language: ZoeLanguage.both);
    expect(tl, startsWith('Linggo ng Sep 7: Medyo pagod ka.'));
    expect(tl, contains('thesis'));
    final en = EpisodeRecall.answer(episodes: [w], now: now, language: ZoeLanguage.english);
    expect(en, startsWith('Week of Sep 7: You felt tired.'));
  });
}