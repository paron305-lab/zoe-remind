import 'dart:typed_data';

import 'package:zoe_remind/ai/knowledge/knowledge_search.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/stemmer.dart';

/// H6b — Kapalit ng `entries_fts` kapag walang FTS4 ang SQLite
/// ("no such module: fts4" — ang SQLite ng `flutter test` sa Windows).
/// Sa phone (Android) laging FTS4 ang ginagamit; para ito sa test sa PC.
///
/// Ginagawa ang parehong 4 na column ng build_knowledge_db.py (q, k, s, a)
/// mula sa `entries` (questions, keywords, topic, a_en, a_tl), hinahati sa
/// salita gaya ng tokenizer na `unicode61 remove_diacritics=1`, at gumagawa ng
/// parehong `matchinfo('pcnalx')` blob — kaya PAREHO ang iskor ng
/// [KnowledgeSearch.score] sa FTS4 at dito (tingnan ang knowledge_db_test).
class KnowledgeMemoryIndex {
  KnowledgeMemoryIndex._(this._ids, this._lengths, this._vocab, this._avg, this._questions);

  static const columns = 4; // q, k, s, a

  /// docid bawat row (ayon sa docid, gaya ng FTS).
  final List<int> _ids;

  /// Bilang ng salita bawat row × column.
  final List<List<int>> _lengths;

  /// Bawat column: salita → {row index: ilang beses}.
  final List<Map<String, Map<int, int>>> _vocab;

  /// Mga salita ng [_vocab] na nakaayos, bawat column (para sa prefix).
  late final List<List<String>> _sorted = [for (final v in _vocab) v.keys.toList()..sort()];

  /// Karaniwang bilang ng salita bawat column (gaya ng FTS4 'a').
  final List<int> _avg;

  /// docid → mga tanong ng entry (isa bawat linya).
  final Map<int, String> _questions;

  /// Mga tanong ng [ids] — para sa eksaktong tugma, nang hindi na bumabalik sa db.
  Map<int, String> questionsOf(List<int> ids) => {for (final id in ids) id: _questions[id] ?? ''};

  int get rowCount => _ids.length;

  /// Mula sa mga row ng `entries`: id, questions, keywords, topic, a_en, a_tl.
  static KnowledgeMemoryIndex build(List<Map<String, Object?>> rows) {
    final sorted = [...rows]..sort((a, b) => (a['id']! as int).compareTo(b['id']! as int));
    final ids = <int>[];
    final lengths = <List<int>>[];
    final vocab = List.generate(columns, (_) => <String, Map<int, int>>{});
    final totals = List.filled(columns, 0);
    final stems = <String, String>{};
    for (final r in sorted) {
      final row = ids.length;
      ids.add(r['id']! as int);
      final cols = columnTexts(
        questions: '${r['questions'] ?? ''}',
        keywords: '${r['keywords'] ?? ''}',
        topic: '${r['topic'] ?? ''}',
        aEn: '${r['a_en'] ?? ''}',
        aTl: '${r['a_tl'] ?? ''}',
        stems: stems,
      );
      final lens = <int>[];
      for (var c = 0; c < columns; c++) {
        final toks = ftsTokens(cols[c]);
        lens.add(toks.length);
        totals[c] += toks.length;
        final v = vocab[c];
        for (final t in toks) {
          final m = v.putIfAbsent(t, () => <int, int>{});
          m[row] = (m[row] ?? 0) + 1;
        }
      }
      lengths.add(lens);
    }
    final n = ids.length;
    // FTS4: (kabuuan + n/2) / n (integer).
    final avg = [for (final t in totals) n == 0 ? 0 : (t + n ~/ 2) ~/ n];
    return KnowledgeMemoryIndex._(ids, lengths, vocab, avg, {
      for (final r in sorted) r['id']! as int: '${r['questions'] ?? ''}',
    });
  }

  /// Ang 4 na column, gaya ng `index_row` ng build_knowledge_db.py.
  static List<String> columnTexts({
    required String questions,
    required String keywords,
    required String topic,
    required String aEn,
    required String aTl,
    Map<String, String>? stems,
  }) {
    final forms = [
      for (final l in questions.split('\n'))
        if (l.trim().isNotEmpty) l.trim(),
    ];
    final keys = [
      for (final k in keywords.split(' | '))
        if (k.trim().isNotEmpty) k.trim(),
      topic.replaceAll('_', ' '),
    ];
    final answers = [aEn.trim(), aTl.trim()];
    return [
      forms.join(' . '),
      keys.join(' . '),
      stemsOf([...forms, ...keys], stems),
      '${answers.join(' . ')} . ${stemsOf(answers, stems)}',
    ];
  }

  /// = `stems_of` ng build_knowledge_db.py: mga ugat na iba sa token, walang ulit.
  /// [cache]: salita → ugat, para isang beses lang kunin ang ugat ng bawat salita sa [build].
  static String stemsOf(List<String> texts, [Map<String, String>? cache]) {
    final out = <String>{};
    for (final t in texts) {
      for (final tok in ftsTokens(t)) {
        final s = cache == null ? Stemmer.stem(tok) : cache[tok] ??= Stemmer.stem(tok);
        if (s != tok) out.add(s);
      }
    }
    return out.join(' ');
  }

  static final _split = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Gaya ng `unicode61 remove_diacritics=1`: maliit na titik, walang tuldik,
  /// letra at numero lang.
  static List<String> ftsTokens(String text) {
    final t = QueryTerms.fold(text);
    final out = <String>[];
    var start = -1;
    var ascii = true;
    // Sa ASCII muna naghahati (mabilis); ang unicode na RegExp ay para lang sa
    // pirasong may ibang letra ("—", "₱", "Tsina（中国）").
    void close(int end) {
      if (start < 0) return;
      final part = t.substring(start, end);
      if (ascii) {
        out.add(part);
      } else {
        out.addAll(part.split(_split).where((x) => x.isNotEmpty));
      }
      start = -1;
      ascii = true;
    }

    for (var i = 0; i < t.length; i++) {
      final c = t.codeUnitAt(i);
      final word = c >= 0x80 || (c >= 0x61 && c <= 0x7a) || (c >= 0x30 && c <= 0x39) || (c >= 0x41 && c <= 0x5a);
      if (!word) {
        close(i);
        continue;
      }
      if (start < 0) start = i;
      if (c >= 0x80) ascii = false;
    }
    close(t.length);
    return out;
  }

  /// Mga row na tumama sa [q] at ang `matchinfo('pcnalx')` ng bawat isa
  /// (ayon sa docid, hanggang [limit]).
  List<(int, Uint8List)> match(KnowledgeQuery q, {int limit = 3000}) {
    final phrases = q.match.split(' OR ');
    final p = phrases.length;
    final hits = <List<Map<int, int>>>[
      for (final ph in phrases) [for (var c = 0; c < columns; c++) _hits(ph, c)],
    ];
    // Mga row na tumama, ayon sa docid (bitmap — walang sort).
    final marked = Uint8List(_ids.length);
    for (final byCol in hits) {
      for (final m in byCol) {
        for (final row in m.keys) {
          marked[row] = 1;
        }
      }
    }
    // Pareho sa lahat ng row: p, c, n, avg at (kabuuan, bilang ng row) bawat phrase × column.
    final size = 3 + columns + columns + 3 * p * columns;
    final base = Uint32List(size);
    base[0] = p;
    base[1] = columns;
    base[2] = _ids.length;
    base.setAll(3, _avg);
    const xBase = 3 + 2 * columns;
    for (var ph = 0; ph < p; ph++) {
      for (var c = 0; c < columns; c++) {
        final m = hits[ph][c];
        final o = xBase + 3 * (ph * columns + c);
        base[o + 1] = m.values.fold<int>(0, (a, b) => a + b);
        base[o + 2] = m.length;
      }
    }
    final out = <(int, Uint8List)>[];
    final blobs = List<Uint32List?>.filled(_ids.length, null);
    for (var row = 0; row < marked.length && out.length < limit; row++) {
      if (marked[row] == 0) continue;
      final b = Uint32List.fromList(base)..setAll(3 + columns, _lengths[row]);
      blobs[row] = b;
      out.add((_ids[row], b.buffer.asUint8List()));
    }
    // Ang bilang ng tama: diretso mula sa listahan ng bawat salita.
    for (var ph = 0; ph < p; ph++) {
      for (var c = 0; c < columns; c++) {
        final o = xBase + 3 * (ph * columns + c);
        hits[ph][c].forEach((row, n) => blobs[row]?[o] = n);
      }
    }
    return out;
  }

  /// "kabisera*" → lahat ng salitang nagsisimula sa "kabisera"; "capital" → eksakto.
  Map<int, int> _hits(String phrase, int column) {
    final prefix = phrase.endsWith('*');
    final term = QueryTerms.fold(prefix ? phrase.substring(0, phrase.length - 1) : phrase).trim();
    final v = _vocab[column];
    if (!prefix) return v[term] ?? const {};
    // Nakaayos ang mga salita → binary search, hindi lahat ng salita sa db.
    final keys = _sorted[column];
    var lo = 0, hi = keys.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (keys[mid].compareTo(term) < 0) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final out = <int, int>{};
    for (var i = lo; i < keys.length && keys[i].startsWith(term); i++) {
      v[keys[i]]!.forEach((row, n) => out[row] = (out[row] ?? 0) + n);
    }
    return out;
  }
}