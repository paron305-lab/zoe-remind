import 'package:zoe_remind/ai/knowledge/knowledge_compare.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_parts.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_search.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_shorthand.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_text.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Isang tanong na may nahanap na entry.
class KnowledgePiece {
  const KnowledgePiece({required this.part, required this.item, this.extra = const []});
  final KnowledgePart part;
  final KnowledgeItem item;

  /// Mga kaugnay na entry na idinadagdag sa paliwanag (isang tanong lang).
  final List<KnowledgeItem> extra;
}

/// Ang resulta ng [KnowledgeAnswerer]: ano ang nasagot at ano ang hindi.
class KnowledgeAnswer {
  const KnowledgeAnswer({required this.pieces, this.missing = const [], this.fixed = const {}, this.compared});

  final List<KnowledgePiece> pieces;

  /// Mga bahaging walang tiyak na sagot (salita ng user).
  final List<String> missing;

  /// Inayos na baybay: maling salita → tamang salita. May laman → "Baka ito…".
  final Map<String, String> fixed;

  /// Hatol ng paghahambing ("Mas malaki ang Canada kaysa China."), kung mayroon.
  final String? Function(ZoeLanguage lang)? compared;

  bool get isEmpty => pieces.isEmpty;
  KnowledgeItem get first => pieces.first.item;

  /// Lahat ng entry na ginamit.
  List<KnowledgeItem> get items => [
        for (final p in pieces) ...[p.item, ...p.extra],
      ];
}

/// Polish 2 — Sagot sa halo-halong tanong. Code lang; walang Qwen dito.
///
///   1. HATI    [KnowledgeParts]   "sino si rizal at kailan siya namatay?" → 2 tanong
///   2. HANAP   [KnowledgeRepo]    bawat tanong ay may sariling paghahanap;
///              [KnowledgeSpell]   maling baybay → inaayos ("photosynthsis")
///   3. SALAIN                     tiyak lang ("sure"); walang doble
///   4. SURIIN  [fits]             "kailan" → may petsa ba ang sagot? Wala → sinasabi
///                                 ni Zoe kung aling bahagi ang hindi pa niya alam
///   5. BUOD    [compose]          isang malinaw na paliwanag, walang source
///
/// Pagkatapos nito (Zoe Plus, kapag naka-ON ang InferenceConfig.knowledgeQwen):
/// ZoeSpeaker.explain (Qwen + LoRA) → KnowledgeChecker (Sandbox) → sagot.
class KnowledgeAnswerer {
  const KnowledgeAnswerer(this.repo);
  final KnowledgeRepo repo;

  /// Sagot kapag DALAWA o higit pa ang tanong, o may kuwento sa unahan.
  /// null = iisang karaniwang tanong, may personal na tanong, o walang tiyak
  /// na nahanap (→ dating daan).
  Future<KnowledgeAnswer?> mixed(String text) async {
    if (KnowledgeDetector.isCommand(text)) return null;
    final versus = await compare(text);
    if (versus != null) return versus;
    final parts = KnowledgeParts.split(text);
    if (parts.isEmpty) {
      // Walang tanong na salita: "kabisera ng japan at china".
      if (KnowledgeDetector.read(text)?.personal ?? true) return null;
      final list = KnowledgeParts.lists(text);
      return list == null ? null : _pieces(list, allNeeded: true);
    }
    if (parts.length == 1) {
      if (parts.single.derived) return _pieces(parts);
      // Isang tanong: kuwento sa unahan, o listahan ("capital ng france at italy").
      final whole = KnowledgeDetector.read(text);
      final list = KnowledgeParts.lists(parts.single.text);
      if (list != null) {
        // 3+ sa listahan: sapat na ang dalawang may sagot; sasabihin ang kulang.
        final a = await _pieces(list, allNeeded: list.length == 2);
        if (a != null && a.pieces.length >= 2) return a;
      }
      if (whole != null && !whole.personal) return null;
      if (_plain(parts.single.text) == _plain(KnowledgeShorthand.expand(text)) && (whole?.personal ?? true)) return null;
      return _pieces(parts);
    }
    // May tanong tungkol sa sariling data ("…at ano ang wifi password ko?").
    if (parts.any((p) => KnowledgeDetector.read(p.text)?.personal ?? false)) return null;
    // Baka ang BAWAT tanong ay may listahan pa; hindi na hinahati nang mas maliit.
    return _pieces(parts);
  }

  Future<KnowledgeAnswer?> _pieces(List<KnowledgePart> parts, {bool allNeeded = false}) async {
    final pieces = <KnowledgePiece>[];
    final missing = <String>[];
    for (final p in parts) {
      var ask = KnowledgeDetector.read(p.text);
      if (ask == null && p.orElse != null) ask = KnowledgeDetector.read(p.orElse!);
      if (ask == null || ask.personal || (ask.advice && ask.care != null)) {
        missing.add(p.shown);
        continue;
      }
      var best = await _best(ask);
      if (best == null && p.orElse != null) {
        final again = KnowledgeDetector.read(p.orElse!);
        if (again != null) best = await _best(again);
      }
      if (best == null) {
        missing.add(p.shown);
        continue;
      }
      final (item, full) = best;
      if (pieces.any((x) => x.item.uid == item.uid)) {
        // Parehong entry ang sagot: nasagot na ba talaga nito ang bahaging ito?
        // Oo kapag nasa mga tanong ng entry ang LAHAT ng salita, o tugma ang uri.
        if (!full && !fits(ask.type, item, strict: true)) missing.add(p.shown);
        continue;
      }
      pieces.add(KnowledgePiece(part: p, item: item));
    }
    if (pieces.isEmpty || (allNeeded && (missing.isNotEmpty || pieces.length < 2))) return null;
    return KnowledgeAnswer(pieces: pieces, missing: missing);
  }

  /// Ang tiyak na sagot sa [ask] + kung nasa mga tanong ng entry ang lahat ng
  /// salita (≥ 2), o null.
  Future<(KnowledgeItem, bool)?> _best(KnowledgeAsk ask) async {
    final hits = await repo.search(ask, limit: 3);
    if (hits.isEmpty || !hits.first.sure) return null;
    final top = hits.first;
    final full = top.exact || (top.groups >= 2 && top.strong >= 0.99);
    if (full || fits(ask.type, top.item)) return (top.item, full);
    // Tamang paksa, maling uri ("kailan…" pero "ano" ang entry) → kapatid na entry.
    final sibling = await repo.byTopic(top.item.topic, ask.type!);
    if (sibling != null) return (sibling, true);
    for (final h in hits.skip(1)) {
      if (h.item.type == ask.type && h.coverage >= KnowledgeSearch.strictCoverage && h.strong >= KnowledgeSearch.strictCoverage) {
        return (h.item, false);
      }
    }
    return null;
  }

  /// Iisang paksa ba ang entry at ang [word]? ("earthquakes" → earthquake oo;
  /// "tesla" → tesla_coil hindi.)
  static bool _isAbout(String word, KnowledgeItem item) {
    final w = QueryTerms.fold(word);
    return item.topic.split('_').every((t) => t.length < 3 || t.startsWith(w) || w.startsWith(t));
  }

  static final _digit = RegExp(r'\d');

  /// SURIIN: sinasagot ba ng [item] ang uri ng tanong? "kailan" → dapat may
  /// petsa / numero. [strict] = para sa bahaging tumama sa entry na nagamit na:
  /// dapat tugma mismo ang uri.
  static bool fits(String? type, KnowledgeItem item, {bool strict = false}) {
    if (type == null || type == item.type) return true;
    if (type == 'when') return _digit.hasMatch('${item.aEn} ${item.moreEn ?? ''}');
    if (!strict) return true;
    return !const {'how', 'why', 'where', 'who'}.contains(type);
  }

  // ───────────────────────── paghahambing ─────────────────────────

  /// "mas malaki ba ang canada kaysa china?" → hatol ng code + ang dalawang
  /// datos. null = hindi paghahambing, o walang numero ang isa sa dalawa.
  Future<KnowledgeAnswer?> compare(String text) async {
    final q = KnowledgeCompare.read(KnowledgeShorthand.expand(text));
    if (q == null) return null;
    final a = await _measured(q.by, q.a);
    if (a == null) return null;
    final b = await _measured(q.by, q.b);
    if (b == null || a.$1.uid == b.$1.uid) return null;
    if (KnowledgeCompare.verdict(q, a.$2, b.$2, ZoeLanguage.english) == null) return null;
    return KnowledgeAnswer(
      pieces: [
        KnowledgePiece(part: KnowledgePart(q.a, q.a), item: a.$1),
        KnowledgePiece(part: KnowledgePart(q.b, q.b), item: b.$1),
      ],
      compared: (lang) => KnowledgeCompare.verdict(q, a.$2, b.$2, lang),
    );
  }

  Future<(KnowledgeItem, (double, String))?> _measured(CompareBy by, String name) async {
    for (final form in KnowledgeCompare.forms(by, name)) {
      final ask = KnowledgeDetector.read(form);
      if (ask == null) continue;
      final hits = await repo.search(ask, limit: 1);
      if (hits.isEmpty || !hits.first.exact) continue;
      final m = KnowledgeCompare.measure(by, hits.first.item.aEn);
      if (m != null) return (hits.first.item, m);
    }
    return null;
  }

  // ───────────────────────── maling baybay ─────────────────────────

  /// Walang nahanap → subukan ang tamang baybay. Laging "Baka ito…".
  Future<KnowledgeAnswer?> respelled(KnowledgeAsk ask) async {
    final spell = await repo.spell();
    if (spell == null) return null;
    final fixed = <String, String>{};
    final terms = <String>[];
    for (final t in ask.terms) {
      final f = spell.fix(t);
      if (f != null) fixed[t] = f;
      terms.add(f ?? t);
    }
    if (fixed.isEmpty) return null;
    var words = ask.query;
    for (final e in fixed.entries) {
      words = words.replaceAll(RegExp('\\b${RegExp.escape(e.key)}\\b'), e.value);
    }
    final hits = await repo.search(ask.respell(words, terms), limit: 2);
    if (hits.isEmpty) return null;
    final top = hits.first;
    if (!top.sure || top.strong < KnowledgeSearch.strictCoverage) return null;
    if (!top.exact && terms.length == 1 && !_isAbout(terms.single, top.item)) return null;
    return KnowledgeAnswer(
      pieces: [KnowledgePiece(part: KnowledgePart(words, ask.text), item: top.item)],
      fixed: fixed,
    );
  }

  // ───────────────────────── mas malinaw na paliwanag ─────────────────────────

  /// Hanggang ilang letra bago tumigil sa pagdadagdag ng kaugnay na entry.
  static const extraBelow = 260;
  static const maxExtra = 2;

  /// Uri ng entry na nakakatulong magpaliwanag (pinakamahalaga muna).
  static const _helpful = ['why', 'how', 'effects', 'compare'];

  /// Mga paksang puwedeng dagdagan. Heograpiya, tao at petsa ay sapat na ang
  /// diretsong sagot ("Tokyo ang kabisera ng Japan").
  static const _explainTypes = {'what', 'define', 'why', 'how', 'effects'};

  /// Mga kaugnay na entry para sa [item] (sagot sa [ask]): parehong subject,
  /// at nasa TANONG nila ang lahat ng salita ng user.
  Future<List<KnowledgeItem>> related(KnowledgeAsk ask, KnowledgeItem item, ZoeLanguage lang) async {
    if (!_explainTypes.contains(item.type)) return const [];
    if (const {'geography', 'language', 'math', 'algebra'}.contains(item.subject)) return const [];
    var room = extraBelow - item.answer(lang).length - (item.more(lang)?.length ?? 0);
    if (room <= 0) return const [];
    final hits = await repo.search(ask, limit: 12);
    final topic = item.topic.split('_').toSet();
    final ok = [
      for (final h in hits)
        if (h.item.uid != item.uid &&
            h.item.subject == item.subject &&
            h.coverage >= 0.99 &&
            h.strong >= 0.99 &&
            h.item.asOf == null &&
            _helpful.contains(h.item.type) &&
            !KnowledgeSearch.unnamedScope(h.item.uid, ask.text) &&
            h.item.topic.split('_').any(topic.contains))
          h.item,
    ]..sort((a, b) => _helpful.indexOf(a.type).compareTo(_helpful.indexOf(b.type)));
    final out = <KnowledgeItem>[];
    for (final x in ok) {
      if (out.length == maxExtra) break;
      final text = x.answer(lang);
      if (text.length > room + 60) continue;
      if ([item, ...out].any((y) => overlap(y.answer(lang), text) > 0.6)) continue;
      out.add(x);
      room -= text.length;
      if (room <= 0) break;
    }
    return out;
  }

  /// Bahagi ng mga salita ng [b] na nasa [a] na (0–1). Para hindi maulit.
  static double overlap(String a, String b) {
    final x = {for (final w in QueryTerms.tokens(a)) if (w.length > 3) w};
    final y = {for (final w in QueryTerms.tokens(b)) if (w.length > 3) w};
    if (y.isEmpty) return 1;
    return y.where(x.contains).length / y.length;
  }

  // ───────────────────────── buod ─────────────────────────

  /// Ang text ng sagot: bawat tanong ay isang talata, walang source.
  static String compose(KnowledgeAnswer a, ZoeLanguage lang) {
    final single = a.pieces.length == 1 && a.missing.isEmpty;
    final out = <String>[];
    void add(String? s) {
      if (s == null) return;
      final t = KnowledgeText.clean(s);
      if (t.isNotEmpty && !out.contains(t)) out.add(t);
    }

    add(a.compared?.call(lang));
    for (final p in a.pieces) {
      add(p.item.answer(lang));
      if (single) add(p.item.more(lang));
      for (final x in p.extra) {
        add(x.answer(lang));
      }
    }
    if (a.missing.isNotEmpty) out.add(missingLine(a.missing, lang));
    return out.join('\n\n');
  }

  static String missingLine(List<String> missing, ZoeLanguage lang) {
    final q = missing.map((m) => '"$m"').join(', ');
    return switch (lang) {
      ZoeLanguage.english => "I don't know this part yet: $q",
      _ => 'Hindi ko pa alam ang bahaging ito: $q',
    };
  }

  static String _plain(String s) => s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
}
