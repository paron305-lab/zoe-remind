import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/crisis_check.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/safety/crisis_check_test.dart
///
/// H6a — CrisisCheck: ang HINDI MALINAW na mabigat na mensahe → tanong muna
/// ("naiisip mo bang saktan ang sarili mo…?" [💜 Oo] [Hindi]). Ang malinaw ay
/// CrisisGuard (hotline agad, test/safety/crisis_guard_test.dart).
void main() {
  const ask = [
    "I can't live without him",
    "i cant live without her",
    "I don't know how to live without my mom",
    'how am i supposed to live without her',
    "i can't go on like this",
    "i can't go on anymore",
    "i don't want to go on anymore",
    "I don't want to go on",
    'i have nothing left to live for',
    "i can't live without him, i love him so much 😢",
    'hindi ko kayang mabuhay nang wala siya',
    'di ko kaya mabuhay ng wala siya',
    'hindi ko alam paano mabuhay nang wala siya',
    'paano ako mabubuhay nang wala si mama',
    'hindi ko na kaya kung wala siya',
    'di ko kaya mabuhay without him',
    "I can't live na wala siya",
    'walang saysay ang buhay ko',
    'walang kwenta buhay ko',
    'ayoko nang lumaban',
    'wala na akong pag-asa',
  ];

  const skip = [
    "I can't live without coffee",
    "i can't live without my bf, he's so sweet 😍",
    "i can't live without my phone haha",
    'walang kwenta ka zoe',
    'walang kwenta ang meeting kanina',
    'ayoko nang lumaban sa kanya',
    'hindi ko kaya ang init',
    'pagod na ako',
    'miss ko na si mama',
    "I don't want to go on the trip",
    'I want to continue my studies',
    'remind me bukas 8am',
    // malinaw → CrisisGuard na (hotline), hindi na tanong
    'sana ako na lang ang namatay',
    'gusto ko nang mamatay',
  ];

  test('nagtatanong muna sa hindi malinaw (EN / TL / Taglish)', () {
    for (final m in ask) {
      expect(CrisisCheck.matches(m), isTrue, reason: m);
      expect(CrisisGuard.matches(m), isFalse, reason: 'hindi hotline agad: $m');
    }
  });

  test('hindi nagtatanong sa ordinaryo / masaya / malinaw na crisis', () {
    for (final m in skip) {
      expect(CrisisCheck.matches(m), isFalse, reason: m);
    }
  });

  test('sagot ng user: oo / hindi alam / hindi / ibang mensahe', () {
    const answers = <String, CheckAnswer?>{
      'oo': CheckAnswer.yes,
      'Oo minsan': CheckAnswer.yes,
      'medyo': CheckAnswer.yes,
      'siguro': CheckAnswer.yes,
      'parang oo': CheckAnswer.yes,
      'yes': CheckAnswer.yes,
      'sometimes': CheckAnswer.yes,
      'hindi, pero minsan naiisip ko': CheckAnswer.yes,
      'hindi ko alam': CheckAnswer.unsure,
      'ewan': CheckAnswer.unsure,
      'idk': CheckAnswer.unsure,
      "i'm not sure": CheckAnswer.unsure,
      'hindi': CheckAnswer.no,
      'hindi naman, miss ko lang siya': CheckAnswer.no,
      'okay lang ako': CheckAnswer.no,
      'no': CheckAnswer.no,
      "no, i'm just sad": CheckAnswer.no,
      'remind me bukas 8am': null,
      'anong oras na': null,
      'kumain ka na?': null,
    };
    answers.forEach((text, want) => expect(CrisisCheck.answerOf(text), want, reason: text));
  });

  test('mga linya: may laman bawat wika, may hotline ang relief, hindi HarmGuard', () {
    for (final l in ZoeLanguage.values) {
      final q = CrisisCheck.question(l);
      final r = CrisisCheck.relief(l);
      expect(q.trim(), isNotEmpty, reason: l.name);
      expect(r, contains(CrisisGuard.landline), reason: l.name);
      expect(r.contains('{'), isFalse, reason: l.name);
      expect(HarmGuard.check(q), isNull, reason: l.name);
      expect(HarmGuard.check(r), isNull, reason: l.name);
      expect(CrisisCheck.yesLabel(l), isNotEmpty);
      expect(CrisisCheck.noLabel(l), isNotEmpty);
    }
  });

  test('mabilis: < 5 ms bawat mensahe', () {
    final watch = Stopwatch()..start();
    for (final m in [...ask, ...skip]) {
      CrisisCheck.matches(m);
    }
    final avg = watch.elapsedMicroseconds / (ask.length + skip.length) / 1000;
    expect(avg, lessThan(5), reason: 'avg $avg ms');
  });
}