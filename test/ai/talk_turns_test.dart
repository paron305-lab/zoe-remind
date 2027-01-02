import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/speak/speak_gate.dart';
import 'package:zoe_remind/ai/speak/talk_turns.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/rag/context_pack.dart';

/// Takbuhin:  flutter test test/ai/talk_turns_test.dart
///
/// chat-2 — mga ubod (walang database, walang totoong Qwen):
///   TalkTurns  = ang huling palitan (at kung ano ang HINDI kasama)
///   SpeakGate  = kusang umaangkop sa bilis ng phone
///   worthAsking = kailan lang tinatanong si Qwen kung ano ang gusto ng user
///   ReplyChecker = Sandbox ng usapan (ulit, gaya, "I'll remind you", putol)
///   ZoeSpeaker = ang prompt na may huling palitan
void main() {
  TextEntry you(String t) => TextEntry(fromZoe: false, text: t);
  TextEntry zoe(String t) => TextEntry(fromZoe: true, text: t);
  final now = DateTime.now();

  group('TalkTurns', () {
    test('huling palitan, luma → bago; hindi kasama ang sasagutin pa', () {
      final t = TalkTurns.of([
        you('i just got home'),
        zoe('Welcome back! How was your day?'),
        you('it was long'),
        zoe('Long days are the worst.'),
        you('what do you mean?'),
      ], now: now);
      expect(t.map((x) => '$x'), [
        'i just got home → Welcome back! How was your day?',
        'it was long → Long days are the worst.',
      ]);
    });

    test('hanggang 3 palitan lang', () {
      final t = TalkTurns.of([
        for (var i = 0; i < 6; i++) ...[you('mensahe $i'), zoe('sagot $i')],
        you('ngayon'),
      ], now: now);
      expect(t.map((x) => x.you), ['mensahe 3', 'mensahe 4', 'mensahe 5']);
    });

    test('dalawang bubble ni Zoe → pinagsama', () {
      final t = TalkTurns.of([
        you('pagod ako'),
        zoe('Ang bigat naman niyan.'),
        ClarifyEntry(question: 'Kwento mo pa?', chips: const []),
        you('oo'),
      ], now: now);
      expect(t.single.zoe, 'Ang bigat naman niyan. Kwento mo pa?');
    });

    test('emergency → hindi kasama, pati lahat ng nauna', () {
      final t = TalkTurns.of([
        you('luma'),
        zoe('sagot sa luma'),
        you('gusto ko nang mamatay'),
        zoe('Tumawag sa 1553 ngayon.'),
        you('okay na ako'),
        zoe('Salamat at sinabi mo.'),
        you('kumain na ako'),
      ], now: now);
      expect(t.map((x) => x.you), ['okay na ako']);
    });

    test('laman ng notes at mga card → hindi kasama', () {
      final t = TalkTurns.of([
        you('nasaan ang susi'),
        AnswerEntry(assumption: 'Notes', text: 'Nasa drawer ang susi'),
        you('i-note mo, wifi password ay zoe1234'),
        ConfirmEntry.note(const NoteDraft(content: 'wifi password ay zoe1234')),
        zoe('Ayan, na-save na! ✓'),
        you('salamat'),
        zoe('Walang anuman!'),
        you('ano ang alam mo tungkol sa akin'),
        zoe('Ito ang mga natatandaan ko:\n• kape'),
        you('ah okay'),
      ], now: now);
      expect(t.map((x) => x.you), ['salamat']);
    });

    test('mas matanda sa 30 minuto → ibang usapan na', () {
      final t = TalkTurns.of([you('a'), zoe('b'), you('c')], now: now.add(const Duration(minutes: 40)));
      expect(t, isEmpty);
    });

    test('mahabang sagot → pinuputol sa dulo ng pangungusap', () {
      final long = 'Unang pangungusap ito na medyo mahaba para sa halimbawa natin ngayon. ${'dagdag na salita ' * 20}';
      final t = TalkTurns.of([you('x'), zoe(long), you('y')], now: now).single;
      expect(t.zoe, 'Unang pangungusap ito na medyo mahaba para sa halimbawa natin ngayon.');
    });

    test('fit: pinakabago muna; laging may isa; mabagal na phone → mas maikli', () {
      final all = [for (var i = 0; i < 3; i++) TalkTurn('u$i' * 30, 'z$i' * 40)]; // 140 letra bawat isa
      expect(TalkTurns.fit(all, TalkTurns.budgetFor(null)), hasLength(3));
      expect(TalkTurns.fit(all, TalkTurns.budgetFor(const Duration(seconds: 10))), hasLength(1));
      expect(TalkTurns.fit(all, 10).single, all.last);
      expect(TalkTurns.fit(const [], 400), isEmpty);
    });
  });

  group('SpeakGate — kusang umaangkop', () {
    const feel = Duration(seconds: 8), talk = Duration(seconds: 15);
    Duration s(int n) => Duration(seconds: n);
    SpeakGate gate() => SpeakGate()..use(const [feel, talk]);

    test('mabilis na phone → bukas sa dalawa', () {
      final g = gate()
        ..record(talk, took: s(5), timedOut: false)
        ..record(feel, took: s(6), timedOut: false);
      expect([g.open(feel), g.open(talk)], [true, true]);
    });

    test('katamtaman (11 s) → usapan lang; hindi na kailangang mag-timeout ang damdamin', () {
      final g = gate()
        ..record(talk, took: s(11), timedOut: false)
        ..record(talk, took: s(12), timedOut: false);
      expect(g.closed(feel), isTrue);
      expect(g.closed(talk), isFalse);
      expect(g.typical, s(12));
    });

    test('mabagal → script; susubok ulit tuwing ika-6', () {
      final g = gate()
        ..record(talk, took: s(15), timedOut: true)
        ..record(talk, took: s(15), timedOut: true);
      expect([for (var i = 0; i < 7; i++) g.open(talk)], [false, false, false, false, false, true, false]);
      g.record(talk, took: s(7), timedOut: false); // bumilis na
      expect([g.open(talk), g.open(feel)], [true, true]);
    });

    test('nilo-load pa ang model → hindi binibilang', () {
      final g = gate();
      for (var i = 0; i < 4; i++) {
        g.record(feel, took: s(8), timedOut: true, cold: true);
      }
      expect(g.open(feel), isTrue);
      expect(g.typical, isNull);
    });

    test('naaalala pagkasara ng app; sira ang naka-save → parang bago', () {
      final a = gate()
        ..record(talk, took: s(15), timedOut: true)
        ..record(talk, took: s(15), timedOut: true);
      final b = gate()..restore(a.export());
      expect(b.closed(talk), isTrue);
      expect(b.typical, s(15));
      for (final bad in [null, '', '{', '[]', '{"miss":3}']) {
        final c = gate()..restore(bad);
        expect(c.closed(talk), isFalse, reason: '$bad');
      }
    });
  });

  group('worthAsking — tanungin ba si Qwen kung ano ito?', () {
    test('usapan → hindi (isang tawag lang)', () {
      for (final m in [
        'i just got home',
        'ang ganda ng palabas',
        'nanood ako ng movie today',
        'i had a good lunch today',
        'i missed my bus',
        'you are funny',
        'you are fast today',
        'wala lang, nakatambay lang ako',
        'my cat is so cute',
      ]) {
        expect(IntentClassifier.worthAsking(m), isFalse, reason: m);
      }
    });

    test('may palatandaan ng utos / oras / sariling data → oo', () {
      for (final m in [
        'pakiabisuhan ako 8am bukas, inom ng gamot',
        'bibili pa ako ng gatas sa Sabado',
        'ang locker code ko ay 4521',
        'yung plate number na binigay ko dati?',
        'yung sinabi ko tungkol sa doktor ni lola',
        'how much have I gotten through this week?',
        'may naiwan ba akong hindi nagawa nung isang araw?',
        'dentist today 3pm',
        'saan ko nilagay ang susi',
        'yung sa ospital ni lola',
      ]) {
        expect(IntentClassifier.worthAsking(m), isTrue, reason: m);
      }
    });
  });

  group('Sandbox ng usapan', () {
    final pack = ContextPack.build('x', now: now);
    List<String> codes(String reply,
            {String message = 'i just got home', SandboxTalk talk = const SandboxTalk(), ZoeLanguage lang = ZoeLanguage.english}) =>
        [
          for (final i in ReplyChecker.check(reply, pack: pack, message: message, language: lang, now: now, talk: talk).issues)
            i.code,
        ];

    test('ulit / gaya', () {
      const talk = SandboxTalk(you: ['i am bored'], zoe: ['Want to tell me about your favorite movie?']);
      expect(codes('Want to tell me about your favorite movie?', talk: talk), contains('repeat'));
      expect(codes('I just got home', message: 'i just got home', talk: talk), contains('echo'));
      expect(codes('Welcome back! How was the trip home?', talk: talk), isEmpty);
    });

    test('"I\'ll remind you" na walang ginawa → bagsak; alok → pasa', () {
      for (final bad in [
        "Got it, I'll remind you later.",
        'Your reminder is set.',
        "I've saved it for you.",
        'Done, saved!',
        'I will check on you tonight.',
      ]) {
        expect(codes(bad, message: 'i need to rest tonight'), contains('false_action'), reason: bad);
      }
      for (final bad in ['Sige, ipapaalala ko sa iyo.', 'Na-save ko na.', 'Tatandaan ko iyan.']) {
        expect(codes(bad, message: 'kakauwi ko lang', lang: ZoeLanguage.tagalog), contains('false_action'), reason: bad);
      }
      expect(codes('Do you want me to remind you?'), isNot(contains('false_action')));
      expect(codes('Gusto mo bang ipaalala ko?', lang: ZoeLanguage.tagalog), isNot(contains('false_action')));
      expect(codes('If you want, I will remind you to rest.'), isNot(contains('false_action')));
    });

    test('numero / pangalan mula sa huling palitan → tanggap; wala roon → imbento', () {
      const talk = SandboxTalk(you: ['me and Carla got 95 on the quiz'], zoe: ['Wow, congrats to you both!']);
      expect(codes('Yes, 95 is a great score for you and Carla!', message: 'so happy', talk: talk), isEmpty);
      expect(codes('Yes, 95 is a great score for you and Carla!', message: 'so happy'), isNotEmpty);
    });

    test('salita ng halimbawa sa prompt ("uniform") → bagsak kung wala sa usapan', () {
      const talk = SandboxTalk(staticWords: {'uniform', 'laundry'});
      expect(codes('Did you wash your uniform yet?', talk: talk), contains('copied_static'));
      expect(codes('Nice, is your uniform clean now?', message: 'i washed my uniform', talk: talk),
          isNot(contains('copied_static')));
    });

    test('finished: hanggang sa huling buong pangungusap', () {
      expect(ReplyChecker.finished('Welcome back home! How was yo'), 'Welcome back home!');
      expect(ReplyChecker.finished('Kumusta naman ang lakad mo? 💜 Sana na'), 'Kumusta naman ang lakad mo? 💜');
      expect(ReplyChecker.finished('Sige. Magpahinga ka mu'), isNull);
      expect(ReplyChecker.finished('Welcome back ho'), isNull);
      // Iba't ibang emoji, at mahabang hanay (hindi dapat bumagal).
      for (final e in ['❤️', '✨', '😮‍💨', '💪🏽', '⭐']) {
        expect(ReplyChecker.finished('Ang galing mo naman! $e Sana na'), 'Ang galing mo naman! $e', reason: e);
        expect(ReplyChecker.finished('Ang galing mo naman $e Sana na'), 'Ang galing mo naman $e', reason: e);
      }
      final watch = Stopwatch()..start();
      ReplyChecker.finished('Ang galing mo naman!${'💜' * 200}x');
      expect(watch.elapsedMilliseconds, lessThan(200));
    });
  });

  group('run: putol na sagot', () {
    final pack = ContextPack.build('x', now: now);
    Future<SandboxResult> run(Stream<String> Function() ask, {Duration grace = Duration.zero, bool cut = false}) =>
        ReplyChecker.run(
          message: 'i just got home',
          pack: pack,
          fallback: 'SCRIPT',
          ask: ask,
          language: ZoeLanguage.english,
          now: now,
          timeout: const Duration(milliseconds: 60),
          stop: () {},
          grace: grace,
          cutShort: () => cut,
          talk: const SandboxTalk(),
        );

    test('inabot ng limit pero may buong pangungusap → iyon ang sagot', () async {
      final r = await run(() async* {
        yield 'Welcome back home! How was';
        await Future<void>.delayed(const Duration(milliseconds: 400));
        yield ' your day?';
      });
      expect(r.text, 'Welcome back home!');
      expect(r.fromQwen, isTrue);
    });

    test('nagsusulat na → binibigyan pa ng kaunting oras', () async {
      final r = await run(() async* {
        yield 'Welcome back home! How was';
        await Future<void>.delayed(const Duration(milliseconds: 120));
        yield ' your day?';
      }, grace: const Duration(milliseconds: 400));
      expect(r.text, 'Welcome back home! How was your day?');
    });

    test('wala pang salita → script agad, kahit may grace', () async {
      final watch = Stopwatch()..start();
      final r = await run(() async* {
        await Future<void>.delayed(const Duration(milliseconds: 900));
        yield 'huli na';
      }, grace: const Duration(milliseconds: 700));
      expect(r.text, 'SCRIPT');
      expect(watch.elapsedMilliseconds, lessThan(600));
    });

    test('naubos ang max tokens → inaalis ang putol na dulo', () async {
      final r = await run(() => Stream.value('Welcome back home! I hope you can rest and'), cut: true);
      expect(r.text, 'Welcome back home!');
    });
  });

  group('prompt', () {
    const turns = [TalkTurn('i just got home', 'Welcome back! How was your day?')];

    test('huling palitan ang nasa pagitan ng system at ng mensahe', () {
      final m = ZoeSpeaker.messagesFor('it was long', ContextPack.empty, ZoeLanguage.english, turns: turns);
      expect(m.map((x) => x.role), [BrainRole.system, BrainRole.user, BrainRole.assistant, BrainRole.user]);
      expect(m[1].text, endsWith('USER: i just got home'));
      expect(m[2].text, 'Welcome back! How was your day?');
      expect(m.last.text, endsWith('USER: it was long'));
      expect(m.map((x) => x.text).join(), isNot(contains('uniform')));
      expect(ZoeSpeaker.stableOf(m), 1); // system lang ang naka-save
    });

    test('"what do you mean?" → may TASK', () {
      final m = ZoeSpeaker.messagesFor('what do you mean', ContextPack.empty, ZoeLanguage.english,
          turns: turns, task: TalkTask.explain);
      expect(m.last.text, contains('USER: what do you mean\nTASK: USER did not understand'));
    });

    test('walang palitan → gaya ng dati', () {
      final m = ZoeSpeaker.messagesFor('hello', ContextPack.empty, ZoeLanguage.english);
      expect(m, hasLength(4));
      expect(ZoeSpeaker.stableOf(m), 3);
    });
  });
}