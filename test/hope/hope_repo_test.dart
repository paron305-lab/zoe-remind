import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/repositories/hope_seen_repository.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Takbuhin:  flutter test test/hope/hope_repo_test.dart
///
/// ZoeHope H1 — HopeRepo (zoe_hope.db) at hope_seen (zoe.db v21).
///   • maliit na test db (gawa rito) → pick, fallback, walang ulit, {name}, biro, wika
///   • hope_seen sa totoong zoe.db (sqflite_common_ffi sa PC)
///   • ang totoong assets/zoe_hope.db (kapag na-build na) → kumpleto ang Wave 1
///   • H3a: action lines (item / pick / focus / done / skip), steps templates,
///     mga pamagat ng paalala, at may action tag ang bawat action_offer
void main() {
  late String smallPath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await databaseFactory.getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'zoe.db'));
    smallPath = join(dir, 'hope_small_test.db');
    await databaseFactory.deleteDatabase(smallPath);
    final db = await databaseFactory.openDatabase(smallPath);
    for (final sql in HopeRepo.createSql) {
      await db.execute(sql);
    }
    await db.insert('meta', {'key': 'version', 'value': 'test'});
    var n = 0;
    Future<void> add(String slot, String lang, String style, String text,
        {String? mood, String? tone, String? humor, String section = 'topic'}) async {
      n++;
      final vars = RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet().toList()
        ..sort();
      await db.insert('lines', {
        'uid': 't$n',
        'section': section,
        'slot': slot,
        'topic': section == 'topic' ? slot.split('.').first : null,
        'step': section == 'topic' ? slot.split('.').last : null,
        'lang': lang,
        'style': style,
        'zoe_mood': mood,
        'user_tone': tone,
        'humor': humor,
        'vars': vars.join(','),
        'text': text,
        'source': 'pack',
      });
    }

    // overwhelmed.ack — lahat ng wika, may mood/tone
    for (final lang in ['english', 'tagalog', 'both']) {
      await add('overwhelmed.ack', lang, 'default', '$lang default exact',
          mood: 'gentle', tone: 'stressed');
      await add('overwhelmed.ack', lang, 'default', '$lang default gentle tired',
          mood: 'gentle', tone: 'tired');
      await add('overwhelmed.ack', lang, 'diretso', '$lang diretso exact',
          mood: 'gentle', tone: 'stressed');
      await add('overwhelmed.ack', lang, 'malambing', '$lang malambing content',
          mood: 'content', tone: 'neutral');
    }
    // overwhelmed.close — tagalog lang (para sa lang fallback)
    await add('overwhelmed.close', 'tagalog', 'default', 'tagalog close lang');
    // overwhelmed.lighten — biro
    await add('overwhelmed.lighten', 'english', 'default', 'teasing joke', humor: 'teasing');
    await add('overwhelmed.lighten', 'english', 'default', 'wholesome joke', humor: 'wholesome');
    // {name}
    await add('comeback.close', 'english', 'default', 'Welcome back, {name}.');
    await add('comeback.close', 'english', 'default', 'Welcome back.');
    // no-repeat: 5 linya
    for (var i = 0; i < 5; i++) {
      await add('procrastination.advice', 'english', 'default', 'advice $i');
    }
    await db.close();
  });

  HopeRepo repo({HopeSeenStore? seen, int seed = 1}) =>
      HopeRepo(dbPath: smallPath, seen: seen ?? MemoryHopeSeenStore(), random: Random(seed));

  HopeQuery q(String slot,
          {ZoeLanguage lang = ZoeLanguage.english,
          TalkStyle? style,
          MoodState? mood,
          UserTone? tone,
          String? name,
          Set<String>? humor,
          bool remember = true}) =>
      HopeQuery(
        section: 'topic',
        slot: slot,
        lang: lang,
        style: style,
        mood: mood,
        tone: tone,
        name: name,
        humor: humor,
        remember: remember,
      );

  group('pick + fallback', () {
    test('exact: style + mood + tone', () async {
      final l = await repo().pick(q('overwhelmed.ack', mood: MoodState.gentle, tone: UserTone.stressed));
      expect(l, isNotNull);
      expect(l!.text, 'english default exact');
      expect(l.rung, 'exact');
    });

    test('walang tugmang tone → no_tone (parehong mood)', () async {
      final l = await repo().pick(q('overwhelmed.ack', mood: MoodState.gentle, tone: UserTone.sad));
      expect(l!.rung, 'no_tone');
      expect(l.mood, 'gentle');
      expect(l.style, 'default');
    });

    test('walang tugmang mood → no_mood (parehong style)', () async {
      final l = await repo().pick(q('overwhelmed.ack', mood: MoodState.proud, tone: UserTone.happy));
      expect(l!.rung, 'no_mood');
      expect(l.style, 'default');
    });

    test('diretso → diretso ang napipili', () async {
      final l = await repo().pick(q('overwhelmed.ack',
          style: TalkStyle.diretso, mood: MoodState.gentle, tone: UserTone.stressed));
      expect(l!.text, 'english diretso exact');
    });

    test('walang style sa slot → default_style', () async {
      final l = await repo().pick(q('overwhelmed.lighten', style: TalkStyle.malambing));
      expect(l!.rung, 'default_style');
    });

    test('Taglish na walang linya → Tagalog (@tagalog)', () async {
      final l = await repo().pick(q('overwhelmed.close', lang: ZoeLanguage.both));
      expect(l!.text, 'tagalog close lang');
      expect(l.rung, endsWith('@tagalog'));
    });

    test('English ay hindi binibigyan ng Tagalog → null', () async {
      final l = await repo().pick(q('overwhelmed.close'));
      expect(l, isNull);
    });

    test('walang slot → null (hindi nag-e-error)', () async {
      expect(await repo().pick(q('wala.dito')), isNull);
    });

    test('lahat ng 3 wika', () async {
      for (final lang in ZoeLanguage.values) {
        final l = await repo().pick(q('overwhelmed.ack', lang: lang));
        expect(l, isNotNull, reason: lang.name);
        expect(l!.lang, HopeQuery.langKeyOf(lang));
      }
    });
  });

  group('variables at biro', () {
    test('walang pangalan → walang {name}', () async {
      final r = repo();
      for (var i = 0; i < 10; i++) {
        final l = await r.pick(q('comeback.close', remember: false));
        expect(l!.text, 'Welcome back.');
      }
    });

    test('may pangalan → pwede ang {name}, at napapalitan', () async {
      final r = repo(seen: MemoryHopeSeenStore());
      final texts = <String>{};
      for (var i = 0; i < 2; i++) {
        final l = await r.pick(q('comeback.close', name: 'AC'));
        texts.add(l!.render(name: 'AC'));
      }
      expect(texts, {'Welcome back, AC.', 'Welcome back.'});
    });

    test('render na walang pangalan: walang ", ."', () {
      const l = HopeLine(
        id: 1, uid: 'x', section: 'topic', slot: 's', lang: 'english', style: 'default',
        text: 'Rest well, {name}.', source: 'pack',
      );
      expect(l.render(), 'Rest well.');
      expect(l.render(name: 'AC'), 'Rest well, AC.');
    });

    test('sad → walang biro; humor filter tinatanggal ang teasing', () async {
      expect(HopeQuery.humorFor(UserTone.sad), isEmpty);
      expect(HopeQuery.humorFor(UserTone.sad, userAsked: true), isNot(contains('teasing')));
      expect(HopeQuery.humorFor(UserTone.tired), isNot(contains('teasing')));
      expect(HopeQuery.humorFor(UserTone.neutral), contains('teasing'));
      final r = repo();
      for (var i = 0; i < 10; i++) {
        final l = await r.pick(q('overwhelmed.lighten',
            humor: HopeQuery.humorFor(UserTone.stressed, userAsked: true), remember: false));
        expect(l!.humor, 'wholesome');
      }
    });
  });

  group('walang ulit (hope_seen)', () {
    test('5 linya → 5 magkakaiba; ang ika-6 ay ang pinakaluma', () async {
      final r = repo(seed: 3);
      final got = <String>[];
      for (var i = 0; i < 5; i++) {
        got.add((await r.pick(q('procrastination.advice')))!.text);
      }
      expect(got.toSet().length, 5);
      final sixth = await r.pick(q('procrastination.advice'));
      expect(sixth!.text, got.first);
    });

    test('remember: false → hindi itinatala', () async {
      final seen = MemoryHopeSeenStore();
      final r = repo(seen: seen);
      await r.pick(q('procrastination.advice', remember: false));
      expect(await seen.recent('topic/procrastination.advice/english'), isEmpty);
    });

    test('HopeSeenRepository sa zoe.db v21: mark, recent, max 30 bawat slot', () async {
      final db = await ZoeDatabase.instance.database;
      expect(await db.getVersion(), 21);
      final cols = (await db.rawQuery('PRAGMA table_info(${StorageConstants.hopeSeenTable})'))
          .map((c) => c['name'] as String)
          .toSet();
      expect(cols, containsAll(['slot_key', 'uid', 'seen_at']));

      var t = DateTime(2026, 12, 8, 9);
      final seen = HopeSeenRepository(clock: () => t = t.add(const Duration(seconds: 1)));
      for (var i = 0; i < 35; i++) {
        await seen.mark('topic/x.ack/english', 'u$i');
      }
      await seen.mark('topic/x.ack/english', 'u34'); // ulit = update lang
      await seen.mark('topic/y.ack/english', 'other');
      final recent = await seen.recent('topic/x.ack/english');
      expect(recent.length, HopeSeenRepository.keepPerSlot);
      expect(recent.containsKey('u0'), isFalse); // pinakaluma, nabura
      expect(recent.containsKey('u34'), isTrue);
      expect((await seen.recent('topic/y.ack/english')).keys, ['other']);

      // Gamit ng HopeRepo
      final r = repo(seen: seen);
      final l = await r.pick(q('overwhelmed.ack'));
      expect((await seen.recent('topic/overwhelmed.ack/english')).keys, [l!.uid]);
      await seen.clear();
      expect(await seen.count(), 0);
    });
  });

  // ───────────── Ang totoong assets/zoe_hope.db (kapag na-build na) ─────────────
  group('assets/zoe_hope.db', () {
    final file = File(HopeRepo.asset);
    final skip = file.existsSync() ? false : 'wala pa — python tool/hope/build_hope_db.py';

    test('schema, meta at version (tugma sa zoe_hope_meta.json)', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      final s = await r.status();
      final meta = jsonDecode(File(HopeRepo.metaAsset).readAsStringSync()) as Map<String, dynamic>;
      expect(s.meta['schema'], '${HopeRepo.schema}');
      expect(s.meta['version'], '${meta['version']}');
      expect(s.total, int.parse(s.meta['count']!));
      final db = await r.database;
      final cols = (await db.rawQuery('PRAGMA table_info(lines)')).map((c) => c['name']).toList();
      expect(cols, HopeRepo.lineColumns);
      await r.close();
    }, skip: skip);

    test('gold 402 + Level 3 + Wave 1 (5 topics) ≥ 8k linya', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      final s = await r.status();
      expect(s.counts['level3']!.values.reduce((a, b) => a + b), greaterThan(7000));
      expect(s.topics.keys, containsAll(_topics));
      // H1–H2 steps lang (hiwalay ang bilang ng action lines ng H3a sa ibaba).
      final db = await r.database;
      // H4a: Wave 1 topics lang (may Wave 2 na rin sa db).
      final rows = await db.rawQuery(
          "SELECT COUNT(*) AS n FROM lines WHERE section = 'topic' "
          'AND step IN (${_steps.map((_) => '?').join(', ')}) '
          'AND topic IN (${_topics.map((_) => '?').join(', ')})',
          [..._steps, ..._topics]);
      final wave1 = rows.first['n'] as int;
      expect(wave1, inInclusiveRange(8000, 10500));
      expect(s.phrases, greaterThan(500));
      await r.close();
    }, skip: skip);

    test('bawat topic × step × wika × style ay may ≥ 20 linya', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      final db = await r.database;
      final rows = await db.rawQuery(
          "SELECT slot, lang, style, COUNT(*) AS n FROM lines WHERE section = 'topic' "
          'GROUP BY slot, lang, style');
      final count = {
        for (final row in rows) '${row['slot']}/${row['lang']}/${row['style']}': row['n'] as int,
      };
      final thin = [
        for (final t in _topics)
          for (final step in _steps)
            for (final lang in ['english', 'tagalog', 'both'])
              for (final style in ['default', 'diretso', 'malambing'])
                if ((count['$t.$step/$lang/$style'] ?? 0) < 20)
                  '$t.$step/$lang/$style=${count['$t.$step/$lang/$style'] ?? 0}',
      ];
      expect(thin, isEmpty);
      await r.close();
    }, skip: skip);

    test('pick sa totoong db: lahat ng wika × style, may linya at walang {item} na naiwan', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(5));
      for (final t in _topics) {
        for (final step in _steps) {
          for (final lang in ZoeLanguage.values) {
            for (final style in <TalkStyle?>[null, TalkStyle.diretso, TalkStyle.malambing]) {
              final l = await r.pick(HopeQuery(
                  section: 'topic', slot: '$t.$step', lang: lang, style: style, remember: false));
              expect(l, isNotNull, reason: '$t.$step/${lang.name}/${style?.value}');
              expect(l!.lang, HopeQuery.langKeyOf(lang));
              expect(l.style, style?.value ?? 'default');
              expect(l.render(), isNot(contains('{')));
            }
          }
        }
      }
      // Level 3 at gold, nandiyan din
      final greet = await r.pick(const HopeQuery(
          section: 'level3', slot: 'greet', lang: ZoeLanguage.tagalog, name: 'AC', remember: false));
      expect(greet, isNotNull);
      final mood = await r.pick(const HopeQuery(
          section: 'mood', slot: 'sleepy', lang: ZoeLanguage.both, remember: false));
      expect(mood, isNotNull);
      await r.close();
    }, skip: skip);

    // ───────────── H3a — action bridge ─────────────
    test('H3a: may action tag ang bawat action_offer; walang {item} sa slot na walang item', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      final db = await r.database;
      Future<int> count(String where) async =>
          (await db.rawQuery('SELECT COUNT(*) AS n FROM lines WHERE $where')).first['n'] as int;
      expect(await count("step = 'action_offer' AND action IS NULL"), 0);
      expect(await count("source = 'gold' AND step = 'action_offer' AND action IS NOT NULL"), 15);
      expect(
          await count("step IN ('action_offer', 'action_item', 'action_pick', 'action_skip') "
              "AND vars LIKE '%item%'"),
          0);
      expect(await count("step = 'action_focus' AND vars NOT LIKE '%item%'"), 0);
      expect(await count("section = 'topic' AND step LIKE 'action_%' AND step != 'action_offer'"),
          greaterThan(2000));
      await r.close();
    }, skip: skip);

    test('H3a: action lines — bawat action ng topic × wika × style', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(7));
      final missing = <String>[];
      for (final e in _actions.entries) {
        final t = e.key;
        final slots = <String>[
          for (final a in e.value) '$t.action_done.$a',
          for (final a in _itemActions[t]!) '$t.action_item.$a',
          '$t.action_skip',
          if (e.value.contains('task')) ...['$t.action_pick', '$t.action_focus'],
        ];
        for (final slot in slots) {
          for (final lang in ZoeLanguage.values) {
            for (final style in <TalkStyle?>[null, TalkStyle.diretso, TalkStyle.malambing]) {
              final l = await r.pick(HopeQuery(
                  section: 'topic',
                  slot: slot,
                  lang: lang,
                  style: style,
                  name: 'AC',
                  item: 'report',
                  remember: false));
              if (l == null ||
                  l.lang != HopeQuery.langKeyOf(lang) ||
                  l.style != (style?.value ?? 'default')) {
                missing.add('$slot/${lang.name}/${style?.value ?? 'default'}');
                continue;
              }
              final out = l.render(name: 'AC', item: 'report');
              expect(out, isNot(contains('{')), reason: '$slot: $out');
              if (slot.endsWith('.action_focus')) expect(out, contains('report'));
            }
          }
        }
      }
      expect(missing, isEmpty);
      await r.close();
    }, skip: skip);

    test('H3a: steps templates (3 hakbang, ≤ 40 letra) at mga pamagat ng paalala', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(3));
      for (final kind in _stepKinds) {
        for (final lang in ZoeLanguage.values) {
          final l = await r.pick(
              HopeQuery(section: 'action', slot: 'steps.$kind', lang: lang, remember: false));
          expect(l, isNotNull, reason: 'steps.$kind/${lang.name}');
          expect(l!.lang, HopeQuery.langKeyOf(lang));
          final parts = l.render().split(' | ');
          expect(parts, hasLength(3), reason: l.text);
          for (final p in parts) {
            expect(p.trim().length, inInclusiveRange(1, 40), reason: p);
          }
        }
      }
      final titles = [
        for (final e in _actions.entries)
          if (e.value.contains('reminder')) 'title.reminder.${e.key}',
        'title.rest',
        'title.break',
      ];
      for (final slot in titles) {
        for (final lang in ZoeLanguage.values) {
          final l = await r.pick(HopeQuery(
              section: 'action', slot: slot, lang: lang, item: 'report', remember: false));
          expect(l, isNotNull, reason: '$slot/${lang.name}');
          final out = l!.render(item: 'report');
          expect(out, isNot(contains('{')));
          expect(out.length, lessThanOrEqualTo(48), reason: out);
        }
      }
      await r.close();
    }, skip: skip);

    // ───────────── H4a-1 — Wave 2 batch 1 ─────────────
    test('H4a-1: Wave 2 batch 1 — bawat topic × step × wika × style ay may ≥ 20 linya', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      final db = await r.database;
      final rows = await db.rawQuery(
          "SELECT slot, lang, style, COUNT(*) AS n FROM lines WHERE section = 'topic' "
          'GROUP BY slot, lang, style');
      final count = {
        for (final row in rows) '${row['slot']}/${row['lang']}/${row['style']}': row['n'] as int,
      };
      final thin = [
        for (final t in _wave2a)
          for (final step in _steps)
            for (final lang in ['english', 'tagalog', 'both'])
              for (final style in ['default', 'diretso', 'malambing'])
                if ((count['$t.$step/$lang/$style'] ?? 0) < 20)
                  '$t.$step/$lang/$style=${count['$t.$step/$lang/$style'] ?? 0}',
      ];
      expect(thin, isEmpty);
      // Wave 2 phrases: hindi pa sa `phrases` table hanggang H4b (TopicDetector).
      final ph = await db.rawQuery(
          'SELECT COUNT(*) AS n FROM phrases WHERE topic IN (${_wave2a.map((_) => '?').join(', ')})',
          _wave2a);
      expect(ph.first['n'], 0);
      await r.close();
    }, skip: skip);

    // ───────────── H4a-2 — Wave 2 batch 2 ─────────────
    test('H4a-2: Wave 2 batch 2 — ≥ 20 linya bawat slot; small_win walang advice / lighten', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore());
      final db = await r.database;
      final rows = await db.rawQuery(
          "SELECT slot, lang, style, COUNT(*) AS n FROM lines WHERE section = 'topic' "
          'GROUP BY slot, lang, style');
      final count = {
        for (final row in rows) '${row['slot']}/${row['lang']}/${row['style']}': row['n'] as int,
      };
      final thin = [
        for (final t in _wave2b)
          for (final step in _stepsW2[t] ?? _steps)
            for (final lang in ['english', 'tagalog', 'both'])
              for (final style in ['default', 'diretso', 'malambing'])
                if ((count['$t.$step/$lang/$style'] ?? 0) < 20)
                  '$t.$step/$lang/$style=${count['$t.$step/$lang/$style'] ?? 0}',
      ];
      expect(thin, isEmpty);
      // small_win = positive flow (H4 plan §3): walang advice / lighten.
      final extra = await db.rawQuery(
          "SELECT COUNT(*) AS n FROM lines WHERE topic = 'small_win' AND step IN ('advice', 'lighten')");
      expect(extra.first['n'], 0);
      // Wave 2 phrases: hindi pa sa `phrases` table hanggang H4b.
      final ph = await db.rawQuery(
          'SELECT COUNT(*) AS n FROM phrases WHERE topic IN (${_wave2b.map((_) => '?').join(', ')})',
          _wave2b);
      expect(ph.first['n'], 0);
      // lonely: walang dependency (check_hope TOPIC_BANNED), sa db mismo.
      final dep = await db.rawQuery(
          "SELECT text FROM lines WHERE topic = 'lonely' AND (LOWER(text) LIKE '%ako lang%' "
          "OR LOWER(text) LIKE '%only me%')");
      expect(dep, isEmpty);
      await r.close();
    }, skip: skip);

    test('H4a: Wave 2 action lines, note titles, steps.prep', () async {
      final r = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(11));
      final missing = <String>[];
      for (final e in _actionsW2.entries) {
        final t = e.key;
        final slots = <String>[
          for (final a in e.value) '$t.action_done.$a',
          for (final a in _itemActionsW2[t]!) '$t.action_item.$a',
          '$t.action_skip',
          if (e.value.contains('task')) ...['$t.action_pick', '$t.action_focus'],
        ];
        for (final slot in slots) {
          for (final lang in ZoeLanguage.values) {
            for (final style in <TalkStyle?>[null, TalkStyle.diretso, TalkStyle.malambing]) {
              final l = await r.pick(HopeQuery(
                  section: 'topic', slot: slot, lang: lang, style: style,
                  name: 'AC', item: 'math', remember: false));
              if (l == null || l.style != (style?.value ?? 'default')) {
                missing.add('$slot/${lang.name}/${style?.value ?? 'default'}');
                continue;
              }
              final out = l.render(name: 'AC', item: 'math');
              expect(out, isNot(contains('{')), reason: '$slot: $out');
              if (slot.endsWith('.action_focus')) expect(out, contains('math'));
            }
          }
        }
      }
      expect(missing, isEmpty);

      final titles = [
        for (final e in _actionsW2.entries) ...[
          if (e.value.contains('reminder')) 'title.reminder.${e.key}',
          if (e.value.contains('note')) 'title.note.${e.key}',
        ],
      ];
      for (final slot in titles) {
        for (final lang in ZoeLanguage.values) {
          final l = await r.pick(HopeQuery(
              section: 'action', slot: slot, lang: lang, item: 'job offer', remember: false));
          expect(l, isNotNull, reason: '$slot/${lang.name}');
          final out = l!.render(item: 'job offer');
          expect(out, isNot(contains('{')));
          expect(out.length, lessThanOrEqualTo(48), reason: out);
        }
      }
      for (final lang in ZoeLanguage.values) {
        final l = await r.pick(
            HopeQuery(section: 'action', slot: 'steps.prep', lang: lang, remember: false));
        expect(l, isNotNull, reason: 'steps.prep/${lang.name}');
        expect(l!.render().split(' | '), hasLength(3));
      }
      await r.close();
    }, skip: skip);
  });
}

const _topics = ['overwhelmed', 'procrastination', 'work_tired', 'self_doubt', 'comeback'];
const _steps = ['ack', 'ask', 'listen', 'advice', 'lighten', 'action_offer', 'close'];

/// H3a — mga action ng action_offer bawat topic (tugma sa tool/hope/check_hope.py).
const _actions = {
  'overwhelmed': ['task', 'steps', 'reminder', 'break'],
  'procrastination': ['task', 'steps', 'reminder'],
  'work_tired': ['task', 'reminder', 'rest', 'break'],
  'self_doubt': ['task', 'steps', 'reminder', 'save_win'],
  'comeback': ['task', 'steps', 'reminder'],
};

/// Mga action na nagtatanong ng item (check_hope.ITEM_ACTIONS).
const _itemActions = {
  'overwhelmed': ['task', 'steps', 'reminder'],
  'procrastination': ['task', 'steps', 'reminder'],
  'work_tired': ['task'],
  'self_doubt': ['task', 'steps', 'save_win'],
  'comeback': ['task', 'steps', 'reminder'],
};

const _stepKinds = ['study', 'work', 'cleaning', 'workout', 'errands', 'generic', 'prep'];

/// H4a-1 — Wave 2 batch 1 (tugma sa tool/hope/check_hope.py ITEM_ACTIONS_W2).
const _wave2a = ['focus_study', 'sleep_habits', 'decision', 'motivation_low', 'big_day_tomorrow'];

/// H4a-2 — Wave 2 batch 2.
const _wave2b = ['comparison', 'lonely', 'boss_coworker', 'small_win'];

/// Topic na may sariling steps (small_win: positive flow, walang advice / lighten).
const _stepsW2 = {
  'small_win': ['ack', 'ask', 'listen', 'action_offer', 'close'],
};

const _actionsW2 = {
  'focus_study': ['task', 'steps', 'break'],
  'sleep_habits': ['rest', 'reminder'],
  'decision': ['note', 'reminder'],
  'motivation_low': ['task', 'steps', 'reminder'],
  'big_day_tomorrow': ['steps', 'reminder', 'rest'],
  // H4a-2
  'comparison': ['save_win', 'steps'],
  'lonely': ['reminder'],
  'boss_coworker': ['break', 'note', 'rest'],
  'small_win': ['save_win'],
};

const _itemActionsW2 = {
  'focus_study': ['task', 'steps'],
  'sleep_habits': <String>[],
  'decision': ['note', 'reminder'],
  'motivation_low': ['task', 'steps', 'reminder'],
  'big_day_tomorrow': ['steps', 'reminder'],
  // H4a-2
  'comparison': ['save_win', 'steps'],
  'lonely': ['reminder'],
  'boss_coworker': ['note'],
  'small_win': ['save_win'],
};