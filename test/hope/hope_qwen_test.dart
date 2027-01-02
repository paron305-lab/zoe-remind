import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_chat.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_remix.dart';
import 'package:zoe_remind/ai/hope/topic_detector.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/hope/hope_qwen_test.dart
///
/// ZoeHope H3c — si Qwen sa ZoeHope (Plus), sa ChatPreviewBrain + HopeChat,
/// gamit ang PEKENG Qwen (walang model, walang database):
///   • ask / alok → script lang; chat-2: ang ack ay sinasabi na rin ni Qwen
///     (aliw lang; payo o tanong → script)
///   • choice line (advice / listen) → remix ni Qwen kapag pumasa; bagsak → script
///   • close line → remix (USER = ang mensahe ngayon)
///   • Lite → script lang · pera sa usapan → script lang
///   • steps card → hakbang ni Qwen, o template kapag bagsak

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

/// Pekeng zoe_hope.db (gaya ng hope_chat_test): '[slot]' o ang nakatakdang text.
class _Lines {
  final text = <String, String>{};

  Future<HopeLine?> pick(HopeQuery q) async {
    final t = text[q.slot] ?? '[${q.slot}]';
    return HopeLine(
      id: 1,
      uid: '${q.slot}#1',
      section: q.section,
      slot: q.slot,
      lang: q.langKey,
      style: q.styleKey,
      text: t,
      vars: {if (t.contains('{item}')) 'item', if (t.contains('{name}')) 'name'},
      source: 'gold',
      rung: 'exact',
    );
  }
}

class _Topics extends TopicDetector {
  _Topics(this.map);
  final Map<String, TopicResult> map;

  @override
  Future<TopicResult> detect(String text, {bool useE5 = true}) async =>
      map[text] ?? const TopicResult(topic: null, layer: TopicLayer.unsure);
}

TopicResult _sure(String t) => TopicResult(topic: t, layer: TopicLayer.keyword, keyword: {t: 3});

/// Pekeng Qwen: "TASK: …" → mga hakbang; iba → remix.
class _FakeQwen {
  final prompts = <String>[];
  String remix = 'Isa-isa lang tayo, ha. Uunahin natin ang pinakamaliit 💜';
  String steps = 'Buksan ang module\nSagutin ang unang tanong\nI-check ang sagot';

  Stream<String> ask(List<BrainMessage> m, {required int maxTokens, required bool voice}) {
    prompts.add(m.last.text);
    return Stream.value(m.last.text.startsWith('TASK:') ? steps : remix);
  }
}

void main() {
  final now = DateTime(2026, 12, 12, 20, 0);
  const advice = 'Isa-isa lang tayo. Unahin muna natin ang pinakamaliit na gawain.';
  const listen = 'Ang bigat niyan. Nandito lang ako, makikinig ako sa kuwento mo.';
  const close = 'Nandito lang ako kapag kailangan mo ulit. 💜';

  late _Lines lines;
  late _FakeQwen qwen;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  ChatPreviewBrain brain({bool plus = true}) {
    lines = _Lines()
      ..text['overwhelmed.advice'] = advice
      ..text['overwhelmed.listen'] = listen
      ..text['overwhelmed.close'] = close;
    qwen = _FakeQwen();
    final hope = HopeChat(
      pick: lines.pick,
      topics: _Topics({
        'stressed na ako': _sure('overwhelmed'),
        'stressed ako sa utang': _sure('overwhelmed'),
      }),
      flow: HopeFlow(clock: () => now),
    );
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      classifier: _NoQwen(),
      mood: () => MoodState.content,
      onMoodEvent: (_) {},
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => CompanionProfile.empty,
      helpAsked: () async => true,
      markHelpAsked: () async {},
      hope: hope,
      speaker: ZoeSpeaker(
        canSpeak: () async => plus,
        generate: (_) => Stream.value('—'),
        generateMax: qwen.ask,
        stop: () {},
        modelName: () => 'Qwen3.5-2B-test',
        timeout: const Duration(milliseconds: 300),
        clock: () => now,
        load: () async {},
      ),
      pack: (m) async => ContextPack.build(m, now: now),
    );
  }

  List<String> texts(List<ChatEntry> r) => [
        for (final e in r)
          if (e is TextEntry)
            e.text
          else if (e is ClarifyEntry)
            e.question,
      ];

  test('chat-2: ack → remix ni Qwen (aliw lang); ask → script lang', () async {
    final b = brain();
    qwen.remix = 'Ang bigat nga niyan. Nandito lang ako 💜';
    final r = await b.reply('stressed na ako', ZoeLanguage.tagalog);
    expect(texts(r), [qwen.remix, '[overwhelmed.ask]']);
    expect((r.first as TextEntry).ai!.fallback, '[overwhelmed.ack]');
    expect(qwen.prompts.single, contains('step: ack'));
    expect(qwen.prompts.single, contains('no question'));
  });

  test('chat-2: ack na may payo o tanong → bagsak → script', () async {
    for (final bad in ['Dapat magpahinga ka muna.', 'Ang bigat niyan. Ano ang nangyari sa iyo?']) {
      final b = brain();
      qwen.remix = bad;
      final r = await b.reply('stressed na ako', ZoeLanguage.tagalog);
      expect(texts(r), ['[overwhelmed.ack]', '[overwhelmed.ask]'], reason: bad);
    }
  });

  test('💡 advice → remix ni Qwen (USER = unang mensahe); alok → script', () async {
    final b = brain();
    await b.reply('stressed na ako', ZoeLanguage.tagalog);
    final r = await b.reply('plano na lang', ZoeLanguage.tagalog);
    expect(texts(r), [qwen.remix, '[overwhelmed.action_offer]']);
    final ai = (r.first as TextEntry).ai!;
    expect(ai.fallback, advice);
    expect(ai.userMessage, 'stressed na ako');
    expect(ai.facts, isNot(contains('[hope]')));
    final p = qwen.prompts.last;
    expect(p, contains('[hope] topic: overwhelmed · step: advice'));
    expect(p, contains('line: "$advice"'));
    expect(p, contains('USER: stressed na ako\nTASK:'));
  });

  test('🎧 listen na may payo → bagsak → script line (walang ⋯)', () async {
    final b = brain();
    await b.reply('stressed na ako', ZoeLanguage.tagalog);
    qwen.remix = 'Dapat magpahinga ka muna.';
    final r = await b.reply('ewan ko basta mabigat', ZoeLanguage.tagalog);
    expect(texts(r), [listen]);
    expect((r.single as TextEntry).ai, isNull);
    expect(qwen.prompts, hasLength(2)); // ack + listen
  });

  test('close ("wag na") → remix, walang bagong tanong', () async {
    final b = brain();
    await b.reply('stressed na ako', ZoeLanguage.tagalog);
    await b.reply('ewan ko basta mabigat', ZoeLanguage.tagalog);
    qwen.remix = 'Nandito lang ako palagi, ha? 💜';
    final r = await b.reply('wag na', ZoeLanguage.tagalog);
    expect(texts(r), ['Nandito lang ako palagi, ha? 💜']);
    expect((r.single as TextEntry).ai!.fallback, close);
    expect(qwen.prompts.last, contains('step: close'));
    expect(qwen.prompts.last, contains('USER: wag na\nTASK:'));
    expect(qwen.prompts.last, contains('Do not ask a new question'));
  });

  test('H5d: "salamat" → thanks, remix bilang "close" (USER = "salamat")', () async {
    final b = brain();
    lines.text['overwhelmed.thanks'] = 'Walang anuman. Nandito lang ako kapag dumami ulit ang gagawin.';
    await b.reply('stressed na ako', ZoeLanguage.tagalog);
    await b.reply('ewan ko basta mabigat', ZoeLanguage.tagalog);
    qwen.remix = 'Walang anuman! Nandito lang ako kapag dumami ulit 💜';
    final r = await b.reply('salamat', ZoeLanguage.tagalog);
    expect(texts(r), [qwen.remix]);
    expect(qwen.prompts.last, contains('step: close'));
    expect(qwen.prompts.last, contains('USER: salamat\nTASK:'));
  });

  test('H5d: more_1 → remix bilang "listen"; payo → bagsak → script; worse → script lang', () async {
    final b = brain();
    const more = 'Kwento mo pa. Ano ang sumunod na nangyari?';
    lines.text['overwhelmed.more_1'] = more;
    await b.reply('stressed na ako', ZoeLanguage.tagalog);
    await b.reply('ewan ko basta mabigat', ZoeLanguage.tagalog);
    qwen.remix = 'Dapat magpahinga ka muna.';
    final r = await b.reply('tapos nagalit pa sila sa akin', ZoeLanguage.tagalog);
    expect(texts(r), [more]);
    expect(qwen.prompts.last, contains('step: listen'));
    expect(qwen.prompts.last, contains('USER: tapos nagalit pa sila sa akin\nTASK:'));
    final n = qwen.prompts.length;
    expect(texts(await b.reply('lalo akong nalungkot', ZoeLanguage.tagalog)), ['[overwhelmed.worse]']);
    expect(qwen.prompts, hasLength(n));
  });

  test('Lite → script lang, walang tawag kay Qwen', () async {
    final b = brain(plus: false);
    await b.reply('stressed na ako', ZoeLanguage.tagalog);
    final r = await b.reply('plano na lang', ZoeLanguage.tagalog);
    expect(texts(r).first, advice);
    expect((r.first as TextEntry).ai, isNull);
    expect(qwen.prompts, isEmpty);
  });

  test('pera sa usapan ("stressed ako sa utang") → script lang', () async {
    final b = brain();
    await b.reply('stressed ako sa utang', ZoeLanguage.tagalog);
    final r = await b.reply('plano na lang', ZoeLanguage.tagalog);
    expect(texts(r).first, advice);
    expect(qwen.prompts, isEmpty);
  });

  test('HopeRemix.scriptOnly: pera / kalusugan / legal', () {
    expect(HopeRemix.scriptOnly(['stressed ako sa utang']), isTrue);
    expect(HopeRemix.scriptOnly(['pagod na ako, may lagnat pa']), isTrue);
    expect(HopeRemix.scriptOnly(['kakasuhan daw ako']), isTrue);
    expect(HopeRemix.scriptOnly(['ang dami kong gagawin', '']), isFalse);
    expect(HopeRemix.scriptOnly(['pagod na pagod ako sa trabaho']), isFalse);
  });

  group('steps card', () {
    Future<ConfirmEntry> stepsCard(ChatPreviewBrain b) async {
      lines.text['steps.study'] = 'Buksan ang notes | Sagutin ang isang item | I-check ang sagot';
      await b.reply('stressed na ako', ZoeLanguage.tagalog);
      final r = await b.reply('plano na lang', ZoeLanguage.tagalog);
      final offer = r.whereType<ClarifyEntry>().singleWhere((c) => c.hope == HopeAsk.offer);
      await b.hopeChip(offer, offer.chips.singleWhere((c) => c.hope == 'act:steps'), ZoeLanguage.tagalog);
      final card = await b.reply('yung math homework', ZoeLanguage.tagalog);
      return card.whereType<ConfirmEntry>().single;
    }

    test('Plus → hakbang ni Qwen agad sa card (walang nagbabago pagkatapos)', () async {
      final b = brain();
      final card = await stepsCard(b);
      expect(card.steps!.steps, ['Buksan ang module', 'Sagutin ang unang tanong', 'I-check ang sagot']);
      expect(card.steps!.fromZoe, isTrue);
      expect(qwen.prompts.last, 'TASK: math homework');
    });

    test('bagsak na hakbang ni Qwen (imbentong oras) → template', () async {
      final b = brain();
      qwen.steps = 'Buksan ang module ng 9am\nSagutin ang unang tanong\nI-check ang sagot';
      final card = await stepsCard(b);
      expect(card.steps!.steps, ['Buksan ang notes', 'Sagutin ang isang item', 'I-check ang sagot']);
      expect(card.steps!.fromZoe, isFalse);
    });

    test('Lite → template', () async {
      final card = await stepsCard(brain(plus: false));
      expect(card.steps!.fromZoe, isFalse);
    });
  });
}