import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/parser/zoe_label.dart';

export 'package:zoe_remind/ai/parser/zoe_label.dart';

/// Ano ang gusto ng user. Ito LANG ang pwedeng piliin ni Qwen (allowlist).
/// Ang date, time, at title ay kinukuha ng code — hindi ni Qwen.
enum ZoeIntent {
  createReminder('create_reminder'),
  createTask('create_task'),
  createNote('create_note'),
  searchNotes('search_notes'),
  getToday('get_today'),
  getDone('get_done'),
  getMissed('get_missed'),
  greeting('greeting'),
  unknown('unknown');

  const ZoeIntent(this.label);

  /// Ang eksaktong salitang isinusulat ni Qwen.
  final String label;
}

/// Tinatanong si Qwen: "anong klaseng request ito?" — isang label lang ang sagot.
/// Dito lang umaabot ang mga mensaheng HINDI nahulaan ng IntentRules (code).
///
/// B6: may kasamang maliit na detalye ang label ([label] → [ZoeLabel]):
///   search_notes | gamot, mama      (mga salitang hahanapin — galing sa mensahe)
///   get_missed | last 3 days        (saklaw — isa sa ZoeLabel.ranges)
/// Code pa rin ang naghahanap at sumasagot. Mabagal (~7s), kaya para lang sa
/// mga tanong na hindi nahuli ng IntentRules.
///
/// Sandbox rules:
///  • Input Guard: pinuputol ang sobrang habang input.
///  • Allowlist: tinatanggap lang ang sagot kung isa sa mga label ng [ZoeIntent].
///  • Kahit ano pang iba (walang model, error, timeout, kakaibang sagot) → null,
///    at ang tumatawag ang bahala sa safe fallback.
///  • Walang sinusulat sa database dito. Label lang ang lumalabas.
class IntentClassifier {
  /// [limit] (chat-2) = pinakamatagal na paghihintay sa hula; mas maikli sa chat.
  IntentClassifier({QwenEngine? engine, Duration limit = timeout})
      : _engine = engine ?? QwenEngine.instance,
        _limit = limit;

  final QwenEngine _engine;
  final Duration _limit;

  static const maxInput = 300;
  static const timeout = Duration(seconds: 40);

  /// Label + ilang salita ("search_notes | plate number"). Maikli pa rin.
  static const maxTokens = 16;

  /// Huling resulta, bilis, at model (para sa debugging):
  /// "create_task · 2.4s · lite", "null (timeout) · 40.0s · plus", atbp.
  static String lastResult = '–';

  /// Tumatakbong (o tapos nang) paghahanda. null = hindi pa nasisimulan.
  Future<void>? _warm;

  /// Ihanda si Qwen sa background: i-load ang model at ipabasa na ang mahabang
  /// bahagi ng prompt (rules + mga halimbawa). Sa susunod na tanong, ang
  /// mensahe na lang ng user ang babasahin niya, kaya mas mabilis.
  /// Ligtas tawagin nang paulit-ulit, at hindi nagta-throw.
  Future<void> warmUp() => _warm ??= _doWarmUp();

  Future<void> _doWarmUp() async {
    try {
      await _engine.prepare(_head);
    } catch (e) {
      debugPrint('Intent warm-up failed: $e');
      _warm = null; // pwedeng subukan ulit mamaya
    }
  }

  /// Rules + mga halimbawa: laging pareho (chat-0: isang beses lang binabasa).
  static final _head = [
    const BrainMessage.system(_system),
    for (final (user, answer) in _examples) ...[
      BrainMessage.user(user),
      BrainMessage.assistant(answer),
    ],
  ];

  /// Ipadala ang prompt + [input] kay Qwen; ibinabalik ang hilaw na sagot.
  Future<String> _ask(String input, Duration limit) async {
    await _engine.makeWay(); // chat-2: lumang sagot na nag-timeout → ihinto muna
    final messages = [..._head, BrainMessage.user(input)];
    final out = StringBuffer();
    await for (final piece in _engine
        .generate(messages, maxTokens: maxTokens, json: true, stable: _head.length)
        .timeout(limit)) {
      out.write(piece);
    }
    return out.toString();
  }

  static const _system =
      'You are an intent classifier for a reminder app. '
      'Read the user message (English, Tagalog, or Taglish) and answer with '
      'exactly ONE label and nothing else.\n'
      'Labels:\n'
      'create_reminder = wants to be reminded or alerted at a time\n'
      'create_task = something they need to do (a to-do)\n'
      'create_note = wants a fact or text saved\n'
      'search_notes = asks for a fact about themselves that they saved before\n'
      'get_today = asks what is scheduled or planned\n'
      'get_done = asks what they already finished\n'
      'get_missed = asks what they missed or forgot\n'
      'greeting = hello, thanks, small talk\n'
      'unknown = anything else\n'
      'For search_notes, add " | " and the key words copied from the message.\n'
      'For get_done, get_missed or get_today, only if the message mentions a time, add " | " '
      'and one of: today, yesterday, day before yesterday, the other day, last 3 days, '
      'last 7 days, this week, last week, this month, last month.';

  /// Maiikling halimbawa (user → sagot ni Qwen). Sadyang kaunti: bawat
  /// halimbawa ay binabasa ni Qwen sa bawat tanong, kaya mas marami = mas mabagal.
  /// Ang mga karaniwang pagkakasabi ay nahuhuli na ng IntentRules (code).
  static const _examples = <(String, String)>[
    ('pakiabisuhan ako 8am bukas, inom ng gamot', 'create_reminder'),
    ('bibili pa ako ng gatas sa Sabado', 'create_task'),
    ('ang locker code ko ay 4521', 'create_note'),
    ('yung plate number na binigay ko dati?', 'search_notes | plate number'),
    ('yung sinabi ko tungkol sa doktor ni lola', 'search_notes | doktor, lola'),
    ('anong meron bukas?', 'get_today'),
    ('how much have I gotten through this week?', 'get_done | this week'),
    ('may naiwan ba akong hindi nagawa nung isang araw?', 'get_missed | the other day'),
    ('nandito ka ba', 'greeting'),
    ('what is the capital of France?', 'unknown'),
    ('ang ganda ng panahon', 'unknown'),
  ];

  /// Intent lang (para sa lumang tawag). Tingnan ang [label].
  Future<ZoeIntent?> classify(String text) async => (await label(text))?.intent;

  /// Intent + detalye (mga salita / saklaw) mula kay Qwen.
  /// Returns null kapag hindi makasagot si Qwen nang maayos.
  Future<ZoeLabel?> label(String text) async {
    var input = text.trim();
    if (input.isEmpty) return null;
    if (input.length > maxInput) input = input.substring(0, maxInput);

    // Kasama sa oras ang paghihintay sa load, para totoo ang nakikita ng user.
    final watch = Stopwatch()..start();
    String took() => '${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)}s'
        ' · ${_engine.loadedTier?.name ?? 'walang model'}';

    // May tumatakbong paghahanda? Hintayin muna — isang generation lang
    // ang kaya ni Qwen sa isang pagkakataon.
    final warm = _warm;

    try {
      // chat-2: kasama sa [_limit] ang paghihintay na ito. Tuloy lang ang
      // paghahanda sa likod kahit hindi na ito hinintay.
      if (warm != null) await warm.timeout(_limit);
      final left = _limit - watch.elapsed;
      if (left <= Duration.zero) throw TimeoutException('inihahanda pa');
      final raw = await _ask(input, left);
      final said = parse(raw);
      // Code ang may huling salita: "reminder" na walang oras / araw / utos → unknown.
      final intent = checkWithCode(said, input);
      // Detalye: salitang nasa mensahe lang, saklaw na nasa allowlist lang.
      final result = intent == null ? null : ZoeLabel.from(intent, raw, input);
      final shown = said == null
          ? 'null (hindi label: "${raw.trim()}")'
          : intent == said
              ? '$result'
              : '${said.label} → ${intent?.label} (walang oras/araw/utos)';
      lastResult = '$shown · ${took()}';
      return result;
    } on TimeoutException {
      _engine.stop();
      lastResult = 'null (timeout) · ${took()}';
      return null;
    } catch (e) {
      debugPrint('Intent classify failed: $e');
      lastResult = 'null ($e) · ${took()}';
      return null;
    }
  }

  // ───────────── Code check sa sagot ni Qwen (create_reminder / create_task) ─────────────
  //
  // Ang maliit na model ay minsang nagsasabing "create_reminder" kahit hindi
  // naman (hal. "hindi ako pagod", "ano pwede gawin kapag tinatamad?") →
  // lumalabas ang "What time?". Kaya tinitingnan muna ng code kung may
  // palatandaan talaga: utos, oras / araw, o "kailangan kong…".

  /// Malinaw na utos: remind, paalala, alarm, add task, i-set…
  static final _createWords = RegExp(
    r'\b(remind|reminder|reminders|i-?remind|paalala|paalalahanan|ipaalala|alarm'
    r'|gisingin|wake me|abisuhan|i-?alert|alert me|sabihan mo|set|i-?set|add|i-?add'
    r'|task|to-?do|gawain|schedule|i-?schedule|i-?lista|isulat mo)\b',
  );

  /// May oras o araw: "8am", "7:30", "alas 5", "bukas", "sa Sabado", "Feb 12".
  /// (Ang "5 ampalaya" ay HINDI oras.)
  /// Walang "linggo" (pwedeng "week" o "Sunday") at walang "ngayon" (masyadong karaniwan).
  static final _when = RegExp(
    r'\b\d{1,2}(:\d{2})?\s*(am\b|pm\b|a\.m\.|p\.m\.)'
    r'|\b([01]?\d|2[0-3]):[0-5]\d\b'
    r'|\balas[\s-]*\d'
    r'|\b(umaga|tanghali|hapon|gabi|noon|tonight|mamaya|mamayang|later|bukas|tomorrow'
    r'|today|ngayong araw|next week|susunod na linggo|every|araw-?araw|tuwing'
    r'|daily|weekly)\b'
    r'|\b(monday|tuesday|wednesday|thursday|friday|saturday|sunday|lunes|martes'
    r'|miyerkules|huwebes|biyernes|sabado)\b'
    r'|\b(january|february|march|april|june|july|august|september|october|november'
    r'|december|jan|feb|mar|apr|jun|jul|aug|sept?|oct|nov|dec|enero|pebrero|marso'
    r'|abril|mayo|hunyo|hulyo|agosto|setyembre|oktubre|nobyembre|disyembre)\.?\s+\d'
    r'|\bin \d+ ?(minutes?|mins?|hours?|hrs?)\b',
  );

  /// "Kailangan kong…", "bibili pa ako…", "I need to…" — may gagawin (task).
  static final _needWords = RegExp(
    r"\b(kailangan|kelangan|need to|have to|has to|got to|gotta|must|dapat|bibili"
    r"|bumili|buy|magbabayad|magbayad|bayaran|pay|pupunta|gagawa|tatapusin|ipapasa"
    r"|submit|deadline|i should|i'll|i will)\b",
  );

  /// Tanong: "ano…", "paano…", "what…", o may "?" sa dulo.
  static final _question = RegExp(
    r"^(zoe[,\s]+)?(ano|anong|ano'ng|paano|bakit|saan|sino|pwede ba|what|how|why"
    r"|where|who|should i|is it|do you)\b|\?\s*$",
  );

  // ───────────── chat-2: kailangan bang tanungin si Qwen kung ano ito? ─────────────

  /// Sariling data: "yung binigay ko dati", "saan ko nilagay", "my plate number?".
  static final _ownData = RegExp(
    r"\b(?:sinabi|binigay|nilagay|sinave|na-?save|nabanggit|sinulat|tinago|itinago) (?:ko|namin)\b"
    r"|\bi (?:(?:told|gave) you|saved|wrote down|mentioned|noted)\b"
    r"|^(?:zoe[,\s]+)?(?:ano|anong|ano'ng|saan|kailan|kelan|sino|magkano|ilan|alin|what|what's|whats|where|when|who|which|how much|how many)\b.*\b(?:ko|akin|namin|my|our)\b"
    r'|\b(?:ang|yung) [a-z ]{2,30} (?:ko|namin) (?:ay|is)\b'
    // "yung sa ospital ni lola", "yung kay mama" → may hinahanap.
    r'|^(?:yung|iyong|the one|that one) (?:sa|kay|tungkol|about|with|from|at|in|for)\b',
  );

  /// Natapos / naiwan — kapag TANONG lang ("may naiwan ba ako?"); ang
  /// "I missed my bus" ay kwento.
  static final _progress = RegExp(
    r'\b(?:naiwan\w*|nagawa|natapos|nakalimutan|finished|completed|accomplished|gotten through|progress|pending|overdue|left to do|missed)\b',
  );
  static final _asking = RegExp(r"\?|\bba\b|^(?:zoe[,\s]+)?(?:ano|anong|may|meron|what|how|did|have|has|do|any|is there|are there)\b");

  /// Malambot na oras ("today", "kagabi") sa kwento ng nangyari na.
  static final _softWhen = RegExp(
    r'\b(?:umaga|tanghali|hapon|gabi|noon|tonight|mamaya|later|today|ngayong araw|daily|araw-?araw)\b',
  );
  static final _pastTalk = RegExp(
    r"\b(?:just|you are|you're|went|got|had|was|were|did|didn't|ate|saw|met|watched|played|came|made|been|felt|spent|galing|kanina|kahapon|kagabi|naka\w+|nag\w+|nan\w+|kumain|pumunta|uminom|umuwi|naging)\b",
  );

  /// May palatandaan ba ng utos, gawain, oras o sariling data? Kung WALA
  /// ("i just got home", "ang ganda ng palabas"), usapan lang ito: hindi na
  /// tinatanong si Qwen kung ano ang gusto ng user, diretso na sa sagot. Isang
  /// tawag lang ang hinihintay, hindi dalawa.
  static bool worthAsking(String text) {
    final t = text.toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r'\s+'), ' ').trim();
    if (_createWords.hasMatch(t) || _needWords.hasMatch(t) || _ownData.hasMatch(t)) return true;
    if (RegExp(r'\d{3,}').hasMatch(t)) return true;
    if (_progress.hasMatch(t) && _asking.hasMatch(t)) return true;
    if (!_when.hasMatch(t)) return false;
    // "I had a good day today" → kwento; "dentist today 3pm" → tanungin.
    return !(_pastTalk.hasMatch(t) && !_when.hasMatch(t.replaceAll(_softWhen, ' ')));
  }

  /// Tinatanggap lang ang create_reminder / create_task ni Qwen kapag may
  /// palatandaan sa mensahe. Kung wala → unknown (hindi na magtatanong ng oras).
  /// Ang ibang label ay hindi ginagalaw.
  ///
  ///  • may utos (remind, paalala, add task…)             → tanggap
  ///  • tanong na walang utos ("ano pwede gawin…?")       → unknown
  ///  • reminder: may oras o araw                          → tanggap
  ///  • task: may oras / araw o "kailangan / bibili…"      → tanggap
  ///  • wala sa itaas ("hindi ako pagod")                  → unknown
  @visibleForTesting
  static ZoeIntent? checkWithCode(ZoeIntent? intent, String text) {
    if (intent != ZoeIntent.createReminder && intent != ZoeIntent.createTask) return intent;
    final t = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (_createWords.hasMatch(t)) return intent;
    if (_question.hasMatch(t)) return ZoeIntent.unknown;
    if (_when.hasMatch(t)) return intent;
    if (intent == ZoeIntent.createTask && _needWords.hasMatch(t)) return intent;
    return ZoeIntent.unknown;
  }

  /// Allowlist check: dapat may eksaktong label sa sagot. Kung wala → null.
  @visibleForTesting
  static ZoeIntent? parse(String raw) {
    final lower = raw.toLowerCase();
    ZoeIntent? found;
    var foundAt = -1;
    for (final intent in ZoeIntent.values) {
      final at = lower.indexOf(intent.label);
      if (at >= 0 && (foundAt < 0 || at < foundAt)) {
        found = intent;
        foundAt = at;
      }
    }
    return found;
  }
}