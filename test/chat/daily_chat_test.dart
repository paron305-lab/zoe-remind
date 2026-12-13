import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/daily_context.dart';
import 'package:zoe_remind/ai/hope/daily_lines.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/controllers/daily_companion.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/daily_chat_test.dart
///
/// ZoeHope H4d — Daily companion sa ChatPreviewBrain (pekeng settings, pekeng
/// reminders / tasks, pekeng zoe_hope.db — walang database):
///   • "good morning" → daily line ng window (+ agenda), isa lang bawat window;
///     ikalawang bati sa parehong window → dating bati
///   • gentle si Zoe → gentle_*, walang agenda · 0:00–4:59 → late_night lang
///   • holiday {item}, nickname, style → sa query ng zoe_hope.db
///   • agenda / agenda_empty isang beses bawat araw; agenda_done kapag tapos lahat
///   • "umuulan dito" / "ang init" → linya ng panahon (laging sumasagot)
///   • dailyOnOpen (pagbukas ng chat) · sirang state / error → hindi bumabagsak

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

/// Pekeng settings + reminders / tasks + zoe_hope.db para sa DailyCompanion.
class _Daily {
  String? state;
  DailyLoad load = DailyLoad.empty;
  final queries = <HopeQuery>[];
  bool failState = false;
  bool failLoad = false;

  /// slot → linya. null = walang zoe_hope.db (DailyLines.fallback).
  Map<String, String>? db;

  DailyCompanion make() => DailyCompanion(
        readState: () async {
          if (failState) throw StateError('settings sira');
          return state;
        },
        writeState: (v) async {
          if (failState) throw StateError('settings sira');
          state = v;
        },
        load: (_) async {
          if (failLoad) throw StateError('db sira');
          return load;
        },
        pick: db == null
            ? null
            : (q) async {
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
                  vars: {
                    if (t.contains('{name}')) 'name',
                    if (t.contains('{item}')) 'item',
                  },
                  source: 'pack',
                  rung: 'exact',
                );
              },
      );
}

void main() {
  // Huwebes, Hulyo 9 2026 (walang holiday / sweldo).
  late DateTime now;
  late _Daily daily;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  setUp(() {
    now = DateTime(2026, 7, 9, 8, 30);
    daily = _Daily();
  });

  ChatPreviewBrain brain({
    MoodState mood = MoodState.content,
    CompanionProfile profile = CompanionProfile.empty,
    bool withDaily = true,
  }) =>
      ChatPreviewBrain(
        retriever: Retriever(repo: _NoSearch()),
        memoryOn: () async => true,
        memories: () async => const [],
        classifier: _NoQwen(),
        mood: () => mood,
        onMoodEvent: (_) {},
        onTone: (_) {},
        weekNote: (_) async => null,
        clock: () => now,
        activeAlarms: () async => const {},
        profile: () async => profile,
        helpAsked: () async => true,
        markHelpAsked: () async {},
        daily: withDaily ? daily.make() : null,
        speaker: ZoeSpeaker(
          canSpeak: () async => false,
          generate: (_) => Stream.value('—'),
          stop: () {},
          modelName: () => 'off',
          timeout: const Duration(milliseconds: 100),
          clock: () => now,
          load: () async {},
        ),
        pack: (m) async => ContextPack.build(m, now: now),
      );

  Future<List<String>> say(ChatPreviewBrain b, String text, [ZoeLanguage lang = ZoeLanguage.both]) async => [
        for (final e in await b.reply(text, lang)) e is TextEntry ? e.text : '<${e.runtimeType}>',
      ];

  String fb(String slot, [ZoeLanguage lang = ZoeLanguage.both, String? item]) =>
      DailyLines.fallback(slot, lang, item: item)!;

  group('bati → daily line', () {
    test('"good morning" (Huwebes 8:30) → morning + agenda_empty', () async {
      final b = brain();
      expect(await say(b, 'good morning'), [fb('morning'), fb('agenda_empty')]);
      expect(daily.state, contains('2026-07-09.morning'));
    });

    test('isa lang bawat window: ikalawang bati → dating bati', () async {
      final b = brain();
      await say(b, 'hi zoe');
      final second = await say(b, 'hello');
      expect(second, hasLength(1));
      expect(second.single, isNot(fb('morning')));
    });

    test('bagong window → daily ulit, pero agenda isang beses lang bawat araw', () async {
      final b = brain();
      await say(b, 'good morning');
      now = DateTime(2026, 7, 9, 12, 5);
      expect(await say(b, 'musta'), [fb('lunch')]);
      now = DateTime(2026, 7, 10, 9, 0); // Biyernes
      expect(await say(b, 'hi'), [fb('friday'), fb('agenda_empty')]);
    });

    test('Tagalog / English', () async {
      expect(await say(brain(), 'magandang umaga', ZoeLanguage.tagalog),
          [fb('morning', ZoeLanguage.tagalog), fb('agenda_empty', ZoeLanguage.tagalog)]);
      daily = _Daily();
      expect((await say(brain(), 'good morning', ZoeLanguage.english)).first, fb('morning', ZoeLanguage.english));
    });

    test('walang DailyCompanion (lumang test) → dating bati lang', () async {
      final out = await say(brain(withDaily: false), 'good morning');
      expect(out, hasLength(1));
      expect(out.single, isNot(fb('morning')));
    });

    test('"kumusta ka?" ay hindi daily (lumang small talk pa rin)', () async {
      final out = await say(brain(), 'kumusta ka?');
      expect(out, hasLength(1));
      expect(daily.state, isNull);
    });
  });

  group('mood at oras', () {
    test('gentle si Zoe → gentle_morning, walang agenda', () async {
      daily.load = const DailyLoad(tasksLeft: 3);
      expect(await say(brain(mood: MoodState.gentle), 'good morning'), [fb('gentle_morning')]);
    });

    test('sorry si Zoe → gentle din', () async {
      now = DateTime(2026, 7, 9, 19);
      expect(await say(brain(mood: MoodState.sorry), 'hi'), [fb('gentle_evening')]);
    });

    test('0:00–4:59 → late_night lang (walang agenda)', () async {
      now = DateTime(2026, 7, 9, 2, 10);
      daily.load = const DailyLoad(tasksLeft: 1);
      expect(await say(brain(), 'hi zoe'), [fb('late_night')]);
    });

    test('holiday → {item} sa wika ng user', () async {
      now = DateTime(2026, 6, 12, 9);
      expect((await say(brain(), 'good morning', ZoeLanguage.tagalog)).first,
          fb('holiday', ZoeLanguage.tagalog, 'Araw ng Kalayaan'));
    });
  });

  group('agenda', () {
    test('may natitira → agenda na may bilang', () async {
      daily.load = const DailyLoad(remindersLeft: 2, tasksLeft: 1);
      expect(await say(brain(), 'good morning'), [fb('morning'), fb('agenda', ZoeLanguage.both, '2 reminders at 1 task')]);
    });

    test('tapos lahat sa gabi → agenda_done isang beses', () async {
      final b = brain();
      daily.load = const DailyLoad(tasksLeft: 2);
      await say(b, 'good morning');
      now = DateTime(2026, 7, 9, 18);
      daily.load = const DailyLoad(tasksDone: 2);
      expect(await say(b, 'hi'), [fb('evening'), fb('agenda_done')]);
      now = DateTime(2026, 7, 9, 21, 30);
      expect(await say(b, 'hi'), [fb('night')]);
    });

    test('sira ang reminders / tasks → daily line pa rin, walang agenda', () async {
      daily.failLoad = true;
      expect(await say(brain(), 'good morning'), [fb('morning')]);
    });
  });

  group('zoe_hope.db', () {
    test('query: section daily, slot, style, nickname, item', () async {
      now = DateTime(2026, 6, 12, 9);
      daily.db = {
        'holiday': 'Happy {item}, {name}!',
        'agenda_empty': 'Walang naka-schedule today.',
      };
      const profile = CompanionProfile(nickname: 'AC', style: TalkStyle.malambing);
      expect(await say(brain(profile: profile), 'good morning'),
          ['Happy Independence Day, AC!', 'Walang naka-schedule today.']);
      final q = daily.queries.first;
      expect(q.section, 'daily');
      expect(q.slot, 'holiday');
      expect(q.item, 'Independence Day');
      expect(q.name, 'AC');
      expect(q.style, TalkStyle.malambing);
    });

    test('walang linya sa db → fallback', () async {
      daily.db = {};
      expect((await say(brain(), 'good morning')).first, fb('morning'));
    });
  });

  group('panahon (sinabi ng user)', () {
    test('"umuulan dito" → rainy_day; "ang init ngayon" → hot_day', () async {
      final b = brain();
      expect(await say(b, 'umuulan dito'), [fb('rainy_day')]);
      expect(await say(b, 'ang init ngayon'), [fb('hot_day')]);
      expect(daily.state, isNull, reason: 'hindi binibilang sa window');
    });

    test('laging sumasagot, kahit nakita na ang daily line', () async {
      final b = brain();
      await say(b, 'good morning');
      expect(await say(b, "it's raining", ZoeLanguage.english), [fb('rainy_day', ZoeLanguage.english)]);
      expect(await say(b, 'grabe ang init', ZoeLanguage.tagalog), [fb('hot_day', ZoeLanguage.tagalog)]);
    });

    test('walang DailyCompanion → fallback pa rin', () async {
      expect(await say(brain(withDaily: false), 'umuulan na naman'), [fb('rainy_day')]);
    });

    test('db: slot rainy_day', () async {
      daily.db = {'rainy_day': 'Ingat sa ulan, {name}!'};
      const profile = CompanionProfile(nickname: 'AC');
      expect(await say(brain(profile: profile), 'umuulan dito'), ['Ingat sa ulan, AC!']);
      expect(daily.queries.single.slot, 'rainy_day');
    });

    test('hindi panahon: "ang init ng ulo ko", "umuulan dito, pagod na ako"', () async {
      final b = brain();
      for (final t in ['ang init ng ulo ko', 'umuulan dito, pagod na ako sa commute']) {
        final out = await say(b, t);
        expect(out, isNot(contains(fb('rainy_day'))), reason: t);
        expect(out, isNot(contains(fb('hot_day'))), reason: t);
      }
    });
  });

  group('pagbukas ng chat (dailyOnOpen)', () {
    test('unang bukas → daily line; ulit sa parehong window → []', () async {
      final b = brain();
      final first = await b.dailyOnOpen(ZoeLanguage.both);
      expect([for (final e in first) (e as TextEntry).text], [fb('morning'), fb('agenda_empty')]);
      expect(await b.dailyOnOpen(ZoeLanguage.both), isEmpty);
      // bati pagkatapos → dating bati
      expect(await say(b, 'hi'), hasLength(1));
    });

    test('walang DailyCompanion → []', () async {
      expect(await brain(withDaily: false).dailyOnOpen(ZoeLanguage.both), isEmpty);
    });
  });

  group('state', () {
    test('sirang daily_state → parang wala pa', () async {
      daily.state = '{sira';
      expect((await say(brain(), 'good morning')).first, fb('morning'));
    });

    test('sira ang settings → daily line pa rin, walang throw', () async {
      daily.failState = true;
      expect((await say(brain(), 'good morning')).first, fb('morning'));
    });

    test('DailyState encode / parse', () {
      const s = DailyState(window: '2026-07-09.morning', agenda: '2026-07-09');
      final back = DailyState.parse(s.encode());
      expect(back.window, s.window);
      expect(back.agenda, s.agenda);
      expect(back.done, isNull);
      expect(DailyState.parse(null).window, isNull);
      expect(DailyState.parse('').window, isNull);
    });
  });
}