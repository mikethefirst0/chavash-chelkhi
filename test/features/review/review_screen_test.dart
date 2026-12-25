import 'dart:async';

import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/review/data/review_repository.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:chuvash_chelkhe/features/review/presentation/review_screen.dart';
import 'package:chuvash_chelkhe/features/speech/data/offline_stt_service.dart';
import 'package:chuvash_chelkhe/features/speech/data/offline_tts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_db.dart';

String _plain(InlineSpan span) => span.toPlainText();

Finder _richTextContaining(String s) =>
    find.byWidgetPredicate((w) => w is RichText && _plain(w.text).contains(s));

class _FakeReviewRepository extends ReviewRepository {
  _FakeReviewRepository(super.db, super.scheduler);

  bool failOnSubmit = false;
  int submitCalls = 0;
  Completer<ReviewResult>? pendingSubmit;

  @override
  Future<ReviewResult> submitReview({
    required int cardId,
    required Rating rating,
    InputMode inputMode = InputMode.tap,
    int? elapsedMs,
    double? cerScore,
    DateTime? now,
    int? expectedReps,
    bool tiredMode = false,
  }) async {
    submitCalls++;
    if (pendingSubmit != null) {
      return pendingSubmit!.future;
    }
    if (failOnSubmit) {
      throw StateError('simulated db failure');
    }
    return super.submitReview(
      cardId: cardId,
      rating: rating,
      inputMode: inputMode,
      elapsedMs: elapsedMs,
      cerScore: cerScore,
      now: now,
      expectedReps: expectedReps,
      tiredMode: tiredMode,
    );
  }
}

class _RecordingFakeStt implements ChuvashSttService {
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  Completer<SttResult>? pendingStart;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<SttResult> startListening() async {
    startCalls++;
    if (pendingStart != null) {
      return pendingStart!.future;
    }
    return const SttSuccess('');
  }

  @override
  Future<SttResult> stopAndTranscribe() async {
    stopCalls++;
    return const SttSuccess('Ку кӗнеке.');
  }

  @override
  Future<void> cancelListening() async {
    cancelCalls++;
  }

  @override
  Future<void> dispose() async {}
}

class _NoopFakeTts implements ChuvashTtsService {
  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<TtsResult> speak(String chuvashText) async =>
      const TtsUnavailable('off');

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets(
    'ReviewScreen loads card from NativeDatabase.memory, reveals answer, and records FSRS + habit atomically',
    (tester) async {
      final db = await openSeededTestDb();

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

      // Card 1 prompt is visible; answer is hidden before reveal.
      expect(find.text('Это книга.'), findsOneWidget);
      expect(_richTextContaining('Ку кӗнеке.'), findsNothing);

      // Tap Cyrillic 'ӗ' quick-insert chip and verify TextField receives '\u04D7'.
      await tester.tap(find.widgetWithText(ActionChip, 'ӗ'));
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller?.text, '\u04D7');

      // Reveal answer and settle the 250ms flutter_animate transition.
      await tester.tap(find.text('Показать ответ'));
      await tester.pumpAndSettle();

      expect(_richTextContaining('Ку кӗнеке.'), findsOneWidget);

      // Scroll down to bring all FSRS rating buttons into the ListView viewport.
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Ещё раз'), findsOneWidget);
      expect(find.text('Трудно'), findsOneWidget);
      expect(find.text('Хорошо'), findsOneWidget);
      expect(find.text('Легко'), findsOneWidget);
      expect(find.textContaining('≈ '), findsNWidgets(4));

      // Scroll to Good button if needed and submit rating.
      final goodButton = find.text('Хорошо');
      await tester.ensureVisible(goodButton);
      await tester.pumpAndSettle();
      await tester.tap(goodButton);
      await tester.pumpAndSettle();

      // Verify atomic DB persistence: FsrsStates, ReviewLogs, UserHabitState.
      final states = await (db.select(
        db.fsrsStates,
      )..where((s) => s.cardId.equals(1))).get();
      expect(states, hasLength(1));
      expect(states.single.reps, 1);
      expect(states.single.lapses, 0);

      final logs = await (db.select(
        db.reviewLogs,
      )..where((l) => l.cardId.equals(1))).get();
      expect(logs, hasLength(1));
      expect(logs.single.inputMode, InputMode.text);

      final habit = await (db.select(
        db.userHabitState,
      )..where((h) => h.id.equals(habitRowId))).getSingle();
      expect(habit.currentStreakDays, 1);
    },
  );

  testWidgets(
    'AUD-006: shows SnackBar on submitReview error and unlocks rating buttons',
    (tester) async {
      final db = await openSeededTestDb();
      final repo = _FakeReviewRepository(
        db,
        FsrsSchedulingService.deterministic(),
      )..failOnSubmit = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            reviewRepositoryProvider.overrideWithValue(repo),
            fsrsSchedulingProvider.overrideWithValue(
              FsrsSchedulingService.deterministic(),
            ),
          ],
          child: const MaterialApp(home: ReviewScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Показать ответ'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      final goodButton = find.text('Хорошо');
      await tester.ensureVisible(goodButton);
      await tester.pumpAndSettle();
      await tester.tap(goodButton);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Не удалось сохранить оценку'),
        findsOneWidget,
      );
      expect(repo.submitCalls, 1);

      // Verify _submitting recovered and a retry is accepted cleanly.
      repo.failOnSubmit = false;
      await tester.ensureVisible(find.text('Хорошо'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Хорошо'));
      await tester.pumpAndSettle();

      expect(repo.submitCalls, 2);
    },
  );

  testWidgets(
    'AUD-006: disposing ReviewScreen mid-submit completes without FlutterError',
    (tester) async {
      final db = await openSeededTestDb();
      final completer = Completer<ReviewResult>();
      final scheduler = FsrsSchedulingService.deterministic();
      final realRepo = ReviewRepository(db, scheduler);
      final fakeRepo = _FakeReviewRepository(db, scheduler)
        ..pendingSubmit = completer;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            reviewRepositoryProvider.overrideWithValue(fakeRepo),
            fsrsSchedulingProvider.overrideWithValue(scheduler),
          ],
          child: const MaterialApp(home: ReviewScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Показать ответ'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      final goodButton = find.text('Хорошо');
      await tester.ensureVisible(goodButton);
      await tester.pumpAndSettle();
      await tester.tap(goodButton);
      await tester.pump();

      // Unmount while submitReview is still in flight.
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();

      final realResult = await realRepo.submitReview(
        cardId: 1,
        rating: Rating.good,
        inputMode: InputMode.tap,
        elapsedMs: 100,
      );
      completer.complete(realResult);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AUD-010: cancels active STT listening on AppLifecycleState.paused and dispose',
    (tester) async {
      final db = await openSeededTestDb();
      final stt = _RecordingFakeStt();
      final tts = _NoopFakeTts();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            fsrsSchedulingProvider.overrideWithValue(
              FsrsSchedulingService.deterministic(),
            ),
            chuvashSttServiceProvider.overrideWithValue(stt),
            chuvashTtsServiceProvider.overrideWithValue(tts),
          ],
          child: const MaterialApp(home: ReviewScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Голосовой ввод'));
      await tester.pumpAndSettle();
      expect(stt.startCalls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(stt.cancelCalls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      // Start dictation again, then dispose screen.
      await tester.tap(find.byTooltip('Голосовой ввод'));
      await tester.pumpAndSettle();
      expect(stt.startCalls, 2);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
      expect(stt.cancelCalls, 2);
    },
  );

  testWidgets(
    'AUD-009: double-tapping dictation button does not overlap startListening',
    (tester) async {
      final db = await openSeededTestDb();
      final startCompleter = Completer<SttResult>();
      final stt = _RecordingFakeStt()..pendingStart = startCompleter;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            fsrsSchedulingProvider.overrideWithValue(
              FsrsSchedulingService.deterministic(),
            ),
            chuvashSttServiceProvider.overrideWithValue(stt),
          ],
          child: const MaterialApp(home: ReviewScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Голосовой ввод'));
      await tester.tap(find.byTooltip('Голосовой ввод'));
      await tester.pump();

      expect(stt.startCalls, 1);

      startCompleter.complete(const SttSuccess(''));
      await tester.pumpAndSettle();
    },
  );
}
