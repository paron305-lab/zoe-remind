import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/database/models/reminder.dart';
import 'package:zoe_remind/database/models/task.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Mga "draft" galing sa Zoe chat — HINDI pa naka-save.
/// Ang user ang magde-decide (Accept / Edit / Cancel),
/// at ang app code (hindi si Qwen) ang nagse-save sa database.

class ReminderDraft {
  const ReminderDraft({
    required this.title,
    this.date,
    this.time,
    this.repeat = ReminderRepeat.none,
  });

  final String title;

  /// Araw lang (midnight). null = hindi pa sinabi.
  final DateTime? date;

  /// null = hindi pa sinabi → magtatanong si Zoe ng "Anong oras?"
  final TimeOfDay? time;
  final ReminderRepeat repeat;

  bool get hasWhen => date != null && time != null;

  ReminderDraft copyWith({
    String? title,
    DateTime? date,
    TimeOfDay? time,
    ReminderRepeat? repeat,
  }) =>
      ReminderDraft(
        title: title ?? this.title,
        date: date ?? this.date,
        time: time ?? this.time,
        repeat: repeat ?? this.repeat,
      );
}

class TaskDraft {
  const TaskDraft({
    required this.title,
    this.notes,
    this.date,
    this.time,
    this.priority = TaskPriority.medium,
    this.category,
  });

  final String title;
  final String? notes;

  /// null = "No date" (Someday)
  final DateTime? date;

  /// null = "Any time"
  final TimeOfDay? time;
  final TaskPriority priority;

  /// Key ng category. null = default category.
  final String? category;

  TaskDraft copyWith({String? title, DateTime? date, TimeOfDay? time}) => TaskDraft(
        title: title ?? this.title,
        notes: notes,
        date: date ?? this.date,
        time: time ?? this.time,
        priority: priority,
        category: category,
      );
}

/// "tandaan mo na mas gusto ko ng morning reminders" → long-term memory.
/// Sine-save lang pagkatapos ng Accept, at kapag ON ang long-term memory.
class MemoryDraft {
  const MemoryDraft({required this.content, this.habit, this.quiet = false, this.kind});

  final String content;

  /// B6: hindi null = MUNGKAHI ni Zoe mula sa napansin niyang ugali
  /// ("morning" / "evening"). Accept → source 'chat'. Huwag → hindi na itatanong.
  /// null = sinabi mo mismo ("tandaan mo…") → source 'user'.
  final String? habit;

  /// P1: natutunan nang kusa sa usapan ("ayoko ng maagang meeting", walang
  /// "tandaan mo") → maikling "Noted 💜" lang pagka-save.
  final bool quiet;

  /// H3b: alam na ang uri (hal. [FactKind.win] mula sa 🏆 Itabi ang panalo —
  /// "na-submit ko yung report" ay panalo kahit hindi tumama sa win pattern).
  /// null = basahin ng CompanionFacts.read.
  final FactKind? kind;

  bool get isSuggestion => habit != null;

  MemoryDraft copyWith({String? content}) =>
      MemoryDraft(content: content ?? this.content, habit: habit, quiet: quiet, kind: kind);
}

/// H3b: "Hatiin sa 3 steps" (ZoeHope) — Accept → 3 hiwalay na task ngayong
/// araw: "Report (1/3) · Buksan ang file", "(2/3)…", "(3/3)…".
/// Walang DB change (walang sub-steps ang task).
class StepsDraft {
  const StepsDraft({
    required this.item,
    required this.steps,
    this.kind = 'generic',
    this.edited = false,
    this.fromZoe = false,
  });

  /// Ang hinahati ("report").
  final String item;

  /// Eksaktong 3 hakbang (≤ 40 letra bawat isa).
  final List<String> steps;

  /// Aling template (`steps.<kind>`): study, work, cleaning, workout, errands, generic.
  final String kind;

  /// Binago ng user sa [Edit] (H3c: hindi na papalitan ng hakbang ni Qwen).
  final bool edited;

  /// H3c: ang mga hakbang ay galing kay Qwen (Plus, pumasa sa Sandbox) —
  /// "✨ inayos ni Zoe" sa card. false = template.
  final bool fromZoe;

  StepsDraft copyWith({String? item, List<String>? steps, bool? edited, bool? fromZoe}) => StepsDraft(
        item: item ?? this.item,
        steps: steps ?? this.steps,
        kind: kind,
        edited: edited ?? this.edited,
        fromZoe: fromZoe ?? this.fromZoe,
      );
}

class NoteDraft {
  const NoteDraft({this.title = '', required this.content});

  final String title;
  final String content;

  NoteDraft copyWith({String? title, String? content}) =>
      NoteDraft(title: title ?? this.title, content: content ?? this.content);
}

/// P2: balak na kusang natandaan sa usapan ("gusto ko puntahan yun bukas").
/// Ang controller ang nagse-save agad (walang card) — may "✖ Huwag na" para
/// bawiin at "⏰ Gawing reminder" / "✅ Gawing task".
class PlanDraft {
  const PlanDraft({required this.text, required this.day, this.time});

  /// Ang balak lang, sa sariling salita ng user.
  final String text;

  /// Araw lang (midnight).
  final DateTime day;

  /// null = buong araw.
  final TimeOfDay? time;
}

/// Mga chip ng plan.
///   Pagka-save (P2):   [⏰ Gawing reminder] [✅ Gawing task] [✖ Huwag na]
///   Paalala (P3):      [👍 Oo, tuloy] [⏳ Mamaya] [✖ Hindi na]
enum PlanAction { reminder, task, undo, yes, later, no }