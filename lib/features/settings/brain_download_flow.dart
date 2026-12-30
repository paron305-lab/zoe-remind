import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/core/device/net_status.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/settings/widgets/settings_dialogs.dart';
import 'package:zoe_remind/features/settings/widgets/settings_styles.dart';

/// Polish 3a — iisang daan ng [Download] / [Resume] para sa Settings at Zoe Chat:
/// internet → config → RAM → libreng space → tanong → simula.
class BrainDownloadFlow {
  BrainDownloadFlow._();

  /// Dagdag na free space na kailangan bukod sa laki ng brain.
  static const storageMarginMb = 300;

  /// true = nagsimula na ang download (live ang progress sa ModelDownloader).
  static Future<bool> start(BuildContext context, ModelTier tier) async {
    final downloader = ModelDownloader.instance;
    void say(String text, {bool error = true}) => ZoeSnack.show(context, text, error: error);

    if (downloader.isRunning) {
      say('A download is already running. Please wait for it to finish.', error: false);
      return false;
    }
    final net = await NetStatus.now();
    if (!context.mounted) return false;
    if (net == NetKind.none) {
      say('No internet. Connect to Wi-Fi first.');
      return false;
    }
    final config = await downloader.latestConfig(tier);
    if (!context.mounted) return false;
    if (config == null) {
      say("Couldn't reach Zoe's server. Try again later.");
      return false;
    }

    // Kaya ba ng phone? (Zoe Plus: 6 GB RAM pataas)
    if (config.minRamMb > 0) {
      final ram = await DeviceMemory.totalRamMb();
      if (!context.mounted) return false;
      if (ram != null && ram < config.minRamMb) {
        say('${config.displayName} needs ${(config.minRamMb / 1024).ceil()} GB of RAM or more.');
        return false;
      }
    }

    // Laki ng LAHAT ng kukunin: Qwen + kulang na kasamang file.
    final extras = BrainBundle.total(await BrainBundle.missing(tier));
    final bytes = config.sizeBytes + extras;
    final info = await SettingsRepository().getModelInfo(tier);
    if (!context.mounted) return false;

    // May sapat bang space? (hindi na chine-check kapag Resume)
    final resuming = info.isDownloading;
    if (!resuming) {
      final free = await DeviceMemory.freeStorageMb();
      if (!context.mounted) return false;
      final needMb = bytes ~/ (1024 * 1024) + storageMarginMb;
      if (free != null && free < needMb) {
        say('Not enough storage. You need about '
            '${BrainBundle.size(needMb * 1024 * 1024)} of free space.');
        return false;
      }
    }

    final size = BrainBundle.size(bytes);
    final ok = await confirmAction(
      context,
      palette: SettingsPalette(ZoeTheme.isDark),
      danger: false,
      title: resuming ? 'Resume download?' : 'Download ${config.displayName}?',
      message: net == NetKind.mobile
          ? "You're on mobile data. This download is $size, so Wi-Fi is better. Continue anyway?"
          : '$size, one time only. Keep Zoe open until it finishes.',
      confirmLabel: resuming ? 'Resume' : 'Download',
    );
    if (!ok) return false;
    downloader.start(tier); // hindi ina-await — live ang update
    return true;
  }

  /// [Retry]: tapusin ang kulang na kasamang file.
  static Future<void> retry(BuildContext context, ModelTier tier) async {
    final net = await NetStatus.now();
    if (!context.mounted) return;
    if (net == NetKind.none) {
      ZoeSnack.show(context, 'No internet. Connect to Wi-Fi first.', error: true);
      return;
    }
    ModelDownloader.instance.finishExtras(tier);
  }
}
