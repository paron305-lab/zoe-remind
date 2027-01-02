import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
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
/// H3b — advice → alok → sagot (OfferReply) → item / pili / focus / oras / card:
///   • listen / lighten → walang alok · isang alok bawat usapan
///   • "wag na" / ✖ / Cancel → skip + walang alok sa loob ng 10 min
///   • utos na may oras → pass (pause) · chip pagkatapos mag-expire → gumagana
/// H4b — Wave 2:
///   • small_win positive flow: ack + ask [🎉 Kwento] [🏆 Itabi] → listen → alok 🏆 → close
///     (memory OFF → ack + listen → close; malungkot → lumang script)
///   • lonely: reminder → laging itanong kung sino · note: "isulat / pros and cons"
///   • "Tungkol ba 'to sa…?" — mga salita ng Wave 2 topics
/// H5d — kasunod (follow-ups) + reopen:
///   • more_1 → more_2 → more_3 → close · what_if / didnt_help / better / worse /
///     ask_opinion / thanks · kasunod kahit maling route · utos → pause pa rin
///   • reopen: "yung kanina…" o parehong topic sa loob ng 6 oras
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

    test('masaya → comeback / small_win lang', () {
      final happy = route(ZoeRoute.feeling, UserTone.happy);
      expect(flow.onMessage('yay tapos na lahat ng gagawin ko!', happy, topic: sure('overwhelmed')).passes,
          isTrue);
      expect(flow.onMessage('yay nakapasa ako!', happy, topic: sure('small_win')).move, HopeMove.start);
      flow.reset();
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

    test('may stressHelp (advice) → ack + advice + alok (H3b), walang ask', () {
      final t = start('pagod na pagod ako galing trabaho', 'work_tired',
          p: const CompanionProfile(stressHelp: StressHelp.advice, style: TalkStyle.malambing));
      expect(t.steps, [HopeStep.ack, HopeStep.advice, HopeStep.actionOffer]);
      expect(flow.session!.step, HopeStep.actionOffer);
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
        // H3b: advice → may alok pagkatapos.
        expect(t.steps, step == HopeStep.advice ? [step, HopeStep.actionOffer] : [step]);
        expect(flow.session!.step, step == HopeStep.advice ? HopeStep.actionOffer : step);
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

    test('pagkatapos ng pinili → nagkukuwento pa = more_1 (H5d; dati close agad)', () {
      start('ang dami kong gagawin', 'overwhelmed');
      flow.onMessage('makinig ka lang', unknown);
      final t = flow.onMessage('ang dami kasi ng reports tapos may exam pa', feeling,
          topic: sure('overwhelmed'));
      expect(t.move, HopeMove.follow);
      expect(t.steps, [HopeStep.more1]);
      expect(t.session!.topic, 'overwhelmed');
      expect(t.session!.choice, StressHelp.listen);
      expect(flow.active, isTrue);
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
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice, HopeStep.actionOffer]);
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

    // chat-1: "I just got home" → hindi na "big day tomorrow" kahit mataas ang e5.
    test('e5 LANG ang nagpasya → kailangan ng damdamin sa mensahe', () {
      TopicResult e5(String t) => TopicResult(topic: t, layer: TopicLayer.e5, e5: {t: .89});
      expect(flow.onMessage('i just got home', unknown, topic: e5('big_day_tomorrow')).passes, isTrue);
      expect(flow.onMessage('Tell me what is that', unknown, topic: e5('decision')).passes, isTrue);
      flow.reset();
      final t = flow.onMessage("i can't make myself start", unknown, topic: e5('procrastination'));
      expect(t.move, HopeMove.start);
      expect(t.session!.topic, 'procrastination');
      // Keyword / FTS ang nagpasya → walang pagbabago.
      expect(HopeFlow.trust('x', const TopicResult(topic: 'lonely', layer: TopicLayer.fts))!.topic, 'lonely');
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
      expect(t.steps, [HopeStep.advice, HopeStep.actionOffer]);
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

  // ───────────────────────── H3b ─────────────────────────

  /// Hanggang sa alok (gaya ng HopeChat: itinatala ang inalok).
  HopeTurn toOffer({
    String topic = 'overwhelmed',
    String text = 'ang dami kong gagawin',
    List<HopeAction> actions = const [HopeAction.task, HopeAction.steps],
    bool memoryOn = true,
  }) {
    start(text, topic);
    final t = flow.onMessage('plano na lang', unknown);
    flow.offered(actions, TopicActions.of(topic, memoryOn: memoryOn).toSet());
    return t;
  }

  group('H3b — alok pagkatapos ng advice', () {
    test('advice → [advice, actionOffer]; listen / lighten → walang alok', () {
      final t = toOffer();
      expect(t.steps, [HopeStep.advice, HopeStep.actionOffer]);
      expect(flow.session!.step, HopeStep.actionOffer);
      expect(flow.session!.offered, isTrue);
      expect(flow.session!.actions, [HopeAction.task, HopeAction.steps]);
      for (final c in ['makinig ka lang', 'patawanin mo ako']) {
        flow.reset();
        start('ang dami kong gagawin', 'overwhelmed');
        expect(flow.onMessage(c, unknown).steps, hasLength(1), reason: c);
      }
    });

    test('"sige" → unang alok (task) + hula ng item mula sa kuwento', () {
      toOffer(topic: 'procrastination', text: 'di ko pa nasisimulan yung report');
      final t = flow.onMessage('sige', unknown);
      expect(t.move, HopeMove.act);
      expect(t.act!.action, HopeAction.task);
      expect(t.act!.stage, ActStage.begin);
      expect(t.act!.item, 'report');
      expect(flow.session!.action, HopeAction.task);
    });

    test('"hatiin natin" → steps · "remind me" → reminder (kahit hindi inalok, pwede sa topic)', () {
      toOffer();
      expect(flow.onMessage('hatiin natin', unknown).act!.action, HopeAction.steps);
      flow.reset();
      toOffer();
      final r = flow.onMessage('remind me na lang', unknown);
      expect(r.act!.action, HopeAction.reminder);
      expect(r.act!.item, isNull); // "ang dami kong gagawin" → walang bagay
    });

    test('"wag na" → skip; wala nang alok hanggang 10 min', () {
      toOffer();
      final t = flow.onMessage('wag na', unknown);
      expect(t.move, HopeMove.skip);
      expect(t.steps, [HopeStep.actionSkip]);
      expect(flow.active, isFalse);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice]);
      now = now.add(HopeFlow.idle);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice, HopeStep.actionOffer]);
    });

    test('"mamaya na" → skip · "salamat" → thanks (H5d), wala nang alok', () {
      toOffer();
      expect(flow.onMessage('mamaya na lang', unknown).move, HopeMove.skip);
      now = now.add(HopeFlow.idle);
      toOffer();
      final t = flow.onMessage('salamat zoe', route(ZoeRoute.thanks));
      expect(t.move, HopeMove.close);
      expect(t.steps, [HopeStep.thanks]);
      expect(flow.active, isFalse);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice]);
    });

    test('utos na may oras → pass (pause); pagbalik, sagot pa rin sa alok', () {
      toOffer();
      final p = flow.onMessage('remind me 8pm mag-review', route(ZoeRoute.reminder));
      expect(p.passes, isTrue);
      expect(flow.session!.step, HopeStep.actionOffer);
      expect(flow.onMessage('sige', unknown).move, HopeMove.act);
    });

    test('nagkuwento pa (hindi sagot) → more_1 (H5d), walang bagong alok', () {
      toOffer();
      final t = flow.onMessage('kasi ang dami talaga eh', feeling, topic: sure('overwhelmed'));
      expect(t.steps, [HopeStep.more1]);
      expect(flow.onMessage('salamat', route(ZoeRoute.thanks)).steps, [HopeStep.thanks]);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice]);
    });

    test('ibang sigurado na topic habang may alok → bagong usapan', () {
      toOffer();
      final t = flow.onMessage('pagod na pagod ako galing trabaho', feeling, topic: sure('work_tired'));
      expect(t.move, HopeMove.start);
      expect(t.session!.topic, 'work_tired');
    });

    test('save_win kapag OFF ang memory → hindi pwede (hindi act)', () {
      toOffer(topic: 'self_doubt', text: 'nahihirapan ako', memoryOn: false);
      final t = flow.onMessage('itabi ang panalo', unknown);
      expect(t.move, isNot(HopeMove.act));
    });

    test('noOffer (walang linya) → advice, gaya ng H2', () {
      toOffer();
      flow.noOffer();
      expect(flow.session!.step, HopeStep.advice);
      expect(flow.onMessage('salamat', route(ZoeRoute.thanks)).move, HopeMove.close);
    });

    test('needsTopic: "sige" sa alok → hindi; bagong kuwento → oo', () {
      toOffer();
      expect(flow.needsTopic('sige', unknown), isFalse);
      expect(flow.needsTopic('pagod na pagod ako galing trabaho', feeling), isTrue);
    });
  });

  group('H3b — item / pili / focus / oras / card', () {
    void toAct({String topic = 'overwhelmed'}) {
      toOffer(topic: topic);
      flow.onMessage('sige', unknown);
    }

    test('item: "yung thesis" → act (item)', () {
      toAct();
      flow.wait(HopeStep.actionItem, action: HopeAction.task);
      final t = flow.onMessage('yung thesis', unknown);
      expect(t.move, HopeMove.act);
      expect(t.act!.stage, ActStage.item);
      expect(t.act!.item, 'thesis');
    });

    test('item: "wag na" → skip · utos → pass · mahabang kuwento → bagong mensahe', () {
      toAct();
      flow.wait(HopeStep.actionItem, action: HopeAction.task);
      expect(flow.onMessage('wag na', unknown).move, HopeMove.skip);

      now = now.add(HopeFlow.idle);
      toAct();
      flow.wait(HopeStep.actionItem, action: HopeAction.task);
      expect(flow.onMessage('remind me 8pm mag-review', route(ZoeRoute.reminder)).passes, isTrue);
      expect(flow.session!.step, HopeStep.actionItem);

      const long = 'hindi ko alam kung saan magsisimula kasi sobrang dami talaga ng kailangan kong tapusin';
      final t = flow.onMessage(long, feeling, topic: sure('overwhelmed'));
      expect(t.move, HopeMove.start);
    });

    test('item ng save_win → ang buong sinabi', () {
      toAct(topic: 'self_doubt');
      flow.wait(HopeStep.actionItem, action: HopeAction.saveWin);
      final t = flow.onMessage('na-submit ko na yung report kahapon', unknown);
      expect(t.act!.action, HopeAction.saveWin);
      expect(t.act!.item, 'na-submit ko na yung report kahapon');
    });

    test('panalo na mukhang "done" ("natapos ko kahapon…") → sagot pa rin; utos → pass', () {
      toAct(topic: 'self_doubt');
      flow.wait(HopeStep.actionItem, action: HopeAction.saveWin);
      final t = flow.onMessage('natapos ko kahapon yung report', route(ZoeRoute.done));
      expect(t.move, HopeMove.act);
      expect(t.act!.item, 'natapos ko kahapon yung report');

      flow.wait(HopeStep.actionItem, action: HopeAction.saveWin);
      expect(flow.onMessage('remind me 8pm mag-review', route(ZoeRoute.reminder)).passes, isTrue);
      // Hindi panalo ang tanong ("ano natapos ko kahapon?") → utos (pass).
      expect(flow.onMessage('ano natapos ko kahapon?', route(ZoeRoute.done)).passes, isTrue);
    });

    test('pili: "yung pangalawa" → picked · "bago" → item (hula) · "wag na" → skip', () {
      toAct();
      flow.wait(HopeStep.actionPick, action: HopeAction.task, item: 'report', picks: ['Labada', 'Email kay boss']);
      final t = flow.onMessage('yung pangalawa', unknown);
      expect(t.act!.stage, ActStage.picked);
      expect(t.act!.item, 'Email kay boss');

      flow.wait(HopeStep.actionPick, action: HopeAction.task, item: 'report', picks: ['Labada', 'Email kay boss']);
      final n = flow.onMessage('bago', unknown);
      expect(n.act!.stage, ActStage.item);
      expect(n.act!.item, 'report');

      flow.wait(HopeStep.actionPick, action: HopeAction.task, picks: ['Labada']);
      expect(flow.onMessage('labada', unknown).act!.stage, ActStage.picked);

      flow.wait(HopeStep.actionPick, action: HopeAction.task, picks: ['Labada']);
      expect(flow.onMessage('wag na', unknown).move, HopeMove.skip);
    });

    test('focus: "sige" → focusRemind · oras: "9pm" → on:… (pamagat dala)', () {
      toAct();
      flow.wait(HopeStep.actionFocus, action: HopeAction.task, item: 'Labada');
      final t = flow.onMessage('sige', unknown);
      expect(t.act!.stage, ActStage.focusRemind);
      expect(t.act!.item, 'Labada');

      flow.wait(HopeStep.actionTime, action: HopeAction.reminder, item: 'Unahin: report');
      final r = flow.onMessage('9pm', unknown);
      expect(r.act!.stage, ActStage.time);
      expect(r.act!.action, HopeAction.reminder);
      expect(r.act!.time, 'on:2026-12-10@21:00');
      expect(r.act!.item, 'Unahin: report');
    });

    test('card: ibang kuwento → tapos ang usapan; "oo" ay sa controller', () {
      toAct();
      flow.wait(HopeStep.card, action: HopeAction.task, item: 'report');
      expect(flow.onMessage('remind me 8pm', route(ZoeRoute.reminder)).passes, isTrue);
      expect(flow.session!.step, HopeStep.card);
      final t = flow.onMessage('ewan ko', unknown, topic: unsure(const []));
      expect(t.passes, isTrue);
      expect(flow.active, isFalse);
    });

    test('cardDone: saved → tapos; cancelled → walang alok sa 10 min', () {
      toAct();
      flow.wait(HopeStep.card, action: HopeAction.task, item: 'report');
      flow.cardDone(saved: true, topic: 'overwhelmed');
      expect(flow.active, isFalse);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice, HopeStep.actionOffer]);

      flow.onMessage('sige', unknown);
      flow.wait(HopeStep.card, action: HopeAction.task, item: 'report');
      flow.cardDone(saved: false, topic: 'overwhelmed');
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice]);
    });

    test('chips: act / act:no / pick / pick:new / focus / time', () {
      toOffer();
      final a = flow.onChip('act:steps', topic: 'overwhelmed');
      expect(a.move, HopeMove.act);
      expect(a.act!.action, HopeAction.steps);

      flow.wait(HopeStep.actionPick, action: HopeAction.task, item: 'report', picks: ['Labada']);
      expect(flow.onChip('pick:Labada', topic: 'overwhelmed').act!.stage, ActStage.picked);
      flow.wait(HopeStep.actionPick, action: HopeAction.task, item: 'report', picks: ['Labada']);
      final n = flow.onChip(HopeFlow.pickNew, topic: 'overwhelmed', item: 'report');
      expect(n.act!.stage, ActStage.item);
      expect(n.act!.item, 'report');

      flow.wait(HopeStep.actionFocus, action: HopeAction.task, item: 'Labada');
      expect(flow.onChip(HopeFlow.focusRemind, topic: 'overwhelmed', item: 'Labada').act!.stage,
          ActStage.focusRemind);

      flow.wait(HopeStep.actionTime, action: HopeAction.takeBreak, item: 'Break muna ☕');
      final tm = flow.onChip('time:in:25', topic: 'overwhelmed', action: 'break', item: 'Break muna ☕');
      expect(tm.act!.action, HopeAction.takeBreak);
      expect(tm.act!.time, 'in:25');

      expect(flow.onChip(HopeFlow.actNo, topic: 'overwhelmed').move, HopeMove.skip);
      expect(flow.active, isFalse);
    });

    test('chip pagkatapos mag-expire → gumagana pa rin (topic + item galing sa tanong)', () {
      toOffer();
      now = now.add(const Duration(minutes: 30));
      final t = flow.onChip('time:in:10',
          topic: 'overwhelmed', source: 'ang dami kong gagawin', action: 'reminder', item: 'Unahin: report');
      expect(t.move, HopeMove.act);
      expect(t.act!.action, HopeAction.reminder);
      expect(t.act!.time, 'in:10');
      expect(t.act!.item, 'Unahin: report');
      expect(flow.onChip('act:task').passes, isFalse); // may usapan na ulit
      flow.reset();
      expect(flow.onChip('act:task').passes, isTrue); // walang usapan, walang topic
    });
  });

  group('H4b — small_win (positive flow)', () {
    HopeTurn win(String text, {bool memoryOn = true, CompanionProfile p = CompanionProfile.empty}) =>
        flow.onMessage(text, unknown,
            topic: sure('small_win'), profile: p, lang: ZoeLanguage.tagalog, memoryOn: memoryOn);

    test('ack + ask kahit may naka-save na stressHelp (hindi stress ang panalo)', () {
      final t = win('nakapasa ako sa board exam!', p: const CompanionProfile(stressHelp: StressHelp.advice));
      expect(t.move, HopeMove.start);
      expect(t.steps, [HopeStep.ack, HopeStep.ask]);
      expect(flow.session!.topic, 'small_win');
      expect(flow.session!.step, HopeStep.ask);
    });

    test('memory OFF → ack + listen → more_1 → more_2 → close (walang 🏆)', () {
      final t = win('nakapasa ako sa board exam!', memoryOn: false);
      expect(t.steps, [HopeStep.ack, HopeStep.listen]);
      expect(flow.onMessage('grabe ang hirap ng exam pero kinaya ko', unknown, memoryOn: false).steps,
          [HopeStep.more1]);
      expect(flow.onMessage('tapos umiyak si mama sa tuwa', unknown, memoryOn: false).steps, [HopeStep.more2]);
      final c = flow.onMessage('nagluto pa siya ng pancit', unknown, memoryOn: false);
      expect(c.move, HopeMove.close);
      expect(flow.active, isFalse);
    });

    test('🎉 Kwento → listen → more_1 → more_2 → alok 🏆 → "sige" → save_win (itatanong ang panalo)', () {
      win('nakapasa ako sa board exam!');
      final k = flow.onChip('listen', topic: 'small_win', source: 'nakapasa ako sa board exam!');
      expect(k.steps, [HopeStep.listen]);
      expect(flow.onMessage('ang saya ko, ilang buwan akong nag-review', unknown).steps, [HopeStep.more1]);
      expect(flow.onMessage('tapos umiyak si mama sa tuwa', unknown).steps, [HopeStep.more2]);
      final o = flow.onMessage('nagluto pa siya ng pancit', unknown);
      expect(o.move, HopeMove.choose);
      expect(o.steps, [HopeStep.actionOffer]);
      expect(flow.session!.step, HopeStep.actionOffer);
      expect(flow.session!.offered, isTrue);
      flow.offered(const [HopeAction.saveWin], {HopeAction.saveWin});
      final a = flow.onMessage('sige', unknown);
      expect(a.move, HopeMove.act);
      expect(a.act!.action, HopeAction.saveWin);
      expect(a.act!.item, isNull);
    });

    test('pagkatapos ng kwento: "salamat" → close (walang alok)', () {
      win('nakapasa ako sa board exam!');
      flow.onChip('listen', topic: 'small_win');
      expect(flow.onMessage('salamat zoe', route(ZoeRoute.thanks)).move, HopeMove.close);
    });

    test('🏆 Itabi chip sa ask → save_win agad · ✖ → skip', () {
      win('nakapasa ako sa board exam!');
      final t = flow.onChip('act:save_win', topic: 'small_win');
      expect(t.move, HopeMove.act);
      expect(t.act!.action, HopeAction.saveWin);
      flow.reset();
      win('nakapasa ako sa board exam!');
      expect(flow.onChip(HopeFlow.actNo, topic: 'small_win').move, HopeMove.skip);
    });

    test('type sa ask: "itabi natin" → save_win · "sige" → listen · kuwento na → alok agad', () {
      win('nakapasa ako!');
      expect(flow.onMessage('itabi natin', unknown).act!.action, HopeAction.saveWin);
      flow.reset();
      win('nakapasa ako!');
      expect(flow.onMessage('sige', unknown).steps, [HopeStep.listen]);
      flow.reset();
      win('nakapasa ako!');
      final t = flow.onMessage('ilang taon kong pinaghirapan to, sobrang saya ko', unknown);
      expect(t.steps, [HopeStep.actionOffer]);
    });

    test('malungkot na tono → hindi small_win (lumang script)', () {
      expect(
          flow.onMessage('nakapasa ako pero sobrang lungkot ko pa rin', feeling, topic: sure('small_win')).passes,
          isTrue);
    });

    test('chip ng topic (small_win) habang memory OFF → ack + listen', () {
      final t = flow.onChip('topic:small_win', source: 'natanggap ako sa trabaho', memoryOn: false);
      expect(t.steps, [HopeStep.ack, HopeStep.listen]);
    });
  });

  group('H4b — lonely / note / mga topic', () {
    test('lonely: ⏰ → laging itanong kung sino (walang hula mula sa kuwento)', () {
      toOffer(topic: 'lonely', text: 'wala akong kasabay kumain sa opisina', actions: const [HopeAction.reminder]);
      final t = flow.onMessage('sige', unknown);
      expect(t.act!.action, HopeAction.reminder);
      expect(t.act!.item, isNull);
    });

    test('note: "isulat natin" / "pros and cons" sa decision → note; "make a note" sa overwhelmed → task', () {
      toOffer(
          topic: 'decision',
          text: 'di ko alam kung tatanggapin ko yung offer',
          actions: const [HopeAction.note, HopeAction.reminder]);
      final t = flow.onMessage('isulat natin', unknown);
      expect(t.act!.action, HopeAction.note);
      expect(t.act!.item, 'offer');
      flow.reset();
      toOffer(topic: 'decision', text: 'di ko alam pipiliin ko', actions: const [HopeAction.note, HopeAction.reminder]);
      expect(flow.onMessage('pros and cons please', unknown).act!.action, HopeAction.note);
      flow.reset();
      toOffer();
      expect(flow.onMessage('make a note', unknown).act!.action, HopeAction.task);
    });

    test('boss_coworker: [📝] chip → note, walang hula kapag tao lang ang nasa kuwento', () {
      toOffer(
          topic: 'boss_coworker',
          text: 'my boss yelled at me today',
          actions: const [HopeAction.note, HopeAction.takeBreak]);
      final t = flow.onChip('act:note', topic: 'boss_coworker');
      expect(t.act!.action, HopeAction.note);
      expect(t.act!.item, isNull);
    });

    test('"Tungkol ba \'to sa…?" — salita ng Wave 2 topics', () {
      expect(HopeFlow.topicAnswer('yung sa boss ko', ['boss_coworker', 'work_tired']), 'boss_coworker');
      expect(HopeFlow.topicAnswer('sa tulog', ['sleep_habits', 'motivation_low']), 'sleep_habits');
      expect(HopeFlow.topicAnswer('lonely ako', ['lonely', 'comparison']), 'lonely');
      expect(HopeFlow.topicAnswer('yung desisyon', ['decision', 'self_doubt']), 'decision');
      expect(HopeFlow.topicAnswer('walang gana', ['motivation_low', 'procrastination']), 'motivation_low');
    });

    test('lahat ng 14 topic ay pwedeng chip ng "Tungkol ba \'to sa…?"', () {
      for (final t in TopicRules.topics) {
        flow.reset();
        expect(flow.onChip('topic:$t', source: 'hmm').passes, isFalse, reason: t);
      }
    });
  });

  // ───────────────────────── H5d ─────────────────────────

  group('H5d — kasunod', () {
    void listen([String topic = 'overwhelmed']) {
      flow.reset();
      start('ang dami kong gagawin', topic);
      flow.onMessage('makinig ka lang', unknown);
      expect(flow.session!.step, HopeStep.listen);
    }

    test('nagkukuwento pa: more_1 → more_2 → more_3 → close', () {
      listen();
      expect(flow.onMessage('tapos nagalit pa sila sa akin', unknown).steps, [HopeStep.more1]);
      expect(flow.onMessage('wala man lang nakapansin', unknown).steps, [HopeStep.more2]);
      final t = flow.onMessage('ilang linggo na itong ganito', unknown);
      expect(t.move, HopeMove.follow);
      expect(t.steps, [HopeStep.more3]);
      expect(flow.session!.depth, 3);
      expect(flow.onMessage('nakakapagod na talaga makisama', unknown).move, HopeMove.close);
      expect(flow.active, isFalse);
    });

    final kinds = <String, HopeStep>{
      'paano kung hindi ko matapos?': HopeStep.whatIf,
      'what if I fail?': HopeStep.whatIf,
      'ganun pa rin': HopeStep.didntHelp,
      "that didn't help": HopeStep.didntHelp,
      'lalo akong nalungkot': HopeStep.worse,
      "now I'm even more stressed": HopeStep.worse,
    };
    kinds.forEach((text, step) {
      test('"$text" → ${step.slot}, tuloy ang usapan', () {
        listen();
        final t = flow.onMessage(text, unknown);
        expect(t.move, HopeMove.follow);
        expect(t.steps, [step]);
        expect(flow.session!.step, step);
      });
    });

    test('"okay na ako" → better, "salamat" → thanks: tapos na', () {
      listen();
      final b = flow.onMessage('okay na ako', unknown);
      expect(b.move, HopeMove.close);
      expect(b.steps, [HopeStep.better]);
      expect(flow.active, isFalse);
      listen();
      expect(flow.onMessage('salamat zoe', route(ZoeRoute.thanks)).steps, [HopeStep.thanks]);
      expect(flow.active, isFalse);
    });

    test('"wag na" → close pa rin; "wala" pagkatapos ng tanong ni Zoe → sagot lang (more)', () {
      listen();
      expect(flow.onMessage('wag na', unknown).steps, [HopeStep.close]);
      listen();
      flow.onMessage('tapos nagalit pa sila sa akin', unknown); // more_1: "May ka-share ka ba sa load?"
      expect(flow.onMessage('wala', unknown).steps, [HopeStep.more2]);
    });

    test('"ano sa tingin mo?" → advice + alok muna; may advice na → ask_opinion', () {
      listen();
      final a = flow.onMessage('ano sa tingin mo?', unknown);
      expect(a.move, HopeMove.choose);
      expect(a.steps, [HopeStep.advice, HopeStep.actionOffer]);
      flow.offered(const [HopeAction.task], {HopeAction.task});
      final b = flow.onMessage('what would you do?', unknown);
      expect(b.steps, [HopeStep.askOpinion]);
    });

    test('kasunod kahit maling route: "ano\'ng gagawin ko?" (today) · may araw → listahan', () {
      listen();
      expect(flow.onMessage("ano'ng gagawin ko?", route(ZoeRoute.today)).steps,
          [HopeStep.advice, HopeStep.actionOffer]);
      listen();
      expect(flow.onMessage('ano gagawin ko bukas?', route(ZoeRoute.today)).passes, isTrue);
      expect(flow.session!.step, HopeStep.listen); // naka-pause
      expect(flow.onMessage("ayoko ng ideyang 'yan", const ChatRoute(
              ZoeRoute.memory, ZoeIntent.unknown, UserTone.neutral, learned: true)).steps,
          [HopeStep.didntHelp]);
    });

    test('kuwento na napunta sa listahan ("my dog died yesterday") → makikinig pa rin', () {
      listen();
      expect(flow.onMessage('my dog died yesterday', route(ZoeRoute.done)).steps, [HopeStep.more1]);
      expect(flow.onMessage('nakalimutan ko kasi yung deadline', route(ZoeRoute.missed)).steps, [HopeStep.more2]);
      // Listahan talaga → pass.
      expect(flow.onMessage('ano natapos ko kahapon?', route(ZoeRoute.done)).passes, isTrue);
      expect(flow.onMessage('ipakita mo mga tasks ko today', route(ZoeRoute.today)).passes, isTrue);
      expect(flow.onMessage('natapos kahapon', route(ZoeRoute.done)).passes, isTrue);
    });

    test('utos sa gitna ng kasunod → pass (pause)', () {
      listen();
      flow.onMessage('ganun pa rin', unknown);
      expect(flow.onMessage('remind me 8pm mag-review', route(ZoeRoute.reminder)).passes, isTrue);
      expect(flow.session!.step, HopeStep.didntHelp);
    });

    test('didnt_help: othersFor = ang hindi pa nasusubukan; type "plano na lang" → advice', () {
      listen();
      final t = flow.onMessage('hindi nakatulong', unknown);
      expect(HopeFlow.othersFor(t.session!), [StressHelp.advice, StressHelp.lighten]);
      expect(flow.onMessage('plano na lang', unknown).steps.first, HopeStep.advice);
      flow.offered(const [HopeAction.task], {HopeAction.task});
      final u = flow.onMessage('di pa rin gumana', unknown);
      expect(u.steps, [HopeStep.didntHelp]);
      expect(HopeFlow.othersFor(u.session!), [StressHelp.lighten]);
    });

    test('sa alok: "hindi nakatulong" / "okay na ako" / "mahirap gawin yan" ay hindi "hindi" / "okay" sa alok', () {
      toOffer();
      expect(flow.onMessage('hindi nakatulong', unknown).steps, [HopeStep.didntHelp]);
      flow.reset();
      toOffer();
      expect(flow.onMessage('okay na ako', unknown).steps, [HopeStep.better]);
      flow.reset();
      toOffer();
      expect(flow.onMessage("mahirap gawin 'yan", unknown).steps, [HopeStep.didntHelp]);
      flow.reset();
      toOffer();
      expect(flow.onMessage('yes that helps', unknown).move, HopeMove.act);
      flow.reset();
      toOffer();
      expect(flow.onMessage('sige salamat', route(ZoeRoute.thanks)).move, HopeMove.act);
      flow.reset();
      toOffer();
      expect(flow.onMessage('hindi na, salamat', route(ZoeRoute.thanks)).move, HopeMove.skip);
    });

    test('more_3 → "sige" = plano na; "patawanin mo ako" → lighten', () {
      listen();
      for (final m in ['tapos nagalit sila', 'wala man lang nakapansin', 'ilang linggo na ito']) {
        flow.onMessage(m, unknown);
      }
      expect(flow.session!.step, HopeStep.more3);
      expect(flow.onMessage('sige', unknown).steps.first, HopeStep.advice);
      listen();
      flow.onMessage('tapos nagalit sila', unknown);
      expect(flow.onMessage('something light muna', unknown).steps, [HopeStep.lighten]);
      expect(flow.session!.depth, 0);
    });

    test('kasunod kahit mukhang ibang topic ang salita ("paano kung hindi ako magaling?")', () {
      listen('big_day_tomorrow');
      expect(flow.needsTopic('paano kung hindi ako magaling?', feeling), isFalse);
      expect(flow.onMessage('paano kung hindi ako magaling?', feeling).steps, [HopeStep.whatIf]);
      // Malinaw na ibang kuwento → bagong usapan pa rin.
      final t = flow.onMessage('pagod na pagod ako galing trabaho', feeling, topic: sure('work_tired'));
      expect(t.move, HopeMove.start);
      expect(t.session!.topic, 'work_tired');
    });

    test('sa ask mismo: "okay na ako" → better · "paano kung…" → what_if · "ano\'ng gagawin ko?" → advice', () {
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('okay na ako', unknown).steps, [HopeStep.better]);
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage('paano kung hindi ko matapos?', unknown).steps, [HopeStep.whatIf]);
      flow.reset();
      start('ang dami kong gagawin', 'overwhelmed');
      expect(flow.onMessage("ano'ng gagawin ko?", route(ZoeRoute.today)).steps.first, HopeStep.advice);
    });

    test('small_win: "ano sa tingin mo?" → ask_opinion (walang advice); didnt_help → walang ibang chips', () {
      flow.onMessage('nakapasa ako!', unknown, topic: sure('small_win'));
      flow.onChip('listen', topic: 'small_win');
      expect(flow.onMessage('ano sa tingin mo?', unknown).steps, [HopeStep.askOpinion]);
      final d = flow.onMessage('ganun pa rin', unknown);
      expect(d.steps, [HopeStep.didntHelp]);
      expect(HopeFlow.othersFor(d.session!), isEmpty);
    });
  });

  group('H5d — pagkatapos ng Mood matrix (topic "any")', () {
    setUp(() => flow.openMood('vent_general', 'ang pangit ng araw ko', ToneResult.neutral, ZoeLanguage.both));

    test('"any" ay wala sa TopicRules.topics', () {
      expect(TopicRules.topics, isNot(contains(HopeFlow.anyTopic)));
      expect(flow.session!.topic, HopeFlow.anyTopic);
      expect(flow.session!.askingTopic, isFalse);
    });

    test('more → what_if → ask_opinion (walang advice + alok sa "any")', () {
      expect(flow.onMessage('tapos naiwan ko pa yung payong ko', unknown).steps, [HopeStep.more1]);
      expect(flow.onMessage('paano kung ganito ulit bukas?', unknown).steps, [HopeStep.whatIf]);
      expect(flow.onMessage('ano sa tingin mo?', unknown).steps, [HopeStep.askOpinion]);
      expect(flow.onMessage('plano na lang', unknown).steps, [HopeStep.advice]); // walang alok
    });

    test('sigurado na topic → doon na; tanong na walang kinalaman → pass', () {
      final t = flow.onMessage('pagod na pagod ako galing trabaho', feeling, topic: sure('work_tired'));
      expect(t.move, HopeMove.start);
      flow.openMood('vent_general', 'ang pangit ng araw ko', ToneResult.neutral, ZoeLanguage.both);
      expect(flow.onMessage('ano ang capital ng france?', unknown, topic: unsure(const [])).passes, isTrue);
      expect(flow.active, isFalse);
    });

    test('may kandidato lang → makikinig, hindi magtatanong ng topic', () {
      expect(flow.onMessage('yung report kasi', unknown, topic: unsure(['procrastination'])).steps,
          [HopeStep.more1]);
    });
  });

  group('H5d — itinanong ang topic pero nagkuwento', () {
    test('hindi sagot, walang topic → makikinig (any.more_1), hindi "hindi ko nakuha"', () {
      flow.onMessage('hays, deadline na naman', feeling, topic: unsure(['overwhelmed', 'work_tired']));
      final t = flow.onMessage('pinagalitan kasi ako sa harap ng lahat kanina', unknown, topic: unsure(const []));
      expect(t.move, HopeMove.follow);
      expect(t.steps, [HopeStep.more1]);
      expect(t.session!.topic, HopeFlow.anyTopic);
    });

    test('tanong na walang kinalaman → pass pa rin', () {
      flow.onMessage('hays, deadline na naman', feeling, topic: unsure(['overwhelmed', 'work_tired']));
      expect(flow.onMessage('ano ang capital ng france?', unknown, topic: unsure(const [])).passes, isTrue);
    });
  });

  group('H5d — reopen', () {
    HopeLast last(String topic, {Duration ago = const Duration(hours: 1), StressHelp? choice}) =>
        HopeLast(topic: topic, choice: choice, at: now.subtract(ago));

    test('"ganun pa rin ako kanina" → reopen, walang ack / ask; tuloy sa more', () {
      final t = flow.onMessage('ganun pa rin ako gaya kanina', unknown,
          last: last('overwhelmed', choice: StressHelp.listen));
      expect(t.move, HopeMove.follow);
      expect(t.steps, [HopeStep.reopen]);
      expect(t.session!.topic, 'overwhelmed');
      expect(t.session!.tried, {StressHelp.listen});
      expect(flow.onMessage('hindi pa rin tapos yung report', unknown, topic: unsure(const [])).steps,
          [HopeStep.more1]);
    });

    test('parehong topic pagkalipas ng 10 min → reopen; kaagad / iba / lampas 6 oras → bagong usapan', () {
      HopeTurn say(Duration ago, {String topic = 'overwhelmed'}) {
        flow.reset();
        return flow.onMessage('ang dami kong gagawin', feeling,
            topic: sure(topic), last: last('overwhelmed', ago: ago));
      }

      expect(say(const Duration(hours: 2)).steps, [HopeStep.reopen]);
      expect(say(const Duration(minutes: 3)).steps.first, HopeStep.ack);
      expect(say(const Duration(hours: 2), topic: 'work_tired').session!.topic, 'work_tired');
      expect(say(const Duration(hours: 6)).steps.first, HopeStep.ack);
    });

    test('bagong panalo ay laging bagong cheer (hindi reopen)', () {
      final t = flow.onMessage('nakapasa ulit ako!', unknown,
          topic: sure('small_win'), last: last('small_win', ago: const Duration(hours: 2)));
      expect(t.steps.first, HopeStep.ack);
    });

    test('utos na may "kanina" → hindi reopen', () {
      expect(
          flow.onMessage('remind me yung sinabi ko kanina', route(ZoeRoute.reminder), last: last('overwhelmed')).passes,
          isTrue);
    });

    test('HopeLast encode / parse; sira → null', () {
      final l = last('decision', choice: StressHelp.advice);
      final p = HopeLast.parse(l.encode())!;
      expect(p.topic, 'decision');
      expect(p.choice, StressHelp.advice);
      expect(p.at, l.at);
      expect(HopeLast.parse('any||${now.toIso8601String()}')!.choice, isNull);
      for (final bad in [null, '', 'x', 'bogus|listen|2026-12-16T10:00:00', 'decision|advice|hindi petsa']) {
        expect(HopeLast.parse(bad), isNull, reason: '$bad');
      }
    });
  });
}