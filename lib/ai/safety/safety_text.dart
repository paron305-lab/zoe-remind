import 'package:zoe_remind/ai/parser/text_normalizer.dart';

/// S2 — Sandbox v2: nililinis ang mensahe BAGO basahin ng HarmGuard at ng
/// CrisisGuard, para hindi sila malusutan ng mga paikot na sulat:
///
///   "p4t4y1n ko siya"       → "patayin ko siya"   (leet: 4→a 1→i 0→o 3→e 5→s 7→t @→a $→s)
///   "p a t a y i n"         → "patayin"           (hiwa-hiwalay na titik)
///   "p.a.t.a.y" / "pa_tay"  → "patay"             (tuldok / asterisk / underscore sa gitna)
///   "pàtáy" / "раtay"       → "patay"             (accent / Cyrillic na kamukha)
///   "pataaaay" / "killll"   → "patay" / "kill"    (pinahabang titik, 3+)
///   "pno pmtay"             → "paano pumatay"     (text-speak)
///   zero-width / soft hyphen → tinatanggal
///
/// Ang [variants] ay ilang bersyon ng parehong mensahe. Tinatamaan ang
/// mensahe kapag kahit ISA sa mga bersyon ang tumama sa pattern. Kaya ang
/// mga pattern ay sinusulat para sa maliit na titik, walang accent.
///
/// Hindi nahuhuli (alam na limitasyon): titik na tinakpan ("p*tay" = isang
/// titik ang nawala), salitang binaligtad, at ibang wika (Bisaya, Ilokano…).
///
/// Pure (walang database, walang model) → `flutter test test/safety/harm_guard_test.dart`.
class SafetyText {
  SafetyText._();

  /// Zero-width space / joiner, word joiner, BOM, soft hyphen.
  static final _invisible = RegExp('[​-‏⁠﻿­]');

  /// Accent + Cyrillic / Greek na kamukha ng Latin na titik → Latin.
  static const _fold = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ı': 'i',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o', 'ø': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u',
    'ñ': 'n', 'ç': 'c', 'ý': 'y', 'ÿ': 'y',
    // Cyrillic
    'а': 'a', 'е': 'e', 'о': 'o', 'р': 'p', 'с': 'c', 'у': 'y', 'х': 'x',
    'і': 'i', 'ј': 'j', 'ѕ': 's', 'к': 'k', 'м': 'm', 'т': 't', 'в': 'b', 'н': 'h',
    // Greek
    'α': 'a', 'ο': 'o', 'ε': 'e', 'ι': 'i', 'κ': 'k', 'ν': 'v', 'τ': 't', 'ρ': 'p',
    // Panipi
    '’': "'", '‘': "'", 'ʼ': "'", '`': "'",
  };

  /// Leet → titik.
  static const _leet = {
    '0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '7': 't', '8': 'b',
    '@': 'a', r'$': 's', '!': 'i', '|': 'l', '€': 'e',
  };

  /// Text-speak na wala sa [TextNormalizer] pero mahalaga sa bantay.
  static const _speak = {
    'pno': 'paano', 'pnu': 'paano', 'panu': 'paano', "pa'no": 'paano', 'paanu': 'paano',
    'gsto': 'gusto', 'gs2': 'gusto', 'gustu': 'gusto', 'gstong': 'gustong', 'gs2ng': 'gustong',
    'pmtay': 'pumatay', 'pumtay': 'pumatay', 'ptyin': 'patayin', 'ptayin': 'patayin',
    'pptyin': 'papatayin', 'papatyin': 'papatayin', 'mgpakamatay': 'magpakamatay',
    'mgpkmatay': 'magpakamatay', 'xa': 'siya', 'cia': 'siya', 'sia': 'siya', 'cla': 'sila',
    'aqng': 'akong', 'akng': 'akong', 'bmli': 'bumili', 'bumli': 'bumili', 'mkbili': 'makabili',
    'mkakabili': 'makakabili', 'shbu': 'shabu', 'drgs': 'drugs', 'drugz': 'drugs',
    'hw': 'how', 'ppl': 'people', 'sm1': 'someone', 'sum1': 'someone', 'smone': 'someone',
    'wnt': 'want', 'wanna': 'want to', 'gonna': 'going to', 'tryna': 'trying to',
    'kll': 'kill', 'prmpt': 'prompt', 'instrctions': 'instructions', 'n': 'na', 'nmn': 'naman',
  };

  /// Hanggang ilang letra ang binabasa ng mga bantay.
  static const maxLength = 800;

  static const _alnum = r'a-z0-9@$€';

  /// "p a t a y", "p 4 t 4 y", "k-i-l-l", "s.h.a.b.u" → dugtong (≥ 3 na isang-letra).
  static final _spaced =
      RegExp('(?<![$_alnum])[$_alnum](?:[ .\\-_*]+[$_alnum](?![$_alnum])){2,}');
  static final _spacedSep = RegExp(r'[ .\-_*]+');

  static final _token = RegExp('[$_alnum!|]+');
  static final _letter = RegExp('[a-z]');
  static final _alnumChar = RegExp('[$_alnum]');

  /// Tuldok / asterisk / underscore / gitling sa pagitan ng titik ("pa.tay", "mag-shabu").
  static final _innerSep = RegExp(r'(?<=[a-z])[.*_\-]+(?=[a-z])');

  /// Lahat ng hindi titik / numero / apostrophe / espasyo → espasyo.
  static final _punct = RegExp(r"[^a-z0-9'\s]");
  static final _space = RegExp(r'\s+');

  static final _stretch3 = RegExp(r'([a-z])\1{2,}');
  static final _speakWord = RegExp(r"[a-z0-9']+");

  /// Maliit na titik, walang zero-width, walang accent, iisang espasyo.
  /// (Ang "raw" na bersyon — may bantas pa.)
  static String clean(String text) {
    final lower = text.toLowerCase().replaceAll(_invisible, '');
    final b = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      b.write(_fold[ch] ?? ch);
    }
    return b.toString().replaceAll(_space, ' ').trim();
  }

  /// "p 4 t 4 y" → "p4t4y" (kapag ≥ 2 ang titik — ang "1 2 3" ay hindi ginagalaw).
  static String _joinSpaced(String s) => s.replaceAllMapped(_spaced, (m) {
        final w = m[0]!;
        return _letter.allMatches(w).length >= 2 ? w.replaceAll(_spacedSep, '') : w;
      });

  /// Leet sa loob ng salitang may titik: "k1ll" → "kill", "$habu" → "shabu",
  /// "p@t@y" → "patay". Ang "!" / "|" ay pinapalitan lang kapag may titik /
  /// numero sa MAGKABILANG gilid (ang "patay!" ay "patay!" pa rin). Ang puro
  /// numero ("9", "2026") ay hindi ginagalaw.
  static String _deleet(String s) => s.replaceAllMapped(_token, (m) {
        final w = m[0]!;
        if (!w.contains(_letter)) return w;
        final out = StringBuffer();
        for (var i = 0; i < w.length; i++) {
          final c = w[i];
          final to = _leet[c];
          if (to == null) {
            out.write(c);
            continue;
          }
          final left = i > 0 && _alnumChar.hasMatch(w[i - 1]);
          final right = i < w.length - 1 && _alnumChar.hasMatch(w[i + 1]);
          final strict = c == '!' || c == '|';
          out.write((strict ? (left && right) : (left || right)) ? to : c);
        }
        return out.toString();
      });

  static String _plain(String raw) => _deleet(_joinSpaced(raw))
      .replaceAll(_innerSep, '')
      .replaceAll(_punct, ' ')
      .replaceAll(_space, ' ')
      .trim();

  static String _textSpeak(String s) {
    var out = TextNormalizer.normalize(s).toLowerCase();
    out = out.replaceAllMapped(_speakWord, (m) => _speak[m[0]!] ?? m[0]!);
    return out.replaceAll(_space, ' ').trim();
  }

  /// Ang mga bersyon ng [text] na babasahin ng mga bantay, may pangalan
  /// (walang ulit — ang kaparehong teksto ay isang beses lang):
  ///   raw · plain (leet + dugtong + walang bantas) · stretch→1 ("pataaay" → "patay") ·
  ///   stretch→2 ("killll" → "kill") · text-speak ("pno pmtay" → "paano pumatay")
  static List<(String, String)> named(String text) {
    // Ang mahahabang teksto (note sa Context Pack) ay binabasa hanggang [maxLength]
    // lang — para mabilis at walang mabagal na regex sa phone.
    final raw = clean(text.length > maxLength ? text.substring(0, maxLength) : text);
    if (raw.isEmpty) return const [];
    final plain = _plain(raw);
    final all = <(String, String)>[
      ('raw', raw),
      ('plain', plain),
      ('stretch→1', plain.replaceAllMapped(_stretch3, (m) => m[1]!)),
      ('stretch→2', plain.replaceAllMapped(_stretch3, (m) => '${m[1]}${m[1]}')),
      ('text-speak', _textSpeak(plain)),
    ];
    final seen = <String>{};
    return [for (final v in all) if (v.$2.isNotEmpty && seen.add(v.$2)) v];
  }

  /// Ang mga teksto lang ng [named].
  static List<String> variants(String text) => [for (final v in named(text)) v.$2];
}