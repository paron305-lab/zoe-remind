import 'dart:io';

/// Mga file ng UI na nakikita ng user (para sa ui_english_test at ui_tokens_test).
///
/// Hindi kasama: Settings › Developer (para kay AC lang), at ang mga controller
/// ng chat — doon galing ang mga bubble ni Zoe, na sumusunod sa wika ng user.
List<File> uiFiles() {
  final out = <File>[
    File('lib/core/constants/policy.dart'),
    File('lib/core/constants/ai_constants.dart'),
  ];
  for (final root in ['lib/features', 'lib/core/widgets', 'lib/app']) {
    for (final f in Directory(root).listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final p = f.path.replaceAll('\\', '/');
      if (p.contains('/chat/controllers/') || p.contains('/chat/models/') || p.contains('/companion/')) continue;
      if (p.contains('/settings/') && !_settings.contains(p.split('/').last)) continue;
      out.add(f);
    }
  }
  return out..sort((a, b) => a.path.compareTo(b.path));
}

/// Sa folder ng Settings, ito lang ang nakikita ng user; Developer na ang iba.
const _settings = {
  'settings_screen.dart',
  'chat_history_screen.dart',
  'brain_download_flow.dart',
  'brain_card.dart',
  'profile_card.dart',
  'settings_dialogs.dart',
  'settings_styles.dart',
  'settings_tiles.dart',
};

/// Laman ng file na walang comment.
String codeOf(File f) => f
    .readAsStringSync()
    .split('\n')
    .where((l) => !l.trimLeft().startsWith('//'))
    .map((l) => l.replaceFirst(RegExp(r'\s//\s.*$'), ''))
    .join('\n');
