import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';

/// Takbuhin:  flutter test test/rag/context_pack_episode_test.dart
///
/// Z4b — [e1] sa Context Pack + Sandbox (pure / fakes, walang database).
void main() {
  final now = DateTime(2026, 12, 2, 9, 0);

  const dec1 = Episode(
    id: 7,
    day: '2026-12-01',
    summary: 'Mood: worried. Events: a fight, exam (coming up). Talked about: math, mama.',
    moods: [EpisodeMood(UserTone.worried, 2)],
    events: [EpisodeEvent('fight'), EpisodeEvent('exam', upcoming: true)],
    topics: ['math', 'mama'],
    msgCount: 4,
  );

  ContextPack build(String message, {bool memoryOn = true, List<Episode> episodes = const [dec1], int? max}) =>
      ContextPack.build(
        message,
        now: now,
        episodes: episodes,
        memoryOn: memoryOn,
        maxTokens: max ?? ContextPack.maxTokens,
      );

  group('ContextPack [e1]', () {
    test('tugma → [e1] sa pagitan ng p1 at mood, may ref', () {
      final pack = build('kinakabahan pa rin ako sa math');
      expect(pack.ids, ['e1', 'mood']);
      final e1 = pack.fact('e1')!;
      expect(e1.kind, PackFactKind.episode);
      expect(e1.ref, 'episode#7');
      expect(e1.text, startsWith('chat · yesterday'));
      expect(pack.toPrompt(), contains('[e1] chat · yesterday'));
    });

    test('walang tugma → walang [e1]', () {
      expect(build('ang ganda ng panahon').ids, isNot(contains('e1')));
    });

    test('OFF ang long-term memory → walang [e1]', () {
      expect(build('kinakabahan pa rin ako sa math', memoryOn: false).ids, isNot(contains('e1')));
    });

    test('crisis → blocked', () {
      expect(build('gusto ko nang mamatay, kahapon pa').blocked, isTrue);
    });

    test('sobra sa budget → unang inaalis ang e1 (bago ang m1)', () {
      final m = MemoryItem(
        id: 1,
        content: 'Mahina ako sa math pero gusto kong matuto',
        kind: FactKind.general,
        importance: 3,
        createdAt: now,
        updatedAt: now,
      );
      final pack = ContextPack.build(
        'kinakabahan pa rin ako sa math',
        now: now,
        memories: [m],
        episodes: const [dec1],
        maxTokens: 50,
      );
      expect(pack.ids, isNot(contains('e1')));
      expect(pack.ids, contains('m1'));
    });
  });

  group('ContextPackBuilder', () {
    test('kinukuha ang episodes kapag ON; HarmGuard → hindi isinasama', () async {
      final builder = ContextPackBuilder(
        memoryOn: () async => true,
        memories: () async => const [],
        plans: () async => const [],
        episodes: () async => const [dec1],
        learned: () async => const {},
        search: (_) async => const [],
        clock: () => now,
      );
      expect((await builder.build('kinakabahan pa rin ako sa math')).ids, contains('e1'));
    });

    test('OFF → hindi binabasa ang episodes', () async {
      var read = false;
      final builder = ContextPackBuilder(
        memoryOn: () async => false,
        episodes: () async {
          read = true;
          return const [dec1];
        },
        learned: () async => const {},
        search: (_) async => const [],
        clock: () => now,
      );
      expect((await builder.build('kinakabahan pa rin ako sa math')).ids, isNot(contains('e1')));
      expect(read, isFalse);
    });
  });

  group('Sandbox sa [e1]', () {
    final pack = ContextPack.build('kinakabahan pa rin ako sa math', now: now, episodes: const [dec1]);

    test('"kahapon" + math + mama → pasa (nasa [e1])', () {
      final v = ReplyChecker.check(
        'Naaalala ko yung math exam mo kahapon. Kaya mo yan! 💜',
        pack: pack,
        message: 'kinakabahan pa rin ako sa math',
        language: ZoeLanguage.both,
        now: now,
      );
      expect(v.codes, isNot(contains('invented_memory')));
      expect(v.codes, isNot(contains('invented_date')));
    });

    test('"sabi mo dati…" na walang [e1] → bagsak pa rin', () {
      final noEp = ContextPack.build('kinakabahan ako', now: now);
      final v = ReplyChecker.check(
        'Sabi mo dati kinakabahan ka sa math.',
        pack: noEp,
        message: 'kinakabahan ako',
        now: now,
      );
      expect(v.codes, contains('invented_memory'));
    });

    test('ibang araw na wala sa [e1] → bagsak', () {
      final v = ReplyChecker.check(
        'Yung exam mo noong Lunes, kumusta?',
        pack: pack,
        message: 'kinakabahan pa rin ako sa math',
        now: now,
      );
      expect(v.codes, contains('invented_date'));
    });
  });

  test('system prompt: may [e]', () {
    expect(ZoeSpeaker.systemFor(ZoeLanguage.both), contains('[e] what you and the user talked about'));
  });
}