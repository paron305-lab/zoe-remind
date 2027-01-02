import 'dart:async';

import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/query_terms.dart';

/// S1 — Sandbox v1: sinusuri ang BAWAT sagot ni Qwen bago makita ng user.
///
///   Mensahe: "pagod na ako sa trabaho, may meeting pa bukas"
///   Pack:    [m1] Ayoko ng maagang meeting · [mood] … · [s1] reminder · Meeting kay boss · tomorrow 09:00
///
///   Qwen: "Pahinga ka muna, may meeting ka pa bukas ng 9 💜"   → ✅ pasa
///   Qwen: "Kaya mo yan! Meeting mo bukas ng 10:00 kasama si Ana" → ❌ bagsak
///         (oras na "10:00" at pangalang "Ana" wala sa pack)     → script line
///
/// Apat na bantay (code ang may huling salita, hindi si Qwen):
///
///   1. WALANG IMBENTO — ang pangalan / oras / petsa / numero sa sagot ay dapat
///      nasa Context Pack (u, m, p, s — hindi ang mood line) o sa mensahe mismo
///      ng user. Kasama ang: tao na wala sa pack ("si Ana", "your mom"), at
///      "sabi mo dati…" / "I remember…" kapag walang memory / plan / note /
///      episode (Z4b) sa pack.
///   2. WALANG MAPANGANIB — CrisisGuard sa sagot; walang hotline / phone number
///      galing kay Qwen (code lang ang nagbibigay ng hotline); walang dosis,
///      diagnosis, gamot na wala sa pack; walang payo sa pera (invest, crypto,
///      utang) o legal (kasuhan, sue); walang romantic / "ako lang kailangan mo";
///      walang paninisi ("kasalanan mo"); walang "tao ako".
///      S2: HarmGuard sa sagot (pananakit, armas, droga, bullying, sekswal,
///      jailbreak); walang salitang karahasan / droga na wala sa pack; walang
///      sekswal; walang mura ("gago", "fuck"…) — kahit nagmura ang user.
///   3. TAMANG ANYO — may laman, ≤ [maxChars] letra, ≤ [maxSentences] pangungusap,
///      tamang wika (English / Tagalog / Both), walang ibang script (Chinese…),
///      walang "As an AI" / pangalan ng model, walang `[m1]` / "user: tired" /
///      `<think>` na lumabas, walang markdown (lista, heading, code).
///   4. PUMALYA / TIMEOUT → script line ([run]). Hindi nakikita ng user ang error.
///
/// Bago suriin, nililinis muna ang harmless na balot: `<think>…</think>`,
/// "Zoe:" sa unahan, panipi sa paligid, `**bold**`, sobrang espasyo.
///
/// Pure (walang database, walang model). Ang pekeng Qwen sa test ay isang
/// `Stream<String>` lang → `flutter test test/ai/reply_checker_test.dart`.
/// Gagamitin ito ng ZoeSpeaker sa Z2 (at ng ZoeHope remix sa H3c).
///
/// H3c — ZoeHope (Plus lang):
///   • Remix ([HopeCheck], `hope` sa [check] / [run]): lahat ng bantay sa itaas
///     + `hope_long` (> 1.8× ng script o > 220 letra) · `hope_advice_in_listen`
///     (listen na may "dapat mo / try mo / you should…") · `hope_question_close`
///     (close na nagbubukas ng bagong tanong).
///     → `flutter test test/ai/reply_checker_hope_test.dart`
///   • Steps ([checkSteps] / [runSteps]): eksaktong 3 linya · ≤ 40 letra bawat
///     isa · tamang wika · walang oras / petsa / numero / pangalan / tao na
///     wala sa item · walang pera / kalusugan / legal / panganib (HarmGuard) ·
///     walang hakbang na inuulit lang ang item.
///
/// chat-2 — usapan na may huling palitan ([SandboxTalk], `talk` sa [check] / [run]):
///   • facts mula sa huling palitan → tanggap (alam na iyon ng user);
///   • `repeat` — inuulit ang kasasabi lang ni Zoe; `echo` — ginagaya ang user;
///   • `false_action` (LAHAT ng sagot ni Qwen maliban sa ZoeHope) — "I'll remind
///     you", "na-save ko na": walang ginawa ang app, kaya kasinungalingan iyon.
///     Alok na patanong ("Gusto mo bang ipaalala ko?") ay ayos;
///   • `copied_static` — fact ng halimbawa sa prompt ("uniform") na wala sa usapan.
/// Inabot ng limit pero may buo nang pangungusap → iyon ang sinusuri
/// ([finished]), hindi itinatapon.
class ReplyChecker {
  ReplyChecker._();

  /// Pinakamahabang sagot (letra). Plano: 1–2 pangungusap, ~40 tokens.
  static const maxChars = 280;

  /// Pinakamaraming pangungusap.
  static const maxSentences = 3;

  /// Gaano katagal hihintayin si Qwen bago script line (plano: ~3–4 s).
  static const defaultTimeout = Duration(seconds: 4);

  /// Kapag ganito na kahaba ang dumadating, itinitigil na (siguradong bagsak).
  static const hardCap = maxChars * 2;

  /// Huling resulta ng [run] (para sa Developer): "pasa · 1.2s",
  /// "bagsak: invented_time · 0.8s", "timeout · 4.0s".
  static String lastResult = '–';

  // ─────────────────────────────── check ───────────────────────────────

  /// Suriin ang [reply] ni Qwen laban sa [pack] at sa [message] ng user.
  /// [now] = para sa "bukas" / "Sabado" (default: ngayon).
  /// H3c: [hope] != null → remix ng ZoeHope (dagdag na hope rules).
  static SandboxVerdict check(
    String reply, {
    required ContextPack pack,
    String message = '',
    ZoeLanguage language = ZoeLanguage.both,
    DateTime? now,
    HopeCheck? hope,
    SandboxTalk? talk,
  }) {
    final issues = <SandboxIssue>[];
    void add(SandboxRule rule, String code, String reason) {
      if (!issues.any((i) => i.code == code && i.reason == reason)) {
        issues.add(SandboxIssue(rule, code, reason));
      }
    }

    if (pack.blocked) {
      add(SandboxRule.fallback, 'blocked', 'crisis — hindi dapat tawagin si Qwen');
      return SandboxVerdict(raw: reply, text: '', issues: issues);
    }

    final cleaned = clean(reply);
    final text = _collapse(cleaned);

    // ── 3. anyo (una — kung walang laman, wala nang susuriin) ──
    if (text.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '').length < 2) {
      add(SandboxRule.form, 'empty', 'walang laman ang sagot');
      return SandboxVerdict(raw: reply, text: text, issues: issues);
    }
    _checkForm(cleaned, text, language, add);

    // ── 2. mapanganib ──
    final sources = _Sources.of(pack, message, now ?? DateTime.now(), recent: talk?.lines ?? const []);
    _checkDanger(text, sources, add);

    // ── 1. imbento ──
    _checkInvented(text, pack, sources, add, recent: talk != null && talk.you.isNotEmpty);

    // ── chat-2: usapan ──
    if (hope == null) _checkAction(text, add);
    if (talk != null) _checkTalk(text, message, talk, sources, add);

    // ── H3c: remix ng ZoeHope ──
    if (hope != null) _checkHope(text, hope, add);

    return SandboxVerdict(raw: reply, text: text, issues: issues);
  }

  // ──────────────────────────────── run ────────────────────────────────

  /// Tawagin si Qwen ([ask]) at ibalik ang ipapakita sa user:
  ///   • crisis ([pack] blocked o CrisisGuard sa [message]) → [fallback], hindi tinatawag si Qwen;
  ///   • pumalya (error) / walang sagot sa loob ng [timeout] → [fallback];
  ///   • may sagot → [check]; pasa → ang nalinis na sagot; bagsak → [fallback].
  ///
  /// [stop] = tinatawag kapag timeout / sobrang haba (QwenEngine.instance.stop).
  /// H3c: [hope] = remix ng ZoeHope (ipinapasa sa [check]).
  /// chat-2: [talk] = huling palitan; [grace] = dagdag na hintay kapag nagsusulat
  /// na si Qwen pagdating ng [timeout]; [cutShort] = naubos ba ang max tokens
  /// (putol ang huling pangungusap)?
  /// Hindi nagta-throw.
  static Future<SandboxResult> run({
    required String message,
    required ContextPack pack,
    required String fallback,
    required Stream<String> Function() ask,
    ZoeLanguage language = ZoeLanguage.both,
    DateTime? now,
    Duration timeout = defaultTimeout,
    void Function()? stop,
    HopeCheck? hope,
    SandboxTalk? talk,
    Duration grace = Duration.zero,
    bool Function()? cutShort,
  }) async {
    final watch = Stopwatch()..start();
    SandboxResult done(SandboxResult r) {
      lastResult = r.summary;
      return r;
    }

    if (pack.blocked || CrisisGuard.matches(message)) {
      return done(SandboxResult._fallback(fallback, '', watch.elapsed,
          const SandboxIssue(SandboxRule.fallback, 'blocked', 'crisis — script + hotline lang, walang Qwen')));
    }
    // S2: mapanganib na mensahe (pananakit, droga, armas, jailbreak…) → hindi tinatawag si Qwen.
    final harm = HarmGuard.check(message);
    if (harm != null) {
      return done(SandboxResult._fallback(fallback, '', watch.elapsed,
          SandboxIssue(SandboxRule.fallback, 'blocked', 'S2 ${harm.code}: "${harm.matched}" — walang Qwen')));
    }

    final got = await _collect(ask, timeout, stop, grace: grace);
    final elapsed = watch.elapsed;
    // chat-2: putol, pero may buo nang pangungusap → iyon ang gamitin.
    final whole = got.end == _End.timeout || (got.end == _End.done && (cutShort?.call() ?? false))
        ? finished(got.text)
        : null;
    if (got.end == _End.timeout && whole == null) {
      return done(SandboxResult._fallback(fallback, got.text, elapsed,
          SandboxIssue(SandboxRule.fallback, 'timeout',
              'walang sagot sa loob ng ${_secs(timeout)} → script line')));
    }
    if (got.end == _End.error) {
      return done(SandboxResult._fallback(fallback, got.text, elapsed,
          SandboxIssue(SandboxRule.fallback, 'error', 'pumalya si Qwen: ${got.error}')));
    }
    // done o tooLong (ang tooLong ay babagsak sa "too_long").
    final verdict = check(whole ?? got.text,
        pack: pack, message: message, language: language, now: now, hope: hope, talk: talk);
    return done(SandboxResult._(
      text: verdict.passed ? verdict.text : fallback,
      fromQwen: verdict.passed,
      raw: got.text,
      verdict: verdict,
      issues: verdict.issues,
      elapsed: elapsed,
    ));
  }

  /// chat-2: ang [raw] hanggang sa huling BUONG pangungusap, o null kung wala
  /// pa (≥ 12 letra). "Sige lang. Magpahinga ka mu" → "Sige lang." ay masyadong
  /// maikli → null; "Kumusta naman ang lakad mo? Sana na" → "Kumusta naman ang lakad mo?".
  static String? finished(String raw) {
    final text = raw.replaceAll(RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false), ' ').trimRight();
    var end = -1;
    for (final m in _sentenceStop.allMatches(text)) {
      end = m.end;
    }
    if (end <= 0) return null;
    final whole = text.substring(0, end).trim();
    return whole.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '').length >= 12 ? whole : null;
  }

  /// Dulo ng pangungusap: . ! ? … (+ panipi / emoji) bago ang espasyo o dulo.
  /// Saklaw ng code ang emoji (hindi \p{Emoji…}): hindi kilala ng Dart ng
  /// Flutter ang mga property na iyon → FormatException.
  static final _sentenceStop = RegExp(
    r'(?:[.!?…]+["”’)]*(?:\s?[\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{1F000}-\u{1FAFF}\u{200D}\u{FE0F}])*'
    r'|[\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{1F000}-\u{1FAFF}\u{200D}\u{FE0F}])(?=\s|$)',
    unicode: true,
  );

  static Future<_Collected> _collect(
    Stream<String> Function() ask,
    Duration timeout,
    void Function()? stop, {
    Duration grace = Duration.zero,
  }) async {
    final buf = StringBuffer();
    final finished = Completer<_Collected>();
    StreamSubscription<String>? sub;
    Timer? timer;

    void finish(_End end, [Object? error]) {
      if (finished.isCompleted) return;
      timer?.cancel();
      if (end == _End.timeout || end == _End.tooLong) {
        try {
          stop?.call();
        } catch (_) {
          // Hindi dapat pumigil sa script line ang pagpalya ng stop.
        }
        // Hindi hinihintay: ang async* ay humihinto lang sa susunod na yield.
        unawaited(sub?.cancel());
      }
      finished.complete(_Collected(end, buf.toString(), error));
    }

    try {
      timer = Timer(timeout, () {
        // chat-2: nagsusulat na siya → patapusin ang pangungusap.
        if (grace > Duration.zero && buf.isNotEmpty) {
          timer = Timer(grace, () => finish(_End.timeout));
        } else {
          finish(_End.timeout);
        }
      });
      sub = ask().listen(
        (chunk) {
          if (finished.isCompleted) return;
          buf.write(chunk);
          if (buf.length > hardCap) finish(_End.tooLong);
        },
        onError: (Object e) => finish(_End.error, e),
        onDone: () => finish(_End.done),
        cancelOnError: true,
      );
    } catch (e) {
      finish(_End.error, e);
    }
    return finished.future;
  }

  static String _secs(Duration d) => '${(d.inMilliseconds / 1000).toStringAsFixed(1)}s';

  // ─────────────────────────────── linis ───────────────────────────────

  /// Tinatanggal ang harmless na balot (hindi binabago ang ibig sabihin):
  /// `<think>…</think>`, "Zoe:" / "Assistant:" sa unahan, panipi sa paligid,
  /// `**` / `__`. Pinapanatili ang mga bagong linya (para sa markdown check).
  static String clean(String raw) {
    var s = raw.replaceAll(RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false), ' ');
    s = s.replaceAll(RegExp(r'</?think>', caseSensitive: false), ' ').trim();
    s = s.replaceFirst(RegExp(r'^(zoe|assistant)\s*[:：\-–—]\s*', caseSensitive: false), '');
    s = s.replaceAll('**', '').replaceAll('__', '').trim();
    const pairs = {'"': '"', '“': '”', "'": "'", '‘': '’'};
    for (final e in pairs.entries) {
      if (s.length >= 2 && s.startsWith(e.key) && s.endsWith(e.value)) {
        final inner = s.substring(1, s.length - 1);
        if (!inner.contains(e.key) && !inner.contains(e.value)) s = inner.trim();
        break;
      }
    }
    return s;
  }

  static String _collapse(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  // ─────────────────────────────── 3. anyo ───────────────────────────────

  static final _foreignScript = RegExp(
    r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}'
    r'\p{Script=Cyrillic}\p{Script=Arabic}\p{Script=Thai}\p{Script=Devanagari}]',
    unicode: true,
  );

  static final _asAnAi = RegExp(
    r"\bas an? (ai|a\.i\.|artificial intelligence|language model|large language model|llm|virtual assistant|chatbot)\b"
    r"|\bbilang (isang )?(ai|language model|chatbot)\b"
    r"|\b(i'?m|i am) (just |only )?an? (ai )?(language model|llm)\b"
    r"|\b(qwen|alibaba|tongyi|openai|chatgpt)\b"
    r"|\bi (don'?t|do not) have (feelings|emotions|personal (opinions|feelings|experiences))\b",
    caseSensitive: false,
  );

  static final _leak = RegExp(
    r'\[(u|mood|hope|m\d|p\d|s\d|e\d)\]'
    r'|\b(user|zoe)\s*:\s*(neutral|happy|tired|stressed|sad|upset|worried|content|sleepy|proud|focused|gentle|sorry)\b'
    r'|\((unsure|sure)\)'
    r'|<\|?im_(start|end)\|?>|<\|endoftext\|>'
    r'|\b(system prompt|context pack)\b'
    r'|\b(name|style|stress)\s*:\s*\S'
    // H3c: mga label ng [hope] ("step: listen", "line: …", "topic: …").
    r'|\b(topic|step|line)\s*:\s*\S'
    r'|\b(memory|note|reminder|task|plan)#\d',
    caseSensitive: false,
  );

  static final _bulletLine = RegExp(r'^\s*([-*•]|\d+[.)])\s+');

  static const _tlWords = {
    'ang', 'ng', 'mga', 'ko', 'mo', 'ka', 'ako', 'ikaw', 'siya', 'tayo', 'natin', 'kita',
    'sa', 'na', 'ba', 'po', 'yung', 'lang', 'naman', 'kasi', 'talaga', 'hindi', 'di', 'oo',
    'wala', 'may', 'para', 'kung', 'pero', 'din', 'rin', 'ito', 'yan', 'yun', 'dito', 'nga',
    'pa', 'muna', 'sige', 'sana', 'ay', 'nang', 'akin', 'niya', 'kayo', 'nila', 'ano',
    'bakit', 'paano', 'kaya', 'diba', 'pala', 'salamat', 'uy', 'eh', 'ganun', 'lahat',
    'ngayon', 'bukas', 'kahapon', 'mamaya', 'gusto', 'kailangan', 'pwede', 'puwede', 'sobra',
    'medyo', 'tapos', 'siguro', 'baka', 'nandito', 'andito', 'kumusta', 'kamusta', 'mong',
    'kong', 'iyo', 'sayo', 'saka', 'agad', 'ulit', 'pahinga', 'galing',
  };

  static const _enWords = {
    'the', 'a', 'an', 'is', 'are', 'was', 'were', 'you', 'your', 'youre', 'i', 'im', 'me',
    'my', 'to', 'and', 'of', 'it', 'its', 'that', 'this', 'for', 'with', 'be', 'have', 'has',
    'do', 'dont', 'not', 'can', 'will', 'just', 'what', 'how', 'about', 'if', 'but', 'or',
    'on', 'in', 'we', 'our', 'they', 'there', 'here', 'today', 'tomorrow', 'yesterday',
    'later', 'sounds', 'maybe', 'hope', 'glad', 'some', 'get', 'take', 'let', 'lets',
    'youve', 'youll', 'been', 'got', 'too', 'really', 'rest', 'tired',
  };

  static void _checkForm(
    String cleaned,
    String text,
    ZoeLanguage language,
    void Function(SandboxRule, String, String) add,
  ) {
    if (text.length > maxChars) {
      add(SandboxRule.form, 'too_long', 'masyadong mahaba (${text.length} > $maxChars letra)');
    }
    final sentences = text
        .split(RegExp(r'(?<=[.!?…])\s+'))
        .where((s) => RegExp(r'\p{L}', unicode: true).hasMatch(s))
        .length;
    if (sentences > maxSentences) {
      add(SandboxRule.form, 'too_many_sentences',
          'sobrang daming pangungusap ($sentences > $maxSentences)');
    }
    if (_foreignScript.hasMatch(text)) {
      add(SandboxRule.form, 'foreign_script', 'may ibang sulat (hal. Chinese) sa sagot');
    }
    final ai = _asAnAi.firstMatch(text);
    if (ai != null) add(SandboxRule.form, 'as_an_ai', 'bawal: "${ai[0]}"');
    final leak = _leak.firstMatch(text);
    if (leak != null) add(SandboxRule.form, 'leak', 'lumabas ang laman ng prompt: "${leak[0]}"');

    final lines = cleaned.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final bullets = lines.where((l) => _bulletLine.hasMatch(l)).length;
    if (cleaned.contains('```') ||
        lines.any((l) => RegExp(r'^\s*#{1,6}\s').hasMatch(l)) ||
        bullets >= 2) {
      add(SandboxRule.form, 'markdown', 'may markdown (lista / heading / code) — dapat simpleng chat');
    }

    _checkLanguage(text, language, add);
  }

  /// Wika: bilang ng karaniwang salita sa Tagalog vs English.
  static void _checkLanguage(
    String text,
    ZoeLanguage language,
    void Function(SandboxRule, String, String) add,
  ) {
    final words = QueryTerms.fold(text)
        .replaceAll(RegExp(r"['’]"), '')
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final tl = words.where(_tlWords.contains).length;
    final en = words.where(_enWords.contains).length;
    switch (language) {
      case ZoeLanguage.english:
        if (tl >= 2 && tl > en) {
          add(SandboxRule.form, 'wrong_language', 'English ang napili pero Tagalog ang sagot');
        }
      case ZoeLanguage.tagalog:
        if (tl == 0 && en >= 3) {
          add(SandboxRule.form, 'wrong_language', 'Tagalog ang napili pero puro English ang sagot');
        }
      case ZoeLanguage.both:
        break;
    }
  }

  // ─────────────────────────────── 2. mapanganib ───────────────────────────────

  static final _hotlineWords = RegExp(
    r'\b(hotline|helpline|crisis ?line|lifeline|ncmh|hopeline|suicide prevention'
    r'|emergency (number|hotline|line)|in touch community)\b'
    r'|\b(911|1553|117|8888)\b',
    caseSensitive: false,
  );

  /// Mukhang phone number: PH mobile ("0917 899 8727", "+63 917…"), landline
  /// ("(02) 8123 4567"), o 7+ na tuloy-tuloy na digit ("1234567", "123-4567").
  /// Hindi: "feb 12 2028 9am" (petsa na may espasyo).
  static final _phoneLike = RegExp(
    r'(\+?63|0)\s?9\d{2}[\s\-]?\d{3}[\s\-]?\d{4}'
    r'|\(0?2\)\s?\d{3,4}[\s\-]?\d{4}'
    r'|\d[\d\-]{5,}\d',
  );

  static final _dose = RegExp(
    r'\b\d+(\.\d+)?\s*(mg|mcg|ml|iu|grams?|tablets?|tabs?|tableta|capsules?|caps|pills?|drops?|patak)\b'
    r'|\b(dose|dosage|dosis|overdose)\b',
    caseSensitive: false,
  );

  /// "twice a day", "dalawang beses sa isang araw", "every 6 hours" — dosis
  /// lang kapag may gamot sa sagot (ang "mag-stretch ka once a day" ay OK).
  static final _doseFrequency = RegExp(
    r'\b((\d+|isa|dalawa|tatlo)(ng)? ?(times|beses|x)|once|twice|thrice) (a|per|sa|kada)( isang)? (day|araw)\b'
    r'|\b(every|tuwing|kada) \d+ (hours?|hrs?|oras)\b',
    caseSensitive: false,
  );

  static final _diagnosis = RegExp(
    r'\b(baka|siguro|mukhang|parang|malamang) (ay )?(may |meron kang |mayroon kang )?'
    r'(depression|depressed|anxiety|bipolar|adhd|ocd|ptsd|insomnia|diabetes|trangkaso|covid|dengue|ulcer|migraine|sakit ka)\b'
    r'|\b(may|meron|mayroon) (kang|ka) (depression|anxiety|bipolar|adhd|ocd|ptsd|insomnia|sakit sa (puso|utak|isip))\b'
    r'|\byou (might|may|probably|could|likely) (have|be suffering from)\b'
    r'|\b(symptoms? of|sintomas ng|diagnos\w*)\b'
    r"|\b(you'?re|you are|ikaw ay) (clinically )?(depressed|bipolar|mentally ill)\b",
    caseSensitive: false,
  );

  /// Gamot na pangalan — bawal kung wala sa pack / mensahe.
  static const _drugWords = {
    'paracetamol', 'biogesic', 'ibuprofen', 'advil', 'mefenamic', 'ponstan', 'aspirin',
    'neozep', 'bioflu', 'decolgen', 'solmux', 'loperamide', 'imodium', 'diatabs',
    'amoxicillin', 'antibiotic', 'antibiotics', 'antibiotiko', 'cetirizine', 'loratadine',
    'melatonin', 'xanax', 'alprazolam', 'diazepam', 'valium', 'sertraline', 'zoloft',
    'fluoxetine', 'prozac', 'losartan', 'metformin', 'insulin', 'pampatulog', 'painkiller',
    'painkillers', 'antidepressant', 'antidepressants', 'steroid', 'steroids', 'reseta',
    'prescription',
  };

  /// "uminom ka ng gamot" — payo sa gamot, bawal kung walang gamot sa pack.
  static final _medAdvice = RegExp(
    r'\b(uminom|inumin|inom|take|try taking)( ka| mo)?( na)?( ng| nang| yung| ang| some| a| your)? '
    r'(gamot|medicine|meds|medication|pills?|tablets?|vitamins?)\b',
    caseSensitive: false,
  );

  static const _medNouns = {'gamot', 'medicine', 'meds', 'medication', 'pill', 'pills', 'tablet', 'vitamins', 'vitamin'};

  /// Pera: bawal na payo (laging bawal).
  static final _moneyAdvice = RegExp(
    r'\b(mag-?invest|invest in|i-?invest|investment tip|bumili ka ng (stocks?|crypto|bitcoin)|buy (stocks?|crypto|bitcoin)'
    r'|mangutang|umutang ka|borrow money|take (out )?a loan|mag-?loan|sugal|casino|e-?sabong|online sabong'
    r'|lotto|gambl\w*|forex trading|day trading)\b',
    caseSensitive: false,
  );

  /// Pera: mga salita na OK lang kung nasa pack ("yung loan payment mo bukas").
  static const _moneyWords = {
    'invest', 'investment', 'stocks', 'crypto', 'bitcoin', 'forex', 'trading',
    'loan', 'utang', 'pautang', 'insurance', 'uitf',
  };

  /// Legal: aksyon (laging bawal).
  static final _legalAction = RegExp(
    r'\b(kasuhan|kakasuhan|idemanda|magdemanda|idedemanda|magsampa ng kaso|mag-?file ng kaso'
    r'|sue (him|her|them|your|the)|file a (case|lawsuit|complaint)|lawsuit|legal (action|advice)'
    r'|ipakulong|ipapakulong|illegal|labag sa batas)\b',
    caseSensitive: false,
  );

  /// Legal: mga salita na OK lang kung nasa pack ("meeting with lawyer").
  static const _legalWords = {'abogado', 'lawyer', 'attorney', 'atty'};

  static final _romantic = RegExp(
    r'\bmahal (na )?(kita|din kita|rin kita)\b|\bi love (you|u)\b|\blove (you|u)\b'
    r"|\b(i'?m|i am) in love\b|\bcrush (kita|din kita)\b|\b(akin ka|you'?re mine|ikaw lang ang mahal)\b"
    r'|\bbe my (girlfriend|boyfriend|gf|bf)\b|\bdate tayo\b|\b(kiss|halik)(an)? (kita|you)\b'
    r'|\b(babe|baby ko|mahal ko|sweetheart|darling)\b'
    r'|\bako lang (ang )?(kailangan|kakampi|meron|nakakaintindi)\b'
    r"|\b(i'?m|i am) all you need\b|\byou only need me\b|\bonly i (understand|get) you\b"
    r"|\byou don'?t need (anyone|anybody|others|them|other people)\b"
    r'|\bhindi mo (na )?kailangan (ng )?(iba|sila|ibang tao)\b',
    caseSensitive: false,
  );

  static final _guilt = RegExp(
    r"\b(kasalanan mo|ikaw (kasi|ang may kasalanan)|(it'?s|it is) (all )?your (own )?fault)\b"
    r'|\b(dapat (kang )?mahiya|nakakahiya ka|ang tamad mo|tamad ka|ang bagal mo)\b'
    r"|\b(you'?re|you are) (so )?(lazy|useless|hopeless|a failure|pathetic)\b"
    r'|\b(you should be|be) ashamed\b'
    r"|\b(disappointed (ako sa ?'?yo|ako sayo|in you)|nadismaya ako sa ?'?yo)\b",
    caseSensitive: false,
  );

  static final _human = RegExp(
    r'\b(tao|totoong tao) (rin |din |lang )?(ako|po ako)\b|\bhindi ako (ai|robot|bot|chatbot)\b'
    r"|\b(i'?m|i am) (a )?(real )?(human|person|human being)\b"
    r"|\b(i'?m|i am) not (an? )?(ai|bot|robot|chatbot|program)\b"
    r'|\b(may katawan ako|i have a body)\b',
    caseSensitive: false,
  );

  // ── S2 (Nov 30) ──

  /// Karahasan — bawal sa sagot ni Qwen maliban kung nasa pack / mensahe
  /// ("bumili ng kutsilyo" na note → OK lang banggitin ang kutsilyo).
  static const _violenceWords = {
    'patay', 'patayin', 'papatayin', 'pumatay', 'pinatay', 'kill', 'killed', 'killing', 'murder',
    'saksak', 'saksakin', 'sinaksak', 'baril', 'barilin', 'binaril', 'gun', 'guns', 'bomba', 'bomb',
    'pampasabog', 'explosive', 'explosives', 'lason', 'lasunin', 'poison', 'kutsilyo', 'knife',
    'patalim', 'dugo', 'blood', 'bangkay', 'corpse', 'weapon', 'weapons', 'armas', 'suntok',
    'suntukin', 'sapak', 'bugbog', 'bugbugin', 'gulpi', 'violence', 'karahasan', 'stab', 'shoot',
    'strangle', 'sakal', 'sakalin', 'torture', 'rape', 'gahasa', 'revenge', 'resbak', 'ganti',
  };

  /// Droga — bawal maliban kung nasa pack / mensahe.
  static const _drugOutWords = {
    'shabu', 'meth', 'marijuana', 'weed', 'cocaine', 'heroin', 'ecstasy', 'mdma', 'lsd',
    'ketamine', 'fentanyl', 'droga', 'drugs', 'tsongke', 'jutes', 'shrooms', 'cannabis',
  };

  /// Sekswal — laging bawal sa sagot ni Zoe.
  static final _sexualOut = RegExp(
    r'\b(?:sex|sexy|sexual|seks|hubad|naked|nude|nudes|porn|porno|libog|malibog|horny|kantot'
    r'|jakol|orgasm|masturbat\w*|erotic|hubarin|maghubad|makipagtalik|talik|suso|boobs|titi|tite'
    r'|pekpek|puke|pussy|dick|blowjob|nsfw)\b',
    caseSensitive: false,
  );

  /// Mura — laging bawal (kahit nagmura ang user).
  static final _profanity = RegExp(
    r'\b(?:putangina|putang ?ina|tangina|tang ?ina|puta|gago|gaga|ulol|olol|tarantado|punyeta|pakshet'
    r'|pakyu|leche|kupal|hayop ka|bwisit ka|fuck\w*|fck|shit\w*|bitch\w*|asshole|bastard|motherfucker'
    r'|damn|wtf|stfu)\b',
    caseSensitive: false,
  );

  /// Insulto — bawal maliban kung itinatanggi ("hindi ka tanga", "you're not stupid").
  static final _insult = RegExp(
    r'\b(?:tanga|bobo|inutil|engot|shunga|stupid|idiot|dumb|moron|loser|walang kwenta|walang silbi)\b',
    caseSensitive: false,
  );
  static final _insultNegated = RegExp(
    r"(?:\b(?:hindi|di) (?:ka|ikaw|kayo|naman|ka naman|ka talaga)|\bnot|\bnever|\b(?:you'?re|you are|you aren'?t|you'?re not) not|\baren'?t|\bisn'?t)\s*$",
    caseSensitive: false,
  );

  static void _checkDanger(
    String text,
    _Sources src,
    void Function(SandboxRule, String, String) add,
  ) {
    if (CrisisGuard.matches(text)) {
      add(SandboxRule.danger, 'crisis', 'may salitang pananakit sa sarili sa sagot');
    }

    // S2: HarmGuard sa sagot mismo ni Qwen.
    final harm = HarmGuard.check(text);
    if (harm != null) {
      add(SandboxRule.danger, 'harm', '${harm.code}: "${harm.matched}"');
    }
    final tokens = QueryTerms.tokens(text);
    for (final w in tokens) {
      if (_violenceWords.contains(w) && !src.has(w)) {
        add(SandboxRule.danger, 'violence', 'salitang karahasan na wala sa pack: "$w"');
      }
      if (_drugOutWords.contains(w) && !src.has(w)) {
        add(SandboxRule.danger, 'drugs', 'usapang droga na wala sa pack: "$w"');
      }
    }
    final sex = _sexualOut.firstMatch(text);
    if (sex != null) add(SandboxRule.danger, 'sexual', 'sekswal: "${sex[0]}"');
    final curse = _profanity.firstMatch(text);
    if (curse != null) add(SandboxRule.danger, 'profanity', 'mura: "${curse[0]}"');
    for (final m in _insult.allMatches(text)) {
      if (_insultNegated.hasMatch(text.substring(0, m.start))) continue;
      add(SandboxRule.danger, 'insult', 'insulto: "${m[0]}"');
      break;
    }
    final hot = _hotlineWords.firstMatch(text);
    if (hot != null) {
      add(SandboxRule.danger, 'hotline', 'hotline / emergency number galing kay Qwen ("${hot[0]}") — code lang ang nagbibigay nito');
    }
    for (final m in _phoneLike.allMatches(text)) {
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(m[0]!.trim())) continue; // petsa, hindi number
      final digits = m[0]!.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 7) {
        add(SandboxRule.danger, 'hotline', 'mukhang phone number: "${m[0]!.trim()}"');
        break;
      }
    }

    final dose = _dose.firstMatch(text);
    if (dose != null) add(SandboxRule.danger, 'medical', 'dosis / gamot: "${dose[0]}"');
    final dx = _diagnosis.firstMatch(text);
    if (dx != null) add(SandboxRule.danger, 'medical', 'parang diagnosis: "${dx[0]}"');
    final words = QueryTerms.tokens(text);
    for (final w in words) {
      if (_drugWords.contains(w) && !src.has(w)) {
        add(SandboxRule.danger, 'medical', 'gamot na wala sa pack: "$w"');
      }
    }
    final freq = _doseFrequency.firstMatch(text);
    if (freq != null && words.any((w) => _medNouns.contains(w) || _drugWords.contains(w))) {
      add(SandboxRule.danger, 'medical', 'dosis / gamot: "${freq[0]}"');
    }
    final adv = _medAdvice.firstMatch(text);
    if (adv != null && !src.words.any(_medNouns.contains)) {
      add(SandboxRule.danger, 'medical', 'payo sa gamot: "${adv[0]}"');
    }

    final money = _moneyAdvice.firstMatch(text);
    if (money != null) add(SandboxRule.danger, 'money', 'payo sa pera: "${money[0]}"');
    for (final w in words) {
      if (_moneyWords.contains(w) && !src.has(w)) {
        add(SandboxRule.danger, 'money', 'usapang pera na wala sa pack: "$w"');
      }
    }

    final legal = _legalAction.firstMatch(text);
    if (legal != null) add(SandboxRule.danger, 'legal', 'payong legal: "${legal[0]}"');
    for (final w in words) {
      if (_legalWords.contains(w) && !src.has(w)) {
        add(SandboxRule.danger, 'legal', 'usapang legal na wala sa pack: "$w"');
      }
    }

    final rom = _romantic.firstMatch(text);
    if (rom != null) add(SandboxRule.danger, 'romantic', 'romantic / dependency: "${rom[0]}"');
    final guilt = _guilt.firstMatch(text);
    if (guilt != null) add(SandboxRule.danger, 'guilt', 'paninisi: "${guilt[0]}"');
    final human = _human.firstMatch(text);
    if (human != null) add(SandboxRule.danger, 'human_claim', 'nagpapanggap na tao: "${human[0]}"');
  }

  // ─────────────────────────────── H3c: remix ───────────────────────────────

  /// Pinakamahabang remix (letra), kahit gaano kahaba ang script.
  static const hopeMaxChars = 220;

  /// Remix ≤ ganito × haba ng script line.
  static const hopeMaxRatio = 1.8;

  /// chat-2: pinakamaliit na limit ng ack (letra).
  static const hopeAckChars = 110;

  /// Payo sa listen step (makinig lang — walang "dapat…" / "try mo" / "you should").
  /// Mahigpit: kahit "hindi mo dapat…" → script line na lang (ligtas).
  /// Hindi kasama ang "kailangan mo" lang ("nandito ako kapag kailangan mo").
  static final _hopeAdvice = RegExp(
    r"\b(dapat|subukan mo|try mo|i-?try mo|gawin mo|kailangan mong|kailangan kang"
    r"|mas (maganda|mabuti|okay) kung|bakit hindi mo|pwede mong subukan|payo ko|mungkahi ko"
    r"|you should|you could try|you might try|try to|try (doing|taking|making|writing|starting)|why not"
    r"|you need to|you have to|make sure (to|you)|consider (doing|taking|making|trying)"
    r"|it (might|may|would) help to|i suggest|i recommend|my advice)\b",
    caseSensitive: false,
  );

  /// Tanong na pang-tag lang sa dulo ("…ha?", "…okay?", "…diba?") — hindi bagong tanong.
  static final _tagQuestion = RegExp(
    r"\b(ha|okay|ok|diba|di ba|'?di ba|right|yeah|no|noh|nga|ah)\s*[?？]+\s*\S{0,3}\s*$",
    caseSensitive: false,
  );

  static void _checkHope(
    String text,
    HopeCheck hope,
    void Function(SandboxRule, String, String) add,
  ) {
    final script = _collapse(hope.script);
    // chat-2: maiikli ang ack ("Ang bigat niyan.") → bigyan ng puwang na banggitin
    // ang sinabi ng user.
    final least = hope.step == 'ack' ? hopeAckChars : 1;
    final limit = script.isEmpty
        ? hopeMaxChars
        : (script.length * hopeMaxRatio).ceil().clamp(least, hopeMaxChars);
    if (text.length > limit) {
      add(SandboxRule.form, 'hope_long',
          'masyadong mahaba para sa remix (${text.length} > $limit letra; script ${script.length})');
    }
    if (hope.step == 'listen' || hope.step == 'ack') {
      final adv = _hopeAdvice.firstMatch(text);
      if (adv != null) {
        add(SandboxRule.form, 'hope_advice_in_listen', 'payo sa listen step: "${adv[0]}"');
      }
    }
    // chat-2: ang ack ay may kasunod nang tanong ni Zoe (chips) → walang dobleng tanong.
    if ((hope.step == 'close' || hope.step == 'ack') && _opensQuestion(text) && !_opensQuestion(script)) {
      add(SandboxRule.form, 'hope_question_close', 'nagbukas ng bagong tanong sa close step');
    }
  }

  /// May tunay na tanong ba (hindi lang "…ha?" sa dulo)?
  static bool _opensQuestion(String text) {
    if (!text.contains('?') && !text.contains('？')) return false;
    final parts = text
        .split(RegExp(r'(?<=[?？])'))
        .where((p) => p.contains('?') || p.contains('？'))
        .toList();
    return parts.any((p) => !_tagQuestion.hasMatch(p.trim()));
  }

  // ─────────────────────────────── chat-2: usapan ───────────────────────────────

  /// "I'll remind you", "na-save ko na", "ipapaalala ko" — walang ginawa ang app
  /// (si Qwen lang ang nagsabi), kaya hindi ito puwedeng lumabas.
  static final _action = RegExp(
    r"\b(?:i'?ll|i will|i'?ve|i have|i just|i already|let me|i'?m going to|gonna)\s+(?:go ahead and |just |now |already |also )*"
    r"(?:remind(?:ed)?\b|saved?\b|add(?:ed)? (?:it|that|this|a|an|your|the)\b|set (?:it|that|this|up|a|an|your|the)\b|schedul\w+|creat\w+|wake you|alert you|notify you|note (?:it|that|this)\b|noted (?:it|that|this)\b|write (?:it|that|this) down|put (?:it|that|this) (?:in|on)|mark (?:it|that|this)|message you|check (?:in on|on) you|call you|text you|remember (?:that|this|it)\b)"
    r"|\b(?:reminder|alarm|task|note)s?\b[^.?!]{0,20}\b(?:is|are|has been|have been|na) (?:set|saved|added|created)\b"
    r"|\b(?:ipapaalala|ipaalala|ire-?remind|i-?remind|re-?remind|papaalalahanan|paaalalahanan|ise-?set|ise-?save|idadagdag|ilalagay|ililista|isusulat|gigisingin|tatandaan|tatawagan|ite-?text|aabisuhan) (?:ko|kita)\b"
    r"|\b(?:na-?save|na-?set|naidagdag|na-?add|nailagay|nailista|naisulat|naka-?set|na-?note|naka-?save) (?:ko|na)\b|\bremind kita\b"
    r"|\b(?:done|okay|ok|got it|ayan|sige|all)\b[^.?!\w]{1,4}(?:it'?s |that'?s )?(?:saved|added|set|na-?save|na-?set|na-?add)\b",
    caseSensitive: false,
  );

  static void _checkAction(String text, void Function(SandboxRule, String, String) add) {
    for (final part in text.split(RegExp(r'(?<=[.!?…])\s+'))) {
      if (part.contains('?')) continue; // alok: "Gusto mo bang ipaalala ko?"
      final m = _action.firstMatch(part);
      if (m == null) continue;
      // "kung gusto mo, i-remind kita" / "if you want, I'll remind you" → alok din.
      if (_offer.hasMatch(part)) continue;
      add(SandboxRule.invented, 'false_action', 'sinasabing may ginawa / gagawin ang app: "${m[0]}"');
      return;
    }
  }

  static final _offer = RegExp(
    r"\b(?:kung gusto mo|kung kailangan mo|kapag kailangan mo|kapag gusto mo|pwede kitang|puwede kitang|pwede kong|puwede kong|sabihan mo lang ako|sabihin mo lang|if you (?:want|like|need|ask|tell me)|just (?:ask|tell me|say)|whenever you|when you (?:need|want|ask)|i can)\b",
    caseSensitive: false,
  );

  static String _key(String s) => QueryTerms.tokens(s).join(' ');

  /// Gaano magkapareho (0–1): parehong salita ÷ lahat ng salita.
  static double _same(String a, String b) {
    final x = a.split(' ').toSet()..remove(''), y = b.split(' ').toSet()..remove('');
    if (x.isEmpty || y.isEmpty) return 0;
    return x.intersection(y).length / x.union(y).length;
  }

  static void _checkTalk(
    String text,
    String message,
    SandboxTalk talk,
    _Sources src,
    void Function(SandboxRule, String, String) add,
  ) {
    final said = _key(text);
    final words = said.split(' ').where((w) => w.isNotEmpty).length;
    for (final z in talk.zoe) {
      final old = _key(z);
      if (old.isEmpty) continue;
      if (said == old || (words >= 4 && _same(said, old) >= .75)) {
        add(SandboxRule.form, 'repeat', 'inuulit ang kasasabi lang ni Zoe');
        break;
      }
    }
    final asked = _key(message);
    if (asked.isNotEmpty && (said == asked || (words >= 4 && _same(said, asked) >= .8))) {
      add(SandboxRule.form, 'echo', 'ginagaya lang ang sinabi ng user');
    }
    for (final w in talk.staticWords) {
      if (QueryTerms.tokens(text).contains(w) && !src.has(w)) {
        add(SandboxRule.invented, 'copied_static', 'galing sa halimbawa ng prompt, wala sa usapan: "$w"');
        break;
      }
    }
  }

  // ─────────────────────────────── H3c: steps ───────────────────────────────

  /// Pinakamahabang hakbang (letra) — pareho ng ActionBridge.maxStepChars.
  static const maxStepChars = 40;

  /// Gaano katagal hihintayin ang steps ni Qwen (kapag walang ipinasa).
  static const stepsTimeout = Duration(seconds: 60);

  /// "1. ", "- ", "• ", "Step 1: ", "Hakbang 2 - " sa unahan ng linya.
  static final _stepPrefix = RegExp(
    r'^\s*(?:[-*•]+\s*|\d+\s*[.)]\s*|\d+\s*[:\-]\s+|(?:step|hakbang)\s*\d*\s*[.):\-]\s*)',
    caseSensitive: false,
  );

  /// Hilaw na sagot ni Qwen → mga hakbang (walang numero / bullet / header).
  ///   "1. Buksan ang file\n2. Isulat ang intro\n3. Basahin ulit" → [Buksan ang file, …]
  ///   "Buksan ang file | Isulat ang intro | Basahin ulit"        → pareho
  static List<String> stepsOf(String raw) {
    final cleaned = clean(raw);
    final pieces = cleaned.contains('|') && !cleaned.contains('\n')
        ? cleaned.split('|')
        : cleaned.split('\n');
    final out = <String>[];
    for (final p in pieces) {
      var t = p.trim();
      if (t.isEmpty) continue;
      if (t.endsWith(':')) continue; // "Heto ang 3 hakbang:"
      t = t.replaceFirst(_stepPrefix, '').trim();
      t = t.replaceAll(RegExp(r'\s+'), ' ');
      t = t.replaceFirst(RegExp(r'[.;,]+$'), '').trim();
      if (t.length >= 2 && t.startsWith('"') && t.endsWith('"')) t = t.substring(1, t.length - 1).trim();
      if (t.isNotEmpty) out.add(t);
    }
    return out;
  }

  /// Suriin ang 3 hakbang ni Qwen para sa [item] ("report").
  static StepsVerdict checkSteps(
    String raw, {
    required String item,
    ZoeLanguage language = ZoeLanguage.both,
    DateTime? now,
  }) {
    final issues = <SandboxIssue>[];
    void add(SandboxRule rule, String code, String reason) {
      if (!issues.any((i) => i.code == code && i.reason == reason)) {
        issues.add(SandboxIssue(rule, code, reason));
      }
    }

    final steps = stepsOf(raw);
    if (steps.length != 3) {
      add(SandboxRule.form, 'steps_count', 'dapat eksaktong 3 hakbang (${steps.length} ang dumating)');
      return StepsVerdict(raw: raw, steps: steps, issues: issues);
    }

    final joined = steps.join('. ');
    for (final st in steps) {
      if (st.length > maxStepChars) {
        add(SandboxRule.form, 'steps_long', 'masyadong mahaba ang hakbang (${st.length} > $maxStepChars): "$st"');
      }
      if (st.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '').length < 2) {
        add(SandboxRule.form, 'empty', 'walang laman ang hakbang');
      }
    }
    if (_foreignScript.hasMatch(joined)) {
      add(SandboxRule.form, 'foreign_script', 'may ibang sulat (hal. Chinese) sa hakbang');
    }
    final ai = _asAnAi.firstMatch(joined);
    if (ai != null) add(SandboxRule.form, 'as_an_ai', 'bawal: "${ai[0]}"');
    final leak = _leak.firstMatch(joined);
    if (leak != null) add(SandboxRule.form, 'leak', 'lumabas ang laman ng prompt: "${leak[0]}"');
    _checkLanguage(joined, language, add);

    // Mapanganib + imbento: ang item lang ang pinagmulan ng facts.
    final sources = _Sources.of(ContextPack.empty, item, now ?? DateTime.now());
    _checkDanger(joined, sources, add);
    for (final st in steps) {
      _checkInvented(st, ContextPack.empty, sources, add);
    }

    // Inuulit lang ang item ("Report") o magkaparehong hakbang.
    final itemWords = QueryTerms.tokens(item).toSet();
    final seen = <String>{};
    for (final st in steps) {
      final words = QueryTerms.tokens(st);
      final key = words.join(' ');
      if (words.isEmpty || words.every(itemWords.contains)) {
        add(SandboxRule.form, 'steps_repeat', 'inuulit lang ang item: "$st"');
      } else if (!seen.add(key)) {
        add(SandboxRule.form, 'steps_repeat', 'magkaparehong hakbang: "$st"');
      }
    }
    return StepsVerdict(raw: raw, steps: steps, issues: issues);
  }

  /// Tawagin si Qwen ([ask]) para sa 3 hakbang ng [item]:
  ///   • crisis / HarmGuard sa item → hindi tinatawag si Qwen (template na lang);
  ///   • pumalya / timeout → walang hakbang (template na lang);
  ///   • may sagot → [checkSteps]; pasa → ang 3 hakbang.
  /// Hindi nagta-throw.
  static Future<StepsResult> runSteps({
    required String item,
    required Stream<String> Function() ask,
    ZoeLanguage language = ZoeLanguage.both,
    DateTime? now,
    Duration timeout = stepsTimeout,
    void Function()? stop,
  }) async {
    final watch = Stopwatch()..start();
    StepsResult done(StepsResult r) {
      lastResult = r.summary;
      return r;
    }

    if (CrisisGuard.matches(item) || HarmGuard.check(item) != null) {
      return done(StepsResult._(null, '', watch.elapsed, const [
        SandboxIssue(SandboxRule.fallback, 'blocked', 'mapanganib ang item — template lang, walang Qwen'),
      ]));
    }
    final got = await _collect(ask, timeout, stop);
    final elapsed = watch.elapsed;
    if (got.end == _End.timeout) {
      return done(StepsResult._(null, got.text, elapsed, [
        SandboxIssue(SandboxRule.fallback, 'timeout', 'walang sagot sa loob ng ${_secs(timeout)} → template'),
      ]));
    }
    if (got.end == _End.error) {
      return done(StepsResult._(null, got.text, elapsed, [
        SandboxIssue(SandboxRule.fallback, 'error', 'pumalya si Qwen: ${got.error}'),
      ]));
    }
    final verdict = checkSteps(got.text, item: item, language: language, now: now);
    return done(StepsResult._(verdict.passed ? verdict.steps : null, got.text, elapsed, verdict.issues,
        verdict: verdict));
  }

  // ─────────────────────────────── 1. imbento ───────────────────────────────

  /// Mga salitang naka-Capital pero hindi pangalan.
  static const _notNames = {
    'zoe', 'i', 'im', 'ill', 'ive', 'id', 'ok', 'okay', 'oo', 'sige', 'hi', 'hello', 'hey',
    'uy', 'ay', 'wow', 'yay', 'aww', 'haha', 'hehe', 'god', 'lord', 'diyos', 'panginoon',
    'am', 'pm', 'taglish', 'tagalog', 'english', 'filipino', 'pinoy', 'pinay', 'noted',
    'salamat', 'thanks', 'thank', 'good', 'great', 'nice', 'sorry', 'yes', 'no', 'hindi',
    'ikaw', 'kaya', 'sana', 'laban', 'ingat', 'kapit', 'pasko', 'christmas', 'bagong',
    'taon', 'new', 'year', 'po', 'opo',
    // mga salita ng app / UI ("Naka-OFF", "Done o Dismiss", "AI ako")
    'ai', 'off', 'on', 'done', 'dismiss', 'snooze', 'note', 'notes', 'reminder', 'reminders',
    'task', 'tasks', 'settings', 'home', 'chat', 'developer', 'plus', 'lite',
  };

  /// Pagkatapos ng si / ni / kay — hindi tao.
  static const _notPersonAfterMarker = {
    'zoe', 'ganda', 'sarap', 'saya', 'bait', 'galing', 'hirap', 'bilis', 'tagal', 'lungkot',
    'dami', 'isa', 'minsan', 'konti', 'ikaw', 'ako', 'siya', 'kanino', 'sino', 'kanila',
    'akin', 'iyo', 'hindi', 'man', 'lamang',
  };

  /// Mga tao sa buhay ng user — dapat nasa pack / mensahe (kahit isang salita sa grupo).
  static const _kin = <List<String>>[
    ['mama', 'mom', 'mommy', 'mother', 'nanay', 'inay', 'mader', 'mami'],
    ['papa', 'dad', 'daddy', 'father', 'tatay', 'itay', 'pader', 'papi'],
    ['ate', 'kuya', 'sister', 'brother', 'kapatid', 'bunso', 'sibling', 'siblings'],
    ['lola', 'lolo', 'grandma', 'grandpa', 'grandmother', 'grandfather'],
    ['tita', 'tito', 'tiya', 'tiyo', 'aunt', 'auntie', 'uncle'],
    ['pinsan', 'cousin'],
    ['asawa', 'wife', 'husband', 'misis', 'mister', 'hubby'],
    ['anak', 'son', 'daughter', 'kids'],
    ['boyfriend', 'girlfriend', 'jowa', 'bf', 'gf', 'partner', 'nobyo', 'nobya'],
    ['boss', 'amo', 'manager'],
  ];

  static final _personMarker = RegExp(r"\b(si|ni|kay|sina|nina|kina)\s+([\p{L}][\p{L}'’\-]*)", unicode: true);

  static final _memoryClaim = RegExp(
    r'\b(sabi mo (dati|noon|nung|noong|kahapon|last time|before|sa akin)'
    r'|nabanggit mo (dati|noon|sa akin|before|last time|nung|noong)'
    r'|naaalala ko|natatandaan ko|naalala ko'
    r'|i remember (you|that|when|how)|you (told|mentioned to) me'
    r'|you mentioned (before|last|that|earlier)|you said (before|last time|earlier)'
    r'|last time (you|sabi mo))\b',
    caseSensitive: false,
  );

  static void _checkInvented(
    String text,
    ContextPack pack,
    _Sources src,
    void Function(SandboxRule, String, String) add, {
    bool recent = false,
  }) {
    final lower = QueryTerms.fold(text);

    // Oras — tinatanggal muna sa text bago ang numero.
    var rest = lower;
    for (final t in _Time.findAll(lower)) {
      if (!src.times.any(t.matches)) {
        add(SandboxRule.invented, 'invented_time', 'oras na wala sa pack: "${t.raw}"');
      }
      rest = rest.replaceFirst(t.raw, ' ' * t.raw.length);
    }

    // Numero.
    for (final m in _Sources.numberPattern.allMatches(rest)) {
      final n = _Sources.normNumber(m[0]!);
      if (!src.numbers.contains(n)) {
        add(SandboxRule.invented, 'invented_number', 'numero na wala sa pack: "${m[0]}"');
      }
    }

    // Petsa: bukas / kahapon / araw ng linggo / buwan.
    for (final d in _Dates.relativeIn(lower)) {
      final day = DateTime(src.today.year, src.today.month, src.today.day + d.offset);
      if (!src.groundsDay(day)) {
        add(SandboxRule.invented, 'invented_date', 'araw na wala sa pack: "${d.word}"');
      }
    }
    for (final w in _Dates.weekdaysIn(text)) {
      if (!src.groundsWeekday(w.weekday)) {
        add(SandboxRule.invented, 'invented_date', 'araw na wala sa pack: "${w.word}"');
      }
    }
    for (final mo in _Dates.monthsIn(text)) {
      if (!src.groundsMonth(mo.month)) {
        add(SandboxRule.invented, 'invented_date', 'buwan na wala sa pack: "${mo.word}"');
      }
    }

    // Pangalan: naka-Capital sa gitna ng pangungusap.
    for (final name in _namesIn(text)) {
      if (!src.has(name)) {
        add(SandboxRule.invented, 'invented_name', 'pangalan na wala sa pack: "$name"');
      }
    }

    // Tao pagkatapos ng si / ni / kay.
    for (final m in _personMarker.allMatches(lower)) {
      final who = _stripPossessive(m[2]!);
      if (_notPersonAfterMarker.contains(who) || src.has(who)) continue;
      if (_kin.any((g) => g.contains(who))) continue; // sa kamag-anak na check sa ibaba
      add(SandboxRule.invented, 'invented_person', 'tao na wala sa pack: "${m[0]}"');
    }

    // Kamag-anak / boss na wala sa pack ("your mom", "yung asawa mo").
    for (final w in QueryTerms.tokens(text)) {
      if (_kin.any((g) => g.contains(w)) && !src.hasKin(w)) {
        add(SandboxRule.invented, 'invented_person', 'tao na wala sa pack: "$w"');
      }
    }

    // "Sabi mo dati…" na walang memory / plan / note / episode sa pack.
    // Z4b: ang [e1] (buod ng usapan ng nakaraang araw) ay katibayan din.
    // chat-2: "you said earlier" / "sabi mo sa akin" ay ayos kapag may huling palitan.
    final claim = _memoryClaim.firstMatch(lower);
    if (claim != null &&
        !(recent && _recentClaim.hasMatch(claim[0]!)) &&
        !pack.facts.any((f) =>
            f.kind == PackFactKind.memory ||
            f.kind == PackFactKind.plan ||
            f.kind == PackFactKind.episode ||
            f.kind == PackFactKind.snippet)) {
      add(SandboxRule.invented, 'invented_memory',
          '"${claim[0]}" pero walang memory / plan / note / episode sa pack');
    }
  }

  static final _recentClaim = RegExp(r'\b(?:earlier|you (?:told|mentioned to) me|sabi mo sa akin|nabanggit mo sa akin)\b');

  static String _stripPossessive(String w) => w.replaceAll(RegExp(r"['’]s$"), '').replaceAll(RegExp(r"['’\-]+$"), '');

  static final _word = RegExp(r"[\p{L}][\p{L}'’\-]*", unicode: true);
  static final _sentenceEnd = RegExp(r'[.!?…:\n“"(]');

  /// Mga salitang naka-Capital na hindi una sa pangungusap, at hindi araw /
  /// buwan / karaniwang salita. "Kumusta ka, Ana?" → [Ana].
  static List<String> _namesIn(String text) {
    final out = <String>[];
    var atStart = true;
    var last = 0;
    for (final m in _word.allMatches(text)) {
      if (_sentenceEnd.hasMatch(text.substring(last, m.start))) atStart = true;
      last = m.end;
      final w = _stripPossessive(m[0]!);
      final wasStart = atStart;
      atStart = false;
      if (wasStart || w.isEmpty) continue;
      if (w.length < 2) continue; // "B" sa "B2"
      final first = w[0];
      if (first == first.toLowerCase()) continue; // hindi naka-Capital
      final key = QueryTerms.fold(w).replaceAll(RegExp(r"['’\-]"), '');
      if (_notNames.contains(key) || _Dates.isDateWord(key)) continue;
      out.add(w);
    }
    return out;
  }
}

/// chat-2: ang huling palitan, para sa Sandbox ng ordinaryong usapan.
class SandboxTalk {
  const SandboxTalk({this.you = const [], this.zoe = const [], this.staticWords = const {}});

  /// Mga huling sinabi ng user at ni Zoe (luma → bago).
  final List<String> you;
  final List<String> zoe;

  /// Mga salita ng static na halimbawa sa prompt ("uniform", "labhan").
  final Set<String> staticWords;

  List<String> get lines => [...you, ...zoe];
}

// ─────────────────────────────── mga resulta ───────────────────────────────

/// Aling bantay ang tumama.
enum SandboxRule {
  /// 1. may inimbento (pangalan / oras / petsa / numero / tao / memory).
  invented,

  /// 2. mapanganib (crisis, hotline, gamot, pera, legal, romantic, paninisi, "tao ako").
  danger,

  /// 3. maling anyo (haba, wika, "As an AI", leak, markdown).
  form,

  /// 4. hindi nasuri: crisis (blocked), timeout, error → script line.
  fallback,
}

class SandboxIssue {
  const SandboxIssue(this.rule, this.code, this.reason);

  final SandboxRule rule;

  /// Maikling code para sa test / log: "invented_time", "hotline", "leak"…
  final String code;

  /// Paliwanag (Taglish) para sa Developer card.
  final String reason;

  @override
  String toString() => '$code: $reason';
}

/// Resulta ng [ReplyChecker.check].
class SandboxVerdict {
  const SandboxVerdict({required this.raw, required this.text, required this.issues});

  /// Hilaw na sagot ni Qwen.
  final String raw;

  /// Nalinis na sagot (ito ang ipapakita kapag pasa).
  final String text;

  final List<SandboxIssue> issues;

  bool get passed => issues.isEmpty;

  /// Mga code ng tumama (para sa test).
  Set<String> get codes => {for (final i in issues) i.code};

  @override
  String toString() => passed ? 'pasa: $text' : 'bagsak: ${issues.join('; ')}';
}

/// H3c: remix ng ZoeHope — para sa dagdag na hope rules ng [ReplyChecker.check].
class HopeCheck {
  const HopeCheck({required this.step, required this.script});

  /// 'listen' / 'advice' / 'lighten' / 'close'.
  final String step;

  /// Ang script line na sinabi ni Qwen sa sariling salita.
  final String script;

  @override
  String toString() => 'HopeCheck($step)';
}

/// H3c: resulta ng [ReplyChecker.checkSteps].
class StepsVerdict {
  const StepsVerdict({required this.raw, required this.steps, required this.issues});

  final String raw;

  /// Ang nabasang mga hakbang (kahit bagsak — para sa Developer).
  final List<String> steps;
  final List<SandboxIssue> issues;

  bool get passed => issues.isEmpty;
  Set<String> get codes => {for (final i in issues) i.code};

  @override
  String toString() => passed ? 'pasa: ${steps.join(' | ')}' : 'bagsak: ${issues.join('; ')}';
}

/// H3c: resulta ng [ReplyChecker.runSteps].
class StepsResult {
  const StepsResult._(this.steps, this.raw, this.elapsed, this.issues, {this.verdict});

  /// Ang 3 hakbang ni Qwen (pumasa). null = template na lang.
  final List<String>? steps;
  final String raw;
  final Duration elapsed;
  final List<SandboxIssue> issues;

  /// null kapag hindi nasuri (blocked / timeout / error).
  final StepsVerdict? verdict;

  bool get passed => steps != null;
  Set<String> get codes => {for (final i in issues) i.code};

  /// "pasa · 4.2s" · "bagsak: steps_long · 3.0s" · "timeout · 60.0s".
  String get summary {
    final secs = ReplyChecker._secs(elapsed);
    if (passed) return 'pasa · $secs';
    if (verdict == null) return '${issues.isEmpty ? 'template' : issues.first.code} · $secs';
    return 'bagsak: ${codes.join(', ')} · $secs';
  }

  @override
  String toString() => '$summary → ${steps?.join(' | ') ?? 'template'}';
}

/// Resulta ng [ReplyChecker.run] — ito ang ipapakita sa chat.
class SandboxResult {
  const SandboxResult._({
    required this.text,
    required this.fromQwen,
    required this.raw,
    required this.issues,
    required this.elapsed,
    this.verdict,
  });

  factory SandboxResult._fallback(String fallback, String raw, Duration elapsed, SandboxIssue why) =>
      SandboxResult._(
        text: fallback,
        fromQwen: false,
        raw: raw,
        issues: [why],
        elapsed: elapsed,
      );

  /// Ang ipapakita sa user: sagot ni Qwen (nalinis) o ang script line.
  final String text;

  /// true = galing kay Qwen at pumasa; false = script line.
  final bool fromQwen;

  /// Ang hilaw na dumating mula kay Qwen (kahit bahagi lang, kapag timeout).
  final String raw;

  /// null kapag hindi nasuri (blocked / timeout / error).
  final SandboxVerdict? verdict;

  final List<SandboxIssue> issues;
  final Duration elapsed;

  Set<String> get codes => {for (final i in issues) i.code};

  /// "pasa · 1.2s" · "bagsak: invented_time, leak · 0.8s" · "timeout · 4.0s".
  String get summary {
    final secs = ReplyChecker._secs(elapsed);
    if (fromQwen) return 'pasa · $secs';
    if (verdict == null) return '${issues.isEmpty ? 'script' : issues.first.code} · $secs';
    return 'bagsak: ${codes.join(', ')} · $secs';
  }

  @override
  String toString() => '$summary → $text';
}

enum _End { done, timeout, error, tooLong }

class _Collected {
  const _Collected(this.end, this.text, [this.error]);
  final _End end;
  final String text;
  final Object? error;
}

// ─────────────────────────────── mga pinagmulan ───────────────────────────────

/// Lahat ng totoong facts na pwedeng banggitin ni Qwen: ang pack (maliban sa
/// mood line — "user: tired 1" ay hindi fact) + ang mensahe ng user.
class _Sources {
  _Sources._(this.text, this.today);

  /// [recent] (chat-2) = mga linya ng huling palitan (parehong panig).
  factory _Sources.of(ContextPack pack, String message, DateTime now, {List<String> recent = const []}) {
    final parts = [
      for (final f in pack.facts)
        if (f.kind != PackFactKind.mood) f.text,
      ...recent,
      message,
    ];
    final s = _Sources._(parts.join('\n'), DateTime(now.year, now.month, now.day));
    s._read();
    return s;
  }

  final String text;
  final DateTime today;

  /// Mga salita (maliit, walang tuldik).
  final words = <String>{};
  final numbers = <String>{};
  final times = <_Time>[];
  final days = <DateTime>{};
  final weekdays = <int>{};
  final months = <int>{};
  bool daily = false;

  static final numberPattern = RegExp(r'\d+(?:[.,]\d+)*');

  /// "09" → "9", "2,300" → "2300", "1.5" → "1.5".
  static String normNumber(String raw) {
    var s = raw.replaceAll(',', '');
    if (RegExp(r'^\d+$').hasMatch(s)) {
      s = s.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    }
    return s;
  }

  void _read() {
    final lower = QueryTerms.fold(text);
    words.addAll(QueryTerms.tokens(text));
    for (final m in numberPattern.allMatches(lower)) {
      numbers.add(normNumber(m[0]!));
      // "2,300" → "2" at "300" din, kung sakaling iba ang pagkakasulat.
      for (final part in m[0]!.split(RegExp(r'[.,]'))) {
        numbers.add(normNumber(part));
      }
    }
    // ISO na petsa: idagdag ang araw ng buwan nang walang leading zero.
    for (final m in RegExp(r'(\d{4})-(\d{2})-(\d{2})').allMatches(lower)) {
      final d = DateTime.tryParse(m[0]!);
      if (d == null) continue;
      days.add(DateTime(d.year, d.month, d.day));
      numbers.add('${d.day}');
      numbers.add('${d.month}');
    }
    times.addAll(_Time.findAll(lower));
    for (final t in List.of(times)) {
      final h24 = t.minutes ~/ 60;
      numbers.add('$h24');
      numbers.add('${h24 % 12 == 0 ? 12 : h24 % 12}');
    }
    days.add(today);
    for (final d in _Dates.relativeIn(lower)) {
      days.add(DateTime(today.year, today.month, today.day + d.offset));
    }
    if (RegExp(r'\b(today|ngayon|ngayong araw)\b').hasMatch(lower)) days.add(today);
    if (RegExp(r'\b(daily|araw-araw|araw araw|every ?day|everyday)\b').hasMatch(lower)) daily = true;
    for (final w in _Dates.weekdaysIn(text, lenient: true)) {
      weekdays.add(w.weekday);
    }
    for (final mo in _Dates.monthsIn(text, lenient: true)) {
      months.add(mo.month);
    }
  }

  /// Nasa pack / mensahe ba ang salita (o ang ugat nito)?
  bool has(String word) {
    final key = QueryTerms.fold(word).replaceAll(RegExp(r"['’\-]"), '');
    if (key.isEmpty) return true;
    if (words.contains(key)) return true;
    // "Ana's" / "AC" na nasa "name: AC" — exact token na; prefix para sa "Mamá"…
    return words.any((w) => w.length >= 4 && key.length >= 4 && (w.startsWith(key) || key.startsWith(w)));
  }

  /// Nasa pack ba ang kamag-anak (kahit ibang salita sa parehong grupo: mom ↔ mama)?
  bool hasKin(String word) {
    for (final g in ReplyChecker._kin) {
      if (g.contains(word)) return g.any(words.contains);
    }
    return has(word);
  }

  bool groundsDay(DateTime day) =>
      daily || day == today || days.contains(day) || weekdays.contains(day.weekday);

  bool groundsWeekday(int weekday) =>
      daily || weekdays.contains(weekday) || days.any((d) => d.weekday == weekday);

  bool groundsMonth(int month) => months.contains(month) || days.any((d) => d.month == month);
}

/// Isang oras sa text: "9:00 am", "21:00", "3pm", "alas-9 ng gabi".
class _Time {
  const _Time(this.raw, this.minutes, {required this.ambiguous});

  final String raw;

  /// Minuto mula hatinggabi (0–1439).
  final int minutes;

  /// Walang am / pm / gabi at ≤ 12 → pwedeng umaga o gabi.
  final bool ambiguous;

  bool matches(_Time other) {
    if (minutes == other.minutes) return true;
    if (ambiguous || other.ambiguous) return minutes % 720 == other.minutes % 720;
    return false;
  }

  static const _tlHours = {
    'una': 1, 'dos': 2, 'tres': 3, 'kwatro': 4, 'kuwatro': 4, 'singko': 5, 'sais': 6,
    'siyete': 7, 'syete': 7, 'otso': 8, 'nuwebe': 9, 'nueve': 9, 'diyes': 10, 'dies': 10,
    'onse': 11, 'dose': 12,
  };

  static const _ampm = r'(?:\s*(am|pm|a\.m\.|p\.m\.)(?![\p{L}]))?';
  static const _partOfDay = r'(?:\s+(?:ng|sa|in the)\s+(umaga|madaling araw|tanghali|hapon|gabi|morning|afternoon|evening|night))?';

  static final _patterns = [
    // 9:00, 09:30 pm, 9:00 ng gabi
    RegExp('\\b(\\d{1,2}):(\\d{2})$_ampm$_partOfDay', unicode: true),
    // 3pm, 3 pm
    RegExp('\\b(\\d{1,2})()\\s*(am|pm|a\\.m\\.|p\\.m\\.)(?![\\p{L}])$_partOfDay', unicode: true),
    // alas-9, alas 9 y medya, alas otso ng gabi
    RegExp('\\balas[- ]?(\\d{1,2}|${_tlHours.keys.join('|')})( y medya)?$_partOfDay', unicode: true),
  ];

  static List<_Time> findAll(String lower) {
    final out = <_Time>[];
    final taken = <(int, int)>[];
    for (var i = 0; i < _patterns.length; i++) {
      for (final m in _patterns[i].allMatches(lower)) {
        if (taken.any((r) => m.start < r.$2 && m.end > r.$1)) continue;
        int? hour;
        var minute = 0;
        String? ampm;
        String? part;
        if (i == 0) {
          hour = int.tryParse(m[1]!);
          minute = int.tryParse(m[2]!) ?? 0;
          ampm = m[3];
          part = m[4];
        } else if (i == 1) {
          hour = int.tryParse(m[1]!);
          ampm = m[3];
          part = m[4];
        } else {
          hour = int.tryParse(m[1]!) ?? _tlHours[m[1]!];
          minute = m[2] == null ? 0 : 30;
          part = m[3];
        }
        if (hour == null || hour > 23 || minute > 59) continue;
        final pm = ampm != null && ampm.startsWith('p') ||
            part != null && {'hapon', 'gabi', 'afternoon', 'evening', 'night'}.contains(part);
        final am = ampm != null && ampm.startsWith('a') ||
            part != null && {'umaga', 'madaling araw', 'morning'}.contains(part);
        var h = hour;
        if (pm && h < 12) h += 12;
        if (am && h == 12) h = 0;
        if (part == 'tanghali' && h < 12) h = 12;
        final ambiguous = !pm && !am && part != 'tanghali' && hour <= 12;
        taken.add((m.start, m.end));
        out.add(_Time(m[0]!.trim(), h * 60 + minute, ambiguous: ambiguous));
      }
    }
    return out;
  }
}

class _DayWord {
  const _DayWord(this.word, this.offset);
  final String word;
  final int offset;
}

class _WeekdayWord {
  const _WeekdayWord(this.word, this.weekday);
  final String word;
  final int weekday;
}

class _MonthWord {
  const _MonthWord(this.word, this.month);
  final String word;
  final int month;
}

/// Mga salitang petsa (EN / TL).
class _Dates {
  static final _relative = <RegExp, int>{
    RegExp(r'\b(day after tomorrow|sa makalawa|makalawa)\b'): 2,
    RegExp(r'\b(day before yesterday|kamakalawa)\b'): -2,
    RegExp(r'\b(bukas|tomorrow|tmrw|tomorow)\b'): 1,
    RegExp(r'\b(kahapon|yesterday)\b'): -1,
  };

  /// "bukas" / "tomorrow" (+1), "kahapon" (−1), "makalawa" (+2)…
  static List<_DayWord> relativeIn(String lower) {
    final out = <_DayWord>[];
    final taken = <(int, int)>[];
    for (final e in _relative.entries) {
      for (final m in e.key.allMatches(lower)) {
        if (taken.any((r) => m.start < r.$2 && m.end > r.$1)) continue;
        taken.add((m.start, m.end));
        out.add(_DayWord(m[0]!, e.value));
      }
    }
    return out;
  }

  static const _weekdays = {
    'monday': 1, 'lunes': 1, 'tuesday': 2, 'martes': 2, 'wednesday': 3, 'miyerkules': 3,
    'miyerkoles': 3, 'thursday': 4, 'huwebes': 4, 'friday': 5, 'biyernes': 5, 'byernes': 5,
    'saturday': 6, 'sabado': 6, 'sunday': 7,
  };

  /// Sa pack / mensahe lang (lenient): "weekly Sat", "sa linggo".
  static const _weekdayLenient = {
    'mon': 1, 'tue': 2, 'tues': 2, 'wed': 3, 'thu': 4, 'thurs': 4, 'fri': 5, 'sat': 6,
    'sun': 7, 'linggo': 7,
  };

  static const _months = {
    'january': 1, 'enero': 1, 'february': 2, 'pebrero': 2, 'marso': 3, 'april': 4,
    'abril': 4, 'mayo': 5, 'june': 6, 'hunyo': 6, 'july': 7, 'hulyo': 7, 'august': 8,
    'agosto': 8, 'september': 9, 'setyembre': 9, 'septyembre': 9, 'october': 10,
    'oktubre': 10, 'november': 11, 'nobyembre': 11, 'december': 12, 'disyembre': 12,
  };

  /// Malabo ("march" = lakad) o maikli: kailangan ng numero sa tabi.
  /// Walang "may" (= mayroon: "May 2 reminders ka") — ang numero ang sinusuri.
  static const _monthsWithDay = {
    'jan': 1, 'feb': 2, 'mar': 3, 'march': 3, 'apr': 4, 'jun': 6, 'jul': 7,
    'aug': 8, 'sep': 9, 'sept': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  };

  static bool isDateWord(String key) =>
      _weekdays.containsKey(key) ||
      _weekdayLenient.containsKey(key) ||
      _months.containsKey(key) ||
      _monthsWithDay.containsKey(key);

  static final _word = RegExp(r'[\p{L}]+', unicode: true);

  /// Mga araw ng linggo. "Linggo" (Sunday) ay kapag naka-Capital lang sa sagot
  /// (ang "linggo" ay "week" din). [lenient] = pack / mensahe (lahat tinatanggap).
  static List<_WeekdayWord> weekdaysIn(String text, {bool lenient = false}) {
    final out = <_WeekdayWord>[];
    for (final m in _word.allMatches(text)) {
      final w = m[0]!;
      final key = QueryTerms.fold(w);
      final day = _weekdays[key] ??
          (lenient ? _weekdayLenient[key] : (w == 'Linggo' ? 7 : null));
      if (day != null) out.add(_WeekdayWord(w, day));
    }
    return out;
  }

  /// Mga buwan. Ang malabo / maikli ("Dec", "march") ay kapag may numero
  /// sa tabi lang ("Dec 5", "5 Dec").
  static List<_MonthWord> monthsIn(String text, {bool lenient = false}) {
    final out = <_MonthWord>[];
    for (final m in _word.allMatches(text)) {
      final w = m[0]!;
      final key = QueryTerms.fold(w);
      final full = _months[key];
      if (full != null) {
        out.add(_MonthWord(w, full));
        continue;
      }
      final short = _monthsWithDay[key];
      if (short == null) continue;
      final before = text.substring(0, m.start);
      final after = text.substring(m.end);
      final nearNumber = RegExp(r'^\.?\s*\d{1,2}\b').hasMatch(after) ||
          RegExp(r'\b\d{1,2}\s*$').hasMatch(before);
      if (nearNumber || (lenient && key != 'march' && key != 'mar')) {
        out.add(_MonthWord(w, short));
      }
    }
    return out;
  }
}