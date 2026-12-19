import 'package:zoe_remind/ai/hope/hope_repo.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';

/// Isang 👍 / 👎 sa linya ni Zoe (para sa Developer › 22).
class HopeVote {
  const HopeVote({required this.uid, required this.slotKey, required this.text, required this.vote, required this.at});

  final String uid;
  final String slotKey;
  final String text;

  /// 1 = 👍, −1 = 👎.
  final int vote;
  final DateTime? at;
}

/// ZoeHope H5e — ang tanging nagbabasa / nagsusulat ng `hope_votes` (DB v22).
///
/// 👍 / 👎 ng user sa mga linya ng zoe_hope.db. Ang may 👎 ay hindi na ipapakita
/// ulit ([HopeRepo.pick]), pati ang kaparehong text sa ibang slot. Linya ni Zoe
/// lang ang nakatabi, walang mensahe ng user. Kasama sa "Burahin lahat".
/// (Hiwalay sa hope_seen: 30 lang bawat slot ang itinatago roon, kaya mawawala
/// ang 👎.)
class HopeVotesRepository implements HopeVoteStore {
  HopeVotesRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _table = StorageConstants.hopeVotesTable;

  final DateTime Function() _clock;

  @override
  Future<HiddenLines> hidden() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, columns: ['uid', 'text'], where: 'vote < 0');
    if (rows.isEmpty) return HiddenLines.none;
    return HiddenLines(
      uids: {for (final r in rows) r['uid'] as String},
      texts: {for (final r in rows) r['text'] as String},
    );
  }

  /// [vote] 1 = 👍, −1 = 👎. [text] = ang linya sa db (may {name} pa).
  Future<void> set({required String uid, required String slotKey, required String text, required int vote}) async {
    final db = await ZoeDatabase.instance.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO $_table (uid, slot_key, text, vote, voted_at) VALUES (?, ?, ?, ?, ?)',
      [uid, slotKey, text, vote, _clock().toIso8601String()],
    );
  }

  /// Binawi ang 👍 / 👎.
  Future<void> remove(String uid) async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table, where: 'uid = ?', whereArgs: [uid]);
  }

  /// Lahat, pinakabago muna (Developer › 22).
  Future<List<HopeVote>> all() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_table, orderBy: 'voted_at DESC, uid');
    return [
      for (final r in rows)
        HopeVote(
          uid: r['uid'] as String,
          slotKey: r['slot_key'] as String,
          text: r['text'] as String,
          vote: r['vote'] as int,
          at: DateTime.tryParse(r['voted_at'] as String),
        ),
    ];
  }

  /// Developer › 22 › "Burahin ang 👍 / 👎" (makikita ulit lahat ng linya).
  Future<void> clear() async {
    final db = await ZoeDatabase.instance.database;
    await db.delete(_table);
  }
}