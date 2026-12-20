/// H6b — Mga tanong na hindi nasagot ng Zoe Knowledge (RAM lang, para sa
/// Developer › 23). Hindi sine-save sa database; nawawala kapag sinara ang app.
class KnowledgeMiss {
  const KnowledgeMiss(this.question, this.at, {this.closest, this.maybe = false});
  final String question;
  final DateTime at;

  /// Pinakamalapit na entry (kahit hindi sigurado), o null.
  final String? closest;

  /// Ipinakita bilang "Baka ito…" (hindi sigurado).
  final bool maybe;
}

class KnowledgeMisses {
  KnowledgeMisses._();

  static const keep = 30;
  static final _items = <KnowledgeMiss>[];

  static List<KnowledgeMiss> get recent => List.unmodifiable(_items.reversed);

  static void record(String question, {String? closest, bool maybe = false, DateTime? at}) {
    final q = question.trim();
    if (q.isEmpty) return;
    _items.removeWhere((m) => m.question == q);
    _items.add(KnowledgeMiss(q, at ?? DateTime.now(), closest: closest, maybe: maybe));
    if (_items.length > keep) _items.removeAt(0);
  }

  static void clear() => _items.clear();
}