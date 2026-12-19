import 'dart:math';

import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope H5e — "Last time, nakatulong yata yung kwentuhan. Gusto mo ulit?"
///
/// Kapalit ng tanong na "Ano'ng mas kailangan mo?" kapag may nakatulong na dati
/// sa parehong topic. Isang beses lang bawat 7 araw, kaya 54 linya lang
/// (3 tulong × 3 wika × 3 style × 2) at nasa code, hindi sa zoe_hope.db.
///
/// Patakaran: "yata / parang" lagi (hindi sigurado si Zoe), may ibang
/// pagpipilian lagi, at hindi sinasabing binibilang niya ang usapan.
class LearnLines {
  LearnLines._();

  static final _random = Random();

  /// Isang linya. [random] = para sa test.
  static String hint(StressHelp help, ZoeLanguage lang, {TalkStyle? style, Random? random}) {
    final options = optionsFor(help, lang, style: style);
    return options[(random ?? _random).nextInt(options.length)];
  }

  static List<String> optionsFor(StressHelp help, ZoeLanguage lang, {TalkStyle? style}) =>
      _lines[help]![lang]![style?.value ?? 'default']!;

  static const _lines = <StressHelp, Map<ZoeLanguage, Map<String, List<String>>>>{
    StressHelp.listen: {
      ZoeLanguage.english: {
        'default': [
          'Last time, talking it out seemed to help. Want to do that again, or try something else?',
          'I think it helped when you told me about it before. Same again, or something different today?',
        ],
        'diretso': [
          'Talking seemed to help last time. Again, or something else?',
          'Venting seemed to work before. Same, or switch it up?',
        ],
        'malambing': [
          'It seemed a little lighter last time, after you talked to me. Want to do that again? We can try something else too. 💜',
          'I think telling me about it helped you before. Shall we do that again, or would something else feel better today? 💜',
        ],
      },
      ZoeLanguage.tagalog: {
        'default': [
          'Noong nakaraan, parang nakatulong ang pagkukuwento mo. Ganoon ulit, o iba naman?',
          'Mukhang gumaan noong nagkuwento ka sa akin dati. Gusto mo ulit, o may iba kang kailangan ngayon?',
        ],
        'diretso': [
          'Parang nakatulong ang kuwento noong nakaraan. Ganoon ulit, o iba?',
          'Mukhang gumana ang pagkukuwento dati. Ulit, o iba naman?',
        ],
        'malambing': [
          'Parang gumaan nang kaunti noong nagkuwento ka sa akin dati. Gusto mo ulit? Puwede rin namang iba. 💜',
          'Mukhang nakatulong sa\'yo ang pagkukuwento noon. Ganoon ulit tayo, o iba ang gusto mo ngayon? 💜',
        ],
      },
      ZoeLanguage.both: {
        'default': [
          'Last time, nakatulong yata \'yung kwentuhan natin. Ganun ulit, o iba naman?',
          'Parang gumaan nung nag-kwento ka sa akin dati. Gusto mo ulit, o something else today?',
        ],
        'diretso': [
          'Nakatulong yata ang kwento last time. Ulit, o iba?',
          'Mukhang gumana ang pag-vent dati. Same ulit, o iba naman?',
        ],
        'malambing': [
          'Parang gumaan nang konti nung nag-kwento ka sa akin last time. Gusto mo ulit? Okay lang din kung iba. 💜',
          'Nakatulong yata sa\'yo \'yung kwentuhan natin dati. Ganun ulit tayo, o iba ang gusto mo today? 💜',
        ],
      },
    },
    StressHelp.advice: {
      ZoeLanguage.english: {
        'default': [
          'Last time, making a small plan seemed to help. Want to do that again, or try something else?',
          'I think planning it out helped before. Same again, or something different today?',
        ],
        'diretso': [
          'A plan seemed to help last time. Again, or something else?',
          'Planning seemed to work before. Same, or switch it up?',
        ],
        'malambing': [
          'It seemed a little lighter last time, once we had a small plan. Want to make one again? We can try something else too. 💜',
          'I think planning together helped you before. Shall we do that again, or would something else feel better today? 💜',
        ],
      },
      ZoeLanguage.tagalog: {
        'default': [
          'Noong nakaraan, parang nakatulong ang maliit na plano natin. Ganoon ulit, o iba naman?',
          'Mukhang gumaan noong nagplano tayo dati. Gusto mo ulit, o may iba kang kailangan ngayon?',
        ],
        'diretso': [
          'Parang nakatulong ang plano noong nakaraan. Ganoon ulit, o iba?',
          'Mukhang gumana ang pagpaplano dati. Ulit, o iba naman?',
        ],
        'malambing': [
          'Parang gumaan nang kaunti noong may maliit tayong plano dati. Gusto mo ulit? Puwede rin namang iba. 💜',
          'Mukhang nakatulong sa\'yo ang pagpaplano natin noon. Ganoon ulit tayo, o iba ang gusto mo ngayon? 💜',
        ],
      },
      ZoeLanguage.both: {
        'default': [
          'Last time, nakatulong yata \'yung maliit na plan natin. Ganun ulit, o iba naman?',
          'Parang gumaan nung nag-plan tayo dati. Gusto mo ulit, o something else today?',
        ],
        'diretso': [
          'Nakatulong yata ang plano last time. Ulit, o iba?',
          'Mukhang gumana ang pag-plan dati. Same ulit, o iba naman?',
        ],
        'malambing': [
          'Parang gumaan nang konti nung may maliit tayong plan last time. Gusto mo ulit? Okay lang din kung iba. 💜',
          'Nakatulong yata sa\'yo \'yung pag-plan natin dati. Ganun ulit tayo, o iba ang gusto mo today? 💜',
        ],
      },
    },
    StressHelp.lighten: {
      ZoeLanguage.english: {
        'default': [
          'Last time, something light seemed to help. Want that again, or try something else?',
          'I think a little fun helped before. Same again, or something different today?',
        ],
        'diretso': [
          'Something light seemed to help last time. Again, or something else?',
          'A quick laugh seemed to work before. Same, or switch it up?',
        ],
        'malambing': [
          'You seemed a little lighter last time, after something fun. Want that again? We can try something else too. 💜',
          'I think a small smile helped you before. Shall we do that again, or would something else feel better today? 💜',
        ],
      },
      ZoeLanguage.tagalog: {
        'default': [
          'Noong nakaraan, parang nakatulong ang kaunting pampagaan. Ganoon ulit, o iba naman?',
          'Mukhang gumaan noong nagpatawa ako dati. Gusto mo ulit, o may iba kang kailangan ngayon?',
        ],
        'diretso': [
          'Parang nakatulong ang pampagaan noong nakaraan. Ganoon ulit, o iba?',
          'Mukhang gumana ang kaunting biro dati. Ulit, o iba naman?',
        ],
        'malambing': [
          'Parang gumaan nang kaunti noong napangiti kita dati. Gusto mo ulit? Puwede rin namang iba. 💜',
          'Mukhang nakatulong sa\'yo ang kaunting tawa noon. Ganoon ulit tayo, o iba ang gusto mo ngayon? 💜',
        ],
      },
      ZoeLanguage.both: {
        'default': [
          'Last time, nakatulong yata \'yung konting pampagaan. Ganun ulit, o iba naman?',
          'Parang gumaan nung nag-joke ako dati. Gusto mo ulit, o something else today?',
        ],
        'diretso': [
          'Nakatulong yata ang pampagaan last time. Ulit, o iba?',
          'Mukhang gumana ang konting joke dati. Same ulit, o iba naman?',
        ],
        'malambing': [
          'Parang gumaan nang konti nung napangiti kita last time. Gusto mo ulit? Okay lang din kung iba. 💜',
          'Nakatulong yata sa\'yo \'yung konting tawa natin dati. Ganun ulit tayo, o iba ang gusto mo today? 💜',
        ],
      },
    },
  };
}