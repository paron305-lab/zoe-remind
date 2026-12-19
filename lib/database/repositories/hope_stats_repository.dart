import 'package:zoe_remind/ai/hope/hope_learner.dart';
import 'package:zoe_remind/ai/hope/learn_rules.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H5e — ang tanging nagbabasa / nagsusulat ng `hope_stats` (DB v22).
///
/// Isang row bawat topic × tulong: ilang beses ginamit, gumaan, hindi gumana.
/// Bilang lang, walang mensahe ng user. Kasama sa "Burahin lahat".
class HopeStatsRepository implements HopeStatsStore {
  HopeStatsRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _table = StorageConstants.hopeStatsTable;

  final DateTime Function() _clock;

  @override
  Future<List<HelpStat>> all() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, orderBy: 'topic, help');
    return [
      for (final r in rows)
        if (StressHelp.fromValue(r['help'] as String?) case final help?)
          HelpStat(
            topic: r['topic'] as String,
            help: help,
            tries: (r['tries'] as int?) ?? 0,
            helped: (r['helped'] as int?) ?? 0,
            hurt: (r['hurt'] as int?) ?? 0,
            lastAt: DateTime.tryParse((r['last_at'] as String?) ?? ''),
          ),
    ];
  }

  @override
  Future<void> bump(String topic, StressHelp help, {int tries = 0, int helped = 0, int hurt = 0}) async {
    final db = await ZoeDatabase.instance.database;
    await db.transaction((txn) async {
      await txn.rawInsert(
        'INSERT OR IGNORE INTO $_table (topic, help, tries, helped, hurt, last_at) VALUES (?, ?, 0, 0, 0, ?)',
        [topic, help.value, _clock().toIso8601String()],
      );
      // MAX: hindi bababa sa 0 (pagbawi ng 👍).
      await txn.rawUpdate(
        'UPDATE $_table SET tries = MAX(0, tries + ?), helped = MAX(0, helped + ?), '
        'hurt = MAX(0, hurt + ?), last_at = ? WHERE topic = ? AND help = ?',
        [tries, helped, hurt, _clock().toIso8601String(), topic, help.value],
      );
    });
  }

  /// Developer › 22 › "Burahin ang natutunan".
  @override
  Future<void> clear() async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table);
  }
}