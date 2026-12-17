import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';

/// Takbuhin:  flutter test test/database/chat_last_user_test.dart
///
/// ZoeHope H5d: ChatHistoryRepository.lastUserAt — kailan huling nag-chat ang
/// user bago ang isang oras (para sa "ilang araw na walang chat").
void main() {
  final repo = ChatHistoryRepository();
  late Database db;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('zoe_last_user_');
    await databaseFactory.setDatabasesPath(dir.path);
    db = await ZoeDatabase.instance.database;
  });

  Future<void> add(int conversation, String role, DateTime at) => db.insert(StorageConstants.messagesTable, {
        'conversation_id': conversation,
        'role': role,
        'content': 'x',
        'created_at': at.toIso8601String(),
      });

  test('walang mensahe → null; huling mensahe ng USER lang, bago ang ibinigay na oras', () async {
    final now = DateTime(2026, 12, 16, 15, 0);
    expect(await repo.lastUserAt(now), isNull);
    final conversation = await repo.startConversation();
    final old = DateTime(2026, 12, 11, 9, 30);
    await add(conversation, 'user', old);
    await add(conversation, 'zoe', DateTime(2026, 12, 14, 8, 0));
    await add(conversation, 'user', now); // ang mensahe ngayon
    expect(await repo.lastUserAt(now.subtract(const Duration(minutes: 1))), old);
  });
}