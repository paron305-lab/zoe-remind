/// Ang wika ng sagot ni Zoe. Kusang binabasa sa mensahe ng user
/// (LanguageDetector) — walang pinipili ang user.
///   english = English · tagalog = Tagalog · both = Taglish
enum ZoeLanguage {
  english('English', 'assets/prompts/english.json'),
  tagalog('Tagalog', 'assets/prompts/tagalog.json'),
  both('Taglish', 'assets/prompts/both.json');

  const ZoeLanguage(this.label, this.promptAsset);

  final String label;

  /// Used later in Phase 6 (Local AI). Not loaded during onboarding.
  final String promptAsset;
}