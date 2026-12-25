import 'dart:io';

import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/features/review/data/review_repository.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:path/path.dart' as p;

import '../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late ReviewRepository repo;
  final t0 = noonUtc(2026, 3, 10);

  setUp(() async {
    db = await openSeededTestDb();
    repo = ReviewRepository(db, FsrsSchedulingService.deterministic());
  });

  Future<FsrsStateRow> stateOf(int cardId) => (db.select(
    db.fsrsStates,
  )..where((s) => s.cardId.equals(cardId))).getSingle();

  Future<List<ReviewLogRow>> logsOf(int cardId) =>
      (db.select(db.reviewLogs)..where((l) => l.cardId.equals(cardId))).get();

  /// Reviews card 1 good twice so it graduates to review; returns due time.
  Future<DateTime> graduateCard1() async {
    final r1 = await repo.submitReview(cardId: 1, rating: Rating.good, now: t0);
    final r2 = await repo.submitReview(
      cardId: 1,
      rating: Rating.good,
      now: r1.outcome.next.dueUtc,
    );
    return r2.outcome.next.dueUtc;
  }

  group('seed', () {
    test('contains lesson 1 with PLFs, exercises and study cards', () async {
      expect(await db.lessons.count().getSingle(), 1);
      expect(await db.lessonPlfs.count().getSingle(), 2);
      expect(await db.studyCards.count().getSingle(), 4);
      expect(await db.fsrsStates.count().getSingle(), 0);
      final first = await (db.select(
        db.studyCards,
      )..where((c) => c.id.equals(1))).getSingle();
      expect(first.backCv, 'Ку кӗнеке.');
      expect(first.backCv.contains('ĕ'), isFalse, reason: 'Cyrillic ӗ only');
    });

    test('ensureSeeded is idempotent', () async {
      await db.ensureSeeded();
      expect(await db.lessons.count().getSingle(), 1);
    });

    test(
      'prebuilt seed asset has expected schema and all 142 course entries',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'chuvash_seed_test_',
        );
        final tempFile = File(p.join(tempDir.path, 'chuvash_seed.sqlite'));
        File('assets/db/chuvash_seed.sqlite').copySync(tempFile.path);

        final seedDb = AppDatabase(NativeDatabase(tempFile));
        addTearDown(() async {
          await seedDb.close();
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });

        final cardCount = await seedDb.studyCards.count().getSingle();
        expect(await seedDb.lessons.count().getSingle(), 142);
        expect(await seedDb.lessonPlfs.count().getSingle(), greaterThan(70));
        expect(cardCount, greaterThan(500));
        expect(await seedDb.fsrsStates.count().getSingle(), cardCount);
        expect(
          await seedDb.humorTips.count().getSingle(),
          greaterThanOrEqualTo(20),
        );
        final habitRow = await (seedDb.select(
          seedDb.userHabitState,
        )..where((h) => h.id.equals(habitRowId))).getSingleOrNull();
        expect(habitRow, isNotNull);
      },
    );
  });

  group('submitReview', () {
    test(
      'first review creates FsrsStates with reps = 1 and a review log',
      () async {
        final result = await repo.submitReview(
          cardId: 1,
          rating: Rating.good,
          inputMode: InputMode.text,
          elapsedMs: 4200,
          cerScore: 0.05,
          now: t0,
        );

        final state = await stateOf(1);
        expect(state.state, CardState.learning);
        expect(state.step, 1);
        expect(state.reps, 1);
        expect(state.lapses, 0);
        expect(state.dueUtc.toUtc(), t0.add(const Duration(minutes: 10)));
        expect(state.lastReviewUtc!.toUtc(), t0);
        expect(result.outcome.next.reps, 1);

        final logs = await logsOf(1);
        expect(logs, hasLength(1));
        expect(logs.single.rating, Rating.good.value);
        expect(logs.single.reviewedAtUtc.toUtc(), t0);
        expect(logs.single.inputMode, InputMode.text);
        expect(logs.single.elapsedMs, 4200);
        expect(logs.single.cerScore, 0.05);
      },
    );

    test('learning -> review transition is persisted', () async {
      await graduateCard1();
      final state = await stateOf(1);
      expect(state.state, CardState.review);
      expect(state.step, isNull);
      expect(state.reps, 2);
      expect(await logsOf(1), hasLength(2));
    });

    test('again in learning increments reps but not lapses', () async {
      await repo.submitReview(cardId: 1, rating: Rating.again, now: t0);
      await repo.submitReview(
        cardId: 1,
        rating: Rating.again,
        now: t0.add(const Duration(minutes: 1)),
      );
      final state = await stateOf(1);
      expect(state.reps, 2);
      expect(state.lapses, 0);
      expect(state.state, CardState.learning);
    });

    test('again on a review card increments lapses and relearns', () async {
      final due = await graduateCard1();
      final r = await repo.submitReview(
        cardId: 1,
        rating: Rating.again,
        now: due,
      );
      expect(r.outcome.isLapse, isTrue);

      var state = await stateOf(1);
      expect(state.state, CardState.relearning);
      expect(state.reps, 3);
      expect(state.lapses, 1);

      // Recover, graduate again, forget again: lapses accumulate.
      final back = await repo.submitReview(
        cardId: 1,
        rating: Rating.good,
        now: state.dueUtc.toUtc(),
      );
      await repo.submitReview(
        cardId: 1,
        rating: Rating.again,
        now: back.outcome.next.dueUtc,
      );
      state = await stateOf(1);
      expect(state.reps, 5);
      expect(state.lapses, 2);
      expect(await logsOf(1), hasLength(5));
    });

    test('unknown card throws and writes nothing', () async {
      await expectLater(
        repo.submitReview(cardId: 999, rating: Rating.good, now: t0),
        throwsA(isA<CardNotFoundException>()),
      );
      expect(await db.fsrsStates.count().getSingle(), 0);
      expect(await db.reviewLogs.count().getSingle(), 0);
    });

    test('failure during the habit update rolls back state and log', () async {
      // Break the invariant the last step of the transaction relies on.
      await db.delete(db.userHabitState).go();
      await expectLater(
        repo.submitReview(cardId: 1, rating: Rating.good, now: t0),
        throwsA(isA<StateError>()),
      );
      expect(await db.fsrsStates.count().getSingle(), 0);
      expect(await db.reviewLogs.count().getSingle(), 0);
    });

    test('participates in an outer transaction (all-or-nothing)', () async {
      await expectLater(
        db.transaction(() async {
          await repo.submitReview(cardId: 1, rating: Rating.good, now: t0);
          throw StateError('abort');
        }),
        throwsStateError,
      );
      expect(await db.fsrsStates.count().getSingle(), 0);
      expect(await db.reviewLogs.count().getSingle(), 0);
      expect((await repo.loadHabit()).currentStreakDays, 0);
    });
  });

  group('due queue', () {
    test('new cards are due; a scheduled card leaves the queue', () async {
      expect(await repo.dueCount(now: t0), 4);
      final first = await repo.nextDueCard(now: t0);
      expect(first!.card.id, 1);
      expect(first.snapshot.isNew, isTrue);

      await repo.submitReview(cardId: 1, rating: Rating.easy, now: t0);
      expect(await repo.dueCount(now: t0), 3);
      expect((await repo.nextDueCard(now: t0))!.card.id, 2);
    });

    test('overdue reviews come before new cards', () async {
      await repo.submitReview(cardId: 3, rating: Rating.good, now: t0);
      final later = t0.add(const Duration(minutes: 11));
      final next = await repo.nextDueCard(now: later);
      expect(next!.card.id, 3);
      expect(next.snapshot.reps, 1);
    });

    test(
      'overdue reviews come before pre-seeded new cards (reps == 0)',
      () async {
        // Pre-seed FsrsStates rows for cards 1 and 2 with reps = 0 and an early dueUtc.
        final earlyDue = DateTime.utc(2000, 1, 1);
        for (final id in [1, 2]) {
          await db
              .into(db.fsrsStates)
              .insert(
                FsrsStatesCompanion.insert(
                  cardId: Value(id),
                  state: CardState.learning,
                  step: const Value(0),
                  dueUtc: earlyDue,
                ),
              );
        }
        await repo.submitReview(cardId: 2, rating: Rating.good, now: t0);
        final later = t0.add(const Duration(minutes: 11));
        final next = await repo.nextDueCard(now: later);
        expect(next!.card.id, 2);
        expect(next.snapshot.reps, 1);
      },
    );
  });

  group('habit via repository', () {
    test('first review of the day meets the 1-card goal once', () async {
      final r1 = await repo.submitReview(
        cardId: 1,
        rating: Rating.good,
        now: t0,
      );
      expect(r1.habitUpdate.goalReachedNow, isTrue);
      expect(r1.habitUpdate.habit.currentStreakDays, 1);

      final r2 = await repo.submitReview(
        cardId: 2,
        rating: Rating.good,
        now: t0.add(const Duration(minutes: 5)),
      );
      expect(r2.habitUpdate.goalReachedNow, isFalse);

      final habit = await repo.loadHabit();
      expect(habit.currentStreakDays, 1);
      expect(habit.easyStreakDays, 1, reason: 'did more than the minimum');
    });

    test(
      'streak grows over days, freezes one gap, resets on a long gap',
      () async {
        await repo.submitReview(
          cardId: 1,
          rating: Rating.good,
          now: noonUtc(2026, 3, 10),
        );
        await repo.submitReview(
          cardId: 2,
          rating: Rating.good,
          now: noonUtc(2026, 3, 11),
        );
        expect((await repo.loadHabit()).currentStreakDays, 2);

        // Skip the 12th: the default freeze token keeps the streak alive.
        final frozen = await repo.submitReview(
          cardId: 3,
          rating: Rating.good,
          now: noonUtc(2026, 3, 13),
        );
        expect(frozen.habitUpdate.frozenDaysUsed, 1);
        var habit = await repo.loadHabit();
        expect(habit.currentStreakDays, 3);
        expect(habit.freezeTokens, 0);

        // Skip three days without tokens: reset.
        await repo.submitReview(
          cardId: 4,
          rating: Rating.good,
          now: noonUtc(2026, 3, 17),
        );
        habit = await repo.loadHabit();
        expect(habit.currentStreakDays, 1);
        expect(habit.lastActiveDate, DateTime.utc(2026, 3, 17));
      },
    );

    test('tired mode and goal changes are persisted', () async {
      await repo.registerTiredMode();
      await repo.registerTiredMode();
      await repo.setDailyGoal(3);
      final habit = await repo.loadHabit();
      expect(habit.tiredModeUsedCount, 2);
      expect(habit.dailyGoalCards, 3);
    });

    test(
      'F05: setDailyGoal rejects non-positive values with ArgumentError',
      () async {
        await expectLater(() => repo.setDailyGoal(0), throwsArgumentError);
        await expectLater(() => repo.setDailyGoal(-2), throwsArgumentError);
        expect((await repo.loadHabit()).dailyGoalCards, 1);
      },
    );
  });

  group('AUD-003 & AUD-004: cleanDiacriticReviews, expectedReps, and undoLastReview', () {
    test('cleanDiacriticReviews counts only text/voice reviews with cerScore == 0.0', () async {
      await repo.submitReview(
        cardId: 1,
        rating: Rating.good,
        inputMode: InputMode.tap,
        now: t0,
      );
      await repo.submitReview(
        cardId: 2,
        rating: Rating.good,
        inputMode: InputMode.text,
        cerScore: 0.10,
        now: t0.add(const Duration(minutes: 1)),
      );
      await repo.submitReview(
        cardId: 3,
        rating: Rating.good,
        inputMode: InputMode.text,
        cerScore: 0.0,
        now: t0.add(const Duration(minutes: 2)),
      );

      final stats = await repo.loadReviewStats(now: t0);
      expect(stats.totalReviews, 3);
      expect(stats.cleanDiacriticReviews, 1);
    });

    test('expectedReps rejects stale submission and undoLastReview restores prior state', () async {
      await expectLater(
        repo.submitReview(
          cardId: 1,
          rating: Rating.good,
          expectedReps: 1,
          now: t0,
        ),
        throwsA(isA<ReviewConflictException>()),
      );
      expect(await db.reviewLogs.count().getSingle(), 0);

      await repo.submitReview(
        cardId: 1,
        rating: Rating.good,
        expectedReps: 0,
        now: t0,
      );
      expect((await stateOf(1)).reps, 1);
      expect(await db.reviewLogs.count().getSingle(), 1);

      final reverted = await repo.undoLastReview(1);
      expect(reverted, isTrue);
      expect((await stateOf(1)).reps, 0);
      expect(await db.reviewLogs.count().getSingle(), 0);
    });

    test('F04: undoLastReview returns false when no logs or prevSnapshotJson is null', () async {
      // No review logs at all.
      expect(await repo.undoLastReview(1), isFalse);

      // Legacy log without prevSnapshotJson must not be deleted or corrupt state.
      await db
          .into(db.fsrsStates)
          .insert(
            FsrsStatesCompanion.insert(
              cardId: const Value(1),
              state: CardState.learning,
              step: const Value(1),
              dueUtc: t0.add(const Duration(minutes: 10)),
              reps: const Value(1),
            ),
          );
      await db
          .into(db.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              cardId: 1,
              rating: Rating.good.value,
              reviewedAtUtc: t0,
              inputMode: InputMode.tap,
            ),
          );

      expect(await repo.undoLastReview(1), isFalse);
      expect(await db.reviewLogs.count().getSingle(), 1);
      expect((await stateOf(1)).reps, 1);
    });

    test('F04: file-backed WAL SQLite supports submitReview -> close -> reopen -> undoLastReview', () async {
      final tempDir = Directory.systemTemp.createTempSync('f04_wal_review_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final walFile = File(p.join(tempDir.path, 'review_wal.sqlite'));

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
      final repo1 = ReviewRepository(
        db1,
        FsrsSchedulingService.deterministic(),
      );
      await repo1.submitReview(
        cardId: 1,
        rating: Rating.good,
        expectedReps: 0,
        now: t0,
      );
      await db1.close();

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
      final repo2 = ReviewRepository(
        db2,
        FsrsSchedulingService.deterministic(),
      );
      expect(await repo2.undoLastReview(1), isTrue);

      final restored = await (db2.select(
        db2.fsrsStates,
      )..where((s) => s.cardId.equals(1))).getSingle();
      expect(restored.reps, 0);
      expect(await db2.reviewLogs.count().getSingle(), 0);
    });
  });
}
