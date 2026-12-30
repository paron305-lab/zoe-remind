import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/lora/lora_models.dart';
import 'package:zoe_remind/ai/lora/lora_store.dart';

/// Ano ang gagawin ni [QwenEngine] bago ang isang sagot.
enum VoiceAction {
  /// Base model lang (walang adapter).
  base,

  /// I-apply ang boses ni Zoe (scale [ZoeVoice.scale]).
  apply,

  /// Base muna ngayon + simulan ang download ng adapter sa likod.
  download,
}

/// Z5d — Boses ni Zoe (LoRA `zoe-voice-v1`), built-in sa Zoe Plus.
///
/// Walang ON/OFF sa Settings (pasya ni AC, Dec 8): laging naka-apply kapag
///   • sagot ni Zoe sa chat ang ginagawa (`generate(voice: true)` — ZoeSpeaker),
///   • hindi JSON (intent) — base ang IntentClassifier at ang buod (Z4c),
///   • Zoe Plus (Qwen3.5-2B) ang naka-load — hindi tugma ang Lite,
///   • nasa phone na ang adapter (21 MB, SHA-256 sinuri na).
///
/// Wala pa ang adapter → base muna, at kusang dina-download sa likod
/// (huggingface.co, may resume). Pumalya ang pag-apply → base, at hindi
/// susubukan ulit nang [brokenFor] (walang crash, walang paulit-ulit).
///
/// Binubura kasama ng Zoe Plus (Settings › Delete). Hindi kasama sa
/// "Burahin lahat" (hindi data ng user, gaya ng model).
class ZoeVoice {
  ZoeVoice._();

  /// Ang adapter na gamit ni Zoe ngayon.
  static const spec = LoraModels.zoeVoiceV1;

  /// Pinili sa Z5c-3 phone test (Dec 8): pinakabalanse.
  static const scale = 0.5;

  /// Gaano katagal hindi susubukang i-download ulit pagkatapos pumalya.
  static const retryAfter = Duration(minutes: 15);

  /// Gaano katagal hindi ia-apply ulit pagkatapos pumalya ang pag-apply.
  static const brokenFor = Duration(minutes: 30);

  static DateTime? _downloadBlockedUntil;
  static DateTime? _brokenUntil;

  /// Huling error ng download (para sa Developer › 18). null = ok / wala pa.
  static String? lastDownloadError;

  /// Tugma ba ang adapter sa naka-load na model (Zoe Plus lang)?
  static bool fits(String? loadedModelName) => spec.fitsModel(loadedModelName);

  /// Purong pasya (may test). Walang file / network dito.
  static VoiceAction decide({
    required bool voice,
    required bool json,
    required String? modelName,
    required bool fileReady,
    required bool broken,
    required bool canDownload,
  }) {
    if (!voice || json) return VoiceAction.base;
    if (!fits(modelName)) return VoiceAction.base;
    if (broken) return VoiceAction.base;
    if (!fileReady) return canDownload ? VoiceAction.download : VoiceAction.base;
    return VoiceAction.apply;
  }

  /// Nasa phone na ba ang buong adapter?
  static Future<bool> isReady() => LoraStore.instance.isReady(spec);

  /// Saan naka-save ang adapter (kahit wala pa).
  static Future<String> path() => LoraStore.pathOf(spec);

  /// Pumalya ba kamakailan ang pag-apply? (base muna hanggang [brokenFor])
  static bool isBroken([DateTime? now]) {
    final until = _brokenUntil;
    return until != null && (now ?? DateTime.now()).isBefore(until);
  }

  /// Tinatawag ng engine kapag pumalya ang `setLoraSource`.
  static void markBroken([DateTime? now]) {
    _brokenUntil = (now ?? DateTime.now()).add(brokenFor);
  }

  /// Puwede bang magsimula ng download ngayon?
  static bool canDownload([DateTime? now]) {
    if (LoraStore.instance.isRunning) return false;
    final until = _downloadBlockedUntil;
    return until == null || !(now ?? DateTime.now()).isBefore(until);
  }

  /// Simulan ang download sa likod (hindi hinihintay). Ligtas tawagin nang
  /// paulit-ulit: isa lang ang tatakbo, at may pahinga pagkatapos pumalya.
  static void ensureDownloaded() {
    if (!canDownload()) return;
    unawaited(download());
  }

  /// Kasama ng Zoe Plus (BrainBundle). null = tapos na, kung hindi ay ang dahilan.
  static Future<String?> download() async {
    final err = await LoraStore.instance.download(spec);
    lastDownloadError = err;
    if (err != null) {
      _downloadBlockedUntil = DateTime.now().add(retryAfter);
      debugPrint('[ZoeVoice] download failed: $err');
    } else {
      _downloadBlockedUntil = null;
      _brokenUntil = null; // bagong file → subukan ulit
    }
    return err;
  }

  /// Burahin ang adapter (kasama ng Zoe Plus). Itinitigil muna ang download.
  static Future<void> deleteFile() async {
    final store = LoraStore.instance;
    if (store.isRunning) {
      store.cancel();
      final until = DateTime.now().add(const Duration(seconds: 3));
      while (store.isRunning && DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
    await store.delete(spec);
    _brokenUntil = null;
  }

  /// Para sa test lang: ibalik sa simula ang mga oras.
  @visibleForTesting
  static void resetForTest() {
    _downloadBlockedUntil = null;
    _brokenUntil = null;
    lastDownloadError = null;
  }
}