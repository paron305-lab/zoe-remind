import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:zoe_remind/ai/embed/embed_models.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';

/// Isang entry na malapit ang KAHULUGAN sa tanong.
class KnowledgeNear {
  const KnowledgeNear(this.id, this.z);

  /// `entries.id`.
  final int id;

  /// Gaano kalayo sa karaniwan (e5: mga 0.74 ang pagkakahawig kahit walang
  /// kinalaman, kaya z ang tinitingnan, hindi ang mismong similarity).
  final double z;

  @override
  String toString() => '$id z${z.toStringAsFixed(2)}';
}

/// Polish 2b — Paghahanap sa Zoe Knowledge ayon sa kahulugan (e5).
///
///   "yung sakit na galing sa lamok" → dengue (walang parehong salita)
///
/// Ang vectors ay gawa na sa PC (assets/knowledge_vec, int8); ang tanong
/// lang ang ginagawan ng vector sa phone (EmbedService). Ginagamit LANG kapag
/// walang tiyak na sagot ang paghahanap ng salita, at laging "Baka ito…".
///
/// Tahimik na OFF (salita lang, gaya ng dati) kapag:
///   • hindi pumasa sa bench sa PC (`enabled: false`) o wala pang file
///   • ibang version ang zoe_knowledge.db o ibang e5 model
///   • walang e5 ang phone, o kulang ang RAM ngayon
class KnowledgeVectors {
  KnowledgeVectors({
    Future<String> Function()? info,
    Future<ByteData> Function()? blob,
    Future<Float32List?> Function(String text)? embed,
    String? model,
  })  : _info = info ?? (() => rootBundle.loadString('$folder/info.json')),
        _blob = blob ?? (() => rootBundle.load('$folder/vectors.bin')),
        _embed = embed ?? EmbedService.instance.queryVector,
        _model = model ?? EmbedModels.e5Small.id;

  static final instance = KnowledgeVectors();

  static const folder = 'assets/knowledge_vec';
  static const _magic = 0x32564b5a; // "ZKV2"

  final Future<String> Function() _info;
  final Future<ByteData> Function() _blob;
  final Future<Float32List?> Function(String text) _embed;
  final String _model;

  /// Kalagayan para sa Developer › 23.
  String note = 'hindi pa nabubuksan';

  double _zAsk = double.infinity;
  double _zChat = double.infinity;

  /// Pinakamababang z para sa malinaw na tanong / para sa kahit anong mensahe.
  double get zAsk => _zAsk;
  double get zChat => _zChat;

  Int32List _ids = Int32List(0);
  Float32List _scale = Float32List(0);
  Float32List _bias = Float32List(0);
  Int8List _v = Int8List(0);
  int _dims = 0;
  Future<bool>? _opening;

  /// Buksan ang vectors para sa db na [version]. false = OFF.
  Future<bool> open(String version) => _opening ??= _open(version);

  Future<bool> _open(String version) async {
    try {
      final info = jsonDecode(await _info()) as Map<String, dynamic>;
      if (info['enabled'] != true) return _off('OFF (hindi pumasa sa bench o wala pa)');
      if (info['knowledge'] != version) return _off('OFF: vectors ng v${info['knowledge']}, db ay v$version');
      if (info['model'] != _model) return _off('OFF: ibang model (${info['model']})');
      final d = await _blob();
      final n = d.getInt32(4, Endian.little);
      final dims = d.getInt32(8, Endian.little);
      if (d.getUint32(0, Endian.little) != _magic || d.lengthInBytes != 12 + n * 12 + n * dims) {
        return _off('OFF: sira ang vectors.bin');
      }
      _ids = Int32List.fromList([for (var i = 0; i < n; i++) d.getInt32(12 + i * 4, Endian.little)]);
      _scale = Float32List.fromList([for (var i = 0; i < n; i++) d.getFloat32(12 + n * 4 + i * 4, Endian.little)]);
      _bias = Float32List.fromList([for (var i = 0; i < n; i++) d.getFloat32(12 + n * 8 + i * 4, Endian.little)]);
      _v = Int8List.sublistView(d, 12 + n * 12);
      _dims = dims;
      _zAsk = (info['z_ask'] as num).toDouble();
      _zChat = (info['z_chat'] as num).toDouble();
      note = 'ok · $n entry · z ${_zAsk.toStringAsFixed(1)} / ${_zChat.toStringAsFixed(1)}';
      return true;
    } catch (e) {
      debugPrint('KnowledgeVectors: $e');
      return _off('OFF: $e');
    }
  }

  bool _off(String why) {
    note = why;
    return false;
  }

  // Usapan tungkol sa sarili ("grabe ang trabaho ko") → hindi paglalarawan ng bagay.
  static final _personal = RegExp(
    r"""\b(?:i|im|ive|me|my|mine|myself|u|ur|ako|akong|ko|kong|akin|aking|sakin|kami|namin|kita|ikaw|ka|kang|mo|mong|sayo|kayo|niyo|ninyo|zoe|siya|sya|she|her|haha\w*|hehe\w*|huhu\w*|lol|omg|hays?|haays?|grabe|sana|pala|naman|nga|beh|bes|eh|po|opo|salamat|thanks?|sorry|please|pls|today|tonight|tomorrow|yesterday|lately|ngayon|kanina|bukas|kahapon|mamaya|tapos|lahat)\b|\b[a-z]+['’](?:m|ve|ll|d|re)\b|\bna-""",
    caseSensitive: false,
  );

  // Panlasa, presyo, biro, recipe → wala sa Zoe Knowledge.
  static final _taste = RegExp(
    r"""\b(?:best|better|favou?rite|fave|funniest|coolest|cutest|recommend\w*|suggest\w*|masarap|maganda(?:ng)?|pinakamagandang?|pinakagwapo\w*|murang?|mura|sulit|cheap(?:est)?|presyo|price|magkano|recipe|near me|malapit dito|lyrics|jokes?|rhyme|caption|pick ?up lines?|compatible|horoscope|kapalaran)\b""",
    caseSensitive: false,
  );

  /// Sulit bang hanapin sa kahulugan ang [text]? Pareho sa `worth()` ng
  /// build_knowledge_vectors.py (doon sinukat ang threshold).
  static bool worth(String text, {required bool asked}) =>
      !_taste.hasMatch(text) && (asked || (text.trim().split(RegExp(r'\s+')).length >= 3 && !_personal.hasMatch(text)));

  /// Mga pinakamalapit sa [text] na may z ≥ [min]. Walang laman = OFF o walang
  /// malapit. Hindi nagta-throw.
  Future<List<KnowledgeNear>> nearest(String text, {required String version, required bool asked, int k = 3}) async {
    try {
      if (!worth(text, asked: asked) || !await open(version)) return const [];
      final q = await _embed(text);
      if (q == null || q.length != _dims) return const [];
      final all = rank(q, k);
      final min = asked ? _zAsk : _zChat;
      return all.isEmpty || all.first.z < min ? const [] : all;
    } catch (e) {
      debugPrint('KnowledgeVectors.nearest: $e');
      return const [];
    }
  }

  /// Ranggo ng lahat ng entry sa vector na [q]; unang [k].
  @visibleForTesting
  List<KnowledgeNear> rank(Float32List q, int k) {
    final n = _ids.length;
    if (n == 0) return const [];
    final s = Float64List(n);
    var sum = 0.0, sq = 0.0;
    for (var i = 0, o = 0; i < n; i++, o += _dims) {
      var dot = 0.0;
      for (var d = 0; d < _dims; d++) {
        dot += q[d] * _v[o + d];
      }
      dot = dot * _scale[i] - _bias[i];
      s[i] = dot;
      sum += dot;
      sq += dot * dot;
    }
    final mean = sum / n;
    final std = math.sqrt(math.max(sq / n - mean * mean, 1e-18));
    final top = <KnowledgeNear>[];
    for (var i = 0; i < n; i++) {
      final z = (s[i] - mean) / std;
      if (top.length == k && z <= top.last.z) continue;
      // Puwedeng dalawang row ang isang entry (sagot + tanong) → ang mas malapit.
      final same = top.indexWhere((t) => t.id == _ids[i]);
      if (same >= 0) {
        if (top[same].z >= z) continue;
        top.removeAt(same);
      }
      var at = top.length;
      while (at > 0 && top[at - 1].z < z) {
        at--;
      }
      top.insert(at, KnowledgeNear(_ids[i], z));
      if (top.length > k) top.removeLast();
    }
    return top;
  }
}