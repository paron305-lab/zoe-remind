import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/hope/emotion_fusion.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/hope_stats_repository.dart';
import 'package:zoe_remind/database/repositories/memory_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// Saan nakatabi ang bilang. Sa app: HopeStatsRepository (zoe.db, `hope_stats`).
abstract class HopeStatsStore {
  Future<List<HelpStat>> all();

  /// Dagdagan (o bawasan, hanggang 0) ang bilang ng [topic] × [help].
  Future<void> bump(String topic, StressHelp help, {int tries = 0, int helped = 0, int hurt = 0});

  Future<void> clear();
}

/// Sa memory lang (tests).
class MemoryHopeStatsStore implements HopeStatsStore {
  MemoryHopeStatsStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _rows = <String, HelpStat>{};

  @override
  Future<List<HelpStat>> all() async => _rows.values.toList();

  @override
  Future<void> bump(String topic, StressHelp help, {int tries = 0, int helped = 0, int hurt = 0}) async {
    int up(int a, int b) => a + b < 0 ? 0 : a + b;
    final key = '$topic/${help.value}';
    final old = _rows[key] ?? HelpStat(topic: topic, help: help);
    _rows[key] = HelpStat(
      topic: topic,
      help: help,
      tries: up(old.tries, tries),
      helped: up(old.helped, helped),
      hurt: up(old.hurt, hurt),
      lastAt: _clock(),
    );
  }

  @override
  Future<void> clear() async => _rows.clear();
}

/// Ang naka-save na stress help (memories, kind = stress_help).
class SavedHelp {
  const SavedHelp(this.help, {required this.learned});

  final StressHelp help;

  /// true = kusang natandaan ni Zoe; false = SINABI ng user (hindi ginagalaw).
  final bool learned;
}

/// ZoeHope H5e — natututo si Zoe kung ano ang nakakatulong sa user.
///
/// Nakikinig sa bawat galaw ng [HopeFlow] ([onTurn]) at nagbibilang lang:
///   • GINAMIT: pinili sa chip o sa salita, "oo" sa pahiwatig, "ano sa tingin
///     mo?", o ang naka-save na stress help. Isang beses bawat tulong bawat
///     usapan. Ang basta pagkukuwento sa tanong ay HINDI pagpili → hindi binibilang.
///   • GUMAAN: "okay na ako", "salamat", masayang mensahe, 👍, tinanggap na card
///     pagkatapos ng plano. HINDI: "ganun pa rin", "lalo akong nalungkot".
///     Isang resulta bawat gamit.
///
/// Saan ginagamit ([view] → [LearnView]): ayos ng chips, "Last time, nakatulong
/// yata…" (isang beses bawat [hintEvery]), at ang kusang natatandaan na stress
/// help ([LearnRules.auto]; memories.source = [learnedSource]).
///
/// Mga bantay: OFF ang long-term memory → walang binibilang at walang ginagamit ·
/// walang mensahe ng user na itinatabi · ang SINABI ng user ay hindi ginagalaw ·
/// binura ng user ang kusang natandaan → hindi na iyon ibabalik · hindi
/// nagta-throw (pumalya → parang walang alam).
class HopeLearner {
  HopeLearner({
    required HopeStatsStore stats,
    required Future<bool> Function() memoryOn,
    Future<SavedHelp?> Function()? readSaved,
    Future<void> Function(StressHelp help, ZoeLanguage lang)? writeSaved,
    Future<void> Function()? dropSaved,
    Future<String?> Function(String key)? readSetting,
    Future<void> Function(String key, String value)? writeSetting,
    DateTime Function()? clock,
  })  : _stats = stats,
        _memoryOn = memoryOn,
        _readSaved = readSaved ?? (() async => null),
        _writeSaved = writeSaved ?? ((_, __) async {}),
        _dropSaved = dropSaved ?? (() async {}),
        _readSetting = readSetting ?? ((_) async => null),
        _writeSetting = writeSetting ?? ((_, __) async {}),
        _clock = clock ?? DateTime.now;

  factory HopeLearner.app() {
    final settings = SettingsRepository();
    final memories = MemoryRepository();
    return HopeLearner(
      stats: HopeStatsRepository(),
      memoryOn: settings.isLongTermMemoryOn,
      readSaved: () async {
        for (final m in await memories.getAll()) {
          if (m.kind != FactKind.stressHelp) continue;
          final help = StressHelp.fromValue(m.value);
          if (help != null) return SavedHelp(help, learned: m.source == learnedSource);
        }
        return null;
      },
      writeSaved: (help, lang) async {
        final fact = FactRead(FactKind.stressHelp, help.value);
        await memories.add(
          CompanionFacts.cardText(fact, tagalog: lang != ZoeLanguage.english)!,
          source: learnedSource,
          kind: fact.kind,
          value: fact.value,
        );
      },
      dropSaved: () async {
        for (final m in await memories.getAll()) {
          if (m.kind == FactKind.stressHelp && m.source == learnedSource && m.id != null) {
            await memories.delete(m.id!);
          }
        }
      },
      readSetting: settings.getValue,
      writeSetting: settings.setValue,
    );
  }

  /// memories.source ng kusang natandaan.
  static const learnedSource = 'learned';

  /// Settings: kailan huling nagpahiwatig ("Last time, nakatulong yata…").
  static const hintKey = 'hope_hint_at';

  /// Settings: ang kusang natandaan ('listen'…). Kapag nandito pero wala na sa
  /// memories → binura ng user → hindi na ibabalik.
  static const autoKey = 'hope_auto_help';

  /// Gaano kadalas pwedeng magpahiwatig.
  static const hintEvery = Duration(days: 7);

  final HopeStatsStore _stats;
  final Future<bool> Function() _memoryOn;
  final Future<SavedHelp?> Function() _readSaved;
  final Future<void> Function(StressHelp help, ZoeLanguage lang) _writeSaved;
  final Future<void> Function() _dropSaved;
  final Future<String?> Function(String key) _readSetting;
  final Future<void> Function(String key, String value) _writeSetting;
  final DateTime Function() _clock;

  /// Ang huling ginamit sa kasalukuyang usapan (RAM lang).
  _Use? _use;

  /// Mga nagamit na sa usapang ito (isang bilang bawat tulong).
  final _used = <StressHelp>{};
  DateTime? _talk;

  /// Developer: ano ang huling natutunan.
  String lastNote = '';

  /// Tapos ang usapan (crisis, HarmGuard, bagong chat) → wala nang hinihintay.
  void endTalk() {
    _use = null;
    _used.clear();
    _talk = null;
  }

  /// Ang alam ngayon. OFF ang memory / pumalya → [LearnView.none].
  Future<LearnView> view() async {
    try {
      if (!await _memoryOn()) return LearnView.none;
      final saved = await _readSaved();
      final at = DateTime.tryParse(await _readSetting(hintKey) ?? '');
      return LearnView(
        stats: await _stats.all(),
        saved: saved != null && saved.learned ? saved.help : null,
        hintReady: at == null || _clock().difference(at).abs() >= hintEvery,
      );
    } catch (e) {
      debugPrint('HopeLearner view failed: $e');
      return LearnView.none;
    }
  }

  /// Naipakita ang "Last time, nakatulong yata…" → isang linggo ulit.
  Future<void> hintShown() => _safe(() => _writeSetting(hintKey, _clock().toIso8601String()));

  /// Pagkatapos ng bawat galaw ng HopeFlow. [text] = mensahe ng user ('' = chip).
  Future<void> onTurn(HopeTurn turn, String text, ZoeLanguage lang) async {
    final s = turn.session;
    final topic = s?.topic;
    if (s == null || topic == null || !LearnRules.counts(topic)) return;
    await _safe(() async {
      if (!await _memoryOn()) return;
      // Resulta muna ng NAUNANG ginamit, saka ang bagong ginamit.
      final result = _resultOf(turn, text);
      if (result != null) await _result(s.startedAt, topic, helped: result, lang: lang);
      final picked = turn.picked;
      if (picked != null) await _start(s.startedAt, topic, picked);
    });
  }

  /// Naka-save na stress help na sinunod ni Zoe pagkatapos ng Mood matrix.
  Future<void> onSavedUsed(HopeSession s, StressHelp help) async {
    final topic = s.topic;
    if (topic == null || !LearnRules.counts(topic)) return;
    await _safe(() async {
      if (await _memoryOn()) await _start(s.startedAt, topic, help);
    });
  }

  /// Tinanggap ang card pagkatapos ng plano → nakatulong ang plano.
  Future<void> onCardSaved(String topic, ZoeLanguage lang) async {
    final u = _use;
    if (u == null || u.topic != topic || u.help != StressHelp.advice) return;
    await _safe(() async {
      if (await _memoryOn()) await _result(u.talk, topic, helped: true, lang: lang);
    });
  }

  /// 👍 sa linya ng [topic] × [help] ([on] = false → binawi). Bilang lang kapag
  /// iyon pa ang huling ginamit at wala pang resulta. (Ang 👎 ay tungkol sa
  /// linya, hindi sa tulong → hindi binibilang dito.)
  Future<void> onLiked(String? topic, StressHelp? help, ZoeLanguage lang, {bool on = true}) async {
    final u = _use;
    if (u == null || u.topic != topic || u.help != help) return;
    await _safe(() async {
      if (!await _memoryOn()) return;
      if (on) {
        await _result(u.talk, u.topic, helped: true, lang: lang, byVote: true);
      } else if (u.byVote) {
        await _stats.bump(u.topic, u.help, helped: -1);
        u
          ..done = false
          ..byVote = false;
        lastNote = 'binawi: ${u.topic}/${u.help.value}';
      }
    });
  }

  /// Developer › 22: ang naka-save na stress help ngayon.
  Future<SavedHelp?> saved() => _readSaved();

  /// Developer › 22: pwede na ulit ang "Last time, nakatulong yata…".
  Future<void> allowHint() => _writeSetting(hintKey, '');

  /// Developer › 22: kalimutan ang natutunan (pati ang kusang natandaan).
  Future<void> clear() async {
    endTalk();
    await _stats.clear();
    await _dropSaved();
    await _writeSetting(hintKey, '');
    await _writeSetting(autoKey, '');
  }

  // ───────────────────────── Loob ─────────────────────────

  /// true = gumaan, false = hindi, null = walang sinabi.
  static bool? _resultOf(HopeTurn turn, String text) {
    final steps = turn.steps;
    if (steps.contains(HopeStep.better) || steps.contains(HopeStep.thanks)) return true;
    if (steps.contains(HopeStep.didntHelp) || steps.contains(HopeStep.worse)) return false;
    final replies = turn.move == HopeMove.follow || turn.move == HopeMove.close;
    if (replies && text.trim().isNotEmpty && EmotionFusion.toneOf(text).tone == UserTone.happy) return true;
    return null;
  }

  Future<void> _start(DateTime talk, String topic, StressHelp help) async {
    if (_talk != talk) {
      endTalk();
      _talk = talk;
    }
    final again = !_used.add(help);
    // Binalikan ang nasubukan na sa parehong usapan → walang dagdag na bilang,
    // at ang unang resulta nito ang nananatili.
    if (again) {
      if (_use?.help != help) _use = _Use(talk, topic, help)..done = true;
      return;
    }
    _use = _Use(talk, topic, help);
    await _stats.bump(topic, help, tries: 1);
    lastNote = 'ginamit: $topic/${help.value}';
  }

  Future<void> _result(DateTime talk, String topic,
      {required bool helped, required ZoeLanguage lang, bool byVote = false}) async {
    final u = _use;
    if (u == null || u.done || u.talk != talk || u.topic != topic) return;
    u
      ..done = true
      ..byVote = byVote;
    await _stats.bump(topic, u.help, helped: helped ? 1 : 0, hurt: helped ? 0 : 1);
    lastNote = '${helped ? 'gumaan' : 'hindi gumana'}: $topic/${u.help.value}';
    await _saveOrDrop(lang);
  }

  /// Sapat na ang bilang → kusang tandaan / palitan; hindi na gumagana →
  /// kalimutan. Ang SINABI ng user ay hindi ginagalaw.
  Future<void> _saveOrDrop(ZoeLanguage lang) async {
    final saved = await _readSaved();
    if (saved != null && !saved.learned) return;
    final stats = await _stats.all();
    final best = LearnRules.auto(stats);
    if (best != null && best != saved?.help) {
      // Binura ng user sa Settings ang ganito ring natandaan → igalang.
      if (saved == null && await _readSetting(autoKey) == best.value) return;
      await _writeSaved(best, lang);
      await _writeSetting(autoKey, best.value);
      lastNote = 'kusang natandaan: ${best.value}';
    } else if (saved != null && LearnRules.drop(stats, saved.help)) {
      await _dropSaved();
      await _writeSetting(autoKey, ''); // si Zoe ang nag-alis, hindi ang user
      lastNote = 'kinalimutan: ${saved.help.value}';
    }
  }

  Future<void> _safe(Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      debugPrint('HopeLearner failed: $e');
    }
  }
}

/// Isang gamit ng tulong na naghihintay ng resulta.
class _Use {
  _Use(this.talk, this.topic, this.help);

  /// HopeSession.startedAt — pagkakakilanlan ng usapan.
  final DateTime talk;
  final String topic;
  final StressHelp help;

  /// May resulta na (isa lang bawat gamit).
  bool done = false;

  /// Ang resulta ay galing sa 👍 (mababawi).
  bool byVote = false;
}