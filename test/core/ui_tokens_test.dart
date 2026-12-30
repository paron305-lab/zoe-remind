import 'package:flutter_test/flutter_test.dart';

import 'ui_files.dart';

/// Takbuhin:  flutter test test/core/ui_tokens_test.dart
///
/// Polish 3 (Soft UI): laki ng letra, bilog ng sulok at anino ay sa core/theme
/// lang galing (ZoeText / ZoeType, ZoeRadius, ZoeShadow / ZoeBox).
void main() {
  const rules = {
    r'fontSize:\s*[\d.]+': 'gamitin ang ZoeText o ZoeType',
    r'BorderRadius\.circular\(': 'gamitin ang ZoeRadius',
    r'[^.\w]Radius\.circular\(': 'gamitin ang ZoeRadius',
    r'BoxShadow\(': 'gamitin ang ZoeShadow o ZoeBox',
    r"fontFamily:\s*'": 'gamitin ang ZoeText',
  };

  test('walang sariling sukat ang mga screen', () {
    final found = <String>[];
    for (final f in uiFiles()) {
      final code = codeOf(f);
      rules.forEach((pattern, fix) {
        final n = RegExp(pattern).allMatches(code).length;
        if (n > 0) found.add('${f.path}: $n × $pattern → $fix');
      });
    }
    expect(found, isEmpty, reason: found.join('\n'));
  });
}
