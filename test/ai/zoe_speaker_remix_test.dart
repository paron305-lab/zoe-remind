import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/rag/context_pack.dart';

/// Takbuhin:  flutter test test/ai/zoe_speaker_remix_test.dart
///
/// ZoeHope H3c — ZoeSpeaker.remix gamit ang PEKENG Qwen (walang model, walang
/// database): pasa → sariling salita ni Qwen; hope rule / imbento / timeout →
/// script line; Lite / crisis → hindi tinatawag si Qwen; prompt (pareho ang
/// system ng Z2, [hope] sa FACTS, TASK ayon sa step); maxTokens + boses (LoRA).
void main() {
  final now = DateTime(2026, 12, 12, 20, 0);
  const msg = 'pagod na pagod ako sa trabaho';
  const script = 'Ang bigat ng araw mo sa trabaho. Nandito lang ako, makikinig ako.';
  const closeScript = 'Nandito lang ako kapag kailangan mo ulit. 💜';

  MemoryItem mem(int id, String content, {FactKind kind = FactKind.general, String? value}) {
    final t = now.subtract(const Duration(days: 10));
    return MemoryItem(
      id: id,
      content: content,
      kind: kind,
      value: value,
      importance: 3,
      createdAt: t,
      updatedAt: t,
    );
  }

  final base = ContextPack.build(
    msg,
    now: now,
    memories: [
      mem(1, 'Tawagin akong AC', kind: FactKind.nickname, value: 'AC'),
      mem(4, 'Ayoko ng overtime sa trabaho'),
    ],
  );

  ContextPack packFor(String step, String line) => base.forHope(
        topic: 'work_tired',
        step: step,
        userTone: 'tired',
        zoeMood: 'gentle',
        line: line,
      );

  late List<List<BrainMessage>> asked;
  late List<(int, bool)> limits;
  late int stops;

  ZoeSpeaker speaker(
    Stream<String> Function() reply, {
    bool plus = true,
    Duration timeout = const Duration(milliseconds: 300),
  }) {
    asked = [];
    limits = [];
    stops = 0;
    return ZoeSpeaker(
      canSpeak: () async => plus,
      generate: (messages) => throw StateError('remix → generateMax dapat'),
      generateMax: (messages, {required int maxTokens, required bool voice}) {
        asked.add(messages);
        limits.add((maxTokens, voice));
        return reply();
      },
      stop: () => stops++,
      modelName: () => 'Qwen3.5-2B-test',
      timeout: timeout,
      clock: () => now,
      load: () async {},
    );
  }

  Future<SpokenReply> remix(ZoeSpeaker s, {String step = 'listen', String line = script, String message = msg}) =>
      s.remix(
        message,
        pack: message == msg ? packFor(step, line) : ContextPack.build(message, now: now).forHope(
            topic: 'work_tired', step: step, userTone: 'tired', zoeMood: 'gentle', line: line),
        hope: HopeCheck(step: step, script: line),
        fallback: line,
        language: ZoeLanguage.both,
      );

  group('Plus — remix', () {
    test('pasa → sariling salita ni Qwen (64 token, boses ni Zoe)', () async {
      final s = speaker(() => Stream.fromIterable(['Ang bigat ng trabaho mo ngayon, AC. ', 'Nandito lang ako 💜']));
      final r = await remix(s);
      expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
      expect(r.text, 'Ang bigat ng trabaho mo ngayon, AC. Nandito lang ako 💜');
      expect(r.model, 'Qwen3.5-2B-test');
      expect(limits.single, (ZoeSpeaker.remixMaxTokens, true));
      expect(ZoeSpeaker.lastRemix, startsWith('listen: pasa'));
    });

    test('payo sa listen → script line', () async {
      final s = speaker(() => Stream.value('Dapat magpahinga ka muna ngayong gabi.'));
      final r = await remix(s);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(r.issues.join(' '), contains('hope_advice_in_listen'));
    });

    test('bagong tanong sa close → script line', () async {
      final s = speaker(() => Stream.value('Nandito lang ako. May iba ka pa bang gustong ikuwento?'));
      final r = await remix(s, step: 'close', line: closeScript, message: 'salamat zoe');
      expect(r.fromQwen, isFalse);
      expect(r.text, closeScript);
      expect(r.issues.join(' '), contains('hope_question_close'));
    });

    test('imbentong oras → script line', () async {
      final s = speaker(() => Stream.value('Pahinga ka na, may meeting ka pa bukas ng 9.'));
      final r = await remix(s);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
    });

    test('timeout → script line + stop()', () async {
      final s = speaker(
        () async* {
          yield 'Ang bigat';
          await Future<void>.delayed(const Duration(seconds: 2));
          yield ' talaga';
        },
        timeout: const Duration(milliseconds: 50),
      );
      final r = await remix(s);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(r.summary, startsWith('timeout'));
      expect(stops, 1);
    });

    test('memory na nabanggit → usedRefs', () async {
      final s = speaker(() => Stream.value('Ang bigat ng overtime sa trabaho, nandito lang ako 💜'));
      final r = await remix(s);
      expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
      expect(r.usedRefs, ['memory#4']);
    });
  });

  group('hindi tinatawag si Qwen', () {
    test('Lite → script line', () async {
      final s = speaker(() => Stream.value('Ang bigat ng trabaho mo.'), plus: false);
      final r = await remix(s);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(asked, isEmpty);
    });

    test('crisis na mensahe → script line', () async {
      final s = speaker(() => Stream.value('Kaya mo yan!'));
      final r = await s.remix(
        'gusto ko nang mamatay',
        pack: ContextPack.crisis,
        hope: const HopeCheck(step: 'listen', script: script),
        fallback: script,
      );
      expect(r.fromQwen, isFalse);
      expect(asked, isEmpty);
    });
  });

  group('prompt', () {
    test('system (pareho ng Z2) → halimbawa → FACTS [hope] + USER + TASK', () {
      final m = ZoeSpeaker.remixMessagesFor(msg, packFor('listen', script), ZoeLanguage.both, 'listen');
      expect(m.map((x) => x.role).toList(),
          [BrainRole.system, BrainRole.user, BrainRole.assistant, BrainRole.user]);
      expect(m.first.text, ZoeSpeaker.systemFor(ZoeLanguage.both));
      expect(m.last.text, startsWith('FACTS:\n[u] name: AC'));
      expect(m.last.text, contains('[hope] topic: work_tired · step: listen · user: tired · zoe: gentle · line: "'));
      expect(m.last.text, contains('\n\nUSER: $msg\nTASK: Say the [hope] line in your own words'));
      expect(m.last.text, contains('Only listen and comfort'));
    });

    test('TASK ayon sa step', () {
      expect(ZoeSpeaker.remixTask('close'), contains('Do not ask a new question'));
      expect(ZoeSpeaker.remixTask('lighten'), contains('light'));
      expect(ZoeSpeaker.remixTask('advice'), contains('same one small tip'));
    });

    test('ang halimbawa ng remix ay pumapasa sa Sandbox (hindi nagtuturo ng mali)', () {
      for (final lang in ZoeLanguage.values) {
        final m = ZoeSpeaker.remixMessagesFor(msg, packFor('listen', script), lang, 'listen');
        final exUser = m[1].text;
        final exZoe = m[2].text;
        final line = RegExp(r'line: "([^"]+)"').firstMatch(exUser)![1]!;
        final exMsg = RegExp(r'USER: (.+)\n').firstMatch(exUser)![1]!;
        final pack = ContextPack.build(exMsg, now: now).forHope(
            topic: 'overwhelmed', step: 'listen', userTone: 'stressed', zoeMood: 'gentle', line: line);
        final v = ReplyChecker.check(exZoe,
            pack: pack, message: exMsg, language: lang, now: now, hope: HopeCheck(step: 'listen', script: line));
        expect(v.passed, isTrue, reason: '$lang: $v');
      }
    });
  });
}