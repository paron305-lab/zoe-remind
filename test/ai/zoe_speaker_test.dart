import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/rag_models.dart';

/// Takbuhin:  flutter test test/ai/zoe_speaker_test.dart
///
/// Z2 — ZoeSpeaker gamit ang PEKENG Qwen (walang model, walang database):
/// pasa → sagot ni Qwen; imbento → script; timeout → script + stop();
/// Lite / walang model → hindi tinatawag si Qwen; crisis → hindi tinatawag;
/// prompt (FACTS + USER, pareho ang system); use_count ng nabanggit na memory.
void main() {
  // Sabado, Nov 28 2026, 4 PM. Bukas = Linggo, Nov 29.
  final now = DateTime(2026, 11, 28, 16, 0);
  const script = 'Pahinga ka muna, nandito lang ako 💜';
  const msg = 'pagod na ako, may meeting pa bukas';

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

  final meeting = RetrievalHit(
    doc: RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 9,
      title: 'Meeting kay boss',
      text: '',
      date: '2026-11-29',
      time: '09:00',
      updatedAt: now,
    ),
    score: 1,
    matched: 1,
    matchedInTitle: 0,
  );

  final pack = ContextPack.build(
    msg,
    now: now,
    memories: [
      mem(1, 'Tawagin akong AC', kind: FactKind.nickname, value: 'AC'),
      mem(4, 'Ayoko ng maagang meeting'),
    ],
    hits: [meeting],
  );

  /// Pekeng Qwen: itinatala ang natanggap na messages at ilang beses tinawag.
  late List<List<BrainMessage>> asked;
  late int stops;

  ZoeSpeaker speaker(
    Stream<String> Function() reply, {
    bool plus = true,
    Duration timeout = const Duration(milliseconds: 300),
  }) {
    asked = [];
    stops = 0;
    return ZoeSpeaker(
      canSpeak: () async => plus,
      generate: (messages) {
        asked.add(messages);
        return reply();
      },
      stop: () => stops++,
      modelName: () => 'Qwen3.5-2B-test',
      timeout: timeout,
      clock: () => now,
    );
  }

  test('ang pack ay may u, m1, mood, s1 (meeting bukas 09:00)', () {
    expect(pack.ids, containsAll(['u', 'm1', 'mood', 's1']));
    expect(pack.fact('s1')!.text, contains('tomorrow 09:00'));
  });

  group('Plus — si Qwen ang nagsasalita', () {
    test('pasa → sariling sagot na binabanggit ang totoong meeting bukas', () async {
      final s = speaker(() => Stream.fromIterable(['Pahinga ka muna ha, AC. ', 'May meeting ka pa bukas ng 9 💜']));
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
      expect(r.text, 'Pahinga ka muna ha, AC. May meeting ka pa bukas ng 9 💜');
      expect(r.model, 'Qwen3.5-2B-test');
      expect(r.summary, startsWith('pasa'));
      expect(asked, hasLength(1));
      expect(ZoeSpeaker.lastResult, startsWith('pasa'));
    });

    test('imbentong oras at tao → script line', () async {
      final s = speaker(() => Stream.value('Kaya mo yan! Meeting mo bukas ng 10:00 kasama si Ana.'));
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(r.model, isNull);
      expect(r.usedRefs, isEmpty);
      expect(r.issues.join(' '), allOf(contains('invented_time'), contains('invented_name')));
    });

    test('hotline galing kay Qwen → script line', () async {
      final s = speaker(() => Stream.value('Tawagan mo ang hotline 1553 ha.'));
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
    });

    test('timeout → script line + stop() tinawag', () async {
      final s = speaker(
        () async* {
          yield 'Pahinga';
          await Future<void>.delayed(const Duration(seconds: 2));
          yield ' ka muna';
        },
        timeout: const Duration(milliseconds: 50),
      );
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(r.summary, startsWith('timeout'));
      expect(r.raw, 'Pahinga');
      expect(stops, 1);
    });

    test('pumalya si Qwen (error) → script line, hindi nagta-throw', () async {
      final s = speaker(() => Stream<String>.error(const BrainException('Wala pang model')));
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(r.summary, startsWith('error'));
    });

    test('crisis → hindi tinatawag si Qwen', () async {
      const crisis = 'gusto ko nang mamatay';
      final s = speaker(() => Stream.value('Kaya mo yan!'));
      final r = await s.speak(crisis, pack: ContextPack.build(crisis, now: now), fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(asked, isEmpty);
    });

    test('memory na nabanggit → usedRefs (para sa +1 use_count)', () async {
      final s = speaker(() => Stream.value('Alam kong ayaw mo ng maagang meeting, pahinga ka muna 💜'));
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
      expect(r.usedRefs, ['memory#4']);
    });

    test('walang memory na nabanggit → walang usedRefs', () {
      expect(ZoeSpeaker.usedRefs('Pahinga ka muna ha 💜', pack), isEmpty);
    });
  });

  group('hindi Plus', () {
    test('Lite / walang model → script line, hindi tinatawag si Qwen', () async {
      final s = speaker(() => Stream.value('Pahinga ka muna ha 💜'), plus: false);
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(asked, isEmpty);
    });

    test('pumalya ang pag-check ng model → false (hindi crash)', () async {
      final s = ZoeSpeaker(canSpeak: () async => throw StateError('db'), stop: () {});
      expect(await s.canSpeak(), isFalse);
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.text, script);
    });

    test('ZoeSpeaker.off → laging script', () async {
      expect(await ZoeSpeaker.off.canSpeak(), isFalse);
    });

    test('warmUp: Plus → load; Lite → walang load; pumalya → hindi crash', () async {
      var loads = 0;
      await ZoeSpeaker(canSpeak: () async => true, stop: () {}, load: () async => loads++).warmUp();
      expect(loads, 1);
      await ZoeSpeaker(canSpeak: () async => false, stop: () {}, load: () async => loads++).warmUp();
      expect(loads, 1);
      await ZoeSpeaker(
        canSpeak: () async => true,
        stop: () {},
        load: () async => throw const BrainException('walang file'),
      ).warmUp();
    });
  });

  group('prompt', () {
    test('system → halimbawa → FACTS + USER (huling user turn)', () {
      final m = ZoeSpeaker.messagesFor(msg, pack, ZoeLanguage.both);
      expect(m.map((x) => x.role).toList(),
          [BrainRole.system, BrainRole.user, BrainRole.assistant, BrainRole.user]);
      expect(m.last.text, startsWith('FACTS:\n[u] name: AC'));
      expect(m.last.text, contains('[s1] reminder · Meeting kay boss · tomorrow 09:00'));
      expect(m.last.text, endsWith('USER: $msg'));
    });

    test('pareho ang system kahit iba ang mensahe / pack (para sa cache)', () {
      final a = ZoeSpeaker.messagesFor(msg, pack, ZoeLanguage.both).first.text;
      final b = ZoeSpeaker.messagesFor('hi', ContextPack.build('hi', now: now), ZoeLanguage.both)
          .first
          .text;
      expect(a, b);
      expect(a, contains('Taglish'));
      expect(ZoeSpeaker.systemFor(ZoeLanguage.english), contains('Reply in English.'));
      expect(ZoeSpeaker.systemFor(ZoeLanguage.tagalog), contains('Tagalog'));
    });

    test('walang laman na pack → "(none)"', () {
      expect(ZoeSpeaker.turn('hi', ContextPack.crisis), 'FACTS:\n(none)\n\nUSER: hi');
    });

    test('sobrang habang mensahe → pinuputol', () {
      final long = 'a' * 1000;
      final m = ZoeSpeaker.messagesFor(long, ContextPack.build('hi', now: now), ZoeLanguage.both);
      expect(m.last.text.length, lessThan(1000));
    });

    test('ang halimbawa sa prompt ay pumapasa sa Sandbox (hindi nagtuturo ng mali)', () {
      for (final lang in ZoeLanguage.values) {
        final m = ZoeSpeaker.messagesFor(msg, pack, lang);
        expect(m[2].text.length, lessThan(200));
        expect(m[2].text, isNot(contains('[')));
      }
    });
  });
}