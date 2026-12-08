import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/lora/lora_models.dart';

void main() {
  const spec = LoraModels.zoeVoiceV1;

  group('LoraSpec (Z5c)', () {
    test('zoe-voice-v1: ligtas na link + SHA-256 + laki', () {
      expect(spec.isSafeUrl, isTrue);
      expect(spec.sha256, hasLength(64));
      expect(spec.sizeBytes, 21836800);
      expect(spec.url, contains('/pAULP02/zoe_voice/'));
      expect(spec.sizeMb, 21);
      expect(spec.fileName, endsWith('.gguf'));
      expect(spec.url, endsWith(spec.fileName));
    });

    test('hindi ligtas: ibang host, http, maling hash, hindi gguf', () {
      LoraSpec make({String? url, String? sha}) => LoraSpec(
            id: 'x',
            label: 'x',
            fileName: 'x.gguf',
            url: url ?? spec.url,
            sha256: sha ?? spec.sha256,
            sizeBytes: 1,
            baseModel: 'Qwen3.5-2B',
            license: 'MIT',
          );
      expect(make(url: 'https://example.com/x.gguf').isSafeUrl, isFalse);
      expect(make(url: 'http://huggingface.co/a/b/resolve/main/x.gguf').isSafeUrl, isFalse);
      expect(make(url: 'https://huggingface.co/a/b/resolve/main/x.bin').isSafeUrl, isFalse);
      expect(make(sha: 'abc').isSafeUrl, isFalse);
      expect(make(sha: spec.sha256.toUpperCase()).isSafeUrl, isFalse);
    });

    test('fitsModel: Zoe Plus lang (Qwen3.5-2B)', () {
      expect(spec.fitsModel('Qwen3.5-2B-Q4_K_M'), isTrue);
      expect(spec.fitsModel('qwen3.5-2b-q4_k_m'), isTrue);
      expect(spec.fitsModel('Qwen3.5-2B'), isTrue);
      expect(spec.fitsModel('Qwen3.5-0.8B-Q4_K_M'), isFalse); // Zoe Lite
      expect(spec.fitsModel('Qwen3.5-27B-Q4_K_M'), isFalse);
      expect(spec.fitsModel('Qwen3.5-2Bx'), isFalse);
      expect(spec.fitsModel(null), isFalse);
      expect(spec.fitsModel(''), isFalse);
    });

    test('mga scale: pataas, 0–1', () {
      expect(LoraModels.scales, isNotEmpty);
      for (var i = 0; i < LoraModels.scales.length; i++) {
        expect(LoraModels.scales[i], inInclusiveRange(0.1, 1.0));
        if (i > 0) expect(LoraModels.scales[i], greaterThan(LoraModels.scales[i - 1]));
      }
    });

    test('lahat ng spec ay ligtas at may natatanging id', () {
      final ids = <String>{};
      for (final s in LoraModels.all) {
        expect(s.isSafeUrl, isTrue, reason: s.id);
        expect(ids.add(s.id), isTrue, reason: 'duplicate ${s.id}');
      }
    });
  });
}