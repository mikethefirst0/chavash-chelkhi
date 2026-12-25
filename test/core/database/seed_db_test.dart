import 'dart:convert';
import 'dart:io';

import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/database/seed/chuv_md_parser.dart';
import 'package:chuvash_chelkhe/core/database/seed/chuvash_normalizer.dart';
import 'package:chuvash_chelkhe/core/database/seed/seed_sync.dart';
import 'package:chuvash_chelkhe/features/lessons/data/lesson_repository.dart'
    hide kModuleCheckpointIdBase;
import 'package:chuvash_chelkhe/features/review/data/review_repository.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('chuvash_normalizer', () {
    test(
      'normalizes Latin lookalikes and decomposed diacritics to Cyrillic',
      () {
        expect(normalizeChuvash('ă ĕ ÿ ç Ă Ĕ Ÿ Ç'), 'ӑ ӗ ӳ ҫ Ӑ Ӗ Ӳ Ҫ');
        expect(normalizeChuvash('a\u0306 e\u0306 у\u0308 c\u0327'), 'ӑ ӗ ӳ ҫ');
        expect(normalizeChuvash('ӱ Ӱ'), 'ӳ Ӳ');
        expect(hasForbiddenChuvashLookalikes('Ку кӗнеке.'), isFalse);
        expect(hasForbiddenChuvashLookalikes('Ку кĕнеке.'), isTrue);
      },
    );

    test('cleanMarkdownText strips footnotes, code ticks, and escapes', () {
      expect(cleanMarkdownText('**Ку** `кĕнеке`[^1_1]\\'), 'Ку кӗнеке');
    });
  });

  group('Chuv.md parser', () {
    test(
      'parses all 35 lessons and 7 module checkpoints deterministically',
      () {
        final md = File('docs/Chuv.md').readAsStringSync(encoding: utf8);
        final first = parseChuvMd(md);
        final second = parseChuvMd(md);

        expect(first.lessons, hasLength(42));
        expect(second.lessons, hasLength(42));
        for (var i = 0; i < 42; i++) {
          expect(first.lessons[i].id, second.lessons[i].id);
          expect(first.lessons[i].title, second.lessons[i].title);
          expect(first.lessons[i].plfs.length, second.lessons[i].plfs.length);
          expect(
            first.lessons[i].exercises.length,
            second.lessons[i].exercises.length,
          );
          expect(first.lessons[i].cards.length, second.lessons[i].cards.length);
        }

        final checkpoints = first.lessons
            .where((l) => l.id > kModuleCheckpointIdBase)
            .toList();
        expect(checkpoints, hasLength(7));
        for (final cp in checkpoints) {
          final onlyNewCount = cp.exercises
              .where((e) => e.type == ExerciseType.onlyNew)
              .length;
          expect(onlyNewCount, greaterThanOrEqualTo(12));
          expect(cp.plfs, isNotEmpty);
          expect(cp.nuances.length, greaterThanOrEqualTo(2));
          expect(cp.cards, isNotEmpty);
          expect(cp.grammarLinesCv.length, greaterThanOrEqualTo(5));
        }

        // Verify previously skipped tables and blockquotes are now captured.
        final l10 = first.lessons.firstWhere((l) => l.id == 10);
        expect(l10.plfs.any((p) => p.exampleCv == 'Ҫыр-ха.'), isTrue);

        final l15 = first.lessons.firstWhere((l) => l.id == 15);
        expect(l15.plfs.any((p) => p.exampleCv.contains('ӑнланатӑп')), isTrue);

        final l29 = first.lessons.firstWhere((l) => l.id == 29);
        expect(l29.exercises.any((e) => e.answerCv == 'ҫиетӗп'), isTrue);

        final l31 = first.lessons.firstWhere((l) => l.id == 31);
        expect(l31.plfs.any((p) => p.formulaCv == 'ҫирӗм'), isTrue);
        expect(l31.plfs.any((p) => p.exampleCv == 'ултӑ кӗнеке'), isTrue);

        final l35 = first.lessons.firstWhere((l) => l.id == 35);
        expect(
          l35.plfs.any((p) => p.exampleCv == 'Вулавӑша мӗнле ҫитмелле?'),
          isTrue,
        );

        final cp2 = first.lessons.firstWhere((l) => l.id == 102);
        expect(cp2.grammarLinesCv, hasLength(5));
      },
    );

    test('returns empty lessons list for empty or non-lesson markdown', () {
      expect(parseChuvMd('').lessons, isEmpty);
      expect(
        parseChuvMd('# Заголовок\n\nПросто текст без уроков.\n').lessons,
        isEmpty,
      );
    });
  });

  group('prebuilt assets/db/chuvash_seed.sqlite', () {
    late Directory tempDir;
    late AppDatabase db;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('seed_db_verify_');
      final tempFile = File(p.join(tempDir.path, 'chuvash_seed.sqlite'));
      File('assets/db/chuvash_seed.sqlite').copySync(tempFile.path);
      db = AppDatabase(NativeDatabase(tempFile));
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test(
      'loads 135 lessons plus 7 checkpoints and preserves all FSRS states',
      () async {
        final lessons = await (db.select(
          db.lessons,
        )..orderBy([(l) => OrderingTerm.asc(l.id)])).get();
        expect(lessons, hasLength(142));
        final regular = lessons.where((l) => !l.isModuleCheckpoint).toList();
        expect(regular, hasLength(135));
        expect(
          regular.map((l) => l.orderIndex).toSet(),
          containsAll(List.generate(135, (i) => i + 1)),
        );
        expect(regular.map((l) => l.title).toSet(), hasLength(135));
        expect(
          regular.skip(35).map((l) => l.grammarTextRu).toSet(),
          hasLength(100),
        );

        final lessonRepo = LessonRepository(db);
        final allTexts = <String>[];

        for (final lesson in lessons) {
          expect(
            lesson.level,
            anyOf('A0', 'A1', 'A2', 'B1', 'B1+', 'B2', 'C1'),
          );

          final detail = await lessonRepo.getLesson(lesson.id);
          expect(detail, isNotNull);
          expect(detail!.plfs, isNotEmpty, reason: 'Lesson ${lesson.id} PLFs');
          expect(
            detail.exercisesOf(ExerciseType.onlyNew),
            isNotEmpty,
            reason: 'Lesson ${lesson.id} onlyNew',
          );
          expect(detail.nuances.length, greaterThanOrEqualTo(2));
          expect(detail.grammarLinesRu, isNotEmpty);
          expect(
            detail.grammarLinesCv.length,
            detail.grammarLinesRu.length,
            reason: 'Lesson ${lesson.id} grammar line alignment',
          );

          allTexts.addAll([
            lesson.title,
            ...detail.nuances,
            ...detail.grammarLinesRu,
            ...detail.grammarLinesCv,
            for (final p in detail.plfs) ...[
              p.situationRu,
              p.formulaRu,
              p.formulaCv,
              p.exampleCv,
              p.exampleRu,
            ],
            for (final e in detail.exercises) ...[e.promptRu, e.answerCv],
          ]);
        }

        final plfsCount = await db.lessonPlfs.count().getSingle();
        final exercisesCount = await db.lessonExercises.count().getSingle();
        final cards = await db.select(db.studyCards).get();
        final states = await db.select(db.fsrsStates).get();
        final tips = await db.select(db.humorTips).get();

        expect(plfsCount, greaterThanOrEqualTo(expectedSeedMinPlfCount));
        expect(
          exercisesCount,
          greaterThanOrEqualTo(expectedSeedMinExerciseCount),
        );
        expect(cards.length, greaterThan(500));
        expect(states, hasLength(cards.length));
        for (final s in states) {
          expect(s.state, CardState.learning);
          expect(s.step, 0);
          expect(s.reps, 0);
          expect(s.lapses, 0);
        }

        expect(tips.length, greaterThanOrEqualTo(20));
        for (final tip in tips) {
          expect(tip.jokeText.trim(), isNotEmpty);
          allTexts.add(tip.jokeText);
        }

        for (final card in cards) {
          allTexts.add(card.frontRu);
          allTexts.add(card.backCv);
        }

        final joined = allTexts.join('\n');
        expect(hasForbiddenChuvashLookalikes(joined), isFalse);
        expect(joined, contains('\u04D1')); // ӑ
        expect(joined, contains('\u04D7')); // ӗ
        expect(joined, contains('\u04F3')); // ӳ
        expect(joined, contains('\u04AB')); // ҫ

        final exercises = await db.select(db.lessonExercises).get();
        final exKeys = exercises.map((e) => e.sourceKey).toList();
        expect(exKeys.every((k) => k != null && k.isNotEmpty), isTrue);
        expect(exKeys.toSet(), hasLength(exercises.length));

        final cardKeys = cards.map((c) => c.sourceKey).toList();
        expect(cardKeys.every((k) => k != null && k.isNotEmpty), isTrue);
        expect(cardKeys.toSet(), hasLength(cards.length));
      },
    );

    test('works end-to-end with ReviewRepository', () async {
      final repo = ReviewRepository(db, FsrsSchedulingService.deterministic());
      final totalCards = await db.studyCards.count().getSingle();
      expect(await repo.dueCount(), totalCards);

      final t0 = DateTime.utc(2026, 3, 10, 12);
      final first = await repo.nextDueCard(now: t0);
      expect(first, isNotNull);
      expect(first!.card.lessonId, 1);

      final result = await repo.submitReview(
        cardId: first.card.id,
        rating: Rating.good,
        now: t0,
      );
      expect(result.outcome.next.reps, 1);
      expect(result.habitUpdate.habit.currentStreakDays, 1);

      // Once card 1 becomes overdue, it is prioritized before unreviewed card 2.
      final later = t0.add(const Duration(minutes: 11));
      final next = await repo.nextDueCard(now: later);
      expect(next!.card.id, first.card.id);
    });

    test('schema v3 B1+ tables and FTS5 dictionary work cleanly', () async {
      expect(db.schemaVersion, 3);
      await db
          .into(db.b1PlusItems)
          .insert(
            B1PlusItemsCompanion.insert(
              type: B1PlusContentType.story,
              title: 'Шупашкар',
              bodyCv: 'Эпӗ Шупашкарта пурӑнатӑп.',
            ),
          );
      final items = await db.select(db.b1PlusItems).get();
      expect(items, hasLength(1));
      expect(items.single.type, B1PlusContentType.story);

      expect(
        await db.dictionaryEntries.count().getSingle(),
        greaterThanOrEqualTo(80),
      );
      final hits = await db.searchDictionaryFts('кӗнеке');
      expect(hits, isNotEmpty);
      expect(hits.first['translation_ru'], contains('книга'));
    });

    test(
      'syncSeedIntoDatabase upgrades 1-lesson DB without losing progress',
      () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final target = AppDatabase(NativeDatabase.memory());
        addTearDown(target.close);
        await target.ensureSeeded();

        // Simulate existing learner progress on Lesson 1, card 1, and tip 1.
        await LessonRepository(target).markCompleted(1);
        final reviewRepo = ReviewRepository(
          target,
          FsrsSchedulingService.deterministic(),
        );
        await reviewRepo.submitReview(
          cardId: 1,
          rating: Rating.good,
          now: DateTime.utc(2026, 3, 10, 12),
        );
        await (target.update(target.humorTips)..where((t) => t.id.equals(1)))
            .write(const HumorTipsCompanion(shownCount: Value(2)));

        expect(await needsSeedSync(target), isTrue);
        final report = await syncSeedIntoDatabase(target, db);
        expect(report.lessonsInserted, 141);
        expect(report.lessonsUpdated, 1);
        expect(report.tipsInserted, greaterThan(0));
        expect(await needsSeedSync(target), isFalse);

        // Verify all course entries and tips exist, and progress is preserved.
        expect(await target.lessons.count().getSingle(), 142);
        expect(await target.humorTips.count().getSingle(), 24);
        final l1 = await (target.select(
          target.lessons,
        )..where((l) => l.id.equals(1))).getSingle();
        expect(l1.isCompleted, isTrue);

        final seedL1CardsCount = await (db.select(
          db.studyCards,
        )..where((c) => c.lessonId.equals(1))).get();
        final l1Cards = await (target.select(
          target.studyCards,
        )..where((c) => c.lessonId.equals(1))).get();
        expect(
          l1Cards.length,
          seedL1CardsCount.length,
        ); // No duplicate Lesson 1 cards.

        final c1State = await (target.select(
          target.fsrsStates,
        )..where((s) => s.cardId.equals(1))).getSingle();
        expect(c1State.reps, 1);
        expect(await target.reviewLogs.count().getSingle(), 1);
        expect((await reviewRepo.loadHabit()).currentStreakDays, 1);

        // Second sync is idempotent.
        final second = await syncSeedIntoDatabase(target, db);
        expect(second.lessonsInserted, 0);
        expect(second.cardsInserted, 0);
        expect(second.tipsInserted, 0);
      },
    );

    test('AUD-007: syncSeedIntoDatabase updates card text in place by sourceKey', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final target = AppDatabase(NativeDatabase.memory());
      addTearDown(target.close);
      await syncSeedIntoDatabase(target, db);

      final firstCard = await (target.select(
        target.studyCards,
      )..where((c) => c.id.equals(1))).getSingle();
      expect(firstCard.sourceKey, isNotNull);

      final reviewRepo = ReviewRepository(
        target,
        FsrsSchedulingService.deterministic(),
      );
      await reviewRepo.submitReview(
        cardId: 1,
        rating: Rating.good,
        now: DateTime.utc(2026, 3, 10, 12),
      );

      // Simulate an updated seed DB with a typo fix on card 1 (same sourceKey).
      final v4SeedFile = File(p.join(tempDir.path, 'seed_v4.sqlite'));
      File('assets/db/chuvash_seed.sqlite').copySync(v4SeedFile.path);
      final v4Seed = AppDatabase(NativeDatabase(v4SeedFile));
      addTearDown(v4Seed.close);
      await (v4Seed.update(v4Seed.studyCards)..where((c) => c.id.equals(1)))
          .write(const StudyCardsCompanion(backCv: Value('Ку кӗнеке!')));

      final beforeCount = await target.studyCards.count().getSingle();
      await syncSeedIntoDatabase(target, v4Seed);
      final afterCount = await target.studyCards.count().getSingle();
      expect(afterCount, beforeCount);

      final updatedCard = await (target.select(
        target.studyCards,
      )..where((c) => c.id.equals(1))).getSingle();
      expect(updatedCard.backCv, 'Ку кӗнеке!');
      final c1State = await (target.select(
        target.fsrsStates,
      )..where((s) => s.cardId.equals(1))).getSingle();
      expect(c1State.reps, 1);
    });

    test(
      'AUD-005: v1 SQLite database upgrades cleanly to v3 with all indices',
      () async {
        final v1File = File(p.join(tempDir.path, 'legacy_v1.sqlite'));
        final raw = raw_sqlite.sqlite3.open(v1File.path);
        raw.execute('''
        CREATE TABLE lessons (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          module_index INTEGER NOT NULL,
          order_index INTEGER NOT NULL,
          title TEXT NOT NULL,
          level TEXT NOT NULL,
          nuances_json TEXT NOT NULL DEFAULT '[]',
          grammar_text_ru TEXT NOT NULL DEFAULT '',
          grammar_text_cv_json TEXT NOT NULL DEFAULT '[]',
          is_completed INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE lesson_plfs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
          situation_ru TEXT NOT NULL,
          formula_ru TEXT NOT NULL,
          formula_cv TEXT NOT NULL,
          example_cv TEXT NOT NULL,
          example_ru TEXT NOT NULL
        );
        CREATE TABLE lesson_exercises (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
          type TEXT NOT NULL,
          polarity TEXT,
          prompt_ru TEXT NOT NULL,
          answer_cv TEXT NOT NULL,
          order_index INTEGER NOT NULL
        );
        CREATE TABLE study_cards (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
          exercise_id INTEGER REFERENCES lesson_exercises(id) ON DELETE SET NULL,
          front_ru TEXT NOT NULL,
          back_cv TEXT NOT NULL,
          hint_json TEXT,
          audio_key TEXT
        );
        CREATE TABLE fsrs_states (
          card_id INTEGER PRIMARY KEY REFERENCES study_cards(id) ON DELETE CASCADE,
          state TEXT NOT NULL,
          step INTEGER,
          stability REAL,
          difficulty REAL,
          due_utc TEXT NOT NULL,
          last_review_utc TEXT,
          reps INTEGER NOT NULL DEFAULT 0,
          lapses INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE review_logs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          card_id INTEGER NOT NULL REFERENCES study_cards(id) ON DELETE CASCADE,
          rating INTEGER NOT NULL,
          reviewed_at_utc TEXT NOT NULL,
          elapsed_ms INTEGER,
          input_mode TEXT NOT NULL,
          cer_score REAL
        );
        CREATE TABLE user_habit_state (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          daily_goal_cards INTEGER NOT NULL DEFAULT 1,
          easy_streak_days INTEGER NOT NULL DEFAULT 0,
          current_streak_days INTEGER NOT NULL DEFAULT 0,
          freeze_tokens INTEGER NOT NULL DEFAULT 1,
          last_active_date TEXT,
          tired_mode_used_count INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE humor_tips (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          category TEXT NOT NULL,
          joke_text TEXT NOT NULL,
          technique_tag TEXT NOT NULL,
          shown_count INTEGER NOT NULL DEFAULT 0,
          last_shown_utc TEXT
        );
        PRAGMA user_version = 1;
      ''');
        raw.close();

        final upgraded = AppDatabase(NativeDatabase(v1File));
        addTearDown(upgraded.close);
        expect(upgraded.schemaVersion, 3);
        await upgraded.setMeta('migrated', 'ok');
        expect(await upgraded.getMeta('migrated'), 'ok');

        final indexRows = await upgraded
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
            .get();
        final indexNames = {for (final r in indexRows) r.read<String>('name')};
        expect(
          indexNames,
          containsAll([
            'lesson_plfs_lesson_id',
            'lesson_exercises_lesson_order',
            'study_cards_lesson_id',
            'fsrs_states_due_reps',
            'review_logs_reviewed_at',
            'review_logs_card_id',
          ]),
        );
      },
    );

    test('AUD-011: AndroidManifest disables allowBackup', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('android:allowBackup="false"'));
    });

    test('F02: file-backed WAL SQLite persists synced lessons and progress across close/reopen', () async {
      final walFile = File(p.join(tempDir.path, 'wal_target.sqlite'));
      final db1 = AppDatabase(
        NativeDatabase(
          walFile,
          setup: (rawDb) {
            rawDb.execute('PRAGMA journal_mode = WAL;');
            rawDb.execute('PRAGMA foreign_keys = ON;');
          },
        ),
      );
      await db1.ensureSeeded();
      await LessonRepository(db1).markCompleted(1);
      await ReviewRepository(
        db1,
        FsrsSchedulingService.deterministic(),
      ).submitReview(
        cardId: 1,
        rating: Rating.good,
        now: DateTime.utc(2026, 3, 10, 12),
      );

      final report = await syncSeedIntoDatabase(db1, db);
      expect(report.lessonsInserted, 141);
      await db1.close();

      // Reopen the exact same WAL file on disk and verify persistence.
      final db2 = AppDatabase(
        NativeDatabase(
          walFile,
          setup: (rawDb) {
            rawDb.execute('PRAGMA journal_mode = WAL;');
            rawDb.execute('PRAGMA foreign_keys = ON;');
          },
        ),
      );
      addTearDown(db2.close);

      expect(await db2.lessons.count().getSingle(), 142);
      expect(
        await db2.getMeta(kSeedContentVersionKey),
        kBundledSeedContentVersion,
      );
      final l1 = await (db2.select(
        db2.lessons,
      )..where((l) => l.id.equals(1))).getSingle();
      expect(l1.isCompleted, isTrue);
      final c1State = await (db2.select(
        db2.fsrsStates,
      )..where((s) => s.cardId.equals(1))).getSingle();
      expect(c1State.reps, 1);
      expect(await db2.reviewLogs.count().getSingle(), 1);
    });

    test(
      'F02: empty seed database is ignored without altering target or meta',
      () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final target = AppDatabase(NativeDatabase.memory());
        addTearDown(target.close);
        await target.ensureSeeded();

        final emptySeed = AppDatabase(NativeDatabase.memory());
        addTearDown(emptySeed.close);

        final report = await syncSeedIntoDatabase(target, emptySeed);
        expect(report.lessonsInserted, 0);
        expect(report.lessonsUpdated, 0);
        expect(report.cardsInserted, 0);
        expect(report.tipsInserted, 0);
        expect(await target.lessons.count().getSingle(), 1);
        expect(await target.getMeta(kSeedContentVersionKey), equals(null));
      },
    );
  });
}
