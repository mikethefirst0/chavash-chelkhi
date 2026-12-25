import 'dart:io';

import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/core/session/session_state_store.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lesson_screen.dart';
import 'package:chuvash_chelkhe/features/review/data/review_repository.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:chuvash_chelkhe/features/review/presentation/review_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../helpers/test_db.dart';

void main() {
  group('SessionStateStore (SQLite WAL + negative)', () {
    test(
      'persists and restores review and lesson drafts across WAL close/reopen',
      () async {
        final tempDir = Directory.systemTemp.createTempSync('session_wal_');
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'session_wal.sqlite'));

        final db1 = AppDatabase(
          NativeDatabase(
            dbFile,
            setup: (raw) {
              raw.execute('PRAGMA journal_mode = WAL;');
              raw.execute('PRAGMA foreign_keys = ON;');
            },
          ),
        );
        await db1.ensureSeeded();
        final store1 = SessionStateStore(db1);
        final savedAt = DateTime.utc(2026, 5, 1, 10, 30);

        await store1.saveReviewDraft(
          ReviewSessionDraft(
            cardId: 1,
            expectedReps: 0,
            typedAnswer: 'Ку кӗнеке',
            revealed: true,
            tiredMode: true,
            reviewedInSession: 4,
            usedVoice: false,
            savedAtUtc: savedAt,
          ),
        );
        await store1.saveLessonDraft(
          LessonSessionDraft(
            lessonId: 1,
            practiceIndex: 2,
            typedAnswer: 'Ку сӗтел',
            drillFilter: Polarity.question,
            revealAllGrammar: true,
            savedAtUtc: savedAt,
          ),
        );
        await db1.close();

        final db2 = AppDatabase(
          NativeDatabase(
            dbFile,
            setup: (raw) {
              raw.execute('PRAGMA journal_mode = WAL;');
              raw.execute('PRAGMA foreign_keys = ON;');
            },
          ),
        );
        addTearDown(db2.close);
        final store2 = SessionStateStore(db2);

        final review = await store2.loadReviewDraft();
        expect(review, isNotNull);
        expect(review!.cardId, 1);
        expect(review.expectedReps, 0);
        expect(review.typedAnswer, 'Ку кӗнеке');
        expect(review.revealed, isTrue);
        expect(review.tiredMode, isTrue);
        expect(review.reviewedInSession, 4);
        expect(review.usedVoice, isFalse);

        final lesson = await store2.loadLessonDraft(1);
        expect(lesson, isNotNull);
        expect(lesson!.lessonId, 1);
        expect(lesson.practiceIndex, 2);
        expect(lesson.typedAnswer, 'Ку сӗтел');
        expect(lesson.drillFilter, Polarity.question);
        expect(lesson.revealAllGrammar, isTrue);

        await store2.clearReviewDraft();
        await store2.clearLessonDraft(1);
        expect(await store2.loadReviewDraft(), isNull);
        expect(await store2.loadLessonDraft(1), isNull);
      },
    );

    test('returns null and cleans corrupt or invalid drafts without throwing', () async {
      final db = await openSeededTestDb();
      final store = SessionStateStore(db);

      // Corrupt JSON.
      await db.setMeta(SessionStateStore.reviewDraftKey, '{not-json');
      expect(await store.loadReviewDraft(), isNull);
      expect(await db.getMeta(SessionStateStore.reviewDraftKey), isNull);

      // Negative reviewedInSession / missing fields.
      await db.setMeta(
        SessionStateStore.reviewDraftKey,
        '{"cardId":1,"expectedReps":0,"typedAnswer":"x","revealed":true,'
        '"tiredMode":false,"reviewedInSession":-1,"usedVoice":false,'
        '"savedAtUtc":"2026-05-01T00:00:00Z"}',
      );
      expect(await store.loadReviewDraft(), isNull);

      // Invalid polarity symbol and mismatched lessonId.
      await db.setMeta(
        SessionStateStore.lessonDraftKey(1),
        '{"lessonId":1,"practiceIndex":0,"typedAnswer":"x","drillFilter":"!",'
        '"revealAllGrammar":false,"savedAtUtc":"2026-05-01T00:00:00Z"}',
      );
      expect(await store.loadLessonDraft(1), isNull);

      await db.setMeta(
        SessionStateStore.lessonDraftKey(1),
        '{"lessonId":2,"practiceIndex":0,"typedAnswer":"x","drillFilter":null,'
        '"revealAllGrammar":false,"savedAtUtc":"2026-05-01T00:00:00Z"}',
      );
      expect(await store.loadLessonDraft(1), isNull);
    });
  });

  group('Session draft UI restoration', () {
    testWidgets(
      'ReviewScreen restores typed answer & revealed state across remount and ignores stale draft',
      (tester) async {
        final db = await openSeededTestDb();

        Widget buildReviewApp() => ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const ReviewScreen(),
          ),
        );

        await tester.pumpWidget(buildReviewApp());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Ку кӗнеке');
        await tester.pump();
        await tester.tap(find.text('Показать ответ'));
        await tester.pumpAndSettle();
        expect(find.text('Ещё раз'), findsOneWidget);

        // Unmount and remount fresh ReviewScreen against the same DB.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(buildReviewApp());
        await tester.pumpAndSettle();

        expect(find.text('Ку кӗнеке'), findsOneWidget);
        expect(find.text('Ещё раз'), findsOneWidget);

        // Simulate stale draft: increment reps of card 1 directly in repo.
        final repo = ReviewRepository(
          db,
          FsrsSchedulingService.deterministic(),
        );
        final due = await repo.nextDueCard();
        expect(due, isNotNull);
        await repo.submitReview(
          cardId: due!.card.id,
          rating: Rating.good,
          now: DateTime.utc(2026, 5, 1, 12),
        );

        // Remount: stale draft (expectedReps=0) is discarded, next card loads unrevealed.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(buildReviewApp());
        await tester.pumpAndSettle();

        expect(find.text('Показать ответ'), findsOneWidget);
      },
    );

    testWidgets(
      'LessonScreen restores practice draft across remount and clears it on completion',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = await openSeededTestDb();

        Widget buildLessonApp() => ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonScreen(lessonId: 1),
          ),
        );

        await tester.pumpWidget(buildLessonApp());
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Тренажёр (1/4)'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Ку кӑранташ');
        await tester.pump();
        await tester.tap(find.byTooltip('Следующая'));
        await tester.pumpAndSettle();
        expect(find.text('Тренажёр (2/4)'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Ку сӗтел');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();

        // Remount fresh LessonScreen.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(buildLessonApp());
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Тренажёр (2/4)'), findsOneWidget);
        expect(find.text('Ку сӗтел'), findsOneWidget);

        // Mark completed clears lesson draft.
        final completeBtn = find.text('Отметить урок пройденным');
        await tester.scrollUntilVisible(
          completeBtn,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(completeBtn);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(await SessionStateStore(db).loadLessonDraft(1), isNull);
      },
    );
  });
}
