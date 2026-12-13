import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/small_talk_lines.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/parser/small_talk.dart';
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

/// Takbuhin:  flutter test test/chat/small_talk_chat_test.dart
///
/// ZoeHope H4c — Small talk 2.0 sa ChatPreviewBrain (pekeng zoe_hope.db at
/// pekeng Qwen, walang database):
///   • "may joke ka?" → linya mula sa section smalltalk (slot joke), style +
///     nickname ng user; walang db → SmallTalkLines.fallback
///   • lumang kinds ("kumusta ka?") → CompanionLines pa rin (hindi db)
///   • Plus → remix ni Qwen (step: smalltalk); script lang ang sino gumawa /
///     girlfriend / insulto; Lite → walang Qwen
///   • hindi binibilang sa mood log; walang Memory Recall sa tanong kay Zoe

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

class _FakeQwen {
  final prompts = <String>[];
  String reply = 'Pink, syempre! Ikaw, ano kulay mo?';

  Stream<String> ask(List<BrainMessage> m, {required int maxTokens, required bool voice}) {
    prompts.add(m.last.text);
    return Stream.value(reply);
  }
}

void main() {
  final now = DateTime(2026, 12, 13, 10, 0);
  late List<HopeQuery> queries;
  late List<String> tones;
  late _FakeQwen qwen;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  /// [db] = null → walang zoe_hope.db (fallback). Kung hindi: slot → linya.
  ChatPreviewBrain brain({
    Map<String, String>? db,
    bool plus = false,
    CompanionProfile profile = CompanionProfile.empty,
    List<String> memories = const [],
  }) {
    queries = [];
    tones = [];
    qwen = _FakeQwen();
    Future<HopeLine?> pick(HopeQuery q) async {
      queries.add(q);
      final t = db![q.slot];
      if (t == null) return null;
      return HopeLine(
        id: queries.length,
        uid: '${q.slot}#${queries.length}',
        section: q.section,
        slot: q.slot,
        lang: q.langKey,
        style: q.styleKey,
        text: t,
        vars: {if (t.contains('{name}')) 'name'},
        source: 'pack',
        rung: 'exact',
      );
    }

    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      memories: () async => memories,
      classifier: _NoQwen(),
      mood: () => MoodState.content,
      onMoodEvent: (_) {},
      onTone: (t) => tones.add(t.name),
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      profile: () async => profile,
      helpAsked: () async => true,
      markHelpAsked: () async {},
      talkPick: db == null ? null : pick,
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

  Future<String> say(ChatPreviewBrain b, String text, [ZoeLanguage lang = ZoeLanguage.both]) async =>
      ((await b.reply(text, lang)).single as TextEntry).text;

  group('linya mula sa zoe_hope.db', () {
    test('"may joke ka?" → section smalltalk, slot joke', () async {
      final b = brain(db: {'joke': 'Bakit sikat ang calendar? Ang dami niyang dates.'});
      expect(await say(b, 'may joke ka?'), 'Bakit sikat ang calendar? Ang dami niyang dates.');
      expect(queries.single.section, 'smalltalk');
      expect(queries.single.slot, 'joke');
      expect(queries.single.lang, ZoeLanguage.both);
      expect(tones, isEmpty); // small talk → hindi binibilang
    });

    test('style + nickname ng user ay ipinapasa; {name} napapalitan', () async {
      final b = brain(
        db: {'age': 'Hmm, {name}. Wala akong edad, AI ako.'},
        profile: const CompanionProfile(nickname: 'AC', style: TalkStyle.malambing),
      );
      expect(await say(b, 'ilang taon ka na?', ZoeLanguage.tagalog), 'Hmm, AC. Wala akong edad, AI ako.');
      expect(queries.single.style, TalkStyle.malambing);
      expect(queries.single.name, 'AC');
    });

    final slots = {
      'tell me a fun fact': 'fun_fact',
      'ano gusto mo?': 'likes',
      'what do you hate?': 'dislikes',
      'fave color mo?': 'fav_color',
      'sino gumawa sayo?': 'who_made_you',
      'what can you do?': 'what_can_you_do',
      'natutulog ka ba?': 'sleep',
      'taga saan ka?': 'where_live',
      'babae ka ba?': 'gender',
      'can you keep a secret?': 'secret',
      'friends ba tayo?': 'friend',
      'nalulungkot ka ba zoe?': 'lonely_zoe',
      'namiss mo ba ako?': 'miss_me',
      'ano motto mo?': 'catchphrase',
      'sorry zoe': 'sorry_zoe',
      'gf na lang kita': 'be_my_gf',
      'useless ka talaga': 'useless',
      'ano paborito mo?': 'favorite',
    };
    slots.forEach((text, slot) {
      test('"$text" → $slot', () async {
        final b = brain(db: {slot: '[$slot]'});
        expect(await say(b, text), '[$slot]');
        expect(queries.single.slot, slot);
      });
    });

    test('walang linya sa db → SmallTalkLines.fallback', () async {
      final b = brain(db: const {});
      expect(await say(b, 'may joke ka?', ZoeLanguage.english),
          SmallTalkLines.fallback(SmallTalk.joke, ZoeLanguage.english));
    });

    test('walang zoe_hope.db (lumang test setup) → fallback, walang query', () async {
      final b = brain();
      expect(await say(b, 'sino gumawa sayo?', ZoeLanguage.english),
          SmallTalkLines.fallback(SmallTalk.whoMadeYou, ZoeLanguage.english));
      expect(queries, isEmpty);
    });

    test('lumang kind ("kumusta ka?") → CompanionLines, hindi db', () async {
      final b = brain(db: const {});
      final text = await say(b, 'kumusta ka?');
      expect(CompanionLines.optionsFor(ZoeLanguage.both, CompanionSituation.talkHowAreYou), isNotEmpty);
      expect(text, isNotEmpty);
      expect(queries, isEmpty);
    });

    test('tanong kay Zoe → walang Memory Recall ("ano paborito mo?")', () async {
      final b = brain(db: {'favorite': '[favorite]'}, memories: const ['Paborito ko ang sinigang']);
      expect(await say(b, 'ano paborito mo?'), '[favorite]');
    });

    test('tungkol sa user → hindi small talk ("lonely ako", "useless ako")', () async {
      for (final t in ['lonely ako', 'useless ako', 'nalulungkot ako ngayon']) {
        final b = brain(db: const {});
        await b.reply(t, ZoeLanguage.both);
        expect(queries.where((q) => q.section == 'smalltalk'), isEmpty, reason: t);
      }
    });
  });

  group('Qwen (Plus)', () {
    test('fav color → remix ni Qwen (step: smalltalk, line = script)', () async {
      final b = brain(db: {'fav_color': 'Pink! \'Yung sparkly. ✨'}, plus: true);
      final r = await b.reply('fave color mo?', ZoeLanguage.both);
      final p = qwen.prompts.single;
      expect(p, contains('step: smalltalk'));
      expect(p, contains("line: \"Pink! 'Yung sparkly. ✨\""));
      final e = r.single as TextEntry;
      expect([qwen.reply, 'Pink! \'Yung sparkly. ✨'], contains(e.text));
    });

    for (final text in ['sino gumawa sayo?', 'gf na lang kita', 'useless ka talaga', 'tao ka ba?']) {
      test('"$text" → script lang, walang tawag kay Qwen', () async {
        final b = brain(db: const {}, plus: true);
        final e = (await b.reply(text, ZoeLanguage.both)).single as TextEntry;
        expect(qwen.prompts, isEmpty);
        expect(e.ai, isNull);
      });
    }

    test('Lite → script lang', () async {
      final b = brain(db: {'joke': '[joke]'});
      expect(await say(b, 'may joke ka?'), '[joke]');
      expect(qwen.prompts, isEmpty);
    });
  });
}