/// Z5 — LoRA adapter (sariling boses ni Zoe) para kay Qwen 2B (Zoe Plus).
///
/// Z5a (spike): isang PUBLIC na adapter lang ang naka-pin dito, para
/// masubukan sa totoong phone kung:
///   • kaya ng llamadart 0.19.9 + llama.cpp sa Android ang runtime LoRA,
///   • gaano katagal i-apply / alisin,
///   • gaano kalaki ang dagdag na RAM,
///   • bumabagal ba ang pagbasa ng prompt at pagsagot.
///
/// Ang spike adapter ay HINDI boses ni Zoe — "Weather Radio" (mmaccrate),
/// na nagta-tama ng tanong tungkol sa panahon. Ginagamit lang para makita
/// na NAGBABAGO ang sagot kapag naka-ON (patunay na gumagana ang adapter).
/// Sa Z5c papalitan ito ng sariling `zoe-voice-v1.gguf`.
///
/// Patakaran (gaya ng Qwen at e5):
///   • huggingface.co lang, HTTPS lang, may SHA-256 (Secure Design).
///   • GGUF adapter = DATA file (hindi code) — pasok sa Play policy.
///   • Dapat parehong base: unsloth/Qwen3.5-2B-GGUF (Q4_K_M) — ang Zoe Plus.
class LoraSpec {
  const LoraSpec({
    required this.id,
    required this.label,
    required this.fileName,
    required this.url,
    required this.sha256,
    required this.sizeBytes,
    required this.baseModel,
    required this.license,
    this.note = '',
  });

  /// Maikling id (hal. 'spike-weather-radio').
  final String id;
  final String label;
  final String fileName;

  /// huggingface.co lang, HTTPS lang.
  final String url;

  /// Galing sa Git LFS pointer ng HF (oid sha256). Sinusuri pagkatapos
  /// mag-download — hindi tugma = binubura, hindi ginagamit.
  final String sha256;
  final int sizeBytes;

  /// Simula ng pangalan ng model na dapat naka-load (hal. 'Qwen3.5-2B').
  /// Iba ang base → hindi ia-apply (baka mag-crash si llama.cpp).
  final String baseModel;
  final String license;

  /// Maikling paliwanag para sa Developer card.
  final String note;

  int get sizeMb => (sizeBytes / (1024 * 1024)).round();

  bool get isSafeUrl {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'huggingface.co' &&
        uri.path.endsWith('.gguf') &&
        RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256);
  }

  /// Tugma ba ang adapter sa naka-load na model? (hal. 'Qwen3.5-2B-Q4_K_M')
  /// Hindi papasa ang 'Qwen3.5-0.8B…' (Zoe Lite).
  bool fitsModel(String? loadedModelName) {
    final name = loadedModelName?.trim().toLowerCase();
    if (name == null || name.isEmpty) return false;
    final base = baseModel.toLowerCase();
    if (!name.startsWith(base)) return false;
    // 'qwen3.5-2b' ay hindi dapat tumama sa 'qwen3.5-2b0…' o katulad.
    final rest = name.substring(base.length);
    return rest.isEmpty || !RegExp(r'^[0-9a-z]').hasMatch(rest);
  }
}

class LoraModels {
  LoraModels._();

  /// Z5a spike: public na adapter para sa Qwen3.5-2B (Unsloth Q4_K_M base).
  /// F16, ~21 MB, Apache-2.0.
  static const spikeWeatherRadio = LoraSpec(
    id: 'spike-weather-radio',
    label: 'Spike · Weather Radio (Qwen3.5-2B)',
    fileName: 'weather-radio-qwen3.5-2b-lora-f16.gguf',
    url: 'https://huggingface.co/mmaccrate/model-cartidges/resolve/main/'
        'weather-radio-qwen3.5-2b-lora-f16.gguf',
    sha256: '298ab07a6c2290cff4a76c13d9a86458555905b4d6f78899b1497c495530d01e',
    sizeBytes: 21837344,
    baseModel: 'Qwen3.5-2B',
    license: 'Apache-2.0',
    note: 'Pang-test lang (hindi boses ni Zoe): ginagawang structured na sagot ang tanong '
        'tungkol sa panahon. Kapag nagbago ang sagot sa ON → gumagana ang LoRA.',
  );

  static const all = [spikeWeatherRadio];

  /// Mga scale na susubukan (0 = base). Panimula ayon sa llamadart: 0.4–0.8.
  static const scales = [0.3, 0.5, 0.8, 1.0];
}