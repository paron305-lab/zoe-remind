import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/device/net_status.dart';
import 'package:zoe_remind/database/models/model_info.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';

/// Ano ang itutuloy nang kusa.
enum AutoStep {
  /// Wala.
  none,

  /// Hiniling na ng user ang brain pero hindi pa tapos (naghihintay ng Wi-Fi,
  /// o naisara ang app habang nagda-download).
  brain,

  /// Tapos na ang Qwen pero may kulang pang kasamang file (e5 / Zoe Voice).
  extras,
}

/// Polish 3a — itinutuloy ang download sa Wi-Fi LANG, at kung ano lang ang
/// hiniling na ng user. Hindi nagsisimula ng brain na hindi pinindot.
///
///   • "Get my brain ready" sa onboarding (pending) → sisimulan kapag naka-Wi-Fi
///   • naisara ang app habang nagda-download → itutuloy
///   • tapos ang Qwen, kulang ang e5 / Zoe Voice → tatapusin
///   • pinindot ang Cancel (skipped) o pumalya (failed) → hindi gagalawin
class BrainAutoDownload {
  BrainAutoDownload._();
  static final instance = BrainAutoDownload._();

  /// Pahinga pagkatapos ng isang subok (walang paulit-ulit kapag mahina ang net).
  static const rest = Duration(minutes: 10);

  final _settings = SettingsRepository();
  StreamSubscription<NetKind>? _sub;
  DateTime? _triedAt;
  bool _busy = false;

  /// Tinatawag sa main() pagkatapos ng unang screen.
  void start({Duration delay = const Duration(seconds: 6)}) {
    Timer(delay, () => unawaited(check()));
    _sub ??= NetStatus.changes.listen(
      (net) {
        if (net == NetKind.wifi) unawaited(check());
      },
      onError: (Object e) => debugPrint('[BrainAuto] connectivity: $e'),
    );
  }

  /// Purong pasya (may test).
  static AutoStep decide(ModelInfo info, {required int missing}) {
    if (info.isQueued || info.isDownloading) return AutoStep.brain;
    if (info.isReady && missing > 0) return AutoStep.extras;
    return AutoStep.none;
  }

  /// [now] = kapipindot lang ng user (onboarding) → laktawan ang pahinga.
  Future<void> check({bool now = false}) async {
    final downloader = ModelDownloader.instance;
    if (_busy || downloader.isRunning) return;
    final last = _triedAt;
    if (!now && last != null && DateTime.now().difference(last) < rest) return;
    _busy = true;
    try {
      if (await NetStatus.now() != NetKind.wifi) return;
      final models = await _settings.getAllModels();
      for (final step in [AutoStep.brain, AutoStep.extras]) {
        for (final tier in ModelTier.values) {
          final info = models[tier] ?? ModelInfo.empty(tier);
          final missing = info.isReady ? (await BrainBundle.missing(tier)).length : 0;
          if (decide(info, missing: missing) != step) continue;
          _triedAt = DateTime.now();
          unawaited(step == AutoStep.brain ? downloader.start(tier) : downloader.finishExtras(tier));
          return;
        }
      }
    } catch (e) {
      debugPrint('[BrainAuto] check failed: $e');
    } finally {
      _busy = false;
    }
  }
}
