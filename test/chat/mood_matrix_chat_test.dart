import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/mood_week.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/mood_matrix_chat_test.dart
///
/// ZoeHope H5d sa Zoe Chat (ChatPreviewBrain + HopeChat na moodLines: true):
///   • may nararamdaman pero walang topic → '[vent_general]'… (mood ni Zoe BAGO
///     ang mensahe) → kasunod: '[any.more_1]', '[any.better]'…
///   • bored / bati pagkalipas ng ilang araw / "bad day today" na mali ang route
///   • down_streak, naka-save na payo, isang beses bawat araw ang event
///   • masking / crying sa gitna ng usapan · reopen (hope_last) · reset
///   • Plus: si Qwen pa rin, maliban sa sensitibo · pumalya ang db → lumang script
/// Walang database: pekeng linya ('[slot]') at pekeng TopicDetector.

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

class _Lines {
  final queries = <HopeQuery>[];
  bool failMood = false;

  Future<HopeLine?> pick(HopeQuery q) async {
    queries.add(q);
    if (failMood && q.section == 'mood') return null;
    // Walang any.listen / any.advice / any.lighten / any.close sa totoong db.
    const noAny = {'any.listen', 'any.advice', 'any.lighten', 'any.close'};
    if (noAny.contains(q.slot)) return null;
    return HopeLine(
      id: queries.length,
      uid: '${q.slot}#${queries.length}',
      section: q.section,
      slot: q.slot,
      lang: q.langKey,
      style: q.styleKey,
      text: '[${q.slot}]',
      source: 'pack',
      rung: 'exact',
    );
  }

  HopeQuery get lastMood => queries.lastWhere((q) => q.section == 'mood');
}

class _Topics extends TopicDetector {
  _Topics(this.map);
  final Map<String, TopicResult> map;

  @override
  Future<TopicResult> detect(String text, {bool useE5 = true}) async =>
      map[text] ?? const TopicResult(topic: null, layer: TopicLayer.unsure);
}

TopicResult _sure(String t) => TopicResult(topic: t, layer: TopicLayer.keyword, keyword: {t: 3});
TopicResult _unsure(List<String> c) =>
    TopicResult(topic: null, layer: TopicLayer.unsure, keyword: {for (final t in c) t: 1}, candidates: c);

void main() {
  const tl = ZoeLanguage.tagalog;
  final start = DateTime(2026, 12, 16, 15, 0);
  late DateTime now;
  late List<ZoeEvent> events;
  late _Lines lines;
  late HopeChat hope;
  late Map<String, String> settings;
  late int weekCalls;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  HopeChat chat({bool memory = true}) => HopeChat(
        pick: lines.pick,
        topics: _Topics({
          'stressed na ako': _sure('overwhelmed'),
          'umiiyak ako sa pagod': _unsure(['work_tired', 'overwhelmed']),
          'pagod na ako': _unsure(const []),
        }),
        flow: HopeFlow(clock: () => now),
        memoryOn: () async => memory,
        moodLines: true,
        readLast: () async => settings[HopeChat.lastKey],
        writeLast: (v) async => settings[HopeChat.lastKey] = v,
      );

  ChatPreviewBrain brain({
    MoodState mood = MoodState.content,
    String reason = '',
    CompanionProfile profile = CompanionProfile.empty,
    DateTime? lastSeen,
    WeekVibe? week,
    bool memory = true,
    DateTime? at,
    ZoeSpeaker? speaker,
    Map<String, String>? saved,
  }) {
    now = at ?? start;
    events = [];
    lines = _Lines();
    settings = saved ?? {};
    weekCalls = 0;
    hope = chat(memory: memory);
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      classifier: _NoQwen(),
      mood: () => mood,
      moodReason: () => reason,
      lastSeen: (_) async => lastSeen,
      onMoodEvent: events.add,
      weekNote: (_) async {
        weekCalls++;
        return weekCalls == 1 ? week : null;
      },
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => profile,
      helpAsked: () async => true,
      markHelpAsked: () async {},
      hope: hope,
      speaker: speaker,
      pack: speaker == null ? null : (m) async => ContextPack.build(m, now: now),
    );
  }

  List<String> texts(List<ChatEntry> r) => [
        for (final e in r)
          if (e is TextEntry)
            e.text
          else if (e is ClarifyEntry)
            e.question,
      ];

  Future<List<String>> say(ChatPreviewBrain b, String t) async => texts(await b.reply(t, tl));

  group('Mood matrix sa halip na lumang feeling script', () {
    test('"ang pangit ng araw ko" (walang tono) → vent_general + gentle; kuwento → any.more_1; "okay na ako" → any.better',
        () async {
      final b = brain();
      expect(await say(b, 'ang pangit ng araw ko'), ['[vent_general]']);
      expect(events.whereType<UserFeelsDown>(), hasLength(1));
      expect(hope.flow.session!.topic, HopeFlow.anyTopic);
      expect(await say(b, 'tapos naiwan ko pa yung payong ko'), ['[any.more_1]']);
      expect(await say(b, 'okay na ako'), ['[any.better]']);
      expect(events.whereType<UserPositive>(), hasLength(1));
      expect(hope.flow.active, isFalse);
    });

    test('mood ni Zoe BAGO ang mensahe ang ginagamit (hindi ang gentle na dulot nito)', () async {
      await say(brain(mood: MoodState.happy), 'pagod na ako');
      expect(lines.lastMood.slot, 'vent_general');
      expect(lines.lastMood.mood, MoodState.happy);
      expect(lines.lastMood.tone, UserTone.tired);
      expect(events.whereType<UserFeelsDown>(), hasLength(1));
    });

    test('"umiiyak ako sa pagod" na hindi sigurado ang topic → crying, hindi "Tungkol ba \'to sa…?"', () async {
      final r = await brain().reply('umiiyak ako sa pagod', tl);
      expect(texts(r), ['[crying]']);
      expect(r.whereType<ClarifyEntry>(), isEmpty);
    });

    test('"natapos ko na, pero ubos na ako" → done_but_tired · "masaya pero pagod" → mixed', () async {
      expect(await say(brain(), 'nagawa ko pero ubos na ako'), ['[done_but_tired]']);
      expect(await say(brain(), 'masaya pero pagod'), ['[mixed]']);
    });

    test('may topic → HopeFlow pa rin (hindi Mood matrix)', () async {
      expect(await say(brain(), 'stressed na ako'), ['[overwhelmed.ack]', '[overwhelmed.ask]']);
    });

    test('tungkol sa ibang tao → hindi', () async {
      final r = await say(brain(), 'umiiyak si mama kanina');
      expect(r.any((t) => t.startsWith('[')), isFalse);
    });

    test('pumalya ang db → lumang feeling script', () async {
      final b = brain();
      lines.failMood = true;
      final r = await say(b, 'pagod na ako');
      expect(r, isNotEmpty);
      expect(r.first.startsWith('['), isFalse);
      expect(hope.flow.active, isFalse);
    });

    test('crisis → hotline, hindi Mood matrix; burado ang usapan at hope_last', () async {
      final b = brain();
      await say(b, 'ang pangit ng araw ko');
      expect(settings[HopeChat.lastKey], startsWith('any|'));
      expect((await say(b, 'gusto ko na mamatay')).single, contains('1553'));
      expect(hope.flow.active, isFalse);
      expect(settings[HopeChat.lastKey], '');
      expect((await say(b, 'ganun pa rin ako gaya kanina')).any((t) => t == '[any.reopen]'), isFalse);
    });
  });

  group('bati, bored, maling route', () {
    test('"bored ako" → bored; kuwento → isa pang linya, tapos dating daan', () async {
      final b = brain();
      expect(await say(b, 'bored ako'), ['[bored]']);
      expect(hope.flow.active, isFalse);
      expect(await say(b, 'something silly siguro'), ['[bored]']);
      expect((await say(b, 'something silly siguro')).first.startsWith('['), isFalse);
    });

    test('"bored ako" → utos → ibang mensahe: hindi na isinusunod ang bored', () async {
      final b = brain();
      await say(b, 'bored ako');
      await b.reply('remind me bukas ng 8am mag-review', tl);
      expect((await say(b, 'something silly siguro')).first.startsWith('['), isFalse);
    });

    test('"excited ako!!" → excited + UserPositive isang beses lang', () async {
      expect(await say(brain(), 'excited ako!!'), ['[excited]']);
      expect(events.whereType<UserPositive>(), hasLength(1));
    });

    test('"hi zoe" pagkalipas ng 5 araw → back_after_gone (isang beses); kahapon lang → dating bati', () async {
      final b = brain(lastSeen: start.subtract(const Duration(days: 5)));
      expect(await say(b, 'hi zoe'), ['[back_after_gone]']);
      expect((await say(b, 'hello')).first, isNot('[back_after_gone]'));
      final c = brain(lastSeen: start.subtract(const Duration(days: 1)));
      expect((await say(c, 'hi zoe')).first.startsWith('['), isFalse);
    });

    test('"bad day today" (dati: listahan ngayong araw) → vent_general; tanong → hindi', () async {
      expect(await say(brain(), 'bad day today'), ['[vent_general]']);
      expect(await say(brain(), 'thankful ako today'), ['[grateful]']);
    });

    test('"you didn\'t remind me" → after_zoe_mistake, walang bagong reminder card', () async {
      final r = await brain().reply("you didn't remind me", ZoeLanguage.english);
      expect(texts(r), ['[after_zoe_mistake]']);
      expect(r.whereType<ConfirmEntry>(), isEmpty);
      expect(lines.lastMood.mood, MoodState.sorry);
    });

    test('utos → card pa rin', () async {
      final r = await brain().reply('remind me bukas ng 8am mag-review', tl);
      expect(r.whereType<ConfirmEntry>(), isNotEmpty);
    });
  });

  group('konteksto', () {
    test('3+ araw nang mabigat → down_streak, wala nang "Mukhang busy ang linggo mo"', () async {
      final b = brain(week: WeekVibe.busy);
      expect(await say(b, 'pagod na ako'), ['[down_streak]']);
      expect(weekCalls, 1);
    });

    test('2 AM + pagod → late_night isang beses; sunod na gabing-usapan → vent_general', () async {
      final b = brain(at: DateTime(2026, 12, 16, 2), mood: MoodState.sleepy, reason: 'night');
      expect(await say(b, 'pagod na ako'), ['[late_night]']);
      expect(lines.lastMood.mood, MoodState.sleepy);
      expect(await say(b, 'salamat'), ['[any.thanks]']);
      expect(await say(b, 'pagod na ako'), ['[vent_general]']);
    });

    test('overdue ang dahilan ng gentle → overdue_pile', () async {
      expect(await say(brain(mood: MoodState.gentle, reason: 'overdue:4'), 'pagod na ako'), ['[overdue_pile]']);
    });

    test('naka-save na "payo" → isusunod agad; "makinig" → linya lang', () async {
      final a = await say(brain(profile: const CompanionProfile(stressHelp: StressHelp.advice)), 'pagod na ako');
      expect(a.first, '[vent_general]');
      expect(a, hasLength(2));
      expect(await say(brain(profile: const CompanionProfile(stressHelp: StressHelp.listen)), 'pagod na ako'),
          ['[vent_general]']);
    });
  });

  group('kasunod sa chat', () {
    test('didnt_help → chips ng HINDI pa nasusubukan; more_3 → any.more_3 + [🎧 Kwento pa]', () async {
      final b = brain();
      await say(b, 'stressed na ako');
      await say(b, 'makinig ka lang');
      final d = (await b.reply('hindi nakatulong', tl)).whereType<ClarifyEntry>().single;
      expect(d.question, '[overwhelmed.didnt_help]');
      expect(d.chips.map((c) => c.hope), ['advice', 'lighten']);
      expect(d.asksHope, isTrue);
      final l = await b.hopeChip(d, d.chips.last, tl);
      expect(texts(l), ['[overwhelmed.lighten]']);

      expect(await say(b, 'tapos nagalit pa sila sa akin'), ['[overwhelmed.more_1]']);
      expect(await say(b, 'wala man lang nakapansin'), ['[overwhelmed.more_2]']);
      final m = (await b.reply('ilang linggo na itong ganito', tl)).whereType<ClarifyEntry>().single;
      expect(m.question, '[any.more_3]');
      expect(m.chips.map((c) => c.label), ['🎧 Kwento pa', '💡 Plano', '😄 Pampagaan']);
      expect(m.hopeTopic, 'overwhelmed');
    });

    test('"ano\'ng gagawin ko?" sa gitna ng usapan → payo, hindi listahan ngayong araw', () async {
      final b = brain();
      await say(b, 'stressed na ako');
      await say(b, 'makinig ka lang');
      expect(await say(b, "ano'ng gagawin ko?"), ['[overwhelmed.advice]', '[overwhelmed.action_offer]']);
    });

    test('"okay lang ako" sa gitna → masking, tapos na (hindi pinipilit)', () async {
      final b = brain();
      await say(b, 'stressed na ako');
      await say(b, 'makinig ka lang');
      expect(await say(b, 'okay lang ako'), ['[masking]']);
      expect(hope.flow.active, isFalse);
    });

    test('"wag na" pagkatapos ng Mood matrix → maikling close (code)', () async {
      final b = brain();
      await say(b, 'ang pangit ng araw ko');
      final r = await say(b, 'wag na');
      expect(r, [HopeChat.codeLine(HopeStep.close, tl)]);
      expect(hope.flow.active, isFalse);
    });

    test('didnt_help sa "any" → 3 chips; [💡 Plano] → lumang linya ng payo', () async {
      final b = brain();
      await say(b, 'ang pangit ng araw ko');
      final d = (await b.reply('ganun pa rin', tl)).whereType<ClarifyEntry>().single;
      expect(d.chips, hasLength(3));
      final r = await b.hopeChip(d, d.chips[1], tl);
      expect(r, hasLength(1)); // walang alok sa "any"
      expect(texts(r).single.startsWith('['), isFalse);
    });
  });

  group('reopen (hope_last)', () {
    test('nakasave ang topic + pinili lang; bagong bukas ng app pagkalipas ng 2 oras → reopen', () async {
      final b = brain();
      await say(b, 'stressed na ako');
      await say(b, 'makinig ka lang');
      final raw = settings[HopeChat.lastKey]!;
      expect(raw, startsWith('overwhelmed|listen|'));
      expect(raw, isNot(contains('stressed')));

      final c = brain(saved: {...settings}, at: start.add(const Duration(hours: 2)));
      expect(await say(c, 'ganun pa rin ako gaya kanina'), ['[overwhelmed.reopen]']);
      final old = brain(saved: {HopeChat.lastKey: raw}, at: start.add(const Duration(hours: 7)));
      expect((await say(old, 'ganun pa rin ako gaya kanina')).first, isNot('[overwhelmed.reopen]'));
    });

    test('OFF ang long-term memory → hindi sine-save (RAM lang)', () async {
      final b = brain(memory: false);
      await say(b, 'stressed na ako');
      expect(settings, isEmpty);
      now = now.add(const Duration(hours: 1));
      expect(await say(b, 'ganun pa rin ako gaya kanina'), ['[overwhelmed.reopen]']);
    });
  });

  group('Zoe Plus', () {
    ZoeSpeaker speaker(List<String> asked) => ZoeSpeaker(
          canSpeak: () async => true,
          generate: (m) {
            asked.add(m.last.text);
            return Stream.value('Ang bigat ng araw mo. Nandito lang ako 💜');
          },
          stop: () {},
          modelName: () => 'Qwen3.5-2B-test',
          timeout: const Duration(milliseconds: 300),
          clock: () => now,
          load: () async {},
        );

    test('vent_general → si Qwen ang nagsasalita (script = fallback); crying → script lang', () async {
      final asked = <String>[];
      final b = brain(speaker: speaker(asked));
      final r = await b.reply('ang pangit ng araw ko', tl);
      expect(asked, hasLength(1));
      final e = r.single as TextEntry;
      expect(e.ai?.fallback ?? e.text, '[vent_general]');

      asked.clear();
      expect(await say(b, 'umiiyak na naman ako'), ['[crying]']);
      expect(asked, isEmpty);
    });
  });
}