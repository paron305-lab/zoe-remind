import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/item_guess.dart';

/// Takbuhin:  flutter test test/hope/item_guess_test.dart
///
/// ZoeHope H3b — ItemGuess:
///   • answer(): sagot sa "Ano 'yung uunahin mo?" — lahat ng 348 item ng
///     assets_src/hope/answers/h3.json (H3a)
///   • guess() / fromTexts(): hula mula sa kuwento (maingat — walang hula kapag
///     nararamdaman / pangkalahatan lang)
void main() {
  final h3 = jsonDecode(File('assets_src/hope/answers/h3.json').readAsStringSync()) as Map<String, dynamic>;
  final items = [for (final x in h3['items'] as List) x as Map<String, dynamic>];

  test('h3.json: may mga item (H3a)', () {
    expect(items.length, greaterThanOrEqualTo(300));
  });

  test('answer(): lahat ng item ng h3.json', () {
    final miss = <String>[];
    for (final x in items) {
      final got = ItemGuess.answer(x['text'] as String);
      if (got != x['item']) miss.add('${x['lang']} "${x['text']}" → $got (dapat "${x['item']}")');
    }
    expect(miss, isEmpty, reason: miss.take(20).join('\n'));
  });

  group('answer()', () {
    test('pinapanatili ang titik ng user, walang bantas', () {
      expect(ItemGuess.answer('Yung Thesis!!'), 'Thesis');
      expect(ItemGuess.answer('siguro yung email kay boss.'), 'email kay boss');
    });

    test('hindi item: tanong, walang laman, "sige", "ewan", mahaba', () {
      expect(ItemGuess.answer('ano ba dapat?'), isNull);
      expect(ItemGuess.answer('   '), isNull);
      expect(ItemGuess.answer('sige'), isNull);
      expect(ItemGuess.answer('hindi ko alam'), isNull);
      expect(ItemGuess.answer('lahat'), isNull);
      expect(
          ItemGuess.answer('hindi ko alam kung saan ako magsisimula kasi sobrang dami talaga ng gagawin'), isNull);
    });

    test('≤ 40 letra (putol sa salita)', () {
      final a = ItemGuess.answer('yung presentation para sa quarterly review ng buong department namin')!;
      expect(a.length, lessThanOrEqualTo(ItemGuess.maxChars));
      expect(a.startsWith('presentation para sa quarterly'), isTrue);
    });
  });

  group('guess() — hula mula sa kuwento', () {
    const cases = <String, String?>{
      'di ko pa nasisimulan yung report': 'report',
      'stressed ako sa thesis ko': 'thesis',
      'I keep putting off my math homework': 'math homework',
      'tinatamad ako gawin yung labada': 'labada',
      "I haven't started the presentation yet": 'presentation',
      'yung mga reports ko hindi pa tapos': 'reports',
      'gusto ko bumalik sa gym': 'gym',
      'procrastinating on my thesis again': 'thesis',
      // walang bagay / pangkalahatan / nararamdaman → null (magtatanong si Zoe)
      'ang dami kong gagawin, di ko alam uunahin': null,
      'pagod na pagod ako sa trabaho': null,
      'ang hirap ng math': null,
      'the deadline is tomorrow': null,
      'nahihirapan ako sa sarili ko': null,
      'sobrang dami ng tasks ko sa office': null,
      'ang bigat ng araw ko': null,
      "I'm so tired from work": null,
    };
    cases.forEach((text, want) {
      test('"$text" → $want', () => expect(ItemGuess.guess(text), want));
    });

    test('fromTexts: pinakabago muna; walang tumama → null', () {
      expect(ItemGuess.fromTexts(['sige', 'plano na lang', 'di ko pa nasisimulan yung report']), 'report');
      expect(ItemGuess.fromTexts(['yung slides pala', 'di ko pa nasisimulan yung report']), 'slides');
      expect(ItemGuess.fromTexts(['sige', 'ang dami kong gagawin']), isNull);
      expect(ItemGuess.fromTexts(const []), isNull);
    });
  });

  test('cap()', () {
    expect(ItemGuess.cap('report'), 'Report');
    expect(ItemGuess.cap('Report'), 'Report');
    expect(ItemGuess.cap(''), '');
  });

  // ───────────── H4b ─────────────
  test('H4b answer(): "it\'s about / tungkol sa / about sa" + items ng h4.json (walang "my …" / "… ko")', () {
    final h4 = jsonDecode(File('assets_src/hope/answers/h4.json').readAsStringSync()) as Map<String, dynamic>;
    final miss = <String>[];
    var n = 0;
    for (final x in [for (final i in h4['items'] as List) i as Map<String, dynamic>]) {
      final want = x['item'] as String;
      // Sinasadya mula H3: tinatanggal ng ItemGuess ang "my" sa unahan at "ko" sa dulo.
      if (want.startsWith('my ') || want.endsWith(' ko')) continue;
      n++;
      final got = ItemGuess.answer(x['text'] as String);
      if (got != want) miss.add('${x['lang']} "${x['text']}" → $got (dapat "$want")');
    }
    expect(n, greaterThanOrEqualTo(280));
    expect(miss, isEmpty, reason: miss.take(20).join('\n'));
    expect(ItemGuess.answer("it's about the job offer"), 'job offer');
    expect(ItemGuess.answer('tungkol sa meeting kanina'), 'meeting kanina');
  });

  test('H4b person(): tao lang para sa "Kumustahin si {item}"', () {
    expect(ItemGuess.person('si mama'), 'mama');
    expect(ItemGuess.person('kay Ana siguro'), 'Ana');
    expect(ItemGuess.person('tawagan si kuya'), 'kuya');
    expect(ItemGuess.person('my best friend'), 'best friend');
    expect(ItemGuess.person('si mama?'), isNull);
    expect(ItemGuess.person('wala'), isNull);
  });
}