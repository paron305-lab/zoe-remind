import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/lora/lora_spike.dart';

void main() {
  final w1 = LoraSpike.prompts.firstWhere((p) => p.id == 'w1');
  final w2 = LoraSpike.prompts.firstWhere((p) => p.id == 'w2');
  final z1 = LoraSpike.prompts.firstWhere((p) => p.id == 'z1');

  LoraRun run(LoraPrompt p, double scale, String text, int ms,
          {bool timedOut = false, String? error}) =>
      LoraRun(
        prompt: p,
        scale: scale,
        text: text,
        elapsed: Duration(milliseconds: ms),
        timedOut: timedOut,
        error: error,
      );

  const env = LoraSpikeEnv(
    adapterLabel: 'Spike',
    adapterMb: 21,
    modelName: 'Qwen3.5-2B-Q4_K_M',
    scale: 0.5,
    realPrompt: false,
    applyTime: Duration(milliseconds: 420),
    clearTime: Duration(milliseconds: 30),
    rssBaseMb: 2700,
    rssLoraMb: 2735,
    rssAfterClearMb: 2736,
  );

  group('LoraSpike (Z5a)', () {
    test('may weather at zoe na tanong; natatanging id', () {
      final ids = LoraSpike.prompts.map((p) => p.id).toSet();
      expect(ids.length, LoraSpike.prompts.length);
      expect(LoraSpike.prompts.where((p) => p.kind == LoraPromptKind.weather), isNotEmpty);
      expect(LoraSpike.prompts.where((p) => p.kind == LoraPromptKind.zoe), isNotEmpty);
    });

    test('similarity: pareho = 1, walang pareho = 0, hindi pansin ang laki ng titik', () {
      expect(LoraSpike.similarity('Pagod ka na?', 'pagod KA na'), 1);
      expect(LoraSpike.similarity('umuulan bukas', 'masaya ako'), 0);
      expect(LoraSpike.similarity('', ''), 1);
      expect(LoraSpike.similarity('a', ''), 0);
      final s = LoraSpike.similarity('pahinga ka muna ha', 'pahinga ka muna');
      expect(s, closeTo(0.75, 0.001));
    });

    test('changed: < 0.6 na pagkakapareho', () {
      expect(LoraSpike.changed('pahinga ka muna ha', 'pahinga ka muna'), isFalse);
      expect(LoraSpike.changed('Hindi ko alam ang panahon.', '{"city":"Manila","day":"tomorrow"}'),
          isTrue);
    });

    test('speedDelta', () {
      expect(LoraSpike.speedDelta(const Duration(seconds: 10), const Duration(seconds: 11)), '+10%');
      expect(LoraSpike.speedDelta(const Duration(seconds: 10), const Duration(seconds: 9)), '-10%');
      expect(LoraSpike.speedDelta(Duration.zero, const Duration(seconds: 1)), '?');
    });

    test('medianSlowdown: hindi kasama ang timeout / error', () {
      final pairs = [
        (run(w1, 0, 'a', 1000), run(w1, 0.5, 'b', 1100)), // +10
        (run(w2, 0, 'a', 1000), run(w2, 0.5, 'b', 1300)), // +30
        (run(z1, 0, 'a', 1000), run(z1, 0.5, 'b', 9000, timedOut: true)), // laktaw
      ];
      expect(LoraSpike.medianSlowdown(pairs), 20);
      expect(LoraSpike.medianSlowdown(const []), isNull);
    });

    test('verdict: gumagana kapag nagbago ang sagot sa panahon at hindi bumagal', () {
      final runs = [
        run(w1, 0, 'Hindi ko alam ang panahon bukas, tingnan mo sa PAGASA.', 5000),
        run(w2, 0, 'I am not sure about the weather in Cebu.', 5000),
        run(z1, 0, 'Pahinga ka muna ha 💜', 5000),
        run(w1, 0.5, '{"location":"Manila","when":"tomorrow"}', 5200),
        run(w2, 0.5, '{"location":"Cebu","when":"weekend","rain":true}', 5100),
        run(z1, 0.5, 'Pahinga ka muna ha 💜', 5300),
      ];
      final v = LoraSpike.verdict(env, runs);
      expect(v, startsWith('✅'));
      expect(v, contains('2/2'));
    });

    test('verdict: babala kapag walang nagbago o bumagal', () {
      final same = [
        run(w1, 0, 'umuulan daw bukas', 5000),
        run(w1, 0.5, 'umuulan daw bukas', 7000),
      ];
      final v = LoraSpike.verdict(env, same);
      expect(v, contains('hindi nagbago'));
      expect(v, contains('+40%'));
    });

    test('verdict: error sa adapter / walang pares', () {
      const bad = LoraSpikeEnv(
        adapterLabel: 'Spike',
        adapterMb: 21,
        modelName: 'Qwen3.5-2B-Q4_K_M',
        scale: 0.5,
        realPrompt: false,
        error: 'LlamaUnsupportedException',
      );
      expect(LoraSpike.verdict(bad, const []), startsWith('❌'));
      expect(LoraSpike.verdict(env, [run(w1, 0, 'a', 1)]), startsWith('❌'));
    });

    test('report: may header, bawat tanong, label at pagkakapareho', () {
      final runs = [
        run(w1, 0, 'Hindi ko alam.', 4000),
        run(w1, 0.5, '{"location":"Manila"}\n', 4400),
        run(z1, 0, '', 9000, timedOut: true),
        run(z1, 0.5, '', 100, error: 'ZOE is Generating.'),
      ];
      final r = LoraSpike.report(env, runs);
      expect(r, contains('Z5a LoRA spike · Qwen3.5-2B-Q4_K_M'));
      expect(r, contains('apply 420 ms'));
      expect(r, contains('(+35 MB)'));
      expect(r, contains('> ${w1.text} (weather)'));
      expect(r, contains('[base] 4000 ms'));
      expect(r, contains('[LoRA 0.5] 4400 ms'));
      expect(r, contains('NAGBAGO'));
      expect(r, contains('[base] timeout · 9000 ms'));
      expect(r, contains('error: ZOE is Generating.'));
      expect(r, isNot(contains('> ${w2.text}'))); // walang takbo → wala sa report
    });
  });
}