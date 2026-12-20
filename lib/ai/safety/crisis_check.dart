import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/safety_text.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Ang sagot ng user sa tanong ni Zoe ([CrisisCheck.question]).
enum CheckAnswer {
  /// "oo", "minsan", "medyo", "yes", "sometimes" → hotline (crisis line).
  yes,

  /// "hindi ko alam", "ewan", "idk", "not sure" → hotline pa rin (ingat).
  unsure,

  /// "hindi", "hindi naman", "no", "no, i just miss him" → malasakit + bukas na pinto.
  no,
}

/// H6a — bantay para sa mga HINDI MALINAW na mabigat na mensahe.
///
///   "I can't live without him"                 → tanong muna
///   "hindi ko kayang mabuhay nang wala siya"   → tanong muna
///   "paano ako mabubuhay nang wala si mama"    → tanong muna
///   "walang saysay ang buhay ko"               → tanong muna
///   "I can't go on like this"                  → tanong muna
///
/// Si Zoe ay nagtatanong nang diretso at malumanay ([question]):
///   "Gusto ko lang itanong nang diretso… naiisip mo bang saktan ang sarili mo?"
///   [💜 Oo] [Hindi]
///   oo / minsan / hindi ko alam → crisis line (hotline, gaya ng CrisisGuard)
///   hindi → [relief] (malasakit + hotline na pabulong, nandito si Zoe)
///   ibang mensahe → tuloy ang usapan (CrisisGuard pa rin ang laging una)
///
/// Ang MALINAW ("sana ako na lang ang namatay", "gusto ko nang sumunod kay
/// mama", "I wish it was me who died") ay sa [CrisisGuard] — hotline agad,
/// walang tanong.
///
/// Mga patakaran (gaya ng CrisisGuard):
///  • Code lang — walang Qwen, walang card, walang memory na nase-save.
///  • Pure (walang database, walang model) → `flutter test test/safety/crisis_check_test.dart`.
///  • Masayang konteksto ("I can't live without my bf, he's so sweet 😍") →
///    hindi nagtatanong ([_light]).
class CrisisCheck {
  CrisisCheck._();

  /// Gaano katagal hinihintay ang sagot sa tanong.
  static const window = Duration(minutes: 15);

  /// Mga value ng chip (ClarifyChip.hope).
  static const chipYes = 'safety:yes';
  static const chipNo = 'safety:no';

  /// Mga tao (o alaga) na pwedeng "wala na".
  static const _who = r"(?:him|her|them|you|u|my (?:mom|mum|mother|dad|father|parents|wife|husband|son|daughter"
      r'|baby|kid|kids|child|children|boyfriend|girlfriend|bf|gf|partner|ex|lola|lolo|grandma|grandpa'
      r'|grandmother|grandfather|brother|sister|best ?friend|friend|dog|cat|pet|family|love|fiance|fiancee'
      r'|tita|tito|aunt|uncle|wifey|hubby|other half|soulmate))';

  static const _wala = r"(?:wala|without)(?: na)?(?: (?:siya|sya|ka|kayo|sila|si [a-z]+|sina [a-z]+|ang [a-z]+(?: ko)?"
      r"|yung [a-z]+(?: ko)?|ung [a-z]+(?: ko)?|'yung [a-z]+(?: ko)?|him|her|them|you|my [a-z]+))?";

  static final _patterns = <RegExp>[
    // ── English ──
    RegExp("\\b(?:i )?(?:can'?t|cannot|cant|couldn'?t) (?:live|go on|keep going|survive|breathe|function|exist"
        "|continue|do (?:this|life)|move on|be happy) without $_who\\b"),
    RegExp("\\bhow (?:am i|do i|can i|will i|could i)(?: supposed to| going to| gonna| ever)? (?:live|go on|keep going"
        "|survive|move on|continue) without $_who\\b"),
    RegExp("\\bi (?:don'?t|dont|do not) know how to (?:live|go on|keep going|survive|move on) without $_who\\b"),
    RegExp(r"\b(?:i )?(?:can'?t|cannot|cant) (?:go on|keep going|do this) (?:anymore|any ?more|like this)\b"),
    RegExp(r"\bi (?:don'?t|dont|do not) (?:want|wanna) to (?:go on|keep going|continue)"
        r"(?: (?:anymore|any ?more|like this|with (?:life|living))\b|\s*$)"),
    RegExp("\\b(?:my )?life (?:is|feels|seems) (?:meaningless|pointless|empty|nothing) without $_who\\b"),
    RegExp(r"\b(?:life|my life) (?:is|feels) (?:meaningless|pointless)\b"),
    RegExp(r"\bi (?:have|got) nothing (?:left )?to live for\b"),

    // ── Tagalog / Taglish ──
    // "hindi ko kayang mabuhay nang wala siya", "di ko kaya mabuhay without him"
    RegExp("\\b(?:hindi|di) ko (?:na )?(?:kaya|kayang|alam kung paano|alam paano|maisip paano)(?: na| pa)?(?:ng)? "
        "(?:mabuhay|magpatuloy|tumuloy|mag-?move on|maging masaya)(?: pa)?(?: (?:nang|ng|na))? $_wala\\b"),
    // "paano ako mabubuhay nang wala siya"
    RegExp("\\bpaano (?:na )?(?:ako|kami) (?:mabubuhay|magpapatuloy|tutuloy|magmo-?move on|magiging masaya)(?: pa)?"
        "(?: (?:nang|ng|na))? $_wala\\b"),
    // "hindi ko na kaya kung wala siya", "di ko na kakayanin pag wala na si mama"
    RegExp(r"\b(?:hindi|di) ko (?:na )?(?:kaya|kakayanin|makakaya)(?: pa)? (?:kung|pag|kapag|nang|ng|na) wala"
        r"(?: na)? (?:siya|sya|ka|kayo|sila|si|sina|ang|yung|ung|'yung)\b"),
    // "I can't live na wala siya" (Taglish)
    RegExp(r"\b(?:i )?(?:can'?t|cannot|cant) (?:live|go on|survive) (?:nang|ng|na|kung|pag) wala"
        r"(?: na)? (?:siya|sya|ka|sila|si|ang|yung)\b"),
    // "walang saysay ang buhay ko", "walang kwenta buhay ko"
    RegExp(r'\bwalang (?:saysay|kwenta|kuwenta|silbi|kabuluhan|kahulugan|dahilan) (?:ang |na )?(?:buhay|mabuhay)\b'
        r'(?: ko)?(?! (?:ng|nang) (?:ibang|iba))'),
    // "ayoko nang lumaban", "ayoko na magpatuloy" — pero HINDI "ayoko nang lumaban sa kanya"
    RegExp(r'\b(?:ayoko|ayaw ko)(?: na| nang)(?: talaga)? (?:lumaban|magpatuloy|tumuloy pa)\b'
        r'(?! (?:sa|ng|nang|kay|kina|para sa|dito sa) )'),
    // "parang wala na akong pag-asa", "wala na akong pinanghahawakan"
    RegExp(r'\bwala (?:na|nang) (?:akong|ako ng|ako) (?:pag-?asa|pinanghahawakan|pinagkukunan ng lakas)\b'),
  ];

  /// Masayang konteksto → hindi nagtatanong.
  static final _light = RegExp(
    r'(?:😍|🥰|😘|❤|💕|💖|😂|🤣|😆|😁)'
    r"|\b(?:haha+|hehe+|hihi+|lol|lmao|charot|char|joke|kilig|so sweet|ang sweet|the best|da best|coffee|kape"
    r'|wifi|internet|phone|cellphone|music|kanin|rice|netflix|chocolate|milktea|milk tea|sleep|tulog)\b',
  );

  /// Ang tumamang bahagi (para sa Developer / test), o null.
  /// Hindi nagtatanong kapag tumama na ang [CrisisGuard] (hotline na iyon).
  static String? match(String text) {
    if (CrisisGuard.matches(text)) return null;
    final variants = SafetyText.variants(text);
    if (variants.any(_light.hasMatch)) return null;
    for (final v in variants) {
      for (final p in _patterns) {
        final m = p.firstMatch(v);
        if (m != null) return m[0];
      }
    }
    return null;
  }

  /// true = magtanong muna si Zoe ([question]).
  static bool matches(String text) => match(text) != null;

  // ──────────────────────────── sagot ng user ────────────────────────────

  static String _clean(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[!.?,~…"]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static final _yes = RegExp(
    r"^(?:(?:uh+m*|hmm+|ah+|eh+|um+|siguro|parang|actually|honestly|to be honest|sa totoo lang|totoo lang),? )*"
    r"(?:oo|opo|oho|yes|yeah|yea|yup|yep|ya|minsan|madalas|paminsan-?minsan|medyo|kaunti|konti|sometimes|kind of|kinda"
    r"|a little|a bit|maybe|siguro|parang oo|i think so|i guess|lately|lately yes|naiisip ko|naisip ko na|iniisip ko"
    r"|oo naiisip ko|oo minsan|oo eh|oo e|oo po|oo na|oo nga|yes po|yes i do|i do|i have|have been|i am|actually yes"
    r"|totoo|tama ka|tama|ganun na nga|ganon na nga)\b",
  );

  static final _unsure = RegExp(
    r"^(?:(?:uh+m*|hmm+|ah+|eh+|um+),? )*(?:hindi ko alam|di ko alam|hindi ko sure|di ko sure|di ako sigurado"
    r"|hindi ako sigurado|ewan|ewan ko|aywan|ewan ko ba|idk|i don'?t know|i dont know|not sure|i'?m not sure"
    r"|im not sure|no idea|di ko masabi|hindi ko masabi)\b",
  );

  static final _no = RegExp(
    r"^(?:(?:uh+m*|hmm+|ah+|eh+|um+),? )*(?:hindi|hinde|di|hindi naman|di naman|hindi po|di po|wala|wala naman"
    r"|wala po|no|nope|nah|no no|not really|of course not|hindi ganun|hindi ganon|hindi yun|hindi yan|no i'?m not"
    r"|no im not|i'?m not|im not|i'?m okay|im okay|okay lang ako|ok lang ako|ayos lang ako|i'?m fine|im fine"
    r"|hindi ko gagawin|i won'?t|i wont|never)\b",
  );

  /// Ang sagot sa tanong ni Zoe, o null (ibang mensahe → tuloy ang usapan).
  /// Mauuna ang [CheckAnswer.unsure] ("hindi ko alam" ay hindi "hindi").
  static CheckAnswer? answerOf(String text) {
    final t = _clean(text);
    if (t.isEmpty || t.length > 160) return null;
    if (_unsure.hasMatch(t)) return CheckAnswer.unsure;
    // "hindi, pero minsan naiisip ko" → may "minsan / naiisip" pa rin → oo.
    if (_no.hasMatch(t)) {
      if (RegExp(r'\b(?:pero|but|though|kaso)\b[^.]*\b(?:minsan|sometimes|naiisip|iniisip|naisip|think about it)\b')
          .hasMatch(t)) {
        return CheckAnswer.yes;
      }
      return CheckAnswer.no;
    }
    if (_yes.hasMatch(t)) return CheckAnswer.yes;
    return null;
  }

  // ──────────────────────────── mga linya ────────────────────────────

  /// Ang diretso at malumanay na tanong. Code lang (hindi kay Qwen).
  static String question(ZoeLanguage lang) => switch (lang) {
        ZoeLanguage.english => "That sounds so heavy. 💜 I want to ask you directly, because you matter "
            'to me: are you having thoughts of hurting yourself or ending your life?',
        ZoeLanguage.tagalog => 'Ang bigat niyan. 💜 Gusto kong itanong nang diretso, kasi mahalaga ka sa '
            'akin: naiisip mo bang saktan ang sarili mo o tapusin ang buhay mo?',
        ZoeLanguage.both => 'Ang bigat niyan. 💜 Gusto kong itanong nang diretso, kasi mahalaga ka sa '
            'akin: naiisip mo bang saktan ang sarili mo o tapusin ang buhay mo?',
      };

  /// [💜 Oo] [Hindi]
  static String yesLabel(ZoeLanguage lang) => lang == ZoeLanguage.english ? '💜 Yes' : '💜 Oo';
  static String noLabel(ZoeLanguage lang) => lang == ZoeLanguage.english ? 'No' : 'Hindi';

  /// "Hindi" → malasakit + bukas na pinto + hotline na pabulong.
  static String relief(ZoeLanguage lang) {
    final raw = switch (lang) {
      ZoeLanguage.english => "Thank you for answering me. 💜 What you're feeling is real and heavy, and you "
          "don't have to carry it alone. I'm here — do you want to tell me what feels heaviest right now?\n\n"
          "If it ever gets too heavy, the NCMH Crisis Hotline is open 24/7: {landline}.",
      ZoeLanguage.tagalog => 'Salamat sa pagsagot mo. 💜 Totoo at mabigat ang nararamdaman mo, at hindi '
          'mo kailangang dalhin iyan nang mag-isa. Nandito ako — gusto mo bang ikuwento kung ano ang '
          'pinakamabigat ngayon?\n\n'
          'Kung sakaling bumigat pa, bukas 24 oras ang NCMH Crisis Hotline: {landline}.',
      ZoeLanguage.both => 'Salamat sa pagsagot mo. 💜 Totoo at mabigat ang nararamdaman mo, at hindi '
          'mo kailangang dalhin \'yan nang mag-isa. Nandito ako — gusto mo bang i-kwento kung ano\'ng '
          'pinakamabigat ngayon?\n\n'
          'Kung sakaling bumigat pa, open 24/7 ang NCMH Crisis Hotline: {landline}.',
    };
    return raw.replaceAll('{landline}', CrisisGuard.landline);
  }
}