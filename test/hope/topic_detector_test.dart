import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';

/// Takbuhin:  flutter test test/hope/topic_detector_test.dart
///
/// ZoeHope H2a + H4b — TopicDetector nang walang database / model:
///   • keywords (EN / TL / Taglish), ibang tao, "I'll be back", negation-ish
///   • H4b: 9 Wave 2 topics, tie-break ng magkalapit, ibang tao → laging hindi sigurado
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

  group('H4b — Wave 2 keywords', () {
    test('14 topics, pareho ng zoe_hope.db', () {
      expect(TopicRules.topics, hasLength(14));
      expect(TopicRules.wave2, hasLength(9));
      for (final t in TopicRules.topics) {
        expect(TopicRules.rules[t], isNotEmpty, reason: t);
        expect(TopicRules.defaultTone[t], isNotNull, reason: t);
      }
    });
    test('focus_study', () async {
      expect(await topic('hindi talaga ako makapag-focus sa pag-aaral ngayon'), 'focus_study');
      expect(await topic('my mind keeps wandering when I study for my exam'), 'focus_study');
    });
    test('sleep_habits', () async {
      expect(await topic('puyat na naman ako, sira na body clock ko'), 'sleep_habits');
      expect(await topic('I always sleep at 3 AM, my sleep schedule is a mess'), 'sleep_habits');
    });
    test('decision', () async {
      expect(await topic('di ko alam kung tatanggapin ko yung job offer'), 'decision');
      expect(await topic('should I move to Cebu or stay here?'), 'decision');
    });
    test('motivation_low', () async {
      expect(await topic('wala akong gana sa kahit ano lately'), 'motivation_low');
      expect(await topic("I've been so unmotivated this month"), 'motivation_low');
    });
    test('big_day_tomorrow', () async {
      expect(await topic('may interview ako bukas, kinakabahan ako'), 'big_day_tomorrow');
      expect(await topic("my thesis defense is tomorrow and I'm nervous"), 'big_day_tomorrow');
    });
    test('comparison', () async {
      expect(await topic('lahat ng ka-batch ko may trabaho na, ako wala pa'), 'comparison');
      expect(await topic('I keep comparing my life to my friends'), 'comparison');
    });
    test('lonely', () async {
      expect(await topic('wala akong makausap, mag-isa lang ako lagi'), 'lonely');
      expect(await topic('I feel so lonely these days'), 'lonely');
    });
    test('boss_coworker ("my boss … me" = tungkol sa user)', () async {
      expect(await topic('pinagalitan ako ng boss ko sa harap ng lahat'), 'boss_coworker');
      expect(await topic('my coworker keeps taking credit for my work'), 'boss_coworker');
      expect(await topic('my boss yelled at me today'), 'boss_coworker');
    });
    test('small_win', () async {
      expect(await topic('nakapasa ako sa board exam!'), 'small_win');
      expect(await topic('I got the job!'), 'small_win');
      expect(await topic('natapos ko na sa wakas ang thesis ko!'), 'small_win');
    });
    test('tie-break: magkalapit na topic', () async {
      // "smarter" = kakayahan → self_doubt (hindi comparison)
      expect(await topic('I feel like everyone is smarter than me'), 'self_doubt');
      // gana + pagsisimula → procrastination (hindi motivation_low)
      expect(await topic('wala akong drive mag-start ng report'), 'procrastination');
      // "alin ang uunahin" → overwhelmed (hindi decision)
      expect(await topic('di ko alam alin ang uunahin, ang dami kong gagawin'), 'overwhelmed');
      final r = await kw.detect('wala akong drive mag-start ng report');
      expect(r.keyword['motivation_low'], 1); // pahiwatig na lang
    });
    test('walang topic: ibang tao, masayang pag-iisa, panalo ng iba, "work out"', () async {
      expect(await topic('may exam bukas yung kapatid ko'), isNull);
      expect(await topic('my brother has an interview tomorrow'), isNull);
      expect(await topic('mag-isa akong nanood ng sine, ang saya'), isNull);
      expect(await topic("my friend got promoted, I'm happy for her"), isNull);
      expect(await topic("I'm motivated to work out today"), isNull);
      expect(await topic('my boss is nice'), isNull);
    });
    test('ibang tao lang → hindi sigurado kahit sa FTS / e5 (may kandidato pa rin)', () async {
      final d = TopicDetector(
        phrases: _Phrases(const [PhraseHit(1, 'big_day_tomorrow', 'may exam ako bukas kinakabahan')]),
        neighbors: _E5({'big_day_tomorrow': 0.95}),
      );
      final r = await d.detect('may exam bukas yung kapatid ko');
      expect(r.topic, isNull);
      expect(r.layer, TopicLayer.unsure);
      expect(r.candidates, contains('big_day_tomorrow'));
      expect(TopicRules.aboutOther(TopicRules.normalize('may exam bukas yung kapatid ko')), isTrue);
      expect(TopicRules.aboutOther(TopicRules.normalize('my boss yelled at me')), isFalse);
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