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
  KnowledgeMemoryIndex._(this._ids, this._lengths, this._vocab, this._avg);

  static const columns = 4; // q, k, s, a

  /// docid bawat row (ayon sa docid, gaya ng FTS).
  final List<int> _ids;

  /// Bilang ng salita bawat row × column.
  final List<List<int>> _lengths;

  /// Bawat column: salita → {row index: ilang beses}.
  final List<Map<String, Map<int, int>>> _vocab;

  /// Karaniwang bilang ng salita bawat column (gaya ng FTS4 'a').
  final List<int> _avg;

  int get rowCount => _ids.length;

  /// Mula sa mga row ng `entries`: id, questions, keywords, topic, a_en, a_tl.
  static KnowledgeMemoryIndex build(List<Map<String, Object?>> rows) {
    final sorted = [...rows]..sort((a, b) => (a['id']! as int).compareTo(b['id']! as int));
    final ids = <int>[];
    final lengths = <List<int>>[];
    final vocab = List.generate(columns, (_) => <String, Map<int, int>>{});
    final totals = List.filled(columns, 0);
    for (final r in sorted) {
      final row = ids.length;
      ids.add(r['id']! as int);
      final cols = columnTexts(
        questions: '${r['questions'] ?? ''}',
        keywords: '${r['keywords'] ?? ''}',
        topic: '${r['topic'] ?? ''}',
        aEn: '${r['a_en'] ?? ''}',
        aTl: '${r['a_tl'] ?? ''}',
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
    return KnowledgeMemoryIndex._(ids, lengths, vocab, avg);
  }

  /// Ang 4 na column, gaya ng `index_row` ng build_knowledge_db.py.
  static List<String> columnTexts({
    required String questions,
    required String keywords,
    required String topic,
    required String aEn,
    required String aTl,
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
      stemsOf([...forms, ...keys]),
      '${answers.join(' . ')} . ${stemsOf(answers)}',
    ];
  }

  /// = `stems_of` ng build_knowledge_db.py: mga ugat na iba sa token, walang ulit.
  static String stemsOf(List<String> texts) {
    final out = <String>{};
    for (final t in texts) {
      for (final tok in QueryTerms.tokens(t)) {
        final s = Stemmer.stem(tok);
        if (s != tok) out.add(s);
      }
    }
    return out.join(' ');
  }

  static final _split = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Gaya ng `unicode61 remove_diacritics=1`: maliit na titik, walang tuldik,
  /// letra at numero lang.
  static List<String> ftsTokens(String text) =>
      QueryTerms.fold(text).split(_split).where((t) => t.isNotEmpty).toList();

  /// Mga row na tumama sa [q] at ang `matchinfo('pcnalx')` ng bawat isa
  /// (ayon sa docid, hanggang [limit]).
  List<(int, Uint8List)> match(KnowledgeQuery q, {int limit = 3000}) {
    final phrases = q.match.split(' OR ');
    final p = phrases.length;
    // hits[phrase][column] = {row: bilang}
    final hits = <List<Map<int, int>>>[
      for (final ph in phrases) [for (var c = 0; c < columns; c++) _hits(ph, c)],
    ];
    final rows = <int>{};
    for (final byCol in hits) {
      for (final m in byCol) {
        rows.addAll(m.keys);
      }
    }
    final ordered = rows.toList()..sort();
    final totals = [
      for (final byCol in hits)
        [for (final m in byCol) m.values.fold<int>(0, (a, b) => a + b)],
    ];
    final out = <(int, Uint8List)>[];
    for (final row in ordered.take(limit)) {
      final size = 3 + columns + columns + 3 * p * columns;
      final b = ByteData(size * 4);
      var i = 0;
      void put(int v) => b.setUint32(4 * i++, v, Endian.host);
      put(p);
      put(columns);
      put(_ids.length);
      for (var c = 0; c < columns; c++) {
        put(_avg[c]);
      }
      for (var c = 0; c < columns; c++) {
        put(_lengths[row][c]);
      }
      for (var ph = 0; ph < p; ph++) {
        for (var c = 0; c < columns; c++) {
          final m = hits[ph][c];
          put(m[row] ?? 0);
          put(totals[ph][c]);
          put(m.length);
        }
      }
      out.add((_ids[row], b.buffer.asUint8List()));
    }
    return out;
  }

  /// "kabisera*" → lahat ng salitang nagsisimula sa "kabisera"; "capital" → eksakto.
  Map<int, int> _hits(String phrase, int column) {
    final prefix = phrase.endsWith('*');
    final term = QueryTerms.fold(prefix ? phrase.substring(0, phrase.length - 1) : phrase).trim();
    final v = _vocab[column];
    if (!prefix) return Map.of(v[term] ?? const {});
    final out = <int, int>{};
    for (final e in v.entries) {
      if (!e.key.startsWith(term)) continue;
      e.value.forEach((row, n) => out[row] = (out[row] ?? 0) + n);
    }
    return out;
  }
}