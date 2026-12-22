import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// Takbuhin:  flutter test test/hope/emotion_fusion_test.dart
///
/// ZoeHope H2b — EmotionFusion (pure): tono + topic + profile → EmotionRead.
///   • tono galing sa ToneDetector (lakas, negation, happy na tanong)
///   • neutral + topic → TopicRules.defaultTone
///   • mood ni Zoe (down → gentle, happy → happy, topic mood, mood ngayon)
///   • CompanionProfile (nickname, style, stressHelp)
///   • HopeQuery (slot, lighten) + ang totoong assets/zoe_hope.db
void main() {
  EmotionRead read(String text, String? topic,
          [CompanionProfile p = CompanionProfile.empty, MoodState current = MoodState.content]) =>
      EmotionFusion.fromText(text, topic: topic, profile: p, current: current);

  group('tono galing sa ToneDetector', () {
    test('"sobrang pagod" → tired 2, gentle 2', () {
      final r = read('sobrang pagod ko sa trabaho', 'work_tired');
      expect(r.userTone, UserTone.tired);
      expect(r.intensity, 2);
      expect(r.toneFromTopic, isFalse);
      expect(r.zoeMood, MoodState.gentle);
      expect(r.moodIntensity, 2);
      expect(r.matched, contains('pagod'));
    });

    test('malakas (3) → gentle 3', () {
      final r = read('grabe sobrang pagod puyat pa wala akong tulog', 'work_tired');
      expect(r.intensity, 3);
      expect(r.moodIntensity, 3);
    });

    test('down na tono sa comeback → gentle (hindi happy)', () {
      final r = read('kinakabahan ako bumalik sa gym ulit', 'comeback');
      expect(r.userTone, UserTone.worried);
      expect(r.zoeMood, MoodState.gentle);
    });

    test('happy → happy', () {
      final r = read('yay nagawa ko ulit mag-jog!', 'comeback');
      expect(r.userTone, UserTone.happy);
      expect(r.intensity, 2);
      expect(r.zoeMood, MoodState.happy);
      expect(r.moodIntensity, 1);
    });

    test('happy na tanong → neutral, gaya ng ChatRouter.toneOf', () {
      final t = EmotionFusion.toneOf('nakabalik na ako sa gym, ang saya ba?');
      expect(t.tone, UserTone.neutral);
      final r = read('nakabalik na ako sa gym, ang saya ba?', 'comeback');
      expect(r.userTone, UserTone.neutral);
      expect(r.zoeMood, MoodState.happy); // mood ng comeback
    });

    test('negation: "hindi ako pagod" — "ang dami" lang ang bilang (stressed)', () {
      final r = read('hindi ako pagod, ang dami lang ng gagawin', 'overwhelmed');
      expect(r.userTone, UserTone.stressed);
      expect(r.intensity, 1);
      expect(r.toneFromTopic, isFalse);
    });

    test('"hindi na ako nagpo-procrastinate" → neutral → default ng topic', () {
      final r = read('hindi na ako nagpo-procrastinate', 'procrastination');
      expect(r.userTone, UserTone.neutral);
      expect(r.intensity, 0);
      expect(r.zoeMood, MoodState.content);
    });
  });

  group('neutral + topic → TopicRules.defaultTone', () {
    test('lahat ng topic (Wave 1 + Wave 2)', () {
      for (final t in TopicRules.topics) {
        final r = EmotionFusion.fuse(tone: ToneResult.neutral, topic: t);
        final want = TopicRules.defaultTone[t]!;
        expect(r.userTone.name, want, reason: t);
        expect(r.toneFromTopic, want != 'neutral', reason: t);
        expect(r.intensity, want == 'neutral' ? 0 : 1, reason: t);
        expect(r.zoeMood, EmotionFusion.topicMood[t], reason: t);
      }
    });

    test('overwhelmed → stressed 1, gentle 2', () {
      final r = EmotionFusion.fuse(tone: ToneResult.neutral, topic: 'overwhelmed');
      expect(r.userTone, UserTone.stressed);
      expect(r.intensity, 1);
      expect(r.zoeMood, MoodState.gentle);
      expect(r.moodIntensity, 2);
    });

    test('comeback → neutral, happy si Zoe', () {
      final r = EmotionFusion.fuse(tone: ToneResult.neutral, topic: 'comeback');
      expect(r.userTone, UserTone.neutral);
      expect(r.zoeMood, MoodState.happy);
      expect(r.moodIntensity, 1);
    });

    test('procrastination → content 0', () {
      final r = EmotionFusion.fuse(tone: ToneResult.neutral, topic: 'procrastination');
      expect(r.zoeMood, MoodState.content);
      expect(r.moodIntensity, 0);
    });

    test('topicMood ay para sa lahat ng 14 topic', () {
      expect(EmotionFusion.topicMood.keys.toSet(), TopicRules.topics.toSet());
    });

    test('H4b: proud / focused ng topic kahit down / happy ang tono (tonong pinagsulatan ng linya)', () {
      // "kinakabahan ako sa interview bukas" → worried + big_day_tomorrow → proud
      final b = EmotionFusion.fuse(tone: const ToneResult(UserTone.worried, 2), topic: 'big_day_tomorrow');
      expect(b.zoeMood, MoodState.proud);
      expect(b.moodFor('lighten'), MoodState.happy);
      // "nakapasa ako!" → happy + small_win → proud
      final w = EmotionFusion.fuse(tone: const ToneResult(UserTone.happy, 1), topic: 'small_win');
      expect(w.zoeMood, MoodState.proud);
      // decision (worried) → focused; lighten → content
      final d = EmotionFusion.fuse(tone: ToneResult.neutral, topic: 'decision');
      expect(d.userTone, UserTone.worried);
      expect(d.zoeMood, MoodState.focused);
      expect(d.moodFor('lighten'), MoodState.content);
      // ibang tono kaysa sa linya → dating patakaran (sad → gentle)
      final x = EmotionFusion.fuse(tone: const ToneResult(UserTone.sad, 2), topic: 'big_day_tomorrow');
      expect(x.zoeMood, MoodState.gentle);
      // Wave 1 walang nagbago
      expect(EmotionFusion.fuse(tone: const ToneResult(UserTone.happy, 1), topic: 'comeback').zoeMood,
          MoodState.happy);
    });

    test('topic mood > mood ngayon (comeback kahit sleepy si Zoe)', () {
      final r = EmotionFusion.fuse(
          tone: ToneResult.neutral, topic: 'comeback', current: MoodState.sleepy);
      expect(r.zoeMood, MoodState.happy);
    });
  });

  group('walang topic', () {
    test('neutral → mood ni Zoe ngayon', () {
      expect(EmotionFusion.fuse(tone: ToneResult.neutral).zoeMood, MoodState.content);
      expect(EmotionFusion.fuse(tone: ToneResult.neutral, current: MoodState.sleepy).zoeMood,
          MoodState.sleepy);
      expect(EmotionFusion.fuse(tone: ToneResult.neutral, current: MoodState.sorry).zoeMood,
          MoodState.sorry);
    });

    test('focused (pansamantala) → content', () {
      final r = EmotionFusion.fuse(tone: ToneResult.neutral, current: MoodState.focused);
      expect(r.zoeMood, MoodState.content);
      expect(r.moodIntensity, 0);
    });

    test('down kahit walang topic → gentle', () {
      final r = read('malungkot ako ngayon', null, CompanionProfile.empty, MoodState.happy);
      expect(r.userTone, UserTone.sad);
      expect(r.zoeMood, MoodState.gentle);
    });

    test('walang query', () {
      final r = EmotionFusion.fuse(tone: ToneResult.neutral);
      expect(r.topic, isNull);
      expect(r.query('ack', lang: ZoeLanguage.both), isNull);
    });
  });

  group('CompanionProfile', () {
    const p = CompanionProfile(
      nickname: '  AC ',
      style: TalkStyle.malambing,
      stressHelp: StressHelp.advice,
    );

    test('style + nickname + stressHelp', () {
      final r = read('stressed ako sa dami ng deadlines', 'overwhelmed', p);
      expect(r.nickname, 'AC');
      expect(r.style, TalkStyle.malambing);
      expect(r.stressHelp, StressHelp.advice);
    });

    test('blangkong nickname → null', () {
      final r = read('pagod', 'work_tired', const CompanionProfile(nickname: '  '));
      expect(r.nickname, isNull);
    });

    test('empty profile → default', () {
      final r = read('pagod', 'work_tired');
      expect(r.style, isNull);
      expect(r.nickname, isNull);
      expect(r.stressHelp, isNull);
    });
  });

  group('query', () {
    test('slot = topic.step + mood/tone/style/name', () {
      const p = CompanionProfile(nickname: 'AC', style: TalkStyle.diretso);
      final q = read('pagod na ako sa work', 'work_tired', p).query('ack', lang: ZoeLanguage.tagalog)!;
      expect(q.section, 'topic');
      expect(q.slot, 'work_tired.ack');
      expect(q.mood, MoodState.gentle);
      expect(q.tone, UserTone.tired);
      expect(q.style, TalkStyle.diretso);
      expect(q.name, 'AC');
      expect(q.seenKey, 'topic/work_tired.ack/tagalog');
    });

    test('stressed: walang biro sa ack', () {
      final r = read('stressed ako', 'overwhelmed');
      expect(r.query('ack', lang: ZoeLanguage.both)!.humor, isEmpty);
    });

    test('lighten step: gentle → content + may biro (pinili ng user ang 😄)', () {
      final r = read('stressed ako', 'overwhelmed');
      expect(r.moodFor('lighten'), MoodState.content);
      expect(r.moodFor('listen'), MoodState.gentle);
      final q = r.query('lighten', lang: ZoeLanguage.both)!;
      expect(q.mood, MoodState.content);
      expect(q.humor, HopeQuery.humorFor(UserTone.stressed, userAsked: true));
      expect(q.humor, isNotEmpty);
    });

    test('lighten sa comeback: happy pa rin', () {
      final r = EmotionFusion.fuse(tone: ToneResult.neutral, topic: 'comeback');
      expect(r.moodFor('lighten'), MoodState.happy);
    });

    test('debug line', () {
      final d = read('pagod', 'work_tired').debug;
      expect(d, contains('topic=work_tired'));
      expect(d, contains('tone=tired/1'));
      expect(d, contains('zoe=gentle/2'));
    });
  });

  // ───────────── Ang totoong assets/zoe_hope.db ─────────────
  group('assets/zoe_hope.db', () {
    final file = File(HopeRepo.asset);
    final skip = file.existsSync() ? false : 'wala pa — python tool/hope/build_hope_db.py';
    // ~10,000 na pick sa 94k na linya: lampas sa default na 30 s kapag sabay-sabay ang mga test.
    const dbTimeout = Timeout(Duration(minutes: 5));

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    const steps = ['ack', 'ask', 'listen', 'advice', 'lighten', 'close'];
    // H4b: small_win = positive flow (walang advice / lighten).
    List<String> stepsOf(String t) =>
        t == 'small_win' ? const ['ack', 'ask', 'listen', 'close'] : steps;
    const styles = <TalkStyle?>[null, TalkStyle.diretso, TalkStyle.malambing];

    test('neutral + topic → laging "exact" sa bawat step / wika / style', () async {
      final repo = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(3));
      for (final t in TopicRules.topics) {
        for (final style in styles) {
          final r = EmotionFusion.fuse(
              tone: ToneResult.neutral, topic: t, profile: CompanionProfile(style: style));
          for (final s in stepsOf(t)) {
            for (final lang in ZoeLanguage.values) {
              final line = await repo.pick(r.query(s, lang: lang, remember: false)!);
              expect(line, isNotNull, reason: '$t.$s ${lang.name} ${style?.value}');
              expect(line!.rung, 'exact', reason: '$t.$s ${lang.name} ${style?.value}');
            }
          }
        }
      }
      await repo.close();
    }, skip: skip, timeout: dbTimeout);

    test('lahat ng tono × topic × step × wika × style → may linya (may/walang pangalan)', () async {
      final repo = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(4));
      var n = 0;
      for (final t in TopicRules.topics) {
        for (final tone in UserTone.values) {
          for (final style in styles) {
            for (final name in [null, 'AC']) {
              final r = EmotionFusion.fuse(
                tone: tone == UserTone.neutral ? ToneResult.neutral : ToneResult(tone, 1),
                topic: t,
                profile: CompanionProfile(style: style, nickname: name),
              );
              for (final s in stepsOf(t)) {
                for (final lang in ZoeLanguage.values) {
                  final line = await repo.pick(r.query(s, lang: lang, remember: false)!);
                  expect(line, isNotNull,
                      reason: '$t.$s ${tone.name} ${lang.name} ${style?.value} name=$name');
                  expect(line!.needsItem, isFalse, reason: '$t.$s');
                  if (name == null) expect(line.needsName, isFalse, reason: '$t.$s');
                  n++;
                }
              }
            }
          }
        }
      }
      // 13 topic × 6 step + small_win × 4 step (H4b), × 7 tono × 3 style × 2 pangalan × 3 wika.
      expect(n, (13 * 6 + 4) * 7 * 3 * 2 * 3);
      await repo.close();
    }, skip: skip, timeout: dbTimeout);
  });
}