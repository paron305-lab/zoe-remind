/// Z5 — LoRA adapter (sariling boses ni Zoe) para kay Qwen 2B (Zoe Plus).
///
/// Z5a (spike): isang PUBLIC na adapter lang ang naka-pin dito, para
/// masubukan sa totoong phone kung:
///   • kaya ng llamadart 0.19.9 + llama.cpp sa Android ang runtime LoRA,
///   • gaano katagal i-apply / alisin,
///   • gaano kalaki ang dagdag na RAM,
///   • bumabagal ba ang pagbasa ng prompt at pagsagot.
///
/// Z5c-3: pinalitan na ang spike ("Weather Radio", mmaccrate) ng sariling
/// `zoe-voice-v1.gguf` — LoRA na tinrain sa sariling mga linya ni Zoe
/// (Colab, Dec 6: eval loss 0.833 → 0.302). Nasa Hugging Face ni AC.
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

  /// Maikling id (hal. 'zoe-voice-v1').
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

  /// Z5c: sariling boses ni Zoe para sa Qwen3.5-2B (Unsloth Q4_K_M base).
  /// F16, r 16, alpha 16, 2 epoch, ~21 MB. Tinrain sa sariling mga linya ni
  /// Zoe lang (walang user data).
  static const zoeVoiceV1 = LoraSpec(
    id: 'zoe-voice-v1',
    label: 'Boses ni Zoe · v1 (Qwen3.5-2B)',
    fileName: 'zoe-voice-v1.gguf',
    url: 'https://huggingface.co/pAULP02/zoe_voice/resolve/main/'
        'zoe-voice-v1.gguf',
    sha256: '55a8307dc53aa72ca91a8c6798b7ec7cda1536e1a56940ddc077f8abb5864eee',
    sizeBytes: 21836800,
    baseModel: 'Qwen3.5-2B',
    license: 'Apache-2.0',
    note: 'Z5c-3 test: ikumpara ang base at LoRA sa parehong tanong. '
        'Mas "Zoe" ba? Maikli? May inimbento? Gaano katagal?',
  );

  static const all = [zoeVoiceV1];

  /// Mga scale na susubukan (0 = base). Panimula ayon sa llamadart: 0.4–0.8.
  static const scales = [0.3, 0.5, 0.8, 1.0];
}