class StorageConstants {
  static const dbName = 'zoe.db';
  static const dbVersion = 1;

  static const tasksTable = 'tasks';
  static const remindersTable = 'reminders';
  static const completionHistoryTable = 'completion_history';
  static const reminderOccurrencesTable = 'reminder_occurrences';
  static const taskCategoriesTable = 'task_categories';
  static const taskHistoryTable = 'task_history';
  static const notesTable = 'notes';
  static const eventsTable = 'events';
  static const conversationsTable = 'ai_conversations';
  static const messagesTable = 'ai_messages';
  static const memoriesTable = 'memories';
  static const moodTable = 'zoe_mood';
  static const moodLogTable = 'mood_log';

  // RAG (v13): FTS4 na kopya ng notes at memories para sa paghahanap.
  // docid = id sa notes / memories. Pinupuno ng triggers.
  static const notesFtsTable = 'notes_fts';
  static const memoriesFtsTable = 'memories_fts';

  // R6 (v16): natututo si Zoe sa phone. Kasama sa "Burahin lahat".
  //   search_log      = bawat paghahanap sa chat + ang nangyari ("oo" / "hindi yan")
  //   learned_terms   = natutunang salita ("net" ↔ "wifi")
  //   search_feedback = "oo" / binuksan / "hindi yan" bawat item (maliit na boost)
  static const searchLogTable = 'search_log';
  static const learnedTermsTable = 'learned_terms';
  static const searchFeedbackTable = 'search_feedback';

  // P2 (v17): mga balak na kusang natandaan ni Zoe sa usapan
  // ("gusto ko puntahan yung bagong store bukas"). Kasama sa "Burahin lahat".
  static const plansTable = 'plans';

  // Z1b (v18): vector ng bawat note / memory / reminder / task (pag-unawa sa
  // kahulugan — multilingual-e5-small). Ginagawa sa phone; kasama sa
  // "Burahin lahat".
  static const embeddingsTable = 'embeddings';

  // Z3 (v19): mga sagot ni Zoe na nagustuhan ng user (👍 / "salamat") —
  // ginagamit bilang halimbawa sa prompt ni Qwen (Plus). Sa phone lang;
  // kasama sa "Burahin lahat".
  static const exampleBankTable = 'example_bank';

  // Z4 (v20): episodic memory — maikling buod ng usapan bawat araw (mood,
  // nangyari, pinag-usapan). Galing sa ai_messages; sa phone lang; kasama sa
  // "Burahin lahat" at nabubura kasabay ng chat history.
  static const episodesTable = 'episodes';

  // ZoeHope H1 (v21): mga linya ni Zoe na nakita na ng user bawat slot (para
  // hindi maulit). Ang mga linya mismo ay nasa assets/zoe_hope.db (read-only,
  // hiwalay na file). Kasama sa "Burahin lahat".
  static const hopeSeenTable = 'hope_seen';

  // ZoeHope H5e (v22): natututo si Zoe kung ano ang nakakatulong. Sa phone
  // lang, walang mensahe ng user; kasama sa "Burahin lahat".
  //   hope_stats = bawat topic × tulong: ilang beses ginamit / gumaan / hindi
  //   hope_votes = 👍 / 👎 sa mga linya ni Zoe (👎 → hindi na ipapakita)
  static const hopeStatsTable = 'hope_stats';
  static const hopeVotesTable = 'hope_votes';
}