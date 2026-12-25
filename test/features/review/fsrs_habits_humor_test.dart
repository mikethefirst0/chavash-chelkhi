import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/habit/domain/achievements.dart';
import 'package:chuvash_chelkhe/features/habit/domain/habit_policy.dart';
import 'package:chuvash_chelkhe/features/lessons/data/lesson_repository.dart';
import 'package:chuvash_chelkhe/features/review/data/review_repository.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:chuvash_chelkhe/features/review/presentation/review_screen.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:material_ui/material_ui.dart';

void main() {
  group('HabitPolicy.nextGoalStep & Achievements', () {
    test('escalation ladder follows 1 -> 3 -> 5 -> 10 -> 12', () {
      expect(HabitPolicy.nextGoalStep(1), 3);
      expect(HabitPolicy.nextGoalStep(3), 5);
      expect(HabitPolicy.nextGoalStep(5), 10);
      expect(HabitPolicy.nextGoalStep(10), 12);
    });

    test('evaluateAchievements unlocks at expected thresholds', () {
      final locked = evaluateAchievements(
        habit: const HabitSnapshot(),
        totalReviews: 0,
        cleanDiacriticReviews: 0,
      );
      expect(locked.every((a) => !a.unlocked), isTrue);

      final unlocked = evaluateAchievements(
        habit: const HabitSnapshot(currentStreakDays: 7, tiredModeUsedCount: 3),
        totalReviews: 50,
        cleanDiacriticReviews: 50,
      );
      expect(unlocked.every((a) => a.unlocked), isTrue);
    });

    test(
      'default FsrsSchedulingService produces deterministic previewIntervals',
      () {
        final liveService = FsrsSchedulingService();
        final card = CardSnapshot.newCard(1, DateTime.utc(2026, 3, 10, 12));
        final p1 = liveService.previewIntervals(
          card,
          nowUtc: DateTime.utc(2026, 3, 10, 12),
        );
        final p2 = liveService.previewIntervals(
          card,
          nowUtc: DateTime.utc(2026, 3, 10, 12),
        );
        expect(p1, equals(p2));
      },
    );
  });

  group('Multi-day habit escalation & freeze via repository', () {
    late AppDatabase db;
    late ReviewRepository repo;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeeded();
      repo = ReviewRepository(db, FsrsSchedulingService.deterministic());
    });

    tearDown(() async {
      await db.close();
    });

    test('5 easy days trigger escalation suggestion, freeze preserves streak, 3 tired modes unlock achievement', () async {
      for (var d = 10; d <= 14; d++) {
        final dayMoment = DateTime.utc(2026, 3, d, 12);
        await repo.submitReview(cardId: 1, rating: Rating.good, now: dayMoment);
        await repo.submitReview(
          cardId: 2,
          rating: Rating.good,
          now: dayMoment.add(const Duration(minutes: 2)),
        );
      }
      var habit = await repo.loadHabit();
      expect(habit.currentStreakDays, 5);
      expect(habit.easyStreakDays, 5);
      expect(habit.shouldSuggestGoalIncrease, isTrue);

      await repo.setDailyGoal(HabitPolicy.nextGoalStep(habit.dailyGoalCards));
      habit = await repo.loadHabit();
      expect(habit.dailyGoalCards, 3);
      expect(habit.easyStreakDays, 0);

      for (var i = 0; i < 3; i++) {
        await repo.registerTiredMode();
      }
      habit = await repo.loadHabit();
      final stats = await repo.loadReviewStats(
        now: DateTime.utc(2026, 3, 14, 12),
      );
      final achievements = evaluateAchievements(
        habit: habit,
        totalReviews: stats.totalReviews,
        cleanDiacriticReviews: stats.cleanDiacriticReviews,
      );
      expect(
        achievements.firstWhere((a) => a.id == 'one_warrior').unlocked,
        isTrue,
      );
      expect(
        achievements.firstWhere((a) => a.id == 'couch_chuvash').unlocked,
        isTrue,
      );
    });

    test(
      'dailyHumorTip stays constant within one day and rotates next day',
      () async {
        final lessonRepo = LessonRepository(db);
        final day1Morning = DateTime(2026, 3, 10, 9, 0);
        final day1Evening = DateTime(2026, 3, 10, 21, 0);
        final day2Morning = DateTime(2026, 3, 11, 9, 0);

        final tip1 = await lessonRepo.dailyHumorTip(now: day1Morning);
        final tip1Again = await lessonRepo.dailyHumorTip(now: day1Evening);
        final tip2 = await lessonRepo.dailyHumorTip(now: day2Morning);

        expect(tip1, isNotNull);
        expect(tip1Again!.id, tip1!.id);
        expect(tip2!.id, isNot(tip1.id));
      },
    );
  });

  group('ReviewScreen 10-card flow & passive tired mode', () {
    late AppDatabase db;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeeded();
      // Add 8 more cards (total 12) so 10 sequential reviews run smoothly.
      for (var i = 5; i <= 12; i++) {
        await db
            .into(db.studyCards)
            .insert(
              StudyCardsCompanion.insert(
                lessonId: 1,
                frontRu: 'Карточка $i',
                backCv: 'Ку кӗнеке.',
              ),
            );
      }
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      '10-card review flow updates streak and shows HumorTip banner',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              fsrsSchedulingProvider.overrideWithValue(
                FsrsSchedulingService.deterministic(),
              ),
            ],
            child: const MaterialApp(home: ReviewScreen()),
          ),
        );
        await tester.pumpAndSettle();

        for (var i = 0; i < 10; i++) {
          final revealBtn = find.text('Показать ответ');
          await tester.scrollUntilVisible(
            revealBtn,
            -200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(revealBtn);
          await tester.pumpAndSettle();

          final goodButton = find.text('Хорошо');
          await tester.scrollUntilVisible(
            goodButton,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(goodButton);
          await tester.pumpAndSettle();
        }

        expect(await db.reviewLogs.count().getSingle(), 10);
        expect(await db.fsrsStates.count().getSingle(), 10);

        final habit = await ReviewRepository(
          db,
          FsrsSchedulingService.deterministic(),
        ).loadHabit();
        expect(habit.currentStreakDays, 1);
        expect(habit.easyStreakDays, 1);

        // After 10th review, periodic HumorTip banner appears at top of ReviewScreen.
        expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
        expect(find.text('Сессия: 10'), findsOneWidget);

        final stats = await ReviewRepository(
          db,
          FsrsSchedulingService.deterministic(),
        ).loadReviewStats();
        final achievements = evaluateAchievements(
          habit: habit,
          totalReviews: stats.totalReviews,
          cleanDiacriticReviews: stats.cleanDiacriticReviews,
        );
        expect(
          achievements.firstWhere((a) => a.id == 'one_warrior').unlocked,
          isTrue,
        );
        expect(
          achievements.firstWhere((a) => a.id == 'ten_in_a_row').unlocked,
          isTrue,
        );
      },
    );

    testWidgets('«Я устал» auto-reveals card and ends session after 1 rating', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            fsrsSchedulingProvider.overrideWithValue(
              FsrsSchedulingService.deterministic(),
            ),
          ],
          child: const MaterialApp(home: ReviewScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Я устал'));
      await tester.pumpAndSettle();

      // Passive mode note & rating buttons are immediately visible.
      expect(
        find.textContaining('Режим тюленя: просто прочитай ответ вслух'),
        findsOneWidget,
      );
      final goodButton = find.text('Хорошо');
      await tester.scrollUntilVisible(
        goodButton,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(goodButton);
      await tester.pumpAndSettle();

      expect(find.text('Отдыхаем. Ты молодец!'), findsOneWidget);
      final habit = await ReviewRepository(
        db,
        FsrsSchedulingService.deterministic(),
      ).loadHabit();
      expect(habit.tiredModeUsedCount, 1);

      // Resume button on completion view reloads next due card cleanly.
      await tester.tap(find.text('Продолжить повторение'));
      await tester.pumpAndSettle();
      expect(find.text('Показать ответ'), findsOneWidget);
    });
  });
}
