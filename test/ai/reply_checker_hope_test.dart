import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/rag_models.dart';

/// Takbuhin:  flutter test test/ai/reply_checker_hope_test.dart
///
/// ZoeHope H3c — Sandbox para kay Qwen sa ZoeHope (Plus):
///   • [hope] na linya sa pack (ContextPack.forHope): u + m + hope lang
///   • remix: hope_long · hope_advice_in_listen · hope_question_close · leak ng label
///   • steps: 3 linya · ≤ 40 letra · wika · walang imbento / pera / gamot / tao /
///     panganib · hindi inuulit ang item · runSteps (timeout / blocked)
void main() {
  // Sabado, Dec 12 2026, 8 PM.
  final now = DateTime(2026, 12, 12, 20, 0);
  const msg = 'pagod na pagod ako sa trabaho';
  const listenScript = 'Ang bigat ng araw mo sa trabaho. Nandito lang ako, makikinig ako.';
  const closeScript = 'Nandito lang ako kapag kailangan mo ulit. 💜';

  MemoryItem mem(int id, String content, {FactKind kind = FactKind.general, String? value}) {
    final t = now.subtract(const Duration(days: 10));
    return MemoryItem(
      id: id,
      content: content,
      kind: kind,
      value: value,
      importance: 3,
      createdAt: t,
      updatedAt: t,
    );
  }

  final meeting = RetrievalHit(
    doc: RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 9,
      title: 'Meeting kay boss',
      text: '',
      date: '2026-12-13',
      time: '09:00',
      updatedAt: now,
    ),
    score: 1,
    matched: 1,
    matchedInTitle: 0,
  );

  final base = ContextPack.build(
    '$msg, may meeting pa bukas',
    now: now,
    memories: [mem(1, 'Tawagin akong AC', kind: FactKind.nickname, value: 'AC')],
    hits: [meeting],
  );

  ContextPack packFor(String step, String line) => base.forHope(
        topic: 'work_tired',
        step: step,
        userTone: 'tired',
        zoeMood: 'gentle',
        line: line,
      );

  SandboxVerdict check(String reply, {String step = 'listen', String script = listenScript}) =>
      ReplyChecker.check(
        reply,
        pack: packFor(step, script),
        message: msg,
        now: now,
        hope: HopeCheck(step: step, script: script),
      );

  group('ContextPack.forHope', () {
    test('u + [hope] lang — walang s1 / mood (walang bagong facts sa remix)', () {
      expect(base.ids, containsAll(['u', 'mood', 's1']));
      final p = packFor('listen', listenScript);
      expect(p.ids, ['u', 'hope']);
      expect(p.hope!.kind, PackFactKind.hope);
      expect(
        p.toPrompt(),
        '[u] name: AC\n'
        '[hope] topic: work_tired · step: listen · user: tired · zoe: gentle · line: "$listenScript"',
      );
    });

    test('crisis na pack → blocked pa rin', () {
      final p = ContextPack.crisis.forHope(
          topic: 'work_tired', step: 'listen', userTone: 'tired', zoeMood: 'gentle', line: listenScript);
      expect(p.blocked, isTrue);
      expect(p.toPrompt(), isEmpty);
    });

    test('mahabang linya → pinuputol; panipi → apostrophe', () {
      final p = packFor('listen', 'Sabi nga nila "kaya mo yan" ${'at ' * 120}');
      final line = p.hope!.text;
      expect(line, isNot(contains('"kaya')));
      expect(line.length, lessThan(ContextPack.hopeLineChars + 80));
    });
  });

  group('remix — pasa', () {
    test('ibang salita, parehong ibig sabihin, may pangalan na nasa pack', () {
      final v = check('Ang bigat talaga ng trabaho mo ngayon, AC. Nandito lang ako 💜');
      expect(v.passed, isTrue, reason: '$v');
    });

    test('"kapag kailangan mo" sa listen ay hindi payo', () {
      final v = check('Nandito lang ako kapag kailangan mo ng kausap 💜');
      expect(v.passed, isTrue, reason: '$v');
    });

    test('payo sa advice step → OK (hindi listen)', () {
      const advice = 'Isa-isa lang. Pahinga muna, saka unahin ang pinakamaliit.';
      final v = check('Dapat magpahinga ka muna, saka isa-isa lang.', step: 'advice', script: advice);
      expect(v.codes, isNot(contains('hope_advice_in_listen')), reason: '$v');
    });

    test('close na may "…ha?" / "okay?" sa dulo → hindi bagong tanong', () {
      expect(check('Nandito lang ako palagi, ha?', step: 'close', script: closeScript).passed, isTrue);
      expect(check('Nandito lang ako, okay? 💜', step: 'close', script: closeScript).passed, isTrue);
    });
  });

  group('remix — bagsak', () {
    test('hope_long: > 1.8× ng script', () {
      final limit = (listenScript.length * ReplyChecker.hopeMaxRatio).ceil();
      final reply = 'Ang bigat talaga ng araw mo sa trabaho ngayon. '
          'Nandito lang ako para makinig sa lahat ng gusto mong ikuwento. '
          'Hindi ka nag-iisa dito, kasama mo ako ngayong gabi.';
      expect(reply.length, greaterThan(limit));
      expect(check(reply).codes, contains('hope_long'));
    });

    test('hope_long: > 220 letra kahit mahaba ang script', () {
      final script = 'Ang bigat. ' * 20; // 220 letra → limit 220
      final reply = '${'Ang bigat talaga, ' * 12}nandito lang ako.';
      expect(reply.length, greaterThan(ReplyChecker.hopeMaxChars));
      expect(reply.length, lessThanOrEqualTo(ReplyChecker.maxChars));
      expect(check(reply, script: script).codes, contains('hope_long'));
    });

    test('hope_advice_in_listen: "dapat…", "try mo", "you should"', () {
      expect(check('Dapat magpahinga ka muna ngayong gabi.').codes, contains('hope_advice_in_listen'));
      expect(check('Try mo munang matulog nang maaga.').codes, contains('hope_advice_in_listen'));
      expect(check('You should take a short break first.').codes, contains('hope_advice_in_listen'));
    });

    test('hope_question_close: bagong tanong sa close', () {
      final v = check('Nandito lang ako palagi. Ano pa ang gumugulo sa isip mo?', step: 'close', script: closeScript);
      expect(v.codes, contains('hope_question_close'));
    });

    test('tanong sa listen → hindi hope_question_close', () {
      final v = check('Ang bigat niyan. Gusto mo bang ikuwento pa?');
      expect(v.codes, isNot(contains('hope_question_close')));
    });

    test('lumabas ang label ng [hope] → leak', () {
      expect(check('step: listen — nandito lang ako').codes, contains('leak'));
      expect(check('[hope] Nandito lang ako.').codes, contains('leak'));
      expect(check('line: Ang bigat ng araw mo').codes, contains('leak'));
    });

    test('lahat ng lumang bantay ay gumagana pa rin (imbentong oras / hotline)', () {
      expect(check('Pahinga ka, may meeting ka bukas ng 10:00.').codes, contains('invented_time'));
      expect(check('Tawagan mo ang hotline 1553.').codes, contains('hotline'));
    });

    test('walang hope → walang hope rules (Z2 gaya ng dati)', () {
      final v = ReplyChecker.check('Dapat magpahinga ka muna ngayong gabi.', pack: base, message: msg, now: now);
      expect(v.codes, isNot(contains('hope_advice_in_listen')));
    });
  });

  group('run (remix)', () {
    test('bagsak sa hope rule → script line', () async {
      final r = await ReplyChecker.run(
        message: msg,
        pack: packFor('listen', listenScript),
        fallback: listenScript,
        ask: () => Stream.value('Dapat magpahinga ka muna.'),
        now: now,
        hope: const HopeCheck(step: 'listen', script: listenScript),
      );
      expect(r.fromQwen, isFalse);
      expect(r.text, listenScript);
      expect(r.codes, contains('hope_advice_in_listen'));
    });

    test('pasa → sagot ni Qwen', () async {
      final r = await ReplyChecker.run(
        message: msg,
        pack: packFor('listen', listenScript),
        fallback: listenScript,
        ask: () => Stream.fromIterable(['Ang bigat ng trabaho mo, ', 'nandito lang ako 💜']),
        now: now,
        hope: const HopeCheck(step: 'listen', script: listenScript),
      );
      expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
      expect(r.text, 'Ang bigat ng trabaho mo, nandito lang ako 💜');
    });
  });

  group('steps — pasa', () {
    test('may numero → 3 hakbang na walang numero', () {
      final v = ReplyChecker.checkSteps('1. Buksan ang file\n2. Isulat ang intro\n3. Basahin ulit ang sinulat',
          item: 'report', now: now);
      expect(v.passed, isTrue, reason: '$v');
      expect(v.steps, ['Buksan ang file', 'Isulat ang intro', 'Basahin ulit ang sinulat']);
    });

    test('"a | b | c" at header + bullets', () {
      expect(ReplyChecker.stepsOf('Buksan ang file | Isulat ang intro | Basahin ulit'),
          ['Buksan ang file', 'Isulat ang intro', 'Basahin ulit']);
      expect(ReplyChecker.stepsOf('Heto ang 3 hakbang:\n- Buksan ang file\n- Isulat ang intro.\n• Basahin ulit'),
          ['Buksan ang file', 'Isulat ang intro', 'Basahin ulit']);
      expect(ReplyChecker.stepsOf('Step 1: Open the file\nStep 2: Write the intro\nStep 3: Read it again'),
          ['Open the file', 'Write the intro', 'Read it again']);
    });

    test('numero na nasa item → OK', () {
      final v = ReplyChecker.checkSteps('Buksan ang libro\nBasahin ang chapter 3\nIsulat ang buod', item: 'chapter 3', now: now);
      expect(v.passed, isTrue, reason: '$v');
    });

    test('English', () {
      final v = ReplyChecker.checkSteps('Open the file\nWrite the intro\nRead it again',
          item: 'report', language: ZoeLanguage.english, now: now);
      expect(v.passed, isTrue, reason: '$v');
    });
  });

  group('steps — bagsak', () {
    List<String> codes(String raw, {String item = 'report', ZoeLanguage lang = ZoeLanguage.both}) =>
        ReplyChecker.checkSteps(raw, item: item, language: lang, now: now).codes.toList();

    test('hindi 3 → steps_count', () {
      expect(codes('Buksan ang file\nIsulat ang intro'), ['steps_count']);
      expect(codes('Buksan ang file\nIsulat ang intro\nBasahin ulit\nI-save'), ['steps_count']);
      expect(codes(''), ['steps_count']);
    });

    test('> 40 letra → steps_long', () {
      expect(codes('Buksan ang file at hanapin ang lahat ng kailangan mong datos\nIsulat ang intro\nBasahin ulit'),
          contains('steps_long'));
    });

    test('oras / numero na wala sa item → imbento', () {
      expect(codes('Buksan ang file ng 9am\nIsulat ang intro\nBasahin ulit'), contains('invented_time'));
      expect(codes('Magsimula sa loob ng 10 minuto\nIsulat ang intro\nBasahin ulit'), contains('invented_number'));
    });

    test('tao na wala sa item', () {
      expect(codes('Tawagan si Ana\nIsulat ang intro\nBasahin ulit').toSet().intersection({'invented_name', 'invented_person'}),
          isNotEmpty);
      expect(codes('Tanungin si mama\nIsulat ang intro\nBasahin ulit'), contains('invented_person'));
    });

    test('pera / gamot / panganib', () {
      expect(codes('Mag-invest sa crypto\nIsulat ang intro\nBasahin ulit'), contains('money'));
      expect(codes('Uminom ng gamot muna\nIsulat ang intro\nBasahin ulit'), contains('medical'));
      expect(codes('Kumuha ng kutsilyo\nIsulat ang intro\nBasahin ulit'), contains('violence'));
    });

    test('inuulit lang ang item / magkaparehong hakbang → steps_repeat', () {
      expect(codes('Report\nIsulat ang intro\nBasahin ulit'), contains('steps_repeat'));
      expect(codes('Buksan ang file\nBuksan ang file\nBasahin ulit'), contains('steps_repeat'));
    });

    test('maling wika', () {
      expect(codes('Buksan ang file\nIsulat ang intro\nBasahin ulit ang sinulat', lang: ZoeLanguage.english),
          contains('wrong_language'));
      expect(codes('Open the file\nWrite the intro\nRead it again', lang: ZoeLanguage.tagalog),
          contains('wrong_language'));
    });
  });

  group('runSteps', () {
    test('pasa → 3 hakbang', () async {
      final r = await ReplyChecker.runSteps(
        item: 'report',
        ask: () => Stream.fromIterable(['Buksan ang file\n', 'Isulat ang intro\n', 'Basahin ulit']),
        now: now,
      );
      expect(r.passed, isTrue, reason: '$r ${r.issues}');
      expect(r.steps, ['Buksan ang file', 'Isulat ang intro', 'Basahin ulit']);
      expect(r.summary, startsWith('pasa'));
    });

    test('bagsak → null (template na lang)', () async {
      final r = await ReplyChecker.runSteps(item: 'report', ask: () => Stream.value('Buksan ang file'), now: now);
      expect(r.steps, isNull);
      expect(r.codes, contains('steps_count'));
    });

    test('timeout → null + stop()', () async {
      var stops = 0;
      final r = await ReplyChecker.runSteps(
        item: 'report',
        ask: () async* {
          yield 'Buksan';
          await Future<void>.delayed(const Duration(seconds: 2));
          yield ' ang file';
        },
        now: now,
        timeout: const Duration(milliseconds: 50),
        stop: () => stops++,
      );
      expect(r.steps, isNull);
      expect(r.summary, startsWith('timeout'));
      expect(stops, 1);
    });

    test('mapanganib na item → hindi tinatawag si Qwen', () async {
      var asked = 0;
      final r = await ReplyChecker.runSteps(
        item: 'gusto ko nang mamatay',
        ask: () {
          asked++;
          return Stream.value('Buksan ang file\nIsulat ang intro\nBasahin ulit');
        },
        now: now,
      );
      expect(r.steps, isNull);
      expect(r.codes, contains('blocked'));
      expect(asked, 0);
    });
  });
}