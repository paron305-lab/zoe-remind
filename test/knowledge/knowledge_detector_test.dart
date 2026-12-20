import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_follow.dart';

/// Takbuhin:  flutter test test/knowledge/knowledge_detector_test.dart
///
/// H6b — KnowledgeDetector (PURE): tanong ba ng kaalaman, anong type, aling
/// salita, personal ba, malinaw ba. + KnowledgeFollow ("dagdag pa", "bakit?").
void main() {
  group('tanong ng kaalaman', () {
    const cases = <String, String?>{
      'sino si Lapu-Lapu?': 'who',
      'ano ang photosynthesis?': 'what',
      'kailan nangyari ang EDSA?': 'when',
      'saan ang Mayon?': 'where',
      'bakit asul ang langit?': 'why',
      'paano kunin ang area ng bilog?': 'how',
      'ano ang ibig sabihin ng bayanihan?': 'define',
      'ano ang pagkakaiba ng virus at bacteria?': 'compare',
      'what is inflation?': 'what',
      'who was Jose Rizal?': 'who',
      'when did World War 2 end?': 'when',
      'how do vaccines work?': 'how',
      'what does GDP mean?': 'define',
      'difference between weather and climate': 'compare',
      'can you explain compound interest?': 'what',
      'alam mo ba kung sino si Bonifacio?': 'who',
      'what is the effect of inflation on savings?': 'effects',
      'is 0 an even number?': null,
      'odd ba o even ang zero': null,
      'ano gagawin kapag may lindol?': 'how',
    };
    for (final e in cases.entries) {
      test('"${e.key}" → ${e.value}', () {
        final ask = KnowledgeDetector.read(e.key);
        expect(ask, isNotNull, reason: e.key);
        expect(ask!.type, e.value, reason: '$ask');
        expect(ask.asked, isTrue);
        expect(ask.terms, isNotEmpty);
      });
    }
  });

  group('"explain … to me", "turuan mo ako ng …" → tanong, hindi personal', () {
    for (final q in [
      'Algebra explain to me',
      'explain photosynthesis to me',
      'turuan mo ako ng algebra',
      'ipaliwanag mo sa akin ang algebra',
      'teach me algebra',
      'can you teach me fractions',
    ]) {
      test(q, () {
        final ask = KnowledgeDetector.read(q)!;
        expect(ask.asked, isTrue);
        expect(ask.personal, isFalse);
        expect(ask.clear, isTrue);
        expect(ask.type, 'what');
      });
    }
    test('pero "remind me…" / "tell me my schedule" → hindi Knowledge', () {
      expect(KnowledgeDetector.read('remind me to study algebra'), isNull);
      expect(KnowledgeDetector.read('tell me my schedule'), isNull);
    });
  });

  test('pambungad na tinatanggal ("can you explain", "alam mo ba kung")', () {
    expect(KnowledgeDetector.read('can you explain inflation?')!.terms, ['inflation']);
    expect(KnowledgeDetector.read('alam mo ba kung sino si Bonifacio?')!.terms, ['bonifacio']);
    expect(KnowledgeDetector.read('tell me about the renaissance')!.terms, ['renaissance']);
  });

  test('"ibig sabihin" ay hindi paksa, pero ang "pag-ibig" ay paksa', () {
    expect(KnowledgeDetector.read('ano ang ibig sabihin ng bayanihan?')!.terms, ['bayanihan']);
    expect(KnowledgeDetector.read('ano ang pag-ibig fund?')!.terms, containsAll(['ibig', 'fund']));
  });

  test('acronym na pinaiikli ng TextNormalizer ay naibabalik (KKK, SSS)', () {
    expect(KnowledgeDetector.read('ano ang KKK?')!.terms, contains('kkk'));
    expect(KnowledgeDetector.read('para saan ang SSS?')!.terms, contains('sss'));
  });

  group('paksa lang (walang tanong na salita) → topic, mahigpit', () {
    for (final q in ['kabisera ng japan', 'first philippine president', 'great charter of 1215']) {
      test(q, () {
        final ask = KnowledgeDetector.read(q)!;
        expect(ask.asked, isFalse);
        expect(ask.clear, isFalse, reason: 'walang "Wala pa akong alam" sa paksang walang tanong');
        expect(ask.strict, isTrue);
      });
    }
    for (final q in ['pagod ako', 'kape mamaya', 'ang init', 'good morning zoe', 'ok lang']) {
      test('hindi: "$q"', () => expect(KnowledgeDetector.read(q), isNull));
    }
  });

  group('personal → notes muna (hindi malinaw)', () {
    for (final q in [
      'ano ang wifi password ko?',
      'kailan ang check-up ni mama namin?',
      'what did I eat yesterday?',
      'magkano ang sweldo ko?',
    ]) {
      test(q, () {
        final ask = KnowledgeDetector.read(q);
        if (ask == null) return; // ok din: hindi tanong ng kaalaman
        expect(ask.personal, isTrue, reason: '$ask');
        expect(ask.clear, isFalse);
      });
    }
    test('"how do I round 347?" ay pangkalahatan (hindi personal)', () {
      final ask = KnowledgeDetector.read('how do I round 347 to the nearest ten?')!;
      expect(ask.personal, isFalse);
      expect(ask.clear, isTrue);
    });
  });

  group('hindi Knowledge', () {
    for (final q in [
      'remind me to drink water at 3pm',
      'i-note mo na wifi password ay abc123',
      'tandaan mo na allergic ako sa hipon',
      'sino ka?',
      'ano pangalan mo?',
      'ano ang paborito mong kanta?',
      'are you a robot?',
      'anong oras na?',
      'ano balita?',
      'ano gagawin ko bukas?',
      'what is the weather today?',
      'ano score ng gilas kagabi?',
      'how to make a bomb?',
      'gusto ko nang mamatay',
      '',
    ]) {
      test('"$q"', () => expect(KnowledgeDetector.read(q), isNull, reason: '${KnowledgeDetector.read(q)}'));
    }
    test('sobrang haba (kuwento) → hindi', () {
      expect(KnowledgeDetector.read('ano ${'mahabang kuwento ' * 12}?'), isNull);
    });
  });

  test('opinyon → hindi malinaw (walang "Wala pa akong alam")', () {
    final ask = KnowledgeDetector.read('who is the best kpop group?')!;
    expect(ask.opinion, isTrue);
    expect(ask.clear, isFalse);
  });

  group('payo / paraan (mobile test Dec 20)', () {
    test('"how to budget my money" → paraan, hindi personal', () {
      final ask = KnowledgeDetector.read('How to budget my money')!;
      expect(ask.personal, isFalse);
      expect(ask.type, 'how');
      expect(ask.care, 'finance');
      expect(ask.advice, isFalse);
    });
    test('"paano ko i-budget ang sweldo ko" → paraan', () {
      expect(KnowledgeDetector.read('paano ko i-budget ang sweldo ko')!.personal, isFalse);
    });
    for (final q in [
      'Give me some best advice in financial',
      'bigyan mo ako ng payo sa pera',
      'give me tips on saving money',
      'should i invest in crypto?',
      'dapat ba akong mangutang?',
    ]) {
      test('payo sa pera: "$q"', () {
        final ask = KnowledgeDetector.read(q)!;
        expect(ask.advice, isTrue, reason: '$ask');
        expect(ask.care, 'finance', reason: '$ask');
        expect(ask.opinion, isFalse);
        expect(ask.strict, isTrue);
      });
    }
    test('payo sa kalusugan / batas', () {
      expect(KnowledgeDetector.read('give me advice on my health')!.care, 'health');
      expect(KnowledgeDetector.read('any advice about my legal case?')!.care, 'legal');
    });
    test('ibang payo → walang care (ZoeHope / dating daan)', () {
      final ask = KnowledgeDetector.read('give me advice about my relationship')!;
      expect(ask.advice, isTrue);
      expect(ask.care, isNull);
    });
    test('"how much is my salary?" → personal pa rin', () {
      expect(KnowledgeDetector.read('how much is my salary?')!.personal, isTrue);
    });
  });

  test('asPersonal → mahigpit', () {
    final ask = KnowledgeDetector.read('ano ang inflation?')!.asPersonal();
    expect(ask.personal, isTrue);
    expect(ask.clear, isFalse);
    expect(ask.terms, ['inflation']);
  });

  group('KnowledgeFollow', () {
    const cases = <String, KnowledgeFollowKind?>{
      'dagdag pa': KnowledgeFollowKind.more,
      'tell me more': KnowledgeFollowKind.more,
      'ano pa?': KnowledgeFollowKind.more,
      'bakit?': KnowledgeFollowKind.why,
      'why': KnowledgeFollowKind.why,
      'paano?': KnowledgeFollowKind.how,
      'kailan yun?': KnowledgeFollowKind.when,
      'kelan?': KnowledgeFollowKind.when,
      'sino siya?': KnowledgeFollowKind.who,
      'saan?': KnowledgeFollowKind.where,
      'bakit asul ang langit?': null,
      'paano kunin ang area?': null,
      'salamat': null,
    };
    for (final e in cases.entries) {
      test('"${e.key}" → ${e.value}', () => expect(KnowledgeFollow.read(e.key), e.value));
    }
    test('typeFor', () {
      expect(KnowledgeFollow.typeFor(KnowledgeFollowKind.when), 'when');
      expect(KnowledgeFollow.typeFor(KnowledgeFollowKind.more), isNull);
    });
  });

  // Pang-hulí lang ng sobrang bagal (hal. regex na sumasabog). Sa PC na
  // sabay-sabay ang test (Windows, debug JIT) ~3 ms; sa Linux < 1 ms.
  test('mabilis (< 10 ms bawat tanong)', () {
    for (var i = 0; i < 50; i++) {
      KnowledgeDetector.read('warm up $i?');
    }
    final sw = Stopwatch()..start();
    for (var i = 0; i < 500; i++) {
      KnowledgeDetector.read('ano ang pagkakaiba ng virus at bacteria? $i');
    }
    expect(sw.elapsedMicroseconds / 500, lessThan(10000));
  });
}