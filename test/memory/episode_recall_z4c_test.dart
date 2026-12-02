import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/rag/context_pack.dart';

/// Takbuhin:  flutter test test/memory/episode_recall_z4c_test.dart
///
/// Z4c — [e1] ayon sa kahulugan (e5) at ang buod ni Qwen sa [e1] / sagot.
void main() {
  final now = DateTime(2026, 12, 2, 9, 0);

  Float32List v(List<double> xs) => Float32List.fromList(xs);

  final dec1 = Episode(
    id: 1,
    day: '2026-12-01',
    summary: 'Nag-away kayo ni mama tungkol sa gastos.',
    moods: const [EpisodeMood(UserTone.sad, 2)],
    events: const [EpisodeEvent('fight')],
    topics: const ['mama', 'gastos'],
    msgCount: 4,
    source: EpisodeSource.qwen,
    vec: v([1, 0, 0]),
    model: 'e5',
  );

  Episode? pick(String message, Float32List? vector) => EpisodeRecall.pick(
        message,
        [dec1],
        now: now,
        terms: ContextPack.termsOf(ContextPack.contentWords(message), const {}),
        vector: vector,
      );

  test('similarity: pareho = 1, walang vector / ibang haba = 0', () {
    expect(EpisodeRecall.similarity(v([1, 0, 0]), dec1), closeTo(1, 1e-6));
    expect(EpisodeRecall.similarity(null, dec1), 0);
    expect(EpisodeRecall.similarity(v([1, 0]), dec1), 0);
  });

  test('walang salitang tugma pero malapit ang kahulugan (≤ 3 araw) → [e1]', () {
    // "nagtalo kami ng nanay ko" — walang "mama" / "away" sa salita.
    expect(pick('masama pa rin loob ko sa nanay ko', v([0.99, 0.1, 0])), isNotNull);
  });

  test('malayo ang kahulugan → wala', () {
    expect(pick('ang ganda ng panahon', v([0, 1, 0])), isNull);
  });

  test('buod ni Qwen sa [e1]: "note to user: …"', () {
    final t = EpisodeRecall.packText(dec1, now);
    expect(t, startsWith('chat · yesterday · felt sad · note to user: Nag-away kayo ni mama'));
    expect(t.length, lessThanOrEqualTo(EpisodeRecall.packChars));
  });

  test('sagot: mood + buod ni Qwen', () {
    final a = EpisodeRecall.answer(episodes: [dec1], now: now, language: ZoeLanguage.both);
    expect(a, 'Kahapon (Dec 1): Malungkot ka. Nag-away kayo ni mama tungkol sa gastos.');
  });
}