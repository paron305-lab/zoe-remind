import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Polish 2 — Sandbox ng paliwanag ni Qwen sa Zoe Knowledge. PURE.
///
/// Ang [facts] (galing sa zoe_knowledge.db) ang tanging totoo. Bagsak ang sagot
/// kapag may isa man dito, at ang text ng db ang ipapakita:
///   number     numero na wala sa facts ("1861" → "1863")
///   dropped    nawala ang LAHAT ng numero ng facts
///   name       pangalan (malaking titik sa gitna) na wala sa facts o tanong
///   negation   nabaligtad ("hindi gumagana" → "gumagana")
///   drift      halos walang salitang galing sa facts
///   source     nagbanggit ng source o link
///   language / form / unsafe
class KnowledgeChecker {
  KnowledgeChecker._();

  static const maxChars = 700;
  static const minKept = 0.35;

  static final _number = RegExp(r'\d+(?:[.,]\d+)*');
  static final _word = RegExp(r"[\p{L}][\p{L}'’\-]*", unicode: true);
  static final _not = RegExp(
    r"\b(?:hindi|di|wala|walang|huwag|bawal|not|no|never|cannot|without|none)\b|n['’]t\b",
    caseSensitive: false,
  );
  static final _source = RegExp(
    r'\b(?:source|sources|according to|batay sa|pinagmulan|wikipedia|openstax)\b|https?:|www\.',
    caseSensitive: false,
  );
  static final _form = RegExp(r'```|^\s*#{1,6}\s|\*\*|<[a-z/]|\b(?:FACTS|QUESTION|TASK)\b|[\u3040-\u30ff\u4e00-\u9fff\uac00-\ud7af]', multiLine: true);
  static final _tl = RegExp(r'\b(?:ang|ng|mga|ay|sa|na|ito|kaya|para|may|kapag)\b', caseSensitive: false);
  static final _en = RegExp(r'\b(?:the|is|are|of|and|to|that|when|it|with|from)\b', caseSensitive: false);

  static String _norm(String n) => n.replaceAll(',', '').replaceAll(RegExp(r'\.0+$'), '');

  /// Mga code ng mali; walang laman = pasa.
  static List<String> check(
    String reply, {
    required String facts,
    required String question,
    required ZoeLanguage language,
  }) {
    final text = reply.trim();
    final out = <String>[];
    if (text.length < 20 || text.length > maxChars || _form.hasMatch(text)) out.add('form');
    // Putol ang huling pangungusap (naubusan ng token).
    if (text.isNotEmpty && !RegExp(r'''[.!?…)"'\u{1F300}-\u{1FAFF}\u2600-\u27BF\uFE0F]$''', unicode: true).hasMatch(text)) out.add('cut');
    if (_source.hasMatch(text)) out.add('source');
    if (HarmGuard.unsafeFact(text)) out.add('unsafe');

    final inFacts = {for (final m in _number.allMatches(facts)) _norm(m[0]!)};
    final allowed = {...inFacts, for (final m in _number.allMatches(question)) _norm(m[0]!)};
    final said = {for (final m in _number.allMatches(text)) _norm(m[0]!)};
    if (said.any((n) => !allowed.contains(n))) out.add('number');
    if (inFacts.isNotEmpty && said.intersection(inFacts).isEmpty) out.add('dropped');

    final known = {for (final w in QueryTerms.tokens('$facts $question')) w};
    if (_names(text).any((n) => !QueryTerms.tokens(n).every(known.contains))) out.add('name');

    if (_not.hasMatch(text) != _not.hasMatch(facts)) out.add('negation');

    final key = {for (final w in QueryTerms.tokens(facts)) if (w.length >= 5) w};
    if (key.isNotEmpty) {
      final now = {for (final w in QueryTerms.tokens(text)) w};
      if (key.where(now.contains).length / key.length < minKept) out.add('drift');
    }

    final tl = _tl.allMatches(text).length;
    final en = _en.allMatches(text).length;
    if (language == ZoeLanguage.english ? tl > en : tl == 0) out.add('language');
    return out;
  }

  /// Mga salitang may malaking titik na hindi simula ng pangungusap.
  static Iterable<String> _names(String text) sync* {
    for (final m in _word.allMatches(text)) {
      final w = m[0]!;
      if (w[0] == w[0].toLowerCase() || w == 'I') continue;
      final before = text.substring(0, m.start).trimRight();
      if (before.isEmpty || RegExp(r'[.!?…:"“(\n]$').hasMatch(before)) continue;
      yield w.replaceAll(RegExp(r"['’]s$"), '');
    }
  }
}
