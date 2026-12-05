import 'package:flutter/foundation.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/episode_rollup.dart';
import 'package:zoe_remind/memory/episode_rules.dart';

/// Z4a — gumagawa ng episode (buod ng usapan bawat araw).
///
/// Kailan: pagbukas ng Zoe Chat ([catchUp], tinatawag ng ZoeChatController.init).
/// Walang background job — kapag hindi nabuksan ang chat, sa susunod na
/// bukas na lang (hanggang [lookbackDays] na araw pabalik).
///
///   Bawat araw mula 7 araw ang nakaraan hanggang KAHAPON:
///     • < 3 mensahe ng user → walang episode (binubura kung meron)
///     • walang episode pa, o nagbago ang bilang ng mensahe → gawin ulit
///     • pareho pa rin → laktaw (mabilis)
///   Ngayong araw → hindi (hindi pa tapos ang araw). Developer › 17 lang
///   ([writeDay] ng ngayon) para masubukan agad.
///
/// Mga bantay:
///   • OFF ang long-term memory → walang ginagawa (hindi rin binubura ang luma).
///   • Crisis / HarmGuard na mensahe → hindi kasama (EpisodeRules.keep).
///   • Hindi nagta-throw. Pumalya → susubukan ulit sa susunod na bukas.
///
/// Z4c: dito rin papalitan ni Qwen (Plus, sa idle) ang buod ng code.
/// Z4d: pagkatapos ng catch-up → [rollUp]: ang mga daily na lampas 60 araw
/// (buong linggo) → isang weekly bawat linggo; binubura ang mga daily na iyon.
class EpisodeWriter {
  EpisodeWriter({
    ChatHistoryRepository? history,
    EpisodeRepository? repo,
    SettingsRepository? settings,
    DateTime Function()? clock,
  })  : _history = history ?? ChatHistoryRepository(),
        _repo = repo ?? EpisodeRepository(clock: clock),
        _settings = settings ?? SettingsRepository(),
        _clock = clock ?? DateTime.now;

  static final instance = EpisodeWriter();

  /// Ilang araw pabalik ang tinitingnan pagbukas ng chat.
  static const lookbackDays = 7;

  final ChatHistoryRepository _history;
  final EpisodeRepository _repo;
  final SettingsRepository _settings;
  final DateTime Function() _clock;

  /// May tumatakbo na (para hindi dumoble kapag binuksan ulit agad ang chat).
  Future<int>? _running;

  /// Gawin ang kulang / luma na episode ng huling [lookbackDays] araw
  /// (hindi kasama ngayon). Ibinabalik kung ilan ang nagawa / napalitan.
  /// [force] = gawin ulit lahat (Developer › 17).
  Future<int> catchUp({bool force = false}) async {
    final running = _running;
    if (running != null) return running;
    final run = _catchUp(force);
    _running = run;
    try {
      return await run;
    } finally {
      _running = null;
    }
  }

  Future<int> _catchUp(bool force) async {
    try {
      if (!await _settings.isLongTermMemoryOn()) return 0;
      final now = _clock();
      final today = DateTime(now.year, now.month, now.day);
      final from = DateTime(today.year, today.month, today.day - lookbackDays);
      final fromKey = ZoeDate.key(from);
      final todayKey = ZoeDate.key(today);

      final byDay = await _history.userTextsByDay(fromKey, todayKey);
      final existing = {for (final e in await _repo.between(fromKey, todayKey)) e.day: e};

      var written = 0;
      final gone = <String>[];
      final days = byDay.keys.toList()..sort();
      for (final day in days) {
        final texts = byDay[day]!;
        final old = existing[day];
        if (texts.length < EpisodeRules.minMessages) {
          if (old != null) gone.add(day);
          continue;
        }
        if (!force && old != null && old.msgCount == texts.length) continue;
        await _write(day, texts, old);
        written++;
      }
      // May episode pero wala nang mensahe (nabura ang chat) → bura.
      for (final day in existing.keys) {
        if (!byDay.containsKey(day)) gone.add(day);
      }
      await _repo.deleteDays(gone);
      await rollUp();
      return written;
    } catch (e) {
      debugPrint('Episode catch-up failed: $e');
      return 0;
    }
  }

  /// Z4d: daily na lampas [EpisodeRollup.keepDays] araw → weekly. Ibinabalik
  /// kung ilang linggo ang nagawa / nadagdagan. OFF ang memory → wala.
  /// Hindi nagta-throw.
  Future<int> rollUp() async {
    try {
      if (!await _settings.isLongTermMemoryOn()) return 0;
      final now = _clock();
      final today = DateTime(now.year, now.month, now.day);
      final cutoff = DateTime(today.year, today.month, today.day - EpisodeRollup.keepDays);
      final old = await _repo.dailyBefore(ZoeDate.key(cutoff));
      final due = EpisodeRollup.dueWeeks(old, now);
      var weeks = 0;
      for (final entry in due.entries) {
        final existing = await _repo.byDay(entry.key, scope: EpisodeScope.week);
        final week = EpisodeRollup.merge(entry.key, entry.value, existing: existing);
        await _repo.upsert(week);
        await _repo.deleteIds([for (final e in entry.value) if (e.id != null) e.id!]);
        weeks++;
      }
      return weeks;
    } catch (e) {
      debugPrint('Episode roll-up failed: $e');
      return 0;
    }
  }

  /// Gawin ang episode ng isang araw (kahit ngayon — Developer › 17).
  /// null = OFF ang memory, kulang ang mensahe, o pumalya.
  Future<Episode?> writeDay(DateTime day) async {
    try {
      if (!await _settings.isLongTermMemoryOn()) return null;
      final d = DateTime(day.year, day.month, day.day);
      final key = ZoeDate.key(d);
      final next = ZoeDate.key(DateTime(d.year, d.month, d.day + 1));
      final texts = (await _history.userTextsByDay(key, next))[key] ?? const <String>[];
      if (texts.length < EpisodeRules.minMessages) return null;
      return await _write(key, texts, await _repo.byDay(key));
    } catch (e) {
      debugPrint('Episode write failed: $e');
      return null;
    }
  }

  Future<Episode> _write(String day, List<String> texts, Episode? old) async {
    final draft = EpisodeRules.build(day, texts);
    final episode = draft.toEpisode(
      msgCount: texts.length,
      // Naitanong na ang "kumusta" (Z4b) → hindi na uulitin kahit gawin ulit.
      checkedIn: old?.checkedIn ?? false,
    );
    final id = await _repo.upsert(episode);
    return episode.copyWith(id: id);
  }
}