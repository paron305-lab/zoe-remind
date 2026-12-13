import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:zoe_remind/ai/hope/daily_context.dart';
import 'package:zoe_remind/ai/hope/daily_lines.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/repositories/reminder_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/database/repositories/task_repository.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H4d — Daily companion sa Zoe Chat (walang bagong notification).
///
///   • [greet]: kapag bumati ang user ("hi", "good morning", "musta") o unang
///     bukas ng Zoe Chat sa isang window → daily line ([DailyContext.pick]) +
///     agenda line. ISA lang bawat window (settings `daily_state`); nakita na →
///     `[]` (ang dating bati ang sasagot).
///   • Agenda: kasunod ng unang daily line ng araw (5:00–16:59) — agenda
///     ("May 2 reminders at 3 tasks ka today") o agenda_empty. agenda_done:
///     isang beses kapag tapos na lahat ngayon (kahit anong oras). Walang
///     agenda kapag gentle o 0:00–4:59.
///   • [weather]: "umuulan dito" / "ang init" → rainy_day / hot_day (laging
///     sumasagot, walang limit bawat window).
///
/// Lahat ay script (zoe_hope.db section `daily`, o [DailyLines.fallback]).
/// Hindi nagta-throw: error sa db / settings / repos → fallback o walang agenda.
/// Ang `daily_state` ay binubura ng "Burahin lahat" (WipeRepository).
class DailyCompanion {
  DailyCompanion({
    required Future<String?> Function() readState,
    required Future<void> Function(String value) writeState,
    required Future<DailyLoad> Function(DateTime now) load,
    Future<HopeLine?> Function(HopeQuery q)? pick,
  })  : _readState = readState,
        _writeState = writeState,
        _load = load,
        _pick = pick;

  /// Sa app: settings + reminders + tasks + zoe_hope.db.
  factory DailyCompanion.app() {
    final settings = SettingsRepository();
    return DailyCompanion(
      readState: () => settings.getValue(stateKey),
      writeState: (v) => settings.setValue(stateKey, v),
      load: appLoad,
      pick: HopeRepo.instance.pick,
    );
  }

  /// Settings key: kailan huling nagpakita ng daily line / agenda.
  static const stateKey = 'daily_state';

  final Future<String?> Function() _readState;
  final Future<void> Function(String value) _writeState;
  final Future<DailyLoad> Function(DateTime now) _load;
  final Future<HopeLine?> Function(HopeQuery q)? _pick;

  /// Totoong laman ngayong araw (reminders + tasks). Ginagamit din ng Developer › 21.
  static Future<DailyLoad> appLoad(DateTime now) async {
    final day = DateTime(now.year, now.month, now.day);
    final reminders = await ReminderRepository().getForDay(day);
    final key = ZoeDate.key(day);
    final tasks = (await TaskRepository().getAll()).where((t) => t.date == key).toList();
    final done = tasks.where((t) => t.isDone).length;
    return DailyContext.loadOf(
      now: now,
      reminderTimes: reminders.map((r) => r.time),
      tasksLeft: tasks.length - done,
      tasksDone: done,
    );
  }

  /// Daily line (+ agenda) para sa window ngayon, o `[]` kapag nakita na.
  /// [gentle] = malungkot / pagod ang user kamakailan (mood ni Zoe gentle).
  Future<List<String>> greet({
    required DateTime now,
    required ZoeLanguage lang,
    TalkStyle? style,
    String? name,
    bool gentle = false,
  }) async {
    final state = DailyState.parse(await _safe(_readState, null));
    final key = DailyContext.windowKey(now);
    if (state.window == key) return const [];

    final p = DailyContext.pick(now, gentle: gentle);
    final out = <String>[await line(p.slot, lang: lang, style: style, name: name, item: p.itemFor(lang))];
    final today = ZoeDate.key(now);
    var next = state.copyWith(window: key);

    if (!p.isGentle && p.window != DailyWindow.lateNight) {
      final dayPart = p.window == DailyWindow.morning ||
          p.window == DailyWindow.lunch ||
          p.window == DailyWindow.afternoon;
      if (dayPart && state.agenda != today) {
        final load = await _loadSafe(now);
        if (load != null) {
          final slot = DailyContext.agendaSlot(load);
          final item = slot == 'agenda' ? DailyContext.agendaItem(load, lang) : null;
          out.add(await line(slot, lang: lang, style: style, name: name, item: item));
          next = next.copyWith(agenda: today, done: slot == 'agenda_done' ? today : null);
        }
      } else if (state.done != today) {
        final load = await _loadSafe(now);
        if (load != null && load.left == 0 && load.tasksDone > 0) {
          out.add(await line('agenda_done', lang: lang, style: style, name: name));
          next = next.copyWith(done: today);
        }
      }
    }

    try {
      await _writeState(next.encode());
    } catch (e) {
      debugPrint('daily_state write failed: $e');
    }
    return out;
  }

  /// "umuulan dito" → rainy_day, "ang init" → hot_day.
  Future<String> weather(String slot, {required ZoeLanguage lang, TalkStyle? style, String? name}) =>
      line(slot, lang: lang, style: style, name: name);

  /// Isang linya para sa [slot]: zoe_hope.db, o [DailyLines.fallback].
  Future<String> line(
    String slot, {
    required ZoeLanguage lang,
    TalkStyle? style,
    String? name,
    String? item,
  }) async {
    final pick = _pick;
    if (pick != null) {
      try {
        final l = await pick(DailyLines.query(slot, lang: lang, style: style, name: name, item: item));
        if (l != null) return l.render(name: name, item: item);
      } catch (e) {
        debugPrint('daily pick failed ($slot): $e');
      }
    }
    return DailyLines.fallback(slot, lang, item: item) ?? '';
  }

  Future<DailyLoad?> _loadSafe(DateTime now) async {
    try {
      return await _load(now);
    } catch (e) {
      debugPrint('daily load failed: $e');
      return null;
    }
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (e) {
      debugPrint('daily_state read failed: $e');
      return fallback;
    }
  }
}

/// Ang naka-save sa settings `daily_state` (JSON).
///   window = "2026-12-13.morning" (huling window na may daily line)
///   agenda = "2026-12-13" (huling araw na may agenda line)
///   done   = "2026-12-13" (huling araw na may agenda_done)
class DailyState {
  const DailyState({this.window, this.agenda, this.done});

  final String? window;
  final String? agenda;
  final String? done;

  static DailyState parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const DailyState();
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return DailyState(
        window: m['window'] as String?,
        agenda: m['agenda'] as String?,
        done: m['done'] as String?,
      );
    } catch (_) {
      return const DailyState();
    }
  }

  DailyState copyWith({String? window, String? agenda, String? done}) => DailyState(
        window: window ?? this.window,
        agenda: agenda ?? this.agenda,
        done: done ?? this.done,
      );

  String encode() => jsonEncode({
        if (window != null) 'window': window,
        if (agenda != null) 'agenda': agenda,
        if (done != null) 'done': done,
      });
}