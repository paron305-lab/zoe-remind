import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/memory/episode_rules.dart';

/// Z4d — weekly roll-up: ang mga daily episode na lampas [keepDays] araw ay
/// pinagsasama sa isang buod bawat linggo (Lunes–Linggo). Pure (walang
/// database) → `flutter test test/memory/episode_rollup_test.dart`.
///
///   Daily (luma na):
///     Sep 7  tired:2 · exam+ · thesis, mama
///     Sep 9  tired:1, happy:2 · passed · thesis, gym
///     Sep 12 happy:1 · — · gym
///   →
///   Weekly (day = 2026-09-07, scope week):
///     moods   happy:3 | tired:3     events  passed, exam     topics thesis, gym, mama
///     summary "Week of Sep 7 (3 days): Mood: … Events: … Talked about: …"
///
/// Mga patakaran:
///   • Buong linggo lang ([dueWeeks]): ang Linggo ng linggong iyon ay mas luma
///     sa [keepDays] araw. Kaya hindi nahahati ang isang linggo sa daily at weekly.
///   • Moods: kabuuan bawat tono (max 2). Events: ilang araw lumabas (mabibigat
///     muna, max 3); paparating lang kapag paparating sa lahat ng araw.
///     Topics: ilang araw lumabas, tapos unang banggit (max 3).
///   • msg_count = kabuuan; importance = pinakamataas; source = code (ang buod
///     ni Qwen ng bawat araw ay hindi isinasama — code ang gumagawa ng weekly).
///   • Walang laman ang lahat ng araw → weekly na walang buod (para hindi na ulitin).
class EpisodeRollup {
  EpisodeRollup._();

  /// Ilang araw itinatago ang daily episode.
  static const keepDays = 60;

  /// Lunes ng linggo ng [day].
  static DateTime weekStart(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
  }

  /// 'yyyy-MM-dd' ng Lunes ng linggo ng araw na [dayKey].
  static String weekKeyOf(String dayKey) => ZoeDate.key(weekStart(ZoeDate.parseKey(dayKey)));

  /// Mga daily episode na puwede nang i-roll up, naka-grupo bawat linggo
  /// (susi = Lunes). Buong linggo lang na tapos na bago ang cutoff.
  static Map<String, List<Episode>> dueWeeks(List<Episode> daily, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final cutoff = DateTime(today.year, today.month, today.day - keepDays);
    final out = <String, List<Episode>>{};
    for (final e in daily) {
      if (e.scope != EpisodeScope.day) continue;
      final DateTime day;
      try {
        day = ZoeDate.parseKey(e.day);
      } catch (_) {
        continue;
      }
      final monday = weekStart(day);
      final sunday = DateTime(monday.year, monday.month, monday.day + 6);
      if (!sunday.isBefore(cutoff)) continue;
      (out[ZoeDate.key(monday)] ??= []).add(e);
    }
    for (final list in out.values) {
      list.sort((a, b) => a.day.compareTo(b.day));
    }
    return out;
  }

  /// Pagsamahin ang mga araw ng isang linggo. [existing] = weekly row na
  /// meron na (pinagsasama rin, para walang nawawala).
  static Episode merge(String weekKey, List<Episode> days, {Episode? existing}) {
    final all = [if (existing != null) existing, ...days];

    // Moods.
    final moodSum = <String, int>{};
    final moodTone = <String, EpisodeMood>{};
    for (final e in all) {
      for (final m in e.moods) {
        moodSum[m.tone.name] = (moodSum[m.tone.name] ?? 0) + m.score;
        moodTone[m.tone.name] = m;
      }
    }
    final moods = [
      for (final k in moodSum.keys) EpisodeMood(moodTone[k]!.tone, moodSum[k]!),
    ]..sort((a, b) => b.score.compareTo(a.score));

    // Events: ilang araw.
    final evCount = <String, int>{};
    final evUpcoming = <String, bool>{};
    final evOrder = <String>[];
    for (final e in all) {
      for (final ev in e.events) {
        if (!evCount.containsKey(ev.key)) evOrder.add(ev.key);
        evCount[ev.key] = (evCount[ev.key] ?? 0) + 1;
        evUpcoming[ev.key] = (evUpcoming[ev.key] ?? true) && ev.upcoming;
      }
    }
    int evRank(String k) => EpisodeRules.heavyEvents.contains(k) ? 1 : 0;
    final evKeys = [...evOrder]..sort((a, b) {
        final h = evRank(b).compareTo(evRank(a));
        if (h != 0) return h;
        final c = evCount[b]!.compareTo(evCount[a]!);
        if (c != 0) return c;
        return evOrder.indexOf(a).compareTo(evOrder.indexOf(b));
      });
    final events = [
      for (final k in evKeys.take(EpisodeRules.maxEvents)) EpisodeEvent(k, upcoming: evUpcoming[k]!),
    ];

    // Topics: ilang araw (case-insensitive), unang banggit kapag pantay.
    final tCount = <String, int>{};
    final tShown = <String, String>{};
    final tOrder = <String>[];
    for (final e in all) {
      for (final t in e.topics) {
        final k = t.toLowerCase();
        if (!tCount.containsKey(k)) {
          tOrder.add(k);
          tShown[k] = t;
        }
        tCount[k] = (tCount[k] ?? 0) + 1;
      }
    }
    final tKeys = [...tOrder]..sort((a, b) {
        final c = tCount[b]!.compareTo(tCount[a]!);
        return c != 0 ? c : tOrder.indexOf(a).compareTo(tOrder.indexOf(b));
      });
    final topics = [for (final k in tKeys.take(EpisodeRules.maxTopics)) tShown[k]!];

    final dayCount = days.length + (existing == null ? 0 : _daysIn(existing));
    final top = moods.take(EpisodeRules.maxMoods).toList();
    final body = EpisodeRules.render(moods: top, events: events, topics: topics, tagalog: false);
    final weekLabel = ZoeDate.short(ZoeDate.parseKey(weekKey));
    return Episode(
      id: existing?.id,
      day: weekKey,
      scope: EpisodeScope.week,
      summary: body.isEmpty ? '' : 'Week of $weekLabel ($dayCount day${dayCount == 1 ? '' : 's'}): $body',
      moods: top,
      events: events,
      topics: topics,
      msgCount: all.fold(0, (n, e) => n + e.msgCount),
      importance: all.fold(2, (n, e) => e.importance > n ? e.importance : n),
    );
  }

  /// Ilang araw ang nasa isang weekly (mula sa "(3 days)" sa buod; 0 kung wala).
  static int _daysIn(Episode week) {
    final m = RegExp(r'\((\d+) days?\)').firstMatch(week.summary);
    return m == null ? 0 : int.parse(m[1]!);
  }
}