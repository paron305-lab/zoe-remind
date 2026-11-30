import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:zoe_remind/ai/embed/embed_models.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/ai/model_manager/model_verifier.dart';

/// Estado ng download ng isang embedding model (para sa Developer card).
class EmbedDownload {
  const EmbedDownload(this.specId, {this.received = 0, this.total = 0, this.verifying = false});

  final String specId;
  final int received;
  final int total;
  final bool verifying;

  int get percent => total <= 0 ? 0 : (100 * received / total).clamp(0, 100).round();
}

/// Z1a (spike): download / delete ng embedding model. Developer lang.
///
///   HTTPS (huggingface.co) → `models/embed/FILE.gguf.part` (may resume)
///   → SHA-256 check → rename → handa
///
/// Hiwalay sa ModelDownloader (Qwen) para hindi magalaw ang Zoe Lite / Plus
/// flow. Z1b: lilipat sa Supabase `model_config` + `embed_state` table.
/// Walang DB change dito — ang file mismo ang estado (laki = handa; ang
/// SHA-256 ay sinuri na bago na-rename ang .part).
class EmbedModelStore {
  EmbedModelStore._();
  static final instance = EmbedModelStore._();

  /// null = walang dina-download.
  final progress = ValueNotifier<EmbedDownload?>(null);

  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 60),
  ));
  CancelToken? _cancel;

  bool get isRunning => progress.value != null;

  /// `app/models/embed/` (kasama ng folder ni Qwen, hindi kasama sa backup).
  static Future<Directory> dir() async {
    final base = await ModelDownloader.modelsDir();
    final d = Directory(p.join(base.path, 'embed'));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static Future<String> pathOf(EmbedModelSpec spec) async =>
      p.join((await dir()).path, spec.fileName);

  /// true = nandiyan ang buong file (na-verify na ang SHA-256 bago na-rename).
  Future<bool> isReady(EmbedModelSpec spec) async {
    final f = File(await pathOf(spec));
    return await f.exists() && await f.length() == spec.sizeBytes;
  }

  /// Ilang MB na ang .part (para sa "ituloy").
  Future<int> partialBytes(EmbedModelSpec spec) async {
    final f = File('${await pathOf(spec)}.part');
    return await f.exists() ? await f.length() : 0;
  }

  /// I-download (o ituloy). Ibinabalik ang error (Taglish) o null kapag ok.
  Future<String?> download(EmbedModelSpec spec) async {
    if (isRunning) return 'May dina-download pa.';
    if (!spec.isSafeUrl) return 'Hindi ligtas ang link (huggingface.co + SHA-256 lang).';
    _cancel = CancelToken();
    final finalPath = await pathOf(spec);
    final part = File('$finalPath.part');
    try {
      if (await isReady(spec)) return null;
      var existing = await part.exists() ? await part.length() : 0;
      if (existing > spec.sizeBytes) {
        await part.delete();
        existing = 0;
      }
      progress.value = EmbedDownload(spec.id, received: existing, total: spec.sizeBytes);

      if (existing < spec.sizeBytes) {
        final response = await _dio.get<ResponseBody>(
          spec.url,
          cancelToken: _cancel,
          options: Options(
            responseType: ResponseType.stream,
            headers: existing > 0 ? {'Range': 'bytes=$existing-'} : null,
            validateStatus: (s) => s == 200 || s == 206,
          ),
        );
        var received = existing;
        if (response.statusCode == 200 && existing > 0) {
          await part.delete();
          received = 0;
        }
        final sink = part.openWrite(mode: FileMode.append);
        try {
          await for (final chunk in response.data!.stream) {
            sink.add(chunk);
            received += chunk.length;
            progress.value = EmbedDownload(spec.id, received: received, total: spec.sizeBytes);
          }
          await sink.flush();
        } finally {
          await sink.close();
        }
      }

      progress.value =
          EmbedDownload(spec.id, received: spec.sizeBytes, total: spec.sizeBytes, verifying: true);
      final ok = await ModelVerifier.matches(
        path: part.path,
        expectedBytes: spec.sizeBytes,
        expectedSha256: spec.sha256,
      );
      if (!ok) {
        final actual = await part.exists() ? await ModelVerifier.sha256OfFile(part.path) : '-';
        await _safeDelete(part);
        final short = actual.length > 16 ? actual.substring(0, 16) : actual;
        return 'Hindi tugma ang SHA-256 — binura. (nakuha: $short…)';
      }
      await part.rename(finalPath);
      return null;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return 'Itinigil.';
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        return 'HTTP $code — baka naka-gate ang model sa Hugging Face (kailangan ng login).';
      }
      debugPrint('[EmbedStore] Dio error: $e');
      return 'Naputol ang download${code == null ? '' : ' (HTTP $code)'}. Pindutin ulit para ituloy.';
    } catch (e) {
      debugPrint('[EmbedStore] Error: $e');
      return 'May mali: $e';
    } finally {
      _cancel = null;
      progress.value = null;
    }
  }

  void cancel() => _cancel?.cancel('user');

  /// Burahin ang file at .part.
  Future<void> delete(EmbedModelSpec spec) async {
    if (isRunning && progress.value?.specId == spec.id) return;
    final path = await pathOf(spec);
    await _safeDelete(File(path));
    await _safeDelete(File('$path.part'));
  }

  Future<void> _safeDelete(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (e) {
      debugPrint('[EmbedStore] delete failed: $e');
    }
  }
}