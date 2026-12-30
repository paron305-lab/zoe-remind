import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/language_detector.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

import 'ui_files.dart';

/// Takbuhin:  flutter test test/core/ui_english_test.dart
///
/// Polish 3 (pasya ni AC, Dec 28): English lang ang lahat ng title, caption,
/// button at mensahe ng app. Tagalog lang kapag bubble ni Zoe na sumasagot sa
/// Tagalog na user.
void main() {
  test('walang Tagalog sa UI', () {
    final literal = RegExp(r"'((?:[^'\\\n]|\\.)*)'" r'|"((?:[^"\\\n]|\\.)*)"');
    final found = <String>[];
    for (final f in uiFiles()) {
      final code = codeOf(f)
          .split('\n')
          .where((l) => !l.startsWith('import ') && !l.contains('debugPrint('))
          .join('\n');
      for (final m in literal.allMatches(code)) {
        final text = (m[1] ?? m[2] ?? '').replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), ' ');
        if (text.length < 3 || _okay.contains(text) || !text.contains(RegExp(r'[A-Za-z]{2}'))) continue;
        if (text.startsWith('assets/') || text.startsWith('package:') || text.startsWith('/')) continue;
        final lang = LanguageDetector.detect(text);
        if (lang == ZoeLanguage.tagalog || lang == ZoeLanguage.both) found.add('${f.path}: "$text"');
      }
    }
    expect(found, isEmpty, reason: '${found.length} linya:\n${found.join('\n')}');
  });
}

/// Hindi pangungusap: pangalan ng field / key.
const _okay = {'notes', 'title'};
