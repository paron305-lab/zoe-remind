import 'package:zoe_remind/ai/hope/follow_up_rules.dart';
import 'package:zoe_remind/ai/hope/hope_line.dart';
import 'package:zoe_remind/ai/parser/intent_rules.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_profile.dart';

/// ZoeHope H5d — ang 20 sitwasyon ng Mood matrix (zoe_hope.db, section "mood").
///
/// [slot] = slot sa db · [tones] = mga tono na may linya (ang una ang default
/// kapag iba ang basa) · [moods] = mga mood ni Zoe na may linya (ang una ang
/// gagamitin kapag wala ang mood niya ngayon). Kapareho ng MOOD_SITUATIONS at
/// MOOD_MOODS ng tool/hope/check_hope.py — may test na nagbabantay.
enum MoodSituation {
  ventGeneral('vent_general', [UserTone.stressed, UserTone.tired, UserTone.sad, UserTone.upset]),
  masking('masking', [UserTone.neutral, UserTone.tired, UserTone.sad], talk: MoodTalk.none),
  mixed('mixed', [UserTone.happy, UserTone.tired, UserTone.worried]),
  unwell('unwell', [UserTone.neutral, UserTone.tired, UserTone.worried], scriptOnly: true),
  bored('bored', [UserTone.neutral, UserTone.tired, UserTone.sad], talk: MoodTalk.light),
  excited('excited', [UserTone.happy, UserTone.neutral], talk: MoodTalk.light),
  nervous('nervous', [UserTone.worried, UserTone.stressed]),
  selfBlame('self_blame', [UserTone.neutral, UserTone.sad, UserTone.upset], scriptOnly: true),
  missingSomeone('missing_someone', [UserTone.sad, UserTone.neutral]),
  grateful('grateful', [UserTone.happy, UserTone.neutral], talk: MoodTalk.light),
  calm('calm', [UserTone.neutral, UserTone.happy], talk: MoodTalk.light),
  downStreak('down_streak',
      [UserTone.sad, UserTone.tired, UserTone.stressed, UserTone.upset, UserTone.worried]),
  backAfterGone(
      'back_after_gone',
      [
        UserTone.neutral, UserTone.happy, UserTone.tired, UserTone.stressed, UserTone.sad,
        UserTone.upset, UserTone.worried,
      ],
      moods: [MoodState.content, MoodState.happy, MoodState.sleepy, MoodState.gentle]),
  lateNight('late_night',
      [UserTone.tired, UserTone.stressed, UserTone.sad, UserTone.upset, UserTone.worried],
      moods: [MoodState.sleepy, MoodState.gentle, MoodState.happy, MoodState.proud]),
  afterZoeMistake('after_zoe_mistake',
      [UserTone.upset, UserTone.stressed, UserTone.sad, UserTone.worried],
      moods: [MoodState.sorry], scriptOnly: true),
  doneButTired('done_but_tired', [UserTone.tired, UserTone.stressed, UserTone.sad]),
  overduePile(
      'overdue_pile',
      [
        UserTone.neutral, UserTone.happy, UserTone.tired, UserTone.stressed, UserTone.sad,
        UserTone.upset, UserTone.worried,
      ],
      moods: [MoodState.gentle, MoodState.content, MoodState.sleepy]),
  morningLow('morning_low',
      [UserTone.tired, UserTone.stressed, UserTone.sad, UserTone.upset, UserTone.worried],
      moods: [MoodState.content, MoodState.happy, MoodState.proud, MoodState.gentle]),
  shortSigh('short_sigh', [UserTone.neutral, UserTone.tired, UserTone.stressed, UserTone.upset]),
  crying('crying', [UserTone.sad, UserTone.tired, UserTone.stressed, UserTone.upset], scriptOnly: true);

  const MoodSituation(
    this.slot,
    this.tones, {
    this.moods = allMoods,
    this.talk = MoodTalk.open,
    this.scriptOnly = false,
  });

  static const allMoods = [
    MoodState.content, MoodState.happy, MoodState.proud, MoodState.sleepy, MoodState.gentle, MoodState.sorry,
  ];

  final String slot;
  final List<UserTone> tones;
  final List<MoodState> moods;

  /// Ano ang gagawin sa SUSUNOD na mensahe.
  final MoodTalk talk;

  /// Hindi dadaan kay Qwen kahit Plus (kalusugan, pag-iyak, paninisi sa
  /// sarili, pagkakamali ni Zoe).
  final bool scriptOnly;

  /// Galing sa oras / history / mood ni Zoe (hindi sa salita) — isang beses
  /// lang bawat araw bawat isa, para hindi paulit-ulit.
  bool get isEvent =>
      this == backAfterGone ||
      this == lateNight ||
      this == afterZoeMistake ||
      this == overduePile ||
      this == morningLow;

  /// Pangkalahatang bigat ng araw: kapag may naka-save na "payo" / "pampagaan"
  /// ang user, isusunod iyon ni Zoe.
  bool get isGeneral =>
      this == ventGeneral || this == downStreak || this == overduePile || this == morningLow;

  /// Kapag 3+ araw nang mabigat ang linggo, ang down_streak ang mauuna sa mga ito.
  bool get yieldsToStreak => isGeneral || this == lateNight || this == nervous;

  static MoodSituation? fromSlot(String? slot) {
    for (final s in values) {
      if (s.slot == slot) return s;
    }
    return null;
  }
}

/// Pagkatapos ng linya ng Mood matrix.
enum MoodTalk {
  /// Nakikinig pa si Zoe (HopeFlow na may topic na "any": more / what_if / …).
  open,

  /// Magaan (bored, excited…): isang sagot pa kung magkukuwento, tapos na.
  light,

  /// Wala (masking: igalang ang "okay lang ako").
  none,
}

/// Ang alam ni Zoe sa sandaling ito (walang database dito — ang brain ang
/// nagbibigay).
class MoodContext {
  const MoodContext({
    required this.now,
    this.tone = UserTone.neutral,
    this.mood = MoodState.content,
    this.reason = '',
    this.gapDays = 0,
    this.weekDown = false,
    this.recentDown = false,
    this.feeling = false,
    this.greeting = false,
    this.allow,
  });

  final DateTime now;

  /// Tono ng mensahe (ChatRouter.toneOf).
  final UserTone tone;

  /// Mood ni Zoe BAGO ang mensaheng ito (hindi ang gentle na dulot nito).
  final MoodState mood;

  /// Bakit iyon ang mood niya (ZoeMood.reason: 'overdue:3', 'all_done'…).
  final String reason;

  /// Ilang araw mula sa huling mensahe ng user (0 = kamakailan / hindi alam).
  final int gapDays;

  /// MoodLog: 3+ araw nang mabigat ngayong linggo (isang beses bawat araw).
  final bool weekDown;

  /// May mabigat na pinag-usapan ngayon-ngayon (para sa masking).
  final bool recentDown;

  /// IntentRules.isFeeling ("nahihirapan ako") kahit neutral ang tono.
  final bool feeling;

  /// Bati lang ("hi zoe") — para sa back_after_gone.
  final bool greeting;

  /// Pwede pa ba ang event na ito ngayon? (Isang beses bawat araw.) null = oo.
  final bool Function(MoodSituation s)? allow;

  bool can(MoodSituation s) => allow?.call(s) ?? true;

  MoodContext withWeek(bool down) => MoodContext(
        now: now,
        tone: tone,
        mood: mood,
        reason: reason,
        gapDays: gapDays,
        weekDown: down,
        recentDown: recentDown,
        feeling: feeling,
        greeting: greeting,
        allow: allow,
      );
}

/// Ang napili: sitwasyon × mood ni Zoe × tono ng user — laging may linya sa db.
class MoodPick {
  const MoodPick(this.situation, this.mood, this.tone);

  final MoodSituation situation;
  final MoodState mood;
  final UserTone tone;

  HopeQuery query({required ZoeLanguage lang, required CompanionProfile profile, bool remember = true}) =>
      HopeQuery(
        section: 'mood',
        slot: situation.slot,
        lang: lang,
        style: profile.style,
        mood: mood,
        tone: tone,
        name: profile.nickname,
        humor: HopeQuery.humorFor(tone),
        remember: remember,
      );

  @override
  String toString() => '${situation.slot}/${mood.name}/${tone.name}';
}

/// ZoeHope H5d — pumipili ng sitwasyon kapag may nararamdaman ang user pero
/// walang topic na sinimulan ng HopeFlow. PURE.
///
/// Pagkakasunod ([pick]):
///   1. salita: reklamo kay Zoe (after_zoe_mistake), crying, unwell, missing_someone, self_blame
///   2. sorry si Zoe + inis / stressed / malungkot / kabado → after_zoe_mistake
///   3. salita: done_but_tired, mixed
///   4. 3+ araw na walang chat → back_after_gone
///   5. may natapos (mood ni Zoe) + pagod / stressed / malungkot → done_but_tired
///   6. short_sigh · down_streak · overdue_pile · late_night (0–4:59) · morning_low (5–11:59)
///   7. masking (kapag may mabigat na pinag-usapan), magagaan na salita
///   8. kabado → nervous · iba pang mabigat → vent_general
///   9. wala → null (dating daan)
///
/// Ang mood ni Zoe ay nagpapalit lang ng salita, hindi ng ginagawa.
/// Nauuna pa rin ang CrisisGuard at HarmGuard sa lahat ng ito.
class MoodMatrix {
  MoodMatrix._();

  /// Ilang araw na walang chat bago ang back_after_gone.
  static const goneDays = 3;

  // ───────────────────────── Salita → sitwasyon ─────────────────────────
  // Lahat ay sa [FollowUpRules.clean] (hindi → di, 'yon → yun, walang bantas).

  static const _other = r"(?:(?:my|ang|yung|si|ni|ng|sina|kay) (?:\w+ ){0,2}?)?"
      r"(?:sister|brother|kapatid|ate|kuya|friend|kaibigan|anak|mom|dad|mother|father|nanay|tatay|mama|papa|lola|lolo|baby"
      r"|son|daughter|wife|husband|asawa|classmate|boss|pinsan|tita|tito|pamangkin)";
  static final _aboutOther = RegExp(r"\b"
        '$_other'
        r"\b");
  static final _they = RegExp(r"\b(?:she|he|they|siya|sila|niya|nila|her|his)\b");
  static final _me = RegExp(r"\b(?:i|i'm|i've|im|my|me|myself|ako|akong|ko|kong|akin|sakin)\b");
  static final _meSubject = RegExp(r"\b(?:i|i'm|i've|im|ako|akong)\b");

  static final _crying = RegExp(
    r"\b(?:umiiyak|naiiyak|maiiyak|maiyak|naiyak|napaiyak|umiyak|iyak|pag-?iyak|kakaiyak|luha|crying|cried|cry|mag-?cry|kaka-?cry|sobbing"
    r"|in tears|tears|teary|broke down|nag-?breakdown)\b",
  );
  static final _happyTears = RegExp(
    r"\b(?:tuwa|saya|joy|joyful|happy|kakatawa|tawa|laughing|laugh|proud|kilig)\b|\biyak-?tawa\b|\bfar cry\b|\bcry for help\b",
  );

  static const _body = r"(?:ulo|katawan|tiyan|likod|lalamunan|dibdib|ngipin|tuhod|paa|kamay|mata|head|body|stomach|tummy|throat|back|chest|tooth|teeth|neck|leg)";
  static final _unwell = RegExp(
    r"\b(?:may sakit|may lagnat|may sipon|may ubo|may trangkaso) (?:ako|yata|na ako|nga ako|pa ako)\b|\bsakit ako\b"
    r"|\b(?:nilalagnat|sinisipon|inuubo|nahihilo|nahilo|nasusuka|nasuka|nanghihina|trangkaso|magkakasakit|magkaka-?flu|magkakaflu|unwell|nauseous"
    r"|dizzy|under the weather|fever|the flu|a cold|migraine)\b"
    r"|\b(?:feel|feeling|i'm|getting|am|been|so) (?:so |really |a bit |very )?sick\b(?! of)|\bsick (?:na )?ako\b|\bsick yata\b|\bi feel (?:awful|weak|terrible)\b"
    r"|\bnot feeling (?:well|good)\b|\b(?:ang )?(?:sama|masama|bigat|di maganda|weak) (?:ng |ang )?(?:pakiramdam|katawan) ko\b"
    r"|\b(?:ang )?(?:sakit|sumasakit|masakit|kirot|kumikirot) (?:na |talaga )?(?:ng |ang |yung |nang )?"
        '$_body'
        r" ko\b|\bmy "
        '$_body'
        r" (?:hurts?|aches?|is killing me|is aching)\b|\bmy body aches\b",
  );

  static final _missing = RegExp(
    r"\b(?:i )?(?:really |so |already |just )?miss (?:my|him|her|them|home|how|being|the old|everyone|us|lola|lolo|mama|papa)\b"
    r"|\b(?<!na-)(?:miss|nami-?miss|namimiss|nakaka-?miss)(?: na)?(?: miss)?(?: na)? ?(?:ko|talaga)(?: na)?(?: talaga)?(?: na)? (?:si|sina|ang|yung|mga|siya|sila|family|bestfriend|best friend|barkada|friends?|pamilya|bahay)\b"
    r"|\bnakaka-?miss (?:si|ang|yung|sila|siya)\b|\bna-?miss ko (?:si|sina|siya|sila)\b"
    r"|\bhomesick\b|\bnangungulila\b|\bsana (?:nandito|andito|nandiyan) (?:siya|sila|si)\b|\b(?:i )?wish (?:they|he|she|you all) (?:were|was) here\b"
    r"|\b(?:lagi|palagi) ko siyang? (?:naiisip|nasa isip)\b|\bkeep thinking about (?:him|her|them)\b|\bhinahanap ko (?:siya|sila)\b"
    r"|\btagal (?:ko )?(?:na )?(?:silang|siyang|naming|natin) di (?:na )?(?:nakikita|nagkikita)\b|\bhaven'?t seen (?:him|her|them)\b"
    r"|\biba (?:pa rin )?(?:pag|kapag) (?:wala|nandito) (?:siya|sila)\b|\bnot the same without\b",
  );
  static final _notMissing = RegExp(r"\bmiss (?:you|kita|universe|world|earth)\b|\bzoe\b.*\bmiss\b");

  static final _blame = RegExp(
    r"\b(?:ang|napaka) ?-?(?:tanga|bobo|engot|stupid|careless|palpak|gago|gaga|shunga|hina)(?:-\w+)* ko\b"
    r"|\bi'?m (?:so |such an? |an? |really |the |always )*(?:stupid|idiot|dumb|careless|worst|failure|useless|loser)\b"
    r"|\b(?:it'?s )?(?:all )?my fault\b|\bkasalanan ko\b|\bako (?:kasi |naman |talaga |lagi |nga )*(?:ang |yung )?(?:may )?(?:kasalanan|mali|sala)\b"
    r"|\bblame myself\b|\bsinisisi ko (?:ang )?sarili\b|\bi (?:always |keep |just )*(?:mess(?:ed|ing)? (?:everything |it |things )?up|ruin(?:ed|ing)? \w+)\b"
    r"|\bmessed everything up\b|\b(?:palpak|sablay) (?:na naman |talaga |na )*ako\b|\blagi (?:na lang )?akong (?:palpak|sablay|mali|nagme-?mess up|nagkakamali)\b"
    r"|\bcan'?t do anything right\b|\bwala akong nagawang tama\b|\bshould have known better\b|\bhate (?:that i|ko na nagawa|myself)\b"
    r"|\b(?:naiinis|galit|inis) (?:na )?ako sa sarili ko\b|\bbakit (?:ba )?ako ganito\b|\bwhy am i like this\b|\bmaking the same mistake\b"
    r"|\bpaulit-?ulit ang mali ko\b",
  );

  static const _tiredWords = r"pagod|napagod|ubos|drained|tired|exhausted|lantang gulay|hapo|hapong-?hapo|lowbatt?|lobat|no energy|walang energy"
      r"|wala nang (?:lakas|energy)|walang lakas|energy left|wiped out|burned out|burnt out|dead|puyat";
  static const _sadWords = r"sad|malungkot|lungkot|empty|walang laman|di (?:ako )?(?:masaya|happy)|not happy|parang may kulang|should be happy|stressed|naiiyak";

  static final _win = RegExp(
    r"\b(?:natapos|nakaraos|nakapasa|pumasa|nagawa ko|umabot (?:ako )?sa deadline|finally done|all done|i did it|i(?:'ve)? (?:finally )?finished"
    r"|finished|i passed|it'?s over|we made it|got it done|survived|done with|done na|done but|finally finished|i should be happy it'?s done)\b"
    r"|\btapos (?:na|ko na|lahat)\b|\btapos na lahat\b",
  );
  static final _winBut = RegExp(
    r"\b(?:"
        '$_tiredWords'
        r"|"
        '$_sadWords'
        r"|barely|halos di|matulog|mag-?sleep|sleep|now what|ano na ngayon)\b",
  );

  static final _mixed = RegExp(
    r"\b(?:masaya|happy|excited|proud|natutuwa|good day|glad|gusto ko|saya|okay naman)\b(?: \S+){0,4} (?:pero|but|na|kaso|and|at|yet|tsaka)\b"
    r"(?: \S+){0,4} ?\b(?:pagod|tired|exhausted|drained|kinakabahan|kabado|kaba|nervous|scared|takot|natatakot|sad|malungkot|lungkot|kulang"
    r"|weird|ubos|naiiyak|worried|anxious|isn'?t|stressed)\b"
    r"|\b(?:pagod|tired|kinakabahan|malungkot|scared|takot)\b(?: \S+){0,3} (?:pero|but) (?:\S+ ){0,2}(?:masaya|happy|excited|proud)\b"
    r"|\bbittersweet\b|\bmixed (?:feelings|emotions)\b|\bhalo-?halo (?:ang |yung )?(?:nararamdaman|feelings|emotions)\b"
    r"|\btwo (?:things|feelings) at once\b|\bdi ko alam kung masaya\b|\bhappy or sad\b|\b(?:happy|masaya) (?:at|and|na) (?:sad|malungkot)\b"
    r"|\bmagaan na mabigat\b|\bsabay ang (?:tuwa|saya|takot)\b|\bmay halong (?:takot|kaba|lungkot)\b|\bpart of me\b",
  );

  static final _sigh = RegExp(
    r"^(?:(?:deep |big |malalim na )?(?:sighh?|buntong-?hininga)|napa(?:buntong-?hininga|-?sigh)(?: na lang)?(?: ako)?"
    r"|h+a+y+s?|ha+|hays?t?|haist|haiz|hay+ (?:naku|nako|nalang|buhay|life|grabe|grabe naman|ewan)|naku|nako"
    r"|ugh+(?: talaga)?|arg+h*(?: kainis)?|oof(?: grabe)?|meh|blah|phew|hmm*|hmm* ewan|hmp+|grr*|ewan(?: ko)?(?: ba)?"
    r"|whatever(?: na lang)?|bahala na)$",
  );
  static final _sighEmoji = RegExp(r"^(?:😩|😮‍💨|😔|😞|😫|🥱|😣|😖|\s)+$", unicode: true);

  static final _streak = RegExp(
    r"\b(?:buong|whole|all) (?:linggo|week)\b(?! (?:ang|natin|vacation))|\bilang (?:araw|days|linggo|weeks) na (?:ako|akong)\b|\bfor (?:days|weeks)\b"
    r"|\b(?:another bad day|bad day na naman|pangit na naman)\b|\bstill not (?:okay|ok)\b|\bdi pa rin (?:ako )?(?:okay|ok|gumagaan)\b"
    r"|\b(?:tired again|pagod na naman|drained na naman)\b|\bevery ?day (?:feels heavy|na lang ang heavy)\b|\baraw-?araw (?:na lang )?mabigat\b"
    r"|\b(?:gaya|like) kahapon\b|\bsame as yesterday\b|\bthis week has been (?:hard|rough|heavy)\b|\b(?:hirap|tough|bigat|heavy) ng (?:linggong|week na|linggo) (?:to|na to)\b"
    r"|\b(?:kailan|when) (?:to |this )(?:matatapos|mag-?e-?end|ends|will end)\b|\bnot getting better\b"
    r"|\bwalang (?:pahinga|break) (?:itong |this )?(?:linggo|week)\b|\bcan'?t catch a break\b",
  );
  static final _streakHeavy = RegExp(
    r"\b(?:ganito|down|malungkot|stressed|pagod|tired|sad|drained|heavy|mabigat|okay|ok|bad|pangit|hard|tough|hirap|rough|bigat|like this|break|pahinga"
    r"|gumagaan|better|matatapos|mag-?e-?end|ends?|end|worried|anxious|inis)\b",
  );

  static final _night = RegExp(
    r"\b(?:can'?t|cannot|couldn'?t|di|di ako|hirap|hirap ako) (?:maka-?)?(?:sleep|makatulog|fall asleep)\b|\bdi ako maka-?(?:tulog|sleep)\b|\b(?:still awake|wide awake)\b"
    r"|\bgising pa(?: rin)? ako\b|\b(?:dilat na dilat|overthinking)\b|\bmy mind won'?t (?:shut up|stop)\b|\bayaw (?:tumigil|mag-?stop) ng (?:isip|utak) ko\b"
    r"|\b(?:staring at the (?:dark|ceiling)|nakatitig (?:lang )?ako sa (?:dilim|ceiling|kisame))\b|\b(?:haba ng (?:gabi|night)|night feels long)\b"
    r"|\b(?:everyone'?s asleep|tulog na (?:sila )?lahat)\b|\b(?:nagising ako|i woke up)\b.*\b(?:[1-4] ?am|alas (?:una|dos|tres|kwatro))\b|\bnights? (?:are|is) the hardest\b"
    r"|\b(?:pinakamahirap|pinaka-?hard) (?:talaga )?ang (?:gabi|nights?)\b|\btossing and turning\b|\bpaikot-?ikot (?:lang )?ako\b"
    r"|\b(?:bumabalik lahat|it all comes back)\b|\bdami kong iniisip\b",
  );
  static final _morning = RegExp(
    r"\b(?:don'?t want to get up|can'?t get (?:out of bed|up)|ayoko pang? bumangon|ayaw ko pang? (?:bumangon|mag-?get up)|di ako maka-?(?:bangon|get up))\b"
    r"|\b(?:just woke up|kagigising|kakagising|gumising ako|gumising akong|nagising akong|i woke up|woke up)\b|\bpag-?gising\b"
    r"|\bthis morning is\b|\bmornings? are\b|\bang (?:hirap|bigat|tough|heavy|pangit) ng (?:mga )?(?:umaga|mornings?|simula ng araw)\b"
    r"|\bbad start\b|\bwrong side of the bed\b|\bmali yata ang gising\b|\b(?:umaga|morning) pa lang\b|\bpangit ang simula\b"
    r"|\b(?:walang lakas|walang energy|no energy) (?:ngayong umaga|this morning)\b|\balready want this day to be over\b",
  );
  static final _back = RegExp(
    r"\b(?:i'?m back|back na (?:ulit )?ako|nandito na (?:ulit )?ako|hi (?:ulit|again)|kumusta ulit|long time no (?:chat|see)|it'?s been a while"
    r"|ang tagal na|tagal nating? di nag-?usap|nawala ako|i disappeared|nag-?disappear|sorry i was gone|naging (?:abala|busy) ako|i'?ve been busy"
    r"|may (?:oras|time) na ako|i finally have time|haven'?t opened (?:this|you)|di nabuksan|di na-?open|remember (?:me|mo pa ako)|naaalala mo pa"
    r"|kaka(?:uwi|balik) ko lang|just came back)\b",
  );
  static final _overdue = RegExp(
    r"\b(?:overdue na (?:lahat|silang lahat)|everything is overdue|lampas na (?:lahat )?sa petsa|i'?m so behind|behind na ako|ang dami ko nang naiwan"
    r"|too many late tasks|daming (?:huling gawain|late na tasks)|di ako maka-?(?:habol|catch up)|can'?t catch up|(?:gulo|messy) ng (?:listahan|list) ko"
    r"|my list is a mess|keep moving the dates?|(?:nililipat|mino-?move) (?:ko )?ang (?:petsa|date)|open my list|buksan ang listahan|i-?open ang list"
    r"|(?:list|listahan)(?: ko)? keeps growing|humahaba (?:lang )?ang list(?:ahan)?|gave up on my list|(?:sinukuan|ni-?give up) ko na ang list(?:ahan)?)\b",
  );

  /// Reklamo kay Zoe / sa app. Mahigpit: kailangang malinaw na siya ang may mali.
  static final _complaint = RegExp(
    r"^(?:that'?s|this is|you'?re|that is) (?:so )?wrong$|^(?:mali|wrong) (?:naman )?(?:yan|yun|to|ka|ka naman)(?: zoe| naman| eh)?$|^that'?s not what i said\b"
    r"|\byou (?:didn'?t|did not|forgot to|never) remind(?:ed)? me\b|\bdi mo (?:naman )?ako (?:pinaalalahanan|ni-?remind|na-?remind|ginising|naalala)\b"
    r"|\b(?:my |the |yung |ang )?(?:alarm|reminder)(?: ko)? (?:didn'?t|did not|never) (?:go off|ring|went off|work)\b"
    r"|\bdi (?:naman )?(?:tumunog|nag-?ring|nag-?alarm|gumana) (?:ang |yung )?(?:alarm|reminder|paalala)\b"
    r"|\byou keep getting it wrong\b|\blagi kang? (?:na lang )?(?:mali|nagkakamali)\b|\bbecause of you\b|\bdahil sa'?yo\b"
    r"|\byou'?re not listening\b|\bdi ka (?:naman )?nakikinig\b|\byou saved the wrong\b|\bwrong (?:time|day|date) (?:ang |yung )?(?:na-?save|nilagay)\b"
    r"|\bmali (?:ang|yung) (?:oras|araw|petsa|time|date) na (?:nilagay|na-?save|ni-?set) mo\b|\bdi (?:naman )?yan ang sinabi ko\b"
    r"|\bi trusted you\b|\b(?:umasa|nag-?trust|nagtiwala) ako sa'?yo\b|\b(?:annoying|nakakainis|pangit) (?:ng |tong |ang )?(?:app|app na to)\b|\bthis app is (?:annoying|useless|broken|bad)\b",
  );

  static final _masking = RegExp(
    r"^(?:no |nah |wala |ah |hmm* |eh )*(?:i'?m (?:fine|okay|ok|alright|good)(?: lang| really| i guess| na okay| promise)*"
    r"|(?:okay|ok|ayos|oks|fine|keri) lang(?: naman| talaga)*(?: ako)?(?: naman| promise| talaga)*|okay na okay ako"
    r"|wala (?:to|yun|lang|naman)(?: (?:to|lang|naman|talaga|po|ganito lang talaga|okay lang ako))*|it'?s (?:nothing|fine|okay)(?: naman| whatever| really)*|never mind(?: na lang)?|forget (?:i said anything|it)"
    r"|don'?t (?:worry about it|mind me)(?: na lang)?|i'?ll be (?:fine|okay|ok)|no big (?:thing|deal)|(?:i'?m )?just being dramatic|drama ko lang(?: to)?"
    r"|ang arte ko lang|(?:just )?ignore (?:that|mo)(?: na lang)?|hayaan mo na|kalimutan mo na(?: \S+){0,3}|(?:wag|huwag) mo na(?: lang)? (?:pansinin|isipin)"
    r"|kaya ko naman|pagod lang siguro|wala pagod lang siguro)(?: zoe| i'?m fine| pagod lang siguro|(?: \S+)? (?:wag|huwag) mo na(?: lang)? isipin)*$",
  );

  static final _bored = RegExp(
    r"\b(?:i'?m (?:so |really )?bored|bored (?:ako|na|sa|out)|(?:super|so|bored na) bored|nababagot|nakakabagot|naiinip|nakakainip|inip na)\b|^(?:so )?bored(?: right now)?$"
    r"|\bang boring\b|^boring$|\bboring (?:today|dito|ng araw)\b| boring$|\bwala akong (?:magawa|maisip gawin|ginagawa|plans?)\b|\bwalang (?:ganap|magawa)\b"
    r"|\bnothing (?:to do|going on|is fun)\b|\bnakatunganga\b|\bstaring at the ceiling\b|\b(?:tagal|slow) ng oras\b|\btime is moving so slow\b"
    r"|\bentertain (?:me|mo naman ako)\b|\bscrolling for hours\b|\bkanina pa ako (?:nag-?scroll|nakahiga)\b|\bpuro cellphone lang\b|\bday is so dull\b"
    r"|\bwhat to do with myself\b|\bano bang (?:pwedeng|magandang) gawin\b",
  );
  static final _boringThing = RegExp(
      r"\b(?:movie|film|class|klase|book|libro|palabas|show|series|game|laro|meeting|lecture|teacher|he|she|it|they) (?:was|is|were|ay)\b");

  static final _excited = RegExp(
    r"\b(?:excited|can'?t wait|na-?e-?excite|nasasabik|sabik|hyped?|pumped|thrilled|stoked)\b|\bdi na ako (?:makapaghintay|makapag-?(?:hintay|antay|intay))\b"
    r"|\bguess what\b|\bhulaan mo\b|\bcounting (?:down )?the days\b|\bbinibilang ko na ang\b|\bkinikilig ako\b|\b(?:may )?(?:good news|magandang balita) ako\b|\bmay magandang? akong balita\b"
    r"|\bfinally (?:happening|matutuloy)\b|\bmatutuloy na\b|^malapit na$|\bmatagal ko na(?:ng)? (?:tong )?hinihintay\b|\bwaiting for this\b|\bgoing to be (?:so )?fun\b"
    r"|\bdi ako mapakali sa tuwa\b|\bcan'?t sit still\b|\b(?:ang |sobrang )?saya(?:-?saya)? ko\b|\bang saya\b|\bmasaya ako\b|\bi'?m (?:so |really |very )?happy\b",
  );

  static final _notExcited = RegExp(
      r"\b(?:don'?t|can'?t get|cannot get|not|never|di|wala)\b(?: \S+){0,3} (?:excited|masaya|happy)\b|\bsaya ng (?:buhay|life)\b");

  static final _nervous = RegExp(
    r"\b(?:kinakabahan|kabado|kabang-?kaba|kaba|nervous|na-?nervous|anxious|balisa|uneasy|on edge|tense)\b|\bdi (?:ako )?(?:mapakali|mapalagay|maka-?relax)\b"
    r"|\bcan'?t (?:calm down|relax)\b|\b(?:heart is racing|bilis ng (?:tibok|heartbeat))\b|\bnanginginig\b|\bshaking\b|\bbad feeling\b|\bsomething feels off\b"
    r"|\bbutterflies\b|\bthinking the worst\b|\bnanlalamig\b|\bdi (?:ako )?makahinga nang maluwag\b|\bstomach is in knots\b|\bmay mangyayaring (?:di|masama)\b"
    r"|\bnatatakot ako at di ko alam\b",
  );

  static final _grateful = RegExp(
    r"\b(?:thankful|grateful|blessed|blessings?|biyaya)\b|\bnagpapasalamat ako\b|\bipagpasalamat\b|\b(?:ang |sobrang )?swerte ko\b|\blucky to have\b"
    r"|\blife is good\b|\bang (?:ganda|good) ng (?:buhay|life)\b|\b(?:puno ang puso|heart is full|full ang heart)\b|\blittle things\b"
    r"|\bbuti na lang nandiyan\b|\bgood people around me\b|\bbait ng mga tao\b|\bmasaya ako sa buhay\b",
  );
  static final _glad = RegExp(r"^buti na lang\b");
  static final _toZoe = RegExp(r"\b(?:zoe|sayo|sa'yo|sa iyo|you|ikaw)\b");

  static final _calm = RegExp(
    r"\b(?:chill(?:ing)?|relax(?:ed|ing)?|relaks|kalma|kalmado|peaceful|panatag|kuntento|at peace)\b|\ball good\b|\btaking it easy\b|\b(?:quiet (?:day|lang|week)|tahimik lang)\b"
    r"|\bsakto lang\b|\bno drama\b|\bwalang problema\b|\b(?:normal|karaniwang|easy|ordinary) (?:day|araw)\b|\b(?:magaan|light) lang\b|\bdoing (?:fine|okay|good)\b"
    r"|\b(?:okay|ok|ayos|mabuti) (?:naman|lang naman)\b|\bpahinga-?pahinga\b|\bthings are calm\b|\bi'?m content\b|\bcontent naman\b|\bnothing much\b"
    r"|^(?:i'?m (?:fine|okay|ok|good|alright)|(?:okay|ayos|ok|fine|oks) lang(?: naman)?(?: ako)?|(?:okay|ok|ayos) na (?:ako|ko))$",
  );

  static final _vent = RegExp(
    r"\b(?:rough|bad|long|worst|tough|terrible|awful|horrible|hard) (?:day|week)\b|\b(?:day|week) (?:was|is|has been) (?:so |really |very )?(?:rough|bad|hard|heavy|long|terrible|awful|a lot)\b"
    r"|\btoday (?:was (?:so |really )?(?:rough|a lot|hard|bad|heavy|terrible|awful)|went downhill|(?:really )?sucked|sucks)\b|^ugh today$"
    r"|\b(?:need|want|gusto|kailangan)(?: ko)?(?: lang)?(?: to)?(?: just)? (?:vent|mag-?vent|mag-?rant|rant|maglabas|ilabas)\b|\boff my chest\b"
    r"|\bmapaglabasan\b|\bsama ng loob\b|\bgusto (?:lang )?akong ilabas\b|\bday needs to end\b"
    r"|\b(?:pangit|bigat|haba|hirap|sama|rough|heavy|tough|bad) ng (?:araw|day|week|linggo)\b|\bnot my day\b|\bdi ko araw\b|\bnothing went right\b"
    r"|\bwalang tama\b|\bwalang nangyaring maganda\b|\bpuro palpak ang araw\b|^what a day(?: grabe)?$|\bone of those days\b|\bmatapos na sana\b|\bsana matapos na tong\b"
    r"|\bang daming nangyari\b|\bdi maganda ang araw\b",
  );

  static bool _aboutSomeoneElse(String t) {
    if (_aboutOther.hasMatch(t) && !_me.hasMatch(t.replaceAll(_aboutOther, ' '))) return true;
    return _they.hasMatch(t) && !_me.hasMatch(t);
  }

  /// Sitwasyong malinaw sa SALITA mismo, o null. Hindi tinitingnan ang oras,
  /// mood ni Zoe, o kung kailan huling nag-chat.
  static MoodSituation? fromText(String text) {
    if (text.trim().isNotEmpty && _sighEmoji.hasMatch(text.trim())) return MoodSituation.shortSigh;
    final t = FollowUpRules.clean(text);
    if (t.isEmpty) return null;
    if (_sigh.hasMatch(t)) return MoodSituation.shortSigh;
    final question = text.contains('?');
    // "hindi tumunog ang alarm ko", "mali ang oras na nilagay mo" → kay Zoe ito.
    if (_complaint.hasMatch(t) && !question) return MoodSituation.afterZoeMistake;
    if (_aboutSomeoneElse(t) && !_missing.hasMatch(t) && !_glad.hasMatch(t)) return null;
    final mixed = _mixed.hasMatch(t) && !question;
    if (_crying.hasMatch(t) && !_happyTears.hasMatch(t) && !mixed && !question) {
      // "umiiyak yung kapatid ko" → hindi siya ang umiiyak.
      if (!_aboutOther.hasMatch(t) || _meSubject.hasMatch(t)) return MoodSituation.crying;
    }
    if (_unwell.hasMatch(t) && !(_aboutOther.hasMatch(t) && !_meSubject.hasMatch(t)) && !question) {
      return MoodSituation.unwell;
    }
    if (_missing.hasMatch(t) && !_notMissing.hasMatch(t) && !question) return MoodSituation.missingSomeone;
    final win = _win.hasMatch(t) && !question;
    if (win && _winBut.hasMatch(t)) return MoodSituation.doneButTired;
    if (_blame.hasMatch(t)) return MoodSituation.selfBlame;
    if (mixed) return MoodSituation.mixed;
    if (_masking.hasMatch(t) && !question) return MoodSituation.masking;
    if (_bored.hasMatch(t) && !_boringThing.hasMatch(t)) return MoodSituation.bored;
    if (question) return _excited.hasMatch(t) && t.startsWith('guess') ? MoodSituation.excited : null;
    if (_streak.hasMatch(t) && _streakHeavy.hasMatch(t)) return MoodSituation.downStreak;
    if (_vent.hasMatch(t)) return MoodSituation.ventGeneral;
    // "grateful siya sa akin", "excited sila" → hindi ang user.
    if (_they.hasMatch(t) && !_meSubject.hasMatch(t) && !_glad.hasMatch(t)) return null;
    if (_grateful.hasMatch(t)) return MoodSituation.grateful;
    if (_excited.hasMatch(t) && !_notExcited.hasMatch(t)) return MoodSituation.excited;
    if (_nervous.hasMatch(t)) return MoodSituation.nervous;
    if (_calm.hasMatch(t) && t.split(' ').length <= 10) return MoodSituation.calm;
    return null;
  }

  /// "okay lang ako" na walang mabigat na pinag-usapan → okay lang talaga.
  static bool _plainlyFine(String text) => _calm.hasMatch(FollowUpRules.clean(text));

  static bool isNight(DateTime t) => t.hour < 5;
  static bool isMorning(DateTime t) => t.hour >= 5 && t.hour < 12;

  /// Natapos kamakailan (mood ni Zoe): hindi kasama ang morning_plan / user_positive.
  static bool doneReason(String r) =>
      r == 'all_done' || r == 'first_reminder' || r == 'task_done' || r == 'reminder_done' || r.startsWith('streak:');

  // ───────────────────────── Pagpili ─────────────────────────

  /// Aling sitwasyon ngayon, o null (dating daan).
  static MoodSituation? situationFor(String text, MoodContext c) {
    final s = fromText(text);
    final clean = FollowUpRules.clean(text);
    final tone = c.tone;
    final down = tone.isDown;

    if (s == MoodSituation.afterZoeMistake ||
        s == MoodSituation.crying ||
        s == MoodSituation.unwell ||
        s == MoodSituation.missingSomeone ||
        s == MoodSituation.selfBlame) {
      return s;
    }
    if (c.mood == MoodState.sorry &&
        MoodSituation.afterZoeMistake.tones.contains(tone) &&
        c.can(MoodSituation.afterZoeMistake)) {
      return MoodSituation.afterZoeMistake;
    }
    if (s == MoodSituation.doneButTired || s == MoodSituation.mixed) return s;

    final says = s != null || tone != UserTone.neutral || c.feeling || c.greeting;
    if (c.gapDays >= goneDays && (says || _back.hasMatch(clean)) && c.can(MoodSituation.backAfterGone)) {
      return MoodSituation.backAfterGone;
    }
    if (doneReason(c.reason) &&
        (c.mood == MoodState.happy || c.mood == MoodState.proud) &&
        MoodSituation.doneButTired.tones.contains(tone) &&
        c.can(MoodSituation.doneButTired)) {
      return MoodSituation.doneButTired;
    }
    if (s == MoodSituation.shortSigh || s == MoodSituation.downStreak) return s;
    if (down && c.weekDown) return MoodSituation.downStreak;
    if ((_overdue.hasMatch(clean) || (down && c.reason.startsWith('overdue:'))) &&
        c.can(MoodSituation.overduePile)) {
      return MoodSituation.overduePile;
    }
    if (isNight(c.now) && (down || _night.hasMatch(clean)) && c.can(MoodSituation.lateNight)) {
      return MoodSituation.lateNight;
    }
    if (isMorning(c.now) && (down || _morning.hasMatch(clean)) && c.can(MoodSituation.morningLow)) {
      return MoodSituation.morningLow;
    }
    if (s == MoodSituation.masking) {
      if (c.recentDown || down) return MoodSituation.masking;
      return _plainlyFine(text) ? MoodSituation.calm : null;
    }
    if (s == MoodSituation.bored || s == MoodSituation.nervous || s == MoodSituation.ventGeneral) return s;
    // excited, grateful, calm ("ang daming dapat ipagpasalamat" ay basang stressed)
    if (s == MoodSituation.grateful && tone == UserTone.stressed) return s;
    if (s != null && !down) return s;
    if (tone == UserTone.worried) return MoodSituation.nervous;
    if (down || c.feeling) return MoodSituation.ventGeneral;
    return null;
  }

  /// [situationFor] + mood ni Zoe at tono na siguradong may linya.
  static MoodPick? pick(String text, MoodContext c) {
    final s = situationFor(text, c);
    return s == null ? null : resolve(s, text, c.mood, c.tone);
  }

  static MoodPick resolve(MoodSituation s, String text, MoodState mood, UserTone tone) =>
      MoodPick(s, _moodFor(s, mood), _toneFor(s, FollowUpRules.clean(text), tone));

  /// focused → content (late_night: sleepy). Wala sa listahan → ang una.
  static MoodState _moodFor(MoodSituation s, MoodState mood) {
    final m = mood == MoodState.focused ? MoodState.content : mood;
    return s.moods.contains(m) ? m : s.moods.first;
  }

  static final _tiredRe = RegExp(r"\b(?:"
        '$_tiredWords'
        r")\b");
  static final _worriedRe = RegExp(r"\b(?:kaba|kabado|kinakabahan|nervous|scared|takot|natatakot|worried|anxious)\b");
  static final _sadRe = RegExp(r"\b(?:"
        '$_sadWords'
        r")\b");

  static UserTone _toneFor(MoodSituation s, String t, UserTone tone) {
    if (s == MoodSituation.mixed) {
      // "masaya pero pagod": ang mabigat na kalahati ang pumipili ng linya.
      if (_worriedRe.hasMatch(t)) return UserTone.worried;
      if (_tiredRe.hasMatch(t)) return UserTone.tired;
      return UserTone.happy;
    }
    if (s.tones.contains(tone) && tone != UserTone.neutral) return tone;
    if (s == MoodSituation.doneButTired && _sadRe.hasMatch(t)) return UserTone.sad;
    if (s.tones.contains(UserTone.tired) && _tiredRe.hasMatch(t)) return UserTone.tired;
    if (s == MoodSituation.selfBlame && tone.isDown) return UserTone.sad;
    if (s.tones.contains(tone)) return tone;
    return s.tones.first;
  }

  // ───────────────────────── Kailan ─────────────────────────

  /// Malinaw na ang sitwasyon sa salita ("ang pangit ng araw ko", "umiiyak
  /// ako") → huwag nang itanong ang "Tungkol ba 'to sa [X] o sa [Y]?". Ang kaba
  /// lang ("kinakabahan ako") ang itinatanong pa: madalas may totoong topic.
  static bool beforeAsk(String text) {
    final s = fromText(text);
    return s != null && s != MoodSituation.nervous;
  }

  /// Mabigat na sitwasyong dapat sagutin kahit may ibang pinag-uusapan na
  /// walang topic.
  static bool heavy(MoodSituation s) =>
      s == MoodSituation.crying ||
      s == MoodSituation.unwell ||
      s == MoodSituation.missingSomeone ||
      s == MoodSituation.selfBlame ||
      s == MoodSituation.doneButTired ||
      s == MoodSituation.mixed;

  /// Nagkukuwento ba talaga kahit ibang route ang nahulaan? "bad day today" ay
  /// tumatama sa listahan ngayong araw; "thankful ako today" sa salamat.
  /// Utos at tanong → false.
  static bool overridesRoute(String text, String route) {
    final s = fromText(text);
    if (s == null) return false;
    if (s == MoodSituation.afterZoeMistake) {
      // "you didn't remind me" → hindi bagong reminder. May oras → utos pa rin.
      return _complaintRoutes.contains(route) && !_clock.hasMatch(text.toLowerCase());
    }
    switch (route) {
      case 'thanks':
        return s == MoodSituation.grateful && !_toZoe.hasMatch(FollowUpRules.clean(text));
      case 'search':
        return s == MoodSituation.bored;
      case 'askKind':
        return s != MoodSituation.excited && !_clock.hasMatch(text.toLowerCase());
      case 'today':
      case 'done':
        return !IntentRules.isQuestion(text);
      default:
        return false;
    }
  }

  static const _complaintRoutes = {'reminder', 'stopAlarm', 'askKind', 'note', 'missed', 'today', 'done', 'search'};

  /// May oras → baka reminder talaga ("meeting 3pm") → tanong muna pa rin.
  static final _clock = RegExp(r"\b\d{1,2}(?::\d{2})? ?(?:am|pm)\b|\b\d{1,2}:\d{2}\b|\balas[ -]?\w+\b");

  /// "gising pa ako, 3am na" sa dis-oras → kuwento, hindi reminder.
  static bool nightTalk(String text, DateTime now) =>
      isNight(now) && _night.hasMatch(FollowUpRules.clean(text)) && !IntentRules.isQuestion(text);
}