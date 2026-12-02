import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/memory/episode_rules.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/history_query.dart';

/// Takbuhin:  flutter test test/memory/episode_recall_test.dart
///
/// Z4b — paano ginagamit ni Zoe ang episodes (pure, walang database):
/// "ano pinag-usapan natin…?", [e1] sa Context Pack, at ang sagot.
void main() {
  // Miyerkules, Dec 2 2026, 9:00 AM.
  final now = DateTime(2026, 12, 2, 9, 0);

  Episode ep(
    int id,
    String day, {
    List<EpisodeMood> moods = const [],
    List<EpisodeEvent> events = const [],
    List<String> topics = const [],
  }) {
    final summary = EpisodeRules.render(moods: moods, events: events, topics: topics, tagalog: false);
    return Episode(
      id: id,
      day: day,
      summary: summary,
      moods: moods,
      events: events,
      topics: topics,
      msgCount: 4,
    );
  }

  final dec1 = ep(
    1,
    '2026-12-01',
    moods: const [EpisodeMood(UserTone.worried, 2), EpisodeMood(UserTone.tired, 1)],
    events: const [EpisodeEvent('fight'), EpisodeEvent('exam', upcoming: true)],
    topics: const ['math', 'mama'],
  );
  final nov25 = ep(
    2,
    '2026-11-25',
    moods: const [EpisodeMood(UserTone.stressed, 2)],
    topics: const ['thesis', 'office'],
  );
  final nov30 = ep(3, '2026-11-30', moods: const [EpisodeMood(UserTone.happy, 2)], topics: const ['gym', 'carlo']);
  final all = [dec1, nov25, nov30];

  Episode? pick(String message) => EpisodeRecall.pick(
        message,
        all,
        now: now,
        terms: ContextPack.termsOf(ContextPack.contentWords(message), const {}),
      );

  group('isAsk', () {
    test('tanong tungkol sa usapan', () {
      for (final q in [
        'ano pinag-usapan natin kahapon?',
        'anong napag usapan natin last week',
        'ano kwento ko nung lunes?',
        'naalala mo ba yung usapan natin?',
        'what did we talk about yesterday?',
        'what did i tell you last week',
        'recap ng usapan natin',
      ]) {
        expect(EpisodeRecall.isAsk(q), isTrue, reason: q);
      }
    });

    test('hindi tanong / ibang tanong', () {
      for (final q in [
        'ano ginawa ko kahapon?',
        'pinag-usapan namin ni mama yung trabaho',
        'pagod na ako',
        'ano gagawin ko bukas?',
      ]) {
        expect(EpisodeRecall.isAsk(q), isFalse, reason: q);
      }
    });
  });

  group('pick ([e1])', () {
    test('"kinakabahan pa rin ako sa math" → kahapon (paksa + pa rin)', () {
      expect(pick('kinakabahan pa rin ako sa math')?.id, 1);
    });

    test('event sa ibang salita: "yung pagsusulit ko" → exam ng kahapon', () {
      expect(pick('kinakabahan ako sa pagsusulit ko')?.id, 1);
    });

    test('"kahapon" → ang kahapon kahit walang tugma', () {
      expect(pick('grabe kahapon no')?.id, 1);
    });

    test('lumang paksa + "na naman" → ang araw na iyon', () {
      expect(pick('stressed na naman ako sa thesis')?.id, 2);
    });

    test('lumang paksa na walang salitang pang-nakaraan → wala (hindi biglang babanggitin)', () {
      expect(pick('may thesis meeting ako'), isNull);
    });

    test('walang tugma, walang nakaraan → wala', () {
      expect(pick('ang ganda ng panahon'), isNull);
    });

    test('ngayong araw at lampas 60 araw → hindi kasama', () {
      final today = ep(9, '2026-12-02', topics: const ['math']);
      final old = ep(8, '2026-09-01', topics: const ['math']);
      final got = EpisodeRecall.pick(
        'math pa rin',
        [today, old],
        now: now,
        terms: ContextPack.termsOf(['math'], const {}),
      );
      expect(got, isNull);
    });

    test('walang laman na episode → hindi pinipili', () {
      const empty = Episode(id: 5, day: '2026-12-01', summary: '', msgCount: 3);
      expect(
        EpisodeRecall.pick('kahapon', [empty], now: now, terms: const []),
        isNull,
      );
    });
  });

  group('packText', () {
    test('kahapon → "yesterday"; paparating → "(was coming up)"', () {
      final t = EpisodeRecall.packText(dec1, now);
      expect(t, startsWith('chat · yesterday'));
      expect(t, contains('felt worried + tired'));
      expect(t, contains('a fight'));
      expect(t, contains('exam (was coming up)'));
      expect(t, contains('talked about: math, mama'));
      expect(t.length, lessThanOrEqualTo(EpisodeRecall.packChars));
    });

    test('lumang araw → ISO na petsa', () {
      expect(EpisodeRecall.packText(nov25, now), startsWith('chat · 2026-11-25'));
    });
  });

  group('answer', () {
    test('isang araw (Taglish)', () {
      final a = EpisodeRecall.answer(
        episodes: [dec1],
        now: now,
        language: ZoeLanguage.both,
        range: HistoryQuery.range('kahapon', now: now),
      );
      expect(a, startsWith('Kahapon (Dec 1):'));
      expect(a, contains('Medyo kinakabahan at pagod ka.'));
      expect(a, contains('nag-away'));
      expect(a, contains('Napag-usapan natin ang math at mama.'));
    });

    test('English', () {
      final a = EpisodeRecall.answer(episodes: [dec1], now: now, language: ZoeLanguage.english);
      expect(a, startsWith('Yesterday (Dec 1):'));
      expect(a, contains('You felt worried and tired.'));
      expect(a, contains('We talked about math and mama.'));
    });

    test('maraming araw → listahan, luma muna', () {
      final a = EpisodeRecall.answer(
        episodes: all,
        now: now,
        language: ZoeLanguage.both,
        range: HistoryQuery.range('last week', now: now),
      );
      final lines = a.split('\n');
      expect(lines.first, 'Ito ang mga napag-usapan natin:');
      expect(lines[1], contains('Nov 25'));
      expect(lines.last, contains('Dec 1'));
    });

    test('walang saklaw → ang pinakahuling araw lang', () {
      final a = EpisodeRecall.answer(episodes: all, now: now, language: ZoeLanguage.both);
      expect(a, startsWith('Kahapon (Dec 1):'));
      expect(a.split('\n'), hasLength(1));
    });

    test('ngayong araw (on the fly)', () {
      final today = EpisodeRules.build('2026-12-02', ['pagod ako sa trabaho', 'may meeting ako sa office', 'office ulit']);
      final a = EpisodeRecall.answer(
        episodes: const [],
        now: now,
        language: ZoeLanguage.both,
        range: HistoryQuery.range('ngayon', now: now),
        today: today,
      );
      expect(a, startsWith('Ngayong araw:'));
    });

    test('wala → tapat na "wala pa"', () {
      final a = EpisodeRecall.answer(
        episodes: const [],
        now: now,
        language: ZoeLanguage.both,
        range: HistoryQuery.range('last month', now: now),
      );
      expect(a, contains('Wala pa akong natatandaang usapan natin'));
      expect(a, contains('nakaraang buwan'));
    });

    test('OFF ang memory', () {
      expect(EpisodeRecall.offLine(ZoeLanguage.both), contains('Naka-OFF'));
      expect(EpisodeRecall.offLine(ZoeLanguage.english), contains('OFF'));
    });
  });
}