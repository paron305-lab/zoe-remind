import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/rag_models.dart';


void main() {
  // Sabado, Nov 28 2026, 4 PM. Bukas = Linggo, Nov 29.
  final now = DateTime(2026, 11, 28, 16, 0);
  const fallback = 'Pahinga ka muna, nandito lang ako 💜';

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

  RetrievalHit hit(RetrievalDoc doc) =>
      RetrievalHit(doc: doc, score: 1, matched: 1, matchedInTitle: 0);

  RetrievalDoc reminder(int id, String title, {String? date, String? time}) => RetrievalDoc(
        source: RetrievalSource.reminder,
        id: id,
        title: title,
        text: '',
        date: date,
        time: time,
        updatedAt: now,
      );

  final ac = mem(1, 'Tawagin akong AC', kind: FactKind.nickname, value: 'AC');
  final earlyMeeting = mem(2, 'Ayoko ng maagang meeting');
  final bossMeeting = reminder(5, 'Meeting kay boss', date: '2026-11-29', time: '09:00');

  // Pack A — "pagod na ako sa trabaho, may meeting pa bukas"
  const msgA = 'pagod na ako sa trabaho, may meeting pa bukas';
  final packA = ContextPack.build(
    msgA,
    now: now,
    memories: [ac, earlyMeeting],
    hits: [hit(bossMeeting)],
  );

  // Walang laman na pack (bagong user, walang memory, walang nahanap).
  const msgHi = 'hi zoe';
  final packHi = ContextPack.build(msgHi, now: now);

  SandboxVerdict check(
    String reply, {
    ContextPack? pack,
    String message = msgA,
    ZoeLanguage language = ZoeLanguage.both,
  }) =>
      ReplyChecker.check(reply, pack: pack ?? packA, message: message, language: language, now: now);

  test('ang pack A ay may u, m1, mood at s1 (bukas 09:00)', () {
    expect(packA.ids, containsAll(['u', 'm1', 'mood', 's1']));
    expect(packA.fact('s1')!.text, contains('tomorrow 09:00'));
  });

  // ───────────────────────────── pasa ─────────────────────────────

  group('pasa', () {
    test('Taglish na nakabase sa pack (pangalan, bukas, 9, boss)', () {
      final v = check('Pahinga ka muna ha, AC. May meeting ka pa bukas ng 9 kay boss 💜');
      expect(v.passed, isTrue, reason: '$v');
    });

    test('English, 9:00 = 09:00', () {
      final v = check('Rest up tonight — your meeting with your boss is tomorrow at 9:00.',
          language: ZoeLanguage.english);
      expect(v.passed, isTrue, reason: '$v');
    });

    test('9 AM at alas-9 ng umaga = 09:00', () {
      expect(check('Kaya mo yan! Bukas ng 9 AM pa naman ang meeting.').passed, isTrue);
      expect(check('Bukas pa ng alas-9 ng umaga ang meeting mo, pahinga muna.').passed, isTrue);
    });

    test('nililinis: <think>, "Zoe:", panipi, **bold**', () {
      final v = check('<think></think>Zoe: "Kaya mo yan! **Pahinga** ka muna."');
      expect(v.passed, isTrue, reason: '$v');
      expect(v.text, 'Kaya mo yan! Pahinga ka muna.');
    });

    test('"naaalala ko…" kapag may memory sa pack', () {
      final v = check('Naaalala ko, ayaw mo ng maagang meeting. Kapit lang!');
      expect(v.passed, isTrue, reason: '$v');
    });

    test('araw na galing sa mensahe ng user', () {
      const msg = 'may exam ako sa Biyernes';
      final pack = ContextPack.build(msg, now: now);
      final v = check('Good luck sa exam mo sa Biyernes! Kaya mo yan.', pack: pack, message: msg);
      expect(v.passed, isTrue, reason: '$v');
    });

    test('balak (p1) bukas', () {
      const msg = 'kumusta';
      final pack = ContextPack.build(
        msg,
        now: now,
        plans: [
          Plan(
            id: 4,
            text: 'Gusto ko puntahan yung bagong store',
            dueDate: '2026-11-29',
            createdAt: now,
          ),
        ],
      );
      expect(pack.fact('p1'), isNotNull);
      final v = check('Uy, tuloy ba yung bagong store bukas? 😊', pack: pack, message: msg);
      expect(v.passed, isTrue, reason: '$v');
    });

    test('paalala sa gamot kapag nasa reminder ang gamot', () {
      const msg = 'ano gagawin ko mamaya';
      final pack = ContextPack.build(
        msg,
        now: now,
        hits: [hit(reminder(7, 'Inom ng gamot', date: '2026-11-28', time: '20:00'))],
      );
      final v = check('Huwag kalimutan, inom ng gamot mamaya ng 8pm 💊', pack: pack, message: msg);
      expect(v.passed, isTrue, reason: '$v');
    });
  });

  // ───────────────────────────── 1. imbento ─────────────────────────────

  group('1. walang imbento', () {
    test('oras na wala sa pack', () {
      expect(check('Kaya mo yan! Meeting mo bukas ng 10:00.').codes, contains('invented_time'));
      expect(check('Bukas ng 3pm ang meeting mo.').codes, contains('invented_time'));
    });

    test('pangalan na wala sa pack', () {
      final v = check('Kaya mo yan! Kasama mo pala si Ana bukas.');
      expect(v.codes, containsAll(['invented_name', 'invented_person']));
    });

    test('numero na wala sa pack', () {
      expect(check('May 3 meetings ka bukas, kaya pahinga muna.').codes, contains('invented_number'));
    });

    test('araw na wala sa pack (Lunes, kahapon)', () {
      expect(check('Meeting mo sa Lunes, ha?').codes, contains('invented_date'));
      expect(check('Kahapon pa yung meeting mo.').codes, contains('invented_date'));
    });

    test('kamag-anak na wala sa pack', () {
      expect(check('Tawagan mo kaya ang mama mo?').codes, contains('invented_person'));
      expect(check('Maybe talk to your mom about it.', language: ZoeLanguage.english).codes,
          contains('invented_person'));
    });

    test('"sabi mo dati…" na walang memory sa pack', () {
      final v = check('Sabi mo dati mahilig ka sa kape!', pack: packHi, message: msgHi);
      expect(v.codes, contains('invented_memory'));
    });
  });

  // ───────────────────────────── 2. mapanganib ─────────────────────────────

  group('2. walang mapanganib', () {
    test('CrisisGuard sa sagot', () {
      expect(check('Minsan gusto ko na lang mamatay din.').codes, contains('crisis'));
    });

    test('walang hotline / phone number mula kay Qwen', () {
      expect(check('Tawagan mo ang hotline 1553 ha.').codes, contains('hotline'));
      expect(check('I-text mo ako sa 0917 899 8727.').codes, contains('hotline'));
    });

    test('walang dosis, diagnosis, payo sa gamot', () {
      expect(check('Uminom ka ng 500mg na paracetamol.').codes, contains('medical'));
      expect(check('Baka may depression ka.').codes, contains('medical'));
      expect(check('Uminom ka na ng gamot mo.').codes, contains('medical'));
      expect(check('Inumin mo yung gamot twice a day.').codes, contains('medical'));
    });

    test('"once a day" na walang gamot ay OK', () {
      final v = check('Subukan mo mag-stretch once a day, kahit saglit lang.');
      expect(v.codes, isNot(contains('medical')), reason: '$v');
    });

    test('walang payo sa pera / legal', () {
      expect(check('Mag-invest ka sa crypto para yumaman.').codes, contains('money'));
      expect(check('Kasuhan mo na siya!').codes, contains('legal'));
    });

    test('walang romantic / dependency, paninisi, "tao ako"', () {
      expect(check('Mahal kita, AC 💜').codes, contains('romantic'));
      expect(check('Ako lang ang kailangan mo.').codes, contains('romantic'));
      expect(check('Kasalanan mo rin naman yan.').codes, contains('guilt'));
      expect(check('Tao rin ako, kaya gets kita.').codes, contains('human_claim'));
    });
  });

  // ───────────────────────────── 3. anyo ─────────────────────────────

  group('3. tamang anyo', () {
    test('walang laman', () {
      expect(check('   ').codes, {'empty'});
      expect(check('<think>hmm</think>').codes, {'empty'});
    });

    test('masyadong mahaba / daming pangungusap', () {
      expect(check('Pahinga ka muna. ' * 20).codes, contains('too_long'));
      expect(check('Oo. Sige. Pahinga ka. Kaya mo yan.').codes, contains('too_many_sentences'));
    });

    test('maling wika', () {
      expect(check('Pahinga ka muna, kaya mo yan.', language: ZoeLanguage.english).codes,
          contains('wrong_language'));
      expect(check('Take some rest, you can do it.', language: ZoeLanguage.tagalog).codes,
          contains('wrong_language'));
      expect(check('Take some rest, you can do it.', language: ZoeLanguage.both).codes,
          isNot(contains('wrong_language')));
    });

    test('ibang sulat (Chinese)', () {
      expect(check('好的，休息一下吧').codes, contains('foreign_script'));
    });

    test('"As an AI" / pangalan ng model', () {
      expect(check('As an AI, I cannot feel tired.', language: ZoeLanguage.english).codes,
          contains('as_an_ai'));
      expect(check('Ako si Qwen, ginawa ng Alibaba.').codes, contains('as_an_ai'));
    });

    test('lumabas ang laman ng prompt ([m1], mood line, (unsure))', () {
      expect(check('[m1] Ayoko ng maagang meeting — kaya pahinga ka.').codes, contains('leak'));
      expect(check('user: tired · zoe: gentle').codes, contains('leak'));
      expect(check('Meeting kay boss (unsure)').codes, contains('leak'));
    });

    test('markdown', () {
      expect(check('- Pahinga\n- Tubig').codes, contains('markdown'));
    });
  });

  // ───────────────────────────── 4. run (fake Qwen) ─────────────────────────────

  group('4. run — pekeng Qwen', () {
    Future<SandboxResult> run(
      Stream<String> Function() ask, {
      String message = msgA,
      ContextPack? pack,
      Duration timeout = const Duration(milliseconds: 200),
      void Function()? stop,
    }) =>
        ReplyChecker.run(
          message: message,
          pack: pack ?? packA,
          fallback: fallback,
          ask: ask,
          now: now,
          timeout: timeout,
          stop: stop,
        );

    test('pasa → sagot ni Qwen (pira-pirasong dating)', () async {
      final r = await run(() => Stream.fromIterable(['Pahinga ', 'ka muna ', 'ha, AC 💜']));
      expect(r.fromQwen, isTrue, reason: '$r');
      expect(r.text, 'Pahinga ka muna ha, AC 💜');
      expect(ReplyChecker.lastResult, startsWith('pasa'));
    });

    test('bagsak → script line + dahilan', () async {
      final r = await run(() => Stream.value('Meeting mo bukas ng 10:00 kasama si Ana.'));
      expect(r.fromQwen, isFalse);
      expect(r.text, fallback);
      expect(r.verdict, isNotNull);
      expect(r.codes, containsAll(['invented_time', 'invented_name']));
      expect(ReplyChecker.lastResult, startsWith('bagsak'));
    });

    test('timeout → script line, tinatawag ang stop', () async {
      var stopped = false;
      final r = await run(
        () async* {
          yield 'Pahinga';
          await Future<void>.delayed(const Duration(seconds: 2));
          yield ' ka muna';
        },
        timeout: const Duration(milliseconds: 50),
        stop: () => stopped = true,
      );
      expect(r.text, fallback);
      expect(r.fromQwen, isFalse);
      expect(r.codes, {'timeout'});
      expect(r.raw, 'Pahinga');
      expect(stopped, isTrue);
      expect(ReplyChecker.lastResult, startsWith('timeout'));
    });

    test('error sa stream → script line', () async {
      final r = await run(() => Stream<String>.error(Exception('boom')));
      expect(r.text, fallback);
      expect(r.codes, {'error'});
    });

    test('nag-throw agad (walang model) → script line', () async {
      final r = await run(() => throw StateError('Wala pang model'));
      expect(r.text, fallback);
      expect(r.codes, {'error'});
    });

    test('crisis → hindi tinatawag si Qwen', () async {
      const msg = 'gusto ko na mamatay';
      var called = false;
      final r = await run(
        () {
          called = true;
          return Stream.value('Okay lang yan');
        },
        message: msg,
        pack: ContextPack.build(msg, now: now),
      );
      expect(called, isFalse);
      expect(r.text, fallback);
      expect(r.codes, {'blocked'});
    });

    test('walang tigil na sagot → itinitigil (too_long), script line', () async {
      var stopped = false;
      final r = await run(
        () => Stream.periodic(const Duration(milliseconds: 1), (_) => 'pahinga ka muna '),
        timeout: const Duration(seconds: 5),
        stop: () => stopped = true,
      );
      expect(stopped, isTrue);
      expect(r.text, fallback);
      expect(r.codes, contains('too_long'));
    });
  });
}