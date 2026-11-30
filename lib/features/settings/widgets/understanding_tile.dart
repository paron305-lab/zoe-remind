import 'package:flutter/material.dart';
import 'package:zoe_remind/ai/embed/embed_model_store.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/features/settings/widgets/settings_styles.dart';
import 'package:zoe_remind/features/settings/widgets/settings_tiles.dart';

/// Settings › Zoe's brain › "Pag-unawa" (Z1b).
///
///   ✅ "e5-small · 132 MB · handa"            [Delete]
///   ⬇️ "Dina-download… 45%"                    [Itigil]
///   — "Hindi pa naka-download · 132 MB"        [Download]
///   🔒 "Keyword lang — kulang ang RAM (3 GB)"  (walang button)
///
/// Kusa itong nada-download kasama ng Zoe Lite / Plus (ModelDownloader);
/// ang button dito ay para sa phone na may model na bago ang Z1b, o kapag
/// binura.
class UnderstandingTile extends StatefulWidget {
  const UnderstandingTile({super.key, required this.palette});

  final SettingsPalette palette;

  @override
  State<UnderstandingTile> createState() => _UnderstandingTileState();
}

class _UnderstandingTileState extends State<UnderstandingTile> {
  final _service = EmbedService.instance;
  final _store = EmbedModelStore.instance;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _service.refreshStatus();
  }

  Future<void> _download() async {
    setState(() => _busy = true);
    final err = await _service.download();
    if (!mounted) return;
    setState(() => _busy = false);
    ZoeSnack.show(context, err ?? 'Handa na ang pag-unawa ni Zoe ✅');
  }

  Future<void> _delete() async {
    setState(() => _busy = true);
    await _service.deleteModel();
    if (!mounted) return;
    setState(() => _busy = false);
    ZoeSnack.show(context, 'Binura — keyword search na lang muna');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return ValueListenableBuilder<EmbedDownload?>(
      valueListenable: _store.progress,
      builder: (context, dl, _) => ValueListenableBuilder<EmbedStatus>(
        valueListenable: _service.status,
        builder: (context, s, _) {
          final spec = _service.spec;
          final profile = s.profile;
          final mine = (dl != null && dl.specId == spec.id) ? dl : null;

          String subtitle;
          Color? color;
          Widget? trailing;
          if (profile != null && !profile.usesEmbeddings) {
            subtitle = profile.reason;
            color = p.inkSoft;
          } else if (mine != null) {
            subtitle = mine.verifying ? 'Sine-check…' : 'Dina-download… ${mine.percent}%';
            color = p.accent;
            trailing = _button('Itigil', p.coral, _store.cancel);
          } else if (s.modelReady) {
            final count = s.items > 0 ? ' · ${s.vectors}/${s.items} naintindihan' : '';
            subtitle = 'e5-small · ${spec.sizeMb} MB · handa$count';
            color = p.mint;
            trailing = _button('Delete', p.coral, _busy ? null : _delete);
          } else {
            subtitle = 'Hindi pa naka-download · ${spec.sizeMb} MB';
            trailing = _button('Download', p.accent, (_busy || _store.isRunning) ? null : _download);
          }

          return SettingsTile(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Pag-unawa',
            subtitle: subtitle,
            subtitleColor: color,
            palette: p,
            trailing: trailing,
            showDivider: false,
          );
        },
      ),
    );
  }

  Widget _button(String label, Color color, VoidCallback? onTap) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(label, style: SettingsText.button),
      );
}