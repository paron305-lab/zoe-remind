import 'package:flutter/foundation.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/chat_message.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';

/// Ang tanging nagbabasa/nagsusulat ng ai_conversations + ai_messages.
/// Zoe Chat (later) → startConversation() + addMessage().
/// Settings › Privacy & Memory → count, list, clearAll().
///
/// Z4: binabasa ng EpisodeWriter ang mga mensahe ng user bawat araw
/// ([userTextsByDay]). Kapag binura ang chat ([deleteConversation] /
/// [clearAll]), nabubura rin ang buod (episodes) ng mga araw na iyon (Z4d: at
/// ang weekly ng mga linggong iyon) —
/// galing kasi sa mga mensaheng iyon. Gagawin ulit ng EpisodeWriter mula sa
/// natirang mensahe (kung ≥ 3 pa).
class ChatHistoryRepository {
  static const _conv = StorageConstants.conversationsTable;
  static const _msg = StorageConstants.messagesTable;
  static const _episodes = StorageConstants.episodesTable;

  /// Tumataas kada may nabago, para mag-refresh ang Settings / Chat.
  static final changes = ValueNotifier<int>(0);

  String _now() => DateTime.now().toIso8601String();

  Future<int> startConversation({String? title}) async {
    final db = await ZoeDatabase.instance.database;
    final now = _now();
    final id = await db.insert(_conv, {'title': title, 'created_at': now, 'updated_at': now});
    changes.value++;
    return id;
  }

  /// role = 'user' o 'zoe'.
  Future<int> addMessage(int conversationId, String role, String content) async {
    final db = await ZoeDatabase.instance.database;
    final now = _now();
    final id = await db.transaction((txn) async {
      final id = await txn.insert(_msg, {
        'conversation_id': conversationId,
        'role': role,
        'content': content,
        'created_at': now,
      });
      await txn.update(_conv, {'updated_at': now},
          where: 'id = ?', whereArgs: [conversationId]);
      return id;
    });
    changes.value++;
    return id;
  }

  /// Dec 5 (script muna): palitan ang laman ng isang mensahe (hal. ang
  /// script line ni Zoe → sagot ni Qwen nang dumating). Hindi binabago ang
  /// oras. Walang row → walang nangyayari.
  Future<void> updateMessage(int id, String content) async {
    final db = await ZoeDatabase.instance.database;
    final n = await db.update(_msg, {'content': content}, where: 'id = ?', whereArgs: [id]);
    if (n > 0) changes.value++;
  }

  Future<int> messageCount() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM $_msg');
    return (rows.first['n'] as int?) ?? 0;
  }

  /// Pinakabago sa taas. Title = sariling title o unang mensahe ng user.
  Future<List<ChatConversation>> conversations() async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.rawQuery('''
      SELECT c.id, c.title, c.updated_at,
             (SELECT COUNT(*) FROM $_msg m WHERE m.conversation_id = c.id) AS n,
             (SELECT content FROM $_msg m WHERE m.conversation_id = c.id
                AND m.role = 'user' ORDER BY m.created_at ASC LIMIT 1) AS first_user,
             (SELECT content FROM $_msg m WHERE m.conversation_id = c.id
                ORDER BY m.created_at DESC LIMIT 1) AS last_msg
      FROM $_conv c
      ORDER BY c.updated_at DESC
    ''');
    return [
      for (final r in rows)
        if (((r['n'] as int?) ?? 0) > 0)
          ChatConversation(
            id: r['id'] as int,
            title: (r['title'] as String?)?.trim().isNotEmpty == true
                ? r['title'] as String
                : ((r['first_user'] as String?) ?? 'Chat with Zoe'),
            messageCount: (r['n'] as int?) ?? 0,
            lastMessage: (r['last_msg'] as String?) ?? '',
            updatedAt: DateTime.tryParse(r['updated_at'] as String) ?? DateTime.now(),
          ),
    ];
  }

  Future<List<ChatMessage>> messages(int conversationId) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(_msg,
        where: 'conversation_id = ?',
        whereArgs: [conversationId],
        orderBy: 'created_at ASC, id ASC');
    return rows.map(ChatMessage.fromRow).toList();
  }

  /// Z4: mga mensahe ng USER mula [fromDay] hanggang bago ang [toDay]
  /// ('yyyy-MM-dd'), naka-grupo bawat araw (luma muna).
  /// Gumagana ang string compare kasi local ISO ang created_at
  /// ("2026-12-01T23:59…" < "2026-12-02").
  Future<Map<String, List<String>>> userTextsByDay(String fromDay, String toDay) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _msg,
      columns: ['content', 'created_at'],
      where: "role = 'user' AND created_at >= ? AND created_at < ?",
      whereArgs: [fromDay, toDay],
      orderBy: 'created_at ASC, id ASC',
    );
    final out = <String, List<String>>{};
    for (final r in rows) {
      final at = (r['created_at'] as String?) ?? '';
      if (at.length < 10) continue;
      (out[at.substring(0, 10)] ??= []).add((r['content'] as String?) ?? '');
    }
    return out;
  }

  /// H5d: kailan ang huling mensahe ng USER bago ang [before], o null (wala pa /
  /// nabura na). Para sa "ilang araw na walang chat" ng Mood matrix.
  Future<DateTime?> lastUserAt(DateTime before) async {
    final db = await ZoeDatabase.instance.database;
    final rows = await db.query(
      _msg,
      columns: ['created_at'],
      where: "role = 'user' AND created_at < ?",
      whereArgs: [before.toIso8601String()],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DateTime.tryParse((rows.first['created_at'] as String?) ?? '');
  }

  Future<void> deleteConversation(int id) async {
    final db = await ZoeDatabase.instance.database;
    await db.transaction((txn) async {
      // Z4: mga araw ng usapang ito → burahin ang buod ng mga araw na iyon.
      final days = await txn.rawQuery(
        'SELECT DISTINCT substr(created_at, 1, 10) AS d FROM $_msg WHERE conversation_id = ?',
        [id],
      );
      final list = [for (final r in days) if (r['d'] is String) r['d'] as String];
      if (list.isNotEmpty) {
        final marks = List.filled(list.length, '?').join(', ');
        await txn.delete(_episodes, where: "scope = 'day' AND day IN ($marks)", whereArgs: list);
        // Z4d: pati ang weekly ng mga linggong iyon (galing din sa usapang ito).
        final weeks = <String>{
          for (final d in list)
            if (_mondayOf(d) case final m?) m,
        }.toList();
        if (weeks.isNotEmpty) {
          final wm = List.filled(weeks.length, '?').join(', ');
          await txn.delete(_episodes, where: "scope = 'week' AND day IN ($wm)", whereArgs: weeks);
        }
      }
      await txn.delete(_msg, where: 'conversation_id = ?', whereArgs: [id]);
      await txn.delete(_conv, where: 'id = ?', whereArgs: [id]);
    });
    changes.value++;
    EpisodeRepository.notifyChanged();
  }

  /// Z4d: Lunes ng linggo ng 'yyyy-MM-dd' (o null kapag hindi petsa).
  static String? _mondayOf(String day) {
    final d = DateTime.tryParse(day);
    if (d == null) return null;
    final m = DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
    return '${m.year.toString().padLeft(4, '0')}-${m.month.toString().padLeft(2, '0')}-${m.day.toString().padLeft(2, '0')}';
  }

  /// Burahin lahat ng chat. Hindi ginagalaw ang tasks/reminders/notes.
  /// Z4: kasama ang lahat ng episode (buod ng chat).
  Future<void> clearAll() async {
    final db = await ZoeDatabase.instance.database;
    await db.transaction((txn) async {
      await txn.delete(_msg);
      await txn.delete(_conv);
      await txn.delete(_episodes);
    });
    changes.value++;
    EpisodeRepository.notifyChanged();
  }
}