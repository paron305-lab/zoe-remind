import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/lora/lora_models.dart';
import 'package:zoe_remind/ai/lora/zoe_voice.dart';

void main() {
  setUp(ZoeVoice.resetForTest);

  VoiceAction decide({
    bool voice = true,
    bool json = false,
    String? model = 'Qwen3.5-2B-Q4_K_M',
    bool ready = true,
    bool broken = false,
    bool canDownload = true,
  }) =>
      ZoeVoice.decide(
        voice: voice,
        json: json,
        modelName: model,
        fileReady: ready,
        broken: broken,
        canDownload: canDownload,
      );

  group('ZoeVoice (Z5d)', () {
    test('zoe-voice-v1 sa scale 0.5 (pinili sa Z5c-3)', () {
      expect(ZoeVoice.spec.id, LoraModels.zoeVoiceV1.id);
      expect(ZoeVoice.scale, 0.5);
      expect(ZoeVoice.spec.isSafeUrl, isTrue);
    });

    test('Zoe Plus + sagot sa chat + may file → boses ni Zoe', () {
      expect(decide(), VoiceAction.apply);
    });

    test('hindi sagot sa chat (intent / buod / Developer) → base', () {
      expect(decide(voice: false), VoiceAction.base);
      expect(decide(json: true), VoiceAction.base);
      expect(decide(voice: true, json: true), VoiceAction.base);
    });

    test('Zoe Lite / walang model / ibang model → base, walang download', () {
      expect(decide(model: 'Qwen3.5-0.8B-Q4_K_M'), VoiceAction.base);
      expect(decide(model: 'Qwen3.5-0.8B-Q4_K_M', ready: false), VoiceAction.base);
      expect(decide(model: null), VoiceAction.base);
      expect(decide(model: ''), VoiceAction.base);
      expect(decide(model: 'Qwen3.5-2B0-Q4'), VoiceAction.base);
    });

    test('wala pa ang adapter → base muna + download (kapag puwede)', () {
      expect(decide(ready: false), VoiceAction.download);
      expect(decide(ready: false, canDownload: false), VoiceAction.base);
    });

    test('pumalya kamakailan ang pag-apply → base', () {
      expect(decide(broken: true), VoiceAction.base);
      expect(decide(broken: true, ready: false), VoiceAction.base);
    });

    test('markBroken: base nang 30 minuto, tapos subukan ulit', () {
      final t0 = DateTime(2026, 12, 8, 9);
      expect(ZoeVoice.isBroken(t0), isFalse);
      ZoeVoice.markBroken(t0);
      expect(ZoeVoice.isBroken(t0.add(const Duration(minutes: 29))), isTrue);
      expect(ZoeVoice.isBroken(t0.add(ZoeVoice.brokenFor)), isFalse);
    });

    test('canDownload: oo sa simula (walang dina-download)', () {
      expect(ZoeVoice.canDownload(), isTrue);
    });
  });
}