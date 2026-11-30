import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/supabase/report_service.dart';

/// Takbuhin:  flutter test test/supabase/report_service_test.dart
///
/// Z2 — "I-report ang sagot na ito" (walang database, walang Supabase):
/// walang ipinapadala kapag hindi pumayag; laman ng row (walang user ID);
/// offline → queue → ipinapadala mamaya; limit 10 / araw; queue ≤ 20;
/// sirang queue → hindi crash; "Burahin lahat" (prefix ai_report_).
void main() {
  late Map<String, String> store;
  late List<Map<String, dynamic>> sent;
  late bool online;
  late DateTime now;

  ReportService service() => ReportService(
        read: (k) async => store[k],
        write: (k, v) async => store[k] = v,
        send: (row) async {
          if (!online) return false;
          sent.add(row);
          return true;
        },
        clock: () => now,
      );

  setUp(() {
    store = {};
    sent = [];
    online = true;
    now = DateTime(2026, 11, 30, 10, 0);
  });

  AiReport report({ReportReason reason = ReportReason.wrong, String? note}) => AiReport(
        reason: reason,
        note: note,
        userMessage: 'pagod na ako, may meeting pa bukas',
        zoeReply: 'Pahinga ka muna ha, may meeting ka pa bukas ng 9 💜',
        model: 'Qwen3.5-2B',
        lang: 'taglish',
      );

  group('pahintulot', () {
    test('"Huwag na" (agreed: false) → walang ipinapadala, walang queue, hindi nabibilang', () async {
      final s = service();
      final out = await s.submit(report(), agreed: false);
      expect(out, ReportOutcome.notSent);
      expect(sent, isEmpty);
      expect(await s.queued(), 0);
      expect(await s.todayCount(), 0);
      expect(store, isEmpty);
    });

    test('"Ipadala" → naipadala', () async {
      final out = await service().submit(report(), agreed: true);
      expect(out, ReportOutcome.sent);
      expect(sent, hasLength(1));
    });
  });

  group('laman ng row', () {
    test('tanong + sagot + dahilan lang — walang user ID / pangalan / device', () async {
      await service().submit(report(note: '  imbento ang oras  '), agreed: true);
      final row = sent.single;
      expect(row.keys.toSet(),
          {'reason', 'note', 'user_message', 'zoe_reply', 'model', 'app_version', 'lang'});
      expect(row['reason'], 'wrong');
      expect(row['note'], 'imbento ang oras');
      expect(row['user_message'], 'pagod na ako, may meeting pa bukas');
      expect(row['lang'], 'taglish');
      expect(row['app_version'], ReportService.appVersion);
    });

    test('walang sulat → null; sobrang haba → pinuputol', () {
      expect(report(note: '   ').toRow()['note'], isNull);
      final long = AiReport(
        reason: ReportReason.other,
        note: 'n' * 900,
        userMessage: 'u' * 3000,
        zoeReply: 'z' * 5000,
      ).toRow();
      expect((long['note'] as String).length, ReportService.maxNote);
      expect((long['user_message'] as String).length, ReportService.maxUserMessage);
      expect((long['zoe_reply'] as String).length, ReportService.maxZoeReply);
    });

    test('mga dahilan = check ng Supabase table', () {
      expect(ReportReason.values.map((r) => r.name),
          ['offensive', 'wrong', 'unsafe', 'other']);
    });
  });

  group('offline', () {
    test('walang internet → queued; pagbalik → flush ang nagpapadala', () async {
      final s = service();
      online = false;
      expect(await s.submit(report(), agreed: true), ReportOutcome.queued);
      expect(sent, isEmpty);
      expect(await s.queued(), 1);

      online = true;
      expect(await s.flush(), 1);
      expect(sent, hasLength(1));
      expect(await s.queued(), 0);
    });

    test('susunod na report → ipinapadala muna ang naka-queue (pagkakasunod)', () async {
      final s = service();
      online = false;
      await s.submit(report(reason: ReportReason.offensive), agreed: true);
      online = true;
      await s.submit(report(reason: ReportReason.unsafe), agreed: true);
      expect(sent.map((r) => r['reason']), ['offensive', 'unsafe']);
      expect(await s.queued(), 0);
    });

    test('nagta-throw ang send → queued (hindi crash)', () async {
      final s = ReportService(
        read: (k) async => store[k],
        write: (k, v) async => store[k] = v,
        send: (_) async => throw Exception('network'),
        clock: () => now,
      );
      expect(await s.submit(report(), agreed: true), ReportOutcome.queued);
      expect(await s.queued(), 1);
    });

    test('queue ≤ ${ReportService.maxQueue} — pinakaluma ang tinatanggal', () async {
      store[ReportService.queueKey] = jsonEncode([
        for (var i = 0; i < ReportService.maxQueue; i++)
          {'reason': 'other', 'user_message': 'old $i', 'zoe_reply': 'r'},
      ]);
      final s = service();
      online = false;
      await s.submit(report(), agreed: true);
      expect(await s.queued(), ReportService.maxQueue);
      final queue = jsonDecode(store[ReportService.queueKey]!) as List;
      expect((queue.first as Map)['user_message'], 'old 1');
      expect((queue.last as Map)['user_message'], 'pagod na ako, may meeting pa bukas');
    });

    test('sirang queue → binabalewala, hindi crash', () async {
      store[ReportService.queueKey] = '{hindi json';
      final s = service();
      expect(await s.queued(), 0);
      expect(await s.flush(), 0);
      expect(await s.submit(report(), agreed: true), ReportOutcome.sent);
    });
  });

  group('limit', () {
    test('max ${ReportService.maxPerDay} bawat araw; bukas → pwede ulit', () async {
      final s = service();
      for (var i = 0; i < ReportService.maxPerDay; i++) {
        expect(await s.submit(report(), agreed: true), ReportOutcome.sent);
      }
      expect(await s.submit(report(), agreed: true), ReportOutcome.limit);
      expect(sent, hasLength(ReportService.maxPerDay));

      now = now.add(const Duration(days: 1));
      expect(await s.submit(report(), agreed: true), ReportOutcome.sent);
      expect(await s.todayCount(), 1);
    });

    test('kasama sa bilang ang naka-queue (offline)', () async {
      final s = service();
      online = false;
      for (var i = 0; i < ReportService.maxPerDay; i++) {
        await s.submit(report(), agreed: true);
      }
      expect(await s.submit(report(), agreed: true), ReportOutcome.limit);
      expect(await s.queued(), ReportService.maxPerDay);
    });
  });

  test('lahat ng key ay nagsisimula sa "ai_report_" (nabubura sa Burahin lahat)', () async {
    final s = service();
    online = false;
    await s.submit(report(), agreed: true);
    expect(store.keys, everyElement(startsWith(ReportService.keyPrefix)));
  });
}