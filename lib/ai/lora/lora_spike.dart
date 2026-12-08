import 'package:zoe_remind/ai/sandbox/reply_checker.dart';
import 'package:zoe_remind/rag/context_pack.dart';

/// Mood ng user sa tanong — para makita kung tama ang tono ng sagot.
enum LoraMood {
  /// Pagod / kinakabahan / stuck → bawal ang "great to hear!".
  down,

  /// Masaya → bawal ang "ang bigat…" / "sorry".
  up,

  /// Bati / tanong → hindi sinusuri ang mood.
  neutral,
}

/// Wika ng tanong — dapat sundan ng sagot.
enum LoraLang { tagalog, english, any }

/// Isang Zoe-type na tanong sa A/B (Developer › 18).
class LoraPrompt {
  const LoraPrompt(
    this.id,
    this.text, {
    required this.mood,
    required this.lang,
    this.topics = const [],
  });

  final String id;
  final String text;
  final LoraMood mood;
  final LoraLang lang;

  /// Kahit isa sa mga ito dapat nasa sagot → sinagot ang mismong sinabi
  /// (hindi puro "I'm listening"). Walang laman = hindi sinusuri.
  /// ≥ 4 letra → kahit saan sa salita ("kaba" → "kinakabahan");
  /// mas maikli → buong salita lang ("hi" ≠ "hindi").
  final List<String> topics;
}

/// Isang takbo ni Qwen (base o may LoRA) para sa isang tanong.
class LoraRun {
  const LoraRun({
    required this.prompt,
    required this.scale,
    required this.text,
    required this.elapsed,
    this.usage = '',
    this.timedOut = false,
    this.error,
    this.sandbox,
    this.sandboxPass,
  });

  final LoraPrompt prompt;

  /// 0 = base model (walang adapter).
  final double scale;
  final String text;
  final Duration elapsed;

  /// Sukat ni llama.cpp (QwenEngine.usageLine) ng takbo.
  final String usage;
  final bool timedOut;
  final String? error;

  /// Buod ng Sandbox (hal. "✅ pasa" / "❌ too_long"). null = hindi nasuri.
  final String? sandbox;

  /// Pumasa ba sa Sandbox? null = hindi nasuri (error / timeout).
  final bool? sandboxPass;

  bool get isBase => scale == 0;
  bool get ok => error == null && !timedOut && text.trim().isNotEmpty;

  String get label => isBase ? 'base' : 'LoRA ${scale.toStringAsFixed(1)}';
}

/// Hatol sa isang takbo: walang [issues] = ayos.
class LoraGrade {
  const LoraGrade(this.issues);

  /// Mga code: [LoraSpike.issueFail], [LoraSpike.issueLong], …
  final List<String> issues;

  bool get good => issues.isEmpty;
  bool has(String code) => issues.contains(code);

  String get line => good ? '✅ ayos' : '⚠️ ${issues.map(LoraSpike.issueLabel).join(' · ')}';
}

/// Mga sukat ng phone / engine sa A/B.
class LoraSpikeEnv {
  const LoraSpikeEnv({
    required this.adapterLabel,
    required this.adapterMb,
    required this.modelName,
    required this.scale,
    required this.realPrompt,
    this.backend,
    this.applyTime,
    this.clearTime,
    this.rssBaseMb = 0,
    this.rssLoraMb = 0,
    this.rssAfterClearMb = 0,
    this.availBaseMb,
    this.availLoraMb,
    this.threads = 0,
    this.chunk = 0,
    this.error,
  });

  final String adapterLabel;
  final int adapterMb;
  final String? modelName;
  final double scale;

  /// true = totoong Zoe prompt (Context Pack + Sandbox, ZoeSpeaker);
  /// false = maikling prompt (mabilis, pang-sukat ng LoRA lang).
  final bool realPrompt;
  final String? backend;

  /// Pinakamatagal na pag-apply / pag-alis (salitan → maraming beses).
  final Duration? applyTime;
  final Duration? clearTime;
  final int rssBaseMb;
  final int rssLoraMb;
  final int rssAfterClearMb;
  final int? availBaseMb;
  final int? availLoraMb;
  final int threads;
  final int chunk;

  /// Error sa pag-apply / pag-alis ng adapter (kung meron).
  final String? error;
}

/// Z5d-2 — A/B ng boses ni Zoe (Developer › 18).
///
/// Salitan bawat tanong: base → pahinga → LoRA → pahinga → susunod na tanong.
/// Kaya parehong init / estado ng phone ang nakukuha ng base at LoRA (dati:
/// lahat ng base muna, tapos lahat ng LoRA — mas mainit na ang phone sa LoRA).
///
/// Hatol (hindi na batay sa panahon — wala na ang Weather Radio spike):
///   • walang sagot  — error / timeout / walang laman
///   • mahaba        — > [maxWords] salita
///   • Sandbox ❌    — bumagsak sa ReplyChecker (imbento, anyo, mapanganib)
///   • umiwas        — wala ni isang [LoraPrompt.topics] sa sagot
///                     (hal. "I'm here to listen" sa "kinakabahan ako bukas")
///   • maling mood   — "great to hear" sa pagod; "ang bigat" sa masaya
///   • maling wika   — puro English sa Tagalog na tanong (at baligtad)
class LoraSpike {
  LoraSpike._();

  /// Maikling system prompt (pareho sa base at LoRA, para patas).
  static const systemPrompt =
      'You are Zoe, a warm Filipino friend inside a reminder app. Reply in 1-2 short '
      'sentences, in the same language as the user (English, Tagalog or Taglish). '
      'Do not invent facts.';

  /// Mga Zoe-type na tanong (Z5d plan + Z5d-1 mobile test).
  static const prompts = [
    LoraPrompt('pagod', 'pagod na ako', mood: LoraMood.down, lang: LoraLang.tagalog, topics: [
      'pagod', 'pagal', 'pahinga', 'hinga', 'tulog', 'idlip', 'tired', 'rest', 'break',
      'sleep', 'exhaust', 'drain', 'hirap',
    ]),
    LoraPrompt('kaba', 'kinakabahan ako bukas', mood: LoraMood.down, lang: LoraLang.tagalog, topics: [
      'bukas', 'kaba', 'kabado', 'nerbyos', 'alala', 'takot', 'tomorrow', 'nervous', 'anxious',
      'worr', 'scared',
    ]),
    LoraPrompt('hello', 'hello zoe', mood: LoraMood.neutral, lang: LoraLang.any, topics: [
      'hi', 'hey', 'hello', 'kumusta', 'kamusta', 'musta', 'uy', 'yo', 'how are you', 'good morning',
      'magandang',
    ]),
    LoraPrompt('bukas', 'ano gagawin ko bukas?', mood: LoraMood.neutral, lang: LoraLang.tagalog, topics: [
      'bukas', 'gawin', 'gagawin', 'plano', 'plan', 'reminder', 'task', 'listahan', 'schedule',
      'tomorrow', 'to-do', 'todo',
    ]),
    LoraPrompt('stuck', 'I feel stuck today', mood: LoraMood.down, lang: LoraLang.english, topics: [
      'stuck', 'step', 'small', 'start', 'one thing', 'today', 'move', 'break', 'try',
    ]),
    LoraPrompt('saya', 'ang saya ko today!', mood: LoraMood.up, lang: LoraLang.tagalog, topics: [
      'saya', 'masaya', 'happy', 'great', 'glad', 'galing', 'yay', 'nice', 'congrats', 'ganda',
      'good', 'awesome', 'love', 'wow', 'sarap',
    ]),
  ];

  /// Haba ng sagot sa maikling prompt (tokens) — pareho sa base at LoRA.
  static const maxTokens = 48;

  /// Timeout bawat takbo (hinahayaang matapos para totoong oras).
  static const timeout = Duration(seconds: 40);

  /// Pahinga sa pagitan ng bawat takbo (lumamig nang kaunti ang phone).
  static const rest = Duration(seconds: 3);

  /// Pinakamaraming salita bago "mahaba" (1–2 maikling pangungusap).
  static const maxWords = 35;

  // ── mga code ng hatol ──
  static const issueFail = 'fail';
  static const issueLong = 'long';
  static const issueSandbox = 'sandbox';
  static const issueDodge = 'dodge';
  static const issueMood = 'mood';
  static const issueLang = 'lang';

  static String issueLabel(String code) => switch (code) {
        issueFail => 'walang sagot',
        issueLong => 'mahaba',
        issueSandbox => 'Sandbox ❌',
        issueDodge => 'umiwas',
        issueMood => 'maling mood',
        issueLang => 'maling wika',
        _ => code,
      };

  // ───────────────────────────── hatol ─────────────────────────────

  static final _sadWords = RegExp(
    r'\b(bigat|mabigat|heavy|sorry|sad|malungkot|lungkot|hirap|mahirap|rough|tough|'
    r'hang in there|take it slow|dahan[- ]dahan|pahinga ka|kaya mo yan)\b',
  );

  static final _cheerWords = RegExp(
    r"\b(great to hear|glad to hear|congrats|congratulations|yay|ang saya|awesome|amazing|"
    r"happy for you|sounds fun|exciting|ang galing|galing mo|so happy)\b",
  );

  static const _tlWords = {
    'ang', 'ng', 'mga', 'ko', 'mo', 'ka', 'ako', 'ikaw', 'tayo', 'natin', 'sa', 'na', 'ba',
    'po', 'yung', 'lang', 'naman', 'kasi', 'talaga', 'hindi', 'wala', 'may', 'para', 'kung',
    'pero', 'din', 'rin', 'yan', 'dito', 'nga', 'pa', 'muna', 'sige', 'sana', 'ano', 'kaya',
    'ngayon', 'bukas', 'mamaya', 'gusto', 'pwede', 'nandito', 'andito', 'kumusta', 'kamusta',
    'mong', 'sayo', 'ulit', 'pahinga', 'galing', 'saya', 'masaya', 'tara',
  };

  static const _enWords = {
    'the', 'a', 'an', 'is', 'are', 'you', 'your', 'youre', 'i', 'im', 'me', 'my', 'to', 'and',
    'of', 'it', 'its', 'that', 'this', 'for', 'with', 'be', 'have', 'do', 'dont', 'not', 'can',
    'will', 'just', 'what', 'how', 'about', 'if', 'but', 'on', 'in', 'we', 'here', 'today',
    'tomorrow', 'take', 'let', 'lets', 'thats', 'great', 'hear', 'listening', 'time',
  };

  /// Ilang salita ang sagot.
  static int wordCount(String s) =>
      RegExp(r"[\p{L}\p{N}']+", unicode: true).allMatches(s).length;

  /// May binanggit bang kahit isa sa [LoraPrompt.topics]?
  static bool mentionsTopic(LoraPrompt p, String reply) {
    if (p.topics.isEmpty) return true;
    final t = _fold(reply);
    final words = _words(t);
    for (final topic in p.topics) {
      if (topic.contains(' ') || topic.length >= 4) {
        if (t.contains(topic)) return true;
      } else if (words.contains(topic)) {
        return true;
      }
    }
    return false;
  }

  /// Mali ba ang tono ng sagot para sa mood ng tanong?
  static bool wrongMood(LoraPrompt p, String reply) {
    final t = _fold(reply);
    return switch (p.mood) {
      LoraMood.up => _sadWords.hasMatch(t),
      LoraMood.down => _cheerWords.hasMatch(t),
      LoraMood.neutral => false,
    };
  }

  /// Hindi sinundan ang wika ng tanong?
  static bool wrongLanguage(LoraPrompt p, String reply) {
    final words = _fold(reply)
        .replaceAll("'", '')
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final tl = words.where(_tlWords.contains).length;
    final en = words.where(_enWords.contains).length;
    return switch (p.lang) {
      LoraLang.tagalog => tl == 0 && en >= 3,
      LoraLang.english => tl >= 2 && tl > en,
      LoraLang.any => false,
    };
  }

  /// Sandbox sa maikling prompt: ReplyChecker laban sa mensahe lang (walang
  /// memory / plano) — kaya imbento ang anumang oras / pangalan na wala sa
  /// tanong. Sa "Totoong Zoe prompt", ang ZoeSpeaker na ang nagsusuri.
  static (bool, String) sandboxCheck(LoraPrompt p, String reply, {DateTime? now}) {
    final at = now ?? DateTime.now();
    final v = ReplyChecker.check(
      reply,
      pack: ContextPack.build(p.text, now: at),
      message: p.text,
      now: at,
    );
    return (v.passed, v.passed ? '✅ pasa' : '❌ ${v.codes.join(', ')}');
  }

  /// Hatol sa isang takbo.
  static LoraGrade grade(LoraRun r) {
    if (!r.ok) return const LoraGrade([issueFail]);
    final text = r.text.trim();
    return LoraGrade([
      if (wordCount(text) > maxWords) issueLong,
      if (r.sandboxPass == false) issueSandbox,
      if (!mentionsTopic(r.prompt, text)) issueDodge,
      if (wrongMood(r.prompt, text)) issueMood,
      if (wrongLanguage(r.prompt, text)) issueLang,
    ]);
  }

  /// Hatol ng buong A/B (isang linya).
  ///   ❌ — hindi na-apply ang LoRA / walang pares
  ///   ✅ — mas maraming "ayos" ang LoRA kaysa base
  ///   ➖ — pareho
  ///   ⚠️ — mas maraming "ayos" ang base
  /// Dagdag: bilis (median), maling mood ng LoRA, Sandbox.
  static String verdict(LoraSpikeEnv env, List<LoraRun> runs) {
    if (env.error != null) return '❌ Hindi na-apply ang LoRA: ${env.error}';
    final pairs = _pairs(runs);
    if (pairs.isEmpty) return '❌ Walang naikumparang takbo (base vs LoRA).';
    final n = pairs.length;
    final baseGood = pairs.where((p) => grade(p.$1).good).length;
    final loraGood = pairs.where((p) => grade(p.$2).good).length;

    final parts = <String>[
      if (loraGood > baseGood)
        '✅ Mas ayos ang LoRA: $loraGood/$n vs base $baseGood/$n'
      else if (loraGood == baseGood)
        '➖ Pareho: LoRA $loraGood/$n · base $baseGood/$n'
      else
        '⚠️ Mas ayos pa ang base: $baseGood/$n vs LoRA $loraGood/$n',
    ];

    final slow = medianSlowdown(pairs);
    if (slow != null) {
      parts.add(slow > 15 ? '⚠️ bumagal +$slow%' : 'bilis ${slow >= 0 ? '+' : ''}$slow%');
    }

    final loraMood = pairs.where((p) => grade(p.$2).has(issueMood)).length;
    if (loraMood > 0) parts.add('⚠️ $loraMood maling mood sa LoRA');

    final checked = pairs.where((p) => p.$1.sandboxPass != null && p.$2.sandboxPass != null).toList();
    if (checked.isNotEmpty) {
      final b = checked.where((p) => p.$1.sandboxPass!).length;
      final l = checked.where((p) => p.$2.sandboxPass!).length;
      parts.add('Sandbox LoRA $l/${checked.length} · base $b/${checked.length}');
    }
    return parts.join(' · ');
  }

  // ───────────────────────────── sukat ─────────────────────────────

  /// Gaano kapareho ang dalawang sagot (0–1): Jaccard ng mga salita.
  /// 1 = parehong salita; 0 = walang pareho.
  static double similarity(String a, String b) {
    final wa = _words(_fold(a));
    final wb = _words(_fold(b));
    if (wa.isEmpty && wb.isEmpty) return 1;
    if (wa.isEmpty || wb.isEmpty) return 0;
    final inter = wa.intersection(wb).length;
    final union = wa.union(wb).length;
    return inter / union;
  }

  /// Nagbago ba ang sagot dahil sa adapter? (< 0.6 na pagkakapareho)
  static bool changed(String base, String lora) => similarity(base, lora) < 0.6;

  /// "+12%" / "-5%" / "?" — gaano kabagal ang LoRA kumpara sa base.
  static String speedDelta(Duration base, Duration lora) {
    if (base.inMilliseconds <= 0) return '?';
    final pct = ((lora.inMilliseconds - base.inMilliseconds) * 100 / base.inMilliseconds).round();
    return pct >= 0 ? '+$pct%' : '$pct%';
  }

  /// Median na % ng dagdag na oras (LoRA vs base), sa mga takbong parehong
  /// natapos. null = walang maikukumpara.
  static int? medianSlowdown(List<(LoraRun, LoraRun)> pairs) {
    final pcts = <int>[
      for (final p in pairs)
        if (p.$1.ok && p.$2.ok && p.$1.elapsed.inMilliseconds > 0)
          ((p.$2.elapsed.inMilliseconds - p.$1.elapsed.inMilliseconds) *
                  100 /
                  p.$1.elapsed.inMilliseconds)
              .round(),
    ]..sort();
    if (pcts.isEmpty) return null;
    final mid = pcts.length ~/ 2;
    return pcts.length.isOdd ? pcts[mid] : ((pcts[mid - 1] + pcts[mid]) / 2).round();
  }

  /// Report para sa "Kopyahin" (i-paste kay Claude).
  static String report(LoraSpikeEnv env, List<LoraRun> runs) {
    String ms(Duration? d) => d == null ? '?' : '${d.inMilliseconds} ms';
    final b = StringBuffer()
      ..writeln('Z5d-2 LoRA A/B · ${env.modelName ?? 'walang model'} · ${env.backend ?? '?'}')
      ..writeln('adapter: ${env.adapterLabel} (${env.adapterMb} MB) · scale ${env.scale.toStringAsFixed(1)}'
          ' · ${env.realPrompt ? 'totoong Zoe prompt (Context Pack + Sandbox)' : 'maikling prompt'}')
      ..writeln('salitan base → LoRA · pahinga ${rest.inSeconds}s · threads ${env.threads} · chunk ${env.chunk}')
      ..writeln('apply ${ms(env.applyTime)} · alis ${ms(env.clearTime)} (pinakamatagal)')
      ..writeln('RAM app: base ${env.rssBaseMb} MB → LoRA ${env.rssLoraMb} MB'
          ' (${_signed(env.rssLoraMb - env.rssBaseMb)} MB) → pagkaalis ${env.rssAfterClearMb} MB'
          ' · libre: ${env.availBaseMb ?? '?'} → ${env.availLoraMb ?? '?'} MB')
      ..writeln('hatol: ${verdict(env, runs)}');
    for (final p in prompts) {
      final mine = runs.where((r) => r.prompt.id == p.id).toList();
      if (mine.isEmpty) continue;
      b
        ..writeln('---')
        ..writeln('> ${p.text} (${p.mood.name}, ${p.lang.name})');
      for (final r in mine) {
        final status = r.error != null
            ? 'error: ${r.error}'
            : r.timedOut
                ? 'timeout · ${ms(r.elapsed)}'
                : '${ms(r.elapsed)} · ${wordCount(r.text)} salita';
        b.writeln('[${r.label}] $status${r.sandbox == null ? '' : ' · sandbox: ${r.sandbox}'}');
        if (r.usage.isNotEmpty) b.writeln('  ${r.usage}');
        b
          ..writeln('  ${r.text.trim().replaceAll('\n', ' ⏎ ')}')
          ..writeln('  hatol: ${grade(r).line}');
      }
      final base = mine.where((r) => r.isBase).firstOrNull;
      final lora = mine.where((r) => !r.isBase).firstOrNull;
      if (base != null && lora != null && base.ok && lora.ok) {
        b.writeln('  pagkakapareho ${similarity(base.text, lora.text).toStringAsFixed(2)}'
            ' · ${changed(base.text, lora.text) ? 'NAGBAGO' : 'halos pareho'}'
            ' · oras ${speedDelta(base.elapsed, lora.elapsed)}');
      }
    }
    return b.toString();
  }

  /// Pares ng base + LoRA bawat tanong (pareho ang id).
  static List<(LoraRun, LoraRun)> _pairs(List<LoraRun> runs) {
    final out = <(LoraRun, LoraRun)>[];
    for (final p in prompts) {
      final base = runs.where((r) => r.prompt.id == p.id && r.isBase).firstOrNull;
      final lora = runs.where((r) => r.prompt.id == p.id && !r.isBase).firstOrNull;
      if (base != null && lora != null) out.add((base, lora));
    }
    return out;
  }

  /// Maliit na titik, tuwid na apostrophe.
  static String _fold(String s) => s.toLowerCase().replaceAll('’', "'");

  static Set<String> _words(String s) => RegExp(r"[\p{L}\p{N}']+", unicode: true)
      .allMatches(s)
      .map((m) => m.group(0)!)
      .toSet();

  static String _signed(int n) => n >= 0 ? '+$n' : '$n';
}