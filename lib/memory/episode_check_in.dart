import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/utils/zoe_date.dart';
import 'package:zoe_remind/database/models/episode.dart';

/// Z4b — "Kumusta na pakiramdam mo after kahapon?" (isang beses, kinabukasan).
/// Pure (walang database) → `flutter test test/memory/episode_check_in_test.dart`.
///
/// Kailan ([pick]):
///   • episode ng KAHAPON lang, may buod, hindi pa naitatanong (checked_in = 0);
///   • may mabigat na nangyari (may pumanaw, hindi pumasa, hiwalayan, away,
///     may sakit) na hindi "paparating" — o down ang mood + may kahit anong
///     event na nangyari na (exam, interview, pera…).
///   • Masaya lang / walang event → wala (hindi kailangang kumustahin).
///
/// Ang controller ang tumitingin ng iba pa: ON ang long-term memory, walang
/// P3 nudge na lumabas sa pagbukas na ito, walang card / tanong pa si Zoe.
/// Pagkapakita → checked_in = 1 (hindi na uulitin).
///
/// Mga linya ([lineFor]) — walang payo, walang detalye ng sensitibo:
///   may pumanaw   → "Naiisip kita mula kahapon. Kumusta ka na ngayon? 💜"
///   hindi pumasa  → "Alam kong mabigat kahapon. Kumusta ka na ngayon? 💜"
///   away / hiwalay→ "Kumusta na pakiramdam mo after kahapon? Nandito lang ako…"
///   sakit / pera / legal → "Kumusta ka na ngayon? Sana mas okay ka na today. 💜"
///                   (desisyon ni AC: simpleng kumusta lang, hindi binabanggit)
///   exam / interview / presentation / meeting / deadline
///                 → "Kumusta yung exam mo kahapon? 💜"
///   iba pa        → "Kumusta na pakiramdam mo after kahapon? 💜"
class EpisodeCheckIn {
  EpisodeCheckIn._();

  static const heavy = {'loss', 'failed', 'breakup', 'fight', 'sick'};
  static const sensitive = {'sick', 'money', 'legal'};
  static const _work = ['exam', 'interview', 'presentation', 'meeting', 'deadline'];

  /// Ang episode na kukumustahin ngayon, o null.
  static Episode? pick(List<Episode> episodes, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = ZoeDate.key(DateTime(today.year, today.month, today.day - 1));
    for (final e in episodes) {
      if (e.scope != EpisodeScope.day || e.day != yesterday) continue;
      if (e.isEmpty || e.checkedIn || e.id == null) continue;
      if (shouldAsk(e)) return e;
    }
    return null;
  }

  /// May dahilan bang kumustahin? (Walang tingin sa petsa.)
  static bool shouldAsk(Episode e) {
    final happened = [for (final ev in e.events) if (!ev.upcoming) ev.key];
    if (happened.any(heavy.contains)) return true;
    final mood = e.mood;
    return mood != null && mood.isDown && happened.isNotEmpty;
  }

  /// Ang sasabihin ni Zoe.
  static String lineFor(Episode e, ZoeLanguage language) {
    final happened = {for (final ev in e.events) if (!ev.upcoming) ev.key};
    final (en, tl, both) = switch (_kindOf(happened)) {
      _Kind.loss => (
          "I've been thinking about you since yesterday. How are you holding up today? 💜",
          'Naiisip kita mula kahapon. Kumusta ka na ngayon? 💜',
          'Naiisip kita since kahapon. Kumusta ka na today? 💜',
        ),
      _Kind.failed => (
          'I know yesterday was tough. How are you feeling today? 💜',
          'Alam kong mabigat ang kahapon. Kumusta ka na ngayon? 💜',
          'Alam kong mabigat yung kahapon. Kumusta ka na today? 💜',
        ),
      _Kind.fight => (
          "How are you feeling after yesterday? I'm here if you want to talk. 💜",
          'Kumusta na ang pakiramdam mo pagkatapos ng kahapon? Nandito lang ako kung gusto mong magkuwento. 💜',
          'Kumusta na pakiramdam mo after kahapon? Nandito lang ako kung gusto mong magkwento. 💜',
        ),
      _Kind.sensitive => (
          "How are you today? I hope you're feeling a bit better. 💜",
          'Kumusta ka na ngayon? Sana mas okay ka na. 💜',
          'Kumusta ka na? Sana mas okay ka na today. 💜',
        ),
      _Kind.work => (
          'How did your ${_workOf(happened)} go yesterday? 💜',
          'Kumusta ang ${_workOf(happened)} mo kahapon? 💜',
          'Kumusta yung ${_workOf(happened)} mo kahapon? 💜',
        ),
      _Kind.general => (
          'How are you feeling after yesterday? 💜',
          'Kumusta na ang pakiramdam mo pagkatapos ng kahapon? 💜',
          'Kumusta na pakiramdam mo after kahapon? 💜',
        ),
    };
    return switch (language) {
      ZoeLanguage.english => en,
      ZoeLanguage.tagalog => tl,
      ZoeLanguage.both => both,
    };
  }

  static _Kind _kindOf(Set<String> happened) {
    if (happened.contains('loss')) return _Kind.loss;
    if (happened.contains('failed')) return _Kind.failed;
    if (happened.contains('breakup') || happened.contains('fight')) return _Kind.fight;
    if (happened.any(sensitive.contains)) return _Kind.sensitive;
    if (happened.any(_work.contains)) return _Kind.work;
    return _Kind.general;
  }

  static String _workOf(Set<String> happened) =>
      _work.firstWhere(happened.contains, orElse: () => 'day');
}

enum _Kind { loss, failed, fight, sensitive, work, general }