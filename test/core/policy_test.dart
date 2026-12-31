import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/constants/policy.dart';

/// Bantay sa Terms & Privacy Policy: walang naiwang placeholder, at nakasulat
/// ang iisang bagay na lumalabas sa phone (report).
void main() {
  final all = ZoePolicy.sections.map((s) => '${s.title}\n${s.body}').join('\n');

  test('walang placeholder', () {
    for (final bad in ['[', 'TODO', 'TEMPORARY', 'draft', 'Add your']) {
      expect(all.contains(bad), isFalse, reason: bad);
    }
    expect(ZoePolicy.version.contains('draft'), isFalse);
  });

  test('nakasulat ang report, at walang maling pangako', () {
    expect(all, contains('Report'));
    expect(all, contains('Supabase'));
    expect(all.contains('nothing you write is uploaded'), isFalse);
  });

  test('walang seksyon na walang laman', () {
    for (final s in ZoePolicy.sections) {
      expect(s.title.trim(), isNotEmpty);
      expect(s.body.length, greaterThan(20), reason: s.title);
    }
  });
}
