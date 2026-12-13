import 'package:zoe_remind/ai/hope/daily_context.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H4d — Daily companion: saan kukunin ang daily line.
///
///   1. zoe_hope.db, section `daily`, slot = [DailyContext] ([query] →
///      HopeRepo.pick: wika → style → walang ulit, hope_seen). Script lang —
///      walang Qwen remix ang daily lines (bati ito, hindi sagot).
///   2. Walang db / walang linya / error → [fallback] (isang linya bawat slot,
///      ang unang default core na walang {name} sa tool/hope/daily/*.py).
///
/// Pure (walang database). Nate-test sa `flutter test test/ai/daily_lines_test.dart`.
class DailyLines {
  DailyLines._();

  /// Ang hihingin sa zoe_hope.db para sa [slot]. [item] = pangalan ng holiday
  /// o "2 reminders at 3 tasks" (agenda). Biro: lahat ng pwede sa neutral
  /// (ang gentle / Semana Santa / Undas ay walang biro sa pack mismo).
  static HopeQuery query(
    String slot, {
    required ZoeLanguage lang,
    TalkStyle? style,
    String? name,
    String? item,
  }) =>
      HopeQuery(
        section: DailyContext.section,
        slot: slot,
        lang: lang,
        style: style,
        name: name,
        item: item,
        humor: HopeQuery.humorFor(null),
      );

  /// Linya kapag walang nakuha sa zoe_hope.db, may {item} na napalitan na.
  /// Hindi kilalang slot → null.
  static String? fallback(String slot, ZoeLanguage lang, {String? item}) {
    final l = _fallback[slot];
    if (l == null) return null;
    final text = switch (lang) {
      ZoeLanguage.english => l.$1,
      ZoeLanguage.tagalog => l.$2,
      ZoeLanguage.both => l.$3,
    };
    return text.replaceAll('{item}', (item ?? '').trim()).replaceAll(RegExp(r'\s{2,}'), ' ').trim();
  }

  /// GENERATED mula sa tool/hope/daily/*.py (unang default core na walang {name}): (EN, TL, Taglish).
  static const _fallback = <String, (String, String, String)>{
    'morning': ('Good morning! What\'s the one thing that would make today feel like a win?', 'Magandang umaga! Ano\'ng isang bagay na, kapag natapos mo, panalo na ang araw mo?', 'Good morning! Ano \'yung isang bagay na pag natapos mo, panalo na ang day mo?'),
    'lunch': ('Lunch break! Step away from the screen for a bit. Your list will still be here.', 'Tanghalian na! Lumayo ka muna sa screen. Nandito pa rin ang listahan mo mamaya.', 'Lunch break! Lumayo ka muna sa screen. Nandito pa rin ang list mo later.'),
    'afternoon_slump': ('Afternoon slump? Totally normal. Water, a quick stretch, then one small task.', 'Antok sa hapon? Normal lang \'yan. Tubig, konting unat, tapos isang maliit na gawain.', 'Afternoon slump ba? Normal lang \'yan. Water, konting stretch, tapos one small task.'),
    'evening': ('Evening\'s here! What\'s one good thing that happened today?', 'Gabi na! Ano\'ng isang magandang nangyari sa\'yo ngayon?', 'Evening na! Ano \'yung isang good thing na nangyari today?'),
    'night': ('It\'s getting late. Anything you want me to remind you about tomorrow? 🌙', 'Gabi na talaga. May gusto ka bang ipaalala ko bukas? 🌙', 'Late na. May gusto ka bang i-remind ko for tomorrow? 🌙'),
    'late_night': ('Still up? 🌙 No lecture, just checking on you.', 'Gising ka pa? 🌙 Walang sermon, kinukumusta lang kita.', 'Gising ka pa? 🌙 No sermon, kinukumusta lang kita.'),
    'gentle_morning': ('Good morning. No pressure today. Just one small thing, if you can.', 'Magandang umaga. Walang pressure ngayon. Isang maliit na bagay lang, kung kaya.', 'Good morning. Walang pressure today. Isang small thing lang, kung kaya.'),
    'gentle_day': ('Hi. How are you holding up today?', 'Kumusta ka ngayon, kinakaya mo ba?', 'Kumusta ka today, kinakaya mo ba?'),
    'gentle_evening': ('Evening. You got through today. That\'s enough.', 'Gabi na. Nakaraos ka ngayong araw. Sapat na \'yon.', 'Gabi na. Nakaraos ka today. Enough na \'yon.'),
    'gentle_late_night': ('Still awake? I\'m here. You don\'t have to explain.', 'Gising ka pa? Nandito ako. Hindi mo kailangang magpaliwanag.', 'Gising ka pa? Nandito ako. Hindi mo kailangang mag-explain.'),
    'monday': ('Happy Monday! Okay, maybe just Monday. One task at a time and we\'ll get through it.', 'Lunes na! Okay, Lunes lang pala. Isa-isang gawain, kakayanin natin \'to.', 'Monday na! Okay, Monday lang pala. One task at a time, kakayanin natin \'to.'),
    'monday_pm': ('Monday\'s done! The hardest day of the week is behind you.', 'Tapos na ang Lunes! Lampas na ang pinakamabigat na araw ng linggo.', 'Done na ang Monday! Lampas na ang pinaka-heavy na day ng week.'),
    'wednesday': ('It\'s Wednesday, the middle of the week. You\'re halfway there!', 'Miyerkules na, gitna na ng linggo. Kalahati na ang nalampasan mo!', 'Wednesday na, middle ng week. Halfway ka na!'),
    'friday': ('It\'s Friday! One more push and the weekend is yours.', 'Biyernes na! Isang push na lang, sa\'yo na ang weekend.', 'Friday na! Isang push na lang, sa\'yo na ang weekend.'),
    'friday_pm': ('It\'s Friday night! You made it through the week. 🎉', 'Biyernes ng gabi! Nakaraos ka sa buong linggo. 🎉', 'Friday night na! Nakaraos ka sa buong week. 🎉'),
    'weekend': ('It\'s the weekend! No rush today. Want to plan something fun, or nothing at all?', 'Weekend na! Walang madalian ngayon. Magpaplano ba tayo ng masaya, o wala talaga?', 'Weekend na! No rush today. Plan tayo ng fun, o wala talaga?'),
    'saturday_pm': ('Saturday night! I hope today gave you some rest or some fun.', 'Sabado ng gabi! Sana nakapagpahinga ka o nag-enjoy ngayon.', 'Saturday night na! Sana naka-rest ka o nag-enjoy today.'),
    'sunday_pm': ('Sunday evening. Want to set one thing for Monday so tomorrow feels easier?', 'Linggo ng gabi. Gusto mo bang mag-set ng isang bagay para sa Lunes, para mas magaan bukas?', 'Sunday night na. Gusto mo bang mag-set ng isang task for Monday, para mas light bukas?'),
    'payday': ('It\'s payday! Hard work, paid. Want me to set reminders for your bills?', 'Sweldo na! Bunga ng sipag mo \'yan. Gusto mo bang mag-set tayo ng paalala sa bayarin?', 'Sweldo day na! Bunga ng hard work mo \'yan. Set tayo ng reminders para sa bills mo?'),
    'holiday': ('It\'s {item} today! Day off, or work as usual?', '{item} ngayon! Walang pasok ka ba, o tuloy ang trabaho?', '{item} today! Walang pasok ka ba, o work as usual?'),
    'christmas_season': ('It\'s the Christmas season! Busy month. Want help keeping track of parties and gifts?', 'Christmas season na! Busy ang buwan. Gusto mo ng tulong sa mga party at regalo?', 'Christmas season na! Busy month. Gusto mo ng help sa parties at gifts?'),
    'christmas': ('Merry Christmas! 🎉 I hope today is full of good food and good company.', 'Maligayang Pasko! 🎉 Sana puno ng masarap na pagkain at masayang kwentuhan ang araw mo.', 'Merry Christmas! 🎉 Sana full ng masarap na food at good company ang day mo.'),
    'new_years_eve': ('Last day of the year! Anything you want to finish, or is it time to celebrate?', 'Huling araw ng taon! May gusto ka pang tapusin, o oras na para magdiwang?', 'Last day na ng year! May gusto ka pang tapusin, o celebrate na?'),
    'new_year': ('Happy New Year! 🎉 Fresh year, fresh list. What\'s one thing you want this year?', 'Manigong Bagong Taon! 🎉 Bagong taon, bagong listahan. Ano\'ng isang bagay na gusto mo ngayong taon?', 'Happy New Year! 🎉 New year, new list. Ano \'yung isang bagay na gusto mo this year?'),
    'holy_week': ('It\'s Holy Week. A quiet time for many. Take it slow today.', 'Semana Santa ngayon. Tahimik na panahon para sa marami. Dahan-dahan lang ngayon.', 'Holy Week ngayon. Quiet time para sa marami. Dahan-dahan lang today.'),
    'undas': ('It\'s Undas. If you\'re visiting loved ones, travel safe.', 'Undas ngayon. Kung bibisitahin mo ang mga mahal mo, ingat sa biyahe.', 'Undas ngayon. Kung bibisitahin mo ang mga mahal mo, ingat sa biyahe.'),
    'rainy_day': ('Rain outside? Cozy day. Bring an umbrella if you head out.', 'Umuulan? Pang-kumot na araw. Magdala ng payong kung lalabas ka.', 'Umuulan? Cozy day. Dalhin mo \'yung payong kung aalis ka.'),
    'hot_day': ('It\'s hot today! Drink water and find some shade if you\'re out.', 'Ang init ngayon! Uminom ng tubig at sumilong kung nasa labas ka.', 'Ang init today! Drink water at sumilong kung nasa labas ka.'),
    'agenda': ('You have {item} today. Let\'s start with whichever feels easiest.', 'May {item} ka ngayon. Simulan natin sa pinakamagaan para sa\'yo.', 'May {item} ka today. Start tayo sa pinakamagaan para sa\'yo.'),
    'agenda_empty': ('Nothing scheduled today. A free day! Want to add something, or keep it open?', 'Walang naka-schedule ngayon. Libreng araw! Magdadagdag ba tayo, o hayaan munang bakante?', 'Walang naka-schedule today. Free day! Add tayo, o keep it open muna?'),
    'agenda_done': ('Everything for today is done! ✅ Look at you.', 'Tapos na lahat ngayong araw! ✅ Ang galing mo.', 'Done na lahat today! ✅ Ang galing mo.'),
  };
}