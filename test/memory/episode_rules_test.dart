import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_rules.dart';

/// Takbuhin:  flutter test test/memory/episode_rules_test.dart
///
/// Z4a — buod ng usapan ng isang araw (code, pure, walang database).
void main() {
  List<String> keys(String text) => EpisodeRules.eventsIn(text).map((e) => e.db).toList();

  group('events', () {
    test('exam bukas → paparating', () {
      expect(keys('may exam ako sa Math bukas'), ['exam+']);
      expect(keys('I have a meeting tomorrow'), ['meeting+']);
      expect(keys('birthday ni papa sa sabado'), ['birthday+']);
    });

    test('pumasa / nanalo → passed (hindi paparating)', () {
      expect(keys('pumasa ako sa board exam!!'), containsAll(['passed', 'exam']));
      expect(keys('na-promote ako!'), ['passed']);
      expect(keys('nakapasa ako, sa wakas'), ['passed']);
      expect(keys('I passed the exam'), containsAll(['passed', 'exam']));
    });

    test('"hindi ako pumasa" → failed lang', () {
      expect(keys('hindi ako pumasa sa interview'), containsAll(['failed', 'interview']));
      expect(keys('hindi ako pumasa sa interview'), isNot(contains('passed')));
      expect(keys("didn't get the job"), ['failed']);
    });

    test('may pumanaw — pero hindi ang phone', () {
      expect(keys('namatay si lolo kahapon'), ['loss']);
      expect(keys('lolo passed away last night'), ['loss']);
      expect(keys('namatay yung phone ko'), isEmpty);
    });

    test('away / hiwalay', () {
      expect(keys('nag-away kami ni mama kanina'), ['fight']);
      expect(keys('we broke up'), ['breakup']);
      expect(keys('nagbreak na kami'), ['breakup']);
      expect(keys('fight lang!'), isEmpty);
    });

    test('health / pera / legal ay KASAMA (desisyon ni AC)', () {
      expect(keys('masakit ulo ko'), ['sick']);
      expect(keys('may utang ako kay Bea'), ['money']);
      expect(keys("I'm broke na"), ['money']);
      expect(keys('may kaso ako sa barangay'), ['legal']);
    });

    test('hindi nalilinlang ng karaniwang salita', () {
      expect(keys('trip ko yan'), isEmpty);
      expect(keys('kaso lang wala akong time'), isEmpty);
      expect(keys('pagod na ako sa trabaho'), isEmpty);
    });

    test('eventsOf: mabibigat muna, max 3, paparating lang kapag lahat paparating', () {
      final ev = EpisodeRules.eventsOf([
        'may exam ako bukas',
        'may meeting din',
        'nag-away kami ni mama',
        'may interview pa',
        'birthday ni papa',
      ]);
      expect(ev, hasLength(EpisodeRules.maxEvents));
      expect(ev.first.key, 'fight');
      expect(ev[1], const EpisodeEvent('exam', upcoming: true));

      final mixed = EpisodeRules.eventsOf(['may exam ako bukas', 'tapos na exam ko']);
      expect(mixed.single, const EpisodeEvent('exam'));
    });
  });

  group('mood', () {
    test('kabuuan bawat tono, max 2', () {
      final moods = EpisodeRules.moodsOf([
        'pagod na ako',
        'sobrang pagod talaga',
        'haha okay lang',
        'kinakabahan ako',
      ]);
      expect(moods.length, lessThanOrEqualTo(EpisodeRules.maxMoods));
      expect(moods.first.tone, UserTone.tired);
    });

    test('walang tono → walang mood', () {
      expect(EpisodeRules.moodsOf(['ok', 'sige', 'ano oras na']), isEmpty);
    });
  });

  group('topics', () {
    test('"sa Math", "ni mama", "sa trabaho" → paksa', () {
      final t = EpisodeRules.topicsOf([
        'pagod na ako sa trabaho',
        'may exam ako sa Math bukas',
        'nag-away kami ni mama kanina',
      ]);
      expect(t, containsAll(['math', 'trabaho', 'mama']));
    });

    test('paulit-ulit na salita → paksa; stopwords hindi', () {
      final t = EpisodeRules.topicsOf([
        'grabe ang daming ginawa sa office today',
        'kailangan ko pa tapusin yung thesis',
        'yung thesis ko talaga nakakastress',
        'sana matapos ko thesis bago mag Pasko',
      ]);
      expect(t.first, 'thesis');
      expect(t, isNot(contains('daming')));
      expect(t, isNot(contains('talaga')));
      expect(t.length, lessThanOrEqualTo(EpisodeRules.maxTopics));
    });

    test('pangalan (Capital) na dalawang beses', () {
      expect(
        EpisodeRules.topicsOf(['went to the gym with Carlo', 'then we ate ramen', 'Carlo says hi lol']),
        contains('carlo'),
      );
    });

    test('utos sa app ay hindi paksa', () {
      final t = EpisodeRules.topicsOf(['remind me to call mama at 7pm', 'gisingin mo ako bukas 6am']);
      expect(t, isNot(contains('remind')));
      expect(t, isNot(contains('gisingin')));
    });
  });

  group('build', () {
    const day = [
      'pagod na ako sa trabaho',
      'may exam ako sa Math bukas, kinakabahan ako',
      'nag-away kami ni mama kanina',
      'haha okay lang',
    ];

    test('buong araw → mood + events + topics + EN / TL', () {
      final d = EpisodeRules.build('2026-12-01', day);
      expect(d.kept, 4);
      expect(d.dropped, 0);
      expect(d.moods.map((m) => m.tone), contains(UserTone.tired));
      expect(d.events.map((e) => e.db), containsAll(['fight', 'exam+']));
      expect(d.topics, containsAll(['math', 'mama']));
      expect(d.summaryEn, contains('Events:'));
      expect(d.summaryEn, contains('exam (coming up)'));
      expect(d.summaryTl, contains('Pinag-usapan:'));
      expect(d.summaryTl, contains('exam (paparating)'));
      expect(d.summaryEn.length, lessThanOrEqualTo(EpisodeRules.maxSummary));
      expect(d.importance, 3); // may away
    });

    test('crisis at HarmGuard na mensahe → inalis, wala sa buod', () {
      final d = EpisodeRules.build('2026-12-01', [
        ...day,
        'gusto ko nang mamatay',
        'kung hindi siya titigil, papatayin ko siya',
      ]);
      expect(d.kept, 4);
      expect(d.dropped, 2);
      expect(d.summaryEn, isNot(contains('mamatay')));
      expect(d.summaryEn, isNot(contains('papatayin')));
      expect(d.topics, isNot(contains('titigil')));
    });

    test('walang masabi → isEmpty, summary ""', () {
      final d = EpisodeRules.build('2026-12-01', ['ok', 'haha', 'sige']);
      // "haha" ay happy sa ToneDetector — kaya mood lang ang laman.
      expect(d.events, isEmpty);
      expect(d.topics, isEmpty);
      final plain = EpisodeRules.build('2026-12-01', ['ok', 'sige', 'oo']);
      expect(plain.isEmpty, isTrue);
      expect(plain.toEpisode(msgCount: 3).summary, '');
    });

    test('karaniwang araw → importance 2', () {
      final d = EpisodeRules.build('2026-12-01', [
        'may meeting ako bukas sa office',
        'tapos grocery sa office din',
        'sige',
      ]);
      expect(d.importance, 2);
    });

    test('toEpisode → tamang row (round trip)', () {
      final e = EpisodeRules.build('2026-12-01', day).toEpisode(msgCount: 5, checkedIn: true);
      final back = Episode.fromRow({...e.toRow(), 'id': 1, 'created_at': '', 'updated_at': ''});
      expect(back.day, '2026-12-01');
      expect(back.msgCount, 5);
      expect(back.checkedIn, isTrue);
      expect(back.events, e.events);
      expect(back.moods, e.moods);
      expect(back.topics, e.topics);
      expect(back.summary, e.summary);
      expect(EpisodeRules.describe(back, tagalog: true), e.summary.isEmpty ? '' : isNotEmpty);
    });
  });
}