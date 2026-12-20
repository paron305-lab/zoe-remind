import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';

/// H6b — Ginagawang [KnowledgeAnswerEntry] ang isang entry + mga linya ng
/// Zoe Knowledge ("Wala pa akong alam diyan."). PURE (walang database).
///
/// Mga patakaran (claude/zoehope-h6-plan.md §3):
///   • galing sa db ang text — walang imbento, walang Qwen sa H6
///   • laging may source ("Batay sa: …")
///   • nagbabagong datos → "Datos noong Marso 2025" (hindi "ngayon")
///   • pera / kalusugan / batas → paliwanag lang, may paalala
class KnowledgeReply {
  KnowledgeReply._();

  static const _months = [
    'Enero', 'Pebrero', 'Marso', 'Abril', 'Mayo', 'Hunyo', //
    'Hulyo', 'Agosto', 'Setyembre', 'Oktubre', 'Nobyembre', 'Disyembre',
  ];
  static const _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static bool _en(ZoeLanguage lang) => lang == ZoeLanguage.english;
  static String _t(ZoeLanguage lang, String en, String tl) => _en(lang) ? en : tl;

  static String langCode(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => 'en',
        ZoeLanguage.tagalog => 'tl',
        ZoeLanguage.both => 'taglish',
      };

  /// Ang card para sa [item].
  /// [maybe] = hindi sigurado → "Baka ito ang hinahanap mo:".
  /// [followUp] = sagot sa "dagdag pa" / "bakit?" → "Dagdag pa:".
  static KnowledgeAnswerEntry card(
    KnowledgeItem item, {
    required ZoeLanguage lang,
    required Map<String, KnowledgeSource> sources,
    required String question,
    required String version,
    bool maybe = false,
    bool followUp = false,
    String? textOverride,
  }) {
    final text = textOverride ?? item.answer(lang);
    return KnowledgeAnswerEntry(
      uid: item.uid,
      chip: '📚 Zoe Knowledge · ${KnowledgeSubjects.label(item.subject, lang)}',
      text: text,
      more: textOverride == null ? item.more(lang) : null,
      moreLabel: _t(lang, 'Tell me more →', 'Dagdag pa →'),
      sourceLine: sourceLine(item, sources, lang),
      updated: updatedLine(item.asOf, lang),
      care: careLine(item.subject, lang),
      header: maybe
          ? _t(lang, 'This might be what you mean:', 'Baka ito ang hinahanap mo:')
          : followUp
              ? _t(lang, 'More on this:', 'Dagdag pa:')
              : null,
      question: question,
      version: version,
      lang: langCode(lang),
    );
  }

  /// "Batay sa: OpenStax Biology 2e · MedlinePlus" (hanggang 2).
  static String sourceLine(KnowledgeItem item, Map<String, KnowledgeSource> sources, ZoeLanguage lang) {
    final names = <String>[
      for (final id in item.src.take(2)) sources[id]?.title ?? id,
    ];
    final label = _t(lang, 'Source', 'Batay sa');
    return names.isEmpty ? '$label: Zoe Knowledge' : '$label: ${names.join(' · ')}';
  }

  /// "2025-03" → "Datos noong Marso 2025" / "As of March 2025". null → null.
  static String? updatedLine(String? asOf, ZoeLanguage lang) {
    if (asOf == null || asOf.isEmpty) return null;
    final m = RegExp(r'^(\d{4})(?:-(\d{2}))?').firstMatch(asOf);
    if (m == null) return null;
    final year = m.group(1)!;
    final month = int.tryParse(m.group(2) ?? '');
    final when = month == null || month < 1 || month > 12
        ? year
        : '${_en(lang) ? _monthsEn[month - 1] : _months[month - 1]} $year';
    return _t(lang, 'As of $when — may have changed since', 'Datos noong $when — puwedeng nagbago na');
  }

  /// Paalala sa pera / kalusugan / batas.
  static String? careLine(String subject, ZoeLanguage lang) => switch (subject) {
        'finance' => _t(lang, 'General info only — not personal financial advice.',
            'Paliwanag lang ito — hindi personal na payo sa pera.'),
        'health' => _t(lang, 'General info only — not a substitute for a doctor. Emergency: 911.',
            'Pangkalahatang impormasyon lang — hindi kapalit ng doktor. Emergency: 911.'),
        'legal' => _t(lang, 'General info only — not legal advice. For your case, ask a lawyer or PAO.',
            'Paliwanag lang ng batas — hindi legal advice. Para sa kaso mo, magtanong sa abogado o PAO.'),
        _ => null,
      };

  /// Walang sagot sa db (malinaw na tanong).
  static String missLine(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => "I don't know about that yet. 📚 I'm still learning — try asking it another way?",
        ZoeLanguage.tagalog => 'Wala pa akong alam diyan. 📚 Nag-aaral pa ako — subukan mong itanong sa ibang paraan?',
        ZoeLanguage.both => "Wala pa akong alam diyan. 📚 Still learning ako — try mo itanong in another way?",
      };

  /// Humingi ng payo sa pera / kalusugan / batas pero walang tiyak na sagot:
  /// hindi nagbibigay si Zoe ng personal na payo — paliwanag lang, may mungkahi.
  static String adviceLine(String care, ZoeLanguage lang) {
    final (en, tl) = switch (care) {
      'health' => (
          "'what is dengue?', 'first aid for burns', 'how much sleep do adults need?'",
          "'ano ang dengue?', 'first aid sa paso', 'ilang oras ng tulog ang kailangan?'",
        ),
      'legal' => (
          "'what is the Data Privacy Act?', 'what is the Consumer Act?', 'what is 13th month pay?'",
          "'ano ang Data Privacy Act?', 'ano ang Consumer Act?', 'ano ang 13th month pay?'",
        ),
      _ => (
          "'how do I make a budget?', 'what is an emergency fund?', 'what is the 50/30/20 rule?'",
          "'paano mag-budget?', 'ano ang emergency fund?', 'ano ang 50/30/20 rule?'",
        ),
    };
    final topicEn = switch (care) {
      'health' => 'health',
      'legal' => 'legal',
      _ => 'money',
    };
    final topicTl = switch (care) {
      'health' => 'kalusugan',
      'legal' => 'batas',
      _ => 'pera',
    };
    return switch (lang) {
      ZoeLanguage.english => "I can't give personal $topicEn advice 💜 but I can explain the basics. Try: $en",
      ZoeLanguage.tagalog =>
        'Hindi ako puwedeng magbigay ng personal na payo sa $topicTl 💜 pero kaya kong ipaliwanag ang basics. Subukan mo: $tl',
      ZoeLanguage.both =>
        "Hindi ako puwedeng magbigay ng personal na payo sa $topicTl 💜 pero kaya kong i-explain ang basics. Try mo: $tl",
    };
  }

  /// Follow-up na wala nang dagdag.
  static String noMoreLine(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => "That's all I know about it for now. 📚",
        ZoeLanguage.tagalog => 'Iyan pa lang ang alam ko tungkol diyan. 📚',
        ZoeLanguage.both => 'Iyan pa lang ang alam ko about that. 📚',
      };
}