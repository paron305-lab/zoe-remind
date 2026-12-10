import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/hope/hope_chat_test.dart
///
/// ZoeHope H2c — HopeFlow sa Zoe Chat (ChatPreviewBrain + HopeChat):
///   ack + ask chips → type / chip → listen | advice | lighten → close
///   • stressHelp na naka-save → walang ask
///   • hindi sigurado → "Tungkol ba 'to sa…?" → chip / type / Iba pa (lumang script)
///   • utos sa gitna → card (pause) · crisis / reset / 10 min → tapos
///   • ibang tao, masaya, walang linya sa DB → lumang script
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

/// Pekeng zoe_hope.db: ang linya ay '[slot]' para madaling i-check.
class _Lines {
  final queries = <HopeQuery>[];
  bool fail = false;

  Future<HopeLine?> pick(HopeQuery q) async {
    queries.add(q);
    if (fail) return null;
    return HopeLine(
      id: queries.length,
      uid: '${q.slot}#${queries.length}',
      section: q.section,
      slot: q.slot,
      lang: q.langKey,
      style: q.styleKey,
      text: '[${q.slot}]',
      source: 'gold',
      rung: 'exact',
    );
  }
}

/// Pekeng TopicDetector: nakatakdang sagot bawat mensahe.
class _Topics extends TopicDetector {
  _Topics(this.map);
  final Map<String, TopicResult> map;
  final asked = <String>[];

  @override
  Future<TopicResult> detect(String text, {bool useE5 = true}) async {
    asked.add(text);
    return map[text] ?? const TopicResult(topic: null, layer: TopicLayer.unsure);
  }
}

TopicResult _sure(String t) => TopicResult(topic: t, layer: TopicLayer.keyword, keyword: {t: 3});
TopicResult _unsure(List<String> c) =>
    TopicResult(topic: null, layer: TopicLayer.unsure, keyword: {for (final t in c) t: 1}, candidates: c);

void main() {
  var now = DateTime(2026, 12, 10, 20, 0);
  late List<ZoeEvent> events;
  late _Lines lines;
  late _Topics topics;
  late HopeChat hope;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  ChatPreviewBrain brain({CompanionProfile profile = CompanionProfile.empty, bool fail = false}) {
    now = DateTime(2026, 12, 10, 20, 0);
    events = [];
    lines = _Lines()..fail = fail;
    topics = _Topics({
      'stressed na ako': _sure('overwhelmed'),
      'nahihirapan ako': _sure('self_doubt'),
      'pagod na ako': _unsure(['work_tired', 'overwhelmed']),
      'pagod si mama galing trabaho': _sure('work_tired'),
      'yay! ang saya ko': _sure('overwhelmed'),
    });
    hope = HopeChat(pick: lines.pick, topics: topics, flow: HopeFlow(clock: () => now));
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      classifier: _NoQwen(),
      mood: () => MoodState.content,
      onMoodEvent: events.add,
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => profile,
      helpAsked: () async => true,
      markHelpAsked: () async {},
      hope: hope,
    );
  }

  /// Mga text ng bubble (TextEntry → text, ClarifyEntry → tanong).
  List<String> texts(List<ChatEntry> r) => [
        for (final e in r)
          if (e is TextEntry)
            e.text
          else if (e is ClarifyEntry)
            e.question,
      ];

  /// May linya ba galing sa ZoeHope ('[slot]')?
  bool hasHope(List<ChatEntry> r) => texts(r).any((t) => t.startsWith('['));

  ClarifyEntry askOf(List<ChatEntry> r) => r.whereType<ClarifyEntry>().single;

  group('ack → ask → pinili → close', () {
    test('"stressed na ako" → ack + ask [🎧 Kwento] [💡 Plano] [😄 Pampagaan]', () async {
      final r = await brain().reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(r), ['[overwhelmed.ack]', '[overwhelmed.ask]']);
      final ask = askOf(r);
      expect(ask.asksHope, isTrue);
      expect(ask.hope, HopeAsk.choice);
      expect(ask.hopeTopic, 'overwhelmed');
      expect(ask.hopeSource, 'stressed na ako');
      expect(ask.chips.map((c) => c.hope), ['listen', 'advice', 'lighten']);
      expect(ask.chips.map((c) => c.label), ['🎧 Kwento', '💡 Plano', '😄 Pampagaan']);
      expect(ask.chips.every((c) => !c.isTime), isTrue);
      // Basa ng EmotionFusion: stressed → gentle si Zoe, Tagalog.
      final q = lines.queries.first;
      expect(q.slot, 'overwhelmed.ack');
      expect(q.lang, ZoeLanguage.tagalog);
      expect(q.tone, UserTone.stressed);
      expect(q.mood, MoodState.gentle);
      expect(events.whereType<UserFeelsDown>(), hasLength(1));
      expect(hope.flow.session!.step, HopeStep.ask);
    });

    test('type "plano na lang" → advice; "salamat" → close + UserPositive', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(await b.reply('plano na lang', ZoeLanguage.tagalog)), ['[overwhelmed.advice]']);
      expect(texts(await b.reply('salamat', ZoeLanguage.tagalog)), ['[overwhelmed.close]']);
      expect(events.whereType<UserPositive>(), hasLength(1));
      expect(hope.flow.active, isFalse);
    });

    test('type na walang tumama → listen; susunod na kuwento → close', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.both);
      expect(texts(await b.reply('ewan ko basta mabigat', ZoeLanguage.both)), ['[overwhelmed.listen]']);
      expect(texts(await b.reply('stressed na ako', ZoeLanguage.both)), ['[overwhelmed.close]']);
    });

    test('chip [😄 Pampagaan] → lighten (content si Zoe, may biro)', () async {
      final b = brain();
      final ask = askOf(await b.reply('stressed na ako', ZoeLanguage.tagalog));
      final r = await b.hopeChip(ask, ask.chips[2], ZoeLanguage.tagalog);
      expect(texts(r), ['[overwhelmed.lighten]']);
      final q = lines.queries.last;
      expect(q.mood, MoodState.content);
      expect(q.humor, isNotEmpty);
      expect(q.tone, UserTone.stressed); // tono ng unang mensahe
    });

    test('English → [🎧 Vent] [💡 Plan] [😄 Cheer me up]', () async {
      final r = await brain().reply('stressed na ako', ZoeLanguage.english);
      expect(askOf(r).chips.map((c) => c.label), ['🎧 Vent', '💡 Plan', '😄 Cheer me up']);
    });

    test('naka-save na stressHelp (listen) → ack + listen, walang ask', () async {
      final r = await brain(profile: const CompanionProfile(stressHelp: StressHelp.listen))
          .reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(r), ['[overwhelmed.ack]', '[overwhelmed.listen]']);
      expect(r.whereType<ClarifyEntry>(), isEmpty);
    });

    test('"nahihirapan ako" (unknown, walang tono) → simula + UserFeelsDown', () async {
      final r = await brain().reply('nahihirapan ako', ZoeLanguage.tagalog);
      expect(texts(r).first, '[self_doubt.ack]');
      expect(events.whereType<UserFeelsDown>(), hasLength(1));
    });
  });

  group('hindi sigurado ang topic', () {
    test('"pagod na ako" → "Tungkol ba \'to sa … o sa …?" [X] [Y] [Iba pa]', () async {
      final r = await brain().reply('pagod na ako', ZoeLanguage.tagalog);
      final ask = askOf(r);
      expect(r, hasLength(1));
      expect(ask.hope, HopeAsk.topic);
      expect(ask.question, "Tungkol ba 'to sa pagod sa trabaho o sa dami ng gagawin?");
      expect(ask.chips.map((c) => c.hope), ['topic:work_tired', 'topic:overwhelmed', 'other']);
      expect(lines.queries, isEmpty);
    });

    test('chip [💼 Pagod sa trabaho] → ack + ask ng work_tired', () async {
      final b = brain();
      final ask = askOf(await b.reply('pagod na ako', ZoeLanguage.tagalog));
      final r = await b.hopeChip(ask, ask.chips.first, ZoeLanguage.tagalog);
      expect(texts(r), ['[work_tired.ack]', '[work_tired.ask]']);
      expect(lines.queries.first.tone, UserTone.tired);
    });

    test('type "sa trabaho" → work_tired', () async {
      final b = brain();
      await b.reply('pagod na ako', ZoeLanguage.tagalog);
      final r = await b.reply('sa trabaho', ZoeLanguage.tagalog);
      expect(texts(r).first, '[work_tired.ack]');
    });

    test('[🤷 Iba pa] → lumang script (walang ZoeHope na linya)', () async {
      final b = brain();
      final ask = askOf(await b.reply('pagod na ako', ZoeLanguage.tagalog));
      final r = await b.hopeChip(ask, ask.chips.last, ZoeLanguage.tagalog);
      expect(r, isNotEmpty);
      expect(hasHope(r), isFalse);
      expect(r.whereType<ClarifyEntry>().where((c) => c.asksHope), isEmpty);
      expect(hope.flow.active, isFalse);
    });

    test('walang kandidato → lumang script, walang tanong', () async {
      final r = await brain().reply('malungkot ako', ZoeLanguage.tagalog);
      expect(hasHope(r), isFalse);
      expect(r.whereType<ClarifyEntry>().where((c) => c.asksHope), isEmpty);
    });
  });

  group('gate / pause / reset', () {
    test('tungkol sa ibang tao → lumang script, hindi tinatanong ang TopicDetector', () async {
      final r = await brain().reply('pagod si mama galing trabaho', ZoeLanguage.tagalog);
      expect(hasHope(r), isFalse);
      expect(topics.asked, isEmpty);
    });

    test('masaya + hindi comeback → lumang script', () async {
      final r = await brain().reply('yay! ang saya ko', ZoeLanguage.both);
      expect(hasHope(r), isFalse);
      expect(lines.queries, isEmpty);
    });

    test('utos sa gitna → card; pagbalik, sagot pa rin sa ask', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      final card = await b.reply('remind me bukas ng 8am mag-review', ZoeLanguage.tagalog);
      expect(card.whereType<ConfirmEntry>(), isNotEmpty);
      expect(hasHope(card), isFalse);
      expect(hope.flow.session!.step, HopeStep.ask); // naka-pause
      expect(texts(await b.reply('plano na lang', ZoeLanguage.tagalog)), ['[overwhelmed.advice]']);
    });

    test('crisis sa gitna → hotline + tapos ang usapan', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      final crisis = await b.reply('gusto ko na mamatay', ZoeLanguage.tagalog);
      expect(texts(crisis).single, contains('1553'));
      expect(hope.flow.active, isFalse);
      expect(hasHope(await b.reply('plano na lang', ZoeLanguage.tagalog)), isFalse);
    });

    test('resetHope (HarmGuard / bagong chat) → tapos', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      b.resetHope();
      expect(hasHope(await b.reply('plano na lang', ZoeLanguage.tagalog)), isFalse);
    });

    test('10 min na walang galaw → tapos', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      now = now.add(const Duration(minutes: 11));
      expect(hasHope(await b.reply('plano na lang', ZoeLanguage.tagalog)), isFalse);
    });

    test('pumalya ang zoe_hope.db (walang ack) → lumang script, walang usapan', () async {
      final b = brain(fail: true);
      final r = await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(r, isNotEmpty);
      expect(hasHope(r), isFalse);
      expect(r.whereType<ClarifyEntry>().where((c) => c.asksHope), isEmpty);
      expect(hope.flow.active, isFalse);
    });

    test('walang HopeChat (lumang test setup) → walang HopeFlow', () async {
      final b = ChatPreviewBrain(
        classifier: _NoQwen(),
        mood: () => MoodState.content,
        onMoodEvent: (_) {},
      );
      final r = await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(r.whereType<ClarifyEntry>().where((c) => c.asksHope), isEmpty);
    });
  });
}