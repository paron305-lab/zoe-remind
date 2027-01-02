import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/hope_flow.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';

/// ZoeHope H3c — mga hiling kay Qwen (Plus lang) mula sa [HopeChat].
///
/// Ang HopeChat ay script lang pa rin (pure, walang Qwen). Itinatala lang nito
/// kung aling bubble ang pwedeng sabihin ni Qwen sa sariling salita
/// ([HopeRemix]) at kung aling steps card ang pwedeng palitan ng hakbang ni
/// Qwen ([StepsAsk]). Ang ChatPreviewBrain ang tumatawag sa ZoeSpeaker
/// (kapag Plus) at hinihintay ang sagot bago ipakita ang bubble / card.
///
/// Aling bubble ang nire-remix (decision 4 ng H3 plan):
///   • ang choice line (listen / advice / lighten) sa turn ng pinili, at
///   • ang close line sa turn ng close;
///   • H5d: more_1 / more_2 / what_if (pakikinig lang, walang payo) at
///     better / thanks (walang bagong tanong) — [HopeStep.remixSlot];
///   • chat-2: ang ack (unang sagot sa damdamin) — aliw lang, walang payo at
///     walang tanong, dahil may kasunod nang chips.
/// Hindi kailanman: worse, didnt_help, more_3 (may chips), ask_opinion, reopen,
/// linya ng Mood matrix (sa brain iyon), ask chips, tanong ng topic, alok, tanong ng item,
/// done / skip, crisis / HarmGuard, linyang hindi galing sa zoe_hope.db, at
/// usapang may pera / kalusugan / legal ([scriptOnly]).
class HopeRemix {
  const HopeRemix({
    required this.entry,
    required this.step,
    required this.topic,
    required this.script,
    required this.userText,
    required this.userTone,
    required this.zoeMood,
  });

  /// Ang bubble na may script line (papalitan kapag pumasa ang sagot ni Qwen).
  final TextEntry entry;

  /// listen / advice / lighten / close, o kasunod (H5d). Kay Qwen at sa Sandbox
  /// ang ginagamit ay [HopeStep.remixSlot].
  final HopeStep step;

  /// Topic ng usapan ('work_tired'…).
  final String? topic;

  /// Ang script line (galing sa zoe_hope.db, naka-render na).
  final String script;

  /// Ang sinabi ng user: ang mensahe ngayon, o ang unang mensahe ng usapan
  /// kapag chip ang pinindot.
  final String userText;

  /// Basa ng EmotionFusion (para sa `[hope]` na linya): 'tired', 'gentle'…
  final String userTone;
  final String zoeMood;

  /// Pwede bang i-remix ang step na ito?
  static bool remixes(HopeStep step) =>
      step.isChoice ||
      step == HopeStep.ack ||
      step == HopeStep.close ||
      step == HopeStep.more1 ||
      step == HopeStep.more2 ||
      step == HopeStep.whatIf ||
      step == HopeStep.better ||
      step == HopeStep.thanks;

  /// Pera / kalusugan / legal → script lang (walang Qwen), kahit pumasa pa sa
  /// Sandbox. Mas maingat: kahit "budget report" o "contract" sa trabaho.
  static final _sensitive = RegExp(
    // pera
    r'\b(pera|utang|inutang|umutang|nangutang|pautang|bayarin|loan|loans|debt|debts|money|salary'
    r'|sweldo|suweldo|sahod|rent|upa|renta|bills?|credit card|gcash|bangko|bank|invest\w*|stocks?'
    r'|crypto|ipon|savings|budget|gastos|finance\w*|financial|tuition|matrikula|bayad|magbayad)\b'
    // kalusugan
    r'|\b(sakit|nagkasakit|masakit|gamot|doktor|doctor|ospital|hospital|clinic|klinika|check-?up'
    r'|diagnos\w*|symptoms?|sintomas|lagnat|fever|ubo|cough|sick|illness|therapy|therapist'
    r'|psychiatrist|psychologist|meds|medicine|medication|reseta|pregnan\w*|buntis|depress\w*'
    r'|anxiety|panic attacks?|insomnia)\b'
    // legal
    r'|\b(kaso|kakasuhan|demanda|idemanda|abogado|lawyer|attorney|pulis|police|korte|court'
    r'|presinto|blotter|nbi|kulong|makulong|legal|contract|kontrata|lawsuit|sue|sued)\b',
    caseSensitive: false,
  );

  /// true = may pera / kalusugan / legal sa alinman sa [texts] → script lang.
  static bool scriptOnly(Iterable<String> texts) => texts.any((t) => _sensitive.hasMatch(t));

  @override
  String toString() => 'HopeRemix(${step.slot} · $topic)';
}

/// ZoeHope H3c — steps card na pwedeng palitan ng 3 hakbang ni Qwen (Plus).
/// Lumalabas agad ang card na may template; kapag pumasa ang hakbang ni Qwen
/// at hindi pa binago / tinanggap / kinansela ng user, papalitan ang mga row
/// ("✨ inayos ni Zoe").
class StepsAsk {
  const StepsAsk({required this.card, required this.item, required this.kind});

  /// Ang steps card ([ConfirmEntry.steps]).
  final ConfirmEntry card;

  /// Ang hinahati ("report").
  final String item;

  /// Template na ginamit (study, work…).
  final StepKind kind;

  @override
  String toString() => 'StepsAsk("$item" · ${kind.name})';
}