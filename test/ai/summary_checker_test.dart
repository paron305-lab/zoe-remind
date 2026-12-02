import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/sandbox/summary_checker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/ai/summary_checker_test.dart
///
/// Z4c — Sandbox ng buod ni Qwen (pure): ang mga sinabi lang ng user sa araw
/// na iyon ang puwedeng banggitin.
void main() {
  final now = DateTime(2026, 12, 2, 9, 0);
  const said = [
    'pagod na ako sa trabaho',
    'may exam ako sa Math bukas, kinakabahan ako',
    'nag-away kami ni mama kanina',
  ];

  Set<String> codes(String summary, {ZoeLanguage language = ZoeLanguage.both, List<String> texts = said}) =>
      SummaryChecker.check(summary, userTexts: texts, language: language, now: now).codes;

  test('tapat na buod → pasa', () {
    expect(codes('Pagod ka sa trabaho, nag-away kayo ni mama, at kinakabahan ka sa Math exam mo.'), isEmpty);
  });

  test('English na buod → pasa', () {
    expect(
      codes('You were tired from work, had a fight with your mama, and felt nervous about your Math exam.',
          language: ZoeLanguage.english),
      isEmpty,
    );
  });

  test('imbentong pangalan / tao → bagsak', () {
    expect(codes('Nag-away kayo ni Ana tungkol sa trabaho.'), anyOf(contains('invented_person'), contains('invented_name')));
  });

  test('imbentong event (pumasa) → invented_event', () {
    expect(codes('Pumasa ka sa Math exam mo at masaya ka.'), contains('invented_event'));
  });

  test('imbentong numero → bagsak', () {
    expect(codes('Tatlong oras kang nag-aral ng Math, 3 chapters.'), contains('invented_number'));
  });

  test('tanong / payo → not_summary', () {
    expect(codes('Kumusta na kayo ni mama?'), contains('not_summary'));
    expect(codes('Dapat mong kausapin si mama.'), contains('not_summary'));
  });

  test('kinopya sa halimbawa (traffic / boss) → copied_example', () {
    expect(codes('Na-late ka dahil sa traffic at pagod ka sa trabaho.'), contains('copied_example'));
  });

  test('sobrang haba → too_long', () {
    final long = List.filled(40, 'pagod').join(' ');
    expect(codes(long), contains('too_long'));
  });

  test('hotline / crisis sa buod → bagsak', () {
    expect(codes('Gusto mo nang mamatay kahapon.'), isNotEmpty);
    expect(codes('Tumawag ka sa 0917 123 4567.'), isNotEmpty);
  });

  test('pera: "utang" ay ok kung sinabi ng user', () {
    const money = ['may utang ako kay Carlo', 'stress na stress ako', 'bills na naman'];
    expect(codes('Stressed ka dahil sa utang mo kay Carlo at sa bills.', texts: money), isEmpty);
    expect(codes('Stressed ka dahil sa utang mo kay Carlo.', texts: said), isNotEmpty);
  });
}