/// Z1 — ang embedding model (pag-unawa sa kahulugan).
///
/// Desidido Nov 30 (pagkatapos ng spike): **multilingual-e5-small lang** sa
/// lahat ng phone — mas magaan, mas mabilis at mas magaling sa paraphrase
/// kaysa EmbeddingGemma sa phone ni AC. Wala nang Gemma.
///
/// Naka-pin dito ang link + SHA-256 (huggingface.co lang, HTTPS lang) —
/// walang kailangang baguhin sa Supabase.
///
/// Ang GGUF ay DATA file (hindi code) — pasok sa Play policy. Ang llama.cpp
/// `.so` ay laging nasa APK.
///
/// e5: kailangan ng "query: " / "passage: " na prefix. Kahit walang kinalaman
/// ang dalawang text, mga 0.74 pa rin ang similarity → ranggo + agwat (z) ang
/// tinitingnan, hindi fixed na numero.
class EmbedModelSpec {
  const EmbedModelSpec({
    required this.id,
    required this.label,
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

  /// Lahat ng phone na kaya (≈ 4 GB pataas, 64-bit). MIT. 384 dims, may Tagalog.
  static const e5Small = EmbedModelSpec(
    id: 'me5-small-q8',
    label: 'multilingual-e5-small Q8_0',
    fileName: 'multilingual-e5-small-q8_0.gguf',
    url: 'https://huggingface.co/TwinSunsLLC/multilingual-e5-small-gguf/resolve/main/'
        'multilingual-e5-small-q8_0.gguf',
    sha256: 'e011debc1208e31bf7b6aebee2d9fc8bd2ca11694a77ed66ac9d0c9d0a877c93',
    sizeBytes: 132439008,
    dims: 384,
    license: 'MIT',
  );

  static const all = [e5Small];
}