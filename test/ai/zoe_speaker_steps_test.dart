import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/ai/zoe_speaker_steps_test.dart
///
/// ZoeHope H3c — ZoeSpeaker.steps gamit ang PEKENG Qwen: pasa → 3 hakbang;
/// bagsak / timeout / Lite / mapanganib na item → null (template ang naiiwan
/// sa card); prompt (TASK: item, walang boses / LoRA, 72 token).
void main() {
  final now = DateTime(2026, 12, 12, 20, 0);

  late List<List<BrainMessage>> asked;
  late List<(int, bool)> limits;
  late int stops;

  ZoeSpeaker speaker(
    Stream<String> Function() reply, {
    bool plus = true,
  }) {
    asked = [];
    limits = [];
    stops = 0;
    return ZoeSpeaker(
      canSpeak: () async => plus,
      generate: (messages) => throw StateError('steps → generateMax dapat'),
      generateMax: (messages, {required int maxTokens, required bool voice}) {
        asked.add(messages);
        limits.add((maxTokens, voice));
        return reply();
      },
      stop: () => stops++,
      modelName: () => 'Qwen3.5-2B-test',
      clock: () => now,
      load: () async {},
    );
  }

  test('pasa → 3 hakbang (walang LoRA, 72 token)', () async {
    final s = speaker(() => Stream.fromIterable(['1. Buksan ang file\n', '2. Isulat ang intro\n', '3. Basahin ulit']));
    final r = await s.steps('report', language: ZoeLanguage.both);
    expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
    expect(r.steps, ['Buksan ang file', 'Isulat ang intro', 'Basahin ulit']);
    expect(limits.single, (ZoeSpeaker.stepsMaxTokens, false));
    expect(ZoeSpeaker.lastSteps, startsWith('pasa'));
  });

  test('bagsak (2 lang / imbentong oras) → null', () async {
    var r = await speaker(() => Stream.value('Buksan ang file\nIsulat ang intro')).steps('report');
    expect(r.steps, isNull);
    expect(r.issues.join(' '), contains('steps_count'));
    r = await speaker(() => Stream.value('Buksan ang file ng 9am\nIsulat ang intro\nBasahin ulit')).steps('report');
    expect(r.steps, isNull);
    expect(r.issues.join(' '), contains('invented_time'));
  });

  test('timeout → null + stop()', () async {
    final s = speaker(() async* {
      yield 'Buksan';
      await Future<void>.delayed(const Duration(seconds: 2));
      yield ' ang file';
    });
    final r = await s.steps('report', timeout: const Duration(milliseconds: 50));
    expect(r.steps, isNull);
    expect(r.summary, startsWith('timeout'));
    expect(stops, 1);
  });

  test('pumalya si Qwen → null, hindi nagta-throw', () async {
    final r = await speaker(() => Stream<String>.error(const BrainException('walang model'))).steps('report');
    expect(r.steps, isNull);
    expect(r.summary, startsWith('error'));
  });

  test('Lite → null, hindi tinatawag si Qwen', () async {
    final r = await speaker(() => Stream.value('Buksan ang file\nIsulat ang intro\nBasahin ulit'), plus: false)
        .steps('report');
    expect(r.steps, isNull);
    expect(asked, isEmpty);
  });

  test('mapanganib na item → hindi tinatawag si Qwen', () async {
    final r = await speaker(() => Stream.value('Buksan ang file\nIsulat ang intro\nBasahin ulit'))
        .steps('gusto ko nang mamatay');
    expect(r.steps, isNull);
    expect(asked, isEmpty);
  });

  group('prompt', () {
    test('system → halimbawa → "TASK: <item>"', () {
      final m = ZoeSpeaker.stepsMessagesFor('  math   homework ', ZoeLanguage.both);
      expect(m.map((x) => x.role).toList(),
          [BrainRole.system, BrainRole.user, BrainRole.assistant, BrainRole.user]);
      expect(m.first.text, contains('exactly 3'));
      expect(m.first.text, contains('Taglish'));
      expect(m.last.text, 'TASK: math homework');
      expect(ZoeSpeaker.stepsSystemFor(ZoeLanguage.english), contains('Write in English.'));
      expect(ZoeSpeaker.stepsSystemFor(ZoeLanguage.tagalog), contains('Tagalog'));
    });

    test('ang halimbawa ay pumapasa sa steps check (hindi nagtuturo ng mali)', () {
      for (final lang in ZoeLanguage.values) {
        final m = ZoeSpeaker.stepsMessagesFor('report', lang);
        final item = m[1].text.replaceFirst('TASK: ', '');
        final v = ReplyChecker.checkSteps(m[2].text, item: item, language: lang, now: now);
        expect(v.passed, isTrue, reason: '$lang: $v');
      }
    });
  });
}