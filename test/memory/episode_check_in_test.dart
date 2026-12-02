import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_check_in.dart';

/// Takbuhin:  flutter test test/memory/episode_check_in_test.dart
///
/// Z4b — "Kumusta na pakiramdam mo after kahapon?" (pure, walang database).
void main() {
  final now = DateTime(2026, 12, 2, 9, 0);

  Episode ep({
    int? id = 1,
    String day = '2026-12-01',
    List<EpisodeMood> moods = const [],
    List<EpisodeEvent> events = const [],
    bool checkedIn = false,
    String summary = 'x',
  }) =>
      Episode(
        id: id,
        day: day,
        summary: summary,
        moods: moods,
        events: events,
        msgCount: 4,
        checkedIn: checkedIn,
      );

  const down = [EpisodeMood(UserTone.stressed, 2)];
  const happy = [EpisodeMood(UserTone.happy, 2)];

  group('pick', () {
    test('kahapon + mabigat na event → kukumustahin', () {
      expect(EpisodeCheckIn.pick([ep(events: const [EpisodeEvent('fight')])], now)?.id, 1);
      expect(EpisodeCheckIn.pick([ep(events: const [EpisodeEvent('loss')], moods: happy)], now), isNotNull);
    });

    test('down + event na nangyari na → kukumustahin', () {
      expect(EpisodeCheckIn.pick([ep(moods: down, events: const [EpisodeEvent('exam')])], now), isNotNull);
    });

    test('masaya lang / walang event / paparating lang → hindi', () {
      expect(EpisodeCheckIn.pick([ep(moods: happy, events: const [EpisodeEvent('exam')])], now), isNull);
      expect(EpisodeCheckIn.pick([ep(moods: down)], now), isNull);
      expect(EpisodeCheckIn.pick([ep(moods: down, events: const [EpisodeEvent('exam', upcoming: true)])], now),
          isNull);
    });

    test('naitanong na / walang laman / hindi kahapon / walang id → hindi', () {
      const fight = [EpisodeEvent('fight')];
      expect(EpisodeCheckIn.pick([ep(events: fight, checkedIn: true)], now), isNull);
      expect(EpisodeCheckIn.pick([ep(events: fight, summary: '')], now), isNull);
      expect(EpisodeCheckIn.pick([ep(events: fight, day: '2026-11-30')], now), isNull);
      expect(EpisodeCheckIn.pick([ep(events: fight, day: '2026-12-02')], now), isNull);
      expect(EpisodeCheckIn.pick([ep(events: fight, id: null)], now), isNull);
    });
  });

  group('lineFor', () {
    String line(List<String> keys, ZoeLanguage lang) => EpisodeCheckIn.lineFor(
          ep(moods: down, events: [for (final k in keys) EpisodeEvent(k)]),
          lang,
        );

    test('may pumanaw', () {
      expect(line(['loss'], ZoeLanguage.both), contains('Naiisip kita'));
      expect(line(['loss'], ZoeLanguage.english), contains('thinking about you'));
    });

    test('away / hiwalay', () {
      expect(line(['fight'], ZoeLanguage.both), contains('after kahapon'));
      expect(line(['breakup'], ZoeLanguage.tagalog), contains('pagkatapos ng kahapon'));
    });

    test('sakit / pera / legal → simpleng kumusta, hindi binabanggit', () {
      for (final k in ['sick', 'money', 'legal']) {
        final l = line([k], ZoeLanguage.both);
        expect(l, startsWith('Kumusta ka na?'), reason: k);
        expect(l, isNot(contains('sakit')));
        expect(l, isNot(contains('utang')));
        expect(l, isNot(contains('pera')));
      }
    });

    test('exam / interview → binabanggit ang event', () {
      expect(line(['exam'], ZoeLanguage.both), 'Kumusta yung exam mo kahapon? 💜');
      expect(line(['interview'], ZoeLanguage.english), 'How did your interview go yesterday? 💜');
    });

    test('mas mabigat ang nauuna (loss > fight > sakit > exam)', () {
      expect(line(['exam', 'sick', 'loss'], ZoeLanguage.both), contains('Naiisip kita'));
      expect(line(['exam', 'sick'], ZoeLanguage.both), startsWith('Kumusta ka na?'));
    });

    test('iba pa → karaniwang kumusta', () {
      expect(line(['travel'], ZoeLanguage.both), 'Kumusta na pakiramdam mo after kahapon? 💜');
    });
  });
}