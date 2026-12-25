import 'dart:io';

import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/habit/domain/habit_policy.dart';
import 'package:chuvash_chelkhe/features/home/presentation/home_screen.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lesson_screen.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lessons_catalog_screen.dart';
import 'package:chuvash_chelkhe/features/profile/presentation/profile_screen.dart';
import 'package:chuvash_chelkhe/features/review/presentation/review_screen.dart';
import 'package:chuvash_chelkhe/features/speech/data/speech_model_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_db.dart';

void main() {
  group('F10 Accessibility Semantics & Keyboard', () {
    testWidgets(
      'HomeScreen, LessonsCatalogScreen, ProfileScreen, LessonScreen, and ReviewScreen meet labeledTapTarget and androidTapTarget guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        final db = await openSeededTestDb();
        final seededLessons = await db.select(db.lessons).get();
        final tempDir = Directory.systemTemp.createTempSync('a11y_models_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        Widget wrap(Widget child) => ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            lessonsProvider.overrideWith((ref) => Stream.value(seededLessons)),
            habitProvider.overrideWith(
              (ref) => Stream.value(const HabitSnapshot()),
            ),
            speechModelManagerProvider.overrideWithValue(
              SpeechModelManager(baseDirProvider: () async => tempDir),
            ),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: child,
          ),
        );

        // 1. HomeScreen
        await tester.pumpWidget(wrap(const HomeScreen()));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.bySemanticsLabel(RegExp('Заморозки хуплу')),
          findsOneWidget,
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

        // 2. LessonsCatalogScreen
        await tester.pumpWidget(wrap(const LessonsCatalogScreen()));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final catalogBar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(catalogBar.semanticsLabel, 'Прогресс курса');
        expect(catalogBar.semanticsValue, isNotNull);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

        // 3. ProfileScreen
        await tester.pumpWidget(wrap(const ProfileScreen()));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final profileBar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator).first,
        );
        expect(profileBar.semanticsLabel, 'Прогресс курса');
        expect(profileBar.semanticsValue, isNotNull);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

        // 4. LessonScreen + keyboard Done
        await tester.pumpWidget(wrap(const LessonScreen(lessonId: 1)));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

        await tester.scrollUntilVisible(
          find.byType(TextField),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.bySemanticsLabel('Вставить чувашскую букву ӑ'),
          findsOneWidget,
        );
        await tester.enterText(find.byType(TextField), 'Ку кӗнеке.');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Отлично! Совпадает с ключом.'), findsOneWidget);

        // Scroll down to polarity badge & RevealAnswer semantics.
        await tester.scrollUntilVisible(
          find.text('Техника речи'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.bySemanticsLabel(RegExp('Утверждение')), findsWidgets);
        expect(
          find.bySemanticsLabel(RegExp('Открыть ответ по слову')),
          findsWidgets,
        );

        // 5. ReviewScreen + keyboard Done + RatingButton semantics
        await tester.pumpWidget(wrap(const ReviewScreen()));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

        await tester.enterText(find.byType(TextField), 'Ку кӗнеке');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.text('Ещё раз'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        handle.dispose();
      },
    );

    testWidgets(
      'LessonsCatalogScreen and ProfileScreen have zero overflow at 320x568 @ 1.3x',
      (tester) async {
        final db = await openSeededTestDb();
        final seededLessons = await db.select(db.lessons).get();
        final tempDir = Directory.systemTemp.createTempSync('a11y_narrow_');
        addTearDown(() => tempDir.deleteSync(recursive: true));
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Widget wrap(Widget child) => ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            lessonsProvider.overrideWith((ref) => Stream.value(seededLessons)),
            habitProvider.overrideWith(
              (ref) => Stream.value(const HabitSnapshot()),
            ),
            speechModelManagerProvider.overrideWithValue(
              SpeechModelManager(baseDirProvider: () async => tempDir),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: buildChuvashTheme(null, Brightness.light),
              home: child,
            ),
          ),
        );

        await tester.pumpWidget(wrap(const LessonsCatalogScreen()));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(wrap(const ProfileScreen()));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });
}
