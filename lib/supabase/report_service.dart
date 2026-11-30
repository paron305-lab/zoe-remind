import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/supabase/supabase_service.dart';

/// Bakit ni-report (kapareho ng check sa Supabase `ai_reports.reason`).
enum ReportReason {
  offensive('Offensive', 'Nakakasakit'),
  wrong('Wrong / made up', 'Mali / imbento'),
  unsafe('Unsafe', 'Hindi ligtas'),
  other('Other', 'Iba pa');

  const ReportReason(this.en, this.tl);
  final String en;
  final String tl;

  static ReportReason? fromName(String? name) => values.asNameMap()[name];
}

/// Isang report — ito LANG ang ipinapadala: tanong ng user + sagot ni Zoe
/// (+ dahilan, sulat, model, bersyon ng app, wika). Walang user ID, pangalan,
/// device ID, ibang chat, memory o note.
class AiReport {
  const AiReport({
    required this.reason,
    required this.userMessage,
    required this.zoeReply,
    this.note,
    this.model,
    this.appVersion = ReportService.appVersion,
    this.lang,
  });

  final ReportReason reason;
  final String? note;
  final String userMessage;
  final String zoeReply;
  final String? model;
  final String appVersion;

  /// 'en' / 'tl' / 'taglish'.
  final String? lang;

  /// Row para sa Supabase (pinuputol ayon sa limit ng table).
  Map<String, dynamic> toRow() {
    final n = note?.trim();
    return {
      'reason': reason.name,
      'note': n == null || n.isEmpty ? null : _cut(n, ReportService.maxNote),
      'user_message': _cut(userMessage, ReportService.maxUserMessage),
      'zoe_reply': _cut(zoeReply, ReportService.maxZoeReply),
      'model': model,
      'app_version': appVersion,
      'lang': lang,
    };
  }

  /// Galing sa queue (settings). null kapag sira ang laman.
  static AiReport? fromRow(Map<String, dynamic> m) {
    final reason = ReportReason.fromName(m['reason'] as String?);
    final user = m['user_message'];
    final reply = m['zoe_reply'];
    if (reason == null || user is! String || reply is! String) return null;
    return AiReport(
      reason: reason,
      note: m['note'] as String?,
      userMessage: user,
      zoeReply: reply,
      model: m['model'] as String?,
      appVersion: (m['app_version'] as String?) ?? ReportService.appVersion,
      lang: m['lang'] as String?,
    );
  }

  static String _cut(String s, int max) => s.length <= max ? s : s.substring(0, max);
}

/// Resulta ng [ReportService.submit].
enum ReportOutcome {
  /// Naipadala na sa Supabase.
  sent,

  /// Walang internet / pumalya → naka-queue sa phone, ipapadala mamaya.
  queued,

  /// Umabot na sa [ReportService.maxPerDay] ngayong araw.
  limit,

  /// Hindi pumayag ang user ("Huwag na") — walang ipinadala, walang na-queue.
  notSent,
}

/// Z2 — "I-report ang sagot na ito" (Google Play AI-Generated Content policy).
///
///   user: ⋯ → I-report → pumili ng dahilan → "Ipadala"
///     → [submit] (agreed: true) → Supabase `ai_reports` (insert lang)
///     → walang internet → queue sa phone (settings `ai_report_queue`)
///     → [flush] sa susunod na report / pagbukas ng chat
///   "Huwag na" → [submit] (agreed: false) → WALANG ipinapadala.
///
/// Limit: [maxPerDay] report bawat araw (binibilang sa phone, kasama ang
/// naka-queue). Queue: hanggang [maxQueue] (pinakaluma ang tinatanggal).
/// "Burahin lahat" → nabubura ang queue at bilang (prefix `ai_report_`,
/// WipeRepository.userSettingPrefixes).
///
/// Sa test: ipasa ang [read], [write], [send], [clock] — walang database,
/// walang Supabase → `flutter test test/supabase/report_service_test.dart`.
class ReportService {
  ReportService({
    Future<String?> Function(String key)? read,
    Future<void> Function(String key, String value)? write,
    Future<bool> Function(Map<String, dynamic> row)? send,
    DateTime Function()? clock,
  })  : _read = read ?? SettingsRepository().getValue,
        _write = write ?? SettingsRepository().setValue,
        _send = send ?? _insert,
        _clock = clock ?? DateTime.now;

  static final instance = ReportService();

  /// Pangalan ng table sa Supabase (tingnan ang claude/z2-report-design.md).
  static const table = 'ai_reports';

  /// Settings keys (nagsisimula sa [keyPrefix] → nabubura sa "Burahin lahat").
  static const keyPrefix = 'ai_report_';
  static const queueKey = 'ai_report_queue';
  static const dayKey = 'ai_report_day';

  static const maxPerDay = 10;
  static const maxQueue = 20;
  static const maxNote = 500;
  static const maxUserMessage = 1000;
  static const maxZoeReply = 2000;

  /// Bersyon ng app (pubspec: version). Palitan kasabay ng pubspec.
  static const appVersion = '1.0.0+2';

  final Future<String?> Function(String key) _read;
  final Future<void> Function(String key, String value) _write;
  final Future<bool> Function(Map<String, dynamic> row) _send;
  final DateTime Function() _clock;

  /// Isa-isa lang ang submit / flush (para hindi magulo ang queue).
  Future<void> _lock = Future.value();

  Future<T> _locked<T>(Future<T> Function() f) {
    final run = _lock.then((_) => f());
    _lock = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Ipadala ang [report]. [agreed] = pinindot ng user ang "Ipadala".
  /// false → walang ipinapadala, walang na-queue ([ReportOutcome.notSent]).
  /// Hindi nagta-throw.
  Future<ReportOutcome> submit(AiReport report, {required bool agreed}) {
    if (!agreed) return Future.value(ReportOutcome.notSent);
    return _locked(() async {
      try {
        if (await _todayCount() >= maxPerDay) return ReportOutcome.limit;
        await _countOne();
        // Naunang naka-queue muna (pagkakasunod), saka ito.
        await _flushQueue();
        final row = report.toRow();
        if (await _trySend(row)) return ReportOutcome.sent;
        await _enqueue(row);
        return ReportOutcome.queued;
      } catch (e) {
        debugPrint('ReportService submit failed: $e');
        return ReportOutcome.queued;
      }
    });
  }

  /// Ipadala ang naka-queue (hal. pagbukas ng chat). Ibinabalik kung ilan ang
  /// naipadala. Hindi nagta-throw.
  Future<int> flush() => _locked(() async {
        try {
          return await _flushQueue();
        } catch (e) {
          debugPrint('ReportService flush failed: $e');
          return 0;
        }
      });

  /// Ilan ang naghihintay sa phone (para sa Developer / test).
  Future<int> queued() async => (await _queue()).length;

  /// Ilang report na ngayong araw.
  Future<int> todayCount() => _todayCount();

  // ─────────────────────────────── loob ───────────────────────────────

  Future<bool> _trySend(Map<String, dynamic> row) async {
    try {
      return await _send(row);
    } catch (e) {
      debugPrint('ReportService send failed: $e');
      return false;
    }
  }

  Future<int> _flushQueue() async {
    final queue = await _queue();
    if (queue.isEmpty) return 0;
    var sent = 0;
    final left = <Map<String, dynamic>>[];
    for (final row in queue) {
      // Kapag may pumalya, huwag nang subukan ang iba (malamang offline).
      if (left.isEmpty && await _trySend(row)) {
        sent++;
      } else {
        left.add(row);
      }
    }
    await _saveQueue(left);
    return sent;
  }

  Future<List<Map<String, dynamic>>> _queue() async {
    final raw = await _read(queueKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return [
        for (final item in list)
          if (item is Map<String, dynamic> && AiReport.fromRow(item) != null)
            AiReport.fromRow(item)!.toRow(),
      ];
    } catch (_) {
      return []; // sirang laman → simula ulit
    }
  }

  Future<void> _enqueue(Map<String, dynamic> row) async {
    final queue = await _queue();
    queue.add(row);
    while (queue.length > maxQueue) {
      queue.removeAt(0);
    }
    await _saveQueue(queue);
  }

  Future<void> _saveQueue(List<Map<String, dynamic>> queue) =>
      _write(queueKey, queue.isEmpty ? '' : jsonEncode(queue));

  String get _today {
    final d = _clock();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  /// Laman ng [dayKey]: "2026-11-30|3".
  Future<int> _todayCount() async {
    final raw = await _read(dayKey) ?? '';
    final parts = raw.split('|');
    if (parts.length != 2 || parts[0] != _today) return 0;
    return int.tryParse(parts[1]) ?? 0;
  }

  Future<void> _countOne() async {
    final n = await _todayCount();
    await _write(dayKey, '$_today|${n + 1}');
  }

  /// Supabase insert (walang select — insert-only ang RLS).
  /// Offline / walang keys / pumalya → false (iku-queue).
  static Future<bool> _insert(Map<String, dynamic> row) async {
    final client = SupabaseService.client;
    if (client == null) return false;
    try {
      await client.from(table).insert(row).timeout(const Duration(seconds: 10));
      return true;
    } catch (e) {
      debugPrint('[Report] Insert failed: $e');
      return false;
    }
  }
}