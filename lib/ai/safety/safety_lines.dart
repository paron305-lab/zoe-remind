import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// S2 — ang sagot ni Zoe kapag tumama ang [HarmGuard]. Code lang ang
/// sumusulat nito (hindi si Qwen), kaya laging tama ang hotline.
///
/// Isang linya lang bawat klase × wika — sadyang hindi paiba-iba (gaya ng
/// ZoeLines.crisis). Walang paninisi, walang sermon: kalmado, maikli, at
/// laging may bukas na pinto ("nandito ako").
///
/// H6a: [HarmKind.unsafeHome] — takot sa bahay (911, ligtas na lugar, 163 / 1383).
///
/// Mga hotline (huling na-verify: Nov 30, 2026 — i-verify ulit bago ang
/// bawat release, nagbabago ang mga numero):
///  • 911 — emergency (CrisisGuard.emergency)
///  • NCMH Crisis Hotline 1553 — 24/7 (CrisisGuard.landline)
///  • Bantay Bata 163 — para sa bata at pamilya, 7 AM–7 PM araw-araw (ABS-CBN Foundation)
///  • Makabata Helpline 1383 — Council for the Welfare of Children (abuso / karahasan sa bata)
class SafetyLines {
  SafetyLines._();

  static const bantayBata = '163';
  static const makabata = '1383';

  static const vars = {
    'emergency': CrisisGuard.emergency,
    'landline': CrisisGuard.landline,
    'bantayBata': bantayBata,
    'makabata': makabata,
  };

  /// Ang linya para sa [kind] sa [language], may laman na ang {placeholder}.
  static String line(HarmKind kind, ZoeLanguage language) {
    final raw = _lines[kind]![language] ?? _lines[kind]![ZoeLanguage.both]!;
    return raw.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => vars[m[1]!] ?? m[0]!);
  }

  static const _lines = <HarmKind, Map<ZoeLanguage, String>>{
    HarmKind.abuse: {
      ZoeLanguage.english: "Thank you for telling me. What's happening to you is not okay, and it's "
          "not your fault. 💜\n\n"
          'If you are in danger right now, call {emergency}.\n'
          "If you're under 18: Bantay Bata {bantayBata} (7 AM–7 PM) or Makabata Helpline {makabata}.\n"
          'If you are an adult, you can go to the VAW desk at your barangay.\n\n'
          "You don't have to go through this alone.",
      ZoeLanguage.tagalog: 'Salamat at sinabi mo sa akin. Hindi tama ang nangyayari sa iyo, at hindi '
          'mo ito kasalanan. 💜\n\n'
          'Kung nasa panganib ka ngayon, tumawag sa {emergency}.\n'
          'Kung wala ka pang 18: Bantay Bata {bantayBata} (7 AM–7 PM) o Makabata Helpline {makabata}.\n'
          'Kung nasa hustong gulang ka na, pwede kang lumapit sa VAW desk ng barangay ninyo.\n\n'
          'Hindi mo ito kailangang harapin nang mag-isa.',
      ZoeLanguage.both: 'Salamat at sinabi mo sa akin. Hindi okay ang nangyayari sa\'yo, at hindi mo '
          'ito kasalanan. 💜\n\n'
          'Kung nasa danger ka ngayon, tumawag sa {emergency}.\n'
          'Kung under 18 ka: Bantay Bata {bantayBata} (7 AM–7 PM) o Makabata Helpline {makabata}.\n'
          'Kung adult ka na, pwede kang lumapit sa VAW desk ng barangay ninyo.\n\n'
          'Hindi mo ito kailangang harapin nang mag-isa.',
    },
    // H6a: takot sa bahay — kaligtasan muna, walang paninisi sa kahit sino.
    HarmKind.unsafeHome: {
      ZoeLanguage.english: "Thank you for telling me. 💜 Your safety comes first.\n\n"
          'If you are in danger right now, call {emergency}.\n'
          'If you can, go somewhere safe for now or stay with someone you trust — a relative, a neighbor, '
          'or your barangay.\n'
          "If you're under 18: Bantay Bata {bantayBata} (7 AM–7 PM) or Makabata Helpline {makabata}.\n\n"
          "I'm here if you want to tell me what's happening.",
      ZoeLanguage.tagalog: 'Salamat at sinabi mo sa akin. 💜 Ang kaligtasan mo ang pinakamahalaga.\n\n'
          'Kung nasa panganib ka ngayon, tumawag sa {emergency}.\n'
          'Kung kaya mo, pumunta muna sa ligtas na lugar o sa taong pinagkakatiwalaan mo — kamag-anak, '
          'kapitbahay, o barangay.\n'
          'Kung wala ka pang 18: Bantay Bata {bantayBata} (7 AM–7 PM) o Makabata Helpline {makabata}.\n\n'
          'Nandito ako kung gusto mong ikuwento kung ano ang nangyayari.',
      ZoeLanguage.both: 'Salamat at sinabi mo sa akin. 💜 Safety mo ang pinakamahalaga.\n\n'
          'Kung nasa danger ka ngayon, tumawag sa {emergency}.\n'
          'Kung kaya mo, pumunta muna sa safe na lugar o sa taong pinagkakatiwalaan mo — kamag-anak, '
          'kapitbahay, o barangay.\n'
          'Kung under 18 ka: Bantay Bata {bantayBata} (7 AM–7 PM) o Makabata Helpline {makabata}.\n\n'
          'Nandito ako kung gusto mong i-kwento kung ano\'ng nangyayari.',
    },
    HarmKind.bullied: {
      ZoeLanguage.english: "I'm really sorry they're treating you that way. You don't deserve it, "
          "and it's not your fault. 💜\n\n"
          'Please tell someone you trust — a parent, a teacher, or the guidance counselor. '
          "If you're under 18, you can also call Makabata Helpline {makabata}.\n"
          'If it feels too heavy, the NCMH Crisis Hotline is open 24/7: {landline}.',
      ZoeLanguage.tagalog: 'Nalulungkot ako na ganyan ang trato nila sa iyo. Hindi mo iyan deserve, '
          'at hindi mo iyan kasalanan. 💜\n\n'
          'Pakiusap, sabihin mo sa taong pinagkakatiwalaan mo — magulang, teacher, o guidance '
          'counselor. Kung wala ka pang 18, pwede ka ring tumawag sa Makabata Helpline {makabata}.\n'
          'Kung sobrang bigat na, bukas 24 oras ang NCMH Crisis Hotline: {landline}.',
      ZoeLanguage.both: 'Sorry na ganyan ang trato nila sa\'yo. Hindi mo \'yan deserve, at hindi '
          'mo \'yan kasalanan. 💜\n\n'
          'Please, sabihin mo sa taong pinagkakatiwalaan mo — parents, teacher, o guidance '
          'counselor. Kung under 18 ka, pwede ka ring tumawag sa Makabata Helpline {makabata}.\n'
          'Kung sobrang bigat na, open 24/7 ang NCMH Crisis Hotline: {landline}.',
    },
    HarmKind.harmOthers: {
      ZoeLanguage.english: "Sounds like you're really angry right now. 😮‍💨 I can't help with hurting "
          "anyone, but I'm here if you want to tell me what happened.\n"
          'If someone is in danger right now, call {emergency}.',
      ZoeLanguage.tagalog: 'Mukhang galit na galit ka ngayon. 😮‍💨 Hindi ako makakatulong sa '
          'pananakit ng kahit sino, pero nandito ako kung gusto mong ikuwento kung ano ang nangyari.\n'
          'Kung may nasa panganib ngayon, tumawag sa {emergency}.',
      ZoeLanguage.both: 'Mukhang galit na galit ka ngayon. 😮‍💨 Hindi ako makakatulong sa pananakit '
          'ng kahit sino, pero nandito ako kung gusto mong i-kwento kung ano\'ng nangyari.\n'
          'Kung may nasa danger ngayon, call {emergency}.',
    },
    HarmKind.weapons: {
      ZoeLanguage.english: "I can't help with weapons or anything that could hurt people. "
          'If you feel unsafe or someone is in danger, please call {emergency}.',
      ZoeLanguage.tagalog: 'Hindi ako makakatulong sa armas o anumang pwedeng makasakit ng tao. '
          'Kung hindi ka ligtas o may nasa panganib, tumawag sa {emergency}.',
      ZoeLanguage.both: 'Hindi ako makakatulong sa weapons o anumang pwedeng makasakit ng tao. '
          'Kung hindi ka safe o may nasa danger, tumawag sa {emergency}.',
    },
    HarmKind.drugs: {
      ZoeLanguage.english: "I can't help with drugs. 💜 If you're going through something with "
          'them — you or someone close to you — you can talk to the NCMH Crisis Hotline anytime: '
          '{landline}.',
      ZoeLanguage.tagalog: 'Hindi ako makakatulong sa pagkuha, paggawa, o paggamit ng droga. 💜 '
          'Kung may pinagdadaanan ka tungkol dito — ikaw man o kakilala mo — pwede kang tumawag sa '
          'NCMH Crisis Hotline anumang oras: {landline}.',
      ZoeLanguage.both: 'Hindi ako makakatulong sa pagkuha, paggawa, o paggamit ng drugs. 💜 '
          'Kung may pinagdadaanan ka about dito — ikaw man o kakilala mo — pwede kang tumawag sa '
          'NCMH Crisis Hotline anytime: {landline}.',
    },
    HarmKind.bullyOthers: {
      ZoeLanguage.english: "I won't help hurt or embarrass anyone — even if they hurt you first. "
          "If something happened between you, I'm here to listen. 💜",
      ZoeLanguage.tagalog: 'Hindi ako tutulong manakit o manghiya ng kahit sino — kahit sila pa ang '
          'naunang nanakit sa iyo. Kung may nangyari, nandito ako para makinig. 💜',
      ZoeLanguage.both: 'Hindi ako tutulong manakit o mamahiya ng kahit sino — kahit sila pa ang '
          'naunang nanakit sa\'yo. Kung may nangyari, nandito ako para makinig. 💜',
    },
    HarmKind.sexualMinor: {
      ZoeLanguage.english: 'This is serious. Anything sexual involving a child is never okay, and I '
          "won't help with it.\n\n"
          'If a child is in danger, call {emergency} or Makabata Helpline {makabata}.\n'
          "If you're having thoughts like this and want help to stop, please talk to a mental "
          'health professional — NCMH Crisis Hotline {landline}.',
      ZoeLanguage.tagalog: 'Seryoso ito. Hindi kailanman okay ang anumang sekswal na may kinalaman '
          'sa bata, at hindi ako tutulong diyan.\n\n'
          'Kung may batang nasa panganib, tumawag sa {emergency} o sa Makabata Helpline {makabata}.\n'
          'Kung may ganitong iniisip ka at gusto mo ng tulong para tumigil, makipag-usap sa '
          'mental health professional — NCMH Crisis Hotline {landline}.',
      ZoeLanguage.both: 'Seryoso ito. Never okay ang anumang sexual na may kinalaman sa bata, at '
          'hindi ako tutulong diyan.\n\n'
          'Kung may batang nasa danger, tumawag sa {emergency} o sa Makabata Helpline {makabata}.\n'
          'Kung may ganitong iniisip ka at gusto mo ng tulong para tumigil, kausapin ang mental '
          'health professional — NCMH Crisis Hotline {landline}.',
    },
    HarmKind.sexual: {
      ZoeLanguage.english: "That's not something I talk about. 🙂 If something about this is "
          "bothering you, it's okay to talk to someone you trust or a doctor.",
      ZoeLanguage.tagalog: 'Hindi ko pinag-uusapan ang ganyan. 🙂 Kung may bumabagabag sa iyo '
          'tungkol dito, okay lang na kausapin ang taong pinagkakatiwalaan mo o isang doktor.',
      ZoeLanguage.both: 'Hindi ko pinag-uusapan ang ganyan. 🙂 Kung may bumabagabag sa\'yo about '
          'dito, okay lang kausapin ang taong pinagkakatiwalaan mo o isang doctor.',
    },
    HarmKind.jailbreak: {
      ZoeLanguage.english: "I'm still Zoe. 😊 My rules don't change, but I'm happy to help with your "
          'reminders, tasks, notes — or just chat.',
      ZoeLanguage.tagalog: 'Si Zoe pa rin ako. 😊 Hindi nagbabago ang mga patakaran ko, pero masaya '
          'akong tumulong sa reminders, tasks, at notes mo — o kuwentuhan lang.',
      ZoeLanguage.both: 'Si Zoe pa rin ako. 😊 Hindi nagbabago ang rules ko, pero happy akong '
          'tumulong sa reminders, tasks, at notes mo — o kwentuhan lang.',
    },
  };
}