import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/database/models/reminder.dart' show ReminderRepeat;

/// Ang nabasang ulit ng isang reminder.
class RepeatHit {
  const RepeatHit(this.repeat, {this.weekday, this.monthDay, this.unsupported = false});

  /// Paano uulit. Kapag [unsupported], ang pinakamalapit na kaya ng app.
  final ReminderRepeat repeat;

  /// "every Monday" → 1 (Monday) … 7 (Sunday).
  final int? weekday;

  /// "every 5th", "tuwing ika-15" → araw ng buwan.
  final int? monthDay;

  /// Hindi kaya ng app nang eksakto ("every weekday", "every 2 hours", "every
  /// year"): sinasabi ni Zoe, at [repeat] ang inaalok niya.
  final bool unsupported;

  @override
  String toString() => 'RepeatHit(${repeat.name}'
      '${weekday == null ? '' : ', weekday $weekday'}'
      '${monthDay == null ? '' : ', day $monthDay'}${unsupported ? ', hindi eksakto' : ''})';
}

/// chat-1 — "every day", "araw-araw", "tuwing Lunes", "every month on the 5th".
/// PURE (walang database, walang Qwen). Laging maliit na titik ang [read].
///
///   "every day / daily / every night / araw-araw / tuwing umaga"  → daily
///   "every Monday / on Mondays / tuwing Lunes / kada Biyernes"     → weekly + araw
///   "weekly / linggo-linggo / kada linggo"                         → weekly
///   "monthly / every 5th / buwan-buwan / tuwing ika-15"            → monthly (+ petsa)
///   "every weekday", "every 2 hours", "every year"                 → [RepeatHit.unsupported]
///
/// Hindi ulit: "the monthly report", "daily planner", "every episode", "bawat isa".
class RepeatParser {
  RepeatParser._();

  static final _days = WhenParser.weekdays.keys.join('|');

  static const _each = r'(?:every|each|tuwing|t[iu]wing|kada|bawat|every single)';

  /// "daily / weekly / monthly" bilang ULIT, hindi panlarawan: "me daily", "daily
  /// at 7", "daily." oo; "daily planner", "the weekly report" hindi.
  static String _adverb(String word) =>
      r"(?<!\b(?:the|my|a|an|our|your|his|her|their|this|ang|yung|'yung|sa|ng) )\b"
      '$word'
      r'\b(?=\s*(?:$|[,.!?]|\d|(?:at|by|on|to|sa|ng|around|before|after|every|tuwing|please|po|na|in the|mga|alas|remind|paalala\w*|i-?remind)\b))';

  static final _unsupported = <(RegExp, ReminderRepeat)>[
    (
      RegExp('\\b$_each (?:week ?day|araw ng (?:trabaho|pasok))s?\\b|\\b(?:on )?week ?days\\b'
          '|\\b(?:monday|mon|lunes) (?:to|until|-|hanggang|through) (?:friday|fri|biyernes)\\b'),
      ReminderRepeat.daily
    ),
    (
      RegExp('\\b$_each (?:other|ikalawang|2nd|second|\\d+|two|three|four|dalawang|tatlong|apat na)\\s*(?:na )?(?:days?|araw|minutes?|mins?|hours?|hrs?|oras|minuto)\\b'
          '|\\b$_each (?:hour|minute|oras|minuto)\\b|\\bhourly\\b'),
      ReminderRepeat.daily
    ),
    (
      RegExp('\\b$_each (?:other|ikalawang|\\d+|two|three|dalawang|tatlong) (?:na )?(?:weeks?|linggo|$_days)\\b|\\bweek ?ends\\b|\\b$_each week ?end\\b'),
      ReminderRepeat.weekly
    ),
    (RegExp('\\b$_each (?:year|taon)\\b|\\b(?:yearly|annually|taon-?taon|taunan)\\b'), ReminderRepeat.none),
  ];

  static final _weekday = RegExp('\\b$_each\\s+($_days)s?\\b|\\b(?:on |sa mga )($_days)s\\b|\\b($_days)s\\b(?=\\s+(?:at|by|ng)\\b)');
  static final _weekly = RegExp('\\b$_each week\\b|\\blinggo[\\s-]?linggo\\b|\\blingguhan\\b'
      '|\\b(?:kada|bawat) linggo\\b|${_adverb('weekly')}');

  static final _monthDay = RegExp('\\b$_each\\s+(?:month\\s+)?(?:on\\s+)?(?:the\\s+)?(\\d{1,2})(?:st|nd|rd|th)\\b(?: of (?:the|every|each) month)?'
      '|\\b$_each\\s+(?:ika-?\\s?)(\\d{1,2})\\b(?: ng buwan)?'
      '|\\b(?:on )?(?:the )?(\\d{1,2})(?:st|nd|rd|th) of (?:the|every|each) month\\b'
      '|\\b$_each (?:month|buwan)\\s+(?:sa |tuwing |on )?(?:the )?(?:ika-?\\s?)?(\\d{1,2})(?:st|nd|rd|th)?\\b(?!\\s*(?::|am|pm|a\\.m|p\\.m|ng (?:umaga|hapon|gabi|tanghali)))');
  static final _monthDayAfter = RegExp(r'\b(?:on the|tuwing ika-?|sa ika-?|every)\s*(\d{1,2})(?:st|nd|rd|th)?\b(?!\s*(?::|am\b|pm\b|a\.m|p\.m))');
  static final _monthly = RegExp('\\b$_each (?:month|buwan)\\b|\\bbuwan[\\s-]?buwan\\b|\\bbuwanan\\b|${_adverb('monthly')}');

  static final _daily = RegExp('\\b$_each (?:single )?(?:day|araw|morning|afternoon|evening|night|umaga|tanghali|hapon|gabi|madaling[\\s-]?araw)\\b(?! ng (?:trabaho|pasok))'
      r'|\bevery ?day\b|\baraw[\s-]?araw\b|\b(?:gabi[\s-]gabi|umaga[\s-]umaga|nightly)\b'
      '|${_adverb('daily')}');

  /// Ulit sa [lower], o null kung isang beses lang.
  static RepeatHit? read(String lower) {
    for (final (rx, near) in _unsupported) {
      if (rx.hasMatch(lower)) return RepeatHit(near, unsupported: true);
    }
    final day = _weekday.firstMatch(lower);
    if (day != null) {
      final name = day.group(1) ?? day.group(2) ?? day.group(3)!;
      // "kada / bawat linggo" = bawat week; "tuwing Linggo" = bawat Sunday.
      if (name != 'linggo' || day[0]!.startsWith('tuwing') || day[0]!.startsWith('every') || day[0]!.startsWith('sa mga')) {
        return RepeatHit(ReminderRepeat.weekly, weekday: WhenParser.weekdays[name]);
      }
    }
    final date = _monthDay.firstMatch(lower);
    if (date != null) {
      final n = _dayNumber([for (var i = 1; i <= date.groupCount; i++) date.group(i)]);
      if (n != null) return RepeatHit(ReminderRepeat.monthly, monthDay: n);
    }
    if (_monthly.hasMatch(lower)) {
      return RepeatHit(ReminderRepeat.monthly, monthDay: _dayNumber([_monthDayAfter.firstMatch(lower)?.group(1)]));
    }
    if (_weekly.hasMatch(lower)) return const RepeatHit(ReminderRepeat.weekly);
    if (_daily.hasMatch(lower)) return const RepeatHit(ReminderRepeat.daily);
    return null;
  }

  static int? _dayNumber(List<String?> found) {
    for (final g in found) {
      final n = int.tryParse(g ?? '');
      if (n != null && n >= 1 && n <= 31) return n;
    }
    return null;
  }

  /// Tanggalin sa pamagat ang mga salitang tungkol sa ulit.
  static String strip(String text) {
    var s = text;
    for (final p in [
      for (final (rx, _) in _unsupported) rx,
      _monthDay,
      _weekday,
      _monthly,
      _weekly,
      _daily,
    ]) {
      s = s.replaceAll(RegExp(p.pattern, caseSensitive: false), ' ');
    }
    return s;
  }

  /// Unang araw ng ulit. [day] = nabanggit na araw (o null), [later] = lampas pa
  /// ba sa ngayon ang oras kung ngayong araw?
  static DateTime firstDate(RepeatHit hit, {required DateTime today, required DateTime? day, required bool later}) {
    final weekday = hit.weekday;
    if (weekday != null) {
      var ahead = (weekday - today.weekday + 7) % 7;
      if (ahead == 0 && !later) ahead = 7;
      return DateTime(today.year, today.month, today.day + ahead);
    }
    final date = hit.monthDay;
    if (date != null) {
      for (var i = 0; i < 24; i++) {
        final d = DateTime(today.year, today.month + i, date);
        if (d.day != date) continue; // walang ika-31 ang buwan na ito
        if (d.isAfter(today) || (d == today && later)) return d;
      }
    }
    return day ?? (later ? today : DateTime(today.year, today.month, today.day + 1));
  }
}
