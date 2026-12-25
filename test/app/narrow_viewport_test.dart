import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/habit/domain/habit_policy.dart';
import 'package:chuvash_chelkhe/features/home/presentation/home_screen.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lesson_screen.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:chuvash_chelkhe/features/review/presentation/review_screen.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Narrow viewport 320x568 @ 1.3x text scale', () {
    late AppDatabase db;
    late List<Lesson> seededLessons;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeeded();
      await (db.update(db.lessons)..where((l) => l.id.equals(1))).write(
        const LessonsCompanion(isCompleted: Value(true)),
      );
      seededLessons = await db.select(db.lessons).get();
    });

    tearDown(() async {
      await db.close();
    });

    void setNarrowViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Widget wrapNarrow(Widget child, {List<dynamic> overrides = const []}) =>
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            fsrsSchedulingProvider.overrideWithValue(
              FsrsSchedulingService.deterministic(),
            ),
            ...overrides.cast(),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 568),
                textScaler: TextScaler.linear(1.3),
              ),
              child: child,
            ),
          ),
        );

    testWidgets('HomeScreen renders without overflow', (tester) async {
      setNarrowViewport(tester);
      await tester.pumpWidget(
        wrapNarrow(
          const HomeScreen(),
          overrides: [
            lessonsProvider.overrideWith((ref) => Stream.value(seededLessons)),
            habitProvider.overrideWith(
              (ref) => Stream.value(
                const HabitSnapshot(currentStreakDays: 5, easyStreakDays: 5),
              ),
            ),
            humorTipProvider.overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('LessonScreen (completed) renders without overflow', (
      tester,
    ) async {
      setNarrowViewport(tester);
      await tester.pumpWidget(wrapNarrow(const LessonScreen(lessonId: 1)));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ситуация'), findsNothing);
      expect(
        find.text('Указываем на предмет и спрашиваем, что это'),
        findsOneWidget,
      );
      expect(
        find.text('Называем предмет, на который указываем'),
        findsOneWidget,
      );
      expect(find.text('Пример'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Урок пройден'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'ReviewScreen (revealed + recommendation) renders without overflow',
      (tester) async {
        setNarrowViewport(tester);
        await tester.pumpWidget(wrapNarrow(const ReviewScreen()));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Ку кӗнеке.');
        final revealBtn = find.text('Показать ответ');
        await tester.ensureVisible(revealBtn);
        await tester.pumpAndSettle();
        await tester.tap(revealBtn);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.scrollUntilVisible(
          find.text('Хорошо'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Рекомендация'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
