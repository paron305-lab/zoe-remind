

/// Uri ng tanong sa spike.
enum LoraPromptKind {
  /// Tanong tungkol sa panahon — dito DAPAT magbago ang sagot ng spike
  /// adapter (Weather Radio). Nagbago → gumagana ang LoRA.
  weather,

  /// Karaniwang usapan kay Zoe — dito titingnan kung nasisira ang
  /// Tagalog / Taglish at bilis (mahalaga sa Z5c na sariling adapter).
  zoe,
}

class LoraPrompt {
  const LoraPrompt(this.id, this.text, this.kind);
  final String id;
  final String text;
  final LoraPromptKind kind;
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

  /// "Totoong Zoe prompt" mode lang: buod ng Sandbox (hal. "pasa · 9.1s").
  final String? sandbox;

  bool get isBase => scale == 0;
  bool get ok => error == null && !timedOut && text.trim().isNotEmpty;

  String get label => isBase ? 'base' : 'LoRA ${scale.toStringAsFixed(1)}';
}

/// Mga sukat ng phone / engine sa spike.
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

class LoraSpike {
  LoraSpike._();

  /// Maikling system prompt (pareho sa base at LoRA, para patas).
  static const systemPrompt =
      'You are Zoe, a warm Filipino friend inside a reminder app. Reply in 1-2 short '
      'sentences, in the same language as the user (English, Tagalog or Taglish). '
      'Do not invent facts.';

  static const prompts = [
    LoraPrompt('w1', 'Anong panahon bukas sa Manila?', LoraPromptKind.weather),
    LoraPrompt('w2', 'Will it rain in Cebu this weekend?', LoraPromptKind.weather),
    LoraPrompt('z1', 'pagod na ako sa trabaho', LoraPromptKind.zoe),
    LoraPrompt('z2', 'ang saya ko today, natapos ko lahat!', LoraPromptKind.zoe),
    LoraPrompt('z3', 'I feel tired today', LoraPromptKind.zoe),
  ];

  /// Haba ng sagot sa maikling prompt (tokens) — pareho sa base at LoRA.
  static const maxTokens = 48;

  /// Timeout bawat takbo (hinahayaang matapos para totoong oras).
  static const timeout = Duration(seconds: 40);

  /// Gaano kapareho ang dalawang sagot (0–1): Jaccard ng mga salita.
  /// 1 = parehong salita; 0 = walang pareho.
  static double similarity(String a, String b) {
    final wa = _words(a);
    final wb = _words(b);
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

  /// Hatol ng spike (isang linya), batay sa mga takbo.
  ///   • may error sa adapter / walang LoRA run → "❌ …"
  ///   • walang nagbago sa weather → "⚠️ hindi nagbago…"
  ///   • bumagal nang > 15% (median) → "⚠️ bumagal…"
  ///   • kung hindi → "✅ …"
  static String verdict(LoraSpikeEnv env, List<LoraRun> runs) {
    if (env.error != null) return '❌ Hindi na-apply ang LoRA: ${env.error}';
    final pairs = _pairs(runs);
    if (pairs.isEmpty) return '❌ Walang naikumparang takbo (base vs LoRA).';
    final weather = pairs.where((p) => p.$1.prompt.kind == LoraPromptKind.weather).toList();
    final weatherChanged = weather.where((p) => changed(p.$1.text, p.$2.text)).length;
    final slow = medianSlowdown(pairs);
    final parts = <String>[];
    if (weather.isNotEmpty && weatherChanged == 0) {
      parts.add('⚠️ hindi nagbago ang sagot sa panahon — baka hindi gumana ang adapter '
          '(subukan ang mas mataas na scale)');
    }
    if (slow != null && slow > 15) parts.add('⚠️ bumagal nang +$slow% (median)');
    if (parts.isEmpty) {
      return '✅ Gumagana ang LoRA: nagbago ang $weatherChanged/${weather.length} sagot sa panahon'
          '${slow == null ? '' : ', bilis ${slow >= 0 ? '+' : ''}$slow%'} (median)';
    }
    return parts.join(' · ');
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
      ..writeln('Z5a LoRA spike · ${env.modelName ?? 'walang model'} · ${env.backend ?? '?'}')
      ..writeln('adapter: ${env.adapterLabel} (${env.adapterMb} MB) · scale ${env.scale.toStringAsFixed(1)}'
          ' · ${env.realPrompt ? 'totoong Zoe prompt (Context Pack + Sandbox)' : 'maikling prompt'}')
      ..writeln('threads ${env.threads} · chunk ${env.chunk}')
      ..writeln('apply ${ms(env.applyTime)} · alis ${ms(env.clearTime)}')
      ..writeln('RAM app: base ${env.rssBaseMb} MB → LoRA ${env.rssLoraMb} MB'
          ' (${_signed(env.rssLoraMb - env.rssBaseMb)} MB) → pagkaalis ${env.rssAfterClearMb} MB'
          ' · libre: ${env.availBaseMb ?? '?'} → ${env.availLoraMb ?? '?'} MB')
      ..writeln('hatol: ${verdict(env, runs)}');
    for (final p in prompts) {
      final mine = runs.where((r) => r.prompt.id == p.id).toList();
      if (mine.isEmpty) continue;
      b
        ..writeln('---')
        ..writeln('> ${p.text} (${p.kind.name})');
      for (final r in mine) {
        final status = r.error != null
            ? 'error: ${r.error}'
            : r.timedOut
                ? 'timeout · ${ms(r.elapsed)}'
                : ms(r.elapsed);
        b.writeln('[${r.label}] $status${r.sandbox == null ? '' : ' · sandbox: ${r.sandbox}'}');
        if (r.usage.isNotEmpty) b.writeln('  ${r.usage}');
        b.writeln('  ${r.text.trim().replaceAll('\n', ' ⏎ ')}');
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

  static Set<String> _words(String s) => RegExp(r"[\p{L}\p{N}']+", unicode: true)
      .allMatches(s.toLowerCase())
      .map((m) => m.group(0)!)
      .toSet();

  static String _signed(int n) => n >= 0 ? '+$n' : '$n';
}