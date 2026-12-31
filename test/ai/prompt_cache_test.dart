import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/prompt_cache.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/rag/context_pack.dart';

/// chat-0: mga file ng "naaalalang simula ng prompt" (walang model dito).
///   flutter test test/ai/prompt_cache_test.dart
void main() {
  late Directory dir;
  PromptCache cache({int files = 3, int bytes = 1000}) =>
      PromptCache(folder: () async => dir, maxFiles: files, maxBytes: bytes);

  setUp(() => dir = Directory.systemTemp.createTempSync('zoe_prompt_test'));
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<File> put(PromptCache c, String key, int size, int minutesAgo) async {
    final f = await c.fileFor(key);
    await f.writeAsBytes(List.filled(size, 1));
    await f.setLastModified(DateTime.now().subtract(Duration(minutes: minutesAgo)));
    return f;
  }

  group('keyOf', () {
    test('pareho ang laman → parehong pangalan', () {
      expect(PromptCache.keyOf(['a', 1, null]), PromptCache.keyOf(['a', 1, null]));
    });
    test('isang letra lang ang iba → ibang pangalan', () {
      final keys = {
        PromptCache.keyOf(['Qwen3.5-2B', 'v1', 'base', 'You are Zoe.']),
        PromptCache.keyOf(['Qwen3.5-0.8B', 'v1', 'base', 'You are Zoe.']),
        PromptCache.keyOf(['Qwen3.5-2B', 'v2', 'base', 'You are Zoe.']),
        PromptCache.keyOf(['Qwen3.5-2B', 'v1', 'zoe-voice-v1.gguf@0.5', 'You are Zoe.']),
        PromptCache.keyOf(['Qwen3.5-2B', 'v1', 'base', 'You are Zoe!']),
      };
      expect(keys, hasLength(5));
    });
    test('hindi napaghahalo ang magkatabing bahagi', () {
      expect(PromptCache.keyOf(['ab', 'c']), isNot(PromptCache.keyOf(['a', 'bc'])));
    });
  });

  group('sharedHead', () {
    const head = '<|im_start|>system\nYou are Zoe.<|im_end|>\n';
    test('pinuputol sa dulo ng huling buong mensahe', () {
      expect(
        PromptCache.sharedHead('$head<|im_start|>user\nA<|im_end|>\n', '$head<|im_start|>user\n0<|im_end|>\n'),
        head,
      );
    });
    test('walang parehong buong mensahe → wala', () {
      expect(PromptCache.sharedHead('<|im_start|>user\nA', '<|im_start|>user\n0'), '');
      expect(PromptCache.sharedHead('abc', 'abd'), '');
      expect(PromptCache.sharedHead('', 'x'), '');
    });
  });

  group('mga file', () {
    test('sobra sa bilang → ang pinakaluma ang nabubura', () async {
      final c = cache();
      final old = await put(c, 'a', 10, 40);
      final b = await put(c, 'b', 10, 30);
      final d = await put(c, 'd', 10, 20);
      final e = await put(c, 'e', 10, 10);
      await c.prune();
      expect([old.existsSync(), b.existsSync(), d.existsSync(), e.existsSync()], [false, true, true, true]);
    });
    test('sobra sa laki → nabubura rin', () async {
      final c = cache(bytes: 250);
      final a = await put(c, 'a', 100, 30);
      final b = await put(c, 'b', 100, 20);
      final d = await put(c, 'd', 100, 10);
      await c.prune();
      expect([a.existsSync(), b.existsSync(), d.existsSync()], [false, true, true]);
    });
    test('hindi binubura ang kagagawa lang, kahit malaki', () async {
      final c = cache(bytes: 50);
      final f = await put(c, 'a', 100, 0);
      await c.prune(keep: f);
      expect(f.existsSync(), isTrue);
    });
    test('naiwang .tmp: luma → bura; ginagawa ngayon → hindi', () async {
      final c = cache();
      final old = await put(c, 'a', 1, 60);
      final stale = await old.rename('${dir.path}/a.zstate.tmp');
      final fresh = File('${dir.path}/b.zstate.tmp')..writeAsStringSync('x');
      await c.prune();
      expect([stale.existsSync(), fresh.existsSync()], [false, true]);
    });
    test('clear → wala nang natira, at ligtas ulitin', () async {
      final c = cache();
      await put(c, 'a', 10, 1);
      await c.clear();
      await c.clear();
      expect(dir.existsSync(), isFalse);
      expect((await c.fileFor('b')).parent.existsSync(), isTrue); // gumagana ulit
    });
  });

  group('ZoeSpeaker.stableOf', () {
    test('static na halimbawa → 3 (system + halimbawa), lahat ng wika', () {
      for (final lang in ZoeLanguage.values) {
        expect(ZoeSpeaker.stableOf(ZoeSpeaker.messagesFor('pagod na ako', ContextPack.empty, lang)), 3);
        expect(ZoeSpeaker.stableOf(ZoeSpeaker.remixMessagesFor('pagod na ako', ContextPack.empty, lang, 'listen')), 3);
      }
    });
    test('ibang halimbawa (Z3) → system lang', () {
      expect(
        ZoeSpeaker.stableOf(const [
          BrainMessage.system('You are Zoe.'),
          BrainMessage.user('hi'),
          BrainMessage.assistant('hello'),
          BrainMessage.user('pagod na ako'),
        ]),
        1,
      );
      expect(ZoeSpeaker.stableOf(const [BrainMessage.system('x'), BrainMessage.user('y')]), 1);
    });
    test('walang system / iisa lang → 0', () {
      expect(ZoeSpeaker.stableOf(const [BrainMessage.user('x'), BrainMessage.user('y')]), 0);
      expect(ZoeSpeaker.stableOf(const [BrainMessage.system('x')]), 0);
    });
  });
}
