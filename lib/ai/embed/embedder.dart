import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';
import 'package:zoe_remind/ai/embed/embed_models.dart';
import 'package:zoe_remind/ai/inference/inference_config.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart' show BrainException;

/// Z1 — ginagawang vector (listahan ng numero) ang text, para makumpara
/// ang KAHULUGAN: "pang-connect sa internet" ≈ "Wifi bahay" kahit walang
/// parehong salita.
///
/// Sariling interface para hindi kumalat ang llamadart sa buong app at para
/// may pekeng embedder ang tests (walang model sa PC).
///
/// Lahat ng vector ay L2-normalized → cosine = dot product.
abstract class Embedder {
  /// Hal. 'me5-small-q8' — kasama sa bawat vector na sine-save (Z1b), para
  /// alam kung kailangang gawin ulit kapag nagpalit ng model.
  String get modelId;

  /// Laki ng bawat vector.
  int get dims;

  /// Ang tanong ng user.
  Future<Float32List> embedQuery(String text);

  /// Mga note / memory / reminder / task (pareho ang order ng ibinalik).
  Future<List<Float32List>> embedPassages(List<String> texts);

  /// Alisin sa RAM.
  Future<void> dispose();
}

/// Embedder gamit ang llama.cpp (llamadart) — parehong runtime ni Qwen,
/// kaya walang bagong native library sa APK.
///
/// Gamit:
///   final e = await LlamaEmbedder.load(EmbedModels.e5Small, path);
///   final q = await e.embedQuery('ano yung pang-connect sa internet?');
///   await e.dispose();
///
/// Hiwalay na LlamaEngine (hindi si Qwen). Sa 6 GB na phone, isa-isa lang
/// (tingnan ang Z1 spike: "Kasabay si Qwen").
class LlamaEmbedder implements Embedder {
  LlamaEmbedder._(this.spec, this._engine, this._gemma, this.loadTime, this.backendName, this.modelInfo);

  final EmbedModelSpec spec;
  final LlamaEngine _engine;
  final LlamaTextEmbedder? _gemma;

  /// Gaano katagal nag-load (para sa spike).
  final Duration loadTime;

  /// Hal. "llama.cpp (CPU)".
  final String? backendName;

  /// Hal. "arch bert · pooling mean" — galing sa GGUF metadata. Kapag "none"
  /// o "last" ang pooling ng e5, mahina ang kahulugan (dapat "mean").
  final String? modelInfo;

  bool _disposed = false;

  @override
  String get modelId => spec.id;

  @override
  int get dims => spec.dims;

  /// I-load ang GGUF. CPU lang (gaya ni Qwen), [EmbedModelSpec.contextSize]
  /// tokens bawat input, buong input sa isang batch.
  static Future<LlamaEmbedder> load(EmbedModelSpec spec, String path) async {
    final watch = Stopwatch()..start();
    final engine = await LlamaEngine.load(
      LlamaModel(ModelSource.path(path)),
      params: ModelParams(
        contextSize: spec.contextSize,
        device: ComputeDevice.cpu,
        gpuLayers: 0,
        numberOfThreads: InferenceConfig.threads,
        numberOfThreadsBatch: InferenceConfig.threads,
        batchSize: spec.contextSize,
        microBatchSize: spec.contextSize,
      ),
    );
    try {
      if (!engine.supportsEmbeddings) {
        throw const BrainException('Hindi kayang mag-embed ng model na ito sa phone na ito.');
      }
      final gemma = spec.family == EmbedFamily.gemma
          ? LlamaTextEmbedder(
              engine,
              profile: LlamaEmbeddingProfile.embeddingGemma2,
              dimensions: spec.dims,
            )
          : null;
      String? backend;
      try {
        backend = await engine.getBackendName();
      } catch (_) {
        backend = null;
      }
      String? info;
      try {
        final meta = await engine.getMetadata();
        final arch = meta['general.architecture'];
        final pool = arch == null ? null : meta['$arch.pooling_type'];
        info = 'arch ${arch ?? '?'} · pooling ${_poolName(pool)}';
      } catch (_) {
        info = null;
      }
      return LlamaEmbedder._(spec, engine, gemma, watch.elapsed, backend, info);
    } catch (e) {
      await engine.dispose();
      rethrow;
    }
  }

  /// llama.cpp pooling_type: 0 none · 1 mean · 2 cls · 3 last · 4 rank.
  static String _poolName(String? v) => switch (v) {
        null => '(wala sa GGUF)',
        '0' => 'none',
        '1' => 'mean',
        '2' => 'cls',
        '3' => 'last',
        '4' => 'rank',
        String other => other,
      };

  /// Pinuputol ang sobrang haba (para hindi lumampas sa context).
  static String clip(String text) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    return t.length <= EmbedModelSpec.maxChars ? t : t.substring(0, EmbedModelSpec.maxChars);
  }

  @override
  Future<Float32List> embedQuery(String text) async {
    _check();
    final t = clip(text);
    final List<double> v;
    final gemma = _gemma;
    if (gemma != null) {
      v = await gemma.embed(LlamaEmbeddingText.query(t));
    } else {
      v = await _engine.embed('query: $t');
    }
    return _toVector(v);
  }

  @override
  Future<List<Float32List>> embedPassages(List<String> texts) async {
    _check();
    if (texts.isEmpty) return const [];
    final clipped = [for (final t in texts) clip(t)];
    try {
      return await _batch(clipped);
    } on LlamaInferenceException catch (e) {
      // Hal. sobrang haba pa rin ang isa → isa-isa, mas maikli.
      debugPrint('[Embedder] batch failed, isa-isa na: $e');
      final out = <Float32List>[];
      for (final t in clipped) {
        try {
          out.add((await _batch([t])).single);
        } on LlamaInferenceException {
          final short = t.length > 200 ? t.substring(0, 200) : t;
          out.add((await _batch([short])).single);
        }
      }
      return out;
    }
  }

  Future<List<Float32List>> _batch(List<String> texts) async {
    final gemma = _gemma;
    final List<List<double>> vectors;
    if (gemma != null) {
      vectors = await gemma.embedBatch([for (final t in texts) LlamaEmbeddingText.document(t)]);
    } else {
      vectors = await _engine.embedBatch([for (final t in texts) 'passage: $t']);
    }
    if (vectors.length != texts.length) {
      throw BrainException('Embedder: ${vectors.length} vectors para sa ${texts.length} text.');
    }
    return [for (final v in vectors) _toVector(v)];
  }

  /// Float32 (kalahati ng laki ng double) + siguradong normalized.
  Float32List _toVector(List<double> v) {
    if (v.length != dims) {
      throw BrainException('Embedder: ${v.length} dims, inaasahan ay $dims.');
    }
    var sum = 0.0;
    for (final x in v) {
      sum += x * x;
    }
    final out = Float32List(v.length);
    if (sum <= 0 || !sum.isFinite) return out;
    final norm = 1 / math.sqrt(sum);
    for (var i = 0; i < v.length; i++) {
      out[i] = v[i] * norm;
    }
    return out;
  }

  void _check() {
    if (_disposed) throw const BrainException('Embedder: na-unload na.');
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await _engine.dispose();
    } catch (e) {
      debugPrint('[Embedder] dispose failed: $e');
    }
  }
}