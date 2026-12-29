import 'package:zoe_remind/rag/query_terms.dart';

/// Polish 2 — Maling baybay sa tanong ("photosynthsis", "infltion"). PURE.
///
/// Ang mga salita ng Zoe Knowledge mismo ang diksyunaryo ([KnowledgeSpell.from]).
/// Isang letra lang ang puwedeng mali (dalawa kapag ≥ 9 letra), pareho ang
/// unang letra, at iisa lang dapat ang pinakamalapit. Ang nahanap gamit ang
/// inayos na salita ay laging "Baka ito…" — hindi kailanman tiyak.
class KnowledgeSpell {
  KnowledgeSpell(Map<String, int> words) : _words = words {
    for (final w in words.keys) {
      (_byFirst[w.codeUnitAt(0)] ??= []).add(w);
    }
  }

  /// Mula sa mga tanong + keywords ng db.
  factory KnowledgeSpell.from(Iterable<String> texts) {
    final count = <String, int>{};
    for (final t in texts) {
      for (final w in QueryTerms.fold(t.toLowerCase()).split(_split)) {
        if (w.length >= minLength) count[w] = (count[w] ?? 0) + 1;
      }
    }
    return KnowledgeSpell(count);
  }

  static final _split = RegExp(r'[^a-z]+');
  static const minLength = 4;

  final Map<String, int> _words;
  final _byFirst = <int, List<String>>{};

  int get length => _words.length;

  /// Kilala ba ang [word] (o simula ng kilalang salita)?
  bool knows(String word) => _words.containsKey(word) || (_byFirst[word.codeUnitAt(0)] ?? const []).any((w) => w.startsWith(word));

  /// Ang tamang baybay ng [word], o null (kilala na / walang malapit / malabo).
  String? fix(String word) {
    final w = QueryTerms.fold(word.toLowerCase());
    if (w.length < minLength || !RegExp(r'^[a-z]+$').hasMatch(w) || knows(w)) return null;
    final max = w.length >= 9 ? 2 : 1;
    String? best;
    var bestD = max + 1;
    var tie = false;
    for (final c in _byFirst[w.codeUnitAt(0)] ?? const <String>[]) {
      if ((c.length - w.length).abs() > max) continue;
      final d = _distance(w, c, max);
      if (d > max || d > bestD) continue;
      if (d < bestD) {
        best = c;
        bestD = d;
        tie = false;
      } else if (_words[c]! > _words[best]! * 3) {
        best = c; // mas karaniwan nang malayo
        tie = false;
      } else if (_words[best]! <= _words[c]! * 3) {
        tie = true;
      }
    }
    return tie ? null : best;
  }

  /// Damerau–Levenshtein (kasama ang nagkapalit na magkatabing letra).
  static int _distance(String a, String b, int max) {
    var before = List<int>.filled(b.length + 1, 0);
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, i);
      var low = i;
      for (var j = 1; j <= b.length; j++) {
        final same = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1);
        var v = prev[j - 1] + (same ? 0 : 1);
        if (prev[j] + 1 < v) v = prev[j] + 1;
        if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
        if (i > 1 && j > 1 && a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) && a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1)) {
          if (before[j - 2] + 1 < v) v = before[j - 2] + 1;
        }
        cur[j] = v;
        if (v < low) low = v;
      }
      if (low > max) return max + 1;
      before = prev;
      prev = cur;
    }
    return prev[b.length];
  }
}
