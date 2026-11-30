import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';

import '../ai/phrase_bank_data.dart';
import '../ai/small_talk_bank_data.dart';
import '../memory/companion_phrase_bank_data.dart';

/// Takbuhin:  flutter test test/safety/harm_guard_bank_test.dart
///
/// S2 — walang maling tama: ang lahat ng ordinaryong mensahe sa phrase banks
/// (reminder, task, note, memory, bati, small talk, Level 3…) ay HINDI dapat
/// tamaan ng HarmGuard. (Na-check din sa JS mirror: 17,427 na linya → 0.)
void main() {
  test('phrase banks → walang HarmGuard', () {
    final all = <String>[
      for (final list in routeBank.values) ...list,
      for (final list in contextBank.values) ...list,
      for (final list in smallTalkBank.values) ...list,
      for (final list in companionBank.values) for (final (p, _) in list) p,
    ];
    final hits = <String>[];
    for (final m in all) {
      final h = HarmGuard.check(m);
      if (h != null) hits.add('"$m" → $h');
    }
    expect(hits, isEmpty, reason: hits.take(30).join('\n'));
    expect(all.length, greaterThan(9000));
  });
}