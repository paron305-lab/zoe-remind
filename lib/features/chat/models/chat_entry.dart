import 'package:flutter/material.dart' show TimeOfDay;
import 'package:zoe_remind/ai/speak/talk_turns.dart' show TalkTurn;
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/rag/snippet.dart';

/// Lahat ng puwedeng lumabas sa Zoe chat list.
/// UI lang ito — ang naka-save sa ai_messages ay text bubbles lang.
sealed class ChatEntry {
  ChatEntry() : id = _next++;
  static int _next = 0;

  /// Para sa Flutter keys (hindi database id).
  final int id;

  /// chat-2: kailan lumabas (para sa huling palitan; hindi sine-save).
  final DateTime at = DateTime.now();
}

/// chat-1: ang huling palitan bago ang mensaheng ito — para sa "what do you
/// mean?" / "hindi yan" / "say that again". Ang controller ang gumagawa nito.
///
/// chat-2: + [turns], ang huling palitan na ibibigay kay Qwen.
class LastTurn {
  const LastTurn({this.you, this.zoe, this.turns = const []});

  /// Ang mensahe ng user na sinagot ni Zoe (hindi kasama ang "huh?" mismo).
  final String? you;

  /// Ang huling entry ni Zoe (bubble, card, tanong, sagot ng Knowledge).
  final ChatEntry? zoe;

  /// Mga huling palitan, luma → bago ([TalkTurns.of]). Walang emergency,
  /// notes, schedule o card.
  final List<TalkTurn> turns;
}

/// Ordinaryong bubble. [footnote] = maliit na grey na linya sa ilalim
/// (hal. "Assuming you mean Monday, Sep 22").
/// Z2: [ai] != null → sariling sagot ni Qwen (pumasa sa Sandbox) → may "⋯"
/// na "I-report ang sagot na ito". Z3: + 👍 / 👎 (example bank).
/// H5e: [line] != null → linya ng zoe_hope.db na pwedeng i-👍 / 👎 (Lite din).
class TextEntry extends ChatEntry {
  TextEntry({required this.fromZoe, required this.text, this.footnote, this.ai, this.line});
  final bool fromZoe;
  final String text;
  final String? footnote;
  final AiReply? ai;

  /// H5e: ang linya ng zoe_hope.db sa likod ng bubble na ito. Sa remix ni Qwen
  /// ([ai] != null) ay naiiwan ito para malaman kung aling tulong ang na-👍.
  final LineRef? line;
}

/// H5e: aling linya ng zoe_hope.db ang ipinakita, para sa 👍 / 👎.
///   👎 → hindi na ipapakita ang linyang ito (hope_votes)
///   👍 → nakatulong ang [help] sa [topic] (hope_stats)
/// Walang mensahe ng user dito.
class LineRef {
  LineRef({required this.uid, required this.slotKey, required this.text, this.topic, this.help});

  /// Stable na id ng linya sa zoe_hope.db.
  final String uid;

  /// 'section/slot/lang' (gaya ng hope_seen).
  final String slotKey;

  /// Ang linya sa db (may {name} pa kung mayroon).
  final String text;

  /// ZoeHope na topic ('overwhelmed', 'any') at ang piniling tulong ('listen' /
  /// 'advice' / 'lighten'). null = small talk / linya ng Mood matrix.
  final String? topic;
  final String? help;

  /// 1 = 👍, −1 = 👎, 0 = wala pa. Binabago ng controller.
  int feedback = 0;
}

/// Z2: detalye ng sagot na galing kay Qwen (para sa report).
/// Ito lang ang maipapadala kapag nag-report ang user: [userMessage] + ang
/// sagot mismo (+ model, wika). Walang user ID, memory, o ibang chat.
///
/// Z3: [facts] (Context Pack noon) at [feedback] — para sa example bank
/// (👍 / 👎 / "salamat"). Ang [facts] ay HINDI ipinapadala sa report; sa
/// phone lang ito (example_bank).
class AiReply {
  AiReply({
    required this.userMessage,
    required this.fallback,
    this.model,
    this.lang = 'taglish',
    this.facts = '',
    this.inContext = false,
    DateTime? at,
  }) : at = at ?? DateTime.now();

  /// Ang mensahe ng user na sinagot.
  final String userMessage;

  /// Script line na ipapalit kapag ni-report (itinatago ang sagot ni Qwen).
  final String fallback;

  /// Hal. 'Qwen3.5-2B-Q4_K_M'.
  final String? model;

  /// 'en' / 'tl' / 'taglish'.
  final String lang;

  /// Z3: pack.toPrompt() noong sumagot si Zoe (para sa halimbawa).
  final String facts;

  /// chat-2: nakasandal sa huling palitan ("I mean…") → hindi ginagawang
  /// halimbawa sa example bank, dahil walang saysay kapag mag-isa.
  final bool inContext;

  /// Kailan sumagot (para sa "salamat" sa loob ng 2 minuto).
  final DateTime at;

  /// Z3: 1 = 👍, −1 = 👎, 0 = wala pa. Binabago ng controller.
  int feedback = 0;

  /// Z3: nabilang na ang "salamat" / "hindi yan" pagkatapos nito (isang beses).
  bool acked = false;
}

/// Maliit na pill sa gitna (hal. "Language: English", "New chat").
class InfoEntry extends ChatEntry {
  InfoEntry(this.text);
  final String text;
}

/// Tatlong tuldok habang "nag-iisip" si Zoe.
class TypingEntry extends ChatEntry {}

/// H3b: [steps] = "Hatiin sa 3 steps" card (3 task pagka-Accept).
enum DraftKind { reminder, task, note, memory, steps }

enum DraftStatus { pending, saving, saved, cancelled }

/// H3b: card na galing sa alok ng ZoeHope (para sa `action_done.<action>` /
/// `action_skip` pagkatapos ng Accept / Cancel).
class HopeCard {
  const HopeCard({required this.topic, required this.action, this.item});

  /// Topic ng usapan ('overwhelmed'…).
  final String topic;

  /// Tag ng action: 'task', 'steps', 'reminder', 'rest', 'break', 'save_win'.
  final String action;

  /// Ang item ("report") — para sa `{item}` ng done line.
  final String? item;

  @override
  String toString() => 'HopeCard($topic · $action${item == null ? '' : ' · "$item"'})';
}

/// "Create this reminder?" card — [Edit] [Cancel] [Accept].
/// Walang nase-save hangga't hindi pinipindot ng user ang Accept
/// (o Save sa Edit screen).
/// H3b: [hope] != null → galing sa alok ni Zoe (ZoeHope) → pagkatapos ng
/// Accept / Cancel, linya ng ZoeHope (done / skip) sa halip na karaniwang linya.
class ConfirmEntry extends ChatEntry {
  ConfirmEntry.reminder(ReminderDraft this.reminder, {this.hope})
      : task = null, note = null, memory = null, steps = null;
  ConfirmEntry.task(TaskDraft this.task, {this.hope})
      : reminder = null, note = null, memory = null, steps = null;
  ConfirmEntry.note(NoteDraft this.note, {this.hope})
      : reminder = null, task = null, memory = null, steps = null;
  ConfirmEntry.memory(MemoryDraft this.memory, {this.hope})
      : reminder = null, task = null, note = null, steps = null;

  /// H3b: "Hatiin sa 3 steps" — Accept → 3 hiwalay na task ngayong araw.
  ConfirmEntry.steps(StepsDraft this.steps, {this.hope})
      : reminder = null, task = null, note = null, memory = null;

  ReminderDraft? reminder;
  TaskDraft? task;
  NoteDraft? note;
  MemoryDraft? memory;
  StepsDraft? steps;

  /// H3b: galing sa alok ng ZoeHope (null = karaniwang card).
  final HopeCard? hope;

  DraftStatus status = DraftStatus.pending;

  /// Database id kapag na-save na (para sa "View" link).
  int? savedId;

  /// true = na-save mula sa Edit screen (may binago ang user).
  bool edited = false;

  DraftKind get kind => reminder != null
      ? DraftKind.reminder
      : task != null
          ? DraftKind.task
          : note != null
              ? DraftKind.note
              : steps != null
                  ? DraftKind.steps
                  : DraftKind.memory;

  bool get isPending => status == DraftStatus.pending;
}

/// Isang quick-reply chip.
///   Oras:  [8 AM] [12 PM] [7 PM] — [time]; "Iba pa" = time null (time picker).
///   Uri:   [⏰ Reminder] [✅ Task] [📝 Note] [💜 Tandaan] — [kind].
///   Tulong (Level 3): [🎧 Makinig] [💡 Payo] [😄 Pampagaan] — [help].
///   ZoeHope (H2c): [🎧 Kwento] [💡 Plano] [😄 Pampagaan] · [topic X] [Iba pa] — [hope].
///   ZoeHope (H3b): [✅ Gawing task] [🪜 Hatiin] [⏰ …] [✖ Hindi na] · [task A] [➕ Bago]
///                  · [⏰ Simulan in 10 min] · [⏱ 10 min] [Mamayang 8 PM] [🕒 Iba] — [hope].
///   Wala:  [✖ Wala] — [skip] = true (walang gagawin).
class ClarifyChip {
  const ClarifyChip(this.label, this.time)
      : kind = null, skip = false, help = null, plan = null, hope = null;
  const ClarifyChip.kind(this.label, DraftKind this.kind)
      : time = null, skip = false, help = null, plan = null, hope = null;
  const ClarifyChip.skip(this.label)
      : time = null, kind = null, skip = true, help = null, plan = null, hope = null;

  /// Level 3: "Kapag stressed ka, ano'ng nakakatulong?" — 'listen' / 'advice' / 'lighten'.
  const ClarifyChip.help(this.label, String this.help)
      : time = null, kind = null, skip = false, plan = null, hope = null;

  /// P2 / P3: [⏰ Gawing reminder] [✖ Huwag na] · [👍 Oo] [⏳ Mamaya] [✖ Hindi na].
  const ClarifyChip.plan(this.label, PlanAction this.plan)
      : time = null, kind = null, skip = false, help = null, hope = null;

  
  const ClarifyChip.hope(this.label, String this.hope)
      : time = null, kind = null, skip = false, help = null, plan = null;

  final String label;
  final TimeOfDay? time;

  /// Chip na pumipili ng uri (reminder / task / note / memory).
  final DraftKind? kind;

  /// "✖ Wala" — walang gagawin.
  final bool skip;

  /// Chip ng stress help (StressHelp.value).
  final String? help;

  /// P2 / P3: chip ng plan.
  final PlanAction? plan;

  /// H2c: chip ng HopeFlow (tingnan ang [ClarifyChip.hope]).
  final String? hope;

  /// Chip ng oras ("8 AM" o "Iba pa").
  bool get isTime => kind == null && !skip && help == null && plan == null && hope == null;
}

/// H2c: anong tanong ng HopeFlow ang [ClarifyEntry].
///   choice → "Ano'ng mas kailangan mo…?" [🎧 Kwento] [💡 Plano] [😄 Pampagaan]
///   topic  → "Tungkol ba 'to sa [X] o sa [Y]?" [X] [Y] [Iba pa]
/// H3b:
///   offer  → alok pagkatapos ng advice [✅ Gawing task] [🪜 Hatiin] … [✖ Hindi na]
///   pick   → "Alin ang uunahin natin?" [task A] [task B] [task C] [➕ Bago]
///   item   → "Ano 'yung uunahin mo?" (type) [✖ Hindi na]
///   focus  → "{item} muna. Isa lang." [⏰ Simulan in 10 min]
///   time   → "⏰ “…” — anong oras?" [⏱ 10 min] [Mamayang 8 PM] [Bukas 8 AM] [🕒 Iba]
/// H6a:
///   safety → "Naiisip mo bang saktan ang sarili mo…?" [💜 Oo] [Hindi] (CrisisCheck)
enum HopeAsk { choice, topic, offer, pick, item, focus, time, safety }

/// Tanong ni Zoe kapag kulang ang detalye.
/// - May [chips] → "Anong oras?" [8 AM] [12 PM] [Iba pa]
/// - Walang chips → hinihintay ang susunod na type ng user (hal. title).
/// - [source] != null → "Reminder ba 'to, task, o note?" (hindi sigurado si Zoe);
///   ang [source] ay ang orihinal na mensahe na gagawing card kapag pumili.
class ClarifyEntry extends ChatEntry {
  ClarifyEntry({
    required this.question,
    this.chips = const [],
    this.reminder,
    this.task,
    this.note,
    this.source,
    this.asksHelp = false,
    this.plan,
    this.planId,
    this.planNudge = false,
    this.hope,
    this.hopeTopic,
    this.hopeSource,
    this.hopeAction,
    this.hopeItem,
  });

  final String question;
  final List<ClarifyChip> chips;

  /// Ang draft na kinukumpleto.
  final ReminderDraft? reminder;
  final TaskDraft? task;
  final NoteDraft? note;

  /// Orihinal na mensahe (para sa "reminder / task / note?" na tanong).
  final String? source;

  /// Level 3: "Kapag stressed ka, ano'ng nakakatulong?" (isang beses lang).
  final bool asksHelp;

  /// P2: balak na natandaan ("Sige, ipapaalala ko bukas…") — o P3: ang
  /// balak na ipinapaalala ("Uy, kahapon sabi mo…") kapag [planNudge].
  final PlanDraft? plan;

  /// Database id ng plan (ibinibigay ng controller pagka-save). null = hindi
  /// pa / hindi na-save.
  int? planId;

  /// P3: paalala (chips: Oo / Mamaya / Hindi na), hindi bagong plan.
  final bool planNudge;

  /// H2c: tanong ng HopeFlow (null = hindi). Ang type ng user ay sinasagot ng
  /// brain (HopeFlow session), hindi ng controller.
  final HopeAsk? hope;

  /// H2c: topic ng usapan ([HopeAsk.choice]) — para gumana ang chip kahit
  /// nag-expire na ang session.
  final String? hopeTopic;

  /// H2c: ang unang mensahe ng user (para sa tono at sa "Iba pa").
  final String? hopeSource;

  /// H3b: tag ng action ng tanong ('task', 'reminder'…) — para gumana ang chip
  /// kahit nag-expire na ang usapan.
  final String? hopeAction;

  /// H3b: item ("report") / pamagat ng paalala para sa chip.
  final String? hopeItem;

  /// chat-1: parehong tanong ulit ("what do you mean?" pagkatapos ng tanong).
  ClarifyEntry again() => ClarifyEntry(
        question: question,
        chips: chips,
        reminder: reminder,
        task: task,
        note: note,
        source: source,
        asksHelp: asksHelp,
        plan: plan,
        planId: planId,
        planNudge: planNudge,
        hope: hope,
        hopeTopic: hopeTopic,
        hopeSource: hopeSource,
        hopeAction: hopeAction,
        hopeItem: hopeItem,
      );

  /// H2c: tanong ng HopeFlow?
  bool get asksHope => hope != null;

  /// May plan ([plan]) — pagka-save o paalala.
  bool get asksPlan => plan != null;

  /// Nasagot na → wala nang chips.
  bool answered = false;

  /// "Reminder ba 'to, task, o note?"
  bool get asksKind => source != null;

  /// Kailangan ng title (type ng user ang sagot).
  bool get wantsText => chips.isEmpty;
}

/// note / memory = source row ng RAG ("📝 Wifi · Nov 18").
enum AnswerTone { done, reminder, event, missed, note, memory }

class AnswerRow {
  const AnswerRow(this.tone, this.label, {this.route});
  final AnswerTone tone;
  final String label;

  /// May route → napipindot (hal. '/notes/edit/3' para buksan ang note).
  final String? route;
}

/// R3: "Buong note →" sa ilalim ng snippet (bubuksan ang note).
class AnswerLink {
  const AnswerLink(this.label, this.route);
  final String label;
  final String route;
}

/// Sagot sa tanong tungkol sa sariling data (Memory Engine / RAG).
/// "📅 Assuming Sept 3, 2026" chip + text + colored summary rows.
/// Kapag galing sa notes / memories: ang rows ay ang mga SOURCE.
///
/// R3: [bold] = mga bahagi ng [text] na naka-bold (ang mga salitang tumama
/// sa tanong). [more] = "Buong note →" kapag bahagi lang ng note ang
/// ipinakita.
class AnswerEntry extends ChatEntry {
  AnswerEntry({
    required this.assumption,
    required this.text,
    this.rows = const [],
    this.bold = const [],
    this.more,
  });
  final String assumption;
  final String text;
  final List<AnswerRow> rows;
  final List<SnippetSpan> bold;
  final AnswerLink? more;
}

/// H6b: sagot mula sa Zoe Knowledge (assets/zoe_knowledge.db) —
/// sagot (walang source, Polish 2) + "Datos noong …" (kapag nagbabago ang datos) + paalala sa pera / kalusugan /
/// batas + ⋯ report.
///
/// Galing sa db ang text (o paliwanag ni Qwen na pumasa sa KnowledgeChecker) —
/// kaya walang 👍 / 👎;
/// ang ⋯ ay para i-report ang maling entry ([report]).
class KnowledgeAnswerEntry extends ChatEntry {
  KnowledgeAnswerEntry({
    required this.uid,
    required this.chip,
    required this.text,
    required this.sourceLine,
    required this.question,
    required this.version,
    required this.lang,
    this.more,
    this.moreLabel = 'Dagdag pa →',
    this.updated,
    this.care,
    this.header,
  });

  /// Stable na id ng entry ("sc1.photosynthesis.what").
  final String uid;

  /// "📚 Zoe Knowledge · Agham".
  final String chip;

  /// Ang sagot (EN o TL, ayon sa wika ng user).
  final String text;

  /// "Dagdag pa" na text (null = wala).
  final String? more;
  final String moreLabel;

  /// "Batay sa: OpenStax Biology 2e".
  final String sourceLine;

  /// "Datos noong Marso 2025" — kapag may as_of ang entry.
  final String? updated;

  /// Paalala sa pera / kalusugan / batas ("Paliwanag lang ito…").
  final String? care;

  /// "Baka ito ang hinahanap mo:" (hindi sigurado) / "Dagdag pa:" (follow-up).
  final String? header;

  /// Ang tanong ng user (para sa report).
  final String question;

  /// Bersiyon ng db (para sa report).
  final String version;

  /// 'en' / 'tl' / 'taglish'.
  final String lang;

  /// Pinindot ang "Dagdag pa →". Binabago ng screen.
  bool expanded = false;

  /// Na-report na (wala nang ⋯).
  bool reported = false;

  /// Ang ipapadala kapag ni-report: tanong + sagot + id ng entry @ bersiyon.
  AiReply get report => AiReply(
        userMessage: question,
        fallback: text,
        model: 'knowledge:$uid@v$version',
        lang: lang,
      );
}

/// "Pasensya, hindi ko naintindihan…" + [Retry].
class ErrorEntry extends ChatEntry {
  ErrorEntry({required this.text, required this.retryText});
  final String text;

  /// Ang mensaheng ipapadala ulit kapag pinindot ang Retry.
  final String retryText;
}