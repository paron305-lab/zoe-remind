import 'package:zoe_remind/core/device/device_memory.dart';

/// Z1b — paano naiintindihan ni Zoe ang tanong.
enum UnderstandingMode {
  /// Salita lang (R1–R6): stemmer, synonyms, BM25. Gumagana sa lahat ng phone.
  keyword,

  /// Salita + kahulugan (multilingual-e5-small). Desidido Nov 30: e5 lang sa
  /// lahat ng phone na kaya (wala nang EmbeddingGemma).
  e5,
}

/// Developer override (settings key [BrainProfile.overrideKey]).
enum UnderstandingOverride {
  auto,
  on,
  off;

  static UnderstandingOverride parse(String? v) =>
      values.where((o) => o.name == v).firstOrNull ?? auto;
}

/// Z1b — kusang pinipili ni Zoe kung kaya ng phone ang pag-unawa sa
/// kahulugan. Walang pinipili ang user (Developer lang ang may override).
///
///   64-bit + RAM ≥ [minRamMb] (≈ 4 GB) → e5
///   kulang ang RAM / 32-bit / hindi malaman → keyword lang
///   pumalya ang load [maxFailures]× → keyword lang (tinatandaan)
///
/// Bago ang bawat load: [canLoadNow] — kulang ang libreng RAM ngayon o
/// lowMemory → hindi muna (keyword ang sagot sa tanong na iyon, walang crash).
///
/// Pure ang [decide] at [canLoadNow] → test/core/brain_profile_test.dart.
class BrainProfile {
  const BrainProfile(this.mode, this.reason, {this.totalRamMb});

  final UnderstandingMode mode;

  /// Maikling dahilan (Taglish) — para sa Settings / Developer.
  final String reason;
  final int? totalRamMb;

  bool get usesEmbeddings => mode == UnderstandingMode.e5;

  /// ≈ "4 GB" na phone (3.6–3.8 GB ang nababasa).
  static const minRamMb = 3500;

  /// Dagdag na RAM ng app kapag naka-load ang e5-small (spike: +286 MB).
  static const e5RamMb = 290;

  /// Libreng RAM na itinitira para sa ibang app / si Qwen.
  static const headroomMb = 300;

  /// Ilang beses pumalya ang load bago sumuko.
  static const maxFailures = 2;

  static const overrideKey = 'embed_override';
  static const failKey = 'embed_fail_count';

  /// Ang desisyon (pure).
  static BrainProfile decide({
    required int? totalRamMb,
    required bool is64Bit,
    int failures = 0,
    UnderstandingOverride override = UnderstandingOverride.auto,
  }) {
    BrainProfile p(UnderstandingMode m, String r) => BrainProfile(m, r, totalRamMb: totalRamMb);
    switch (override) {
      case UnderstandingOverride.off:
        return p(UnderstandingMode.keyword, 'Developer: OFF');
      case UnderstandingOverride.on:
        return p(UnderstandingMode.e5, 'Developer: ON');
      case UnderstandingOverride.auto:
        break;
    }
    if (failures >= maxFailures) {
      return p(UnderstandingMode.keyword, 'Pumalya ang load $failures× — keyword lang');
    }
    if (!is64Bit) return p(UnderstandingMode.keyword, '32-bit — keyword lang');
    if (totalRamMb == null) return p(UnderstandingMode.keyword, 'Hindi malaman ang RAM — keyword lang');
    if (totalRamMb < minRamMb) {
      return p(UnderstandingMode.keyword, 'Kulang ang RAM (${_gb(totalRamMb)}) — keyword lang');
    }
    return p(UnderstandingMode.e5, '${_gb(totalRamMb)} RAM — e5-small');
  }

  /// Pwede bang mag-load NGAYON? null = hindi nalaman → oo (hindi iba-block).
  static bool canLoadNow({int? availRamMb, bool? lowMemory}) {
    if (lowMemory == true) return false;
    if (availRamMb == null) return true;
    return availRamMb >= e5RamMb + headroomMb;
  }

  /// Basahin ang phone + settings at magdesisyon.
  /// [readSetting] = SettingsRepository().getValue (o pekeng tagabasa sa test).
  static Future<BrainProfile> detect(Future<String?> Function(String key) readSetting) async {
    final override = UnderstandingOverride.parse(await _safe(() => readSetting(overrideKey)));
    final failures = int.tryParse(await _safe(() => readSetting(failKey)) ?? '') ?? 0;
    int? ram;
    try {
      ram = await DeviceMemory.totalRamMb();
    } catch (_) {
      ram = null;
    }
    return decide(
      totalRamMb: ram,
      is64Bit: DeviceMemory.is64Bit,
      failures: failures,
      override: override,
    );
  }

  static Future<String?> _safe(Future<String?> Function() read) async {
    try {
      return await read();
    } catch (_) {
      return null;
    }
  }

  /// 7618 MB → "8 GB" (gaya ng nakasulat sa kahon ng phone).
  static String _gb(int mb) => '${(mb / 1024).ceil()} GB';

  @override
  String toString() => '${mode.name} · $reason';
}