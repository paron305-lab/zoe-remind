import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/plan.dart';

/// Uri ng paalala.
enum NudgeKind {
  /// Sa araw mismo: "Uy, kahapon sabi mo: “…”. Tuloy ba today?"
  today,

  /// Lumipas ang araw na walang chat → isang beses: "Kahapon sana: “…”. Natuloy ba?"
  late,

  /// "Mamaya" kanina, lumipas na ang 3 oras → isang beses pa.
  again,
}

class PlanNudge {
  const PlanNudge(this.plan, this.kind);
  final Plan plan;
  final NudgeKind kind;

  @override
  String toString() => 'PlanNudge(${kind.name}, $plan)';
}

/// Ang ipapakita sa pagbukas na ito.
class NudgeBatch {
  const NudgeBatch(this.nudges, this.more);

  static const empty = NudgeBatch([], 0);

  /// Hanggang [PlanNudger.maxPerOpen].
  final List<PlanNudge> nudges;

  /// Ilan pa ang pwedeng ipaalala pero hindi na isinama ("may 2 pa…").
  final int more;

  bool get isEmpty => nudges.isEmpty;
}

/// P3 — kailan ipapaalala ni Zoe ang mga balak (sa chat lang, walang notification).
/// Pure (walang database) → `flutter test test/memory/plan_nudger_test.dart`.
///
///   • Isang beses bawat plan (pagkapakita → nudged).
///   • Hanggang [maxPerOpen] bawat pagbukas; ang iba → "may 2 pa…".
///   • Sa araw ng balak: kung kahapon pa (o mas maaga) sinabi → agad; kung
///     ngayong araw lang sinabi ("mamaya") → pagkalipas ng [gap].
///   • Lumipas ang araw na walang chat → isang beses kinabukasan ("Kahapon
///     sana…"), tapos tahimik na. Mas luma pa → hindi na.
///   • "Mamaya" → isang beses pa sa parehong araw, pagkalipas ng [gap].
///   • Malungkot / pagod / crisis ang usapan → hindi muna (ang controller ang
///     tumitingin niyan bago tumawag dito).
class PlanNudger {
  PlanNudger._();

  /// Pinakamaraming paalala bawat pagbukas.
  static const maxPerOpen = 2;

  /// Agwat para sa "mamaya" (ngayong araw sinabi) at sa "Mamaya" na chip.
  static const gap = Duration(hours: 3);

  static NudgeBatch pick(List<Plan> plans, DateTime now) {
    final today = ZoeDate.dayOnly(now);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final found = <PlanNudge>[];
    for (final p in plans) {
      if (p.id == null) continue;
      final DateTime day;
      try {
        day = p.day;
      } catch (_) {
        continue; // sirang petsa → laktawan
      }
      switch (p.status) {
        case PlanStatus.pending:
          if (ZoeDate.sameDay(day, today)) {
            final saidToday = ZoeDate.sameDay(p.createdAt, today);
            if (!saidToday || now.difference(p.createdAt) >= gap) {
              found.add(PlanNudge(p, NudgeKind.today));
            }
          } else if (ZoeDate.sameDay(day, yesterday)) {
            found.add(PlanNudge(p, NudgeKind.late));
          }
        case PlanStatus.snoozed:
          final at = p.nudgedAt;
          if (ZoeDate.sameDay(day, today) && at != null && now.difference(at) >= gap) {
            found.add(PlanNudge(p, NudgeKind.again));
          }
        case PlanStatus.nudged:
        case PlanStatus.done:
        case PlanStatus.dismissed:
        case PlanStatus.converted:
          break;
      }
    }
    if (found.isEmpty) return NudgeBatch.empty;

    // Ngayong araw muna (ayon sa oras; walang oras = huli), saka ang "kahapon sana".
    int rank(PlanNudge n) => n.kind == NudgeKind.late ? 1 : 0;
    int minutes(PlanNudge n) {
      final t = n.plan.time;
      return t == null ? 24 * 60 : t.hour * 60 + t.minute;
    }

    found.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      final m = minutes(a).compareTo(minutes(b));
      if (m != 0) return m;
      return a.plan.createdAt.compareTo(b.plan.createdAt);
    });
    return NudgeBatch(
      List.unmodifiable(found.take(maxPerOpen)),
      found.length > maxPerOpen ? found.length - maxPerOpen : 0,
    );
  }

  static const _enDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _tlDays = ['Lunes', 'Martes', 'Miyerkules', 'Huwebes', 'Biyernes', 'Sabado', 'Linggo'];

  /// Kailan sinabi ang balak: "kanina" / "kahapon" / "noong Lunes" / "noong Nov 20"
  /// (English: "earlier" / "yesterday" / "on Monday" / "on Nov 20").
  static String ago(DateTime said, DateTime now, {required bool english}) {
    final today = ZoeDate.dayOnly(now);
    final d = ZoeDate.dayOnly(said);
    final days = DateTime.utc(today.year, today.month, today.day)
        .difference(DateTime.utc(d.year, d.month, d.day))
        .inDays;
    if (days <= 0) return english ? 'earlier' : 'kanina';
    if (days == 1) return english ? 'yesterday' : 'kahapon';
    if (days < 7) return english ? 'on ${_enDays[d.weekday - 1]}' : 'noong ${_tlDays[d.weekday - 1]}';
    return english ? 'on ${ZoeDate.short(d)}' : 'noong ${ZoeDate.short(d)}';
  }
}