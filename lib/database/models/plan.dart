import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/core/utils/zoe_date.dart';

/// Estado ng isang balak (P2 / P3).
enum PlanStatus {
  /// Bagong natandaan, hindi pa naipapaalala.
  pending,

  /// "Mamaya" sa paalala → isang beses pa sa parehong araw (P3).
  snoozed,

  /// Naipaalala na (hindi na uulitin).
  nudged,

  /// "Oo, tuloy" / "natuloy".
  done,

  /// "Huwag na" / "Hindi na".
  dismissed,

  /// Ginawang reminder ("⏰ Gawing reminder").
  converted;

  static PlanStatus fromDb(String? s) =>
      values.firstWhere((v) => v.name == s, orElse: () => PlanStatus.pending);

  /// Buhay pa (pwedeng ipaalala / isama sa Context Pack / schedule).
  bool get isActive =>
      this == PlanStatus.pending || this == PlanStatus.snoozed || this == PlanStatus.nudged;
}

/// Isang balak na kusang natandaan ni Zoe sa usapan (plans table, v17).
///   "Gusto ko puntahan yung bagong store" · 2026-11-30 · pending
class Plan {
  const Plan({
    this.id,
    required this.text,
    required this.dueDate,
    this.dueTime,
    this.status = PlanStatus.pending,
    required this.createdAt,
    this.nudgedAt,
  });

  final int? id;

  /// Ang balak lang, sa sariling salita ng user.
  final String text;

  /// 'yyyy-MM-dd'.
  final String dueDate;

  /// 'HH:mm', o null (buong araw).
  final String? dueTime;
  final PlanStatus status;
  final DateTime createdAt;

  /// Huling paalala / "Mamaya" (P3).
  final DateTime? nudgedAt;

  DateTime get day => ZoeDate.parseKey(dueDate);

  TimeOfDay? get time {
    final t = dueTime;
    if (t == null || t.isEmpty) return null;
    try {
      return ZoeDate.parseTime(t);
    } catch (_) {
      return null;
    }
  }

  /// RagLearning-style na key para sa Context Pack ('plan#3').
  String get ref => 'plan#$id';

  factory Plan.fromRow(Map<String, Object?> r) => Plan(
        id: r['id'] as int?,
        text: ((r['text'] as String?) ?? '').trim(),
        dueDate: (r['due_date'] as String?) ?? '',
        dueTime: r['due_time'] as String?,
        status: PlanStatus.fromDb(r['status'] as String?),
        createdAt: DateTime.tryParse((r['created_at'] as String?) ?? '') ?? DateTime(2000),
        nudgedAt: DateTime.tryParse((r['nudged_at'] as String?) ?? ''),
      );

  Plan copyWith({PlanStatus? status, DateTime? nudgedAt}) => Plan(
        id: id,
        text: text,
        dueDate: dueDate,
        dueTime: dueTime,
        status: status ?? this.status,
        createdAt: createdAt,
        nudgedAt: nudgedAt ?? this.nudgedAt,
      );

  @override
  String toString() => 'Plan($id, "$text", $dueDate${dueTime == null ? '' : ' $dueTime'}, ${status.name})';
}