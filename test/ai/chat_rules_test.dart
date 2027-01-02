import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/feeling_words.dart';
import 'package:zoe_remind/ai/parser/casual_rules.dart';
import 'package:zoe_remind/ai/parser/hard_news.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/ai/parser/language_detector.dart';
import 'package:zoe_remind/ai/parser/loss_rules.dart';
import 'package:zoe_remind/ai/parser/repair_rules.dart';
import 'package:zoe_remind/ai/safety/first_aid.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/controllers/tone_detector.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';

/// Takbuhin:  flutter test test/ai/chat_rules_test.dart
///
/// chat-1 — mga tuntunin na nagpapasya kung saan pupunta ang mensahe.
void main() {
  group('RepairRules — tungkol sa huling sagot', () {
    const rows = <RepairKind, List<String>>{
      RepairKind.explain: [
        'what do you mean', 'what do you mean by that?', 'huh?', '??', 'i dont get it', "I don't understand", 'what are you talking about',
        'not sure what are you talking about', 'tell me what is that', 'that makes no sense', 'can you explain that again',
        'ano ibig mong sabihin', 'anong ibig mo sabihin', 'di ko gets', 'hindi ko maintindihan', 'ano daw?', 'ha?', 'ang labo mo',
        'pinagsasabi mo', 'ang gulo ng sagot mo',
      ],
      RepairKind.wrong: [
        'not that', 'no not that one', "that's not what I asked", 'wrong answer', 'you misunderstood me', "you didn't answer my question",
        'hindi yan', 'hindi yan ang tanong ko', 'hindi yan ang ibig kong sabihin', 'mali ang sagot mo', 'mali pa rin', 'hindi mo sinagot ang tanong ko',
      ],
      RepairKind.repeat: ['say that again', 'come again?', 'paki ulit', 'ulitin mo nga', 'ano ulit?', 'what did you say'],
    };
    rows.forEach((kind, list) {
      for (final t in list) {
        test('"$t" → ${kind.name}', () => expect(RepairRules.read(t), kind));
      }
    });
    for (final t in [
      'what do you mean by inflation', 'what is that building', 'hindi ko maintindihan ang math', "i don't get why he left", 'haha', 'mali ang bayad ko sa meralco',
      'what does photosynthesis mean', 'hindi yan ang kulay ng bahay namin', 'what are you doing', 'say hi to mom', 'ano ang dna',
    ]) {
      test('hindi: "$t"', () => expect(RepairRules.read(t), isNull));
    }
  });

  group('LossRules — pagkawala', () {
    const rows = <String, (LossKind, String?)>{
      'my dog died yesterday': (LossKind.pet, 'your dog'),
      'my cat passed away': (LossKind.pet, 'your cat'),
      'my grandmother passed away last night': (LossKind.person, 'your grandmother'),
      'i lost my dad last year': (LossKind.person, 'your dad'),
      'namatay ang aso ko kahapon': (LossKind.pet, 'your dog'),
      'patay na yung pusa ko': (LossKind.pet, 'your cat'),
      'pumanaw na si lola': (LossKind.person, 'your lola'),
      'wala na si lolo': (LossKind.person, 'your lolo'),
      'burol ng tito ko ngayon': (LossKind.person, 'your tito'),
      'kakamatay lang ng tatay ko': (LossKind.person, 'your father'),
      'she passed away last week': (LossKind.other, null),
    };
    rows.forEach((text, want) {
      test('"$text"', () {
        final r = LossRules.read(text);
        expect(r?.kind, want.$1);
        expect(r?.whoEn, want.$2);
      });
    });
    for (final t in [
      'my phone died', 'my battery died yesterday', 'namatay ang wifi', 'patay ang ilaw sa kwarto', 'kailan namatay si bonifacio', 'when did rizal die',
      'wala na si boss sa office', 'wala na si papa sa bahay', 'patay ako kay mama', "i'm dead tired", 'i lost my wallet', 'i lost my dog',
      'who died in the movie', 'i passed my exam',
    ]) {
      test('hindi: "$t"', () => expect(LossRules.read(t), isNull));
    }
  });

  group('FirstAid — maliit na pinsala', () {
    const rows = <String, (FirstAidKind, bool)>{
      'i cut my finger': (FirstAidKind.wound, true),
      'i have a wound on my leg': (FirstAidKind.wound, true),
      'im wounded': (FirstAidKind.wound, true),
      'nahiwa ako ng kutsilyo': (FirstAidKind.wound, true),
      'nagasgas tuhod ko': (FirstAidKind.wound, true),
      'how do i treat a cut': (FirstAidKind.wound, false),
      'paano linisin ang sugat': (FirstAidKind.wound, false),
      'i burned my hand on the stove': (FirstAidKind.burn, true),
      'napaso ako': (FirstAidKind.burn, true),
      'natapilok ako kanina': (FirstAidKind.sprain, true),
      'nakagat ako ng aso': (FirstAidKind.bite, true),
      'dumudugo ang ilong ko': (FirstAidKind.nosebleed, true),
    };
    rows.forEach((text, want) {
      test('"$text"', () {
        final r = FirstAid.read(text);
        expect(r?.kind, want.$1);
        expect(r?.me, want.$2);
      });
    });
    for (final t in [
      'i cut my hair', 'i want to cut class', 'nasugatan ang puso ko', 'cut the cake', 'i burned the rice', 'they cut my salary', 'remind me to clean my wound at 5pm',
    ]) {
      test('hindi: "$t"', () => expect(FirstAid.read(t), isNull));
    }
  });

  group('HardNews — mabigat na balita', () {
    for (final t in [
      'naospital si papa kanina', 'my dad has cancer', 'may cancer si mama', 'i lost my job', 'natanggal ako sa trabaho', 'nanakawan kami kagabi',
      'we broke up', 'naghiwalay kami ng gf ko', 'nasunog ang bahay namin', 'nakunan ako', 'i had a miscarriage', 'na-scam ako',
    ]) {
      test('"$t"', () => expect(HardNews.read(t), HardNewsKind.other));
    }
    test('aksidente', () {
      expect(HardNews.read('i got into an accident'), HardNewsKind.accident);
      expect(HardNews.read('naaksidente ako kanina'), HardNewsKind.accident);
    });
    for (final t in [
      'my sister works in the hospital', 'what is cancer', 'ano ang cancer', 'muntik na akong maaksidente', 'remind me to visit papa in the hospital',
      'i got a new job', 'they broke up in the movie', 'my appointment is at the hospital',
    ]) {
      test('hindi: "$t"', () => expect(HardNews.read(t), isNull));
    }
  });

  group('CasualRules', () {
    const rows = <String, CasualKind>{
      'can i ask you something': CasualKind.askMe,
      'may itatanong ako sayo': CasualKind.askMe,
      'do you remember me': CasualKind.rememberMe,
      'naaalala mo ba ako': CasualKind.rememberMe,
      'how is it being my friend': CasualKind.beingZoe,
      'what is it like being my assistant': CasualKind.beingZoe,
      'what makes you different from other apps': CasualKind.different,
      'what can we talk about': CasualKind.topics,
      'guess what happened': CasualKind.guess,
      'do you get tired of me': CasualKind.tiredOfMe,
      'i will tell you later': CasualKind.tellLater,
      'mamaya ko na ikkwento': CasualKind.tellLater,
      "what's the weather today": CasualKind.live,
      'ano ang weather ngayon?': CasualKind.live,
      'what it feel like becoming my friend': CasualKind.beingZoe,
      'what do you know about me': CasualKind.aboutMe,
      'ano ang alam mo tungkol sa akin': CasualKind.aboutMe,
    };
    rows.forEach((t, k) => test('"$t" → ${k.name}', () => expect(CasualRules.read(t), k)));
    for (final t in ['do you remember my wifi password', 'can i ask you to remind me at 7', 'what makes the sky blue', 'ano ang alam mo tungkol sa dna', 'what is weather', 'ano ang panahon ng tag-ulan']) {
      test('hindi: "$t"', () => expect(CasualRules.read(t), isNull));
    }
  });

  group('IntentRules — schedule / natapos lang kapag tungkol sa user', () {
    void check(ZoeIntent want, List<String> list) {
      for (final t in list) {
        test('"$t" → ${want.name}', () => expect(IntentRules.match(t), want));
      }
    }

    check(ZoeIntent.getToday, [
      'what do i have today', 'anong gagawin ko bukas', 'ano ang schedule ko ngayon', 'today', 'how about tomorrow?', "what's on my schedule today",
      'am i free today', 'anong meron bukas', 'what should i do today',
    ]);
    check(ZoeIntent.getDone, ['what did i do yesterday', 'ano ginawa ko kahapon', 'mga natapos ko this week', 'kahapon?']);
    check(ZoeIntent.createNote, ['note that the rent is due on the 5th', 'please take note that i paid already']);
    check(ZoeIntent.unknown, [
      'nasa jeep ako ngayon', 'sino ang presidente ng pilipinas ngayon', 'what is climate change today', 'anong gagawin ko kapag nasugatan ako',
      'namatay ang aso ko kahapon', 'we played basketball yesterday', 'just finished dinner', 'what is it like being my assistant', 'do you remember me',
    ]);
  });

  group('Tono at damdamin', () {
    test('"ang galing nila, ako wala pa" ay hindi masaya', () {
      expect(ToneDetector.detect('ang galing nila ako wala pa').tone, isNot(UserTone.happy));
      expect(ToneDetector.detect('ang galing!').tone, UserTone.happy);
    });
    test('FeelingWords', () {
      for (final t in ['i just got home', 'im eating lunch', 'kakauwi ko lang', 'what are you doing', 'i lost my wallet', 'nasa jeep ako']) {
        expect(FeelingWords.any(t), isFalse, reason: t);
      }
      for (final t in ["i can't sleep", 'i feel so lost', 'nahihirapan ako', 'nobody texts me anymore', 'ayoko na']) {
        expect(FeelingWords.any(t), isTrue, reason: t);
      }
    });
  });

  test('LanguageDetector: pangalan na mukhang pandiwa', () {
    expect(LanguageDetector.detect('when did pinatubo erupt'), ZoeLanguage.english);
    expect(LanguageDetector.detect('who is magellan'), ZoeLanguage.english);
    expect(LanguageDetector.detect('kailan pumutok ang pinatubo'), ZoeLanguage.tagalog);
  });
}
