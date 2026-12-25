import 'package:drift/drift.dart';

import 'seed/chuvash_normalizer.dart';
import 'seed/seed_data.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.drift.dart';

/// Id of the single [UserHabitState] row.
const habitRowId = 1;

/// Offline store for lessons, cards, FSRS state and habit tracking.
///
/// Pure Dart (no Flutter imports) so that it can be used from unit tests with
/// `NativeDatabase.memory()` and from `tool/build_seed_db.dart`.
@DriftDatabase(
  tables: [
    Lessons,
    LessonPlfs,
    LessonExercises,
    StudyCards,
    FsrsStates,
    ReviewLogs,
    UserHabitState,
    HumorTips,
    B1PlusItems,
    DictionaryEntries,
    AppMeta,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _ensureFts5Dictionary();
      await _ensureHabitRow();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(b1PlusItems);
        await m.createTable(dictionaryEntries);
        await _ensureFts5Dictionary();
        await _ensureHotIndexes();
      }
      if (from < 3) {
        await m.addColumn(lessonExercises, lessonExercises.sourceKey);
        await m.addColumn(studyCards, studyCards.sourceKey);
        await m.addColumn(reviewLogs, reviewLogs.prevSnapshotJson);
        await m.createTable(appMeta);
        await _ensureHotIndexes();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _ensureFts5Dictionary();
      // The bundled seed may predate the habit row; keep the invariant.
      await _ensureHabitRow();
    },
  );

  Future<void> _ensureHotIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS lesson_plfs_lesson_id '
      'ON lesson_plfs (lesson_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS lesson_exercises_lesson_order '
      'ON lesson_exercises (lesson_id, order_index)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS study_cards_lesson_id '
      'ON study_cards (lesson_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS fsrs_states_due_reps '
      'ON fsrs_states (due_utc, reps)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS review_logs_reviewed_at '
      'ON review_logs (reviewed_at_utc)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS review_logs_card_id '
      'ON review_logs (card_id)',
    );
  }

  Future<String?> getMeta(String key) async {
    final row = await (select(
      appMeta,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setMeta(String key, String value) => into(appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));

  Future<void> deleteMeta(String key) =>
      (delete(appMeta)..where((m) => m.key.equals(key))).go();

  Future<void> _ensureFts5Dictionary() => customStatement(
    'CREATE VIRTUAL TABLE IF NOT EXISTS dictionary_fts '
    'USING fts5(lemma_cv, translation_ru, example_cv)',
  );

  /// Queries the B1+ FTS5 dictionary virtual table safely.
  Future<List<Map<String, Object?>>> searchDictionaryFts(String query) async {
    final normalized = normalizeChuvash(query).trim();
    if (normalized.isEmpty) return const [];
    final tokens = RegExp(
      r'[\p{L}\p{N}]+',
      unicode: true,
    ).allMatches(normalized).map((m) => m.group(0)!).toList();
    if (tokens.isEmpty) return const [];
    final matchExpr = tokens.map((t) => '"$t"*').join(' ');
    final rows = await customSelect(
      'SELECT f.lemma_cv, f.translation_ru, f.example_cv, d.part_of_speech '
      'FROM dictionary_fts f LEFT JOIN dictionary_entries d ON d.lemma_cv=f.lemma_cv '
      'WHERE dictionary_fts MATCH ? '
      'ORDER BY CASE WHEN f.lemma_cv = ? OR f.translation_ru = ? THEN 0 '
      'ELSE 1 END, bm25(dictionary_fts, 10, 5, 0.1) LIMIT 30',
      variables: [
        Variable.withString(matchExpr),
        Variable.withString(normalized.toLowerCase()),
        Variable.withString(normalized.toLowerCase()),
      ],
    ).get();
    return [for (final r in rows) r.data];
  }

  Future<void> _ensureHabitRow() => into(userHabitState).insert(
    UserHabitStateCompanion.insert(id: const Value(habitRowId)),
    mode: InsertMode.insertOrIgnore,
  );

  /// Inserts the bundled lesson content when the database has no lessons.
  ///
  /// Normally the content arrives via the prebuilt asset
  /// `assets/db/chuvash_seed.sqlite`; this is the fallback for tests and for
  /// builds where the asset copy was skipped.
  Future<void> ensureSeeded() async {
    final count = await lessons.count().getSingle();
    if (count == 0) await insertSeedContent(this);
  }
}
