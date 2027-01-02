import 'dart:convert';

/// Polish 2 — Hihintayin ba si Qwen bago sumagot si Zoe? PURE (RAM lang; ang
/// tumatawag ang nagse-save ng [export]).
///
/// Isang sagot lang ang lumalabas sa chat; hindi na ito pinapalitan pagkatapos.
/// Kaya may dalawang pagpipilian lang bawat mensahe:
///   • hintayin si Qwen ("typing…") hanggang sa limit, o
///   • script line agad.
/// Kapag [maxMisses] na magkasunod na inabot ng limit si Qwen, mabagal ang
/// phone para sa limit na iyon → script agad. Kapag nakasagot siya nang mabilis,
/// bukas ulit.
///
/// chat-2: kusang umaangkop sa bilis ng phone (walang kailangang i-setting).
///   • Dalawang limit: damdamin (maikli) at usapan (mas mahaba). Mabilis na
///     phone → Qwen sa dalawa; katamtaman → usapan lang; mabagal → script.
///   • Sagot na umabot nang matagal sa mahabang limit → miss na rin sa maikli
///     (hindi na kailangang maghintay ang user para malaman iyon).
///   • Sarado na → susubok ulit tuwing ika-[retryEvery] mensahe (baka mainit
///     o abala lang ang phone kanina).
///   • Hindi binibilang ang unang sagot habang nilo-load pa ang model ([cold]).
///   • Naaalala kahit isara ang app ([export] / [restore]).
class SpeakGate {
  SpeakGate();

  /// Ang ginagamit ng app (iisa kahit isara at buksan ang chat).
  static final instance = SpeakGate();

  static const maxMisses = 2;
  static const retryEvery = 6;

  /// Ilang huling sagot ang pinagkukunan ng [typical].
  static const _keep = 5;

  final _misses = <Duration, int>{};
  final _skips = <Duration, int>{};
  final _took = <Duration>[];

  /// Hintayin pa ba si Qwen kapag [limit] ang pinakamatagal na hintay?
  /// Tawagin nang isang beses bawat sagot (binibilang ang mga nilaktawan).
  bool open(Duration limit) {
    if (!closed(limit)) return true;
    final n = (_skips[limit] ?? 0) + 1;
    if (n < retryEvery) {
      _skips[limit] = n;
      return false;
    }
    _skips[limit] = 0;
    return true; // isang subok ulit
  }

  /// Sarado ba ngayon? (Walang binibilang; para sa Developer.)
  bool closed(Duration limit) => (_misses[limit] ?? 0) >= maxMisses;

  /// Karaniwang tagal ng sagot ni Qwen (gitna ng huling [_keep]), o null.
  Duration? get typical {
    if (_took.isEmpty) return null;
    final sorted = [..._took]..sort();
    return sorted[sorted.length ~/ 2];
  }

  /// Itala ang isang hintay: gaano katagal ([took]) at kung inabot ang [limit].
  void record(Duration limit, {required Duration took, required bool timedOut, bool cold = false}) {
    if (cold && timedOut) return; // nilo-load pa ang model → hindi sukatan
    if (!cold) {
      _took.add(took);
      if (_took.length > _keep) _took.removeAt(0);
    }
    if (timedOut) {
      _misses[limit] = (_misses[limit] ?? 0) + 1;
      return;
    }
    _misses.removeWhere((l, _) => took <= l);
    _skips.removeWhere((l, _) => took <= l);
    if (cold) return;
    // Umabot, pero mas matagal kaysa sa isang mas maikling limit.
    for (final l in _known) {
      if (l < limit && took > l) _misses[l] = (_misses[l] ?? 0) + 1;
    }
  }

  /// Mga limit na ginagamit ng chat (para malaman ang maikli mula sa mahaba).
  final _known = <Duration>{};
  void use(Iterable<Duration> limits) => _known.addAll(limits);

  void reset() {
    _misses.clear();
    _skips.clear();
    _took.clear();
  }

  /// Isang linya para sa Developer: "damdamin: hinihintay · usapan: script (mabagal) · karaniwan 9.2s".
  String describe({required Duration feeling, required Duration talk}) {
    String one(Duration l) => closed(l) ? 'script agad (mabagal)' : 'hinihintay hanggang ${l.inSeconds}s';
    final t = typical;
    return 'damdamin: ${one(feeling)} · usapan: ${one(talk)} · karaniwang sagot: '
        '${t == null ? 'wala pang sukat' : '${(t.inMilliseconds / 1000).toStringAsFixed(1)}s'}';
  }

  /// Para ma-save: `{"miss": {"8000": 2}, "took": [6100, …]}`.
  String export() => jsonEncode({
        'miss': {for (final e in _misses.entries) '${e.key.inMilliseconds}': e.value},
        'took': [for (final t in _took) t.inMilliseconds],
      });

  /// Ibalik ang naka-save. Wala o sira → walang laman (hihintayin si Qwen).
  void restore(String? raw) {
    if (raw == null || raw.isEmpty) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      reset();
      (m['miss'] as Map<String, dynamic>).forEach((k, v) => _misses[Duration(milliseconds: int.parse(k))] = v as int);
      for (final t in m['took'] as List<dynamic>) {
        _took.add(Duration(milliseconds: t as int));
      }
    } catch (_) {
      reset();
    }
  }
}

/// chat-2 — Sino ang sumagot sa huling mga mensahe, at gaano katagal (para sa
/// Developer › 14). RAM lang: nawawala pagsara ng app, hindi ipinapadala.
class SpeakLog {
  SpeakLog._();

  static const max = 30;
  static final List<String> rows = [];

  static void add(String row) {
    rows.add(row);
    if (rows.length > max) rows.removeAt(0);
  }
}