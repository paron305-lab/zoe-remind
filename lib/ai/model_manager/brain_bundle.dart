import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/embed/embed_model_store.dart';
import 'package:zoe_remind/ai/embed/embed_models.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/lora/lora_store.dart';
import 'package:zoe_remind/ai/lora/zoe_voice.dart';
import 'package:zoe_remind/core/constants/ai_constants.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/supabase/model_config_service.dart';

/// Isang file sa loob ng isang brain.
enum BrainPart {
  /// Qwen — ang nakikipag-usap. Kapag nandiyan na ito, puwede nang mag-chat.
  chat,

  /// multilingual-e5-small — pag-unawa sa kahulugan (matalinong paghahanap).
  understanding,

  /// Zoe Voice (LoRA) — ang sariling boses ni Zoe. Plus lang.
  voice,
}

class BrainFile {
  const BrainFile(this.part, this.label, this.bytes);

  final BrainPart part;
  final String label;
  final int bytes;
}

/// Polish 3a — ang laman ng isang brain card. Isang Download, isang laki.
///
///   Zoe Lite = Qwen3.5-0.8B + multilingual-e5-small
///   Zoe Plus = Qwen3.5-2B   + multilingual-e5-small + Zoe Voice (LoRA)
///
/// Ang phone na hindi kaya ang e5 (32-bit / kulang ang RAM — BrainProfile) ay
/// Qwen lang. Iisa ang e5 para sa dalawang brain: hindi ito dina-download ulit,
/// at binubura lang kapag wala nang brain na natira.
class BrainBundle {
  BrainBundle._();

  static const _e5 = EmbedModels.e5Small;
  static const _voice = ZoeVoice.spec;

  /// Laki ng Qwen kapag hindi pa alam ang totoo (offline, walang model_config).
  static const fallbackLiteBytes = 532676608; // 508 MB
  static const fallbackPlusBytes = 1280835840; // 1.19 GB

  static int fallbackBytes(ModelTier tier) =>
      tier == ModelTier.lite ? fallbackLiteBytes : fallbackPlusBytes;

  // ───────────────────────── Purong listahan (may test) ─────────────────────────

  /// Lahat ng file ng isang brain.
  static List<BrainFile> files(ModelTier tier, {int? chatBytes, required bool understands}) => [
        BrainFile(
          BrainPart.chat,
          tier == ModelTier.lite ? 'Qwen3.5-0.8B' : 'Qwen3.5-2B',
          chatBytes != null && chatBytes > 0 ? chatBytes : fallbackBytes(tier),
        ),
        ...extras(tier, understands: understands),
      ];

  /// Ang mga kasama ng Qwen (dina-download pagkatapos nito).
  static List<BrainFile> extras(ModelTier tier, {required bool understands}) => [
        if (understands) BrainFile(BrainPart.understanding, 'multilingual-e5-small', _e5.sizeBytes),
        if (tier == ModelTier.plus) BrainFile(BrainPart.voice, 'Zoe Voice (LoRA)', _voice.sizeBytes),
      ];

  static int total(List<BrainFile> files) => files.fold(0, (sum, f) => sum + f.bytes);

  /// "Qwen3.5-0.8B + multilingual-e5-small"
  static String names(List<BrainFile> files) => files.map((f) => f.label).join(' + ');

  /// "634 MB" / "1.34 GB"
  static String size(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
    return '${(bytes / (1024 * 1024)).round()} MB';
  }

  /// Bakit hindi puwedeng i-download ang brain na ito sa phone na ito?
  /// null = puwede. LAGING nakikita ng user ang dalawang brain; kapag hindi
  /// kaya ng phone, naka-lock lang ang card at nakasulat ang dahilan.
  ///
  /// [config] = sagot ng server (null = wala pa / offline → fallback).
  /// [answered] = sumagot na ang server, kaya kung null ang [config] ay
  /// pinatay muna ang brain na ito roon.
  static String? lockedNote(
    ModelTier tier, {
    required ModelConfig? config,
    required bool answered,
    required int? ramMb,
    required int appBuild,
    required bool ready,
  }) {
    if (ready) return null;
    final minRam = config?.minRamMb ?? AiConstants.fallbackMinRamMb(tier);
    if (ramMb != null && minRam > 0 && ramMb < minRam) {
      return 'Needs ${(minRam / 1024).ceil()} GB of RAM or more';
    }
    if (config != null && config.minAppBuild > appBuild) return 'Update the app to get this';
    if (config == null && answered) return 'Not available right now';
    return null;
  }

  // ───────────────────────── Nasa phone ─────────────────────────

  /// Kaya ba ng phone ang e5?
  static Future<bool> understands() async {
    try {
      return (await EmbedService.instance.profile()).usesEmbeddings;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _isReady(BrainPart part) async {
    try {
      return switch (part) {
        BrainPart.chat => true, // model_state ang nagsasabi nito
        BrainPart.understanding => await EmbedModelStore.instance.isReady(_e5),
        BrainPart.voice => await LoraStore.instance.isReady(_voice),
      };
    } catch (e) {
      debugPrint('[BrainBundle] isReady(${part.name}): $e');
      return false;
    }
  }

  /// Mga kasamang file na wala pa sa phone (hindi kasama ang Qwen).
  static Future<List<BrainFile>> missing(ModelTier tier) async => [
        for (final f in extras(tier, understands: await understands()))
          if (!await _isReady(f.part)) f,
      ];

  // ───────────────────────── Download / delete ─────────────────────────

  /// null = tapos na. May laman = pumalya (para sa log; ang UI ay "Retry" lang).
  static Future<String?> download(BrainFile file, void Function(int received) onProgress) async {
    switch (file.part) {
      case BrainPart.chat:
        return null;
      case BrainPart.understanding:
        final store = EmbedModelStore.instance;
        void tick() => onProgress(store.progress.value?.received ?? 0);
        store.progress.addListener(tick);
        try {
          return await EmbedService.instance.download();
        } finally {
          store.progress.removeListener(tick);
        }
      case BrainPart.voice:
        final store = LoraStore.instance;
        void tick() => onProgress(store.progress.value?.received ?? 0);
        store.progress.addListener(tick);
        try {
          return await ZoeVoice.download();
        } finally {
          store.progress.removeListener(tick);
        }
    }
  }

  static void cancel() {
    EmbedModelStore.instance.cancel();
    LoraStore.instance.cancel();
  }

  /// Burahin ang mga kasama ng [tier]. [otherInstalled] = may isa pang brain sa
  /// phone, kaya iiwan ang e5. Ibinabalik ang bytes na na-free.
  static Future<int> removeExtras(ModelTier tier, {required bool otherInstalled}) async {
    var freed = 0;
    if (tier == ModelTier.plus && await _isReady(BrainPart.voice)) freed += _voice.sizeBytes;
    if (tier == ModelTier.plus) await ZoeVoice.deleteFile();
    if (!otherInstalled) {
      if (await _isReady(BrainPart.understanding)) freed += _e5.sizeBytes;
      await EmbedService.instance.deleteModel();
    }
    return freed;
  }
}