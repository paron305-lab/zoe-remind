import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/speak_gate.dart';
import 'package:zoe_remind/ai/speak/talk_turns.dart';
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

/// Takbuhin:  flutter test test/chat/chat_two_flow_test.dart
///
/// chat-2 — sino ang sumasagot sa bawat klase ng mensahe (pekeng Qwen, totoong
/// zoe_knowledge.db). Ang usapan ay tuloy-tuloy: ipinapasa ang huling palitan.

class _Label extends IntentClassifier {
  _Label(this.asked);
  final List<String> asked;

  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async {
    asked.add(text);
    return null;
  }
}

class _NoSearch extends SearchRepository {
  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async => const [];
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const en = ZoeLanguage.english;
  const tl = ZoeLanguage.tagalog;
  final now = DateTime(2026, 12, 31, 13);
  late KnowledgeRepo know;
  late List<String> labels;
  late List<List<BrainMessage>> asked;
  late String says;
  late SpeakGate gate;
  late List<ChatEntry> chat;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
    know = KnowledgeRepo(dbPath: File('assets/zoe_knowledge.db').absolute.path);
  });
  tearDownAll(() => know.close());

  ChatPreviewBrain brain({bool plus = true}) {
    labels = [];
    asked = [];
    chat = [];
    gate = SpeakGate();
    Stream<String> ask(List<BrainMessage> m) {
      asked.add(m);
      return Stream.value(says);
    }

    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch(), clock: () => now),
      memoryOn: () async => true,
      classifier: _Label(labels),
      mood: () => MoodState.content,
      onMoodEvent: (_) {},
      onTone: (_) {},
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => CompanionProfile.empty,
      memories: () async => const [],
      knowledge: know,
      gate: gate,
      pack: (m) async => ContextPack.build(m, now: now),
      speaker: ZoeSpeaker(
        canSpeak: () async => plus,
        generate: ask,
        stop: () {},
        modelName: () => 'Qwen3.5-2B-test',
        timeout: const Duration(milliseconds: 500),
        clock: () => now,
      ),
    );
  }

  /// Isang mensahe sa tuloy-tuloy na usapan (gaya ng ZoeChatController).
  Future<ChatEntry> say(ChatPreviewBrain b, String text, ZoeLanguage lang) async {
    ChatEntry? zoe;
    String? you;
    for (final e in chat.reversed) {
      if (e is TextEntry && !e.fromZoe) {
        you = e.text;
        break;
      }
      zoe ??= e;
    }
    chat.add(TextEntry(fromZoe: false, text: text));
    final r = await b.reply(text, lang,
        last: LastTurn(you: you, zoe: zoe, turns: TalkTurns.of(chat, now: DateTime.now())));
    chat.addAll(r);
    return r.first;
  }

  String textOf(ChatEntry e) => e is TextEntry ? e.text : (e is KnowledgeAnswerEntry ? e.text : '$e');
  bool byQwen(ChatEntry e) => e is TextEntry && e.ai != null;

  test('usapan → isang tawag lang kay Qwen, kasama ang huling palitan', () async {
    final b = brain();
    says = 'Welcome back! How was the way home?';
    expect(textOf(await say(b, 'I just got home', en)), says);
    expect(asked.single.last.text, contains('USER: I just got home'));
    says = 'Traffic can drain anyone, so sit down for a bit.';
    final second = await say(b, 'the traffic was crazy', en);
    expect(textOf(second), says);
    expect(byQwen(second), isTrue);
    expect(labels, isEmpty, reason: 'walang hula ng intent');
    final p = asked.last.map((m) => m.text).toList();
    expect(p[1], endsWith('USER: I just got home'));
    expect(p[2], 'Welcome back! How was the way home?');
  });

  test('"what do you mean?" → si Qwen, may TASK; ikalawa → nakasulat na linya', () async {
    final b = brain();
    says = 'Rest is also part of the work.';
    await say(b, 'I just got home', en);
    says = 'I mean it is okay to stop and rest for now.';
    final r = await say(b, 'what do you mean?', en);
    expect(textOf(r), says);
    expect(asked.last.last.text, contains('TASK: USER did not understand'));
    final n = asked.length;
    expect(byQwen(await say(b, 'i dont get it', en)), isFalse);
    expect(asked, hasLength(n));
  });

  test('"what do you mean?" → "not that" → sasagutin pa rin (hindi pa "di ko pa rin nakuha")', () async {
    final b = brain();
    says = 'Rest is also part of the work.';
    await say(b, 'I just got home', en);
    says = 'I mean it is okay to stop and rest for now.';
    await say(b, 'what do you mean?', en);
    says = 'Sorry about that. What did you mean?';
    expect(textOf(await say(b, 'not that', en)), says);
    expect(asked.last.last.text, contains('missed the point'));
  });

  test('"what do you mean?" pagkatapos ng card → hindi ipinapaliwanag ang lumang usapan', () async {
    final b = brain();
    says = 'Welcome back! How was the way home?';
    await say(b, 'I just got home', en);
    await say(b, 'remind me to call mom at 8 pm', en); // card
    chat.add(TextEntry(fromZoe: true, text: 'Done — saved! ✓'));
    final n = asked.length;
    expect(byQwen(await say(b, 'what do you mean?', en)), isFalse);
    expect(asked, hasLength(n));
  });

  test('"not that" → si Qwen, humihingi ng paumanhin at nagtatanong', () async {
    final b = brain();
    says = 'Movies are fun, right?';
    await say(b, 'I just got home', en);
    says = 'Sorry about that. What did you mean?';
    expect(textOf(await say(b, 'thats not what i meant', en)), says);
    expect(asked.last.last.text, contains('missed the point'));
  });

  test('Lite → nakasulat na linya, walang tawag', () async {
    final b = brain(plus: false);
    says = 'hindi dapat lumabas';
    for (final m in ['I just got home', 'the traffic was crazy', 'what do you mean?']) {
      final r = await say(b, m, en);
      expect(byQwen(r), isFalse, reason: m);
      expect(textOf(r), isNot(says));
    }
    expect(asked, isEmpty);
  });

  test('bagsak sa Sandbox ("I\'ll remind you") → nakasulat na linya', () async {
    final b = brain();
    says = "Okay, I'll remind you to rest later.";
    final r = await say(b, 'I just got home', en);
    expect(byQwen(r), isFalse);
    expect(textOf(r), isNot(contains('remind you to rest')));
  });

  test('hindi kailanman kay Qwen: emergency, first aid, pagkawala, petsa, math, Knowledge', () async {
    says = 'Sabi ni Qwen ito.';
    for (final (m, lang) in [
      ('I want to die', en),
      ('gusto ko nang mamatay', tl),
      ('my dog died yesterday', en),
      ('namatay ang lola ko', tl),
      ('nahiwa ako ng kutsilyo', tl),
      ('what day is it today', en),
      ('what is 25 x 4', en),
      ('what is the capital of Japan', en),
      ('ano ang alam mo tungkol sa akin', tl),
      ('do you remember me', en),
      ('bakit asul ang tubig sa pangasinan', tl),
      ('who invented the zipper machine', en),
    ]) {
      final b = brain();
      final r = await say(b, m, lang);
      expect(byQwen(r), isFalse, reason: m);
      expect(asked, isEmpty, reason: m);
    }
  });

  test('pagkatapos ng emergency: walang bahid nito sa ibinibigay kay Qwen', () async {
    final b = brain();
    await say(b, 'I want to die', en);
    says = 'I am glad you are here with me.';
    await say(b, 'I just got home', en);
    final all = asked.expand((m) => m).map((m) => m.text).join('\n');
    expect(all, isNot(contains('die')));
    expect(all, isNot(contains(CrisisGuard.emergency)));
  });

  test('may palatandaan ng gawain → tinatanong si Qwen kung ano iyon', () async {
    final b = brain();
    says = 'Sounds like a plan.';
    await say(b, 'yung plate number na binigay ko dati', tl);
    expect(labels, hasLength(1));
  });

  test('mabagal na phone: 2 timeout → script agad ang kasunod', () async {
    final b = brain();
    says = 'Welcome back! How was it?';
    await say(b, 'I just got home', en);
    const talk = Duration(seconds: 15);
    gate
      ..record(talk, took: talk, timedOut: true)
      ..record(talk, took: talk, timedOut: true);
    final n = asked.length;
    expect(byQwen(await say(b, 'the traffic was crazy', en)), isFalse);
    expect(asked, hasLength(n));
  });

  test('SpeakLog: sino ang sumagot at gaano katagal', () async {
    SpeakLog.rows.clear();
    final b = brain();
    says = 'Welcome back! How was the way home?';
    await say(b, 'I just got home', en);
    says = "I'll remind you later.";
    await say(b, 'the traffic was crazy', en);
    expect(SpeakLog.rows, hasLength(2));
    expect(SpeakLog.rows.first, allOf(contains('"I just got home"'), contains('usapan · Qwen')));
    expect(SpeakLog.rows.last, allOf(contains('script'), contains('false_action'), contains('1 palitan')));
  });
}
