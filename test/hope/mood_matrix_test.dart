import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/ai/hope/mood_matrix.dart';
import 'package:zoe_remind/ai/hope/topic_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/controllers/chat_router.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

import 'follow_bench_data.dart';

/// Takbuhin:  flutter test test/hope/mood_matrix_test.dart
///
/// ZoeHope H5d — MoodMatrix (pure) + mga linya ng H5b / H5c sa totoong
/// assets/zoe_hope.db:
///   • mga sitwasyon × mood × tono = laman ng db (at ng check_hope.py)
///   • bench: 720 pariralang inaprubahan (dev) + 70 hold-out + 24 na hindi dapat
///   • pagkakasunod: salita → sorry → natapos → bumalik → linggo → oras → …
///   • bawat mapipili ay may "exact" na linya (walang "Proud pa rin ako" kapag
///     hindi naman proud si Zoe)
class MoodFloor {
  MoodFloor._();
  static const dev = 702;
  static const hold = 70;
}

void main() {
  final noon = DateTime(2026, 12, 16, 15);

  MoodContext ctx({
    DateTime? now,
    UserTone tone = UserTone.neutral,
    MoodState mood = MoodState.content,
    String reason = '',
    int gap = 0,
    bool week = false,
    bool recent = false,
    bool feeling = false,
    bool greeting = false,
    bool Function(MoodSituation)? allow,
  }) =>
      MoodContext(
          now: now ?? noon,
          tone: tone,
          mood: mood,
          reason: reason,
          gapDays: gap,
          weekDown: week,
          recentDown: recent,
          feeling: feeling,
          greeting: greeting,
          allow: allow);

  MoodSituation? at(String text, MoodContext c) => MoodMatrix.situationFor(text, c);

  /// Ang konteksto kung saan may saysay ang sitwasyon (bench).
  MoodContext benchCtx(String slot, String text) {
    final tone = ChatRouter.toneOf(text);
    return switch (slot) {
      'late_night' => ctx(now: DateTime(2026, 12, 16, 2), tone: tone, mood: MoodState.sleepy, reason: 'night'),
      'morning_low' => ctx(now: DateTime(2026, 12, 16, 8), tone: tone),
      'back_after_gone' => ctx(tone: tone, gap: 5),
      'after_zoe_mistake' => ctx(tone: tone, mood: MoodState.sorry, reason: 'failed:alarm'),
      'overdue_pile' => ctx(tone: tone, mood: MoodState.gentle, reason: 'overdue:4'),
      'masking' => ctx(tone: tone, mood: MoodState.gentle, reason: 'user_down', recent: true),
      _ => ctx(tone: tone),
    };
  }

  (int, List<String>) score(Map<String, List<String>> bank) {
    var ok = 0;
    final miss = <String>[];
    bank.forEach((slot, texts) {
      for (final t in texts) {
        final got = at(t, benchCtx(slot, t))?.slot;
        if (got == slot) {
          ok++;
        } else {
          miss.add('$slot → $got: $t');
        }
      }
    });
    return (ok, miss);
  }

  group('bench', () {
    test('dev ≥ ${MoodFloor.dev} / 720 (mood_h5b1 + mood_h5b2)', () {
      final dev = <String, List<String>>{};
      for (final f in ['mood_h5b1', 'mood_h5b2']) {
        final d = jsonDecode(File('assets_src/hope/phrases/$f.json').readAsStringSync()) as Map<String, dynamic>;
        (d['topics'] as Map<String, dynamic>).forEach((k, v) {
          dev[k] = [for (final l in (v as Map<String, dynamic>).values) ...(l as List).cast<String>()];
        });
      }
      expect(dev.keys.toSet(), {for (final s in MoodSituation.values) s.slot});
      expect(dev.values.expand((x) => x).length, 720);
      final (ok, miss) = score(dev);
      expect(ok, greaterThanOrEqualTo(MoodFloor.dev), reason: miss.join('\n'));
    });

    test('hold-out ≥ ${MoodFloor.hold} / 70', () {
      final (ok, miss) = score(moodHold);
      expect(ok, greaterThanOrEqualTo(MoodFloor.hold), reason: miss.join('\n'));
    });

    test('tanong, balita, tungkol sa iba → walang sitwasyon', () {
      for (final t in moodNone) {
        expect(MoodMatrix.fromText(t), isNull, reason: t);
      }
    });
  });

  group('pagkakasunod', () {
    final night = DateTime(2026, 12, 16, 2);
    final morning = DateTime(2026, 12, 16, 8);

    test('malinaw na salita muna, kahit madaling-araw / sorry / overdue', () {
      expect(at('umiiyak ako', ctx(now: night, tone: UserTone.sad, mood: MoodState.sorry)), MoodSituation.crying);
      expect(at('miss ko na si mama', ctx(now: night)), MoodSituation.missingSomeone);
      expect(at('ang tanga ko', ctx(now: morning, reason: 'overdue:5')), MoodSituation.selfBlame);
      expect(at('masama pakiramdam ko', ctx(now: morning)), MoodSituation.unwell);
    });

    test('sorry si Zoe + inis → after_zoe_mistake (bago ang oras at overdue)', () {
      expect(at('nakakainis naman', ctx(now: morning, tone: UserTone.upset, mood: MoodState.sorry)),
          MoodSituation.afterZoeMistake);
      expect(at('pagod na ako', ctx(tone: UserTone.tired, mood: MoodState.sorry)), MoodSituation.ventGeneral);
    });

    test('reklamo kay Zoe → after_zoe_mistake kahit hindi pa siya sorry', () {
      expect(at('hindi tumunog ang alarm ko', ctx()), MoodSituation.afterZoeMistake);
      final p = MoodMatrix.pick('hindi tumunog ang alarm ko', ctx(mood: MoodState.happy))!;
      expect(p.mood, MoodState.sorry);
      expect(p.tone, UserTone.upset);
    });

    test('may natapos (mood ni Zoe) + pagod → done_but_tired; morning_plan → hindi', () {
      expect(at('pagod na ako', ctx(tone: UserTone.tired, mood: MoodState.proud, reason: 'all_done')),
          MoodSituation.doneButTired);
      expect(at('pagod na ako', ctx(tone: UserTone.tired, mood: MoodState.happy, reason: 'morning_plan')),
          MoodSituation.ventGeneral);
    });

    test('3+ araw na walang chat → back_after_gone; bati lang din', () {
      expect(at('pagod na ako', ctx(tone: UserTone.tired, gap: 3)), MoodSituation.backAfterGone);
      expect(at('hi zoe', ctx(gap: 4, greeting: true)), MoodSituation.backAfterGone);
      expect(at('pagod na ako', ctx(tone: UserTone.tired, gap: 2)), MoodSituation.ventGeneral);
      expect(at('ano masarap na ulam', ctx(gap: 4)), isNull);
    });

    test('3+ araw nang mabigat → down_streak bago ang oras', () {
      expect(at('pagod na ako', ctx(now: night, tone: UserTone.tired, week: true)), MoodSituation.downStreak);
    });

    test('oras: 0–4:59 late_night · 5–11:59 morning_low · overdue muna', () {
      expect(at('pagod na ako', ctx(now: night, tone: UserTone.tired)), MoodSituation.lateNight);
      expect(at('pagod na ako', ctx(now: morning, tone: UserTone.tired)), MoodSituation.morningLow);
      expect(at('pagod na ako', ctx(now: morning, tone: UserTone.tired, mood: MoodState.gentle, reason: 'overdue:3')),
          MoodSituation.overduePile);
      expect(at('hindi ako makatulog', ctx(now: night)), MoodSituation.lateNight);
      expect(at('hindi ako makatulog', ctx()), isNull);
    });

    test('event na nagamit na ngayong araw → susunod sa listahan', () {
      expect(at('pagod na ako', ctx(now: night, tone: UserTone.tired, allow: (s) => s != MoodSituation.lateNight)),
          MoodSituation.ventGeneral);
    });

    test('"okay lang ako": may mabigat na pinag-usapan → masking; wala → calm', () {
      expect(at('okay lang ako', ctx(recent: true)), MoodSituation.masking);
      expect(at('okay lang ako', ctx()), MoodSituation.calm);
      expect(at('never mind', ctx()), isNull);
    });

    test('tono lang: kabado → nervous · mabigat → vent_general · neutral → null', () {
      expect(at('natatakot ako', ctx(tone: UserTone.worried)), MoodSituation.nervous);
      expect(at('badtrip', ctx(tone: UserTone.upset)), MoodSituation.ventGeneral);
      expect(at('nahihirapan ako', ctx(feeling: true)), MoodSituation.ventGeneral);
      expect(at('nanood ako ng sine', ctx()), isNull);
    });
  });

  test('beforeAsk: malinaw sa salita → huwag nang itanong ang topic; kaba lang → itanong', () {
    expect(MoodMatrix.beforeAsk('ang pangit ng araw ko'), isTrue);
    expect(MoodMatrix.beforeAsk('umiiyak ako'), isTrue);
    expect(MoodMatrix.beforeAsk('kinakabahan ako'), isFalse);
    expect(MoodMatrix.beforeAsk('pagod na ako'), isFalse);
  });

  group('mood at tono ng linya', () {
    test('focused → content (late_night: sleepy); wala sa listahan → ang una', () {
      expect(MoodMatrix.resolve(MoodSituation.ventGeneral, 'x', MoodState.focused, UserTone.sad).mood, MoodState.content);
      expect(MoodMatrix.resolve(MoodSituation.lateNight, 'x', MoodState.focused, UserTone.sad).mood, MoodState.sleepy);
      expect(MoodMatrix.resolve(MoodSituation.overduePile, 'x', MoodState.proud, UserTone.sad).mood, MoodState.gentle);
      expect(MoodMatrix.resolve(MoodSituation.morningLow, 'x', MoodState.sleepy, UserTone.sad).mood, MoodState.content);
    });

    test('"masaya pero pagod" → tired · "excited pero kinakabahan" → worried', () {
      UserTone t(String s) => MoodMatrix.pick(s, ctx(tone: ChatRouter.toneOf(s)))!.tone;
      expect(t('masaya pero pagod'), UserTone.tired);
      expect(t('excited pero kinakabahan'), UserTone.worried);
      expect(t('mixed emotions ako ngayon'), UserTone.happy);
      expect(t('natapos ko pero parang walang laman'), UserTone.sad);
    });
  });

  group('maling route na kuwento pala', () {
    final yes = <String, String>{
      'bad day today': 'today',
      'ang boring today': 'today',
      'okay naman ako ngayon': 'today',
      'thankful ako today': 'thanks',
      "you didn't remind me": 'reminder',
      "my alarm didn't go off": 'stopAlarm',
      'need ko lang mag-rant': 'askKind',
    };
    yes.forEach((t, r) => test('"$t" ($r) → oo', () => expect(MoodMatrix.overridesRoute(t, r), isTrue)));

    final no = <String, String>{
      'ano gagawin ko today?': 'today',
      'ano natapos ko kahapon?': 'done',
      'na-miss ko lahat': 'missed',
      'salamat zoe, grateful ako sayo': 'thanks',
      'remind me tomorrow at 7 PM to review': 'reminder',
      'turn off the alarm': 'stopAlarm',
      'bad day, meeting 3pm pa': 'askKind',
      'i-note mo: wifi password ay zoe123': 'note',
    };
    no.forEach((t, r) => test('"$t" ($r) → hindi', () => expect(MoodMatrix.overridesRoute(t, r), isFalse)));

    test('"3am na, gising pa ako" → kuwento sa dis-oras lang', () {
      expect(MoodMatrix.nightTalk('3am na, gising pa ako', DateTime(2026, 12, 16, 3)), isTrue);
      expect(MoodMatrix.nightTalk('3am na, gising pa ako', noon), isFalse);
    });
  });

  // ───────────── Ang totoong assets/zoe_hope.db ─────────────
  group('assets/zoe_hope.db', () {
    final file = File(HopeRepo.asset);
    final skip = file.existsSync() ? false : 'wala pa — python tool/hope/build_hope_db.py';
    late HopeRepo repo;

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      repo = HopeRepo(dbPath: file.absolute.path, seen: MemoryHopeSeenStore(), random: Random(5));
    });

    test('slots, moods at tones ng MoodSituation = laman ng db', () async {
      final db = await repo.database;
      for (final s in MoodSituation.values) {
        final rows = await db.rawQuery(
            "SELECT DISTINCT zoe_mood, user_tone FROM lines WHERE section = 'mood' AND slot = ?", [s.slot]);
        final got = {for (final r in rows) '${r['zoe_mood']}/${r['user_tone']}'};
        final want = {
          for (final m in s.moods)
            for (final t in s.tones) '${m.name}/${t.name}',
        };
        expect(got, want, reason: s.slot);
      }
    }, skip: skip);

    test('bawat sitwasyon × mood ni Zoe × tono × wika × style → "exact"', () async {
      for (final s in MoodSituation.values) {
        for (final mood in MoodState.values) {
          for (final tone in UserTone.values) {
            final p = MoodMatrix.resolve(s, '', mood, tone);
            for (final style in <TalkStyle?>[null, TalkStyle.diretso, TalkStyle.malambing]) {
              for (final lang in ZoeLanguage.values) {
                final line = await repo.pick(
                    p.query(lang: lang, profile: CompanionProfile(style: style), remember: false));
                expect(line?.rung, 'exact', reason: '$p ${lang.name} ${style?.value}');
              }
            }
          }
        }
      }
    }, skip: skip);

    test('bawat topic (+ any) × kasunod × wika × style → may linya sa tamang mood', () async {
      const steps = [
        HopeStep.more1, HopeStep.more2, HopeStep.more3, HopeStep.whatIf, HopeStep.didntHelp, HopeStep.better,
        HopeStep.worse, HopeStep.askOpinion, HopeStep.thanks, HopeStep.reopen,
      ];
      for (final topic in [...TopicRules.topics, HopeFlow.anyTopic]) {
        for (final tone in UserTone.values) {
          final read = EmotionFusion.fuse(tone: ToneResult(tone, tone == UserTone.neutral ? 0 : 1), topic: topic);
          for (final step in steps) {
            for (final lang in ZoeLanguage.values) {
              final q = read.query(step.slot,
                  lang: lang, remember: false, slotTopic: step == HopeStep.more3 ? HopeFlow.anyTopic : null)!;
              final line = await repo.pick(q);
              expect(line, isNotNull, reason: '$topic.${step.slot} ${lang.name} ${tone.name}');
              expect(line!.lang, q.langKey);
              expect(line.step, step.slot);
            }
          }
        }
      }
    }, skip: skip);
  });
}