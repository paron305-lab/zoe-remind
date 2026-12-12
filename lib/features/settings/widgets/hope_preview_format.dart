import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/features/chat/models/chat_entry.dart';

/// ZoeHope H3d — teksto ng card / oras para sa Developer › 20 Flow preview.
/// Pure (walang database) → `flutter test test/hope/hope_preview_format_test.dart`.
class HopePreviewFormat {
  const HopePreviewFormat._();

  /// Isang linya para sa card ng alok (silip lang, walang sine-save):
  ///   "⏰ Reminder: Pahinga na 💜 · ngayon 9:00 PM"
  ///   "✅ Task: Thesis · ngayon"
  ///   "🪜 Steps (report · work): 1) Buksan ang file  2) …  3) …"
  ///   "🏆 Panalo: na-submit ko yung report"
  static String card(ConfirmEntry c, {required DateTime now}) {
    final r = c.reminder;
    if (r != null) {
      final when = [
        if (r.date != null) day(r.date!, now),
        if (r.time != null) time(r.time!),
      ];
      return '⏰ Reminder: ${r.title}${when.isEmpty ? ' · (walang oras)' : ' · ${when.join(' ')}'}';
    }
    final t = c.task;
    if (t != null) {
      final when = [
        if (t.date != null) day(t.date!, now),
        if (t.time != null) time(t.time!),
      ];
      return '✅ Task: ${t.title}${when.isEmpty ? '' : ' · ${when.join(' ')}'}';
    }
    final s = c.steps;
    if (s != null) {
      return '🪜 Steps (${s.item} · ${s.kind}${s.fromZoe ? ' · ✨ inayos ni Zoe' : ''}): ${steps(s.steps)}';
    }
    final m = c.memory;
    if (m != null) return '🏆 Panalo: ${m.content}';
    final n = c.note;
    if (n != null) return '📝 Note: ${n.title}';
    return '(card)';
  }

  /// "1) a  2) b  3) c".
  static String steps(List<String> steps) =>
      [for (var i = 0; i < steps.length; i++) '${i + 1}) ${steps[i]}'].join('  ');

  /// "ngayon" / "bukas" / "kahapon" / "12/25".
  static String day(DateTime d, DateTime now) {
    final a = DateTime(d.year, d.month, d.day);
    final b = DateTime(now.year, now.month, now.day);
    final diff = a.difference(b).inDays;
    if (diff == 0) return 'ngayon';
    if (diff == 1) return 'bukas';
    if (diff == -1) return 'kahapon';
    return '${d.month}/${d.day}';
  }

  /// "9:00 PM", "12:05 AM".
  static String time(TimeOfDay t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  /// Pinaikling hilaw na sagot ni Qwen (isang linya, ≤ [max] letra).
  static String raw(String text, {int max = 160}) {
    final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return flat.length <= max ? flat : '${flat.substring(0, max)}…';
  }
}