import 'package:zoe_remind/core/constants/model_tier.dart';

/// Zoe's on-device AI models (Zoe's Brain).
/// Dalawa: Zoe Lite (lahat ng phone) at Zoe Plus (optional, 6 GB RAM pataas).
/// Ang totoong pangalan, size at link ay galing sa Supabase (model_config).
/// Ang mga nandito ay fallback lang kapag offline.
class AiConstants {
  AiConstants._();

  /// Pangalan ng Lite model file (fallback).
  static const modelName = 'Qwen3.5-0.8B';

  /// Tantiyang size ng Zoe Lite kapag hindi pa alam ang totoo.
  /// Kapag na-download na, ang totoong size_bytes sa model_state ang ipapakita.
  static const estimatedSizeMb = 500;

  /// Pangalang ipapakita kapag walang display_name galing sa server.
  static String fallbackName(ModelTier tier) =>
      tier == ModelTier.lite ? 'Zoe Lite' : 'Zoe Plus';

  /// Paliwanag sa card habang wala pang sagot ang server.
  static String fallbackDescription(ModelTier tier) => tier == ModelTier.lite
      ? 'Fast and light. Works on most phones.'
      : 'Smarter and more natural. Needs 6 GB RAM or more.';

  /// Pinakamababang RAM (MB) habang wala pang sagot ang server. 5500 at hindi
  /// 6000: ang phone na "6 GB" ay mga 5400–5800 MB lang ang sinasabi.
  static int fallbackMinRamMb(ModelTier tier) => tier == ModelTier.lite ? 0 : 5500;
}