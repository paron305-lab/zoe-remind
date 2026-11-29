import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/ai/parser/text_normalizer.dart';
import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// Isang balak na nakuha sa usapan (P2).
class PlanRead {
  const PlanRead({required this.text, required this.day, this.time});

  /// Ang bahaging balak lang, sa sariling salita ng user:
  /// "May nakita akong bagong store — gusto ko puntahan yun".
  final String text;

  /// Kailan (araw lang).
  final DateTime day;

  /// May oras ba ("bukas 7pm")? null = buong araw.
  final TimeOfDay? time;

  @override
  String toString() => 'PlanRead("$text", ${ZoeDate.key(day)}'
      '${time == null ? '' : ' ${ZoeDate.timeKey(time!)}'})';
}

/// P2 — mga balak na kusang natatandaan ni Zoe (walang "tandaan mo").
/// Pure (walang database) → `flutter test test/memory/plan_rules_test.dart`.
///
///   "alam mo zoe naglalakad ako may nakita akong bagong store, gusto ko
///    puntahan yun bukas"           → "May nakita akong bagong store — gusto ko puntahan yun" · bukas
///   "when I'm hungry I just grab some noodles but I forgot I need to do
///    groceries tomorrow"           → "I need to do groceries" · bukas
///   "kailangan kong magbayad ng kuryente sa Sabado" → Sabado
///   "pupunta ako sa mall mamayang gabi"             → ngayong araw
///
/// Dapat may DALAWA: (1) balak / pangangailangan ng USER mismo, at (2) kailan.
/// HINDI plan:
///   • walang kailan             "gusto ko subukan yung ramen someday" (v2)
///   • ngayon mismo              "kailangan ko mag-review ngayon"
///   • tanong                    "kailangan ko bang pumunta bukas?"
///   • tungkol sa iba            "si mama pupunta bukas"
///   • kung / sana / baka        "kung may pera ako bibili ako bukas"
///   • nakaraan                  "pumunta ako kahapon"
///   • hindi / ayaw              "hindi ako pupunta bukas"
///   • malabo                    "I'll do it later", "I'll call you later"
///   • karaniwang gawain ngayong araw  "kakain ako mamaya", "matutulog na ako mamaya"
/// Ang utos na gumawa ng reminder ("remind me…") ay reminder pa rin — ang
/// ChatRouter ang nagdedesisyon niyan bago tumingin dito.
class PlanRules {
  PlanRules._();

  /// Pinakamahabang plan text.
  static const maxLength = 160;

  /// Ilang salita ng naunang bahagi ang idinudugtong kapag "yun / doon / it"
  /// ang plan ("may nakita akong bagong store, gusto ko puntahan yun").
  static const contextWords = 8;

  /// Balak / pangangailangan ng USER (unang panauhan).
  /// Tagalog na kontemplatibo ("pupunta", "bibili", "maglilinis") + "ako".
  /// Ang group 1 ay para sa pag-uulit ng pantig (pu-punta, bi-bili).
  static final _cue = RegExp(
    r'\b(?:mag-?|ma|mang|i|pa)?([b-df-hj-np-tv-z]?[aeiou])\1[a-z]{2,}\s+(?:ako|kami)\b'
    r'|\bmag-?[a-z]{3,}\s+(?:ako|kami)\b'
    r'|\b(?:gusto|gustong|kailangan|kelangan|balak|plano|dapat|need)\s+ko(?:ng)?\b'
    r'|\bdapat\s+akong\b'
    r'|\bi\s+(?:really\s+|still\s+|also\s+|just\s+)?(?:need|have|got|want|plan|hope)\s+to\b'
    r'|\bi\s+(?:should|must|gotta|will)\b'
    r"|\bi['’]ll\b"
    r"|\b(?:i['’]m|im|i\s+am)\s+(?:going\s+to|gonna|planning\s+to|planning\s+on)\b",
  );

  /// Hindi balak: hindi / ayaw, kung / sana / baka, nakaraan.
  static final _notPlan = RegExp(
    r"\b(?:hindi|hinde|di|huwag|wag|ayoko|ayaw|won'?t|don'?t|didn'?t|can'?t|cannot|not|never"
    r'|kung|sana|if|baka|maybe|siguro|probably|might|wish'
    r'|kahapon|yesterday|kanina|earlier|noong|nung|dati|ago|last\s+(?:night|week|month))\b'
    r"|(?:^|\s)'di\b"
    r'|\bno\s+need\b',
  );

  /// Kay Zoe ang tinutukoy ("I'll call you later", "gusto kitang makita bukas").
  static final _toZoe = RegExp(r"\b(?:you|ya|kita|kitang|ikaw|sayo|sa'?yo|iyo)\b");

  /// Kailan — salita (ang petsa / oras ay hiwalay na tinitingnan).
  static final _whenWord = RegExp(
    r'\b(?:bukas|tomorrow|kinabukasan|mamaya|mamayang|tonight|later|today|ngayong|weekend'
    r'|next\s+week|this\s+week|susunod\s+na\s+linggo'
    r'|monday|tuesday|wednesday|thursday|friday|saturday|sunday'
    r'|lunes|martes|miyerkules|huwebes|biyernes|sabado|linggo)\b',
  );

  static final _weekend = RegExp(r'\b(?:this\s+)?weekend\b|\bngayong\s+weekend\b');

  /// Utos na gumawa ng item ("kailangan ko ng reminder bukas") → hindi plan
  /// (tatanungin pa rin kung reminder / task / note).
  static final _itemWord =
      RegExp(r'\b(?:reminders?|alarms?|paalala|remind|tasks?|to-?dos?|notes?|gawain)\b');

  /// Kailan na ngayong araw lang ("mamaya", "tonight") — walang ibang araw / petsa.
  static final _otherDay = RegExp(
    r'\b(?:bukas|tomorrow|kinabukasan|weekend|next\s+week|this\s+week|susunod\s+na\s+linggo'
    r'|monday|tuesday|wednesday|thursday|friday|saturday|sunday'
    r'|lunes|martes|miyerkules|huwebes|biyernes|sabado|linggo)\b',
  );

  /// Karaniwang gawain (hindi ipapaalala kapag ngayong araw din).
  static final _everyday = RegExp(
    r'\b(?:sleep|nap|rest|eat|shower|bathe|matulog|matutulog|umidlip|iidlip|magpahinga'
    r'|magpapahinga|kumain|kakain|maligo|maliligo|uuwi|umuwi)\b',
  );

  /// Hati ng mga bahagi ng kuwento (bantas at "pero / kasi / tapos / but…").
  static final _clauseBreak = RegExp(
    r'[.!?;,\n]+|\s+(?:pero|kaso|kasi|tapos|but|because|cause|so|and\s+then|then)\s+',
    caseSensitive: false,
  );

  /// Pambungad na tinatanggal ("alam mo zoe", "hey", "uy").
  static final _leadIn = RegExp(
    r'^(?:(?:alam\s+mo(?:\s+ba)?|zoe|hey|hi|hello|uy|oy|grabe|so|ay|teka|wait|oh|ok|okay|actually)\b[\s,!:]*)+',
    caseSensitive: false,
  );

  /// Salitang "yun / doon / it" → kailangan ang naunang bahagi para malinaw.
  static final _pointer =
      RegExp(r'\b(?:yun|yon|iyon|iyan|yan|doon|dun|don|there|it|that)\b', caseSensitive: false);

  /// Kailan, para tanggalin sa plan text ("… bukas", "… on Saturday 7pm").
  static final _whenStrip = RegExp(
    r'\s*\b(?:mamayang\s+(?:gabi|hapon|umaga|tanghali)|ngayong\s+(?:araw|gabi|hapon|umaga|tanghali'
    r'|linggo|weekend)|this\s+(?:weekend|week|morning|afternoon|evening)|later\s+today'
    r'|(?:sa\s+)?susunod\s+na\s+linggo|next\s+week|(?:sa\s+|this\s+)?weekend'
    r'|bukas(?:\s+ng\s+(?:umaga|hapon|gabi|tanghali))?|tomorrow(?:\s+(?:morning|afternoon|evening|night))?'
    r'|kinabukasan|mamayang|mamaya|tonight|later|today)\b'
    r'|\s*\b(?:on\s+|sa\s+|this\s+|next\s+|ngayong\s+)?(?:monday|tuesday|wednesday|thursday|friday'
    r'|saturday|sunday|lunes|martes|miyerkules|huwebes|biyernes|sabado|linggo)\b'
    r'|\s*\b(?:(?:at|by|sa|mga|ng)\s+)*\d{1,2}(?::\d{2})?\s*(?:am|pm|a\.m\.|p\.m\.)(?=\s|$|[,.!?])'
    r'|\s*\b(?:(?:sa|at|mga)\s+)?alas[\s-]*\d{1,2}(?::\d{2})?(?:\s+ng\s+(?:umaga|tanghali|hapon|gabi))?',
    caseSensitive: false,
  );

  /// Mga salitang balak lang (hindi laman) — para sa "malabo" na check.
  static const _cueWords = {
    'gusto', 'gustong', 'kailangan', 'kelangan', 'balak', 'plano', 'dapat', 'need', 'want',
    'plan', 'planning', 'hope', 'going', 'gonna', 'will', 'll', 'should', 'must', 'gotta',
    'got', 'have', 'am', 'im', 'kami', 'kong', 'akong', 'go', 'get', 'make', 'gagawin', 'gawin',
  };

  /// true = mukhang balak na may kailan (para sa ChatRouter — walang petsa).
  /// [lower] = maliit na titik, na-normalize na.
  static bool matches(String lower) => _find(lower) != null;

  /// Ang balak sa [text], o null. [now] = para sa "bukas", "sa Sabado".
  static PlanRead? read(String text, {required DateTime now}) {
    // Iisang string para sa pagbasa at sa plan text (pareho ang hati ng mga
    // bahagi); maliit na titik lang ang pagkakaiba.
    final display = TextNormalizer.normalize(text)
        .replaceAll(RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final lower = display.toLowerCase();
    final found = _find(lower);
    if (found == null) return null;

    // Kailan: sa bahaging may balak muna, saka sa buong mensahe.
    final today = ZoeDate.dayOnly(now);
    final clauseLower = found.clause;
    final time = WhenParser.time(clauseLower) ?? WhenParser.time(lower);
    var day = _day(clauseLower, now) ?? _day(lower, now);
    if (day == null && time != null) {
      day = ZoeDate.combine(today, time).isAfter(now) ? today : _plusDays(today, 1);
    }
    if (day == null || day.isBefore(today)) return null;
    // "kakain ako mamaya" — karaniwang gawain ngayong araw → hindi ipapaalala.
    if (ZoeDate.sameDay(day, today) && _everyday.hasMatch(clauseLower)) return null;

    final plan = _textFrom(display, found);
    if (plan.isEmpty) return null;
    return PlanRead(text: plan, day: day, time: time);
  }

  /// "Puntahan yun" mula sa "gusto ko puntahan yun" — para sa title ng reminder.
  static String title(String planText) {
    var s = planText.replaceFirst(
        RegExp(
          r"\b(?:gusto|gustong|kailangan|kelangan|balak|plano|dapat|need)\s+ko(?:ng)?\s+(?:na\s+|pa\s+|ring\s+|rin\s+)?"
          r"|\bdapat\s+akong\s+"
          r"|\bi\s+(?:really\s+|still\s+|also\s+|just\s+)?(?:need|have|got|want|plan|hope)\s+to\s+"
          r"|\bi\s+(?:should|must|gotta|will)\s+|\bi['’]ll\s+"
          r"|\b(?:i['’]m|im|i\s+am)\s+(?:going\s+to|gonna|planning\s+to|planning\s+on)\s+",
          caseSensitive: false,
        ),
        '');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    s = s.replaceAll(RegExp(r'^[\s,.:;—-]+|[\s,.:;—-]+$'), '');
    if (s.isEmpty) return planText;
    final out = s[0].toUpperCase() + s.substring(1);
    return out.length > 100 ? out.substring(0, 100) : out;
  }

  /// "bukas" / "mamaya" / "sa Sabado" / "sa Dec 5" (Tagalog) o
  /// "tomorrow" / "later today" / "on Saturday" / "on Dec 5" (English).
  /// May oras → "bukas, 7:00 PM".
  static String whenLabel(DateTime day, TimeOfDay? time,
      {required DateTime now, required bool english}) {
    final today = ZoeDate.dayOnly(now);
    final d = ZoeDate.dayOnly(day);
    final ahead = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
    final String label;
    if (ahead <= 0) {
      label = english ? 'later today' : 'mamaya';
    } else if (ahead == 1) {
      label = english ? 'tomorrow' : 'bukas';
    } else if (ahead < 7) {
      label = english ? 'on ${_enDays[d.weekday - 1]}' : 'sa ${_tlDays[d.weekday - 1]}';
    } else {
      label = english ? 'on ${ZoeDate.short(d)}' : 'sa ${ZoeDate.short(d)}';
    }
    return time == null ? label : '$label, ${ZoeDate.prettyTime(time)}';
  }

  static const _enDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  static const _tlDays = [
    'Lunes', 'Martes', 'Miyerkules', 'Huwebes', 'Biyernes', 'Sabado', 'Linggo',
  ];

  // ───────────────────────── loob ─────────────────────────

  /// Ang unang bahaging may balak + kailan na pumasa sa lahat ng check.
  /// Tanong ang bahagi ("kailangan ko bang pumunta bukas?") → hindi plan.
  /// Bahagi lang ang tinitingnan: "hey zoe when I'm hungry… but I forgot I need
  /// to do groceries tomorrow" ay may "when" sa unahan pero hindi tanong ang balak.
  static _Found? _find(String lower) {
    if (lower.isEmpty) return null;
    final segments = _segments(lower);
    final hasWhen = _hasWhen(lower);
    for (var i = 0; i < segments.length; i++) {
      final clause = segments[i].text.replaceFirst(_leadIn, '').trim();
      if (clause.isEmpty || segments[i].asks || IntentRules.isQuestion(clause)) continue;
      final cue = _cue.firstMatch(clause);
      if (cue == null) continue;
      if (_notPlan.hasMatch(clause) || _toZoe.hasMatch(clause) || _itemWord.hasMatch(clause)) {
        continue;
      }
      // Kailan: sa bahaging ito, o kahit saan sa mensahe (hindi nakaraan ang bahagi).
      if (!_hasWhen(clause) && !hasWhen) continue;
      // "kakain ako mamaya" — karaniwang gawain ngayong araw lang → hindi ipapaalala.
      final otherDay =
          _otherDay.hasMatch(lower) || RegExp(WhenParser.monthDatePattern).hasMatch(lower);
      if (!otherDay && _everyday.hasMatch(clause)) continue;
      // Malabo: walang laman bukod sa balak / kailan ("I'll do it later").
      final rest = clause.substring(cue.start).replaceAll(_whenStrip, ' ');
      final content = QueryTerms.tokens(rest).where((w) =>
          w.length >= 2 &&
          !QueryTerms.stopWords.contains(w) &&
          !_cueWords.contains(w) &&
          !_pointerWords.contains(w));
      if (content.isEmpty) continue;
      return _Found(i, clause, cue.start);
    }
    return null;
  }

  static const _pointerWords = {'yun', 'yon', 'iyon', 'iyan', 'yan', 'doon', 'dun', 'don', 'there', 'it', 'that'};

  /// May kailan ba (salita, petsa o oras)? Ang "ngayon" / "now" lang = hindi
  /// (ngayon mismo, hindi balak).
  static bool _hasWhen(String lower) =>
      _whenWord.hasMatch(lower) ||
      RegExp(WhenParser.monthDatePattern).hasMatch(lower) ||
      WhenParser.time(lower) != null;

  static DateTime? _day(String lower, DateTime now) {
    final today = ZoeDate.dayOnly(now);
    // "weekend" → Sabado (ngayon kung Sabado / Linggo na).
    if (_weekend.hasMatch(lower) && WhenParser.day(lower.replaceAll(_weekend, ' '), now: now) == null) {
      if (today.weekday >= DateTime.saturday) return today;
      return _plusDays(today, DateTime.saturday - today.weekday);
    }
    final d = WhenParser.day(lower, now: now);
    if (d == null) return null;
    // "ngayon" lang (walang oras / "mamaya / today") → ngayon mismo, hindi balak.
    if (ZoeDate.sameDay(d, today) &&
        !RegExp(r'\b(?:mamaya|mamayang|tonight|later|today|ngayong)\b').hasMatch(lower) &&
        WhenParser.time(lower) == null) {
      return null;
    }
    return d;
  }

  static DateTime _plusDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

  /// Mga bahagi ng mensahe (hati sa [_clauseBreak]) + kung "?" ang dulo.
  static List<_Segment> _segments(String s) {
    final out = <_Segment>[];
    var start = 0;
    for (final m in _clauseBreak.allMatches(s)) {
      out.add(_Segment(s.substring(start, m.start), m.group(0)!.contains('?')));
      start = m.end;
    }
    out.add(_Segment(s.substring(start), false));
    return out;
  }

  /// Ang plan text mula sa [display] (may tamang malaking titik).
  static String _textFrom(String display, _Found found) {
    final parts = [for (final seg in _segments(display)) seg.text];
    if (found.index >= parts.length) return '';
    var clause = parts[found.index].replaceFirst(_leadIn, '').trim();
    // Simula sa balak ("naglalakad ako, gusto ko…" → "gusto ko…").
    final cue = _cue.firstMatch(clause.toLowerCase());
    if (cue != null) clause = clause.substring(cue.start);
    var text = _clean(clause.replaceAll(_whenStrip, ' '));
    if (text.isEmpty) return '';

    // "gusto ko puntahan yun" → idagdag ang naunang bahagi ("may nakita akong bagong store").
    if (_pointer.hasMatch(text) && found.index > 0) {
      final before = _clean(parts[found.index - 1].replaceFirst(_leadIn, '').trim());
      if (before.isNotEmpty) {
        final words = before.split(' ');
        final tail = words.length <= contextWords
            ? before
            : words.sublist(words.length - contextWords).join(' ');
        text = '${_cap(tail)} — $text';
      }
    }
    text = _cap(text);
    return text.length <= maxLength ? text : '${text.substring(0, maxLength - 1).trimRight()}…';
  }

  /// Walang ekstrang space / bantas / pampalambot sa dulo.
  static String _clean(String s) {
    var out = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    final tail = RegExp(
      r'[\s,]*\b(?:po|naman|nga|ha|lang|eh|e|zoe|haha\w*|hehe\w*|lol|na)\b[\s.!?]*$',
      caseSensitive: false,
    );
    while (tail.hasMatch(out)) {
      out = out.replaceFirst(tail, '');
    }
    return out.replaceAll(RegExp(r'^[\s,.:;!?-]+|[\s,.:;!?-]+$'), '').trim();
  }

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _Segment {
  const _Segment(this.text, this.asks);
  final String text;

  /// Natapos sa "?" (tanong).
  final bool asks;
}

class _Found {
  const _Found(this.index, this.clause, this.cueAt);

  /// Pang-ilang bahagi (pagkahati ng [PlanRules._clauseBreak]).
  final int index;

  /// Ang bahagi (maliit na titik, walang pambungad).
  final String clause;
  final int cueAt;
}