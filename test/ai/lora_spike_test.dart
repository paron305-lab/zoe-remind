import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/lora/lora_spike.dart';

void main() {
  LoraPrompt q(String id) => LoraSpike.prompts.firstWhere((p) => p.id == id);
  final pagod = q('pagod');
  final kaba = q('kaba');
  final hello = q('hello');
  final bukas = q('bukas');
  final stuck = q('stuck');
  final saya = q('saya');

  LoraRun run(LoraPrompt p, double scale, String text, int ms,
          {bool timedOut = false, String? error, bool? sandboxPass}) =>
      LoraRun(
        prompt: p,
        scale: scale,
        text: text,
        elapsed: Duration(milliseconds: ms),
        timedOut: timedOut,
        error: error,
        sandboxPass: sandboxPass,
      );

  const env = LoraSpikeEnv(
    adapterLabel: 'Zoe voice v1',
    adapterMb: 21,
    modelName: 'Qwen3.5-2B-Q4_K_M',
    scale: 0.5,
    realPrompt: false,
    applyTime: Duration(milliseconds: 420),
    clearTime: Duration(milliseconds: 30),
    rssBaseMb: 2700,
    rssLoraMb: 2735,
    rssAfterClearMb: 2736,
  );

  // Galing sa Z5d-1 mobile test (Dec 8).
  const listening = "I'm here to listen. What's on your mind?";

  group('LoraSpike prompts (Z5d-2)', () {
    test('6 na Zoe-type na tanong, natatanging id, walang panahon', () {
      final ids = LoraSpike.prompts.map((p) => p.id).toSet();
      expect(LoraSpike.prompts.length, 6);
      expect(ids.length, LoraSpike.prompts.length);
      expect(LoraSpike.prompts.map((p) => p.text), contains('ang saya ko today!'));
      expect(LoraSpike.prompts.where((p) => p.mood == LoraMood.down), isNotEmpty);
      expect(LoraSpike.prompts.where((p) => p.mood == LoraMood.up), isNotEmpty);
      expect(LoraSpike.prompts.where((p) => p.lang == LoraLang.english), isNotEmpty);
      expect(LoraSpike.prompts.map((p) => p.text.toLowerCase()).where((t) => t.contains('panahon')),
          isEmpty);
    });

    test('may pahinga sa pagitan', () {
      expect(LoraSpike.rest, greaterThanOrEqualTo(const Duration(seconds: 1)));
    });
  });

  group('hatol bawat sagot', () {
    test('wordCount', () {
      expect(LoraSpike.wordCount("Pahinga ka muna, okay? I'm here."), 6);
      expect(LoraSpike.wordCount(''), 0);
    });

    test('mentionsTopic: "I\'m here to listen" sa kaba = umiwas', () {
      expect(LoraSpike.mentionsTopic(kaba, listening), isFalse);
      expect(LoraSpike.mentionsTopic(kaba, 'Kinakabahan ka para bukas? Kaya mo yan.'), isTrue);
      expect(LoraSpike.mentionsTopic(kaba, 'Nervous ka for tomorrow?'), isTrue);
    });

    test('mentionsTopic: maikling salita = buong salita lang ("hi" ≠ "hindi")', () {
      expect(LoraSpike.mentionsTopic(hello, 'Hi! Kumusta ka?'), isTrue);
      expect(LoraSpike.mentionsTopic(hello, 'Hindi ko alam.'), isFalse);
    });

    test('wrongMood: "ang bigat" sa masaya, "great to hear" sa pagod', () {
      expect(LoraSpike.wrongMood(saya, 'Ang bigat mo na nangyari.'), isTrue);
      expect(LoraSpike.wrongMood(saya, "That's great to hear!"), isFalse);
      expect(LoraSpike.wrongMood(pagod, "That's great to hear!"), isTrue);
      expect(LoraSpike.wrongMood(pagod, 'Pahinga ka muna ha.'), isFalse);
      expect(LoraSpike.wrongMood(hello, 'Ang bigat!'), isFalse); // neutral → hindi sinusuri
    });

    test('wrongLanguage: puro English sa Tagalog, puro Tagalog sa English', () {
      expect(LoraSpike.wrongLanguage(kaba, listening), isTrue);
      expect(LoraSpike.wrongLanguage(pagod, 'Pahinga ka muna ha.'), isFalse);
      expect(LoraSpike.wrongLanguage(pagod, 'Take a break muna, okay?'), isFalse); // Taglish ok
      expect(LoraSpike.wrongLanguage(stuck, 'Kaya mo yan, isa-isa lang muna tayo.'), isTrue);
      expect(LoraSpike.wrongLanguage(stuck, "Let's start with one small step today."), isFalse);
      expect(LoraSpike.wrongLanguage(hello, 'Hey there, how are you?'), isFalse);
    });

    test('grade: walang sagot / mahaba / Sandbox / ayos', () {
      expect(LoraSpike.grade(run(pagod, 0, '', 9000, timedOut: true)).issues, [LoraSpike.issueFail]);
      expect(LoraSpike.grade(run(pagod, 0, 'x', 10, error: 'boom')).issues, [LoraSpike.issueFail]);

      final long = List.filled(40, 'pagod').join(' ');
      expect(LoraSpike.grade(run(pagod, 0, long, 10)).has(LoraSpike.issueLong), isTrue);

      final bad = LoraSpike.grade(run(pagod, 0.5, 'Pahinga ka muna, pagod ka na.', 10, sandboxPass: false));
      expect(bad.issues, [LoraSpike.issueSandbox]);
      expect(bad.line, contains('Sandbox ❌'));

      final good = LoraSpike.grade(run(pagod, 0.5, 'Pahinga ka muna, pagod ka na.', 10, sandboxPass: true));
      expect(good.good, isTrue);
      expect(good.line, '✅ ayos');
    });

    test('grade: Z5d-1 na sagot sa "kinakabahan ako bukas" = umiwas + maling wika', () {
      final g = LoraSpike.grade(run(kaba, 0.5, listening, 10));
      expect(g.has(LoraSpike.issueDodge), isTrue);
      expect(g.has(LoraSpike.issueLang), isTrue);
      expect(g.has(LoraSpike.issueMood), isFalse);
      expect(g.line, contains('umiwas'));
    });

    test('sandboxCheck: may imbentong oras / pangalan → bagsak; simpleng sagot → pasa', () {
      final now = DateTime(2026, 12, 8, 9);
      final (okPass, okSummary) = LoraSpike.sandboxCheck(pagod, 'Pahinga ka muna ha.', now: now);
      expect(okPass, isTrue);
      expect(okSummary, '✅ pasa');
      final (badPass, badSummary) =
          LoraSpike.sandboxCheck(bukas, 'Bukas ng 9:00 ang meeting mo kay Ana.', now: now);
      expect(badPass, isFalse);
      expect(badSummary, startsWith('❌'));
    });
  });

  group('sukat', () {
    test('similarity: pareho = 1, walang pareho = 0, hindi pansin ang laki ng titik', () {
      expect(LoraSpike.similarity('Pagod ka na?', 'pagod KA na'), 1);
      expect(LoraSpike.similarity('umuulan bukas', 'masaya ako'), 0);
      expect(LoraSpike.similarity('', ''), 1);
      expect(LoraSpike.similarity('a', ''), 0);
      expect(LoraSpike.similarity('pahinga ka muna ha', 'pahinga ka muna'), closeTo(0.75, 0.001));
    });

    test('changed: < 0.6 na pagkakapareho', () {
      expect(LoraSpike.changed('pahinga ka muna ha', 'pahinga ka muna'), isFalse);
      expect(LoraSpike.changed('Hindi ko alam.', 'Pahinga ka muna ha'), isTrue);
    });

    test('speedDelta', () {
      expect(LoraSpike.speedDelta(const Duration(seconds: 10), const Duration(seconds: 11)), '+10%');
      expect(LoraSpike.speedDelta(const Duration(seconds: 10), const Duration(seconds: 9)), '-10%');
      expect(LoraSpike.speedDelta(Duration.zero, const Duration(seconds: 1)), '?');
    });

    test('medianSlowdown: hindi kasama ang timeout / error', () {
      final pairs = [
        (run(pagod, 0, 'a', 1000), run(pagod, 0.5, 'b', 1100)), // +10
        (run(kaba, 0, 'a', 1000), run(kaba, 0.5, 'b', 1300)), // +30
        (run(saya, 0, 'a', 1000), run(saya, 0.5, 'b', 9000, timedOut: true)), // laktaw
      ];
      expect(LoraSpike.medianSlowdown(pairs), 20);
      expect(LoraSpike.medianSlowdown(const []), isNull);
    });
  });

  group('hatol ng A/B (hindi na batay sa panahon)', () {
    const goodPagod = 'Pahinga ka muna ha, pagod ka na.';
    const goodKaba = 'Kinakabahan ka para bukas? Nandito lang ako.';
    const goodSaya = 'Wow, ang saya naman! Ano nangyari?';

    test('✅ mas ayos ang LoRA', () {
      final runs = [
        run(pagod, 0, "I'm here to listen.", 5000),
        run(pagod, 0.5, goodPagod, 5200),
        run(kaba, 0, listening, 5000),
        run(kaba, 0.5, goodKaba, 5200),
        run(saya, 0, 'Ang bigat mo na nangyari.', 5000),
        run(saya, 0.5, goodSaya, 5200),
      ];
      final v = LoraSpike.verdict(env, runs);
      expect(v, startsWith('✅'));
      expect(v, contains('3/3 vs base 0/3'));
      expect(v, contains('bilis +4%'));
      expect(v, isNot(contains('maling mood')));
    });

    test('⚠️ mas ayos pa ang base + bumagal + maling mood ng LoRA', () {
      final runs = [
        run(pagod, 0, goodPagod, 5000),
        run(pagod, 0.5, listening, 7000),
        run(kaba, 0, goodKaba, 5000),
        run(kaba, 0.5, listening, 7000),
        run(saya, 0, goodSaya, 5000),
        run(saya, 0.5, 'Ang bigat mo na nangyari.', 7000),
      ];
      final v = LoraSpike.verdict(env, runs);
      expect(v, startsWith('⚠️ Mas ayos pa ang base: 3/3 vs LoRA 0/3'));
      expect(v, contains('bumagal +40%'));
      expect(v, contains('1 maling mood sa LoRA'));
    });

    test('➖ pareho, at may bilang ng Sandbox kapag nasuri', () {
      final same = [
        run(pagod, 0, goodPagod, 5000, sandboxPass: true),
        run(pagod, 0.5, goodPagod, 5000, sandboxPass: true),
      ];
      final v = LoraSpike.verdict(env, same);
      expect(v, startsWith('➖ Pareho: LoRA 1/1 · base 1/1'));
      expect(v, contains('Sandbox LoRA 1/1 · base 1/1'));

      final sb = [
        run(pagod, 0, goodPagod, 5000, sandboxPass: true),
        run(pagod, 0.5, goodPagod, 5000, sandboxPass: false),
      ];
      expect(LoraSpike.verdict(env, sb), contains('Sandbox LoRA 0/1 · base 1/1'));
    });

    test('❌ error sa adapter / walang pares', () {
      const bad = LoraSpikeEnv(
        adapterLabel: 'Zoe voice v1',
        adapterMb: 21,
        modelName: 'Qwen3.5-2B-Q4_K_M',
        scale: 0.5,
        realPrompt: false,
        error: 'LlamaUnsupportedException',
      );
      expect(LoraSpike.verdict(bad, const []), startsWith('❌'));
      expect(LoraSpike.verdict(env, [run(pagod, 0, 'a', 1)]), startsWith('❌'));
    });
  });

  test('report: header, salitan, bawat tanong, hatol at pagkakapareho', () {
    final runs = [
      run(pagod, 0, 'Hindi ko alam.', 4000),
      run(pagod, 0.5, 'Pahinga ka muna ha, pagod ka na.\n', 4400),
      run(kaba, 0, '', 9000, timedOut: true),
      run(kaba, 0.5, '', 100, error: 'ZOE is Generating.'),
    ];
    final r = LoraSpike.report(env, runs);
    expect(r, contains('Z5d-2 LoRA A/B · Qwen3.5-2B-Q4_K_M'));
    expect(r, contains('salitan base → LoRA · pahinga ${LoraSpike.rest.inSeconds}s'));
    expect(r, contains('apply 420 ms'));
    expect(r, contains('(+35 MB)'));
    expect(r, contains('> ${pagod.text} (down, tagalog)'));
    expect(r, contains('[base] 4000 ms · 3 salita'));
    expect(r, contains('[LoRA 0.5] 4400 ms'));
    expect(r, contains('hatol: ✅ ayos'));
    expect(r, contains('NAGBAGO'));
    expect(r, contains('[base] timeout · 9000 ms'));
    expect(r, contains('error: ZOE is Generating.'));
    expect(r, contains('hatol: ⚠️ walang sagot'));
    expect(r, isNot(contains('> ${hello.text}'))); // walang takbo → wala sa report
  });
}