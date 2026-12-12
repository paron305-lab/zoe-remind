import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/memory/companion_facts.dart';

/// ZoeHope (H1) — isang linya ni Zoe galing sa `assets/zoe_hope.db`.
///
/// Ang [text] ay may placeholder pa ({name}, {item}); gamitin ang [render].
class HopeLine {
  const HopeLine({
    required this.id,
    required this.uid,
    required this.section,
    required this.slot,
    required this.lang,
    required this.style,
    required this.text,
    required this.source,
    this.topic,
    this.step,
    this.mood,
    this.tone,
    this.humor,
    this.action,
    this.vars = const {},
    this.reviewed = false,
    this.rung = '',
  });

  /// Row id sa zoe_hope.db (nagbabago bawat build — gamitin ang [uid]).
  final int id;

  /// Stable na id (gold id o hash ng laman). Ito ang nasa `hope_seen`.
  final String uid;
  final String section;
  final String slot;
  final String? topic;
  final String? step;

  /// 'english' / 'tagalog' / 'both'.
  final String lang;

  /// 'default' / 'diretso' / 'malambing'.
  final String style;
  final String? mood;
  final String? tone;
  final String? humor;

  /// action_offer lang (H3): 'task', 'reminder', 'steps', 'save_win', 'rest',
  /// 'break' — pwedeng 'task|steps'.
  final String? action;

  /// Mga placeholder na kailangan: {'name'}, {'item'}.
  final Set<String> vars;
  final String text;

  /// 'gold' / 'level3' / 'pack'.
  final String source;
  final bool reviewed;

  /// Aling baitang ng fallback ang nakahanap (Developer card): 'exact',
  /// 'no_tone', 'no_mood', 'default_style', 'generic'. May '@tagalog' kapag
  /// ibang wika ang ginamit.
  final String rung;

  bool get needsName => vars.contains('name');
  bool get needsItem => vars.contains('item');

  /// Pinapalitan ang {name} / {item}. Kapag walang ibinigay, tinatanggal ang
  /// placeholder (pero hindi dapat mapili ang ganoong linya — tingnan ang
  /// HopeQuery.name / item).
  String render({String? name, String? item}) {
    var out = text;
    out = out.replaceAll('{name}', (name ?? '').trim());
    out = out.replaceAll('{item}', (item ?? '').trim());
    // ", !" / "  " na naiwan kapag walang pangalan ("Hi, {name}!" → "Hi!")
    out = out.replaceAllMapped(RegExp(r'\s+([,.!?…])'), (m) => m[1]!);
    out = out.replaceAllMapped(RegExp(r',([!?.…])'), (m) => m[1]!);
    out = out.replaceAll(RegExp(r'\s{2,}'), ' ');
    return out.trim();
  }

  HopeLine withRung(String r) => HopeLine(
        id: id,
        uid: uid,
        section: section,
        slot: slot,
        topic: topic,
        step: step,
        lang: lang,
        style: style,
        mood: mood,
        tone: tone,
        humor: humor,
        action: action,
        vars: vars,
        text: text,
        source: source,
        reviewed: reviewed,
        rung: r,
      );

  static HopeLine fromRow(Map<String, Object?> r, {String rung = ''}) {
    final vars = (r['vars'] as String? ?? '').split(',').where((v) => v.isNotEmpty).toSet();
    return HopeLine(
      id: r['id'] as int,
      uid: r['uid'] as String,
      section: r['section'] as String,
      slot: r['slot'] as String,
      topic: r['topic'] as String?,
      step: r['step'] as String?,
      lang: r['lang'] as String,
      style: r['style'] as String,
      mood: r['zoe_mood'] as String?,
      tone: r['user_tone'] as String?,
      humor: r['humor'] as String?,
      action: r['action'] as String?,
      vars: vars,
      text: r['text'] as String,
      source: r['source'] as String,
      reviewed: (r['reviewed'] as int? ?? 0) == 1,
      rung: rung,
    );
  }

  @override
  String toString() => '[$section/$slot/$lang/$style${mood == null ? '' : '/$mood'}] $text';
}

/// Ano ang hinahanap: isang slot sa isang section, sa wika at style ng user.
///
/// Halimbawa: section 'topic', slot 'overwhelmed.ack'; o section 'level3',
/// slot 'greet'.
class HopeQuery {
  const HopeQuery({
    required this.section,
    required this.slot,
    required this.lang,
    this.style,
    this.mood,
    this.tone,
    this.name,
    this.item,
    this.humor,
    this.remember = true,
    this.blockedActions = const {},
  });

  final String section;
  final String slot;
  final ZoeLanguage lang;

  /// null = default.
  final TalkStyle? style;

  /// Mood ni Zoe (Mood Engine). null = kahit ano.
  final MoodState? mood;

  /// Tono ng user (ToneDetector). null = kahit ano.
  final UserTone? tone;

  /// Nickname. null / '' = hindi pipili ng linyang may {name}.
  final String? name;

  /// Ang bagay (hal. pangalan ng task). null = walang linyang may {item}.
  final String? item;

  /// Mga biro na pwede. null = kahit ano · {} = walang biro.
  /// Gamitin ang [humorFor] para sa patakaran ng Character Bible.
  final Set<String>? humor;

  /// true = itatala sa hope_seen (para hindi maulit). false = silip lang.
  final bool remember;

  /// H3b (action_offer): hindi pipili ng linyang may alinman sa mga tag na ito
  /// (hal. {'save_win'} kapag OFF ang long-term memory).
  final Set<String> blockedActions;

  String get langKey => langKeyOf(lang);
  String get styleKey => style?.value ?? 'default';

  /// Susi ng no-repeat: section/slot/lang.
  String get seenKey => '$section/$slot/$langKey';

  static String langKeyOf(ZoeLanguage l) => switch (l) {
        ZoeLanguage.english => 'english',
        ZoeLanguage.tagalog => 'tagalog',
        ZoeLanguage.both => 'both',
      };

  /// Kapag walang linya sa wika ng user: Taglish → Tagalog → English;
  /// Tagalog → Taglish. English ay English lang (hindi bibigyan ng Tagalog).
  static List<String> langChain(ZoeLanguage l) => switch (l) {
        ZoeLanguage.both => const ['both', 'tagalog', 'english'],
        ZoeLanguage.tagalog => const ['tagalog', 'both'],
        ZoeLanguage.english => const ['english'],
      };

  /// Character Bible §3 — anong biro ang pwede ayon sa tono ng user.
  /// [userAsked] = pinili ng user ang "pampagaan" (lighten) o humiling ng biro.
  static Set<String> humorFor(UserTone? tone, {bool userAsked = false}) {
    const all = {'corny_hugot', 'teasing', 'wholesome', 'dry'};
    const soft = {'corny_hugot', 'wholesome', 'dry'};
    switch (tone) {
      case null:
      case UserTone.neutral:
      case UserTone.happy:
        return all;
      case UserTone.tired:
        return soft;
      case UserTone.stressed:
      case UserTone.sad:
      case UserTone.upset:
      case UserTone.worried:
        return userAsked ? soft : const {};
    }
  }
}