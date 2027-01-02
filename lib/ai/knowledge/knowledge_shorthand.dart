import 'package:zoe_remind/ai/parser/text_normalizer.dart';

/// Polish 2b — Text-speak sa TANONG ng kaalaman → buong salita. PURE.
///
///   "wat is dna" → "what is dna" · "pno mag budget" → "paano mag budget"
///   "cno c bonifacio" → "sino si bonifacio" · "y is the sky blue" → "why is…"
///   "anu b ung inflation" → "ano ba yung inflation"
///
/// Hiwalay sa [TextNormalizer] (gamit ng buong chat): ang "b", "c", "d", "r"
/// ay may ibang kahulugan sa reminder at notes ("plan b"), kaya dito lang
/// binabasa, at kapag katabi lang ng tanong na salita.
class KnowledgeShorthand {
  KnowledgeShorthand._();

  static const _words = {
    // Tanong na salita
    'wat': 'what', 'wut': 'what', 'wht': 'what', 'whut': 'what', 'wats': "what's", 'wuts': "what's",
    'whts': "what's", 'watis': 'what is', 'whatis': 'what is', 'hu': 'who', 'hus': "who's", 'whos': "who's",
    'wer': 'where', 'whr': 'where', 'wers': "where's", 'wen': 'when', 'whn': 'when', 'wy': 'why', 'whi': 'why',
    'hw': 'how', 'hao': 'how',
    'pno': 'paano', 'pnu': 'paano', 'panu': 'paano', 'paanu': 'paano', 'pnao': 'paano',
    'anoh': 'ano', 'anoo': 'ano', 'anu': 'ano',
    'cno': 'sino', 'snu': 'sino', 'cnu': 'sino', 'sinu': 'sino', 'cnung': 'sinong',
    'bkt': 'bakit', 'bkit': 'bakit', 'bket': 'bakit', 'baket': 'bakit', 'bakt': 'bakit',
    'kln': 'kailan', 'kelan': 'kailan', 'kailn': 'kailan',
    'nsan': 'nasaan', 'nasan': 'nasaan', 'ksan': 'saan',
    'gano': 'gaano', 'ganu': 'gaano', 'gaanu': 'gaano', 'mgkano': 'magkano', 'magkanu': 'magkano', 'iln': 'ilan',
    // Kasama ng tanong
    'ibg': 'ibig', 'sbhn': 'sabihin', 'sbihin': 'sabihin', 'sabhin': 'sabihin', 'sbhin': 'sabihin',
    'xplain': 'explain', 'explin': 'explain', 'expln': 'explain', 'esplain': 'explain', 'pakiexplain': 'explain',
    'iexplain': 'explain', 'btwn': 'between', 'abt': 'about', 'bout': 'about',
    'ngyari': 'nangyari', 'nangyri': 'nangyari', 'nngyari': 'nangyari', 'gmwa': 'gumawa', 'gumwa': 'gumawa',
    'mgng': 'maging', 'wifi': 'wi-fi', 'pwd': 'pwede', 'tngkol': 'tungkol', 'tungkl': 'tungkol',
  };

  static final _word = RegExp(r"[A-Za-z']+");

  // Isang letra, katabi lang ng tanong na salita.
  static final _whyIs = RegExp(r'^y(?= (?:is|are|do|does|did|was|were|can)\b)', caseSensitive: false);
  static final _areR = RegExp(r'\b(what|who|where|how|why) r\b', caseSensitive: false);
  static final _baB = RegExp(r'\b(ano|sino|bakit|paano|kailan|saan|ilan|gaano) b\b', caseSensitive: false);
  static final _siC = RegExp(r'\b(sino|sino ba) c(?= [a-z])', caseSensitive: false);
  static final _theD = RegExp(r"\b(what(?:'s| is| are)|who(?:'s| is)|where(?:'s| is)|of|in) d(?= [a-z]{3,})", caseSensitive: false);
  static final _saanStart = RegExp(r'^san(?= (?:ba |po )?(?:ang|yung|ung|si|nangyari|galing|matatagpuan|makikita)\b)', caseSensitive: false);

  // "50 30 20 rule" → "50/30/20 rule".
  static final _split = RegExp(r'\b(\d{2}) (\d{2}) (\d{2})(?= (?:rule|budget|na)\b)', caseSensitive: false);

  static final _ww = RegExp(
      r'\b(?:(?:world war|ww|w\.w\.)\s*-?\s*(2|ii|two|1|i|one)|(second|2nd|first|1st) world war|(ikalawang|pangalawang|unang) digmaang pandaigdig)\b',
      caseSensitive: false);

  /// chat-1: "ww2", "world war 2", "ikalawang digmaang pandaigdig" → 'world war ii';
  /// "ww1", "first world war" → 'world war i'; wala → null.
  static String? war(String text) {
    final m = _ww.firstMatch(text);
    if (m == null) return null;
    final n = (m[1] ?? m[2] ?? m[3])!.toLowerCase();
    return const {'2', 'ii', 'two', 'second', '2nd', 'ikalawang', 'pangalawang'}.contains(n) ? 'world war ii' : 'world war i';
  }

  /// [text] na pinalitan ng [name] ang pangalan ng digmaan.
  static String nameWar(String text, String name) => text.replaceFirst(_ww, name);

  /// [text] na buo na ang mga tanong na salita.
  static String expand(String text) => TextNormalizer.normalize(
        text.trim().replaceFirst(_whyIs, 'why').replaceFirst(_saanStart, 'saan').replaceAllMapped(
              _word,
              (m) => _words[m[0]!.toLowerCase()] ?? m[0]!,
            ),
      )
          .replaceAllMapped(_split, (m) => '${m[1]}/${m[2]}/${m[3]}')
          .replaceAllMapped(_areR, (m) => '${m[1]} are')
          .replaceAllMapped(_baB, (m) => '${m[1]} ba')
          .replaceAllMapped(_siC, (m) => '${m[1]} si')
          .replaceAllMapped(_theD, (m) => '${m[1]} the');
}