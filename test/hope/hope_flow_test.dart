import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// Takbuhin:  flutter test test/hope/hope_flow_test.dart
///
/// ZoeHope H2c — HopeFlow (PURE na state machine, walang database):
///   ack → ask → (listen | advice | lighten) → close
///   • gate (feeling / unknown, hindi tungkol sa ibang tao)
///   • stressHelp na naka-save → laktaw ang ask
///   • type sa ask → helpChoice / salita ng chip / listen
///   • hindi sigurado → "Tungkol ba 'to sa [X] o sa [Y]?" → chip / type / Iba pa
///   • utos sa gitna → pass (pause) · 10 min → tapos · reset
void main() {
  var now = DateTime(2026, 12, 10, 20, 0);
  late HopeFlow flow;

  setUp(() {
    now = DateTime(2026, 12, 10, 20, 0);
    flow = HopeFlow(clock: () => now);
  });

  ChatRoute route(ZoeRoute r, [UserTone tone = UserTone.neutral]) => ChatRoute(r, ZoeIntent.unknown, tone);
  final feeling = route(ZoeRoute.feeling, UserTone.stressed);
  final unknown = route(ZoeRoute.unknown);

  TopicResult sure(String topic) => TopicResult(topic: topic, layer: TopicLayer.keyword);
  TopicResult unsure(List<String> c) => TopicResult(topic: null, layer: TopicLayer.unsure, candidates: c);

  HopeTurn start(String text, String topic, {CompanionProfile p = CompanionProfile.empty}) =>
      flow.onMessage(text, feeling, topic: sure(topic), profile: p, lang: ZoeLanguage.tagalog);

  group('gate', () {
    test('feeling / unknown lang ang nagsisimula', () {
      expect(HopeFlow.canStart('ang dami kong gagawin', feeling), isTrue);
      expect(HopeFlow.canStart('nahihirapan ako', unknown), isTrue);
      for (final r in [ZoeRoute.reminder, ZoeRoute.task, ZoeRoute.greeting, ZoeRoute.thanks, ZoeRoute.search]) {
        expect(HopeFlow.canStart('ang dami kong gagawin', route(r)), isFalse, reason: r.name);
      }
    });

    test('tungkol sa ibang tao → hindi', () {
      expect(HopeFlow.aboutOther('my mom is tired from work'), isTrue);
      expect(HopeFlow.aboutOther('pagod si mama galing trabaho'), isTrue);
      expect(HopeFlow.aboutOther('my sister is starting school again'), isTrue);
      expect(HopeFlow.aboutOther('pagod na ako, si boss kasi'), isFalse);
      expect(HopeFlow.aboutOther('pagod na pagod ako galing trabaho'), isFalse);
      expect(HopeFlow.canStart('my dad is tired from work', feeling), isFalse);
    });

    test('masaya → comeback lang', () {
      final happy = route(ZoeRoute.feeling, UserTone.happy);
      expect(flow.onMessage('yay tapos na lahat ng gagawin ko!', happy, topic: sure('overwhelmed')).passes,
          isTrue);
      final t = flow.onMessage('yay nakabalik na ako sa gym!', happy, topic: sure('comeback'));
      expect(t.move, HopeMove.start);
      expect(t.session!.tone.tone, UserTone.happy);
    });

    test('pass kapag walang topic / ibang route', () {
      expect(flow.onMessage('hi', route(ZoeRoute.greeting), topic: sure('overwhelmed')).passes, isTrue);
      expect(flow.onMessage('pagod na ako', feeling, topic: null).passes, isTrue);
      expect(flow.active, isFalse);
    });
  });

  group('ack → ask → pinili → close', () {
    test('sigurado na topic → ack + ask', () {
      final t = start('sobrang stressed ako, ang dami kong gagawin', 'overwhelmed');
      expect(t.move, HopeMove.start);
      expect(t.steps, [HopeStep.ack, HopeStep.ask]);
      expect(t.session!.topic, 'overwhelmed');
      expect(flow.session!.step, HopeStep.ask);
      expect(flow.session!.source, 'sobrang stressed ako, ang dami kong gagawin');
      expect(flow.session!.tone.tone, UserTone.stressed);
      expect(flow.session!.lang, ZoeLanguage.tagalog);
    });

    test('may stressHelp (advice) → ack + advice, walang ask', () {
      final t = start('pagod na pagod ako galing trabaho', 'work_tired',
          p: const CompanionProfile(stressHelp: StressHelp.advice, style: TalkStyle.malambing));
      expect(t.steps, [HopeStep.ack, HopeStep.advice]);
      expect(flow.session!.step, HopeStep.advice);
      expect(flow.session!.choice, StressHelp.advice);
      expect(flow.session!.style, TalkStyle.malambing);
    });

    final typed = <String, HopeStep>{
      'makinig ka lang': HopeStep.listen,
      'kwento ko na lang': HopeStep.listen,
      'plano na lang': HopeStep.advice,
      'payo please': HopeStep.advice,
      'patawanin mo ako': HopeStep.lighten,
      'something light muna': HopeStep.lighten,
      'ewan ko, basta mabigat': HopeStep.listen, // walang tumama → listen
      'makinig o payo': HopeStep.listen, // dalawa → hindi malinaw → listen
    };
    typed.forEach((text, step) {
      test('type sa ask: "$text" → ${step.name}', () {
        start('ang dami kong gagawin', 'overwhelmed');
        final t = flow.onMessage(text, unknown);
        expect(t.move, HopeMove.choose);
        expect(t.steps, [step]);
        expect(flow.session!.step, step);
      });
    });

    test('"wag na" / "salamat" sa ask → close', () {
      start('ang dami kong gagawin', 'overwhelmed');
      final t = flow.onMessage('wag na', unknown);
      expect(t.move, HopeMove.close);
      expect(t.steps, [HopeStep.close]);
      expect(flow.active, isFalse);

      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('salamat zoe', route(ZoeRoute.thanks)).move, HopeMove.close);
    });

    test('pagkatapos ng pinili → susunod na mensahe = close', () {
      start('ang dami kong gagawin', 'overwhelmed');
      flow.onMessage('makinig ka lang', unknown);
      final t = flow.onMessage('ang dami kasi ng reports tapos may exam pa', feeling,
          topic: sure('overwhelmed'));
      expect(t.move, HopeMove.close);
      expect(t.session!.topic, 'overwhelmed');
      expect(t.session!.choice, StressHelp.listen);
      expect(flow.active, isFalse);
    });

    test('pagkatapos ng pinili → ibang sigurado na topic → bagong usapan', () {
      start('ang dami kong gagawin', 'overwhelmed');
      flow.onMessage('makinig ka lang', unknown);
      final t = flow.onMessage('pagod na pagod ako galing trabaho', feeling, topic: sure('work_tired'));
      expect(t.move, HopeMove.start);
      expect(t.session!.topic, 'work_tired');
    });

    test('pagkatapos ng pinili → tanong na walang kinalaman → pass, tapos ang usapan', () {
      start('ang dami kong gagawin', 'overwhelmed');
      flow.onMessage('plano na lang', unknown);
      final t = flow.onMessage('ano ang capital ng france?', unknown, topic: unsure(const []));
      expect(t.passes, isTrue);
      expect(flow.active, isFalse);
    });

    test('needsTopic: walang usapan → oo; sa ask → hindi; pagkatapos ng pinili → oo', () {
      expect(flow.needsTopic('ang dami kong gagawin', feeling), isTrue);
      expect(flow.needsTopic('remind me 8pm', route(ZoeRoute.reminder)), isFalse);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.needsTopic('plano na lang', unknown), isFalse);
      flow.onMessage('plano na lang', unknown);
      expect(flow.needsTopic('pagod na pagod ako galing trabaho', feeling), isTrue);
      expect(flow.needsTopic('salamat', route(ZoeRoute.thanks)), isFalse);
    });
  });

  group('pause / expire / reset', () {
    test('utos sa gitna → pass, hindi nagbabago ang usapan', () {
      start('ang dami kong gagawin', 'overwhelmed');
      final t = flow.onMessage('remind me tomorrow at 7 PM to review', route(ZoeRoute.reminder));
      expect(t.passes, isTrue);
      expect(flow.session!.step, HopeStep.ask);
      // Pagbalik: sagot pa rin sa ask.
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice]);
    });

    test('10 min na walang galaw → tapos', () {
      start('ang dami kong gagawin', 'overwhelmed');
      now = now.add(const Duration(minutes: 9, seconds: 59));
      expect(flow.active, isTrue);
      now = now.add(const Duration(seconds: 1));
      expect(flow.active, isFalse);
      // Ang "plano na lang" ay hindi na sagot → walang topic → pass.
      expect(flow.onMessage('plano na lang', unknown).passes, isTrue);
    });

    test('bawat sagot ay nagre-reset ng 10 min', () {
      start('ang dami kong gagawin', 'overwhelmed');
      now = now.add(const Duration(minutes: 8));
      flow.onMessage('makinig ka lang', unknown);
      now = now.add(const Duration(minutes: 8));
      expect(flow.active, isTrue);
    });

    test('reset (crisis / HarmGuard / bagong chat)', () {
      start('ang dami kong gagawin', 'overwhelmed');
      flow.reset();
      expect(flow.active, isFalse);
    });
  });

  group('hindi sigurado ang topic', () {
    test('may kandidato → askTopic', () {
      final t = flow.onMessage('stressed ako sa work', feeling, topic: unsure(['work_tired', 'overwhelmed']));
      expect(t.move, HopeMove.askTopic);
      expect(flow.session!.askingTopic, isTrue);
      expect(flow.session!.candidates, ['work_tired', 'overwhelmed']);
      expect(flow.session!.source, 'stressed ako sa work');
    });

    test('walang kandidato → pass (lumang script)', () {
      expect(flow.onMessage('pagod na ako', feeling, topic: unsure(const [])).passes, isTrue);
    });

    test('e5 lang ang pahiwatig + walang nararamdaman → pass; may keyword → tanong', () {
      expect(flow.onMessage('nanood ako ng sine kanina', unknown, topic: unsure(['comeback'])).passes,
          isTrue);
      final t = flow.onMessage('yung report ko hindi pa tapos', unknown,
          topic: const TopicResult(
              topic: null,
              layer: TopicLayer.unsure,
              keyword: {'procrastination': 1},
              candidates: ['procrastination']));
      expect(t.move, HopeMove.askTopic);
    });

    test('tanong na walang nararamdaman → pass', () {
      final t = flow.onMessage('kailan ang deadline ng BIR?', unknown, topic: unsure(['overwhelmed']));
      expect(t.passes, isTrue);
    });

    test('type: "pagod sa trabaho" → work_tired · "yung una" · "oo" (isa) · "iba pa"', () {
      flow.onMessage('stressed ako sa work', feeling, topic: unsure(['overwhelmed', 'work_tired']));
      final a = flow.onMessage('pagod sa trabaho', feeling);
      expect(a.move, HopeMove.start);
      expect(a.session!.topic, 'work_tired');
      expect(a.session!.tone.tone, UserTone.stressed); // tono ng unang mensahe

      flow.reset();
      flow.onMessage('stressed ako sa work', feeling, topic: unsure(['overwhelmed', 'work_tired']));
      expect(flow.onMessage('yung una', unknown).session!.topic, 'overwhelmed');

      flow.reset();
      flow.onMessage('hays, deadline na naman', feeling, topic: unsure(['overwhelmed']));
      expect(flow.onMessage('oo', unknown).session!.topic, 'overwhelmed');

      flow.reset();
      flow.onMessage('hays, deadline na naman', feeling, topic: unsure(['overwhelmed']));
      final o = flow.onMessage('iba pa', unknown);
      expect(o.move, HopeMove.other);
      expect(o.source, 'hays, deadline na naman');
      expect(flow.active, isFalse);
    });

    test('hindi sagot (mahaba) → bagong mensahe', () {
      flow.onMessage('stressed ako sa work', feeling, topic: unsure(['overwhelmed', 'work_tired']));
      const msg = 'kinakabahan ako kasi baka bumagsak ako sa exam bukas ng umaga talaga';
      expect(flow.needsTopic(msg, feeling), isTrue);
      final t = flow.onMessage(msg, feeling, topic: sure('self_doubt'));
      expect(t.move, HopeMove.start);
      expect(t.session!.topic, 'self_doubt');
    });

    test('topicAnswer', () {
      const c = ['overwhelmed', 'work_tired'];
      expect(HopeFlow.topicAnswer('dami ng gagawin', c), 'overwhelmed');
      expect(HopeFlow.topicAnswer('trabaho', c), 'work_tired');
      expect(HopeFlow.topicAnswer('pangalawa', c), 'work_tired');
      expect(HopeFlow.topicAnswer('wala sa dalawa', c), HopeFlow.otherValue);
      expect(HopeFlow.topicAnswer('something else', c), HopeFlow.otherValue);
      expect(HopeFlow.topicAnswer('oo', c), isNull); // dalawa → hindi malinaw
      expect(HopeFlow.topicAnswer('ang dami ng trabaho', c), isNull); // dalawa ang tumama
    });
  });

  group('chips', () {
    test('[Pagod sa trabaho] → start work_tired (tono ng unang mensahe)', () {
      flow.onMessage('stressed ako sa work', feeling, topic: unsure(['work_tired', 'overwhelmed']));
      final t = flow.onChip('topic:work_tired', lang: ZoeLanguage.both);
      expect(t.move, HopeMove.start);
      expect(t.steps, [HopeStep.ack, HopeStep.ask]);
      expect(t.session!.topic, 'work_tired');
      expect(t.session!.tone.tone, UserTone.stressed);
    });

    test('[Iba pa] → other + ang unang mensahe', () {
      flow.onMessage('stressed ako sa work', feeling, topic: unsure(['work_tired']));
      final t = flow.onChip(HopeFlow.otherValue);
      expect(t.move, HopeMove.other);
      expect(t.source, 'stressed ako sa work');
      expect(flow.active, isFalse);
    });

    test('[💡 Plano] sa ask → advice (hindi sine-save — pure lang)', () {
      start('ang dami kong gagawin', 'overwhelmed');
      final t = flow.onChip('advice', topic: 'overwhelmed', source: 'ang dami kong gagawin');
      expect(t.move, HopeMove.choose);
      expect(t.steps, [HopeStep.advice]);
    });

    test('chip pagkatapos mag-expire → gumagana pa rin (galing sa tanong)', () {
      start('ang dami kong gagawin', 'overwhelmed');
      now = now.add(const Duration(minutes: 30));
      final t = flow.onChip('lighten', topic: 'overwhelmed', source: 'ang dami kong gagawin');
      expect(t.move, HopeMove.choose);
      expect(t.session!.topic, 'overwhelmed');
      expect(t.session!.tone.tone, UserTone.stressed);
    });

    test('maling chip → pass', () {
      expect(flow.onChip('listen').passes, isTrue); // walang usapan, walang topic
      expect(flow.onChip('topic:bogus').passes, isTrue);
      expect(flow.onChip('xyz', topic: 'overwhelmed').passes, isTrue);
    });
  });
}