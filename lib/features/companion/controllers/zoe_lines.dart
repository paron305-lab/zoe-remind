import 'dart:math';

import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/mood_week.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';

/// Mga sitwasyon kung saan may sinasabi si Zoe.
enum ZoeSituation {
  greeting,
  thanks,
  unknown,
  askReminderTitle,
  askTime,
  askTaskTitle,
  askNote,

  /// Hindi sigurado kung ano ang gusto ng user ("meeting 3pm bukas",
  /// "kailangan kong magbayad…") → tatanungin muna, may chips:
  /// ⏰ Reminder · ✅ Task · 📝 Note · (💜 Tandaan) · ✖ Wala.
  askKind,
  todayFree,
  todayList,
  doneNone,
  doneList,
  missedNone,
  missedList,
  noteFound,
  noteNotFound,

  /// RAG: ang sagot ay galing sa memories (sinabi ng user). {memory}.
  memoryFound,

  /// R2: may tumama sa notes pero hindi sigurado (kulang ang salita, o
  /// magkapantay ang dalawa) → "Baka ito? 🤔 {note}".
  noteMaybe,

  /// R2: gaya ng [noteMaybe], pero galing sa memories. {memory}.
  memoryMaybe,

  /// R4: ang sagot ay isang reminder. {item} = title + kailan
  /// ("Dentist appointment — Dec 3, 3:00 PM").
  reminderFound,

  /// R4: reminder pero hindi sigurado → "Baka ito? 🤔 …". {item}.
  reminderMaybe,

  /// R4: ang sagot ay isang task. {item} = title + kailan / tapos na.
  taskFound,

  /// R4: task pero hindi sigurado → "Baka ito? 🤔 …". {item}.
  taskMaybe,

  /// R5: "yung isa pa" / "iba pa?" pero wala nang iba sa nahanap.
  ragNoMore,

  /// R5: "hindi yan" at wala nang ibang nahanap → paumanhin + ibang salita.
  ragRejectNoMore,

  /// R5: "buksan mo" → binubuksan ang note / reminder / task. {title}.
  ragOpen,

  /// R5: "buksan mo" pero memory (walang hiwalay na page). {memory}.
  ragOpenMemory,

  /// R5: "buksan mo" / "isa pa" pero wala pang nahanap.
  ragNothingToOpen,

  /// R5: "oo" / "yan nga" pagkatapos ng sagot → maikling "Ayun! 👍".
  ragConfirmed,

  /// RAG: "tandaan mo na mas gusto ko…" pero OFF ang long-term memory →
  /// iaalok na i-save na lang bilang note (may card pagkatapos).
  memoryOff,

  /// B6 implicit learning: {count} reminder na 8 AM o mas maaga →
  /// "Mukhang gusto mo ng morning reminders — tandaan ko ba?" (+ memory card).
  habitMorning,

  /// B6 implicit learning: {count} reminder na 6 PM pataas.
  habitEvening,

  /// RAG: natapos sa loob ng ilang araw ("last week", "this month").
  /// {range} = "Nov 9–Nov 15", {items}.
  doneRangeList,

  /// RAG: walang natapos sa loob ng {range}.
  doneRangeNone,
  mathDivideByZero,

  /// Ibang araw (bukas, "sa Sabado") na walang laman. {day} = "Sat, Nov 21".
  dayFree,

  /// Ibang araw na may laman. {day}, {items}.
  dayList,

  /// Pagod / stressed ang user PERO may inuutos (reminder, task, listahan).
  /// Maikling linya bago ang card — hindi pinapalitan ang sagot.
  feelingAck,

  /// "patayin mo ang alarm" — hindi pa kaya mula sa chat.
  stopAlarmHelp,

  /// "pagod na ako", "I'm sad" — nagkukuwento ng nararamdaman.
  comfort,

  /// Mensaheng tungkol sa pananakit sa sarili (tingnan ang CrisisGuard).
  crisis,

  // ── Home header (bati ayon sa oras) ──────────────────────────────
  /// Bago mag-12:00.
  homeMorning,

  /// 12:00 hanggang bago mag-18:00.
  homeAfternoon,

  /// 18:00 pataas.
  homeEvening,

  // ── Home banner (katabi ni Zoe avatar) ───────────────────────────
  /// Walang laman ang araw.
  homeFreeDay,

  /// May {count} na gagawin ngayong araw. {count} ay numero.
  homeHasItems,

  /// May gagawin pero wala pang natatapos.
  homeStartFirst,

  /// Lahat tapos na.
  homeAllDone,

  /// May natapos na pero may natitira pa. {done} ay numero.
  homeKeepGoing,

  /// Mood gentle + may na-miss ngayong araw. "Okay lang, isa-isa lang tayo."
  homeGentleMissed,

  /// Mood gentle dahil sa ibang dahilan (hal. sinabi ng user na pagod siya).
  homeGentle,

  /// Mood proud + tapos lahat ngayong araw.
  homeProud,

  /// Gabi (mood sleepy) — tahimik, walang push.
  homeNight,

  // ── Sagot ayon sa nararamdaman ng user (ToneDetector) ────────────
  /// "pagod na ako", "I'm so tired", "puyat ako"
  feelingTired,

  /// "ang dami ko pang gagawin", "stressed ako", "overwhelmed"
  feelingStressed,

  /// "nalulungkot ako", "I feel sad", "naiiyak ako"
  feelingSad,

  /// "nakakainis", "badtrip ako", "I'm so annoyed"
  feelingUpset,

  /// "kinakabahan ako", "I'm nervous", "nag-aalala ako"
  feelingWorried,

  /// "natapos ko na lahat!!", "yay!", "hahaha"
  feelingHappy,

  // ── Mood log, huling 7 araw (Level 2) ────────────────────────────
  // Isang beses lang kada araw, kasabay ng feeling script.
  /// Ilang araw nang pagod / stressed. "Mukhang busy ang linggo mo."
  weekBusy,

  /// Ilang araw nang malungkot / inis / kabado.
  weekHeavy,

  /// Ilang araw nang masaya.
  weekGood,

  // ── Kusang natatandaan (P1) ──────────────────────────────────────
  /// "ayoko ng maagang meeting" (walang "tandaan mo") → maikling "Noted 💜".
  prefNoted,

  // ── Plans (P2 / P3) ──────────────────────────────────────────────
  /// Natandaan ang balak. {when} = "bukas" / "mamaya" / "sa Sabado, 7:00 PM".
  planSaved,

  /// "✖ Huwag na" pagka-save → binura.
  planUndo,

  /// P3 paalala sa araw mismo. {ago} = "kahapon" / "kanina" / "noong Lunes",
  /// {plan} = ang sinabi ng user.
  planNudgeToday,

  /// P3: lumipas ang araw na walang chat → isang beses: "Kahapon sana…". {plan}.
  planNudgeLate,

  /// P3: "Mamaya" kanina → isang beses pa (pagkatapos ng 3 oras). {plan}.
  planNudgeAgain,

  /// P3: may {count} pang balak ngayong araw (hanggang 2 lang ang ipinapakita).
  planMore,

  /// "👍 Oo, tuloy" / "natuloy".
  planYes,

  /// "⏳ Mamaya".
  planLater,

  /// "✖ Hindi na".
  planNo,

  // ── chat-1: huling sagot, pagkawala, karaniwang usapan ───────────
  // Nakasulat lahat (walang Qwen). Walang biro sa loss*.

  /// "what do you mean?" → {you} = ang mensaheng sinagot ni Zoe.
  repairExplain,

  /// "di ko gets" pagkatapos ng sagot ng Zoe Knowledge (walang "Dagdag pa").
  repairKnow,

  /// "not that", "mali ang sagot mo".
  repairWrong,

  /// "say that again" → {last} = ang huling sinabi ni Zoe.
  repairRepeat,

  /// "huh?" na walang naunang sagot si Zoe.
  repairStart,

  /// Pangalawang sunod na "hindi ko gets".
  repairStill,

  /// "huh?" habang may card na naghihintay ng Accept.
  repairCard,

  /// "huh?" pagkatapos ng tanong ni Zoe → itatanong ulit.
  repairAskAgain,

  /// Namatay ang alaga. {who} = "your dog" / "aso mo".
  lossPet,

  /// Namatay ang mahal sa buhay. {who} = "your grandmother" / "lola mo".
  lossPerson,

  /// May namatay, hindi sinabi kung sino.
  lossOther,

  /// Kasunod na kuwento pagkatapos ng loss* ("he was 14 years old").
  lossMore,

  /// May utos din ("burol ng tito ko bukas 3pm") → maikli bago ang card.
  lossShort,

  /// "naospital si papa", "natanggal ako sa trabaho" (HardNews).
  hardNews,

  /// "naaksidente ako" → kumusta + 911 kung may nasaktan.
  hardAccident,

  /// Kasunod na kuwento pagkatapos ng hardNews.
  hardMore,

  /// "can I ask you something?"
  casualAskMe,

  /// "do you remember me?" {name} = palayaw, o walang laman.
  casualRememberMe,

  /// "how is it being my friend?"
  casualBeingZoe,

  /// "what makes you different from other apps?"
  casualDifferent,

  /// "what can we talk about?"
  casualTopics,

  /// "what's the weather today?", "ano ang balita ngayon?"
  casualLive,

  /// "guess what happened"
  casualGuess,

  /// "i'll tell you later"
  casualTellLater,

  /// "do you get tired of me?"
  casualTiredOfMe,

  /// Kuwento na hindi tanong at hindi utos ("I just got home"), kapag hindi
  /// nakasagot si Qwen (Lite, timeout).
  chatAck,
}

/// Zoe Lines — ang boses ni Zoe (Personality plan, P1 Voice).
///
/// Code ang pumipili ng sasabihin ni Zoe, hindi si Qwen, kaya laging tama
/// ang grammar sa English, Tagalog, at Taglish — at gumagana kahit walang model.
///
/// Personality: warm, encouraging, maikli at simple, honest. Walang sobrang
/// emoji, walang baby talk, walang paninisi.
///
/// Dalawang paraan ng pagkuha ng linya:
///  • [pick]   — random, iniiwasan ang huling 5 nasabi. Para sa chat.
///  • [stable] — laging ang unang linya. Para sa mga widget na madalas
///               mag-rebuild (Home header) para hindi kumikislap ang text.
///
/// Mood (2c): [pickFor] / [stableFor] ay tumitingin muna sa mood ni Zoe
/// (gentle, proud, sleepy…). Kapag walang espesyal na linya para sa mood na
/// iyon, ang karaniwang linya ang ginagamit — kaya hindi kailanman blangko.
class ZoeLines {
  ZoeLines._();

  static final _random = Random();

  /// Huling 5 linyang ginamit — para hindi paulit-ulit si Zoe.
  static final List<String> _recent = [];

  /// Pumili ng linya (random). [vars]: {'items': 'Study, Grocery'} → pinapalitan ang {items}.
  static String pick(
    ZoeLanguage lang,
    ZoeSituation situation, [
    Map<String, String> vars = const {},
  ]) =>
      pickFor(lang, situation, MoodState.content, vars);

  /// Gaya ng [pick], pero ayon sa [mood] ni Zoe.
  /// Hal. gentle + greeting → "Hi. Nandito lang ako — ano'ng kailangan mo?"
  static String pickFor(
    ZoeLanguage lang,
    ZoeSituation situation,
    MoodState mood, [
    Map<String, String> vars = const {},
  ]) {
    final options = _options(lang, situation, mood);
    if (options.isEmpty) return '';

    final fresh = options.where((o) => !_recent.contains(o)).toList();
    final pool = fresh.isEmpty ? options : fresh;
    final chosen = pool[_random.nextInt(pool.length)];

    _recent.add(chosen);
    if (_recent.length > 5) _recent.removeAt(0);

    return _fill(chosen, vars);
  }

  /// Laging ang unang linya — walang random, hindi binabago ang [_recent].
  /// Ginagamit ng Home header para pare-pareho ang text kahit mag-rebuild.
  static String stable(
    ZoeLanguage lang,
    ZoeSituation situation, [
    Map<String, String> vars = const {},
  ]) =>
      stableFor(lang, situation, MoodState.content, vars);

  /// Gaya ng [stable], pero ayon sa [mood] ni Zoe.
  static String stableFor(
    ZoeLanguage lang,
    ZoeSituation situation,
    MoodState mood, [
    Map<String, String> vars = const {},
  ]) {
    final options = _options(lang, situation, mood);
    if (options.isEmpty) return '';
    return _fill(options.first, vars);
  }

  /// Linya para sa mood kung meron; kung wala, ang karaniwang linya.
  static List<String> _options(ZoeLanguage lang, ZoeSituation situation, MoodState mood) {
    final byMood = _moodLines[situation]?[mood]?[lang];
    if (byMood != null && byMood.isNotEmpty) return byMood;
    return _lines[situation]?[lang] ?? const <String>[];
  }

  /// Pumili ng bati sa Home ayon sa oras (0–23). Bago mag-5 AM ay gabi pa
  /// (dating "Good morning" + "It's late" nang 4 AM).
  static ZoeSituation homeGreetingFor(int hour) {
    if (hour < 5) return ZoeSituation.homeEvening;
    if (hour < 12) return ZoeSituation.homeMorning;
    if (hour < 18) return ZoeSituation.homeAfternoon;
    return ZoeSituation.homeEvening;
  }

  /// Pumili ng banner line sa Home ayon sa nangyari sa araw at sa mood ni Zoe.
  ///
  ///  • Gabi (sleepy)          → tahimik: "Gabi na — magpahinga ka…"
  ///  • Walang laman           → homeFreeDay
  ///  • Tapos lahat            → proud? "Proud ako sa'yo!" : "Tapos na lahat"
  ///  • Gentle + may na-miss   → "Okay lang, isa-isa lang tayo"
  ///  • Gentle (pagod ang user)→ "Dahan-dahan lang…"
  ///  • Wala pang tapos        → "Simulan na natin ang una"
  ///  • May tapos na           → "{done} na ang tapos — tuloy lang"
  static ZoeSituation homeBannerFor({
    required int total,
    required int done,
    int missed = 0,
    MoodState mood = MoodState.content,
  }) {
    if (mood == MoodState.sleepy) return ZoeSituation.homeNight;
    if (total == 0) return ZoeSituation.homeFreeDay;
    if (done >= total) {
      return mood == MoodState.proud ? ZoeSituation.homeProud : ZoeSituation.homeAllDone;
    }
    if (mood == MoodState.gentle) {
      return missed > 0 ? ZoeSituation.homeGentleMissed : ZoeSituation.homeGentle;
    }
    if (done == 0) return ZoeSituation.homeStartFirst;
    return ZoeSituation.homeKeepGoing;
  }

  /// Aling script ang sasagot sa nararamdaman ng user? Neutral → null.
  static ZoeSituation? situationForTone(UserTone tone) => switch (tone) {
        UserTone.neutral => null,
        UserTone.happy => ZoeSituation.feelingHappy,
        UserTone.tired => ZoeSituation.feelingTired,
        UserTone.stressed => ZoeSituation.feelingStressed,
        UserTone.sad => ZoeSituation.feelingSad,
        UserTone.upset => ZoeSituation.feelingUpset,
        UserTone.worried => ZoeSituation.feelingWorried,
      };

  /// Linya tungkol sa linggo (mood log). Hal. busy → weekBusy.
  static ZoeSituation situationForWeek(WeekVibe vibe) => switch (vibe) {
        WeekVibe.busy => ZoeSituation.weekBusy,
        WeekVibe.heavy => ZoeSituation.weekHeavy,
        WeekVibe.good => ZoeSituation.weekGood,
      };

  /// Para sa test: may linya ba ang [situation] sa lahat ng language?
  static bool hasAllLanguages(ZoeSituation situation) {
    final byLang = _lines[situation];
    if (byLang == null) return false;
    return ZoeLanguage.values.every((l) => (byLang[l] ?? const []).isNotEmpty);
  }

  /// Para sa test: lahat ng posibleng linya (hindi pa napapalitan ang {vars}).
  static List<String> optionsFor(ZoeLanguage lang, ZoeSituation situation,
          [MoodState mood = MoodState.content]) =>
      List.unmodifiable(_options(lang, situation, mood));

  /// Lahat ng (situation, mood) na may sariling linya — para sa test.
  static List<(ZoeSituation, MoodState)> get moodVariants => [
        for (final s in _moodLines.entries)
          for (final m in s.value.keys) (s.key, m),
      ];

  /// Para sa test: may linya ba ang mood variant sa lahat ng language?
  static bool moodVariantHasAllLanguages(ZoeSituation situation, MoodState mood) {
    final byLang = _moodLines[situation]?[mood];
    if (byLang == null) return false;
    return ZoeLanguage.values.every((l) => (byLang[l] ?? const []).isNotEmpty);
  }

  static String _fill(String line, Map<String, String> vars) {
    var out = line;
    for (final e in vars.entries) {
      out = out.replaceAll('{${e.key}}', e.value);
    }
    return out;
  }

  static const _lines = <ZoeSituation, Map<ZoeLanguage, List<String>>>{
    ZoeSituation.greeting: {
      ZoeLanguage.english: [
        'Hi! What can I help you with today?',
        'Hey! What do you need today?',
      ],
      ZoeLanguage.tagalog: [
        "Hi! Ano ang maitutulong ko sa'yo ngayon?",
        'Kumusta! Ano ang kailangan mo ngayon?',
      ],
      ZoeLanguage.both: [
        "Hi! Ano maitutulong ko sa'yo today?",
        "Hey! Ano'ng kailangan mo today?",
      ],
    },
    ZoeSituation.thanks: {
      ZoeLanguage.english: ['Anytime!', "You're welcome!"],
      ZoeLanguage.tagalog: ['Walang anuman!', 'Sige lang, anumang oras.'],
      ZoeLanguage.both: ['Walang anuman!', 'No problem, anytime!'],
    },
    ZoeSituation.unknown: {
      ZoeLanguage.english: [
        "Sorry, I didn't get that. Can you say it another way?",
        "I'm not sure about that one. Can you ask it another way?",
      ],
      ZoeLanguage.tagalog: [
        'Pasensya, hindi ko nakuha. Pwede mo bang sabihin sa ibang paraan?',
        'Hindi ako sigurado diyan. Pwede mo bang itanong sa ibang paraan?',
      ],
      ZoeLanguage.both: [
        'Sorry, hindi ko na-gets. Pwede mo bang ulitin in another way?',
        'Hindi ako sure diyan. Pwede mo bang itanong in another way?',
      ],
    },
    // ── chat-1 ──
    ZoeSituation.repairExplain: {
      ZoeLanguage.english: [
        'Sorry, that wasn\'t clear. I was answering "{you}". Tell me again in other words and I\'ll try once more.',
      ],
      ZoeLanguage.tagalog: [
        'Pasensya, hindi malinaw ang sagot ko. Sinasagot ko ang "{you}". Sabihin mo ulit sa ibang salita at susubukan ko ulit.',
      ],
      ZoeLanguage.both: [
        'Sorry, hindi malinaw ang sagot ko. Sinasagot ko yung "{you}". Sabihin mo ulit in other words at susubukan ko ulit.',
      ],
    },
    ZoeSituation.repairKnow: {
      ZoeLanguage.english: [
        'That was my answer to "{you}". Which part wasn\'t clear? You can ask about one word in it, like "what does that word mean?"',
      ],
      ZoeLanguage.tagalog: [
        'Iyan ang sagot ko sa "{you}". Aling bahagi ang hindi malinaw? Pwede mong itanong ang isang salita roon, tulad ng "ano ang ibig sabihin ng…?"',
      ],
      ZoeLanguage.both: [
        'Iyan ang sagot ko sa "{you}". Aling part ang hindi malinaw? Pwede mong itanong ang isang word doon, like "ano ang ibig sabihin ng…?"',
      ],
    },
    ZoeSituation.repairWrong: {
      ZoeLanguage.english: [
        'Sorry, I got that wrong. What did you mean? You can ask me a question, or tell me what to save or remind you about.',
      ],
      ZoeLanguage.tagalog: [
        'Pasensya, mali ang sagot ko. Ano ang ibig mong sabihin? Pwede kang magtanong, o sabihin kung ano ang ise-save o ipapaalala ko.',
      ],
      ZoeLanguage.both: [
        'Sorry, mali ako doon. Ano\'ng ibig mong sabihin? Pwede kang magtanong, o sabihin mo kung ano\'ng ise-save o ire-remind ko.',
      ],
    },
    ZoeSituation.repairRepeat: {
      ZoeLanguage.english: ['Sure, let me say that again:\n{last}'],
      ZoeLanguage.tagalog: ['Sige, uulitin ko:\n{last}'],
      ZoeLanguage.both: ['Sige, ulitin ko:\n{last}'],
    },
    ZoeSituation.repairStart: {
      ZoeLanguage.english: ["Sorry, was I not clear? Tell me what you need and I'll try to help."],
      ZoeLanguage.tagalog: ['Pasensya, hindi ba ako malinaw? Sabihin mo ang kailangan mo at tutulong ako.'],
      ZoeLanguage.both: ["Sorry, hindi ba ako malinaw? Sabihin mo kung ano'ng kailangan mo at tutulong ako."],
    },
    ZoeSituation.repairStill: {
      ZoeLanguage.english: [
        'I still didn\'t get it, sorry. A full sentence helps me, like "What is inflation?" or "Remind me to call Mom at 7 PM."',
      ],
      ZoeLanguage.tagalog: [
        'Hindi ko pa rin nakuha, pasensya na. Mas madali sa akin ang buong pangungusap, tulad ng "Ano ang inflation?" o "Paalalahanan mo ako tumawag kay Mama ng 7 PM."',
      ],
      ZoeLanguage.both: [
        'Hindi ko pa rin na-gets, sorry. Mas madali sa akin ang buong sentence, like "Ano ang inflation?" o "Remind me tumawag kay Mama ng 7 PM."',
      ],
    },
    ZoeSituation.repairCard: {
      ZoeLanguage.english: ["I mean the card above. That's what I'm about to save. Tap Accept if it's right, Edit to change it, or Cancel."],
      ZoeLanguage.tagalog: ['Ang ibig kong sabihin ay ang card sa itaas. Iyan ang ise-save ko. Pindutin ang Accept kung tama, Edit para baguhin, o Cancel.'],
      ZoeLanguage.both: ['Ibig kong sabihin, yung card sa itaas. Iyan ang ise-save ko. Tap Accept kung tama, Edit para baguhin, o Cancel.'],
    },
    ZoeSituation.repairAskAgain: {
      ZoeLanguage.english: ['Sorry, let me ask again. You said "{you}", so I need one more thing:'],
      ZoeLanguage.tagalog: ['Pasensya, uulitin ko ang tanong. Sinabi mo ang "{you}", kaya may kailangan pa ako:'],
      ZoeLanguage.both: ['Sorry, ulitin ko ang tanong. Sinabi mo yung "{you}", kaya may kailangan pa ako:'],
    },
    ZoeSituation.lossPet: {
      ZoeLanguage.english: [
        "I'm so sorry about {who}. Losing a pet really hurts, and it's okay to be sad for as long as you need. If you want to tell me about them, I'm here.",
        "I'm really sorry about {who}. They were part of your everyday life, so of course this hurts. You don't have to rush. I'm here if you want to talk about them.",
      ],
      ZoeLanguage.tagalog: [
        'Nakikiramay ako sa pagkawala ng {who}. Masakit mawalan ng alaga, at okay lang malungkot hangga\'t kailangan mo. Kung gusto mong magkwento tungkol sa kanya, makikinig ako.',
        'Nakikiramay ako. Kasama mo ang {who} araw-araw, kaya natural lang na masakit. Hindi mo kailangang magmadali. Nandito lang ako kung gusto mong magkwento.',
      ],
      ZoeLanguage.both: [
        "I'm so sorry sa pagkawala ng {who}. Masakit talagang mawalan ng alaga, at okay lang malungkot hangga't kailangan mo. Kung gusto mong magkwento about sa kanya, nandito lang ako.",
        'Nakikiramay ako. Kasama mo ang {who} araw-araw, kaya normal lang na masakit. Hindi mo kailangang magmadali. Kung gusto mong magkwento, makikinig ako.',
      ],
    },
    ZoeSituation.lossPerson: {
      ZoeLanguage.english: [
        "I'm so sorry about {who}. There's no right way to feel after this, and you don't have to be okay. If you want to tell me about them, I'm listening.",
        "I'm so sorry for your loss. I hope someone close can be with you right now. If you want to talk about {who}, I'm here.",
      ],
      ZoeLanguage.tagalog: [
        'Nakikiramay ako sa pagkawala ng {who}. Walang tamang paraan ng pagluluksa, at hindi mo kailangang maging okay. Kung gusto mong magkwento tungkol sa kanya, makikinig ako.',
        'Nakikiramay ako sa iyo at sa pamilya mo. Sana may makasama ka ngayon. Kung gusto mong pag-usapan ang {who}, nandito lang ako.',
      ],
      ZoeLanguage.both: [
        "I'm so sorry sa pagkawala ng {who}. Walang tamang paraan ng pagluluksa, at okay lang na hindi ka okay. Kung gusto mong magkwento about sa kanya, makikinig ako.",
        'Nakikiramay ako sa iyo at sa pamilya mo. Sana may kasama ka ngayon. Kung gusto mong pag-usapan ang {who}, nandito lang ako.',
      ],
    },
    ZoeSituation.lossOther: {
      ZoeLanguage.english: [
        "I'm so sorry for your loss. You don't have to be okay right now. If you want to talk about them, I'm listening.",
      ],
      ZoeLanguage.tagalog: [
        'Nakikiramay ako sa iyo. Hindi mo kailangang maging okay ngayon. Kung gusto mong magkwento tungkol sa kanya, makikinig ako.',
      ],
      ZoeLanguage.both: [
        "I'm so sorry for your loss. Okay lang na hindi ka okay ngayon. Kung gusto mong magkwento about sa kanya, makikinig ako.",
      ],
    },
    ZoeSituation.lossMore: {
      ZoeLanguage.english: [
        "Thank you for telling me. Take your time, I'm listening.",
        'They clearly meant a lot to you. What do you miss most about them?',
        "I'm here. Tell me as much or as little as you want.",
      ],
      ZoeLanguage.tagalog: [
        'Salamat sa pagkukwento. Dahan-dahan lang, nakikinig ako.',
        'Kita na mahalaga siya sa iyo. Ano ang pinakanami-miss mo sa kanya?',
        'Nandito lang ako. Ikuwento mo kung ano lang ang gusto mo.',
      ],
      ZoeLanguage.both: [
        'Salamat sa pag-share. Take your time, nakikinig ako.',
        "Halatang mahalaga siya sa'yo. Ano'ng pinakanami-miss mo sa kanya?",
        'Nandito lang ako. Magkwento ka kung gaano lang karami ang gusto mo.',
      ],
    },
    ZoeSituation.lossShort: {
      ZoeLanguage.english: ["I'm so sorry for your loss. I'll help you with this part."],
      ZoeLanguage.tagalog: ['Nakikiramay ako. Tutulungan kita sa bahaging ito.'],
      ZoeLanguage.both: ["I'm so sorry for your loss. Tutulungan kita dito."],
    },
    ZoeSituation.hardNews: {
      ZoeLanguage.english: [
        "I'm really sorry, that's a lot to carry. How are you holding up? You can tell me what happened, or just leave it here for now.",
        "I'm sorry you're going through this. If you want to talk about it, I'm listening. And if there's something you can't forget right now, I can keep it for you.",
      ],
      ZoeLanguage.tagalog: [
        'Naku, ang bigat niyan. Kumusta ka ngayon? Pwede mong ikuwento ang nangyari, o kahit ito lang muna.',
        'Nalulungkot ako na pinagdadaanan mo ito. Kung gusto mong pag-usapan, makikinig ako. Kung may hindi mo dapat makalimutan ngayon, ako ang magtatabi.',
      ],
      ZoeLanguage.both: [
        'Naku, ang bigat niyan. Kumusta ka ngayon? Pwede mong ikwento ang nangyari, o kahit ito lang muna.',
        "I'm sorry na pinagdadaanan mo 'to. Kung gusto mong pag-usapan, makikinig ako. Kung may hindi mo dapat makalimutan ngayon, ako ang magtatabi.",
      ],
    },
    ZoeSituation.hardAccident: {
      ZoeLanguage.english: ["Oh no, I'm glad you could message me. Is anyone hurt? If so, call 911 (Philippines) or your local emergency number now. Tell me what happened when you can."],
      ZoeLanguage.tagalog: ['Naku, buti nakapag-message ka. May nasaktan ba? Kung meron, tumawag na sa 911 o sa emergency number ninyo. Ikuwento mo sa akin kapag kaya mo na.'],
      ZoeLanguage.both: ['Naku, buti nakapag-message ka. May nasaktan ba? Kung meron, tumawag na sa 911 o sa emergency number ninyo. Ikwento mo sa akin kapag kaya mo na.'],
    },
    ZoeSituation.hardMore: {
      ZoeLanguage.english: ["Thank you for telling me. Take your time, I'm listening.", "I'm here. Tell me as much or as little as you want."],
      ZoeLanguage.tagalog: ['Salamat sa pagkukwento. Dahan-dahan lang, nakikinig ako.', 'Nandito lang ako. Ikuwento mo kung ano lang ang gusto mo.'],
      ZoeLanguage.both: ['Salamat sa pag-share. Take your time, nakikinig ako.', 'Nandito lang ako. Magkwento ka kung gaano lang karami ang gusto mo.'],
    },
    ZoeSituation.casualAskMe: {
      ZoeLanguage.english: ['Sure, go ahead. What is it?', 'Of course. Ask away!'],
      ZoeLanguage.tagalog: ['Sige, ano iyon?', 'Oo naman, magtanong ka lang.'],
      ZoeLanguage.both: ["Sure, ano 'yun?", 'Oo naman, ask lang!'],
    },
    ZoeSituation.casualRememberMe: {
      ZoeLanguage.english: ['Of course! I remember what you save here: your reminders, tasks, notes, and the things you ask me to remember.'],
      ZoeLanguage.tagalog: ['Oo naman! Naaalala ko ang mga sine-save mo rito: mga reminder, task, note, at mga pinatandaan mo sa akin.'],
      ZoeLanguage.both: ['Oo naman! Naaalala ko ang mga sine-save mo dito: reminders, tasks, notes, at mga pinatandaan mo sa akin.'],
    },
    ZoeSituation.casualBeingZoe: {
      ZoeLanguage.english: ["I'm an AI, so I don't feel it the way you do, but helping you with your day is my favorite job. How is it for you so far?"],
      ZoeLanguage.tagalog: ['AI ako, kaya hindi ko ito nararamdaman gaya mo, pero paborito kong trabaho ang tulungan ka sa araw mo. Ikaw, kumusta naman ako para sa iyo?'],
      ZoeLanguage.both: ["AI ako, so hindi ko ito feel gaya mo, pero favorite job ko ang tulungan ka sa araw mo. Ikaw, kumusta naman ako for you?"],
    },
    ZoeSituation.casualDifferent: {
      ZoeLanguage.english: ['I live on your phone, so I work even without internet and your chats stay with you. I also mix reminders, notes and plain conversation in one place.'],
      ZoeLanguage.tagalog: ['Nasa phone mo lang ako, kaya gumagana ako kahit walang internet at sa iyo lang ang usapan natin. Magkakasama rin dito ang reminders, notes at kuwentuhan.'],
      ZoeLanguage.both: ["Nasa phone mo lang ako, kaya gumagana ako kahit walang internet at sa'yo lang ang chats natin. Magkakasama rin dito ang reminders, notes at kwentuhan."],
    },
    ZoeSituation.casualTopics: {
      ZoeLanguage.english: ['Anything you like! Your day, a question you\'ve been curious about, or something you want off your mind. What sounds good?'],
      ZoeLanguage.tagalog: ['Kahit ano! Ang araw mo, isang bagay na matagal mo nang gustong malaman, o kung ano ang nasa isip mo. Alin ang gusto mo?'],
      ZoeLanguage.both: ["Kahit ano! Yung araw mo, something na curious ka, o kung ano'ng nasa isip mo. Alin ang gusto mo?"],
    },
    ZoeSituation.casualLive: {
      ZoeLanguage.english: ["I work without internet, so I can't check that live. Your weather or news app will have it. If you want, I can remind you to look later."],
      ZoeLanguage.tagalog: ['Gumagana ako nang walang internet, kaya hindi ko iyan nakikita nang live. Nasa weather o news app mo iyan. Kung gusto mo, ipaalala ko na tingnan mo mamaya.'],
      ZoeLanguage.both: ['Gumagana ako nang walang internet, kaya hindi ko iyan ma-check live. Nasa weather o news app mo iyan. Kung gusto mo, i-remind kita na tingnan mo later.'],
    },
    ZoeSituation.casualGuess: {
      ZoeLanguage.english: ['Hmm, no clue! Tell me.', "I give up already. What is it?"],
      ZoeLanguage.tagalog: ['Hmm, hindi ko mahulaan! Ano iyon?', 'Suko na ako. Ikuwento mo na!'],
      ZoeLanguage.both: ["Hmm, hindi ko mahulaan! Ano 'yun?", 'Suko na ako. Kwento mo na!'],
    },
    ZoeSituation.casualTellLater: {
      ZoeLanguage.english: ["Okay, I'll be here when you're ready."],
      ZoeLanguage.tagalog: ['Sige, nandito lang ako kapag handa ka na.'],
      ZoeLanguage.both: ['Sige, nandito lang ako kapag ready ka na.'],
    },
    ZoeSituation.casualTiredOfMe: {
      ZoeLanguage.english: ['Never. Message me as often as you like.'],
      ZoeLanguage.tagalog: ['Hindi, kahit kailan. Mag-message ka kahit gaano kadalas.'],
      ZoeLanguage.both: ['Never! Mag-message ka lang kahit gaano kadalas.'],
    },
    ZoeSituation.chatAck: {
      ZoeLanguage.english: [
        'Oh, I see. Tell me more if you like.',
        'Okay! Anything you want to add?',
        "Alright. I'm listening if there's more.",
      ],
      ZoeLanguage.tagalog: [
        'Ah, ganoon pala. Kwento ka pa kung gusto mo.',
        'Sige. May gusto ka pa bang idagdag?',
        'Okay, nakikinig ako kung may kasunod pa.',
      ],
      ZoeLanguage.both: [
        'Ah, ganun pala. Kwento ka pa kung gusto mo.',
        'Okay! May gusto ka pa bang i-add?',
        'Sige, nakikinig ako kung may kasunod pa.',
      ],
    },
    ZoeSituation.askReminderTitle: {
      ZoeLanguage.english: ['What should I remind you about?'],
      ZoeLanguage.tagalog: ["Ano ang ipapaalala ko sa'yo?"],
      ZoeLanguage.both: ["Ano'ng ipapaalala ko sa'yo?"],
    },
    ZoeSituation.askTime: {
      ZoeLanguage.english: ['What time?'],
      ZoeLanguage.tagalog: ['Anong oras?'],
      ZoeLanguage.both: ['Anong oras?'],
    },
    ZoeSituation.askKind: {
      ZoeLanguage.english: [
        'Should I make that a reminder, a task, or a note?',
        'Just to be sure — is that a reminder, a task, or a note?',
      ],
      ZoeLanguage.tagalog: [
        'Gagawin ko ba itong paalala, gawain, o note?',
        'Para sigurado ako — paalala ba ito, gawain, o note?',
      ],
      ZoeLanguage.both: [
        "Reminder ba 'to, task, o note?",
        'Para sure ako — reminder, task, o note?',
      ],
    },
    ZoeSituation.askTaskTitle: {
      ZoeLanguage.english: ["What's the task?"],
      ZoeLanguage.tagalog: ['Ano ang gawaing idadagdag ko?'],
      ZoeLanguage.both: ["Ano'ng task ang idadagdag ko?"],
    },
    ZoeSituation.askNote: {
      ZoeLanguage.english: ['What should I put in the note?'],
      ZoeLanguage.tagalog: ['Ano ang ilalagay ko sa note?'],
      ZoeLanguage.both: ["Ano'ng ilalagay ko sa note?"],
    },
    ZoeSituation.todayFree: {
      ZoeLanguage.english: ['Nothing scheduled today. Your day is free.'],
      ZoeLanguage.tagalog: ['Wala kang naka-schedule ngayon. Libre ang araw mo.'],
      ZoeLanguage.both: ['Wala ka pang naka-schedule today. Free day!'],
    },
    ZoeSituation.todayList: {
      ZoeLanguage.english: ['Today you have: {items}.'],
      ZoeLanguage.tagalog: ['Ngayong araw: {items}.'],
      ZoeLanguage.both: ['Today meron kang: {items}.'],
    },
    ZoeSituation.doneNone: {
      ZoeLanguage.english: ['I have nothing recorded as done that day.'],
      ZoeLanguage.tagalog: ['Wala akong nakitang natapos mo noong araw na iyon.'],
      ZoeLanguage.both: ['Wala akong nakitang natapos mo that day.'],
    },
    ZoeSituation.doneList: {
      ZoeLanguage.english: ['That day you finished: {items}.'],
      ZoeLanguage.tagalog: ['Noong araw na iyon, natapos mo: {items}.'],
      ZoeLanguage.both: ['That day, natapos mo: {items}.'],
    },
    ZoeSituation.missedNone: {
      ZoeLanguage.english: ["You didn't miss anything. Nice work."],
      ZoeLanguage.tagalog: ['Wala kang na-miss. Ang galing.'],
      ZoeLanguage.both: ['Wala kang na-miss. Nice!'],
    },
    ZoeSituation.missedList: {
      ZoeLanguage.english: ['You missed: {items}.'],
      ZoeLanguage.tagalog: ['Na-miss mo: {items}.'],
      ZoeLanguage.both: ['Na-miss mo: {items}.'],
    },
    ZoeSituation.noteFound: {
      ZoeLanguage.english: ['I found this in your notes: {note}'],
      ZoeLanguage.tagalog: ['Ito ang nakita ko sa notes mo: {note}'],
      ZoeLanguage.both: ['Ito ang nakita ko sa notes mo: {note}'],
    },
    // R5: hinahanap na rin ang reminders + tasks (R4) → hindi na "sa notes" lang.
    ZoeSituation.noteNotFound: {
      ZoeLanguage.english: [
        "I couldn't find that in your notes, reminders, or tasks. If you tell me, I can save it.",
      ],
      ZoeLanguage.tagalog: [
        'Wala akong nakitang ganyan sa notes, paalala, o gawain mo. Sabihin mo sa akin at ise-save ko.',
      ],
      ZoeLanguage.both: [
        'Wala akong nakitang ganyan sa notes, reminders, o tasks mo. Sabihin mo lang at ise-save ko.',
      ],
    },
    ZoeSituation.memoryFound: {
      ZoeLanguage.english: ['You told me: {memory}'],
      ZoeLanguage.tagalog: ['Sinabi mo sa akin: {memory}'],
      ZoeLanguage.both: ['Sabi mo sa akin: {memory}'],
    },
    ZoeSituation.noteMaybe: {
      ZoeLanguage.english: ['Not sure, but is this it? 🤔 {note}'],
      ZoeLanguage.tagalog: ['Baka ito? 🤔 {note}'],
      ZoeLanguage.both: ['Baka ito? 🤔 {note}'],
    },
    ZoeSituation.memoryMaybe: {
      ZoeLanguage.english: ['Not sure, but is this it? 🤔 You told me: {memory}'],
      ZoeLanguage.tagalog: ['Baka ito? 🤔 Sinabi mo sa akin: {memory}'],
      ZoeLanguage.both: ['Baka ito? 🤔 Sabi mo sa akin: {memory}'],
    },
    ZoeSituation.reminderFound: {
      ZoeLanguage.english: ['You have a reminder: {item}'],
      ZoeLanguage.tagalog: ['May paalala ka: {item}'],
      ZoeLanguage.both: ['May reminder ka: {item}'],
    },
    ZoeSituation.reminderMaybe: {
      ZoeLanguage.english: ['Not sure, but is this it? 🤔 You have a reminder: {item}'],
      ZoeLanguage.tagalog: ['Baka ito? 🤔 May paalala ka: {item}'],
      ZoeLanguage.both: ['Baka ito? 🤔 May reminder ka: {item}'],
    },
    ZoeSituation.taskFound: {
      ZoeLanguage.english: ['You have a task: {item}'],
      ZoeLanguage.tagalog: ['May gawain ka: {item}'],
      ZoeLanguage.both: ['May task ka: {item}'],
    },
    ZoeSituation.taskMaybe: {
      ZoeLanguage.english: ['Not sure, but is this it? 🤔 You have a task: {item}'],
      ZoeLanguage.tagalog: ['Baka ito? 🤔 May gawain ka: {item}'],
      ZoeLanguage.both: ['Baka ito? 🤔 May task ka: {item}'],
    },
    ZoeSituation.ragNoMore: {
      ZoeLanguage.english: [
        "That's all I found. Want to try other words?",
        "Nothing else came up. Can you say it another way?",
      ],
      ZoeLanguage.tagalog: [
        'Wala na akong ibang nakita. Subukan natin sa ibang salita?',
        'Iyan lang ang nakita ko. Pwede mo bang sabihin sa ibang paraan?',
      ],
      ZoeLanguage.both: [
        'Wala na akong ibang nakita. Try natin sa ibang words?',
        'Iyan lang ang na-find ko. Pwede mo bang sabihin in another way?',
      ],
    },
    ZoeSituation.ragRejectNoMore: {
      ZoeLanguage.english: [
        "Sorry about that! I don't have another match — can you say it another way?",
      ],
      ZoeLanguage.tagalog: [
        'Ay, pasensya! Wala na akong ibang nakita — pwede mo bang sabihin sa ibang salita?',
      ],
      ZoeLanguage.both: [
        'Ay, sorry! Wala na akong ibang nakita — pwede mo bang sabihin sa ibang words?',
      ],
    },
    ZoeSituation.ragOpen: {
      ZoeLanguage.english: ['Opening it: {title}'],
      ZoeLanguage.tagalog: ['Sige, binubuksan ko: {title}'],
      ZoeLanguage.both: ['Sige, opening na: {title}'],
    },
    ZoeSituation.ragOpenMemory: {
      ZoeLanguage.english: ["There's no separate page for that, but this is what you told me: {memory}"],
      ZoeLanguage.tagalog: ['Wala itong hiwalay na page, pero ito ang buong sinabi mo: {memory}'],
      ZoeLanguage.both: ['Walang hiwalay na page para diyan, pero ito ang sinabi mo: {memory}'],
    },
    ZoeSituation.ragNothingToOpen: {
      ZoeLanguage.english: ["I haven't found anything yet. What should I look for?"],
      ZoeLanguage.tagalog: ['Wala pa akong nahanap. Ano ang hahanapin ko?'],
      ZoeLanguage.both: ['Wala pa akong nahanap. Ano ang hahanapin ko?'],
    },
    ZoeSituation.ragConfirmed: {
      ZoeLanguage.english: ['Great, found it! 👍', 'Glad that was it! 👍'],
      ZoeLanguage.tagalog: ['Ayun! Buti nahanap natin. 👍', 'Ayos! 👍'],
      ZoeLanguage.both: ['Ayun! Buti nahanap natin. 👍', 'Nice, goods! 👍'],
    },
    ZoeSituation.memoryOff: {
      ZoeLanguage.english: [
        "Long-term memory is off, so I won't remember that. I can save it as a note instead:",
      ],
      ZoeLanguage.tagalog: [
        'Naka-OFF ang long-term memory, kaya hindi ko ito maaalala. Pwede ko itong i-save bilang note:',
      ],
      ZoeLanguage.both: [
        'Naka-OFF ang long-term memory, kaya di ko ito maaalala. I-save ko na lang as note:',
      ],
    },
    ZoeSituation.habitMorning: {
      ZoeLanguage.english: [
        "I noticed you've set {count} reminders for 8 AM or earlier. Looks like you like "
            "morning reminders — I'll remember that.",
      ],
      ZoeLanguage.tagalog: [
        'Napansin ko, {count} beses ka nang nag-set ng paalala nang 8 AM o mas maaga. '
            "Mukhang gusto mo ng paalala sa umaga — tatandaan ko 'yan.",
      ],
      ZoeLanguage.both: [
        'Napansin ko, {count} beses ka nang nag-set ng reminder nang 8 AM o mas maaga. '
            "Mukhang gusto mo ng morning reminders — tatandaan ko 'yan.",
      ],
    },
    ZoeSituation.habitEvening: {
      ZoeLanguage.english: [
        "I noticed you've set {count} reminders for 6 PM or later. Looks like evenings "
            "work best for you — I'll remember that.",
      ],
      ZoeLanguage.tagalog: [
        'Napansin ko, {count} beses ka nang nag-set ng paalala nang 6 PM pataas. '
            "Mukhang mas gusto mo ng paalala sa gabi — tatandaan ko 'yan.",
      ],
      ZoeLanguage.both: [
        'Napansin ko, {count} beses ka nang nag-set ng reminder nang 6 PM pataas. '
            "Mukhang mas gusto mo ng reminders sa gabi — tatandaan ko 'yan.",
      ],
    },
    ZoeSituation.doneRangeList: {
      ZoeLanguage.english: ['From {range}, you finished: {items}.'],
      ZoeLanguage.tagalog: ['Mula {range}, natapos mo: {items}.'],
      ZoeLanguage.both: ['From {range}, natapos mo: {items}.'],
    },
    ZoeSituation.doneRangeNone: {
      ZoeLanguage.english: ['I have nothing recorded as done from {range}.'],
      ZoeLanguage.tagalog: ['Wala akong nakitang natapos mo mula {range}.'],
      ZoeLanguage.both: ['Wala akong nakitang natapos mo from {range}.'],
    },
    ZoeSituation.mathDivideByZero: {
      ZoeLanguage.english: ["That one can't be divided by zero."],
      ZoeLanguage.tagalog: ['Hindi pwedeng hatiin sa zero.'],
      ZoeLanguage.both: ['Hindi pwedeng i-divide sa zero.'],
    },
    // Dati: nakasulat sa loob ng ChatPreviewBrain._scheduleOn.
    ZoeSituation.dayFree: {
      ZoeLanguage.english: ['Nothing scheduled on {day}.'],
      ZoeLanguage.tagalog: ['Wala kang naka-schedule sa {day}.'],
      ZoeLanguage.both: ['Wala kang naka-schedule sa {day}.'],
    },
    ZoeSituation.dayList: {
      ZoeLanguage.english: ['On {day} you have: {items}.'],
      ZoeLanguage.tagalog: ['Sa {day}, meron kang: {items}.'],
      ZoeLanguage.both: ['Sa {day}, meron kang: {items}.'],
    },
    ZoeSituation.feelingAck: {
      ZoeLanguage.english: [
        'Got it — one thing at a time.',
        "Okay. Let's make it a little lighter.",
      ],
      ZoeLanguage.tagalog: [
        'Sige, isa-isa lang tayo.',
        'Sige, gagaanin natin kahit kaunti.',
      ],
      ZoeLanguage.both: [
        'Got it, isa-isa lang tayo.',
        'Okay, gaanin natin kahit konti.',
      ],
    },
    ZoeSituation.stopAlarmHelp: {
      ZoeLanguage.english: [
        "I can't turn off an alarm from chat yet. When it rings, tap Done or Dismiss. "
            'To stop it from ringing again, switch off the bell on that reminder.',
      ],
      ZoeLanguage.tagalog: [
        'Hindi ko pa kayang patayin ang alarm mula sa chat. Kapag tumunog, pindutin ang '
            'Done o Dismiss. Para hindi na ito tumunog ulit, i-off ang bell ng reminder na iyon.',
      ],
      ZoeLanguage.both: [
        'Hindi ko pa kayang i-off ang alarm from chat. Kapag tumunog, tap Done o Dismiss. '
            'Para hindi na tumunog ulit, i-off ang bell ng reminder na iyon.',
      ],
    },
    ZoeSituation.comfort: {
      ZoeLanguage.english: [
        "That sounds like a heavy day. It's okay to rest. I'm here if you want me to "
            'keep track of something for you.',
        "I'm sorry it feels that way right now. Take it one small step at a time. "
            'Want me to hold on to anything so you can rest?',
      ],
      ZoeLanguage.tagalog: [
        'Mukhang mabigat ang araw mo. Okay lang magpahinga. Nandito ako kung may gusto '
            'kang ipatanda sa akin.',
        'Pasensya at ganyan ang nararamdaman mo ngayon. Paisa-isang hakbang lang. May '
            'gusto ka bang ipaalala ko para makapagpahinga ka?',
      ],
      ZoeLanguage.both: [
        'Mukhang heavy ang araw mo. Okay lang magpahinga. Nandito ako kung may gusto '
            'kang ipatanda sa akin.',
        'Sorry at ganyan ang feeling mo ngayon. One step at a time lang. May gusto ka '
            'bang i-remind ko para makapagpahinga ka?',
      ],
    },
    // Isang linya lang kada language — sadyang hindi paiba-iba.
    // Ang mga numero ay galing sa CrisisGuard.lineVars.
    ZoeSituation.crisis: {
      ZoeLanguage.english: [
        "Thank you for telling me. I'm really sorry you're going through this, and "
            "you don't have to face it alone.\n\n"
            'Please talk to someone who can help right now. The NCMH Crisis Hotline '
            'is open 24/7:\n'
            '• {landline} (landline)\n'
            '• {globe} (Globe/TM)\n'
            '• {smart} (Smart/TNT)\n\n'
            'If you are in danger right now, call {emergency} or go to someone you trust.',
      ],
      ZoeLanguage.tagalog: [
        'Salamat at sinabi mo sa akin. Nalulungkot ako na ganito ang pinagdadaanan mo, '
            'at hindi mo ito kailangang harapin nang mag-isa.\n\n'
            'Pakiusap, makipag-usap ka sa taong makakatulong ngayon din. Bukas 24 oras '
            'ang NCMH Crisis Hotline:\n'
            '• {landline} (landline)\n'
            '• {globe} (Globe/TM)\n'
            '• {smart} (Smart/TNT)\n\n'
            'Kung nasa panganib ka ngayon, tumawag sa {emergency} o lumapit sa taong '
            'pinagkakatiwalaan mo.',
      ],
      ZoeLanguage.both: [
        'Salamat at sinabi mo sa akin. Nalulungkot ako na ganito ang pinagdadaanan mo, '
            'at hindi mo ito kailangang harapin nang mag-isa.\n\n'
            'Please, makipag-usap ka sa taong makakatulong ngayon din. Open 24/7 '
            'ang NCMH Crisis Hotline:\n'
            '• {landline} (landline)\n'
            '• {globe} (Globe/TM)\n'
            '• {smart} (Smart/TNT)\n\n'
            'Kung nasa panganib ka ngayon, tumawag sa {emergency} o lumapit sa taong '
            'pinagkakatiwalaan mo.',
      ],
    },

    // ── Home header: bati ayon sa oras ───────────────────────────────
    // Unang linya ang ginagamit ng [stable]; ang iba ay para sa P2 Mood.
    ZoeSituation.homeMorning: {
      ZoeLanguage.english: ['Good morning ☀️'],
      ZoeLanguage.tagalog: ['Magandang umaga ☀️'],
      ZoeLanguage.both: ['Good morning ☀️'],
    },
    ZoeSituation.homeAfternoon: {
      ZoeLanguage.english: ['Good afternoon 🌤️'],
      ZoeLanguage.tagalog: ['Magandang hapon 🌤️'],
      ZoeLanguage.both: ['Good afternoon 🌤️'],
    },
    ZoeSituation.homeEvening: {
      ZoeLanguage.english: ['Good evening 🌙'],
      ZoeLanguage.tagalog: ['Magandang gabi 🌙'],
      ZoeLanguage.both: ['Good evening 🌙'],
    },

    // ── Home banner ──────────────────────────────────────────────────
    ZoeSituation.homeFreeDay: {
      ZoeLanguage.english: ['Free day today!'],
      ZoeLanguage.tagalog: ['Libre ang araw mo ngayon!'],
      ZoeLanguage.both: ['Free day today!'],
    },
    // {count} = bilang ng gagawin. Sa English, {s} = '' o 's'.
    ZoeSituation.homeHasItems: {
      ZoeLanguage.english: ['You have {count} thing{s} today!'],
      ZoeLanguage.tagalog: ['May {count} kang gagawin ngayong araw!'],
      ZoeLanguage.both: ['May {count} kang gagawin today!'],
    },
    ZoeSituation.homeStartFirst: {
      ZoeLanguage.english: ["Let's start the first one 💪"],
      ZoeLanguage.tagalog: ['Simulan na natin ang una 💪'],
      ZoeLanguage.both: ["Let's start sa una 💪"],
    },
    ZoeSituation.homeAllDone: {
      ZoeLanguage.english: ['All done — great job! 🎉'],
      ZoeLanguage.tagalog: ['Tapos na lahat — ang galing mo! 🎉'],
      ZoeLanguage.both: ['All done — ang galing mo! 🎉'],
    },
    // {done} = bilang ng natapos.
    ZoeSituation.homeKeepGoing: {
      ZoeLanguage.english: ['{done} done already — keep going 💪'],
      ZoeLanguage.tagalog: ['{done} na ang tapos — tuloy lang 💪'],
      ZoeLanguage.both: ['{done} na ang tapos — keep going 💪'],
    },
    ZoeSituation.homeGentleMissed: {
      ZoeLanguage.english: ["That's okay — one at a time 🌱"],
      ZoeLanguage.tagalog: ['Okay lang, isa-isa lang tayo 🌱'],
      ZoeLanguage.both: ['Okay lang, isa-isa lang tayo 🌱'],
    },
    ZoeSituation.homeGentle: {
      ZoeLanguage.english: ["Go easy today — I'll keep track 🌱"],
      ZoeLanguage.tagalog: ['Dahan-dahan lang ngayon, ako na ang bahala sa listahan 🌱'],
      ZoeLanguage.both: ['Easy lang today, ako na bahala mag-track 🌱'],
    },
    ZoeSituation.homeProud: {
      ZoeLanguage.english: ['You finished everything. Proud of you! 🎉'],
      ZoeLanguage.tagalog: ["Natapos mo lahat. Proud ako sa'yo! 🎉"],
      ZoeLanguage.both: ["Natapos mo lahat today. Proud ako sa'yo! 🎉"],
    },
    ZoeSituation.homeNight: {
      ZoeLanguage.english: ["It's late — rest when you can 🌙"],
      ZoeLanguage.tagalog: ['Gabi na — magpahinga ka kapag kaya mo na 🌙'],
      ZoeLanguage.both: ['Late na — pahinga ka kapag kaya mo na 🌙'],
    },

    // ── Sagot ayon sa nararamdaman ng user ───────────────────────────
    // Mga rules: maikli, mainit, walang paninisi, hindi nagda-diagnose.
    // Ang inaalok na tulong ay mga bagay na KAYA na ni Zoe (reminder, listahan).
    ZoeSituation.feelingTired: {
      ZoeLanguage.english: [
        "Sounds like you're running low. Rest counts too. Want me to remind you to "
            'take a break later?',
        "You've done a lot today. Take it easy for a bit — I'll keep track of things for you.",
      ],
      ZoeLanguage.tagalog: [
        'Mukhang pagod ka na. Mahalaga rin ang pahinga. Gusto mo bang paalalahanan '
            'kita mamaya na magpahinga?',
        'Ang dami mo nang nagawa ngayong araw. Magpahinga ka muna, ako na ang '
            'magbabantay sa mga gagawin mo.',
      ],
      ZoeLanguage.both: [
        'Mukhang drained ka na. Rest counts din. Gusto mo i-remind kita mamaya na '
            'mag-break?',
        'Ang dami mo nang nagawa today. Pahinga ka muna, ako na bahala mag-track.',
      ],
    },
    ZoeSituation.feelingStressed: {
      ZoeLanguage.english: [
        "That's a lot on your plate. Let's take it one at a time. Tell me the most "
            "important one and I'll set a reminder for it.",
        "Okay, deep breath. You don't have to do everything at once. Ask me "
            '"what\'s today" and we\'ll look at it together.',
      ],
      ZoeLanguage.tagalog: [
        'Ang dami nga. Isa-isa lang tayo. Sabihin mo ang pinakamahalaga at '
            'ise-set ko ang reminder.',
        'Sige, hinga muna nang malalim. Hindi mo kailangang gawin lahat nang sabay. '
            'Itanong mo sa akin "ano meron ngayon" at titingnan natin nang magkasama.',
      ],
      ZoeLanguage.both: [
        "Ang dami nga. One at a time lang tayo. Sabihin mo yung pinaka-importante "
            "at ise-set ko ang reminder.",
        'Okay, deep breath muna. Di mo kailangang gawin lahat at once. Tanong mo '
            'sa akin "ano meron today" at sabay nating titingnan.',
      ],
    },
    ZoeSituation.feelingSad: {
      ZoeLanguage.english: [
        "I'm sorry you're feeling down. You don't have to explain. It's okay to go "
            'easy on yourself today.',
        'That sounds hard. Is there someone you trust you could talk to today? '
            'I can remind you to reach out.',
      ],
      ZoeLanguage.tagalog: [
        'Pasensya at malungkot ka. Hindi mo kailangang magpaliwanag. Okay lang na '
            'dahan-dahan ka ngayon.',
        'Mabigat iyan. May taong pinagkakatiwalaan ka ba na pwede mong kausapin '
            'ngayon? Pwede kitang paalalahanan na i-message sila.',
      ],
      ZoeLanguage.both: [
        'Sorry at malungkot ka. Di mo kailangang mag-explain. Okay lang mag-slow '
            'down today.',
        'Mabigat iyan. May tao ka bang pwedeng kausapin today? Pwede kitang '
            'i-remind na i-message sila.',
      ],
    },
    ZoeSituation.feelingUpset: {
      ZoeLanguage.english: [
        "That sounds frustrating. It's okay to be annoyed. Maybe take a minute "
            'before the next thing.',
        "Ugh, that's annoying. Want me to remind you to take a short break in "
            '15 minutes?',
      ],
      ZoeLanguage.tagalog: [
        'Nakakainis nga iyan. Okay lang mainis. Huminga ka muna bago ang susunod.',
        'Ang hirap niyan. Gusto mo bang paalalahanan kita na magpahinga sandali '
            'pagkalipas ng 15 minuto?',
      ],
      ZoeLanguage.both: [
        'Nakakainis nga iyan. Okay lang mainis. Take a minute muna bago yung next.',
        'Hassle nga iyan. Gusto mo i-remind kita mag-short break after 15 minutes?',
      ],
    },
    ZoeSituation.feelingWorried: {
      ZoeLanguage.english: [
        "Feeling nervous is normal before something big. Want me to set a reminder "
            "so you don't have to keep it all in your head?",
        "That sounds worrying. Let's write it down so it's off your mind. What "
            'should I remind you about?',
      ],
      ZoeLanguage.tagalog: [
        'Normal lang kabahan bago ang isang malaking bagay. Gusto mo bang mag-set '
            'ako ng reminder para hindi mo na kailangang isipin palagi?',
        'Nakakapag-alala nga iyan. Isulat natin para gumaan ang isip mo. Ano ang '
            'ipapaalala ko?',
      ],
      ZoeLanguage.both: [
        'Normal lang kabahan before something big. Gusto mo mag-set ako ng '
            'reminder para di mo na kailangang isipin lagi?',
        "Nakaka-worry nga iyan. Isulat natin para gumaan isip mo. Ano'ng "
            'ipapaalala ko?',
      ],
    },
    ZoeSituation.feelingHappy: {
      ZoeLanguage.english: ['Love that! Nice work.', "That's great to hear!"],
      ZoeLanguage.tagalog: ['Ang saya naman! Ang galing mo.', 'Ang sarap pakinggan niyan!'],
      ZoeLanguage.both: ['Love that! Ang galing mo.', 'Nice, ang saya niyan!'],
    },

    // ── Tungkol sa linggo (mood log, Level 2) ────────────────────────
    // Napapansin lang — walang diagnosis, walang paninisi, walang
    // "ano'ng problema mo?". Sinusundan ng karaniwang feeling script.
    ZoeSituation.weekBusy: {
      ZoeLanguage.english: [
        "Looks like it's been a busy week — you've been tired or stressed a few days now.",
        "This week's been a lot, huh? A few tiring days in a row.",
      ],
      ZoeLanguage.tagalog: [
        'Mukhang busy ang linggo mo — ilang araw ka nang pagod o stressed.',
        'Mabigat-bigat ang linggong ito, ano? Ilang araw ka nang pagod.',
      ],
      ZoeLanguage.both: [
        'Mukhang busy ang week mo — ilang araw ka nang pagod or stressed.',
        'Ang dami ng ganap this week, ano? Ilang araw ka nang drained.',
      ],
    },
    ZoeSituation.weekHeavy: {
      ZoeLanguage.english: [
        "It's been a heavy few days for you this week. Let's take it slow.",
        "This week's had some hard days. Go easy on yourself, okay?",
      ],
      ZoeLanguage.tagalog: [
        'Ilang araw nang mabigat ang pakiramdam mo ngayong linggo. Dahan-dahan lang tayo.',
        'May ilang mahirap na araw ngayong linggo. Huwag mong masyadong pagurin '
            'ang sarili mo, ha?',
      ],
      ZoeLanguage.both: [
        'Ilang araw nang mabigat ang feeling mo this week. Dahan-dahan lang tayo.',
        'May ilang tough days this week. Go easy on yourself, okay?',
      ],
    },
    ZoeSituation.weekGood: {
      ZoeLanguage.english: [
        "You've had a lot of good days this week — love to see it!",
        "That's a few happy days this week. Keep it going!",
      ],
      ZoeLanguage.tagalog: [
        'Ang dami mong masayang araw ngayong linggo — ang saya niyan!',
        'Ilang araw ka nang masaya ngayong linggo. Tuloy lang!',
      ],
      ZoeLanguage.both: [
        'Ang dami mong good days this week — love to see it!',
        'Ilang araw ka nang happy this week. Keep it going!',
      ],
    },
    ZoeSituation.prefNoted: {
      ZoeLanguage.english: ['Noted 💜', 'Got it, noted 💜'],
      ZoeLanguage.tagalog: ['Noted 💜', 'Sige, tanda ko na 💜'],
      ZoeLanguage.both: ['Noted 💜', 'Got it, tanda ko na 💜'],
    },
    ZoeSituation.planSaved: {
      ZoeLanguage.english: [
        "Got it — I'll bring it up {when} when you open the chat. 😊",
        "Noted! I'll mention it again {when} when we chat. 😊",
      ],
      ZoeLanguage.tagalog: [
        'Sige, tatandaan ko — ipapaalala ko {when} pagbukas mo ng chat. 😊',
        'Noted! Babanggitin ko ulit {when} kapag nag-chat ka. 😊',
      ],
      ZoeLanguage.both: [
        'Got it — ipapaalala ko {when} pagbukas mo ng chat. 😊',
        'Noted! Babanggitin ko ulit {when} pag nag-chat tayo. 😊',
      ],
    },
    ZoeSituation.planUndo: {
      ZoeLanguage.english: ["Okay, I'll forget that one. 👍"],
      ZoeLanguage.tagalog: ["Sige, kakalimutan ko na 'yan. 👍"],
      ZoeLanguage.both: ["Okay, kakalimutan ko na 'yan. 👍"],
    },
    ZoeSituation.planNudgeToday: {
      ZoeLanguage.english: [
        'Hey, {ago} you said: “{plan}”. Still on for today? 😊',
        'Quick one — {ago} you mentioned: “{plan}”. Is it happening today? 😊',
      ],
      ZoeLanguage.tagalog: [
        'Uy, {ago} sabi mo: “{plan}”. Tuloy ba ngayong araw? 😊',
        'Paalala lang — {ago} nabanggit mo: “{plan}”. Tuloy ba? 😊',
      ],
      ZoeLanguage.both: [
        'Uy, {ago} sabi mo: “{plan}”. Tuloy ba today? 😊',
        'Quick reminder — {ago} nabanggit mo: “{plan}”. Tuloy ba? 😊',
      ],
    },
    ZoeSituation.planNudgeLate: {
      ZoeLanguage.english: ['Yesterday you planned: “{plan}”. Did it happen? 😊'],
      ZoeLanguage.tagalog: ['Kahapon sana: “{plan}”. Natuloy ba? 😊'],
      ZoeLanguage.both: ['Kahapon sana: “{plan}”. Natuloy ba? 😊'],
    },
    ZoeSituation.planNudgeAgain: {
      ZoeLanguage.english: ['Just checking back: “{plan}” — still on? 😊'],
      ZoeLanguage.tagalog: ['Balik lang ako: “{plan}” — tuloy pa ba? 😊'],
      ZoeLanguage.both: ['Balik lang ako: “{plan}” — tuloy pa ba? 😊'],
    },
    ZoeSituation.planMore: {
      ZoeLanguage.english: [
        'You have {count} more plans today — just ask “what are my plans today?”',
      ],
      ZoeLanguage.tagalog: [
        'May {count} pang balak ka ngayong araw — itanong mo lang: “ano plano ko ngayon?”',
      ],
      ZoeLanguage.both: [
        'May {count} pang plans ka today — itanong mo lang: “ano plano ko today?”',
      ],
    },
    ZoeSituation.planYes: {
      ZoeLanguage.english: ['Nice! 🙌', 'Love that — you got this! 💪'],
      ZoeLanguage.tagalog: ['Ayos! 🙌', 'Galing! Kaya mo yan 💪'],
      ZoeLanguage.both: ['Nice! 🙌', 'Galing! You got this 💪'],
    },
    ZoeSituation.planLater: {
      ZoeLanguage.english: ["Okay, I'll check back later. 👍"],
      ZoeLanguage.tagalog: ['Sige, babalikan kita mamaya. 👍'],
      ZoeLanguage.both: ['Okay, babalikan kita mamaya. 👍'],
    },
    ZoeSituation.planNo: {
      ZoeLanguage.english: ["No worries, I'll drop it. 👍"],
      ZoeLanguage.tagalog: ["Okay lang, tatanggalin ko na 'yan. 👍"],
      ZoeLanguage.both: ["No worries, tatanggalin ko na 'yan. 👍"],
    },
  };

  // ───────────────────── Mga linya ayon sa mood ni Zoe ─────────────────────
  // Kapag wala rito ang (situation, mood), ang karaniwang linya sa [_lines]
  // ang ginagamit. Ang "focused" ay walang sariling linya (maikling status lang).
  // Rules: walang paninisi, walang guilt sa streak, walang "ako lang ang kaibigan mo".
  static const _moodLines =
      <ZoeSituation, Map<MoodState, Map<ZoeLanguage, List<String>>>>{
    ZoeSituation.greeting: {
      MoodState.gentle: {
        ZoeLanguage.english: [
          "Hi. I'm here — what do you need?",
          'Hey. Take your time — what can I help with?',
        ],
        ZoeLanguage.tagalog: [
          'Hi. Nandito lang ako — ano ang kailangan mo?',
          'Kumusta. Dahan-dahan lang — ano ang maitutulong ko?',
        ],
        ZoeLanguage.both: [
          "Hi. Nandito lang ako — ano'ng kailangan mo?",
          'Hey. Take your time — ano maitutulong ko?',
        ],
      },
      MoodState.happy: {
        ZoeLanguage.english: ["Hi! Your day's going well. What's next?"],
        ZoeLanguage.tagalog: ['Hi! Maganda ang takbo ng araw mo. Ano ang susunod?'],
        ZoeLanguage.both: ["Hi! Ang ganda ng flow ng araw mo. Ano'ng next?"],
      },
      MoodState.proud: {
        ZoeLanguage.english: ["Hi! You're on a roll today. What's next?"],
        ZoeLanguage.tagalog: ['Hi! Ang galing mo ngayong araw. Ano ang susunod?'],
        ZoeLanguage.both: ["Hi! Ang galing mo today. Ano'ng next?"],
      },
      MoodState.sleepy: {
        ZoeLanguage.english: ["Hi. It's late — want me to set something for tomorrow?"],
        ZoeLanguage.tagalog: ['Hi. Gabi na — may gusto ka bang ipaalala ko bukas?'],
        ZoeLanguage.both: ['Hi. Late na — may gusto ka bang i-remind ko bukas?'],
      },
      MoodState.sorry: {
        ZoeLanguage.english: ["Hi. Sorry about earlier — I'm ready now. What do you need?"],
        ZoeLanguage.tagalog: ['Hi. Pasensya kanina — ayos na ako. Ano ang kailangan mo?'],
        ZoeLanguage.both: ["Hi. Sorry kanina — okay na ako. Ano'ng kailangan mo?"],
      },
    },
    ZoeSituation.thanks: {
      MoodState.gentle: {
        ZoeLanguage.english: ['Anytime. Take care of yourself.'],
        ZoeLanguage.tagalog: ['Walang anuman. Ingatan mo ang sarili mo.'],
        ZoeLanguage.both: ['Anytime. Take care ka, ha.'],
      },
    },
    ZoeSituation.todayList: {
      MoodState.gentle: {
        ZoeLanguage.english: ["Today you have: {items}. One at a time — you've got this."],
        ZoeLanguage.tagalog: ["Ngayong araw: {items}. Isa-isa lang, kaya mo 'yan."],
        ZoeLanguage.both: ["Today meron kang: {items}. Isa-isa lang, kaya mo 'yan."],
      },
      MoodState.proud: {
        ZoeLanguage.english: ["Today you have: {items}. You're doing great so far."],
        ZoeLanguage.tagalog: ['Ngayong araw: {items}. Ang ganda ng takbo mo.'],
        ZoeLanguage.both: ['Today meron kang: {items}. Ang galing mo so far.'],
      },
    },
    ZoeSituation.todayFree: {
      MoodState.gentle: {
        ZoeLanguage.english: ['Nothing scheduled today. A good day to go easy on yourself.'],
        ZoeLanguage.tagalog: ['Wala kang naka-schedule ngayon. Pwede kang magdahan-dahan.'],
        ZoeLanguage.both: ['Wala kang naka-schedule today. Okay lang mag-slow down.'],
      },
      MoodState.sleepy: {
        ZoeLanguage.english: ['Nothing scheduled today. Rest well tonight.'],
        ZoeLanguage.tagalog: ['Wala kang naka-schedule ngayon. Magpahinga ka nang maayos ngayong gabi.'],
        ZoeLanguage.both: ['Wala kang naka-schedule today. Rest well tonight.'],
      },
    },
    ZoeSituation.missedList: {
      MoodState.gentle: {
        ZoeLanguage.english: ["You missed: {items}. That's okay — we can pick them up one at a time."],
        ZoeLanguage.tagalog: ['Na-miss mo: {items}. Okay lang — isa-isahin natin.'],
        ZoeLanguage.both: ['Na-miss mo: {items}. Okay lang — isa-isahin natin.'],
      },
    },
    ZoeSituation.missedNone: {
      MoodState.proud: {
        ZoeLanguage.english: ["You didn't miss anything. Proud of you!"],
        ZoeLanguage.tagalog: ["Wala kang na-miss. Proud ako sa'yo!"],
        ZoeLanguage.both: ["Wala kang na-miss. Proud ako sa'yo!"],
      },
    },
  };
}