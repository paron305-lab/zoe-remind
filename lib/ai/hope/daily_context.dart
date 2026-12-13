import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';

/// ZoeHope H4d — Daily companion: ALING daily line ngayon, mula sa orasan ng
/// phone (walang internet, walang weather API).
///
/// Mga window (oras ng phone):
///   morning 5:00–10:59 · lunch 11:00–13:59 · afternoon 14:00–16:59 ·
///   evening 17:00–20:59 · night 21:00–23:59 · lateNight 0:00–4:59
///
/// Pagkakasunod ng pili ([pick]) — ang unang tumama:
///   1. gentle si Zoe → gentle_morning / gentle_day / gentle_evening / gentle_late_night
///   2. 0:00–4:59 → late_night (maliban Ene 1 → new_year, Dis 25 → christmas)
///   3. espesyal na araw: new_year (Ene 1) · new_years_eve (Dis 31) ·
///      christmas (Dis 24–25) · holy_week (Huwebes Santo–Sabado de Gloria) ·
///      undas (Nob 1–2) · holiday ({item} = pangalan) · payday (15 / 30; Peb: huling araw)
///   4. araw ng linggo: monday / monday_pm · wednesday (hanggang 20:59) ·
///      friday / friday_pm · weekend (Sab–Lin 5:00–16:59) · saturday_pm · sunday_pm
///   5. christmas_season (Dis 1–23, hanggang 20:59)
///   6. oras: morning · lunch · afternoon_slump · evening · night
///
/// Ang mga slot ay dapat tugma sa DAILY_SLOTS ng tool/hope/check_hope.py
/// (sinusuri ng test/ai/daily_context_test.dart). Pure — nate-test nang
/// walang database.
class DailyContext {
  DailyContext._();

  static const section = 'daily';

  /// Mga slot na pwedeng piliin ng [pick] (walang agenda / panahon).
  static const pickSlots = {
    'morning', 'lunch', 'afternoon_slump', 'evening', 'night', 'late_night',
    'gentle_morning', 'gentle_day', 'gentle_evening', 'gentle_late_night',
    'monday', 'monday_pm', 'wednesday', 'friday', 'friday_pm', 'weekend',
    'saturday_pm', 'sunday_pm', 'payday',
    'holiday', 'christmas_season', 'christmas', 'new_years_eve', 'new_year',
    'holy_week', 'undas',
  };

  /// Lahat ng daily slot (kasama ang panahon at agenda).
  static const allSlots = {
    ...pickSlots,
    'rainy_day', 'hot_day', 'agenda', 'agenda_empty', 'agenda_done',
  };

  static DailyWindow windowOf(DateTime now) {
    final h = now.hour;
    if (h < 5) return DailyWindow.lateNight;
    if (h < 11) return DailyWindow.morning;
    if (h < 14) return DailyWindow.lunch;
    if (h < 17) return DailyWindow.afternoon;
    if (h < 21) return DailyWindow.evening;
    return DailyWindow.night;
  }

  /// "2026-12-13.morning" — isang daily line lang bawat susi.
  static String windowKey(DateTime now) => '${ZoeDate.key(now)}.${windowOf(now).name}';

  /// Ang daily slot ngayon. [gentle] = malungkot / pagod ang user kamakailan
  /// (mood ni Zoe gentle / sorry) → laging gentle_*.
  static DailyPick pick(DateTime now, {bool gentle = false}) {
    final w = windowOf(now);
    if (gentle) {
      return DailyPick(switch (w) {
        DailyWindow.morning => 'gentle_morning',
        DailyWindow.lunch || DailyWindow.afternoon => 'gentle_day',
        DailyWindow.evening || DailyWindow.night => 'gentle_evening',
        DailyWindow.lateNight => 'gentle_late_night',
      }, w);
    }
    final m = now.month, d = now.day;
    final newYear = m == 1 && d == 1;
    final christmas = m == 12 && (d == 24 || d == 25);
    if (w == DailyWindow.lateNight) {
      if (newYear) return DailyPick('new_year', w);
      if (m == 12 && d == 25) return DailyPick('christmas', w); // Noche Buena
      return DailyPick('late_night', w);
    }
    if (newYear) return DailyPick('new_year', w);
    if (m == 12 && d == 31) return DailyPick('new_years_eve', w);
    if (christmas) return DailyPick('christmas', w);
    if (isHolyWeek(now)) return DailyPick('holy_week', w);
    if (m == 11 && (d == 1 || d == 2)) return DailyPick('undas', w);
    final h = holidayOn(now);
    if (h != null) return DailyPick('holiday', w, holiday: h);
    if (isPayday(now)) return DailyPick('payday', w);

    final am = w == DailyWindow.morning || w == DailyWindow.lunch || w == DailyWindow.afternoon;
    switch (now.weekday) {
      case DateTime.monday:
        return DailyPick(am ? 'monday' : 'monday_pm', w);
      case DateTime.wednesday:
        if (w != DailyWindow.night) return DailyPick('wednesday', w);
      case DateTime.friday:
        return DailyPick(am ? 'friday' : 'friday_pm', w);
      case DateTime.saturday:
        return DailyPick(am ? 'weekend' : 'saturday_pm', w);
      case DateTime.sunday:
        return DailyPick(am ? 'weekend' : 'sunday_pm', w);
    }
    if (m == 12 && d <= 23 && w != DailyWindow.night) return DailyPick('christmas_season', w);
    return DailyPick(switch (w) {
      DailyWindow.morning => 'morning',
      DailyWindow.lunch => 'lunch',
      DailyWindow.afternoon => 'afternoon_slump',
      DailyWindow.evening => 'evening',
      DailyWindow.night || DailyWindow.lateNight => 'night',
    }, w);
  }

  // ───────────────────────── Sweldo ─────────────────────────

  /// Ika-15 at ika-30; Pebrero (walang 30) → huling araw.
  static bool isPayday(DateTime day) {
    if (day.day == 15 || day.day == 30) return true;
    if (day.month == 2) return day.day == DateTime(day.year, 3, 0).day;
    return false;
  }

  // ───────────────────────── Holiday ─────────────────────────

  /// Mga PH holiday na may {item} (Semana Santa, Undas, Pasko, Bagong Taon ay
  /// may sariling slot). Walang Eid / Chinese New Year (pabago-bago ang petsa).
  static DailyHoliday? holidayOn(DateTime day) {
    final m = day.month, d = day.day;
    for (final h in _fixed) {
      if (h.month == m && h.day == d) return h.holiday;
    }
    // National Heroes Day: huling Lunes ng Agosto.
    if (m == 8 && day.weekday == DateTime.monday && d + 7 > 31) return heroesDay;
    return null;
  }

  static const heroesDay =
      DailyHoliday('National Heroes Day', 'Araw ng mga Bayani', 'National Heroes Day');

  static const _fixed = [
    (month: 4, day: 9, holiday: DailyHoliday('Day of Valor', 'Araw ng Kagitingan', 'Araw ng Kagitingan')),
    (month: 5, day: 1, holiday: DailyHoliday('Labor Day', 'Araw ng Paggawa', 'Labor Day')),
    (month: 6, day: 12, holiday: DailyHoliday('Independence Day', 'Araw ng Kalayaan', 'Independence Day')),
    (month: 11, day: 30, holiday: DailyHoliday('Bonifacio Day', 'Araw ni Bonifacio', 'Bonifacio Day')),
    (month: 12, day: 30, holiday: DailyHoliday('Rizal Day', 'Araw ni Rizal', 'Rizal Day')),
  ];

  // ───────────────────────── Semana Santa ─────────────────────────

  /// Huwebes Santo, Biyernes Santo, Sabado de Gloria (3 araw bago ang Easter).
  static bool isHolyWeek(DateTime day) {
    final e = easter(day.year);
    final d = DateTime(day.year, day.month, day.day);
    final diff = DateTime(e.year, e.month, e.day).difference(d).inDays;
    return diff >= 1 && diff <= 3;
  }

  /// Easter Sunday (Gregorian, "anonymous" algorithm).
  static DateTime easter(int y) {
    final a = y % 19;
    final b = y ~/ 100;
    final c = y % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final dayOf = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(y, month, dayOf);
  }

  // ───────────────────────── Agenda ─────────────────────────

  /// Aling agenda line pagkatapos ng daily line.
  ///   • may natitira ngayon → agenda ({item} = [agendaItem])
  ///   • wala pang laman ang araw → agenda_empty
  ///   • may natapos at wala nang natitira → agenda_done
  static String agendaSlot(DailyLoad load) {
    if (load.left > 0) return 'agenda';
    if (load.tasksDone > 0) return 'agenda_done';
    return 'agenda_empty';
  }

  /// "2 reminders and 3 tasks" / "2 paalala at 3 gawain" / "2 reminders at 3 tasks".
  static String agendaItem(DailyLoad load, ZoeLanguage lang) {
    final r = load.remindersLeft, t = load.tasksLeft;
    final tl = lang == ZoeLanguage.tagalog;
    final parts = [
      if (r > 0) tl ? '$r paalala' : '$r ${r == 1 ? 'reminder' : 'reminders'}',
      if (t > 0) tl ? '$t gawain' : '$t ${t == 1 ? 'task' : 'tasks'}',
    ];
    return parts.join(lang == ZoeLanguage.english ? ' and ' : ' at ');
  }

  /// Bilang ngayong araw: reminders na hindi pa dumarating ang oras (HH:mm na
  /// mas huli sa [now]), tasks na hindi pa tapos, at tasks na tapos na.
  static DailyLoad loadOf({
    required DateTime now,
    required Iterable<String> reminderTimes,
    required int tasksLeft,
    required int tasksDone,
  }) {
    final hm = now.hour * 60 + now.minute;
    var left = 0;
    for (final t in reminderTimes) {
      final p = t.split(':');
      final mins = (int.tryParse(p.first) ?? 0) * 60 + (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
      if (mins > hm) left++;
    }
    return DailyLoad(remindersLeft: left, tasksLeft: tasksLeft, tasksDone: tasksDone);
  }
}

enum DailyWindow { morning, lunch, afternoon, evening, night, lateNight }

/// Ang napiling slot (+ holiday kung meron).
class DailyPick {
  const DailyPick(this.slot, this.window, {this.holiday});

  final String slot;
  final DailyWindow window;
  final DailyHoliday? holiday;

  bool get isGentle => slot.startsWith('gentle_');

  /// {item} ng holiday sa wika ng user (null kung hindi holiday).
  String? itemFor(ZoeLanguage lang) => holiday?.nameFor(lang);

  @override
  String toString() => 'DailyPick($slot, ${window.name}${holiday == null ? '' : ', ${holiday!.en}'})';
}

class DailyHoliday {
  const DailyHoliday(this.en, this.tl, this.mix);

  final String en;
  final String tl;
  final String mix;

  String nameFor(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => en,
        ZoeLanguage.tagalog => tl,
        ZoeLanguage.both => mix,
      };
}

/// Laman ng araw para sa agenda line.
class DailyLoad {
  const DailyLoad({this.remindersLeft = 0, this.tasksLeft = 0, this.tasksDone = 0});

  final int remindersLeft;
  final int tasksLeft;
  final int tasksDone;

  int get left => remindersLeft + tasksLeft;

  static const empty = DailyLoad();
}