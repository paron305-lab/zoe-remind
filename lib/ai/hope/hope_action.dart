/// ZoeHope H3b + H4b — mga alok ni Zoe pagkatapos ng 💡 Plano (advice), at sa
/// small_win pagkatapos ng kwento (🏆 Itabi).
///
/// Ang [tag] ay pareho ng `action` column ng zoe_hope.db at ng dulo ng mga
/// slot (`overwhelmed.action_done.task`, `title.break`…).
///
/// H4b: [note] — 📝 note card (decision: pros / cons; boss_coworker: "isulat
/// muna bago sumagot"). Pamagat mula sa `title.note.<topic>`.
enum HopeAction {
  task('task'),
  steps('steps'),
  reminder('reminder'),
  rest('rest'),
  takeBreak('break'),
  saveWin('save_win'),
  note('note');

  const HopeAction(this.tag);

  final String tag;

  static HopeAction? fromTag(String? tag) {
    for (final a in values) {
      if (a.tag == tag) return a;
    }
    return null;
  }

  /// 'task|steps' → [task, steps]. null / hindi kilala → [].
  static List<HopeAction> parse(String? tags) {
    if (tags == null || tags.trim().isEmpty) return const [];
    final out = <HopeAction>[];
    for (final t in tags.split('|')) {
      final a = fromTag(t.trim());
      if (a != null && !out.contains(a)) out.add(a);
    }
    return out;
  }

  /// Paalala ang dulo (reminder card + oras).
  bool get isReminder => this == reminder || this == rest || this == takeBreak;
}

/// Aling alok ang pwede bawat topic (galing sa mga tag ng action_offer sa
/// zoe_hope.db), at alin ang nagtatanong ng item ("Ano 'yung uunahin mo?").
///
/// DAPAT tugma sa `ITEM_ACTIONS` ng tool/hope/check_hope.py (may test).
class TopicActions {
  TopicActions._();

  static const byTopic = <String, List<HopeAction>>{
    'overwhelmed': [HopeAction.task, HopeAction.steps, HopeAction.reminder, HopeAction.takeBreak],
    'procrastination': [HopeAction.task, HopeAction.steps, HopeAction.reminder],
    'work_tired': [HopeAction.task, HopeAction.reminder, HopeAction.rest, HopeAction.takeBreak],
    'self_doubt': [HopeAction.task, HopeAction.steps, HopeAction.reminder, HopeAction.saveWin],
    'comeback': [HopeAction.task, HopeAction.steps, HopeAction.reminder],
    // H4b — Wave 2
    'focus_study': [HopeAction.task, HopeAction.steps, HopeAction.takeBreak],
    'sleep_habits': [HopeAction.rest, HopeAction.reminder],
    'decision': [HopeAction.note, HopeAction.reminder],
    'motivation_low': [HopeAction.task, HopeAction.steps, HopeAction.reminder],
    'big_day_tomorrow': [HopeAction.steps, HopeAction.reminder, HopeAction.rest],
    'comparison': [HopeAction.saveWin, HopeAction.steps],
    'lonely': [HopeAction.reminder],
    'boss_coworker': [HopeAction.note, HopeAction.takeBreak, HopeAction.rest],
    'small_win': [HopeAction.saveWin],
  };

  /// Mirror ng ITEM_ACTIONS: ang mga ito lang ang may `action_item.<action>`.
  /// Ang reminder ng work_tired / self_doubt / sleep_habits, rest at break ay
  /// walang item (pamagat lang mula sa `title.<…>`). Ang note ay laging may item.
  static const itemActions = <String, Set<HopeAction>>{
    'overwhelmed': {HopeAction.task, HopeAction.steps, HopeAction.reminder},
    'procrastination': {HopeAction.task, HopeAction.steps, HopeAction.reminder},
    'work_tired': {HopeAction.task},
    'self_doubt': {HopeAction.task, HopeAction.steps, HopeAction.saveWin},
    'comeback': {HopeAction.task, HopeAction.steps, HopeAction.reminder},
    // H4b — Wave 2 (sleep_habits: wala)
    'focus_study': {HopeAction.task, HopeAction.steps},
    'decision': {HopeAction.note, HopeAction.reminder},
    'motivation_low': {HopeAction.task, HopeAction.steps, HopeAction.reminder},
    'big_day_tomorrow': {HopeAction.steps, HopeAction.reminder},
    'comparison': {HopeAction.saveWin, HopeAction.steps},
    'lonely': {HopeAction.reminder},
    'boss_coworker': {HopeAction.note},
    'small_win': {HopeAction.saveWin},
  };

  /// Mga pwedeng alok sa [topic]. [memoryOn] = false → walang save_win
  /// (hindi masa-save ang panalo kapag OFF ang long-term memory).
  static List<HopeAction> of(String? topic, {bool memoryOn = true}) => [
        for (final a in byTopic[topic] ?? const <HopeAction>[])
          if (memoryOn || a != HopeAction.saveWin) a,
      ];

  /// Kailangan ba ng item ang [action] sa [topic]?
  static bool needsItem(String topic, HopeAction action) =>
      itemActions[topic]?.contains(action) ?? false;

  /// Kapag walang tag ang linya ng alok (luma / pekeng linya): ang unang
  /// dalawang pwede.
  static List<HopeAction> fallback(String? topic, Set<HopeAction> allowed) =>
      [for (final a in of(topic)) if (allowed.contains(a)) a].take(2).toList();

  /// H4b: ang "isulat / ilista / list" ay task o note — depende sa topic.
  /// [a] pwede na → [a]; task pero note lang ang pwede (decision,
  /// boss_coworker) → note; note pero task lang ang pwede → task; iba → null.
  static HopeAction? fit(HopeAction a, Set<HopeAction> allowed) {
    if (allowed.isEmpty || allowed.contains(a)) return a;
    if (a == HopeAction.task && allowed.contains(HopeAction.note)) return HopeAction.note;
    if (a == HopeAction.note && allowed.contains(HopeAction.task)) return HopeAction.task;
    return null;
  }
}

/// Uri ng gagawin → aling `steps.<kind>` na template (3 hakbang).
///
/// H4b: [prep] — paghahanda ngayong gabi para sa malaking araw bukas
/// (big_day_tomorrow lang, tingnan ang [forTopic]).
enum StepKind {
  study,
  work,
  cleaning,
  workout,
  errands,
  generic,
  prep;

  static final _words = <StepKind, RegExp>{
    StepKind.study: RegExp(
        r'\b(?:study|studying|review|reviewer|exam|exams|quiz|test|thesis|aral|mag-?aral|pag-?aaral|reviewhin'
        r'|homework|assignment|module|modules|reading|readings|chapter|lesson|lessons|notes|research|essay'
        r'|recitation|board exam|klase|class)\b',
        caseSensitive: false),
    StepKind.workout: RegExp(
        r'\b(?:workout|work out|gym|run|running|jog|jogging|takbo|tumakbo|exercise|ehersisyo|mag-?exercise'
        r'|yoga|stretching|walk|lakad|maglakad|swim|bike|cardio|training)\b',
        caseSensitive: false),
    StepKind.cleaning: RegExp(
        r'\b(?:clean|cleaning|linis|maglinis|paglilinis|linisin|laundry|labada|maglaba|kwarto|room|dishes'
        r'|hugas|maghugas|ligpit|magligpit|kusina|kitchen|banyo|bathroom|cr|closet|aparador|declutter'
        r'|walis|magwalis|vacuum|mop)\b',
        caseSensitive: false),
    StepKind.errands: RegExp(
        r'\b(?:grocery|groceries|grocery list|bibilhin|palengke|mamalengke|bili|bumili|mamili|errand|errands'
        r'|bayad|magbayad|bills|bill|bank|bangko|pickup|pick up|post office|mall|padala|remittance|gcash'
        r'|pharmacy|botika|listahan ng bibilhin)\b',
        caseSensitive: false),
    StepKind.work: RegExp(
        r'\b(?:report|reports|presentation|presentasyon|slides|deck|email|emails|proposal|spreadsheet|sheet'
        r'|budget|resume|cv|project|trabaho|work|meeting|minutes|invoice|deliverable|code|coding|design'
        r'|draft|memo|document|documents|docs|portfolio)\b',
        caseSensitive: false),
  };

  /// Ang uri ng [item] ("math homework" → study, "labada" → cleaning).
  /// Walang tumama → generic. Unang tumama ayon sa pagkakasunod sa itaas
  /// (study → workout → cleaning → errands → work: "work out" ay workout,
  /// "clean my room" ay cleaning kahit may salitang pang-trabaho).
  static StepKind of(String item) {
    for (final e in _words.entries) {
      if (e.value.hasMatch(item)) return e.key;
    }
    return StepKind.generic;
  }

  /// H4b: big_day_tomorrow → laging [prep] ("Ihanda ang damit / Review saglit /
  /// Matulog nang maaga"); ang iba → [of] ng item.
  static StepKind forTopic(String topic, String item) =>
      topic == 'big_day_tomorrow' ? StepKind.prep : of(item);
}