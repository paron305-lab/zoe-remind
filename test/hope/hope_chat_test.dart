import 'dart:io';

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/action_bridge.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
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
/// H3b — action bridge (alok → item / pili / focus / oras → card → done / skip):
///   • chips ayon sa tag ng linya · OFF memory → walang 🏆
///   • task card / pili ng bukas na task / steps card / reminder + oras / rest /
///     panalo (memory card, hindi auto-save) · ✖ → skip · Kwento / Pampagaan → walang alok
/// Walang database: pekeng linya ('[slot]', o nakatakdang text / tag) at pekeng
/// TopicDetector.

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

/// Pekeng zoe_hope.db: ang linya ay '[slot]' para madaling i-check — o ang
/// nakatakda sa [text] / [action] (H3b: tag ng alok, pamagat, steps).
class _Lines {
  final queries = <HopeQuery>[];
  final text = <String, String>{};
  final action = <String, String>{};
  bool fail = false;

  Future<HopeLine?> pick(HopeQuery q) async {
    queries.add(q);
    if (fail) return null;
    final t = text[q.slot] ?? '[${q.slot}]';
    return HopeLine(
      id: queries.length,
      uid: '${q.slot}#${queries.length}',
      section: q.section,
      slot: q.slot,
      lang: q.langKey,
      style: q.styleKey,
      text: t,
      action: action[q.slot],
      vars: {if (t.contains('{item}')) 'item', if (t.contains('{name}')) 'name'},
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

  ChatPreviewBrain brain({
    CompanionProfile profile = CompanionProfile.empty,
    bool fail = false,
    List<String> open = const [],
    bool memory = false,
  }) {
    now = DateTime(2026, 12, 10, 20, 0);
    events = [];
    lines = _Lines()..fail = fail;
    topics = _Topics({
      'stressed na ako': _sure('overwhelmed'),
      'nahihirapan ako': _sure('self_doubt'),
      'pagod na ako': _unsure(['work_tired', 'overwhelmed']),
      'pagod si mama galing trabaho': _sure('work_tired'),
      'yay! ang saya ko': _sure('overwhelmed'),
      'stressed ako, di ko pa nasisimulan yung report': _sure('procrastination'),
      'pagod na pagod ako sa trabaho': _sure('work_tired'),
    });
    hope = HopeChat(
      pick: lines.pick,
      topics: topics,
      flow: HopeFlow(clock: () => now),
      openTasks: () async => open,
      memoryOn: () async => memory,
    );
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

    test('type "plano na lang" → advice + alok (H3b); "salamat" → thanks (H5d) + UserPositive', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(await b.reply('plano na lang', ZoeLanguage.tagalog)),
          ['[overwhelmed.advice]', '[overwhelmed.action_offer]']);
      expect(texts(await b.reply('salamat', ZoeLanguage.tagalog)), ['[overwhelmed.thanks]']);
      expect(events.whereType<UserPositive>(), hasLength(1));
      expect(hope.flow.active, isFalse);
    });

    test('listen → "salamat" → thanks (H5d) + UserPositive (walang alok)', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(await b.reply('ewan ko basta mabigat', ZoeLanguage.tagalog)), ['[overwhelmed.listen]']);
      expect(texts(await b.reply('salamat', ZoeLanguage.tagalog)), ['[overwhelmed.thanks]']);
      expect(events.whereType<UserPositive>(), hasLength(1));
      expect(hope.flow.active, isFalse);
    });

    test('type na walang tumama → listen; susunod na kuwento → more_1 (H5d)', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.both);
      expect(texts(await b.reply('ewan ko basta mabigat', ZoeLanguage.both)), ['[overwhelmed.listen]']);
      expect(texts(await b.reply('stressed na ako', ZoeLanguage.both)), ['[overwhelmed.more_1]']);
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
      expect(texts(await b.reply('plano na lang', ZoeLanguage.tagalog)),
          ['[overwhelmed.advice]', '[overwhelmed.action_offer]']);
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

  // ───────────────────────── H3b ─────────────────────────

  /// Hanggang sa alok: kuwento → [💡 Plano] (type) → advice + alok.
  Future<ClarifyEntry> offerOf(ChatPreviewBrain b, String text, {ZoeLanguage lang = ZoeLanguage.tagalog}) async {
    await b.reply(text, lang);
    final r = await b.reply('plano na lang', lang);
    return r.whereType<ClarifyEntry>().singleWhere((c) => c.hope == HopeAsk.offer);
  }

  ClarifyChip chipOf(ClarifyEntry c, String value) => c.chips.singleWhere((x) => x.hope == value);

  group('H3b — alok', () {
    test('plano → advice + alok [✅ Gawing task] [🪜 Hatiin sa steps] [✖ Hindi na]', () async {
      final b = brain();
      final offer = await offerOf(b, 'stressed na ako');
      expect(offer.asksHope, isTrue);
      expect(offer.question, '[overwhelmed.action_offer]');
      expect(offer.hopeTopic, 'overwhelmed');
      expect(offer.chips.map((c) => c.hope), ['act:task', 'act:steps', 'act:no']);
      expect(offer.chips.map((c) => c.label), ['✅ Gawing task', '🪜 Hatiin sa steps', '✖ Hindi na']);
      expect(hope.flow.session!.step, HopeStep.actionOffer);
    });

    test('English labels', () async {
      final offer = await offerOf(brain(), 'stressed na ako', lang: ZoeLanguage.english);
      expect(offer.chips.map((c) => c.label), ['✅ Make it a task', '🪜 Break it down', '✖ No thanks']);
    });

    test('chips ayon sa tag ng linya; OFF memory → walang 🏆 (bawal sa query)', () async {
      var b = brain(memory: false);
      lines.action['self_doubt.action_offer'] = 'save_win';
      var offer = await offerOf(b, 'nahihirapan ako');
      expect(offer.chips.map((c) => c.hope), ['act:task', 'act:steps', 'act:no']); // fallback
      final q = lines.queries.lastWhere((q) => q.slot == 'self_doubt.action_offer');
      expect(q.blockedActions, contains('save_win'));

      b = brain(memory: true);
      lines.action['self_doubt.action_offer'] = 'save_win';
      offer = await offerOf(b, 'nahihirapan ako');
      expect(offer.chips.map((c) => c.hope), ['act:save_win', 'act:no']);
      expect(offer.chips.first.label, '🏆 Itabi ang panalo');
      expect(lines.queries.lastWhere((q) => q.slot == 'self_doubt.action_offer').blockedActions,
          isNot(contains('save_win')));
    });

    test('[🎧 Kwento] / [😄 Pampagaan] → walang alok', () async {
      for (final i in [0, 2]) {
        final b = brain();
        final ask = askOf(await b.reply('stressed na ako', ZoeLanguage.tagalog));
        final r = await b.hopeChip(ask, ask.chips[i], ZoeLanguage.tagalog);
        expect(r.whereType<ClarifyEntry>(), isEmpty, reason: '$i');
        expect(texts(r), hasLength(1));
      }
    });

    test('[✖ Hindi na] → skip line; susunod na Plano → walang alok', () async {
      final b = brain();
      final offer = await offerOf(b, 'stressed na ako');
      final r = await b.hopeChip(offer, chipOf(offer, 'act:no'), ZoeLanguage.tagalog);
      expect(texts(r), ['[overwhelmed.action_skip]']);
      expect(hope.flow.active, isFalse);
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(await b.reply('plano na lang', ZoeLanguage.tagalog)), ['[overwhelmed.advice]']);
    });

    test('type "wag na" sa alok → skip', () async {
      final b = brain();
      await offerOf(b, 'stressed na ako');
      expect(texts(await b.reply('wag na', ZoeLanguage.tagalog)), ['[overwhelmed.action_skip]']);
    });

    test('utos habang may alok → card (naka-pause); "sige" → tuloy ang alok', () async {
      final b = brain();
      await offerOf(b, 'stressed na ako');
      final card = await b.reply('remind me bukas ng 8am mag-review', ZoeLanguage.tagalog);
      expect(card.whereType<ConfirmEntry>().single.hope, isNull);
      expect(hope.flow.session!.step, HopeStep.actionOffer);
      final r = await b.reply('sige', ZoeLanguage.tagalog);
      final ask = askOf(r);
      expect(ask.hope, HopeAsk.item);
      expect(ask.question, '[overwhelmed.action_item.task]');
      expect(ask.chips.map((c) => c.hope), ['act:no']);
    });

    test('crisis habang may alok → hotline + tapos', () async {
      final b = brain();
      await offerOf(b, 'stressed na ako');
      expect(texts(await b.reply('gusto ko na mamatay', ZoeLanguage.tagalog)).single, contains('1553'));
      expect(hope.flow.active, isFalse);
    });
  });

  group('H3b — action bridge', () {
    test('✅ task, walang bukas na task, may item sa kuwento → task card + done line', () async {
      final b = brain();
      final offer = await offerOf(b, 'stressed ako, di ko pa nasisimulan yung report');
      final r = await b.hopeChip(offer, chipOf(offer, 'act:task'), ZoeLanguage.tagalog);
      final card = r.whereType<ConfirmEntry>().single;
      expect(card.kind, DraftKind.task);
      expect(card.task!.title, 'Report');
      expect(card.task!.date, DateTime(2026, 12, 10));
      expect(card.hope!.topic, 'procrastination');
      expect(card.hope!.action, 'task');
      expect(card.hope!.item, 'report');
      expect(hope.flow.session!.step, HopeStep.card);

      final done = await b.hopeCardDone(card, saved: true, lang: ZoeLanguage.tagalog);
      expect(texts(done), ['[procrastination.action_done.task]']);
      expect(lines.queries.last.item, 'report');
      expect(hope.flow.active, isFalse);
    });

    test('Cancel ng card → skip line', () async {
      final b = brain();
      final offer = await offerOf(b, 'stressed ako, di ko pa nasisimulan yung report');
      final card = (await b.hopeChip(offer, chipOf(offer, 'act:task'), ZoeLanguage.tagalog))
          .whereType<ConfirmEntry>()
          .single;
      final skip = await b.hopeCardDone(card, saved: false, lang: ZoeLanguage.tagalog);
      expect(texts(skip), ['[procrastination.action_skip]']);
    });

    test('may bukas na task → pili + ➕ item → pinili → focus → [⏰ 10 min] → reminder card', () async {
      final b = brain(open: ['Labada', 'Report', 'Email kay boss', 'Grocery']);
      lines.text['title.reminder.procrastination'] = 'Simulan: {item} — 5 min lang';
      final offer = await offerOf(b, 'stressed ako, di ko pa nasisimulan yung report');
      final pick = askOf(await b.hopeChip(offer, chipOf(offer, 'act:task'), ZoeLanguage.tagalog));
      expect(pick.hope, HopeAsk.pick);
      expect(pick.question, '[procrastination.action_pick]');
      expect(pick.chips.map((c) => c.hope),
          ['pick:Labada', 'pick:Email kay boss', 'pick:Grocery', HopeFlow.pickNew]);
      expect(pick.chips.last.label, '➕ Report');

      final focus = askOf(await b.hopeChip(pick, pick.chips.first, ZoeLanguage.tagalog));
      expect(focus.hope, HopeAsk.focus);
      expect(focus.hopeItem, 'Labada');
      expect(focus.chips.single.label, '⏰ Simulan in 10 min');

      final r = await b.hopeChip(focus, focus.chips.single, ZoeLanguage.tagalog);
      final card = r.whereType<ConfirmEntry>().single;
      expect(card.kind, DraftKind.reminder);
      expect(card.reminder!.title, 'Simulan: Labada — 5 min lang');
      expect(card.reminder!.date, DateTime(2026, 12, 10));
      expect(card.reminder!.time, const TimeOfDay(hour: 20, minute: 10));
      expect(card.hope!.action, 'reminder');
    });

    test('[➕ item] sa pili → task card ng item', () async {
      final b = brain(open: ['Labada']);
      final offer = await offerOf(b, 'stressed ako, di ko pa nasisimulan yung report');
      final pick = askOf(await b.hopeChip(offer, chipOf(offer, 'act:task'), ZoeLanguage.tagalog));
      final r = await b.hopeChip(pick, chipOf(pick, HopeFlow.pickNew), ZoeLanguage.tagalog);
      expect(r.whereType<ConfirmEntry>().single.task!.title, 'Report');
    });

    test('🪜 Hatiin → tanong ng item → "yung math homework" → steps card (study)', () async {
      final b = brain();
      lines.text['steps.study'] = 'Buksan ang notes | Sagutin ang isang item | I-check ang sagot';
      final offer = await offerOf(b, 'stressed na ako');
      final ask = askOf(await b.hopeChip(offer, chipOf(offer, 'act:steps'), ZoeLanguage.tagalog));
      expect(ask.hope, HopeAsk.item);
      expect(ask.question, '[overwhelmed.action_item.steps]');
      final r = await b.reply('yung math homework', ZoeLanguage.tagalog);
      final card = r.whereType<ConfirmEntry>().single;
      expect(card.kind, DraftKind.steps);
      expect(card.steps!.item, 'math homework');
      expect(card.steps!.kind, 'study');
      expect(card.steps!.steps, ['Buksan ang notes', 'Sagutin ang isang item', 'I-check ang sagot']);
      expect(card.hope!.action, 'steps');
      expect(ActionBridge.stepTitles(card.steps!.item, card.steps!.steps).first,
          'Math homework (1/3) · Buksan ang notes');
    });

    test('⏰ Paalalahanan → item → oras chips → [Bukas 8 AM] → reminder card', () async {
      final b = brain();
      lines.action['overwhelmed.action_offer'] = 'reminder';
      lines.text['title.reminder.overwhelmed'] = 'Unahin: {item}';
      final offer = await offerOf(b, 'stressed na ako');
      expect(offer.chips.map((c) => c.hope), ['act:reminder', 'act:no']);
      final item = askOf(await b.hopeChip(offer, offer.chips.first, ZoeLanguage.tagalog));
      expect(item.question, '[overwhelmed.action_item.reminder]');
      final time = askOf(await b.reply('yung report', ZoeLanguage.tagalog));
      expect(time.hope, HopeAsk.time);
      expect(time.question, '⏰ “Unahin: report” — anong oras?');
      // 8:00 PM na → walang "Mamayang 8 PM".
      expect(time.chips.map((c) => c.hope), ['time:in:10', 'time:tom:08:00', 'time:other']);
      expect(time.chips.map((c) => c.label), ['⏱ 10 min', 'Bukas 8 AM', '🕒 Iba']);
      final r = await b.hopeChip(time, chipOf(time, 'time:tom:08:00'), ZoeLanguage.tagalog);
      final card = r.whereType<ConfirmEntry>().single;
      expect(card.reminder!.title, 'Unahin: report');
      expect(card.reminder!.date, DateTime(2026, 12, 11));
      expect(card.reminder!.time, const TimeOfDay(hour: 8, minute: 0));
      expect(card.hope!.action, 'reminder');
    });

    test('[🕒 Iba] → i-type ang oras → "9pm" → card', () async {
      final b = brain();
      lines.action['overwhelmed.action_offer'] = 'reminder';
      final offer = await offerOf(b, 'stressed na ako');
      await b.hopeChip(offer, offer.chips.first, ZoeLanguage.tagalog);
      final time = askOf(await b.reply('yung report', ZoeLanguage.tagalog));
      final type = askOf(await b.hopeChip(time, chipOf(time, 'time:other'), ZoeLanguage.tagalog));
      expect(type.question, contains('i-type'));
      final r = await b.reply('9pm', ZoeLanguage.tagalog);
      final card = r.whereType<ConfirmEntry>().single;
      expect(card.reminder!.time, const TimeOfDay(hour: 21, minute: 0));
      expect(card.reminder!.date, DateTime(2026, 12, 10));
    });

    test('work_tired 🌙 → [Mamayang 9 PM] [Mamayang 10 PM] [🕒 Iba] → card (walang item)', () async {
      final b = brain();
      lines.action['work_tired.action_offer'] = 'rest';
      lines.text['title.rest'] = 'Pahinga na 💜';
      final offer = await offerOf(b, 'pagod na pagod ako sa trabaho');
      final time = askOf(await b.hopeChip(offer, offer.chips.first, ZoeLanguage.tagalog));
      expect(time.question, '⏰ “Pahinga na 💜” — anong oras?');
      expect(time.chips.map((c) => c.label), ['Mamayang 9 PM', 'Mamayang 10 PM', '🕒 Iba']);
      final card = (await b.hopeChip(time, time.chips.first, ZoeLanguage.tagalog)).whereType<ConfirmEntry>().single;
      expect(card.reminder!.title, 'Pahinga na 💜');
      expect(card.reminder!.time, const TimeOfDay(hour: 21, minute: 0));
      expect(card.hope!.action, 'rest');
    });

    test('🏆 (memory ON) → "Ano \'yung panalo?" → type → memory card (win), hindi auto-save', () async {
      final b = brain(memory: true);
      lines.action['self_doubt.action_offer'] = 'save_win';
      final offer = await offerOf(b, 'nahihirapan ako');
      final ask = askOf(await b.hopeChip(offer, offer.chips.first, ZoeLanguage.tagalog));
      expect(ask.question, '[self_doubt.action_item.save_win]');
      final r = await b.reply('na-submit ko na yung report kahapon', ZoeLanguage.tagalog);
      final card = r.whereType<ConfirmEntry>().single;
      expect(card.kind, DraftKind.memory);
      expect(card.memory!.content, 'na-submit ko na yung report kahapon');
      expect(card.memory!.kind, FactKind.win);
      expect(card.hope!.action, 'save_win');
      final done = await b.hopeCardDone(card, saved: true, lang: ZoeLanguage.tagalog);
      expect(texts(done), ['[self_doubt.action_done.save_win]']);
    });

    test('walang linya ng alok (pumalya) → advice lang, gaya ng H2', () async {
      final b = brain();
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      lines.fail = true;
      final r = await b.reply('plano na lang', ZoeLanguage.tagalog);
      expect(r.whereType<ClarifyEntry>(), isEmpty);
      expect(hope.flow.session!.step, HopeStep.advice);
    });

    test('hopeCardDone ng karaniwang card (walang tag) → karaniwang linya', () async {
      final b = brain();
      final plain = ConfirmEntry.task(const TaskDraft(title: 'x'));
      expect(texts(await b.hopeCardDone(plain, saved: true, lang: ZoeLanguage.tagalog)),
          ['Ayan, na-save na! ✓']);
    });
  });

  group('H4b — small_win / note sa HopeChat', () {
    const unknown = ChatRoute(ZoeRoute.unknown, ZoeIntent.unknown, UserTone.neutral);
    late _Lines l;

    HopeChat chat({bool memory = true}) {
      now = DateTime(2026, 12, 12, 20, 0);
      l = _Lines();
      return HopeChat(
        pick: l.pick,
        topics: _Topics({
          'nakapasa ako sa board exam!': _sure('small_win'),
          'di ko alam pipiliin ko': _sure('decision'),
        }),
        flow: HopeFlow(clock: () => now),
        memoryOn: () async => memory,
      );
    }

    test('small_win: ack + [🎉 Kwento mo!] [🏆 Itabi natin] [✖]; memory OFF → ack + listen, walang chips', () async {
      final h = chat();
      final r = (await h.onMessage('nakapasa ako sa board exam!', unknown, lang: ZoeLanguage.tagalog))!;
      expect(r.move, HopeMove.start);
      final ask = r.entries.whereType<ClarifyEntry>().single;
      expect(ask.question, '[small_win.ask]');
      expect(ask.chips.map((c) => c.label), ['🎉 Kwento mo!', '🏆 Itabi natin', '✖ Hindi na']);
      expect(ask.chips.map((c) => c.hope), ['listen', 'act:save_win', HopeFlow.actNo]);

      final off = chat(memory: false);
      final r2 = (await off.onMessage('nakapasa ako sa board exam!', unknown, lang: ZoeLanguage.tagalog))!;
      expect(r2.entries.whereType<ClarifyEntry>(), isEmpty);
      expect(r2.entries.map((e) => (e as TextEntry).text), ['[small_win.ack]', '[small_win.listen]']);
    });

    test('decision: 💡 → alok [📝 Pros at cons] → item → note card (pamagat title.note.decision + template)', () async {
      final h = chat();
      final r = (await h.onMessage('di ko alam pipiliin ko', unknown, lang: ZoeLanguage.tagalog))!;
      final ask = r.entries.whereType<ClarifyEntry>().single;
      l.action['decision.action_offer'] = 'note|reminder';
      final plan = ask.chips.firstWhere((c) => c.hope == 'advice');
      final o = (await h.onChip(ask, plan, lang: ZoeLanguage.tagalog))!;
      final offer = o.entries.whereType<ClarifyEntry>().single;
      expect(offer.chips.map((c) => c.label), ['📝 Pros at cons', '⏰ Paalalahanan mo ako', '✖ Hindi na']);

      final pick = (await h.onChip(offer, offer.chips.first, lang: ZoeLanguage.tagalog))!;
      final q = pick.entries.whereType<ClarifyEntry>().single;
      expect(q.question, '[decision.action_item.note]');

      l.text['title.note.decision'] = 'Pros at cons: {item}';
      final c = (await h.onMessage('yung job offer', unknown, lang: ZoeLanguage.tagalog))!;
      final card = c.entries.whereType<ConfirmEntry>().single;
      expect(card.kind, DraftKind.note);
      expect(card.note!.title, 'Pros at cons: job offer');
      expect(card.note!.content, contains('pros'));
      expect(card.hope!.action, 'note');
      expect(card.hope!.item, 'job offer');
      expect(h.flow.session!.step, HopeStep.card);
    });
  });
}