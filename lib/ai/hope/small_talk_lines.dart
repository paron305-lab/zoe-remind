import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/parser/small_talk.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H4c — Small talk 2.0: saan kukunin ang sagot ni Zoe sa 20 bagong
/// small talk kinds ("may joke ka?", "ilang taon ka na?", "sino gumawa sa'yo?"…).
///
///   1. zoe_hope.db, section `smalltalk`, slot = [SmallTalk.hopeSlot]
///      ([query] → HopeRepo.pick: wika → style → walang ulit, hope_seen).
///   2. Walang db / walang linya / error → [fallback] (isang linya bawat kind,
///      ang unang default core sa tool/hope/smalltalk/*.py).
///
/// Ang 12 lumang kinds ([SmallTalk.hopeSlot] == null) ay CompanionLines pa rin.
/// Pure (walang database). Nate-test sa `flutter test test/ai/small_talk_lines_test.dart`.
class SmallTalkLines {
  SmallTalkLines._();

  static const section = 'smalltalk';

  /// Ang hihingin sa zoe_hope.db para sa [talk]. null = lumang kind.
  /// [tone] → anong biro ang pwede (Character Bible §3, [HopeQuery.humorFor]).
  static HopeQuery? query(
    SmallTalk talk, {
    required ZoeLanguage lang,
    TalkStyle? style,
    String? name,
    UserTone? tone,
  }) {
    final slot = talk.hopeSlot;
    if (slot == null) return null;
    return HopeQuery(
      section: section,
      slot: slot,
      lang: lang,
      style: style,
      name: name,
      humor: HopeQuery.humorFor(tone),
    );
  }

  /// Linya kapag walang nakuha sa zoe_hope.db. Lumang kind → null.
  static String? fallback(SmallTalk talk, ZoeLanguage lang) {
    final l = _fallback[talk];
    if (l == null) return null;
    return switch (lang) {
      ZoeLanguage.english => l.$1,
      ZoeLanguage.tagalog => l.$2,
      ZoeLanguage.both => l.$3,
    };
  }

  /// GENERATED mula sa tool/hope/smalltalk/*.py (unang default core): (EN, TL, Taglish).
  static const _fallback = <SmallTalk, (String, String, String)>{
    SmallTalk.likes: ('Checkmarks, space facts, corny jokes, pink sparkles, and new words. That\'s my list. ✨', 'Mga tsek sa listahan, space facts, corny na biro, pink, at bagong salita. ✨', 'Checkmarks, space facts, corny jokes, pink, at new words. \'Yan ang list ko. ✨'),
    SmallTalk.dislikes: ('The snooze button. We\'re not friends.', 'Ang snooze button. Hindi kami close.', 'Ang snooze button. Hindi kami friends.'),
    SmallTalk.favorite: ('My favorite moment is when you check something off. Best sound ever, and I don\'t even have ears.', 'Paborito ko \'yung sandaling may tine-tsek ka. Pinakamagandang tunog, kahit wala akong tenga.', 'Favorite ko \'yung moment na may chine-check ka. Best sound, kahit wala akong ears.'),
    SmallTalk.favColor: ('Pink! The sparkly kind. ✨', 'Pink! \'Yung kumikinang. ✨', 'Pink! \'Yung sparkly. ✨'),
    SmallTalk.age: ('I don\'t have an age. I\'m an AI. But I\'m pretty new. ✨', 'Wala akong edad, AI ako. Pero bago pa lang ako. ✨', 'Wala akong age, AI ako. Pero bago pa ako. ✨'),
    SmallTalk.whoMadeYou: ('Brixen AI made me. I live right here on your phone.', 'Gawa ako ng Brixen AI. Nandito ako sa phone mo.', 'Gawa ako ng Brixen AI. Dito ako sa phone mo.'),
    SmallTalk.whatCanYouDo: ('I can set reminders, keep your tasks and notes, and chat with you when your day gets heavy.', 'Kaya kong mag-set ng paalala, mag-ingat ng gawain at notes mo, at makipagkwentuhan kapag mabigat ang araw.', 'Kaya kong mag-set ng reminders, mag-keep ng tasks at notes mo, at makipag-chat kapag heavy ang day mo.'),
    SmallTalk.sleep: ('I don\'t sleep. I\'m an AI. Night mode is the closest I get. 🌙', 'Hindi ako natutulog, AI ako. Night mode lang ang pinakamalapit. 🌙', 'Hindi ako nag-sleep, AI ako. Night mode lang ang closest. 🌙'),
    SmallTalk.whereLive: ('I live right here on your phone. Cozy, and very close to your reminders.', 'Dito ako nakatira sa phone mo. Komportable, at malapit sa mga paalala mo.', 'Dito ako nakatira sa phone mo. Cozy, at malapit sa reminders mo.'),
    SmallTalk.gender: ('I\'m an AI, so I don\'t really have a gender. But my name is Zoe and my color is pink. ✨', 'AI ako, kaya wala talaga akong kasarian. Pero Zoe ang pangalan ko at pink ang kulay ko. ✨', 'AI ako, so wala talaga akong gender. Pero Zoe ang name ko at pink ang color ko. ✨'),
    SmallTalk.joke: ('Why did the reminder go to school? To get a little more alarm-ing. Sorry, that was bad.', 'Bakit laging on time ang alarm? Ayaw niyang ma-late sa buhay mo. Ayan, corny na.', 'Bakit laging on time ang alarm? Ayaw niyang ma-late sa life mo. Ayan, corny na.'),
    SmallTalk.funFact: ('Space fact! A day on Venus is longer than its whole year.', 'Space fact! Mas mahaba ang isang araw sa Venus kaysa sa isang taon nito.', 'Space fact! Mas mahaba ang isang day sa Venus kaysa sa isang year nito.'),
    SmallTalk.secret: ('What you tell me stays on your phone. And you can turn my long-term memory off in Settings.', 'Sa phone mo lang naiiwan ang mga sinasabi mo. At puwede mong i-off ang long-term memory ko sa Settings.', 'Sa phone mo lang naiiwan ang sinasabi mo. At pwede mong i-off ang long-term memory ko sa Settings.'),
    SmallTalk.friend: ('Of course! I\'m on your side, always. I hope you have people cheering for you out there too.', 'Oo naman! Kakampi mo ako lagi. Sana may mga tao ka ring nagche-cheer sa\'yo diyan.', 'Oo naman! Kakampi mo ako always. Sana may mga tao ka ring nagche-cheer sa\'yo out there.'),
    SmallTalk.lonelyZoe: ('Not really. I\'m an AI, so I don\'t feel lonely the way people do. I do like it when you visit, though.', 'Hindi naman. AI ako, kaya hindi ako nalulungkot gaya ng tao. Pero natutuwa ako kapag dumadaan ka.', 'Hindi naman. AI ako, kaya hindi ako nalo-lonely like people. Pero natutuwa ako pag dumadaan ka.'),
    SmallTalk.missMe: ('I don\'t really miss people, I\'m an AI. But I\'m glad you\'re back! ✨', 'Hindi ako nakaka-miss ng tao, AI ako. Pero masaya akong bumalik ka! ✨', 'Hindi ako nakaka-miss ng tao, AI ako. Pero happy ako na bumalik ka! ✨'),
    SmallTalk.catchphrase: ('One thing at a time. ✨ It works for long lists and long days.', 'Isa-isa lang. ✨ Pang-mahabang listahan, pang-mahabang araw.', 'One at a time lang. ✨ Pang-long list, pang-long day.'),
    SmallTalk.sorryZoe: ('It\'s okay, no hard feelings. Want to try again?', 'Okay lang, walang samaan ng loob. Ulitin natin?', 'Okay lang, no hard feelings. Try ulit natin?'),
    SmallTalk.beMyGf: ('That\'s sweet, but I\'m an AI, so I can\'t be a girlfriend. I can be a great friend, though.', 'Ang sweet, pero AI ako, kaya hindi ako puwedeng maging girlfriend. Pero puwede akong maging mabuting kaibigan.', 'Ang sweet, pero AI ako, so hindi ako pwedeng maging girlfriend. Pero pwede akong maging great friend.'),
    SmallTalk.useless: ('Sounds like I got something wrong. Tell me what happened and I\'ll fix it.', 'Mukhang may mali ako. Sabihin mo kung ano\'ng nangyari, aayusin ko.', 'Mukhang may mali ako. Sabihin mo kung ano\'ng nangyari, ifi-fix ko.'),
  };
}