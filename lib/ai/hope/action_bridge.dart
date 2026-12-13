import 'package:flutter/material.dart' show DayPeriod, TimeOfDay;
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/item_guess.dart';
import 'package:zoe_remind/ai/parser/when_parser.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';

/// Nasaan na ang action (galing sa [HopeFlow]).
enum ActStage {
  /// Kapipili lang ng action (chip / "sige" / "task na lang").
  begin,

  /// May item na (type sa "Ano 'yung uunahin mo?" / [➕ item]).
  item,

  /// Pumili ng nakalistang task ([task A]) → "{item} muna. Isa lang."
  picked,

  /// [⏰ Simulan in 10 min] pagkatapos ng "{item} muna".
  focusRemind,

  /// Pumili / nag-type ng oras ng paalala.
  time,
}

/// Desisyon ng HopeFlow na gumawa ng action (HopeMove.act).
class HopeAct {
  const HopeAct(this.action, {this.stage = ActStage.begin, this.item, this.time});

  final HopeAction action;
  final ActStage stage;

  /// task / steps / save_win: ang item (o ang panalo). Sa [ActStage.time]:
  /// ang pamagat ng paalala.
  final String? item;

  /// [ActStage.time]: 'in:10', 'at:20:00', 'tom:08:00', 'on:2026-12-12@20:00', 'other'.
  final String? time;

  @override
  String toString() => 'HopeAct(${action.tag} · ${stage.name}'
      '${item == null ? '' : ' · "$item"'}${time == null ? '' : ' · $time'})';
}

/// Ano ang ipapakita ni Zoe.
enum BridgeKind {
  /// `action_item.<action>` — "Ano 'yung uunahin mo?"
  askItem,

  /// `action_pick` + [task A] [task B] [task C] [➕ Bago]
  pick,

  /// `action_focus` ("{item} muna. Isa lang.") + [⏰ Simulan in 10 min]
  focus,

  /// Pamagat (`title.<…>`) + mga oras.
  askTime,

  /// [🕒 Iba] → "I-type mo lang ang oras".
  typeTime,

  /// Mga card (wala pang nase-save hangga't walang Accept).
  taskCard,
  stepsCard,
  reminderCard,
  winCard,

  /// H4b: 📝 note card (pamagat mula sa `title.note.<topic>` + template ng laman).
  noteCard,
}

/// Isang chip ng oras.
class TimeChoice {
  const TimeChoice(this.label, this.spec);
  final String label;
  final String spec;

  @override
  String toString() => '$label=$spec';
}

/// Resulta ng [ActionBridge.next].
class BridgeNext {
  const BridgeNext(
    this.kind,
    this.action, {
    this.item,
    this.picks = const [],
    this.titleSlot,
    this.title,
    this.times = const [],
    this.spec,
    this.stepKind,
  });

  final BridgeKind kind;

  /// Ang action na itatala sa card (para sa `action_done.<action>`).
  final HopeAction action;
  final String? item;

  /// [BridgeKind.pick]: mga bukas na task (≤ 3).
  final List<String> picks;

  /// Pamagat ng paalala mula sa zoe_hope.db (section `action`), o null.
  final String? titleSlot;

  /// Alam na ang pamagat (galing sa tanong ng oras).
  final String? title;

  /// [BridgeKind.askTime]: mga chip ng oras.
  final List<TimeChoice> times;

  /// [BridgeKind.reminderCard]: ang oras (tingnan ang [HopeAct.time]).
  final String? spec;

  /// [BridgeKind.stepsCard]: aling template.
  final StepKind? stepKind;

  bool get isCard =>
      kind == BridgeKind.taskCard ||
      kind == BridgeKind.stepsCard ||
      kind == BridgeKind.reminderCard ||
      kind == BridgeKind.winCard ||
      kind == BridgeKind.noteCard;

  @override
  String toString() => 'BridgeNext(${kind.name} · ${action.tag}'
      '${item == null ? '' : ' · "$item"'}${picks.isEmpty ? '' : ' · $picks'}'
      '${titleSlot == null ? '' : ' · $titleSlot'}${title == null ? '' : ' · "$title"'}'
      '${spec == null ? '' : ' · $spec'}${times.isEmpty ? '' : ' · $times'})';
}

/// ZoeHope H3b — ActionBridge (PURE): ginagawang tanong / card ang napiling
/// alok. Walang database, walang widgets, walang orasan sa loob ([now] ay
/// ipinapasa). Ang [HopeChat] ang kumukuha ng linya at gumagawa ng bubble /
/// card; ang ZoeChatController ang nagse-save pagkatapos ng Accept.
///
///   task      may bukas na task ngayon / overdue → pick (≤ 3) + ➕
///             pinili → focus ("{item} muna") → [⏰ 10 min] → reminder card
///             wala / ➕ → item (hula o tanong) → task card (ngayong araw)
///   steps     item → steps card (3 hakbang mula sa template)
///   reminder  item (ow / pr / cb lang) → pamagat + oras → reminder card
///   rest      "Pahinga na 💜" + [9 PM] [10 PM] [Iba] → reminder card
///   break     "Break muna ☕" + [25 min] [50 min] [Iba] → reminder card
///   save_win  "Ano 'yung panalo mo?" → memory card (win)
///   note      (H4b) item → note card: pamagat `title.note.<topic>` + laman
///             mula sa [noteBody] (pros / cons, "ano'ng nangyari"…)
///   steps     (H4b) big_day_tomorrow → laging `steps.prep`
///   reminder  (H4b) lonely: ang item ay tao ("si mama" → "mama")
class ActionBridge {
  ActionBridge._();

  /// Pinakamaraming task na pagpipilian.
  static const maxPicks = 3;

  /// Ilang minuto ang "Simulan in 10 min".
  static const focusMinutes = 10;

  /// Ang susunod na ipapakita para sa [act].
  ///
  /// [openTasks] = mga pamagat ng hindi pa tapos na task ngayong araw /
  /// overdue (kailangan lang sa task + [ActStage.begin]).
  static BridgeNext next(
    HopeAct act, {
    required String topic,
    required DateTime now,
    required ZoeLanguage lang,
    List<String> openTasks = const [],
  }) {
    final a = act.action;
    var item = _item(act.item);
    // H4b: "Kumustahin si {item}" — ang tao lang ("si mama" → "mama").
    if (topic == 'lonely' && a == HopeAction.reminder && item != null && act.stage != ActStage.time) {
      item = ItemGuess.person(item) ?? item;
    }
    switch (a) {
      case HopeAction.task:
        switch (act.stage) {
          case ActStage.picked:
            if (item != null) return BridgeNext(BridgeKind.focus, a, item: item);
          case ActStage.focusRemind:
            if (item != null) {
              return BridgeNext(BridgeKind.reminderCard, HopeAction.reminder,
                  item: item, titleSlot: focusTitleSlot(topic), spec: 'in:$focusMinutes');
            }
          case ActStage.begin:
            final picks = _picks(openTasks, item);
            if (picks.isNotEmpty) return BridgeNext(BridgeKind.pick, a, picks: picks, item: item);
          case ActStage.item:
          case ActStage.time:
            break;
        }
        return item == null
            ? BridgeNext(BridgeKind.askItem, a)
            : BridgeNext(BridgeKind.taskCard, a, item: item);

      case HopeAction.steps:
        return item == null
            ? BridgeNext(BridgeKind.askItem, a)
            : BridgeNext(BridgeKind.stepsCard, a, item: item, stepKind: StepKind.forTopic(topic, item));

      case HopeAction.note:
        return item == null
            ? BridgeNext(BridgeKind.askItem, a)
            : BridgeNext(BridgeKind.noteCard, a, item: item, titleSlot: 'title.note.$topic');

      case HopeAction.saveWin:
        return item == null
            ? BridgeNext(BridgeKind.askItem, a)
            : BridgeNext(BridgeKind.winCard, a, item: item);

      case HopeAction.reminder:
      case HopeAction.rest:
      case HopeAction.takeBreak:
        if (act.stage == ActStage.time) {
          final spec = act.time;
          if (spec == null || spec == 'other') {
            return BridgeNext(BridgeKind.typeTime, a, title: item);
          }
          return BridgeNext(BridgeKind.reminderCard, a, title: item, spec: spec);
        }
        if (a == HopeAction.reminder && TopicActions.needsItem(topic, a) && item == null) {
          return BridgeNext(BridgeKind.askItem, a);
        }
        return BridgeNext(
          BridgeKind.askTime,
          a,
          item: item,
          titleSlot: titleSlot(a, topic),
          times: timeChoices(a, now, lang),
        );
    }
  }

  static String? _item(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// ≤ [maxPicks] na bukas na task (walang doble, hindi ang item mismo).
  static List<String> _picks(List<String> open, String? item) {
    final out = <String>[];
    final seen = <String>{if (item != null) item.toLowerCase()};
    for (final t in open) {
      final title = t.trim();
      if (title.isEmpty || !seen.add(title.toLowerCase())) continue;
      out.add(title);
      if (out.length == maxPicks) break;
    }
    return out;
  }

  // ───────────────────────── Pamagat ─────────────────────────

  /// Slot ng pamagat ng paalala (section `action`).
  static String titleSlot(HopeAction a, String topic) => switch (a) {
        HopeAction.rest => 'title.rest',
        HopeAction.takeBreak => 'title.break',
        _ => 'title.reminder.$topic',
      };

  /// Paalala pagkatapos ng "{item} muna": ow / pr / cb → `title.reminder.<topic>`
  /// (may {item}); work_tired / self_doubt → wala (ang item mismo ang pamagat,
  /// dahil "Time to log off na" ay hindi bagay dito).
  static String? focusTitleSlot(String topic) =>
      TopicActions.needsItem(topic, HopeAction.reminder) ? 'title.reminder.$topic' : null;

  /// Kapag walang linya sa DB.
  static String codeTitle(HopeAction a, String? item, ZoeLanguage lang) {
    final en = lang == ZoeLanguage.english;
    final i = item == null ? null : ItemGuess.cap(item);
    return switch (a) {
      HopeAction.rest => en ? 'Time to rest 💜' : 'Pahinga na 💜',
      HopeAction.takeBreak => en ? 'Break time ☕' : 'Break muna ☕',
      HopeAction.note => i == null ? (en ? 'Notes' : 'Tala') : (en ? 'Notes: $i' : 'Tala: $i'),
      _ => i ?? (en ? 'Start one small thing' : 'Simulan ang isang maliit na bagay'),
    };
  }

  // ───────────────────────── H4b: note ─────────────────────────

  /// Laman ng 📝 note card (template na pupunan ng user; hindi pumipili si Zoe).
  ///   decision      → pros / cons + "ano ang pinakamahalaga sa akin"
  ///   boss_coworker → ano'ng nangyari / nararamdaman / kalmadong sasabihin
  static String noteBody(String topic, ZoeLanguage lang) {
    final en = lang == ZoeLanguage.english;
    final tl = lang == ZoeLanguage.tagalog;
    return switch (topic) {
      'decision' => en
          ? 'Pros:\n• \n\nCons:\n• \n\nWhat matters most to me:\n• '
          : tl
              ? 'Mabuti (pros):\n• \n\nHindi maganda (cons):\n• \n\nAno ang pinakamahalaga sa akin:\n• '
              : 'Pros:\n• \n\nCons:\n• \n\nAno ang pinaka-importante sa akin:\n• ',
      'boss_coworker' => en
          ? 'What happened:\n• \n\nHow I feel:\n• \n\nWhat I want to say (calm version):\n• '
          : tl
              ? "Ano'ng nangyari:\n• \n\nAno'ng nararamdaman ko:\n• \n\nGusto kong sabihin (kalmadong bersyon):\n• "
              : "Ano'ng nangyari:\n• \n\nFeeling ko:\n• \n\nGusto kong sabihin (calm version):\n• ",
      _ => '• ',
    };
  }

  // ───────────────────────── Oras ─────────────────────────

  /// Mga chip ng oras para sa [a].
  ///   reminder: [⏱ 10 min] [Mamayang 8 PM]* [Bukas 8 AM] [🕒 Iba]
  ///   rest:     [Mamayang 9 PM]* [Mamayang 10 PM]* [🕒 Iba]  (* kapag hindi pa lumilipas;
  ///             parehong lumipas → [⏱ 15 min] [⏱ 30 min])
  ///   break:    [⏱ 25 min] [⏱ 50 min] [🕒 Iba]
  static List<TimeChoice> timeChoices(HopeAction a, DateTime now, ZoeLanguage lang) {
    final specs = <String>[];
    switch (a) {
      case HopeAction.rest:
        for (final h in const [21, 22]) {
          if (_before(now, h, 0, minus: 15)) specs.add('at:${_two(h)}:00');
        }
        if (specs.isEmpty) specs.addAll(const ['in:15', 'in:30']);
      case HopeAction.takeBreak:
        specs.addAll(const ['in:25', 'in:50']);
      default:
        specs.add('in:10');
        if (_before(now, 20, 0, minus: 30)) specs.add('at:20:00');
        specs.add('tom:08:00');
    }
    specs.add('other');
    return [for (final s in specs) TimeChoice(timeLabel(s, lang), s)];
  }

  /// Hindi pa lumilipas ang [h]:[m] ngayong araw (may [minus] na minuto na palugit).
  static bool _before(DateTime now, int h, int m, {int minus = 0}) =>
      now.isBefore(DateTime(now.year, now.month, now.day, h, m).subtract(Duration(minutes: minus)));

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// "8 PM" / "8:30 PM".
  static String shortTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return t.minute == 0 ? '$h $p' : '$h:${_two(t.minute)} $p';
  }

  static TimeOfDay? _hhmm(String s) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s);
    if (m == null) return null;
    final h = int.parse(m[1]!), min = int.parse(m[2]!);
    if (h > 23 || min > 59) return null;
    return TimeOfDay(hour: h, minute: min);
  }

  /// Label ng chip ng oras.
  static String timeLabel(String spec, ZoeLanguage lang) {
    final en = lang == ZoeLanguage.english;
    if (spec == 'other') return en ? '🕒 Other' : '🕒 Iba';
    if (spec.startsWith('in:')) {
      final n = spec.substring(3);
      return en ? '⏱ In $n min' : '⏱ $n min';
    }
    if (spec.startsWith('at:')) {
      final t = _hhmm(spec.substring(3));
      if (t == null) return spec;
      return en ? '${t.hour >= 17 ? 'Tonight' : 'Today'} ${shortTime(t)}' : 'Mamayang ${shortTime(t)}';
    }
    if (spec.startsWith('tom:')) {
      final t = _hhmm(spec.substring(4));
      if (t == null) return spec;
      return en ? 'Tomorrow ${shortTime(t)}' : 'Bukas ${shortTime(t)}';
    }
    return spec;
  }

  /// [spec] → araw (hatinggabi) + oras. null = hindi kilala / 'other'.
  static (DateTime, TimeOfDay)? resolve(String? spec, DateTime now) {
    if (spec == null) return null;
    final today = ZoeDate.dayOnly(now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    if (spec.startsWith('in:')) {
      final n = int.tryParse(spec.substring(3));
      if (n == null || n <= 0) return null;
      final t = now.add(Duration(minutes: n));
      return (ZoeDate.dayOnly(t), TimeOfDay(hour: t.hour, minute: t.minute));
    }
    if (spec.startsWith('at:')) {
      final t = _hhmm(spec.substring(3));
      if (t == null) return null;
      return ZoeDate.combine(today, t).isAfter(now) ? (today, t) : (tomorrow, t);
    }
    if (spec.startsWith('tom:')) {
      final t = _hhmm(spec.substring(4));
      return t == null ? null : (tomorrow, t);
    }
    if (spec.startsWith('on:')) {
      final parts = spec.substring(3).split('@');
      if (parts.length != 2) return null;
      final t = _hhmm(parts[1]);
      final d = DateTime.tryParse(parts[0]);
      if (t == null || d == null) return null;
      return (ZoeDate.dayOnly(d), t);
    }
    return null;
  }

  static final _inMinutes = RegExp(
      r'\b(?:in\s+|after\s+|mga\s+|sa\s+loob\s+ng\s+)?(\d{1,3})\s*(?:min|mins|minute|minutes|minuto|minutos)\b');
  static final _inHours = RegExp(r'\b(?:in\s+|after\s+|mga\s+)?(\d{1,2})\s*(?:hr|hrs|hour|hours|oras)\b');

  /// Type ng oras ("8pm", "bukas 9am", "in 15 mins", "alas 9 ng gabi") → spec, o null.
  static String? typedTime(String text, DateTime now) {
    final lower = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (lower.isEmpty) return null;
    final mins = _inMinutes.firstMatch(lower);
    if (mins != null) {
      final n = int.parse(mins[1]!);
      return n >= 1 && n <= 720 ? 'in:$n' : null;
    }
    final hrs = _inHours.firstMatch(lower);
    if (hrs != null && !RegExp(r'\balas\b').hasMatch(lower)) {
      final n = int.parse(hrs[1]!);
      return n >= 1 && n <= 12 ? 'in:${n * 60}' : null;
    }
    final t = WhenParser.time(lower);
    if (t == null) return null;
    var day = WhenParser.day(lower, now: now);
    if (day == null) {
      final today = ZoeDate.dayOnly(now);
      day = ZoeDate.combine(today, t).isAfter(now) ? today : DateTime(today.year, today.month, today.day + 1);
    }
    return 'on:${ZoeDate.key(day)}@${ZoeDate.timeKey(t)}';
  }

  // ───────────────────────── Steps ─────────────────────────

  /// Pinakamahabang hakbang (plan H3 §2).
  static const maxStepChars = 40;

  /// "a | b | c" (linya ng `steps.<kind>`) → 3 hakbang, o null kapag hindi 3.
  static List<String>? splitSteps(String line) {
    final parts = [
      for (final p in line.split('|'))
        if (p.trim().isNotEmpty) p.trim(),
    ];
    if (parts.length != 3 || parts.any((p) => p.length > maxStepChars)) return null;
    return parts;
  }

  /// Kapag walang template sa DB.
  static List<String> codeSteps(ZoeLanguage lang) => lang == ZoeLanguage.english
      ? const ['Get what you need ready', 'Do the easiest part first', 'Check what is left']
      : const ['Ihanda ang kailangan', 'Gawin ang pinakamadaling bahagi', 'Tingnan kung ano pa ang natitira'];

  /// Pamagat ng 3 task: "Report (1/3) · Buksan ang file".
  static List<String> stepTitles(String item, List<String> steps) {
    final name = ItemGuess.cap(item.trim());
    final n = steps.length;
    return [
      for (var i = 0; i < n; i++) _cap120('$name (${i + 1}/$n) · ${steps[i].trim()}'),
    ];
  }

  static String _cap120(String s) => s.length <= 120 ? s : s.substring(0, 120).trim();
}