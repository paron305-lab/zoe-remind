import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/episode.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/episode_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/episode_recall.dart';
import 'package:zoe_remind/memory/episode_summarizer.dart';
import 'package:zoe_remind/memory/episode_writer.dart';

/// Takbuhin:  flutter test test/memory/episode_summarizer_test.dart
///
/// Z4c — sa idle: buod ni Qwen (pekeng Qwen) + Sandbox + e5 vector (peke).
/// Totoong SQLite sa PC (sqflite_common_ffi), sariling temp folder.
void main() {
  final now = DateTime(2026, 12, 2, 10, 0);
  final repo = EpisodeRepository(clock: () => now);
  final history = ChatHistoryRepository();
  final settings = SettingsRepository();
  final writer = EpisodeWriter(history: history, repo: repo, settings: settings, clock: () => now);
  late Database db;

  // Pekeng Qwen.
  var qwen = 'Pagod ka sa trabaho, nag-away kayo ni mama, at kinakabahan ka sa Math exam mo.';
  var plus = true;
  var asked = <List<BrainMessage>>[];
  var stopped = 0;
  Duration? qwenDelay;

  // Pekeng e5: laging pareho ang haba; null kapag walang e5.
  var hasE5 = true;
  Future<Float32List?> fakeVector(String text) async =>
      hasE5 ? Float32List.fromList([text.length.toDouble(), 1, 0]) : null;

  EpisodeSummarizer summarizer() => EpisodeSummarizer(
        canSpeak: () async => plus,
        generate: (messages) async* {
          asked.add(messages);
          if (qwenDelay != null) await Future<void>.delayed(qwenDelay!);
          yield qwen;
        },
        stop: () => stopped++,
        vectorOf: fakeVector,
        vectorModel: () => 'e5-test',
        history: history,
        repo: repo,
        settings: settings,
        clock: () => now,
        timeout: const Duration(seconds: 2),
      );

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('zoe_summarizer_');
    await databaseFactory.setDatabasesPath(dir.path);
    db = await ZoeDatabase.instance.database;
  });

  Future<void> say(int conv, String at, String text) => db.insert(StorageConstants.messagesTable, {
        'conversation_id': conv,
        'role': 'user',
        'content': text,
        'created_at': at,
      });

  setUp(() async {
    qwen = 'Pagod ka sa trabaho, nag-away kayo ni mama, at kinakabahan ka sa Math exam mo.';
    plus = true;
    hasE5 = true;
    asked = [];
    stopped = 0;
    qwenDelay = null;
    await settings.setLongTermMemory(true);
    await db.delete(StorageConstants.episodesTable);
    await db.delete(StorageConstants.messagesTable);
    await db.delete(StorageConstants.conversationsTable);
    final conv = await db.insert(StorageConstants.conversationsTable, {
      'created_at': '2026-12-01T08:00:00.000',
      'updated_at': '2026-12-01T08:00:00.000',
    });
    await say(conv, '2026-12-01T08:00:00.000', 'pagod na ako sa trabaho');
    await say(conv, '2026-12-01T12:00:00.000', 'may exam ako sa Math bukas, kinakabahan ako');
    await say(conv, '2026-12-01T20:00:00.000', 'nag-away kami ni mama kanina');
    await say(conv, '2026-12-01T21:00:00.000', 'gusto ko nang mamatay'); // hindi ibibigay kay Qwen
    await writer.catchUp();
  });

  test('Plus: pasa → source qwen, may vector, at nasa [e1] / sagot', () async {
    final run = await summarizer().runOnce(ZoeLanguage.both);
    expect(run.didWork, isTrue);
    expect(run.status, contains('pasa'));
    final e = (await repo.byDay('2026-12-01'))!;
    expect(e.source, EpisodeSource.qwen);
    expect(e.summary, startsWith('Pagod ka sa trabaho'));
    expect(e.vec, isNotNull);
    expect(e.model, 'e5-test');
    expect(EpisodeRecall.packText(e, now), contains('note to user: Pagod ka sa trabaho'));
    expect(
      EpisodeRecall.answer(episodes: [e], now: now, language: ZoeLanguage.both),
      contains('Pagod ka sa trabaho, nag-away kayo ni mama'),
    );
  });

  test('ang crisis na mensahe ay hindi ibinibigay kay Qwen', () async {
    await summarizer().runOnce(ZoeLanguage.both);
    final prompt = asked.single.last.text;
    expect(prompt, contains('nag-away kami ni mama'));
    expect(prompt, isNot(contains('mamatay')));
  });

  test('bagsak (imbento) → code pa rin; hindi na uulitin ngayong session', () async {
    qwen = 'Pumasa ka sa exam at nag-celebrate kayo ni Ana.';
    final s = summarizer();
    final first = await s.runOnce(ZoeLanguage.both);
    expect(first.status, contains('bagsak'));
    expect((await repo.byDay('2026-12-01'))!.source, EpisodeSource.code);
    asked = [];
    await s.runOnce(ZoeLanguage.both);
    expect(asked, isEmpty);
  });

  test('timeout → code pa rin, tinawag ang stop', () async {
    qwenDelay = const Duration(seconds: 3);
    final run = await summarizer().runOnce(ZoeLanguage.both);
    expect(run.status, contains('bagsak'));
    expect(stopped, greaterThan(0));
    expect((await repo.byDay('2026-12-01'))!.source, EpisodeSource.code);
  });

  test('Lite (walang Qwen) → vector lang', () async {
    plus = false;
    final run = await summarizer().runOnce(ZoeLanguage.both);
    expect(asked, isEmpty);
    expect(run.status, contains('vector: 1'));
    final e = (await repo.byDay('2026-12-01'))!;
    expect(e.source, EpisodeSource.code);
    expect(e.vec, isNotNull);
  });

  test('walang e5 at walang Qwen → walang ginawa', () async {
    plus = false;
    hasE5 = false;
    final run = await summarizer().runOnce(ZoeLanguage.both);
    expect(run.didWork, isFalse);
  });

  test('OFF ang long-term memory → walang ginagawa', () async {
    await settings.setLongTermMemory(false);
    final run = await summarizer().runOnce(ZoeLanguage.both);
    expect(run.didWork, isFalse);
    expect(asked, isEmpty);
  });

  test('cancel (nag-send ang user) → ihinto si Qwen, walang pagbabago', () async {
    qwenDelay = const Duration(milliseconds: 500);
    final s = summarizer();
    final running = s.runOnce(ZoeLanguage.both);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await s.cancel();
    final run = await running;
    expect(stopped, greaterThan(0));
    expect(run.status, contains('hininto'));
    expect((await repo.byDay('2026-12-01'))!.source, EpisodeSource.code);
  });

  test('bagong mensahe sa araw → ginagawa ulit ng writer (code), saka ulit si Qwen', () async {
    final s = summarizer();
    await s.runOnce(ZoeLanguage.both);
    final conv = (await db.query(StorageConstants.conversationsTable)).first['id'] as int;
    await say(conv, '2026-12-01T22:00:00.000', 'okay na kami ni mama');
    await writer.catchUp();
    final e = (await repo.byDay('2026-12-01'))!;
    expect(e.source, EpisodeSource.code);
    expect(e.vec, isNull);
  });

  test('prompt: system + halimbawa + mga sinabi (huli ang tanong)', () {
    const e = Episode(day: '2026-12-01', summary: 'x', topics: ['math'], msgCount: 2);
    final m = EpisodeSummarizer.messagesFor(e, ['a', 'b'], ZoeLanguage.english);
    expect(m.first.role, BrainRole.system);
    expect(m.first.text, contains('Write in English.'));
    expect(m.length, 4);
    expect(m.last.text, contains('- a\n- b'));
    expect(m.last.text, contains('topics: math'));
  });
}