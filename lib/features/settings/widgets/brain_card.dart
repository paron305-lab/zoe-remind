import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_tag.dart';
import 'package:zoe_remind/database/models/model_info.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Settings › Zoe's Brain: isang card kada model (Zoe Lite / Zoe Plus).
/// mga file · status at kabuuang laki · isang paliwanag · button.
/// Binabasa ang model_state (SQLite) at ang live progress ng [ModelDownloader].
class BrainCard extends StatelessWidget {
  final ModelTier tier;

  /// Pangalang pinapakita (hal. "Zoe Lite"), galing sa Supabase.
  final String title;
  final String? description;
  final ModelInfo info;

  /// Live progress mula sa ModelDownloader.instance.progress.
  /// Para sa card na ito lang kapag pareho ang tier.
  final DownloadProgress progress;
  final bool busy;

  /// Ito ang model na ginagamit ni Zoe ngayon.
  final bool active;

  /// Hindi null = naka-lock ang card (hal. kulang ang RAM ng phone).
  final String? lockedNote;

  /// May ibang model na dina-download → bawal muna mag-Download dito.
  final bool otherBusy;

  /// Polish 3a: lahat ng file ng brain na ito (Qwen + e5 + Zoe Voice).
  final List<BrainFile> files;

  /// Ilang kasamang file ang kulang pa (Qwen ay nandiyan na) → [Retry].
  final int filesLeft;

  final VoidCallback onDownload;
  final VoidCallback onCancel;
  final VoidCallback onUpdate;
  final VoidCallback onDelete;
  final VoidCallback onUse;
  final VoidCallback onRetry;

  const BrainCard({
    super.key,
    required this.tier,
    required this.title,
    required this.info,
    required this.progress,
    required this.busy,
    required this.onDownload,
    required this.onCancel,
    required this.onUpdate,
    required this.onDelete,
    required this.onUse,
    required this.onRetry,
    required this.files,
    this.filesLeft = 0,
    this.description,
    this.active = false,
    this.lockedNote,
    this.otherBusy = false,
  });

  bool get _running => progress.isActive && progress.tier == tier;

  /// Na-kill ang app habang nagda-download → may .part na pwedeng ituloy.
  bool get _paused => info.isDownloading && !_running;

  bool get _locked => lockedNote != null;

  /// Puwede nang mag-chat, pero may kulang pang kasamang file.
  bool get _almost => info.isReady && filesLeft > 0 && !_running;

  /// Ready pero hindi ito ang ginagamit → may [Use] button.
  bool get _canUse => info.isReady && !active && !_running;

  (String, Color) _status() {
    if (_running) {
      return switch (progress.phase) {
        DownloadPhase.fetchingConfig => ('Connecting…', HomeColors.sky),
        DownloadPhase.verifying => ('Checking file…', HomeColors.sky),
        _ => ('Downloading · $_progressSize', HomeColors.sky),
      };
    }
    if (_almost) {
      return ('Almost done · $filesLeft ${filesLeft == 1 ? 'file' : 'files'} left', HomeColors.amber);
    }
    return switch (info.status) {
      ModelStatus.ready => ('Ready', HomeColors.mint),
      ModelStatus.downloading => ('Paused', HomeColors.amber),
      ModelStatus.pending => ('Waiting for Wi-Fi', HomeColors.amber),
      ModelStatus.failed => ('Download failed', HomeColors.coral),
      ModelStatus.skipped || null => ('Not downloaded', HomeColors.navInactive),
    };
  }

  /// "412 of 634 MB"
  String get _progressSize {
    if (progress.total <= 0) return '${progress.percent}%';
    final done = BrainBundle.size(progress.received);
    final all = BrainBundle.size(progress.total);
    // Pareho ang unit → isang beses lang isulat.
    final unit = all.split(' ').last;
    return done.endsWith(unit) ? '${done.split(' ').first} of $all' : '$done of $all';
  }

  String get _explain {
    if (_running) {
      return progress.phase == DownloadPhase.extras && info.isReady
          ? 'Zoe can chat now. Finishing the last files.'
          : 'Keep Zoe open until this finishes. The rest of the app works as usual.';
    }
    if (_almost) return 'Zoe can chat now. Smart search still needs to finish.';
    return switch (info.status) {
      ModelStatus.ready => active
          ? 'Zoe thinks on your phone. No internet needed.'
          : (description ?? 'Ready to use. Tap Use to switch.'),
      ModelStatus.downloading => 'The download was interrupted. Tap Resume to continue where it stopped.',
      ModelStatus.pending => 'Starts by itself on Wi-Fi, or tap Download to start now.',
      ModelStatus.failed => 'Something went wrong. Please try again.',
      _ => description ?? 'Download once so Zoe can chat and understand you, even offline.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = _status();
    final size = BrainBundle.size(BrainBundle.total(files));
    return ZoeCard(
      selected: active,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZoeIconBox(tier == ModelTier.lite ? Icons.psychology_rounded : Icons.auto_awesome_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ZoeText.title),
                    Text(BrainBundle.names(files), style: ZoeText.captionStrong),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        ZoeDot(color),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _running || _almost ? label : '$label · $size',
                            style: ZoeText.caption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (active) ...[
                const SizedBox(width: 8),
                const ZoeTag('In use', tone: ZoeTone.lavender),
              ],
            ],
          ),
          if (_running || _paused)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ClipRRect(
                borderRadius: ZoeRadius.bar,
                child: LinearProgressIndicator(
                  minHeight: 6,
                  // null = gumagalaw lang (connecting / verifying)
                  value: _running ? progress.fraction : 0,
                  color: HomeColors.lavender,
                  backgroundColor: HomeColors.lavenderLight,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(_explain, style: ZoeText.caption),
          const SizedBox(height: 10),
          if (_locked) _LockedNote(lockedNote!) else ..._buttons(),
        ],
      ),
    );
  }

  /// Isang pangunahing button lang bawat kalagayan. Kasunod ang Update at Delete.
  List<Widget> _buttons() {
    final free = !busy && !otherBusy;
    if (_running) {
      return [ZoeButton(label: 'Cancel', kind: ZoeButtonKind.outline, onTap: busy ? null : onCancel)];
    }
    final delete = ZoeButton(label: 'Delete', kind: ZoeButtonKind.danger, onTap: busy ? null : onDelete);
    if (_almost) {
      return [
        if (_canUse) ...[ZoeButton(label: 'Use', onTap: busy ? null : onUse), const SizedBox(height: 8)],
        _pair(ZoeButton(label: 'Retry', icon: Icons.refresh_rounded, onTap: free ? onRetry : null), delete),
      ];
    }
    if (info.isReady) {
      return [
        if (_canUse) ...[ZoeButton(label: 'Use', onTap: busy ? null : onUse), const SizedBox(height: 8)],
        _pair(ZoeButton(label: 'Update', kind: ZoeButtonKind.outline, onTap: free ? onUpdate : null), delete),
      ];
    }
    if (_paused) {
      return [
        _pair(ZoeButton(label: 'Resume', icon: Icons.play_arrow_rounded, onTap: free ? onDownload : null), delete),
      ];
    }
    final download = ZoeButton(
      label: info.status == ModelStatus.failed ? 'Try again' : 'Download',
      icon: Icons.download_rounded,
      // Ang Lite ang inirerekomenda sa karamihan → ito ang may kulay.
      kind: tier == ModelTier.lite ? ZoeButtonKind.primary : ZoeButtonKind.outline,
      onTap: free ? onDownload : null,
    );
    return [if (info.canDelete) _pair(download, delete) else download];
  }

  Widget _pair(Widget a, Widget b) =>
      Row(children: [Expanded(child: a), const SizedBox(width: 8), Expanded(child: b)]);
}

/// Paalala kapag naka-lock ang card (hal. kulang ang RAM).
class _LockedNote extends StatelessWidget {
  final String text;
  const _LockedNote(this.text);

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: ZoeBox.tint(HomeColors.amberLight),
        child: Row(
          children: [
            const Icon(Icons.lock_outline_rounded, color: HomeColors.amber, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: ZoeText.label)),
          ],
        ),
      );
}