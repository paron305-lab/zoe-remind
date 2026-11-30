/// Z1 — mga embedding model na sinusubok (pag-unawa sa kahulugan).
///
/// Z1a (spike): naka-hardcode dito ang link + SHA-256 (Developer lang).
/// Z1b: lilipat sa Supabase `model_config` (tier `embed_small` / `embed_gemma`)
/// para mapalitan nang walang app update — gaya ng Qwen.
///
/// Ang GGUF ay DATA file (hindi code) — pasok sa Play policy. Ang llama.cpp
/// `.so` ay laging nasa APK.
enum EmbedFamily {
  /// multilingual-e5: kailangan ng "query: " / "passage: " na prefix.
  /// Kahit walang kinalaman ang dalawang text, mga 0.74 pa rin ang
  /// similarity → ranggo + agwat ang tinitingnan, hindi fixed na numero.
  e5,

  /// EmbeddingGemma: task prefix ng llamadart (LlamaEmbeddingProfile
  /// .embeddingGemma2), 768 → [EmbedModelSpec.dims] (MRL).
  gemma,
}

class EmbedModelSpec {
  const EmbedModelSpec({
    required this.id,
    required this.label,
    required this.family,
    required this.fileName,
    required this.url,
    required this.sha256,
    required this.sizeBytes,
    required this.dims,
    required this.license,
    this.contextSize = 512,
  });

  /// Maikling id (hal. 'me5-small-q8') — gagamitin din sa `embeddings.model`
  /// sa Z1b para malaman kung kailangang gawin ulit ang vectors.
  final String id;
  final String label;
  final EmbedFamily family;
  final String fileName;

  /// huggingface.co lang, HTTPS lang (Secure Design, gaya ng Qwen).
  final String url;

  /// Galing sa Git LFS pointer ng HF (oid sha256). Sinusuri pagkatapos
  /// mag-download — hindi tugma = binubura, hindi ginagamit.
  final String sha256;
  final int sizeBytes;

  /// Laki ng vector na sine-save / kinukumpara.
  final int dims;
  final String license;

  /// Tokens bawat input. Mas mahabang note ay pinuputol muna ([maxChars]).
  final int contextSize;

  /// Pinakamahabang text bawat input (letra). ~600 letra ≈ 150–250 tokens
  /// sa Tagalog/English — malayo sa [contextSize].
  static const maxChars = 600;

  int get sizeMb => (sizeBytes / (1024 * 1024)).round();

  bool get isSafeUrl {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'huggingface.co' &&
        RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256);
  }
}

class EmbedModels {
  EmbedModels._();

  /// Lite (≈ 4 GB pataas) at Plus 6 GB. MIT. 384 dims, may Tagalog.
  static const e5Small = EmbedModelSpec(
    id: 'me5-small-q8',
    label: 'multilingual-e5-small Q8_0',
    family: EmbedFamily.e5,
    fileName: 'multilingual-e5-small-q8_0.gguf',
    url: 'https://huggingface.co/TwinSunsLLC/multilingual-e5-small-gguf/resolve/main/'
        'multilingual-e5-small-q8_0.gguf',
    sha256: 'e011debc1208e31bf7b6aebee2d9fc8bd2ca11694a77ed66ac9d0c9d0a877c93',
    sizeBytes: 132439008,
    dims: 384,
    license: 'MIT',
  );

  /// Plus 8 GB+. Gemma Terms of Use. 768 → 256 dims (MRL).
  static const gemmaQ8 = EmbedModelSpec(
    id: 'egemma-300m-q8',
    label: 'EmbeddingGemma-300M Q8_0',
    family: EmbedFamily.gemma,
    fileName: 'embeddinggemma-300M-Q8_0.gguf',
    url: 'https://huggingface.co/ggml-org/embeddinggemma-300M-GGUF/resolve/main/'
        'embeddinggemma-300M-Q8_0.gguf',
    sha256: 'b5ce9d77a3fc4b3b39ccb5643c36777911cc4eb46a66962eadfa3f5f60490d63',
    sizeBytes: 333590944,
    dims: 256,
    license: 'Gemma Terms of Use',
  );

  /// Mas maliit na EmbeddingGemma (QAT Q4_0) — sinusubok kung halos pareho
  /// ang galing sa mas kaunting storage.
  static const gemmaQ4 = EmbedModelSpec(
    id: 'egemma-300m-qat-q4',
    label: 'EmbeddingGemma-300M QAT Q4_0',
    family: EmbedFamily.gemma,
    fileName: 'embeddinggemma-300M-qat-Q4_0.gguf',
    url: 'https://huggingface.co/ggml-org/embeddinggemma-300M-qat-q4_0-GGUF/resolve/main/'
        'embeddinggemma-300M-qat-Q4_0.gguf',
    sha256: '50d28e22432a148f6f8a86eab3700f92add5d1f54baf7790675a2a4dadbccf26',
    sizeBytes: 277852192,
    dims: 256,
    license: 'Gemma Terms of Use',
  );

  static const all = [e5Small, gemmaQ4, gemmaQ8];
}