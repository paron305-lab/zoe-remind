import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/stemmer.dart';

/// Zoe's on-device database (zoe.db), stored in app-private storage.
///
/// To add a table later: add a CREATE TABLE IF NOT EXISTS to
/// _createAllTables and bump _version. Both new installs and phones
/// that already have the app will get it.
class ZoeDatabase {
  ZoeDatabase._();
  static final ZoeDatabase instance = ZoeDatabase._();

  static const _fileName = 'zoe.db';

  /// v1: settings, model_state
  /// v2: user_profile
  /// v3: tasks
  /// v4: reminders
  /// v5: tasks.category + tasks.updated_at, completion_history
  /// v6: reminder_occurrences (done / dismissed / missed bawat araw)
  /// v7: task_categories (sariling categories), tasks.missed_at, task_history
  /// v8: notes (Notes tab — typed + galing kay Zoe, pinned)
  /// v9: model_state.size_bytes / file_path / verified_at,
  ///     ai_conversations + ai_messages (Zoe Chat history), memories
  /// v10: model_state.tier / model_name, dalawang row na ang pwede
  ///      (id 1 = Zoe Lite, id 2 = Zoe Plus)
  /// v11: zoe_mood (mood ni Zoe, para pareho pa rin pagbukas ulit ng app)
  /// v12: mood_log (Level 2: bilang ng pagod / stressed… sa huling 7 araw)
  /// v13: notes_fts + memories_fts (FTS4) + triggers — para sa RAG.
  ///      Ginagawa sa onOpen ([_ensureSearchIndex]), hindi sa batch, para
  ///      kahit walang FTS4 ang isang phone ay bumubukas pa rin ang app.
  ///      B6: "unicode61" tokenizer kapag kaya ng phone (Niño = nino);
  ///      kusang inililipat ang lumang "simple" index — walang version bump.
  /// v14: memories.kind + memories.value (Level 3 Companion memory).
  /// v15: notes.search_stems + memories.search_stems (R1 Stemmer) — mga ugat
  ///      ng salita ("Binili" → bili), kasama sa FTS4. Pinupuno sa onOpen
  ///      ([_ensureSearchStems]); walang nawawalang data.
  /// v16: R6 learning — search_log, learned_terms, search_feedback (bagong
  ///      tables) + memories.use_count / last_used_at (lakas ng memory).
  /// v17: P2 plans — mga balak na kusang natandaan sa usapan (bagong table;
  ///      galing sa _createAllTables, walang column change).
  /// v18: Z1b embeddings — vector ng bawat note / memory / reminder / task
  ///      (bagong table; walang column change). Pinupuno sa background ng
  ///      EmbedIndexer kapag may e5-small.
  /// v19: Z3 example_bank — mga nagustuhang sagot ni Zoe (👍 / "salamat")
  ///      para sa halimbawa sa prompt ni Qwen (bagong table; walang column
  ///      change).
  /// v20: Z4 episodes — buod ng usapan bawat araw (episodic memory). Bagong
  ///      table lang, hiwalay sa memories para hindi lumabas sa memory search,
  ///      Memory Recall at Context Pack m1/m2 (walang column change).
  /// v21: ZoeHope H1 hope_seen — mga linyang nakita na ng user bawat slot
  ///      (para hindi maulit). Bagong table lang (walang column change).
  ///      Ang mga linya mismo ay nasa hiwalay na zoe_hope.db (read-only).
  /// v22: ZoeHope H5e hope_stats (ano ang nakakatulong bawat topic) +
  ///      hope_votes (👍 / 👎 sa mga linya ni Zoe). Mga bagong table lang
  ///      (walang column change), kaya walang gagalawin sa lumang data.
  static const _version = 22;

  Future<Database>? _opening;

  /// true = gumagana ang FTS4 search index sa phone na ito.
  /// false = LIKE search ang gagamitin (SearchRepository).
  bool searchReady = false;

  /// Huling error sa paggawa ng search index (para sa Developer screen).
  String? searchError;

  /// Tokenizer ng search index: 'unicode61' (ñ = n) o 'simple'. null = wala.
  String? searchTokenizer;

  /// Opens the database once and reuses it.
  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: _version,
      // Bawat bukas: kapag may binura, pinapatungan ng zero ang lumang
      // laman sa file — hindi na mababasa kahit buksan ang zoe.db.
      onConfigure: (db) async {
        try {
          await db.rawQuery('PRAGMA secure_delete = ON');
        } catch (e) {
          debugPrint('secure_delete not available: $e');
        }
      },
      onCreate: (db, version) async {
        await _createAllTables(db);
        await seedTaskCategories(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createAllTables(db);
        await _migrate(db, oldVersion);
      },
      // Tuwing bubuksan: siguraduhing kumpleto ang search_stems (R1) at
      // nandiyan at tugma ang search index.
      onOpen: (db) async {
        await _ensureSearchStems(db);
        searchReady = await _ensureSearchIndex(db);
      },
    );
  }

  // ───────────────────────── Search index (FTS4, v13) ─────────────────────────

  static const _searchSpecs = [
    _FtsSpec(
      table: StorageConstants.notesTable,
      fts: StorageConstants.notesFtsTable,
      columns: ['title', 'content', 'search_stems'],
    ),
    _FtsSpec(
      table: StorageConstants.memoriesTable,
      fts: StorageConstants.memoriesFtsTable,
      columns: ['content', 'search_stems'],
    ),
  ];

  // ───────────────────────── search_stems (R1, v15) ─────────────────────────

  /// Settings key: aling bersyon ng Stemmer ang gumawa ng search_stems.
  static const stemsVersionKey = 'search_stems_version';

  /// Pinupunan ang search_stems ng notes / memories na wala pa (lumang data
  /// pagkatapos ng update sa v15). Kapag iba ang [Stemmer.version] (nagbago
  /// ang patakaran) o [force] (Developer › Rebuild) → ginagawa ulit LAHAT.
  ///
  /// Ang note / memory mismo ay hindi ginagalaw — search_stems lang.
  /// Hindi nagt-throw: kapag pumalya, gumagana pa rin ang search (salita lang,
  /// walang ugat) at susubukan ulit sa susunod na bukas.
  static Future<void> _ensureSearchStems(Database db, {bool force = false}) async {
    try {
      final stored = await db.query('settings',
          columns: ['value'], where: 'key = ?', whereArgs: [stemsVersionKey], limit: 1);
      final all = force || stored.isEmpty || stored.first['value'] != '${Stemmer.version}';
      final where = all ? null : 'search_stems IS NULL';

      final notes = await db.query(StorageConstants.notesTable,
          columns: ['id', 'title', 'content'], where: where);
      final memories = await db.query(StorageConstants.memoriesTable,
          columns: ['id', 'content'], where: where);

      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final r in notes) {
          batch.update(
            StorageConstants.notesTable,
            {
              'search_stems': QueryTerms.searchStems(
                  (r['title'] as String?) ?? '', (r['content'] as String?) ?? ''),
            },
            where: 'id = ?',
            whereArgs: [r['id']],
          );
        }
        for (final r in memories) {
          batch.update(
            StorageConstants.memoriesTable,
            {'search_stems': QueryTerms.searchStems('', (r['content'] as String?) ?? '')},
            where: 'id = ?',
            whereArgs: [r['id']],
          );
        }
        batch.insert(
          'settings',
          {
            'key': stemsVersionKey,
            'value': '${Stemmer.version}',
            'updated_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await batch.commit(noResult: true);
      });
    } catch (e) {
      debugPrint('search_stems backfill failed: $e');
    }
  }

  /// Gumagawa ng FTS4 tables + triggers kung wala pa, at nire-rebuild kapag
  /// hindi tugma ang bilang ng rows (hal. unang bukas pagkatapos ng update).
  ///
  /// FTS4 (hindi FTS5): kasama ito sa built-in SQLite ng Android.
  /// Tokenizer (B6): "unicode61" + remove_diacritics kapag kaya ng phone
  /// ("Niño" = "nino", "CAFÉ" = "cafe"); kung hindi, ang default na "simple".
  /// Kapag iba ang tokenizer ng lumang index (hal. "simple" mula B1), binubura
  /// ito at ginagawa ulit mula sa notes / memories — walang nawawalang data.
  ///
  /// Hindi nagt-throw: kapag pumalya (walang FTS4), false lang → LIKE search.
  static Future<bool> _ensureSearchIndex(Database db) async {
    try {
      final tokenizer = await _pickTokenizer(db);
      for (final spec in _searchSpecs) {
        final sql = await _tableSql(db, spec.fts);
        var fresh = sql == null;
        if (sql != null && (tokenizerOf(sql) != tokenizer || !hasColumns(sql, spec.columns))) {
          // Lumang tokenizer o kulang na column (hal. walang search_stems bago
          // ang v15) → gawin ulit (triggers muna, saka ang table).
          for (final drop in spec.dropTriggerSql) {
            await db.execute(drop);
          }
          await db.execute('DROP TABLE IF EXISTS ${spec.fts}');
          fresh = true;
        }
        if (fresh) await db.execute(spec.createSql(tokenizer));
        for (final trigger in spec.triggerSql) {
          await db.execute(trigger);
        }
        if (fresh || await _count(db, spec.table) != await _count(db, spec.fts)) {
          await _rebuild(db, spec);
        }
      }
      instance.searchError = null;
      instance.searchTokenizer = tokenizer;
      return true;
    } catch (e) {
      debugPrint('Search index (FTS4) not available: $e');
      instance.searchError = '$e';
      instance.searchTokenizer = null;
      return false;
    }
  }

  /// Ang tokenizer clause para sa unicode61 (walang tuldik).
  static const unicodeTokenizerSql = 'tokenize=unicode61 "remove_diacritics=1"';

  /// Kaya ba ng SQLite ng phone ang unicode61? Sinusubukan sa temp table.
  /// 'unicode61' o 'simple'.
  static Future<String> _pickTokenizer(Database db) async {
    const probe = 'temp.zoe_tokenizer_probe';
    try {
      await db.execute('CREATE VIRTUAL TABLE IF NOT EXISTS $probe USING fts4(x, $unicodeTokenizerSql)');
      await db.execute('DROP TABLE IF EXISTS $probe');
      return 'unicode61';
    } catch (e) {
      debugPrint('unicode61 tokenizer not available, using simple: $e');
      try {
        await db.execute('DROP TABLE IF EXISTS $probe');
      } catch (_) {}
      return 'simple';
    }
  }

  /// 'unicode61' o 'simple', mula sa CREATE VIRTUAL TABLE na SQL.
  static String tokenizerOf(String createSql) =>
      createSql.toLowerCase().contains('unicode61') ? 'unicode61' : 'simple';

  /// Nasa CREATE VIRTUAL TABLE na SQL ba ang lahat ng [columns]?
  /// "fts4(title, content)" + [title, content, search_stems] → false.
  static bool hasColumns(String createSql, List<String> columns) {
    final open = createSql.indexOf('(');
    final close = createSql.lastIndexOf(')');
    if (open < 0 || close <= open) return false;
    final names = createSql
        .substring(open + 1, close)
        .split(',')
        .map((c) => c.trim().split(RegExp(r'\s+')).first.toLowerCase())
        .toSet();
    return columns.every(names.contains);
  }

  /// Ang CREATE SQL ng table (mula sa sqlite_master), o null kung wala.
  static Future<String?> _tableSql(Database db, String name) async {
    final rows = await db.rawQuery(
        "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = ? LIMIT 1", [name]);
    if (rows.isEmpty) return null;
    return (rows.first['sql'] as String?) ?? '';
  }

  /// Burahin at punuin ulit ang FTS table mula sa totoong table.
  static Future<void> _rebuild(Database db, _FtsSpec spec) async {
    final cols = spec.columns.join(', ');
    await db.transaction((txn) async {
      await txn.execute('DELETE FROM ${spec.fts}');
      await txn.execute(
          'INSERT INTO ${spec.fts} (docid, $cols) SELECT id, $cols FROM ${spec.table}');
    });
  }

  static Future<bool> _tableExists(Database db, String name) async {
    final rows = await db.rawQuery(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ? LIMIT 1", [name]);
    return rows.isNotEmpty;
  }

  static Future<int> _count(Database db, String table) async {
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM $table');
    return (rows.first['n'] as int?) ?? 0;
  }

  /// Para sa Developer screen: gumagana ba, at tugma ba ang bilang.
  Future<SearchIndexStatus> searchIndexStatus() async {
    final db = await database;
    final version = await db.rawQuery('SELECT sqlite_version() AS v');
    final counts = <String, (int, int?)>{};
    for (final spec in _searchSpecs) {
      final rows = await _count(db, spec.table);
      int? indexed;
      if (await _tableExists(db, spec.fts)) indexed = await _count(db, spec.fts);
      counts[spec.table] = (rows, indexed);
    }
    return SearchIndexStatus(
      ready: searchReady,
      sqliteVersion: '${version.first['v']}',
      counts: counts,
      error: searchError,
      tokenizer: searchTokenizer,
    );
  }

  /// Developer › "Rebuild": gawin ulit ang search_stems at ang index
  /// (o subukan ulit kung pumalya).
  Future<SearchIndexStatus> rebuildSearchIndex() async {
    final db = await database;
    await _ensureSearchStems(db, force: true);
    searchReady = await _ensureSearchIndex(db);
    if (searchReady) {
      for (final spec in _searchSpecs) {
        await _rebuild(db, spec);
      }
    }
    return searchIndexStatus();
  }

  /// Column changes for phones that already have an older zoe.db.
  /// (CREATE TABLE IF NOT EXISTS can't add columns to an existing table.)
  static Future<void> _migrate(Database db, int oldVersion) async {
    if (oldVersion < 5) {
      await _addColumnIfMissing(
          db, StorageConstants.tasksTable, 'category', "TEXT NOT NULL DEFAULT 'other'");
      await _addColumnIfMissing(db, StorageConstants.tasksTable, 'updated_at', 'TEXT');
    }
    if (oldVersion < 6) {
      await _backfillOccurrences(db);
    }
    if (oldVersion < 7) {
      await _addColumnIfMissing(db, StorageConstants.tasksTable, 'missed_at', 'TEXT');
      await seedTaskCategories(db);
      // Ang mga lumang na-miss na task ay mare-record ng
      // TaskRepository.recordMissed() pagbukas ng Tasks screen.
    }
    if (oldVersion < 9) {
      // Para sa Settings › Zoe's Brain (at sa model downloader later).
      await _addColumnIfMissing(db, 'model_state', 'size_bytes', 'INTEGER');
      await _addColumnIfMissing(db, 'model_state', 'file_path', 'TEXT');
      await _addColumnIfMissing(db, 'model_state', 'verified_at', 'TEXT');
    }
    if (oldVersion < 10) {
      await _rebuildModelState(db);
    }
    if (oldVersion < 14) {
      // Level 3: anong klaseng memory (nickname, style, stress_help, win,
      // routine, general) + ang value nito ("AC", "diretso", "listen").
      // Ang lumang memories ay 'general' lahat.
      await _addColumnIfMissing(
          db, StorageConstants.memoriesTable, 'kind', "TEXT NOT NULL DEFAULT 'general'");
      await _addColumnIfMissing(db, StorageConstants.memoriesTable, 'value', 'TEXT');
    }
    if (oldVersion < 15) {
      // R1: mga ugat ng salita para sa search. NULL = hindi pa nagagawa →
      // pinupunan sa onOpen (_ensureSearchStems), saka ginagawa ulit ang FTS.
      await _addColumnIfMissing(db, StorageConstants.notesTable, 'search_stems', 'TEXT');
      await _addColumnIfMissing(db, StorageConstants.memoriesTable, 'search_stems', 'TEXT');
    }
    if (oldVersion < 16) {
      // R6: ilang beses nagamit ang memory (sagot sa search, Memory Recall,
      // "oo"). Ang bagong tables (search_log…) ay galing sa _createAllTables.
      await _addColumnIfMissing(
          db, StorageConstants.memoriesTable, 'use_count', 'INTEGER NOT NULL DEFAULT 0');
      await _addColumnIfMissing(db, StorageConstants.memoriesTable, 'last_used_at', 'TEXT');
    }
    // v13: walang column change. Ang notes_fts / memories_fts ay ginagawa
    // at pinupuno sa onOpen (_ensureSearchIndex) — kasama ang lumang notes.
  }

  /// model_state: isang row kada model. id 1 = Zoe Lite, id 2 = Zoe Plus.
  static String _modelStateSql(String table) => '''
      CREATE TABLE IF NOT EXISTS $table (
        id INTEGER PRIMARY KEY CHECK (id IN (1, 2)),
        tier TEXT NOT NULL DEFAULT 'lite',
        model_name TEXT,
        status TEXT NOT NULL,
        model_version TEXT,
        size_bytes INTEGER,
        file_path TEXT,
        verified_at TEXT,
        updated_at TEXT NOT NULL
      )
    ''';

  /// v10: ang lumang model_state ay may CHECK (id = 1), kaya hindi
  /// makakapasok ang row ng Zoe Plus. Hindi natatanggal ang CHECK sa
  /// SQLite, kaya: gawa ng bagong table → kopya → palit.
  /// Ang dating row (id 1) ay nagiging Zoe Lite. Ang 0.8B lang ang
  /// model bago ang v10, kaya iyon ang model_name kapag may file na.
  static Future<void> _rebuildModelState(Database db) async {
    await db.execute('DROP TABLE IF EXISTS model_state_new');
    await db.execute(_modelStateSql('model_state_new'));
    await db.execute('''
      INSERT INTO model_state_new
        (id, tier, model_name, status, model_version,
         size_bytes, file_path, verified_at, updated_at)
      SELECT 1, 'lite',
             CASE WHEN file_path IS NOT NULL THEN 'Qwen3.5-0.8B-Q4_K_M' END,
             status, model_version,
             size_bytes, file_path, verified_at, updated_at
      FROM model_state
      WHERE id = 1
    ''');
    await db.execute('DROP TABLE model_state');
    await db.execute('ALTER TABLE model_state_new RENAME TO model_state');
  }

  /// Ang 7 dating categories. Tinatawag sa bagong install, pag-upgrade sa v7,
  /// at pagkatapos ng "Burahin lahat" (WipeRepository). Kapag dinelete ng user
  /// ang isa, hindi na ito babalik — maliban kung burahin lahat.
  /// Pareho ang key sa dati, kaya walang task na kailangang baguhin.
  static Future<void> seedTaskCategories(DatabaseExecutor db) async {
    const seed = [
      ('study', 'Study', 0xFF3FBE93),
      ('thesis', 'Thesis', 0xFFF0768E),
      ('work', 'Work', 0xFF4FADE0),
      ('errand', 'Errand', 0xFF6E5BD6),
      ('habit', 'Habit', 0xFFF0AA45),
      ('personal', 'Personal', 0xFFC98BDB),
      ('other', 'Other', 0xFF8A8999),
    ];
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (var i = 0; i < seed.length; i++) {
      final (key, label, color) = seed[i];
      batch.rawInsert(
        'INSERT OR IGNORE INTO ${StorageConstants.taskCategoriesTable} '
        '(key, label, color, sort_order, created_at) VALUES (?, ?, ?, ?, ?)',
        [key, label, color, i, now],
      );
    }
    await batch.commit(noResult: true);
  }

  /// v6: ilipat sa reminder_occurrences ang mga dating record.
  /// - Done: galing sa completion_history (araw = petsa ng completed_at).
  /// - Dismissed: galing sa reminders.last_done_date (huling dismiss lang ang alam).
  /// Hindi na mababawi ang lumang Missed — walang na-save noon.
  static Future<void> _backfillOccurrences(Database db) async {
    const occ = StorageConstants.reminderOccurrencesTable;
    const history = StorageConstants.completionHistoryTable;
    const reminders = StorageConstants.remindersTable;

    await db.execute('''
      INSERT OR IGNORE INTO $occ (reminder_id, title, day, time, status, recorded_at)
      SELECT h.item_id, h.title, substr(h.completed_at, 1, 10),
             COALESCE(r.time, '00:00'), 'done', h.completed_at
      FROM $history h
      LEFT JOIN $reminders r ON r.id = h.item_id
      WHERE h.item_type = 'reminder'
    ''');

    await db.execute('''
      INSERT OR IGNORE INTO $occ (reminder_id, title, day, time, status, recorded_at)
      SELECT id, title, last_done_date, time, 'dismissed', updated_at
      FROM $reminders
      WHERE status = 'dismissed' AND last_done_date IS NOT NULL
    ''');
  }

  static Future<void> _addColumnIfMissing(
      Database db, String table, String column, String definition) async {
    final cols = await db.rawQuery('PRAGMA table_info($table)');
    final exists = cols.any((c) => c['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  /// Every table uses IF NOT EXISTS, so this is safe to run on
  /// a fresh install and on any older database.
  static Future<void> _createAllTables(Database db) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Bagong install: v10 schema agad. Lumang install: hindi ito
    // gagalaw (IF NOT EXISTS); _rebuildModelState ang mag-a-update.
    batch.execute(_modelStateSql('model_state'));

    batch.execute('''
      CREATE TABLE IF NOT EXISTS user_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        policy_version TEXT NOT NULL,
        policy_accepted_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Columns follow the architecture doc's tasks table.
    // date 'yyyy-MM-dd' and time 'HH:mm' are optional (no date = "Someday").
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.tasksTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        date TEXT,
        time TEXT,
        priority TEXT,
        category TEXT NOT NULL DEFAULT 'other',
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT,
        updated_at TEXT,
        completed_at TEXT,
        missed_at TEXT
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_date '
      'ON ${StorageConstants.tasksTable} (date)',
    );

    // Append-only log of finished items, for "Ano natapos ko last week?".
    // item_type is 'task' for now; reminders can log here later.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.completionHistoryTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_type TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_history_completed_at '
      'ON ${StorageConstants.completionHistoryTable} (completed_at)',
    );

    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.remindersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        repeat TEXT NOT NULL DEFAULT 'none',
        status TEXT NOT NULL DEFAULT 'pending',
        last_done_date TEXT,
        notification_state TEXT NOT NULL DEFAULT 'not_scheduled',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        completed_at TEXT
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_reminders_date '
      'ON ${StorageConstants.remindersTable} (date)',
    );

    // Isang row bawat araw ng bawat reminder: done / dismissed / missed.
    // Hindi nabubura kapag na-delete ang reminder — history ito.
    // title at time = snapshot noong araw na iyon (kahit ma-edit pa later).
    // Para sa Memory Engine: "Ano mga na-miss ko last week?"
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.reminderOccurrencesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reminder_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        day TEXT NOT NULL,
        time TEXT NOT NULL,
        status TEXT NOT NULL,
        recorded_at TEXT NOT NULL,
        UNIQUE (reminder_id, day)
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_occurrences_day '
      'ON ${StorageConstants.reminderOccurrencesTable} (day)',
    );

    // Sariling categories ng user. key = naka-save sa tasks.category.
    // color = ARGB int (hal. 0xFF3FBE93).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.taskCategoriesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        label TEXT NOT NULL,
        color INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // History ng tasks na hindi nabubura kahit ma-delete ang task.
    // Sa ngayon: 'missed' rows. (Done = nasa completion_history.)
    // title/day/time = snapshot noong na-miss.
    // Para sa Memory Engine: "Ano mga na-miss ko last week?"
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.taskHistoryTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        day TEXT NOT NULL,
        time TEXT,
        status TEXT NOT NULL,
        recorded_at TEXT NOT NULL,
        UNIQUE (task_id, day, status)
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_task_history_day '
      'ON ${StorageConstants.taskHistoryTable} (day)',
    );

    // Notes tab. source = 'typed' (Notes UI) o 'zoe' (sine-save ni Zoe sa chat).
    // pinned = 0/1. Walang FK sa iba — free text, searchable ng Memory Engine.
    // Bagong table lang (walang column change), kaya sapat na ang
    // IF NOT EXISTS para sa v7 → v8.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.notesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL DEFAULT '',
        source TEXT NOT NULL DEFAULT 'typed',
        pinned INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        search_stems TEXT
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_notes_updated_at '
      'ON ${StorageConstants.notesTable} (updated_at)',
    );

    // Zoe Chat history. Isang conversation = isang chat session.
    // role = 'user' / 'zoe'. Nabubura sa Settings › Privacy & Memory.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.conversationsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.messagesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        conversation_id INTEGER NOT NULL,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_messages_conversation '
      'ON ${StorageConstants.messagesTable} (conversation_id, created_at)',
    );

    // Long-term memory ni Zoe (hal. "Mas gusto ko ng morning reminders").
    // source = 'chat' (natutunan sa usapan) o 'user' (sinabi mismo).
    // importance 1–5. Hindi nagsasave dito kapag OFF ang long-term memory.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.memoriesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        source TEXT NOT NULL DEFAULT 'chat',
        importance INTEGER NOT NULL DEFAULT 3,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        kind TEXT NOT NULL DEFAULT 'general',
        value TEXT,
        search_stems TEXT,
        use_count INTEGER NOT NULL DEFAULT 0,
        last_used_at TEXT
      )
    ''');

    // Mood ni Zoe (Personality plan, P2b). Isang row lang (id 1).
    // Bagong table lang, kaya sapat na ang IF NOT EXISTS para sa v10 → v11.
    // celebrated = "all_done,streak:7" (comma-separated), para sa
    //   isang-beses-lang-kada-araw na celebration.
    // seen_day / seen_missed / seen_overdue = ilang na-miss / overdue na ang
    //   "nakita" ni Zoe ngayong araw (para hindi paulit-ulit mag-react).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.moodTable} (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        state TEXT NOT NULL,
        intensity INTEGER NOT NULL DEFAULT 0,
        since TEXT NOT NULL,
        reason TEXT NOT NULL DEFAULT '',
        celebrated TEXT NOT NULL DEFAULT '',
        celebrated_on TEXT NOT NULL DEFAULT '',
        seen_day TEXT NOT NULL DEFAULT '',
        seen_missed INTEGER NOT NULL DEFAULT 0,
        seen_overdue INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    // Mood log (Companion Level 2). Isang row kada (araw, tone):
    // ilang beses pagod / stressed / masaya… ang user sa araw na iyon.
    // BILANG LANG — walang mensahe ng user. Kusang binubura ang mas luma
    // sa 7 araw (MoodLog). Bagong table lang → sapat ang IF NOT EXISTS (v11 → v12).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.moodLogTable} (
        day TEXT NOT NULL,
        tone TEXT NOT NULL,
        count INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (day, tone)
      )
    ''');

    // R6 (v16): bawat paghahanap sa chat. question = tanong ng user (malinis),
    // search_query = ang talagang hinanap, top_key = unang sagot ('note#5'),
    // outcome = none / shown / confirmed / rejected / opened,
    // doc_key = item na sinabihan ng "oo" / "hindi yan" / binuksan.
    // Hanggang 500 rows / 60 araw (SearchLogRepository). Sa phone lang.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.searchLogTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question TEXT NOT NULL,
        search_query TEXT NOT NULL,
        hit_count INTEGER NOT NULL DEFAULT 0,
        top_key TEXT,
        sure INTEGER NOT NULL DEFAULT 0,
        outcome TEXT NOT NULL DEFAULT 'shown',
        doc_key TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_search_log_created '
      'ON ${StorageConstants.searchLogTable}(created_at)',
    );

    // R6: natutunang salita. Isang row kada pares (term < alt, walang tuldik).
    // Ginagamit lang kapag count ≥ 2 (RagLearning.minCount).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.learnedTermsTable} (
        term TEXT NOT NULL,
        alt TEXT NOT NULL,
        count INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (term, alt)
      )
    ''');

    // R6: feedback bawat item ('note#5'): good = "oo" / binuksan,
    // bad = "hindi yan". Maliit na boost lang sa Retriever.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.searchFeedbackTable} (
        doc_key TEXT PRIMARY KEY,
        good INTEGER NOT NULL DEFAULT 0,
        bad INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    // P2 (v17): mga balak na kusang natandaan sa usapan ("gusto ko puntahan
    // yung bagong store bukas"). text = ang balak lang (hindi ang buong mensahe).
    // status = pending / snoozed / nudged / done / dismissed / converted.
    // nudged_at = huling paalala sa chat (P3). Hanggang 100 rows; nabubura
    // 7 araw pagkatapos ng due (PlanRepository). Sa phone lang.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.plansTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        due_date TEXT NOT NULL,
        due_time TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        nudged_at TEXT
      )
    ''');
    batch.execute(
      'CREATE INDEX IF NOT EXISTS idx_plans_due '
      'ON ${StorageConstants.plansTable}(status, due_date)',
    );

    // Z1b (v18): vector ng bawat item para sa pag-unawa sa kahulugan.
    // kind = note / memory / reminder / task · item_id = id sa table nito.
    // model = hal. 'me5-small-q8' (nagpalit ng model → ginagawa ulit).
    // vec = Float32 (little-endian) · text_hash = para malaman kung nabago.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.embeddingsTable} (
        kind TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        model TEXT NOT NULL,
        dims INTEGER NOT NULL,
        vec BLOB NOT NULL,
        text_hash TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (kind, item_id)
      )
    ''');

    // Z3 (v19): example bank. user_text = mensahe ng user · reply = sagot ni
    // Zoe na nagustuhan · facts = Context Pack noon (pack.toPrompt()) ·
    // lang = en / tl / taglish · source = like / implicit · score = lakas
    // (👍 +1, "salamat" +0.3, 👎 −1 → bura kapag ≤ 0) · vec = e5 ng
    // user_text ("query: ") · model = embedding model ng vec.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.exampleBankTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_text TEXT NOT NULL,
        reply TEXT NOT NULL,
        facts TEXT NOT NULL DEFAULT '',
        lang TEXT NOT NULL DEFAULT 'taglish',
        source TEXT NOT NULL DEFAULT 'like',
        score REAL NOT NULL DEFAULT 1,
        vec BLOB,
        model TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Z4 (v20): episodic memory — isang buod bawat araw (scope 'day'; ang
    // 'week' ay para sa roll-up sa Z4d). day = 'yyyy-MM-dd' (unang araw ng
    // linggo kapag week) · summary = buod (English, para kay Qwen; '' =
    // walang masabi, hindi na inuulit) · moods = 'tired:3|happy:1' ·
    // events = 'exam+,fight' (+ = paparating pa) · topics = 'math|mama' ·
    // msg_count = ilang mensahe ng user ang binasa (nagbago → gagawin ulit) ·
    // source = code / qwen · checked_in = naitanong na ang "kumusta" (Z4b) ·
    // vec / model = e5 ng summary (Z4b).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.episodesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day TEXT NOT NULL,
        scope TEXT NOT NULL DEFAULT 'day',
        summary TEXT NOT NULL DEFAULT '',
        moods TEXT NOT NULL DEFAULT '',
        events TEXT NOT NULL DEFAULT '',
        topics TEXT NOT NULL DEFAULT '',
        msg_count INTEGER NOT NULL DEFAULT 0,
        source TEXT NOT NULL DEFAULT 'code',
        importance INTEGER NOT NULL DEFAULT 2,
        checked_in INTEGER NOT NULL DEFAULT 0,
        vec BLOB,
        model TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE (scope, day)
      )
    ''');

    // ZoeHope H1 (v21): mga linyang nakita na (no-repeat). slot_key =
    // 'section/slot/lang' (hal. 'topic/overwhelmed.ack/tagalog') · uid = stable
    // id ng linya sa zoe_hope.db · hanggang 30 bawat slot (HopeSeenRepository).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.hopeSeenTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        slot_key TEXT NOT NULL,
        uid TEXT NOT NULL,
        seen_at TEXT NOT NULL,
        UNIQUE (slot_key, uid)
      )
    ''');
    batch.execute(
        'CREATE INDEX IF NOT EXISTS hope_seen_slot ON ${StorageConstants.hopeSeenTable} (slot_key, seen_at)');

    // ZoeHope H5e (v22): bilang bawat topic × tulong ('listen' / 'advice' /
    // 'lighten'). Walang mensahe ng user (HopeStatsRepository).
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.hopeStatsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        topic TEXT NOT NULL,
        help TEXT NOT NULL,
        tries INTEGER NOT NULL DEFAULT 0,
        helped INTEGER NOT NULL DEFAULT 0,
        hurt INTEGER NOT NULL DEFAULT 0,
        last_at TEXT NOT NULL,
        UNIQUE (topic, help)
      )
    ''');

    // ZoeHope H5e (v22): 👍 (1) / 👎 (−1) sa linya ng zoe_hope.db
    // (HopeVotesRepository). text = ang linya ni Zoe, hindi ang sinabi ng user.
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${StorageConstants.hopeVotesTable} (
        uid TEXT PRIMARY KEY,
        slot_key TEXT NOT NULL,
        text TEXT NOT NULL,
        vote INTEGER NOT NULL,
        voted_at TEXT NOT NULL
      )
    ''');

    await batch.commit(noResult: true);
  }
}

/// Isang FTS4 mirror: [fts] ay kopya ng [columns] ng [table], docid = id.
class _FtsSpec {
  const _FtsSpec({required this.table, required this.fts, required this.columns});

  final String table;
  final String fts;
  final List<String> columns;

  /// CREATE VIRTUAL TABLE na may [tokenizer] ('unicode61' o 'simple').
  String createSql(String tokenizer) {
    final cols = columns.join(', ');
    final tok = tokenizer == 'unicode61' ? ', ${ZoeDatabase.unicodeTokenizerSql}' : '';
    return 'CREATE VIRTUAL TABLE IF NOT EXISTS $fts USING fts4($cols$tok)';
  }

  /// Para sa paggawa ulit ng index (ibang tokenizer).
  List<String> get dropTriggerSql => [
        'DROP TRIGGER IF EXISTS ${fts}_ai',
        'DROP TRIGGER IF EXISTS ${fts}_au',
        'DROP TRIGGER IF EXISTS ${fts}_ad',
      ];

  /// Insert / update / delete sa [table] → sabay sa [fts].
  /// Update: binubura at ini-insert ulit (gumagana kahit nawawala ang row sa
  /// index). "UPDATE OF" — ang pin / importance lang ay hindi gumagalaw sa index.
  List<String> get triggerSql {
    final cols = columns.join(', ');
    final newCols = columns.map((c) => 'new.$c').join(', ');
    return [
      'CREATE TRIGGER IF NOT EXISTS ${fts}_ai AFTER INSERT ON $table BEGIN '
          'INSERT INTO $fts (docid, $cols) VALUES (new.id, $newCols); END',
      'CREATE TRIGGER IF NOT EXISTS ${fts}_au AFTER UPDATE OF $cols ON $table BEGIN '
          'DELETE FROM $fts WHERE docid = old.id; '
          'INSERT INTO $fts (docid, $cols) VALUES (new.id, $newCols); END',
      'CREATE TRIGGER IF NOT EXISTS ${fts}_ad AFTER DELETE ON $table BEGIN '
          'DELETE FROM $fts WHERE docid = old.id; END',
    ];
  }
}

/// Estado ng search index (Developer screen).
class SearchIndexStatus {
  const SearchIndexStatus({
    required this.ready,
    required this.sqliteVersion,
    required this.counts,
    this.error,
    this.tokenizer,
  });

  /// true = FTS4 ang ginagamit; false = LIKE.
  final bool ready;
  final String sqliteVersion;

  /// table → (bilang ng rows, bilang sa index o null kung walang index).
  final Map<String, (int, int?)> counts;
  final String? error;

  /// 'unicode61' (ñ = n) o 'simple'. null = walang FTS4.
  final String? tokenizer;

  /// Tugma lahat ng bilang.
  bool get inSync => counts.values.every((c) => c.$2 == c.$1);
}