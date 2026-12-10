import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';

/// Takbuhin:  flutter test test/hope/topic_detector_test.dart
///
/// ZoeHope H2a — TopicDetector nang walang database / model:
///   • keywords (EN / TL / Taglish), ibang tao, "I'll be back", negation-ish
///   • FTS layer gamit ang pekeng phrase source
///   • e5 layer gamit ang pekeng neighbors (sigurado / tugma / hindi sigurado)
///   • kandidato kapag hindi sigurado
class _Phrases implements PhraseSource {
  _Phrases(this.list);
  final List<PhraseHit> list;

  @override
  Future<List<PhraseHit>> match(List<String> tokens) async => [
        for (final p in list)
          if (tokens.any((t) => TopicRules.tokens(TopicRules.normalize(p.text)).contains(t))) p,
      ];
}

class _E5 implements PhraseNeighbors {
  _E5(this.map);
  final Map<String, double>? map;
  var calls = 0;

  @override
  Future<Map<String, double>?> nearest(String text) async {
    calls++;
    return map;
  }
}

void main() {
  final kw = TopicDetector();

  Future<String?> topic(String text) async => (await kw.detect(text)).topic;

  group('normalize / tokens', () {
    test('maliit na titik, pinaikling ulit, walang bantas', () {
      expect(TopicRules.normalize('Pagooood na AKO!!! 😩'), 'pagod na ako');
      expect(TopicRules.normalize("I’m back, guys."), "i'm back guys");
    });
    test('walang stop words, ≥ 3 titik', () {
      expect(TopicRules.tokens('ang dami ko pa ng gagawin'), ['dami', 'gagawin']);
    });
  });

  group('keywords', () {
    test('overwhelmed', () async {
      expect(await topic('ang dami kong gagawin ngayong linggo'), 'overwhelmed');
      expect(await topic("I'm so overwhelmed with work"), 'overwhelmed');
      expect(await topic('tambak ang tasks ko sa work'), 'overwhelmed');
    });
    test('procrastination', () async {
      expect(await topic("I keep putting it off"), 'procrastination');
      expect(await topic('di ko pa nasisimulan ang report'), 'procrastination');
      expect(await topic('nag-procrastinate na naman ako'), 'procrastination');
    });
    test('work_tired: pagod + trabaho', () async {
      expect(await topic('pagod na pagod ako sa trabaho'), 'work_tired');
      expect(await topic('work drained me today'), 'work_tired');
      expect(await topic('drained ako after shift'), 'work_tired');
    });
    test('self_doubt', () async {
      expect(await topic("I'm not good enough for this"), 'self_doubt');
      expect(await topic('feeling ko fraud ako'), 'self_doubt');
      expect(await topic('nagdududa ako sa sarili ko'), 'self_doubt');
    });
    test('comeback', () async {
      expect(await topic("I'm back at the gym after a month"), 'comeback');
      expect(await topic('start ulit ako sa diet bukas'), 'comeback');
      expect(await topic('fresh start this week'), 'comeback');
    });
    test('walang topic: pagod lang, ibang tao, "I\'ll be back", small talk', () async {
      expect(await topic('pagod na ako'), isNull);
      expect(await topic("I'm tired"), isNull);
      expect(await topic("I'll be back in five minutes"), isNull);
      expect(await topic('babalik ako mamaya'), isNull);
      expect(await topic('my sister is starting school again'), isNull);
      expect(await topic('hi zoe kumusta ka?'), isNull);
    });
    test('layer = keyword, may hits', () async {
      final r = await kw.detect('overwhelmed na ako');
      expect(r.layer, TopicLayer.keyword);
      expect(r.hits['overwhelmed'], isNotEmpty);
    });
  });

  group('FTS layer (pekeng phrase source)', () {
    final d = TopicDetector(
      phrases: _Phrases(const [
        PhraseHit(1, 'comeback', 'gusto kong ibalik ang routine ko'),
        PhraseHit(2, 'overwhelmed', 'ang gulo ng isip ko sa dami'),
      ]),
    );
    test('≥ 2 parehong salita → FTS', () async {
      final r = await d.detect('gusto kong ibalik ang routine');
      expect(r.topic, 'comeback');
      expect(r.layer, TopicLayer.fts);
      expect(r.fts['comeback'], greaterThan(0.79));
    });
    test('1 salita lang → hindi binibilang', () async {
      final r = await d.detect('routine');
      expect(r.topic, isNull);
      expect(r.fts, isEmpty);
    });
  });

  group('e5 layer (pekeng neighbors)', () {
    test('mataas at malayo sa pangalawa → e5', () async {
      final e5 = _E5({'self_doubt': 0.91, 'overwhelmed': 0.86});
      final r = await TopicDetector(neighbors: e5).detect('parang ang bobo ko talaga sa lahat');
      expect(r.topic, 'self_doubt');
      expect(r.layer, anyOf(TopicLayer.e5, TopicLayer.keyword));
    });
    test('mababa pero tugma sa pahiwatig ng keywords → e5', () async {
      final e5 = _E5({'overwhelmed': 0.86, 'work_tired': 0.85});
      // "deadline" = pahiwatig lang (1) → hindi sigurado sa keywords
      final r = await TopicDetector(neighbors: e5).detect('yung deadline na yan hay');
      expect(r.topic, 'overwhelmed');
      expect(r.layer, TopicLayer.e5);
    });
    test('mababa at magkalapit → hindi sigurado, may kandidato', () async {
      final e5 = _E5({'overwhelmed': 0.84, 'work_tired': 0.835, 'comeback': 0.70});
      final r = await TopicDetector(neighbors: e5).detect('grabe today');
      expect(r.topic, isNull);
      expect(r.layer, TopicLayer.unsure);
      expect(r.candidates, ['overwhelmed', 'work_tired']);
    });
    test('walang e5 (null) / useE5 false → hindi tinatawag / walang epekto', () async {
      final none = _E5(null);
      final r = await TopicDetector(neighbors: none).detect('grabe today');
      expect(r.topic, isNull);
      expect(r.e5, isNull);
      final off = _E5({'overwhelmed': 0.99});
      final r2 = await TopicDetector(neighbors: off).detect('grabe today', useE5: false);
      expect(r2.topic, isNull);
      expect(off.calls, 0);
    });
    test('sigurado na ang keywords → hindi na tinatawag ang e5', () async {
      final e5 = _E5({'comeback': 0.99});
      final r = await TopicDetector(neighbors: e5).detect('overwhelmed na ako sa dami ng tasks');
      expect(r.topic, 'overwhelmed');
      expect(e5.calls, 0);
    });
  });

  test('pickE5: mga hangganan', () {
    expect(TopicDetector.pickE5({'a': 0.90, 'b': 0.80}, null, sure: 0.88, margin: 0.015), 'a');
    expect(TopicDetector.pickE5({'a': 0.89, 'b': 0.885}, null, sure: 0.88, margin: 0.015), isNull);
    expect(TopicDetector.pickE5({'a': 0.86, 'b': 0.80}, 'a', sure: 0.88, agree: 0.85), 'a');
    expect(TopicDetector.pickE5({'a': 0.86, 'b': 0.80}, 'b', sure: 0.88, agree: 0.85), isNull);
    expect(TopicDetector.pickE5({}, 'a'), isNull);
  });
}