import 'dart:typed_data';

import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/episode_rules.dart';
import 'package:zoe_remind/memory/plan_nudger.dart';
import 'package:zoe_remind/rag/history_query.dart';
import 'package:zoe_remind/rag/hybrid_fusion.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Z4b — paano GINAGAMIT ni Zoe ang mga episode (buod ng usapan bawat araw).
/// Pure (walang database) → `flutter test test/memory/episode_recall_test.dart`.
///
///   1. [isAsk] — "ano pinag-usapan natin kahapon?", "what did we talk about
///      last week?", "ano kwento ko nung Lunes?" → sagot mula sa episode
///      ([answer]). Gumagana sa Lite at Plus (walang Qwen).
///   2. [pick] — ang isang episode na isasama sa Context Pack bilang `[e1]`
///      (Plus): "kinakabahan pa rin ako sa math" → ang araw na nabanggit ang
///      exam / math. Kailangan ng tugma (paksa / event) AT salitang
///      pang-nakaraan, o malakas na tugma.
///   3. [packText] — ang linya ng `[e1]` (English, para kay Qwen).
///
/// Z4c: may buod si Qwen ([EpisodeSource.qwen]) → iyon ang nasa `[e1]` at sa
/// sagot. May e5 vector ang episode at ang mensahe → tugma rin ayon sa
/// kahulugan (cosine ≥ [semanticMin]).
class EpisodeRecall {
  EpisodeRecall._();

  /// Hanggang ilang araw pabalik ang hinahanapan ng `[e1]`.
  static const packDays = 60;

  /// Ilang araw ang ipinapakita sa sagot sa "ano pinag-usapan natin last week?".
  static const maxAnswerDays = 7;

  /// Pinakamahabang `[e1]` (letra). (Z4c: mas mahaba ang buod ni Qwen.)
  static const packChars = 160;

  /// Z4c: cosine (e5) para ituring na "tugma" ang episode at mensahe.
  /// Hula — ayusin ayon sa Developer › 17 "Subukan ang [e1]".
  static const semanticMin = 0.86;

  // ───────────────────────── 1. Tanong ─────────────────────────

  static RegExp _re(String s) => RegExp(s, caseSensitive: false);

  static final _talk = _re(
    r'\b(?:pinag-?usapan|napag-?usapan|pinagkwentuhan|pinagkuwentuhan|nagkwentuhan|nagkuwentuhan)\b'
    r'|\b(?:usapan|kwentuhan|kuwentuhan|chat)\s+(?:natin|namin|ko)\b'
    r'|\b(?:kinwento|kinuwento|ikinwento|ikinuwento|naikwento|naikuwento|sinabi|nasabi|nabanggit)\s+ko\s+(?:sa\s*(?:yo|iyo)|sayo|sa\s+iyo)\b'
    r'|\b(?:ano|anong|anu)\s+(?:ang\s+|yung\s+|ung\s+|mga\s+)?(?:kwento|kuwento)\s+ko\b'
    r'|\bwhat\s+did\s+(?:we|i)\s+(?:talk|chat)\s+about\b|\bwhat\s+were\s+we\s+talking\s+about\b'
    r'|\bwhat\s+did\s+i\s+(?:tell|say\s+to)\s+you\b'
    r'|\b(?:recap|summary|summarize)\b.*\b(?:chats?|talks?|conversations?|usapan)\b'
    r'|\bremember\s+what\s+(?:i|we)\s+(?:said|told|talked)\b',
  );

  /// Tanong ba ito (hindi kuwento)? "pinag-usapan natin yung exam diba" → hindi.
  static final _cue = _re(
    r'\b(?:ano|anong|anu|ano-ano|what|naalala|naaalala|natatandaan|tanda|remember|recap'
    r'|summary|summarize|buod|ikwento|ikuwento|alam\s+mo\s+ba)\b|\?',
  );

  /// "ano pinag-usapan natin kahapon?" → true.
  static bool isAsk(String lower) => _talk.hasMatch(lower) && _cue.hasMatch(lower);

  // ───────────────────────── 2. [e1] ─────────────────────────

  /// Salitang pang-nakaraan / tuloy-tuloy ("pa rin", "na naman").
  static final _past = _re(
    r'\b(?:kahapon|yesterday|kamakalawa|kanina|dati|noon|nung|noong|before|earlier|last\s+time'
    r'|last\s+week|the\s+other\s+day|pa\s+rin|pa\s+din|na\s+naman|ulit|still|again|anymore'
    r'|sabi\s+ko|nabanggit\s+ko|kinwento\s+ko|kinuwento\s+ko|i\s+told\s+you|i\s+said|i\s+mentioned'
    r'|pinag-?usapan|napag-?usapan|remember)\b',
  );

  /// Mga salitang hinahanapan ng tugma sa isang episode: paksa + event
  /// (susi at label, EN at TL).
  static List<String> searchTokensOf(Episode e) {
    final words = [
      ...e.topics,
      for (final ev in e.events) ...[
        ev.key,
        EpisodeRules.eventLabel(EpisodeEvent(ev.key), tagalog: false),
        EpisodeRules.eventLabel(EpisodeEvent(ev.key), tagalog: true),
      ],
    ];
    return QueryTerms.searchTokens(words.join(' '));
  }

  /// Ang `[e1]` para sa [message], o null.
  ///
  ///   • Mga kandidato: may buod, bago ngayon, hanggang [packDays] araw.
  ///   • May saklaw ang mensahe ("kahapon", "last week", "noong Lunes") →
  ///     doon lang; pinakamaraming tugma, o ang pinakabago kung walang tugma.
  ///   • Wala → tugma (bawat salitang tumama = 1, bawat parehong event = 2):
  ///     ≥ 2, o ≥ 1 na may salitang pang-nakaraan, o ≥ 1 at ≤ 3 araw pa lang.
  ///     Pantay → mas bago.
  ///
  /// [terms] = ang mga salita ng mensahe (ContextPack.termsOf). Ibinibigay ng
  /// ContextPack para iisang pagbasa lang.
  /// [vector] (Z4c) = e5 ng mensahe; tumama ang kahulugan (≥ [semanticMin]) = +1.
  static Episode? pick(
    String message,
    List<Episode> episodes, {
    required DateTime now,
    required List<TermGroup> terms,
    Float32List? vector,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final oldest = DateTime(today.year, today.month, today.day - packDays);
    final lower = message.toLowerCase();

    final pool = <(Episode, DateTime)>[];
    for (final e in episodes) {
      if (e.isEmpty) continue;
      final DateTime day;
      try {
        day = ZoeDate.parseKey(e.day);
      } catch (_) {
        continue;
      }
      if (!day.isBefore(today) || day.isBefore(oldest)) continue;
      pool.add((e, day));
    }
    if (pool.isEmpty) return null;

    final msgEvents = {for (final ev in EpisodeRules.eventsIn(message)) ev.key};
    int score(Episode e) {
      final tokens = searchTokensOf(e);
      var s = 0;
      for (final t in terms) {
        if (QueryTerms.groupIn(t, tokens)) s++;
      }
      for (final ev in e.events) {
        if (msgEvents.contains(ev.key)) s += 2;
      }
      if (similarity(vector, e) >= semanticMin) s++;
      return s;
    }

    final range = HistoryQuery.range(lower, now: now, strict: true);
    if (range != null) {
      final inRange = [
        for (final p in pool)
          if (!p.$2.isBefore(range.from) && !p.$2.isAfter(range.to)) p,
      ];
      if (inRange.isEmpty) return null;
      inRange.sort((a, b) {
        final s = score(b.$1).compareTo(score(a.$1));
        return s != 0 ? s : b.$2.compareTo(a.$2);
      });
      return inRange.first.$1;
    }

    final past = _past.hasMatch(lower);
    (Episode, DateTime, int)? best;
    for (final (e, day) in pool) {
      final s = score(e);
      if (s == 0) continue;
      final age = today.difference(day).inDays;
      final ok = s >= 2 || past || age <= 3;
      if (!ok) continue;
      if (best == null || s > best.$3 || (s == best.$3 && day.isAfter(best.$2))) {
        best = (e, day, s);
      }
    }
    return best?.$1;
  }

  /// Z4c: cosine ng [vector] (mensahe) at ng vector ng [e]. Wala / iba ang haba → 0.
  static double similarity(Float32List? vector, Episode e) {
    final v = e.vec;
    if (vector == null || v == null || v.length != vector.length) return 0;
    return HybridFusion.cosine(vector, v);
  }

  /// Ang linya ng `[e1]`:
  ///   "chat · yesterday · felt worried + tired · a fight, exam (was coming up) · talked about: math, mama"
  /// Lumang araw → ISO na petsa (para masuri ng Sandbox ang "noong Lunes").
  static String packText(Episode e, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    String when;
    try {
      final day = ZoeDate.parseKey(e.day);
      final diff = today.difference(day).inDays;
      when = e.scope == EpisodeScope.week
          ? 'week of ${e.day}'
          : diff == 1
              ? 'yesterday'
              : diff == 0
                  ? 'today'
                  : e.day;
    } catch (_) {
      when = e.day;
    }
    final felt = e.moods.isEmpty
        ? null
        : 'felt ${e.moods.map((m) => EpisodeRules.toneLabel(m.tone, tagalog: false)).join(' + ')}';
    // Z4c: buod ni Qwen (para sa user, kaya "you" / "ka").
    if (e.source == EpisodeSource.qwen) {
      var s = ['chat · $when', if (felt != null) felt, 'note to user: ${e.summary}'].join(' · ');
      if (s.length > packChars) s = '${s.substring(0, packChars - 1).trimRight()}…';
      return s;
    }
    final parts = <String>[
      'chat · $when',
      if (felt != null) felt,
      if (e.events.isNotEmpty)
        e.events
            .map((ev) => ev.upcoming
                ? '${EpisodeRules.eventLabel(EpisodeEvent(ev.key), tagalog: false)} (was coming up)'
                : EpisodeRules.eventLabel(ev, tagalog: false))
            .join(', '),
      if (e.topics.isNotEmpty) 'talked about: ${e.topics.join(', ')}',
    ];
    var s = parts.join(' · ');
    if (s.length > packChars) s = '${s.substring(0, packChars - 1).trimRight()}…';
    return s;
  }

  // ───────────────────────── 3. Sagot ─────────────────────────

  /// Sagot sa [isAsk]. Z4d: kasama ang weekly (scope week) — "Linggo ng Sep 7: …".
  ///
  /// [episodes] = mga araw na may buod sa saklaw (luma muna o kahit anong
  /// order — inaayos dito). [today] = buod ng usapan NGAYON (hindi naka-save,
  /// ginagawa on the fly) o null. [range] = saklaw ng tanong, o null (= ang
  /// pinakahuling araw).
  static String answer({
    required List<Episode> episodes,
    required DateTime now,
    required ZoeLanguage language,
    HistoryRange? range,
    EpisodeDraft? today,
  }) {
    final english = language == ZoeLanguage.english;
    // (araw, weekly ba, pangungusap)
    final items = <(DateTime, bool, String)>[];
    for (final e in episodes) {
      if (e.isEmpty) continue;
      try {
        final day = ZoeDate.parseKey(e.day);
        final week = e.scope == EpisodeScope.week;
        // Z4c: buod ni Qwen (nasa wika ng user noon) → mood + buod niya.
        final s = e.source == EpisodeSource.qwen
            ? [sentence(e.moods, const [], const [], english: english), e.summary.trim()]
                .where((x) => x.isNotEmpty)
                .join(' ')
            : sentence(e.moods, e.events, e.topics, english: english);
        items.add((day, week, s));
      } catch (_) {
        continue;
      }
    }
    final t = today;
    if (t != null && !t.isEmpty) {
      items.add((
        DateTime(now.year, now.month, now.day),
        false,
        sentence(t.moods, t.events, t.topics, english: english),
      ));
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));

    if (items.isEmpty) {
      final label = range == null ? '' : _rangeLabel(range, now, english: english);
      return english
          ? "I don't have any of our chats saved${label.isEmpty ? '' : ' for ${label.toLowerCase()}'} yet. 💜"
          : 'Wala pa akong natatandaang usapan natin${label.isEmpty ? '' : ' para sa ${label.toLowerCase()}'}. 💜';
    }

    // Walang saklaw → ang pinakahuling araw lang.
    final show = range == null ? [items.last] : items;
    if (show.length == 1) {
      final (day, week, s) = show.single;
      return '${_cap(_when(day, now, english: english, week: week))}: $s';
    }

    final shown = show.length > maxAnswerDays ? show.sublist(show.length - maxAnswerDays) : show;
    final more = show.length - shown.length;
    final head = english ? "Here's what we talked about:" : 'Ito ang mga napag-usapan natin:';
    final lines = [
      head,
      for (final (day, week, s) in shown) '• ${_cap(_when(day, now, english: english, week: week))}: $s',
      if (more > 0) english ? '…and $more more day${more == 1 ? '' : 's'}.' : '…at $more araw pa.',
    ];
    return lines.join('\n');
  }

  /// Naka-OFF ang long-term memory.
  static String offLine(ZoeLanguage language) => language == ZoeLanguage.english
      ? "Long-term memory is OFF, so I don't keep track of our chats. You can turn it on in Settings › Privacy & memory."
      : 'Naka-OFF ang long-term memory kaya hindi ko tinatandaan ang mga usapan natin. '
          'Puwede mo itong i-ON sa Settings › Privacy & memory.';

  /// Isang araw bilang pangungusap:
  ///   TL "Medyo pagod at kinakabahan ka. Nabanggit mo: nag-away, exam (paparating). Napag-usapan natin ang math, trabaho at mama."
  ///   EN "You felt tired and worried. You mentioned: a fight, exam (coming up). We talked about math, trabaho and mama."
  static String sentence(
    List<EpisodeMood> moods,
    List<EpisodeEvent> events,
    List<String> topics, {
    required bool english,
  }) {
    final parts = <String>[];
    if (moods.isNotEmpty) {
      final names = [for (final m in moods) EpisodeRules.toneLabel(m.tone, tagalog: !english)];
      final joined = _and(names, english: english);
      if (english) {
        parts.add('You felt $joined.');
      } else {
        parts.add(moods.first.tone.isDown && moods.first.tone != UserTone.sad
            ? 'Medyo $joined ka.'
            : '${_cap(joined)} ka.');
      }
    }
    if (events.isNotEmpty) {
      final labels = events.map((e) => EpisodeRules.eventLabel(e, tagalog: !english)).join(', ');
      parts.add(english ? 'You mentioned: $labels.' : 'Nabanggit mo: $labels.');
    }
    if (topics.isNotEmpty) {
      final joined = _and(topics, english: english);
      parts.add(english ? 'We talked about $joined.' : 'Napag-usapan natin ang $joined.');
    }
    return parts.join(' ');
  }

  // ───────────────────────── tulong ─────────────────────────

  static String _and(List<String> items, {required bool english}) {
    if (items.length <= 1) return items.join();
    final and = english ? 'and' : 'at';
    return '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';
  }

  static String _cap(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  /// "Kahapon (Dec 1)" · "Noong Lunes (Nov 30)" · "Ngayong araw" / EN.
  /// Z4d: weekly → "Linggo ng Sep 7" / "Week of Sep 7".
  static String _when(DateTime day, DateTime now, {required bool english, bool week = false}) {
    if (week) return english ? 'week of ${ZoeDate.short(day)}' : 'linggo ng ${ZoeDate.short(day)}';
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) return english ? 'today' : 'ngayong araw';
    final ago = PlanNudger.ago(day, now, english: english);
    final short = ZoeDate.short(day);
    return ago.contains(short) ? ago : '$ago ($short)';
  }

  static String _rangeLabel(HistoryRange r, DateTime now, {required bool english}) {
    final label = english ? r.en : r.tl;
    if (label.isNotEmpty) return label;
    if (r.isSingleDay) {
      final today = DateTime(now.year, now.month, now.day);
      if (r.from == today) return english ? 'today' : 'ngayong araw';
      return PlanNudger.ago(r.from, now, english: english);
    }
    return '${ZoeDate.short(r.from)}–${ZoeDate.short(r.to)}';
  }
}