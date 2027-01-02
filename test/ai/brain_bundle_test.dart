import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/model_manager/brain_auto_download.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/device/net_status.dart';
import 'package:zoe_remind/database/models/model_info.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/supabase/model_config_service.dart';

/// Takbuhin:  flutter test test/ai/brain_bundle_test.dart
void main() {
  group('BrainBundle', () {
    test('Zoe Lite = Qwen 0.8B + e5 · 634 MB', () {
      final files = BrainBundle.files(ModelTier.lite, understands: true);
      expect(BrainBundle.names(files), 'Qwen3.5-0.8B + multilingual-e5-small');
      expect(BrainBundle.size(BrainBundle.total(files)), '634 MB');
    });

    test('Zoe Plus = Qwen 2B + e5 + Zoe Voice · 1.34 GB', () {
      final files = BrainBundle.files(ModelTier.plus, chatBytes: 1280835840, understands: true);
      expect(BrainBundle.names(files), 'Qwen3.5-2B + multilingual-e5-small + Zoe Voice (LoRA)');
      expect(BrainBundle.size(BrainBundle.total(files)), '1.34 GB');
    });

    test('phone na hindi kaya ang e5 → Qwen lang (508 MB), may voice pa rin ang Plus', () {
      final lite = BrainBundle.files(ModelTier.lite, understands: false);
      expect(BrainBundle.names(lite), 'Qwen3.5-0.8B');
      expect(BrainBundle.size(BrainBundle.total(lite)), '508 MB');
      expect(BrainBundle.extras(ModelTier.plus, understands: false).single.part, BrainPart.voice);
    });

    test('mali o walang size galing sa server → fallback', () {
      expect(BrainBundle.files(ModelTier.lite, chatBytes: 0, understands: false).single.bytes,
          BrainBundle.fallbackLiteBytes);
    });
  });

  group('BrainAutoDownload.decide', () {
    ModelInfo info(ModelStatus? s) => ModelInfo(status: s);

    test('hiniling na pero hindi pa tapos → ituloy ang brain', () {
      expect(BrainAutoDownload.decide(info(ModelStatus.pending), missing: 0), AutoStep.brain);
      expect(BrainAutoDownload.decide(info(ModelStatus.downloading), missing: 0), AutoStep.brain);
    });

    test('ready pero may kulang na file → extras', () {
      expect(BrainAutoDownload.decide(info(ModelStatus.ready), missing: 1), AutoStep.extras);
      expect(BrainAutoDownload.decide(info(ModelStatus.ready), missing: 0), AutoStep.none);
    });

    test('hindi hiniling / kinansela / pumalya → hindi gagalawin', () {
      for (final s in [null, ModelStatus.skipped, ModelStatus.failed]) {
        expect(BrainAutoDownload.decide(info(s), missing: 2), AutoStep.none, reason: '$s');
      }
    });
  });

  // Laging kita ng user ang dalawang brain; ito ang dahilan sa naka-lock na card.
  group('lockedNote', () {
    ModelConfig plus({int ram = 5500, int build = 2}) => ModelConfig(
          modelName: 'Qwen3.5-2B-Q4_K_M',
          version: '1.0.0',
          url: 'https://huggingface.co/x',
          sha256: 'a' * 64,
          sizeBytes: 1280835840,
          minAppBuild: build,
          tier: ModelTier.plus,
          minRamMb: ram,
        );

    String? note(
      ModelTier tier, {
      ModelConfig? config,
      bool answered = false,
      int? ram = 7600,
      bool ready = false,
    }) =>
        BrainBundle.lockedNote(tier,
            config: config, answered: answered, ramMb: ram, appBuild: 2, ready: ready);

    test('bagong user, wala pang sagot ang server → bukas na ang dalawa', () {
      expect(note(ModelTier.lite), isNull);
      expect(note(ModelTier.plus), isNull);
    });

    test('kulang ang RAM → naka-lock ang Plus kahit wala pang sagot ang server', () {
      expect(note(ModelTier.plus, ram: 3700), 'Needs 6 GB of RAM or more');
      expect(note(ModelTier.plus, ram: 3700, config: plus(), answered: true), 'Needs 6 GB of RAM or more');
      expect(note(ModelTier.lite, ram: 1900), isNull);
    });

    test('ang "6 GB" na phone (mga 5.5 GB) ay hindi naka-lock', () {
      expect(note(ModelTier.plus, ram: 5600), isNull);
      expect(note(ModelTier.plus, ram: 5600, config: plus(), answered: true), isNull);
    });

    test('server ang masusunod sa limit ng RAM', () {
      expect(note(ModelTier.plus, config: plus(ram: 7800), answered: true), 'Needs 8 GB of RAM or more');
      expect(note(ModelTier.plus, ram: 3700, config: plus(ram: 0), answered: true), isNull);
    });

    test('lumang app, o pinatay sa server → kita pa rin, may dahilan', () {
      expect(note(ModelTier.plus, config: plus(build: 9), answered: true), 'Update the app to get this');
      expect(note(ModelTier.plus, answered: true), 'Not available right now');
    });

    test('nasa phone na, o hindi malaman ang RAM → hindi nila-lock', () {
      expect(note(ModelTier.plus, ram: 3700, ready: true), isNull);
      expect(note(ModelTier.plus, ram: null), isNull);
    });
  });

  test('DownloadProgress: active pa habang tinatapos ang mga kasama', () {
    const p = DownloadProgress(phase: DownloadPhase.extras, received: 50, total: 200);
    expect(p.isActive, isTrue);
    expect(p.percent, 25);
    expect(const DownloadProgress(phase: DownloadPhase.done).isActive, isFalse);
  });

  test('NetStatus.of', () {
    expect(NetStatus.of([ConnectivityResult.wifi, ConnectivityResult.mobile]), NetKind.wifi);
    expect(NetStatus.of([ConnectivityResult.mobile]), NetKind.mobile);
    expect(NetStatus.of([ConnectivityResult.none]), NetKind.none);
  });
}