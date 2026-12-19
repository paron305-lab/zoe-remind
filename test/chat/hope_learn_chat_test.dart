import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_learner.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/learn_lines.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/hope_learn_chat_test.dart
///
/// ZoeHope H5e sa Zoe Chat (ChatPreviewBrain + HopeChat + HopeLearner):
///   • ano ang binibilang na GINAMIT / GUMAAN / HINDI, isang beses bawat gamit
///   • ayos ng chips, "Last time, nakatulong yata…" at ang mga sagot dito
///   • kusang natatandaan, napapalitan, nakakalimutan; ang SINABI ng user ay hindi
///   • 👍 / 👎: aling bubble ang may button; 👍 = nakatulong; remix ni Qwen
/// Walang database: pekeng linya ('[slot]'), pekeng TopicDetector, bilang sa memory.

class _NoQwen extends IntentClassifier {
  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async => null;
}

class _NoSearch extends SearchRepository {
  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async =>
      const [];
}

class _Topics extends TopicDetector {
  _Topics(this.map);
  final Map<String, String> map;

  @override
  Future<TopicResult> detect(String text, {bool useE5 = true}) async {
    final t = map[text];
    return t == null
        ? const TopicResult(topic: null, layer: TopicLayer.unsure)
        : TopicResult(topic: t, layer: TopicLayer.keyword, keyword: {t: 3});
  }
}

void main() {
  const tl = ZoeLanguage.tagalog;
  const l = StressHelp.listen, a = StressHelp.advice, f = StressHelp.lighten;

  late DateTime now;
  late MemoryHopeStatsStore stats;
  late Map<String, String> settings;
  late SavedHelp? saved;
  late bool memoryOn;
  late HopeChat hope;
  late HopeLearner learner;
  late ChatPreviewBrain brain;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  Future<HopeLine?> pick(HopeQuery q) async => HopeLine(
        id: 1,
        uid: 'u.${q.slot}',
        section: q.section,
        slot: q.slot,
        lang: q.langKey,
        style: q.styleKey,
        text: q.slot == 'overwhelmed.listen' ? 'Ang bigat niyan. Nandito lang ako, makikinig ako.' : '[${q.slot}]',
        action: q.slot.endsWith('action_offer') ? 'rest' : null,
        source: 'pack',
        rung: 'exact',
      );

  ChatPreviewBrain make({ZoeSpeaker? speaker}) {
    learner = HopeLearner(
      stats: stats,
      memoryOn: () async => memoryOn,
      readSaved: () async => saved,
      writeSaved: (h, _) async => saved = SavedHelp(h, learned: true),
      dropSaved: () async => saved = null,
      readSetting: (k) async => settings[k],
      writeSetting: (k, v) async => settings[k] = v,
      clock: () => now,
    );
    hope = HopeChat(
      pick: pick,
      topics: _Topics({
        'stressed na ako': 'overwhelmed',
        'pagod na ako sa trabaho': 'work_tired',
        'di ako makapili': 'decision',
        'nakapasa ako!': 'small_win',
      }),
      flow: HopeFlow(clock: () => now),
      memoryOn: () async => memoryOn,
      moodLines: true,
      learner: learner,
    );
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => memoryOn,
      classifier: _NoQwen(),
      mood: () => MoodState.content,
      onMoodEvent: (_) {},
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => CompanionProfile(stressHelp: saved?.help),
      helpAsked: () async => true,
      markHelpAsked: () async {},
      hope: hope,
      speaker: speaker,
      pack: speaker == null ? null : (m) async => ContextPack.build(m, now: now),
    );
  }

  setUp(() {
    now = DateTime(2026, 12, 17, 15);
    stats = MemoryHopeStatsStore();
    settings = {};
    saved = null;
    memoryOn = true;
    brain = make();
  });

  /// Sabihin ni user; isang minuto bawat mensahe.
  Future<List<ChatEntry>> say(String t) {
    now = now.add(const Duration(minutes: 1));
    return brain.reply(t, tl);
  }

  Future<List<ChatEntry>> tap(ClarifyEntry ask, StressHelp h) {
    now = now.add(const Duration(minutes: 1));
    return brain.hopeChip(ask, ask.chips.firstWhere((c) => c.hope == h.value), tl);
  }

  /// Bagong usapan: bagong chat pagkalipas ng [gap].
  void newChat([Duration gap = const Duration(hours: 8)]) {
    brain.resetHope();
    now = now.add(gap);
  }

  String line(ChatEntry e) => e is TextEntry ? e.text : (e as ClarifyEntry).question;
  List<String?> chips(ChatEntry e) => [for (final c in (e as ClarifyEntry).chips) c.hope];

  Future<String> count(String topic, StressHelp h) async {
    for (final s in await stats.all()) {
      if (s.topic == topic && s.help == h) return '${s.tries}/${s.helped}/${s.hurt}';
    }
    return '-';
  }

  group('ano ang binibilang', () {
    test('chip → ginamit; "okay na ako" → gumaan', () async {
      final r = await say('stressed na ako');
      await tap(r.last as ClarifyEntry, l);
      expect(await count('overwhelmed', l), '1/0/0');
      await say('okay na ako');
      expect(await count('overwhelmed', l), '1/1/0');
    });

    test('typed "plano na lang" → ginamit; basta kuwento → hindi', () async {
      await say('stressed na ako');
      await say('plano na lang');
      expect(await count('overwhelmed', a), '1/0/0');

      newChat();
      await say('stressed na ako');
      await say('sabay-sabay kasi ang mga deadline ko sa school'); // nakikinig, hindi pinili
      await say('okay na ako');
      expect(await count('overwhelmed', l), '-');
    });

    test('"ganun pa rin" → hindi gumana, isang beses lang; ang susunod na chip ay bagong gamit', () async {
      final r = await say('stressed na ako');
      await tap(r.last as ClarifyEntry, l);
      final other = await say('ganun pa rin');
      expect(await count('overwhelmed', l), '1/0/1');
      await say('ganun pa rin');
      expect(await count('overwhelmed', l), '1/0/1');
      await tap(other.last as ClarifyEntry, f);
      await say('salamat');
      expect(await count('overwhelmed', l), '1/0/1');
      expect(await count('overwhelmed', f), '1/1/0');
    });

    test('mas mabigat na kuwento habang nakikinig → walang resulta', () async {
      final r = await say('stressed na ako');
      await tap(r.last as ClarifyEntry, l);
      await say('pagod na pagod na talaga ako dito');
      expect(await count('overwhelmed', l), '1/0/0');
    });

    test('tinanggap ang card pagkatapos ng plano → gumaan; Cancel → wala', () async {
      const card = HopeCard(topic: 'overwhelmed', action: 'rest');
      await say('stressed na ako');
      await say('plano na lang');
      await hope.cardDone(card, saved: false, lang: tl);
      expect(await count('overwhelmed', a), '1/0/0');
      newChat();
      await say('stressed na ako');
      await say('plano na lang');
      await hope.cardDone(card, saved: true, lang: tl);
      expect(await count('overwhelmed', a), '2/1/0');
    });

    test('small_win → hindi binibilang; OFF ang memory → walang binibilang', () async {
      final r = await say('nakapasa ako!');
      await tap(r.last as ClarifyEntry, l);
      await say('salamat');
      memoryOn = false;
      newChat();
      final q = await say('stressed na ako');
      await tap(q.last as ClarifyEntry, l);
      await say('okay na ako');
      expect(await stats.all(), isEmpty);
    });

    test('crisis → tapos ang usapan; ang sumunod na "okay na ako" ay walang bilang', () async {
      final r = await say('stressed na ako');
      await tap(r.last as ClarifyEntry, l);
      await say('gusto ko nang mamatay');
      await say('okay na ako');
      expect(await count('overwhelmed', l), '1/0/0');
    });
  });

  group('ayos ng chips + pahiwatig', () {
    test('ang nakatulong ang unang chip, at iyon ang tanong', () async {
      await stats.bump('overwhelmed', a, tries: 1, helped: 1);
      final r = await say('stressed na ako');
      expect(line(r.first), '[overwhelmed.ack]');
      expect(LearnLines.optionsFor(a, tl), contains(line(r.last)));
      expect(chips(r.last), ['advice', 'listen', 'lighten']);
      expect(settings[HopeLearner.hintKey], isNotEmpty);
    });

    test('isang beses bawat 7 araw; chips ay nakaayos pa rin', () async {
      await stats.bump('overwhelmed', f, tries: 1, helped: 1);
      await say('stressed na ako');
      newChat(const Duration(days: 2));
      final r = await say('stressed na ako');
      expect(line(r.last), '[overwhelmed.ask]');
      expect(chips(r.last).first, 'lighten');
      newChat(const Duration(days: 6));
      expect(LearnLines.optionsFor(f, tl), contains(line((await say('stressed na ako')).last)));
    });

    test('ibang topic → karaniwang tanong', () async {
      await stats.bump('work_tired', l, tries: 1, helped: 1);
      expect(line((await say('stressed na ako')).last), '[overwhelmed.ask]');
    });

    for (final yes in ['oo', 'sige', 'ganun ulit', 'same']) {
      test('"$yes" → ang nakatulong dati, at ginamit', () async {
        await stats.bump('overwhelmed', f, tries: 1, helped: 1);
        await say('stressed na ako');
        expect(line((await say(yes)).first), '[overwhelmed.lighten]');
        expect(await count('overwhelmed', f), '2/1/0');
      });
    }

    for (final no in ['iba naman', 'hindi', 'something else']) {
      test('"$no" → karaniwang tanong, nasa dulo ang dati', () async {
        await stats.bump('overwhelmed', l, tries: 1, helped: 1);
        await say('stressed na ako');
        final r = await say(no);
        expect(line(r.single), '[overwhelmed.ask]');
        expect(chips(r.single).last, 'listen');
        expect(await count('overwhelmed', l), '1/1/0');
        // "oo" ngayon ay hindi na sagot sa pahiwatig.
        expect(hope.flow.session!.hint, isNull);
      });
    }

    test('"wag na" → tapos; "plano na lang" → iyon; kuwento → makikinig', () async {
      await stats.bump('overwhelmed', f, tries: 1, helped: 1);
      await say('stressed na ako');
      expect(line((await say('wag na')).single), '[overwhelmed.close]');

      settings.clear();
      newChat();
      await say('stressed na ako');
      expect(line((await say('plano na lang')).first), '[overwhelmed.advice]');

      settings.clear();
      newChat();
      await say('stressed na ako');
      expect(line((await say('ganun pa rin kasi sa bahay')).first), contains('makikinig'));
      expect(await count('overwhelmed', l), '-');
    });

    test('didnt_help → natitirang chips ayon sa nakatulong', () async {
      await stats.bump('lonely', f, tries: 2, helped: 2);
      final r = await say('stressed na ako');
      await tap(r.last as ClarifyEntry, l);
      expect(chips((await say('ganun pa rin')).last), ['lighten', 'advice']);
    });
  });

  group('kusang natatandaan', () {
    Future<void> talk(String text, StressHelp h, String end) async {
      newChat(const Duration(days: 8));
      final r = await say(text);
      await tap(r.last as ClarifyEntry, h);
      await say(end);
    }

    test('3 gamit + gumaan → laktaw ang tanong sa mabigat na topic; sa desisyon ay nagtatanong pa rin', () async {
      await talk('stressed na ako', l, 'okay na ako');
      await talk('pagod na ako sa trabaho', l, 'okay na ako');
      expect(saved, isNull);
      await talk('stressed na ako', l, 'salamat');
      expect(saved?.help, l);
      expect(saved?.learned, isTrue);
      expect(settings[HopeLearner.autoKey], 'listen');

      newChat();
      final r = await say('pagod na ako sa trabaho');
      expect([for (final e in r) line(e)], ['[work_tired.ack]', '[work_tired.listen]']);
      expect(await count('work_tired', l), '2/1/0'); // ginamit nang kusa

      newChat();
      expect(line((await say('di ako makapili')).last), '[decision.ask]');
    });

    test('hindi na gumagana → kinakalimutan, at nagtatanong ulit', () async {
      await stats.bump('overwhelmed', l, tries: 3, helped: 2);
      saved = const SavedHelp(l, learned: true);
      for (var i = 0; i < 2; i++) {
        newChat();
        await say('stressed na ako');
        await say('ganun pa rin');
      }
      expect(await count('overwhelmed', l), '5/2/2');
      expect(saved, isNull);
      newChat();
      expect((await say('stressed na ako')).last, isA<ClarifyEntry>());
    });

    test('may mas nakakatulong → napapalitan', () async {
      await stats.bump('overwhelmed', l, tries: 3, helped: 2);
      await stats.bump('overwhelmed', a, tries: 4, helped: 2);
      saved = const SavedHelp(l, learned: true);
      await say('stressed na ako');
      await say('plano na lang');
      await say('okay na ako');
      expect(saved?.help, a);
    });

    test('SINABI ng user → hindi ginagalaw, at sinusunod sa lahat ng topic', () async {
      await stats.bump('overwhelmed', l, tries: 9, helped: 9);
      saved = const SavedHelp(a, learned: false);
      await say('stressed na ako');
      await say('okay na ako');
      expect(saved?.help, a);
      expect(saved?.learned, isFalse);
      newChat();
      expect(line((await say('di ako makapili'))[1]), '[decision.advice]');
    });

    test('binura ng user sa Settings → hindi na ibinabalik', () async {
      await stats.bump('overwhelmed', l, tries: 3, helped: 2);
      settings[HopeLearner.autoKey] = 'listen';
      final r = await say('stressed na ako');
      await tap(r.last as ClarifyEntry, l);
      await say('okay na ako');
      expect(saved, isNull);
    });
  });

  group('👍 / 👎 sa linya', () {
    test('piniling tulong at pakikinig → may line; ack, ask, close → wala', () async {
      final r = await say('stressed na ako');
      expect((r.first as TextEntry).line, isNull);
      final c = (await tap(r.last as ClarifyEntry, l)).single as TextEntry;
      expect(c.line!.uid, 'u.overwhelmed.listen');
      expect(c.line!.slotKey, 'topic/overwhelmed.listen/tagalog');
      expect((c.line!.topic, c.line!.help), ('overwhelmed', 'listen'));
      expect(((await say('ang dami kasi talaga nila')).single as TextEntry).line!.uid, 'u.overwhelmed.more_1');
      expect(((await say('wag na')).single as TextEntry).line, isNull);
    });

    test('Mood matrix → may line, maliban sa sensitibo; small talk → may line, maliban sa script lang', () async {
      // Walang talkPick sa test na ito → fallback ang small talk → walang line.
      expect(((await say('ang pangit ng araw ko')).first as TextEntry).line!.slotKey, 'mood/vent_general/tagalog');
      newChat();
      expect(((await say('umiiyak ako')).first as TextEntry).line, isNull);
      newChat();
      expect(((await say('may joke ka ba')).first as TextEntry).line, isNull);
    });

    test('👍 → gumaan (isang beses); binawi → balik; pagkatapos ng resulta → walang dagdag', () async {
      final r = await say('stressed na ako');
      final c = (await tap(r.last as ClarifyEntry, l)).single as TextEntry;
      await brain.lineLiked(c.line!, tl);
      await brain.lineLiked(c.line!, tl);
      expect(await count('overwhelmed', l), '1/1/0');
      await brain.lineLiked(c.line!, tl, on: false);
      expect(await count('overwhelmed', l), '1/0/0');
      await say('okay na ako');
      expect(await count('overwhelmed', l), '1/1/0');
      await brain.lineLiked(c.line!, tl, on: false); // hindi sa 👍 galing
      expect(await count('overwhelmed', l), '1/1/0');
    });

    test('Plus: ang remix ni Qwen ay may kaparehong line', () async {
      brain = make(
        speaker: ZoeSpeaker(
          canSpeak: () async => true,
          generate: (_) => Stream.value('—'),
          generateMax: (m, {required maxTokens, required voice}) =>
              Stream.value('Ang bigat niyan, ha. Nandito lang ako, makikinig ako 💜'),
          stop: () {},
          modelName: () => 'Qwen3.5-2B-test',
          timeout: const Duration(milliseconds: 300),
          clock: () => now,
          load: () async {},
        ),
      );
      final r = await say('stressed na ako');
      final c = (await tap(r.last as ClarifyEntry, l)).single as TextEntry;
      expect(c.ai, isNotNull);
      expect(c.line!.uid, 'u.overwhelmed.listen');
    });
  });

  test('pumalya ang bilang → tuloy ang usapan', () async {
    final broken = HopeLearner(stats: _Broken(), memoryOn: () async => true, clock: () => now);
    hope = HopeChat(
      pick: pick,
      topics: _Topics({'stressed na ako': 'overwhelmed'}),
      flow: HopeFlow(clock: () => now),
      learner: broken,
    );
    final route = await hope.learner!.view();
    expect(route.stats, isEmpty);
    await broken.onLiked('overwhelmed', l, tl);
    expect(LearnView.none.hintFor('overwhelmed'), isNull);
  });
}

class _Broken implements HopeStatsStore {
  @override
  Future<List<HelpStat>> all() async => throw StateError('db');

  @override
  Future<void> bump(String topic, StressHelp help, {int tries = 0, int helped = 0, int hurt = 0}) async =>
      throw StateError('db');

  @override
  Future<void> clear() async => throw StateError('db');
}