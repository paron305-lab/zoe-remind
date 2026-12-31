import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// chat-0 — "naaalala" ni Qwen ang bahagi ng prompt na laging pareho.
///
/// Problema: ang Qwen3.5 ay hybrid model. Hindi kayang ibalik ni llama.cpp ang
/// memory nito sa gitna ng lumang usapan, kaya binabasa ulit ang BUONG prompt
/// bawat mensahe (cache 0 sa Developer › 14; ~80% ng oras ng sagot).
///
/// Solusyon: pagkatapos basahin ang system prompt (at static na halimbawa),
/// ise-save ang memory ni Qwen sa isang file. Bago ang susunod na mensahe,
/// ilo-load ang file, at ang BAGONG mensahe na lang ang babasahin.
///
/// Ang class na ito ay ang mga FILE lang (pangalan, limit, bura). Ang
/// pag-save / pag-load ay nasa `QwenEngine`.
///
///   • Nasa cache folder ng app: puwedeng linisin ng Android anumang oras;
///     gagawin lang ulit.
///   • Hanggang [maxFiles] file at [maxBytes]; ang matagal nang hindi nagamit
///     ang unang binubura.
///   • Laman: ang system prompt lang ni Zoe. Walang mensahe, note o reminder
///     ng user.
class PromptCache {
  PromptCache({
    Future<Directory> Function()? folder,
    this.maxFiles = 6,
    this.maxBytes = 240 * 1024 * 1024,
  }) : _folder = folder ?? _appFolder;

  static final instance = PromptCache();

  final Future<Directory> Function() _folder;
  final int maxFiles;
  final int maxBytes;

  static const _ext = '.zstate';

  static Future<Directory> _appFolder() async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'zoe_prompt'));

  /// PURE: pangalan ng file para sa [parts] (model, runtime, boses, prompt).
  /// Kahit isang letra lang ang nabago → ibang pangalan → gagawin ulit.
  static String keyOf(Iterable<Object?> parts) =>
      sha256.convert(utf8.encode(parts.map((e) => '$e').join('\u0000'))).toString().substring(0, 32);

  /// PURE: ang parehong simula ng dalawang prompt na magkaiba lang sa huling
  /// mensahe, pinutol sa dulo ng huling BUONG mensahe ([mark] = simula ng
  /// bawat mensahe sa Qwen). '' = walang magagamit.
  static String sharedHead(String a, String b, {String mark = '<|im_start|>'}) {
    final max = a.length < b.length ? a.length : b.length;
    var n = 0;
    while (n < max && a.codeUnitAt(n) == b.codeUnitAt(n)) {
      n++;
    }
    final cut = a.substring(0, n).lastIndexOf(mark);
    return cut <= 0 ? '' : a.substring(0, cut);
  }

  Future<File> fileFor(String key) async {
    final dir = await _folder();
    await dir.create(recursive: true);
    return File(p.join(dir.path, '$key$_ext'));
  }

  /// Bagong gamit → huling buburahin. Hindi nagta-throw.
  Future<void> touch(File file) async {
    try {
      await file.setLastModified(DateTime.now());
    } catch (_) {
      // Pagkakasunod lang ng bura ang apektado.
    }
  }

  Future<List<File>> _files() async {
    final dir = await _folder();
    if (!await dir.exists()) return const [];
    return [
      await for (final e in dir.list())
        if (e is File) e,
    ];
  }

  /// Burahin ang sobra sa limit (pinakaluma muna) at ang mga naiwang `.tmp`.
  /// Hindi ginagalaw ang [keep]. Hindi nagta-throw.
  Future<void> prune({File? keep}) async {
    try {
      final found = <(File, FileStat)>[];
      for (final f in await _files()) {
        final stat = await f.stat();
        if (!f.path.endsWith(_ext)) {
          // Naiwan ng naputol na pag-save (hindi ang ginagawa ngayon).
          if (DateTime.now().difference(stat.modified) > const Duration(minutes: 10)) await f.delete();
          continue;
        }
        found.add((f, stat));
      }
      found.sort((a, b) => b.$2.modified.compareTo(a.$2.modified));
      var count = 0;
      var bytes = 0;
      for (final (f, s) in found) {
        count++;
        bytes += s.size;
        final mine = keep != null && p.equals(f.path, keep.path);
        if (!mine && (count > maxFiles || bytes > maxBytes)) {
          await f.delete();
          count--;
          bytes -= s.size;
        }
      }
    } catch (e) {
      debugPrint('PromptCache prune failed: $e');
    }
  }

  /// Burahin lahat (Delete all data, nabura ang model). Hindi nagta-throw.
  Future<void> clear() async {
    try {
      final dir = await _folder();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('PromptCache clear failed: $e');
    }
  }
}
