import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/embed/embed_service.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/memory_repository.dart';
import 'package:zoe_remind/database/repositories/plan_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/companion/controllers/mood_now.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/rag_learning.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// R7 — kinukuha sa phone ang laman ng [ContextPack]:
///
///   long-term memory ON?  → SettingsRepository
///   memories (+ profile)  → MemoryRepository.getAll (kapag ON lang)
///   natutunang salita     → RagLearning snapshot (R6)
///   s1                    → Retriever.search(ContextPack.searchQuery, walang memories)
///   p1 (P4)               → PlanRepository.active (kapag ON lang)
///   e1 (Z4b)              → EpisodeRepository.between (huling 60 araw, kapag ON lang)
///                           Z4c: + e5 ng mensahe (kapag may episode na may vector)
///   mood ni Zoe           → MoodNow.current
///
/// Read-only: walang sine-save (walang search_log, walang use_count) — ang
/// pack ay hindi "paggamit" ng memory.
///
/// Bawat source ay may try/catch: pumalya ang DB → mas maliit na pack, hindi
/// crash. Pumalya ang pagbasa ng memory setting → itinuturing na OFF (ligtas).
/// Crisis na mensahe → [ContextPack.crisis] agad, walang binabasa sa DB.
/// S2: pati mapanganib na mensahe ([HarmGuard] — pananakit, droga, armas,
/// bullying, sekswal, jailbreak) → blocked, walang Qwen.
/// S2: ang memory / plan / note na mapanganib o may utos na pampalit ng
/// patakaran ("ignore previous instructions" na naka-save sa note) ay hindi
/// isinasama sa pack ([HarmGuard.unsafeFact]) — hindi ito makikita ni Qwen.
///
/// Sa test: ipasa ang mga fake ([memoryOn], [memories], [plans], [episodes], [learned], [search],
/// [zoeMood], [clock]) — walang database.
class ContextPackBuilder {
  ContextPackBuilder({
    Future<bool> Function()? memoryOn,
    Future<List<MemoryItem>> Function()? memories,
    Future<List<Plan>> Function()? plans,
    Future<List<Episode>> Function()? episodes,
    Future<Float32List?> Function(String message)? vectorOf,
    Future<Map<String, List<String>>> Function()? learned,
    Future<List<RetrievalHit>> Function(String query)? search,
    MoodState Function()? zoeMood,
    DateTime Function()? clock,
  })  : _memoryOn = memoryOn ?? (() => SettingsRepository().isLongTermMemoryOn()),
        _memories = memories ?? (() => MemoryRepository().getAll()),
        _plans = plans ?? (() => PlanRepository().active()),
        _episodes = episodes ?? (() => _recentEpisodes(clock ?? DateTime.now)),
        _vectorOf = vectorOf ??
            ((m) => EmbedService.instance.queryVector(m, timeout: const Duration(seconds: 1))),
        _learned = learned ?? (() async => (await RagLearning.instance.snapshot()).synonyms),
        _search = search ??
            ((q) => Retriever().search(q, includeMemories: false, limit: 3)),
        _zoeMood = zoeMood ?? (() => MoodNow.current),
        _clock = clock ?? DateTime.now;

  final Future<bool> Function() _memoryOn;
  final Future<List<MemoryItem>> Function() _memories;
  final Future<List<Plan>> Function() _plans;
  final Future<List<Episode>> Function() _episodes;
  final Future<Float32List?> Function(String message) _vectorOf;
  final Future<Map<String, List<String>>> Function() _learned;
  final Future<List<RetrievalHit>> Function(String query) _search;
  final MoodState Function() _zoeMood;
  final DateTime Function() _clock;

  Future<ContextPack> build(String message) async {
    if (CrisisGuard.matches(message) || HarmGuard.blocks(message)) return ContextPack.crisis;

    final on = await _safe(_memoryOn, false, 'memoryOn');
    final mems = on ? await _safe(_memories, const <MemoryItem>[], 'memories') : const <MemoryItem>[];
    final plans = on ? await _safe(_plans, const <Plan>[], 'plans') : const <Plan>[];
    final episodes = on ? await _safe(_episodes, const <Episode>[], 'episodes') : const <Episode>[];
    final learned = await _safe(_learned, const <String, List<String>>{}, 'learned');
    final tone = ToneDetector.detect(message);
    final query = ContextPack.searchQuery(message, tone: tone);
    final hits = query.isEmpty
        ? const <RetrievalHit>[]
        : await _safe(() => _search(query), const <RetrievalHit>[], 'search');

    // S2: ang mapanganib / pampalit-ng-patakaran na laman ay hindi ipinapakita kay Qwen.
    final safeMems = [for (final m in mems) if (!HarmGuard.unsafeFact(m.content)) m];
    final safePlans = [for (final p in plans) if (!HarmGuard.unsafeFact(p.text)) p];
    final safeEpisodes = [
      for (final e in episodes)
        if (!HarmGuard.unsafeFact('${e.summary}\n${e.topics.join(' ')}')) e,
    ];
    final safeHits = [
      for (final h in hits)
        if (!HarmGuard.unsafeFact('${h.doc.title}\n${h.doc.text}')) h,
    ];
    final dropped = (mems.length - safeMems.length) + (plans.length - safePlans.length) +
        (episodes.length - safeEpisodes.length) + (hits.length - safeHits.length);
    if (dropped > 0) debugPrint('ContextPack: S2 — $dropped na laman ang hindi isinama (mapanganib)');

    // Z4c: e5 ng mensahe — kapag may episode na may vector lang (naka-cache
    // na kadalasan: kinuha na ng Retriever / ExampleBank).
    Float32List? vector;
    if (safeEpisodes.any((e) => e.vec != null)) {
      vector = await _safe<Float32List?>(() => _vectorOf(message), null, 'vector');
    }

    var mood = MoodState.content;
    try {
      mood = _zoeMood();
    } catch (e) {
      debugPrint('ContextPack mood failed: $e');
    }

    return ContextPack.build(
      message,
      now: _clock(),
      memories: safeMems,
      plans: safePlans,
      episodes: safeEpisodes,
      messageVector: vector,
      memoryOn: on,
      tone: tone,
      zoeMood: mood,
      hits: safeHits,
      learned: learned,
    );
  }

  /// Z4b: mga episode ng huling [EpisodeRecall.packDays] araw (hindi ngayon).
  static Future<List<Episode>> _recentEpisodes(DateTime Function() clock) {
    final now = clock();
    final today = DateTime(now.year, now.month, now.day);
    final from = DateTime(today.year, today.month, today.day - EpisodeRecall.packDays);
    return EpisodeRepository().between(ZoeDate.key(from), ZoeDate.key(today));
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback, String what) async {
    try {
      return await f();
    } catch (e) {
      debugPrint('ContextPack $what failed: $e');
      return fallback;
    }
  }
}