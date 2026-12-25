import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/lessons/data/lesson_repository.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/lesson_answer_checker.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lesson_screen.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lessons_catalog_screen.dart';
import 'package:chuvash_chelkhe/features/speech/data/offline_stt_service.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String _plain(InlineSpan span) => span.toPlainText();

Finder _richTextContaining(String s) =>
    find.byWidgetPredicate((w) => w is RichText && _plain(w.text).contains(s));

void main() {
  group('checkLessonAnswer', () {
    test('detects exact match ignoring punctuation and case', () {
      final res = checkLessonAnswer('ку кӗнеке', 'Ку кӗнеке.');
      expect(res.kind, AnswerMatchKind.exact);
    });

    test('detects diacritic slip without marking grammar mismatch', () {
      final res = checkLessonAnswer('Ку кенеке', 'Ку кӗнеке.');
      expect(res.kind, AnswerMatchKind.diacriticSlip);
    });

    test('detects stem or suffix mismatch', () {
      final res = checkLessonAnswer('Ку сӗтел', 'Ку кӗнеке.');
      expect(res.kind, AnswerMatchKind.mismatch);
    });
  });

  group('LessonsCatalogScreen', () {
    final sevenModuleLessons = [
      for (var m = 1; m <= 7; m++)
        Lesson(
          id: m,
          moduleIndex: m,
          orderIndex: (m - 1) * 5 + 1,
          title: 'Урок модуля $m',
          level: switch (m) {
            1 => 'A0',
            2 || 3 => 'A1',
            4 || 5 => 'A2',
            _ => 'B1',
          },
          nuancesJson: '[]',
          grammarTextRu: '',
          grammarTextCvJson: '[]',
          isCompleted: m == 1,
        ),
    ];

    testWidgets('renders 7 modules and filters by level', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            lessonsProvider.overrideWith(
              (ref) => Stream.value(sevenModuleLessons),
            ),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonsCatalogScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Пройдено: 1 из 7 уроков'), findsOneWidget);
      expect(find.text('Модуль 1 · A0'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Модуль 7 · B1'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Модуль 7 · B1'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.widgetWithText(ChoiceChip, 'B1'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'B1'));
      await tester.pumpAndSettle();

      expect(find.text('Модуль 6 · B1'), findsOneWidget);
      expect(find.text('Модуль 7 · B1'), findsOneWidget);
      expect(find.text('Модуль 1 · A0'), findsNothing);
    });

    test('nextCourseLessonId navigates across lessons and checkpoints', () {
      expect(nextCourseLessonId(1), 2);
      expect(nextCourseLessonId(5), 101);
      expect(nextCourseLessonId(101), 6);
      expect(nextCourseLessonId(35), 107);
      expect(nextCourseLessonId(107), 201);
      expect(nextCourseLessonId(270), 271);
      expect(nextCourseLessonId(300), isNull);
      final path = <int>{};
      int? id = 1;
      while (id != null) {
        expect(path.add(id), isTrue);
        id = nextCourseLessonId(id);
      }
      expect(path, hasLength(142));
    });

    testWidgets('renders module checkpoint without Урок prefix', (
      tester,
    ) async {
      final withCheckpoint = [
        Lesson(
          id: 101,
          moduleIndex: 1,
          orderIndex: 101,
          title: 'Итоговая проверка: уроки 1–5',
          level: 'A0',
          nuancesJson: '[]',
          grammarTextRu: '',
          grammarTextCvJson: '[]',
          isCompleted: false,
        ),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            lessonsProvider.overrideWith((ref) => Stream.value(withCheckpoint)),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonsCatalogScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Итоговая проверка: уроки 1–5'), findsOneWidget);
      expect(find.text('Итоговая проверка · A0'), findsOneWidget);
      expect(find.textContaining('Урок 101.'), findsNothing);
    });
  });

  group('LessonScreen player', () {
    late AppDatabase db;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeeded();
      await db
          .into(db.lessonExercises)
          .insert(
            LessonExercisesCompanion.insert(
              lessonId: 1,
              type: ExerciseType.drill,
              polarity: const Value(Polarity.question),
              promptRu: 'Это стол?',
              answerCv: 'Ку сӗтел-и?',
              orderIndex: 20,
            ),
          );
      await db
          .into(db.lessonExercises)
          .insert(
            LessonExercisesCompanion.insert(
              lessonId: 1,
              type: ExerciseType.drill,
              polarity: const Value(Polarity.negative),
              promptRu: 'Это не стол.',
              answerCv: 'Ку сӗтел мар.',
              orderIndex: 21,
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'shows paired phrases, char bar check, drill filters, reveal-all grammar, and persists completion',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildChuvashTheme(null, Brightness.light),
              home: const LessonScreen(lessonId: 1),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        // Only the second fixture has an example distinct from its formula.
        expect(find.text('Ситуация'), findsNothing);
        expect(
          find.text('Указываем на предмет и спрашиваем, что это'),
          findsOneWidget,
        );
        expect(find.text('Что это?'), findsWidgets);
        expect(find.text('Пример'), findsOneWidget);

        // Practice card: diacritic slip then exact match using ChuvashCharBar
        await tester.enterText(find.byType(TextField), 'Ку кенеке');
        await tester.tap(find.text('Проверить'));
        await tester.pump();
        expect(
          find.textContaining('Почти идеально! Обрати внимание на диакритику'),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextField), 'Ку к');
        await tester.tap(find.widgetWithText(ActionChip, 'ӗ'));
        await tester.pump();
        final controller = tester
            .widget<TextField>(find.byType(TextField))
            .controller!;
        controller.text = '${controller.text}неке';
        await tester.tap(find.text('Проверить'));
        await tester.pump();
        expect(find.text('Отлично! Совпадает с ключом.'), findsOneWidget);

        // Filter drills by '? Вопр.'
        final scrollable = find.byType(Scrollable).first;
        final qChip = find.widgetWithText(ChoiceChip, '? Вопр. (1)');
        await tester.scrollUntilVisible(qChip, 300, scrollable: scrollable);
        await tester.pumpAndSettle();
        await tester.tap(qChip);
        await tester.pumpAndSettle();
        expect(find.text('Это стол?'), findsOneWidget);
        expect(find.text('Это не стол.'), findsNothing);

        // Reveal all grammar lines
        final revealAllBtn = find.text('Показать все');
        await tester.scrollUntilVisible(
          revealAllBtn,
          300,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(revealAllBtn);
        await tester.pumpAndSettle();
        expect(_richTextContaining('— Ку кӑранташ.'), findsOneWidget);

        // Mark lesson completed and verify persistence in Drift
        final completeBtn = find.text('Отметить урок пройденным');
        await tester.scrollUntilVisible(
          completeBtn,
          300,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(completeBtn);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        final row = await (db.select(
          db.lessons,
        )..where((l) => l.id.equals(1))).getSingle();
        expect(row.isCompleted, isTrue);
      },
    );

    testWidgets(
      'reading and notes stay inside the lesson without a new route',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildChuvashTheme(null, Brightness.light),
              home: const LessonScreen(lessonId: 1),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Читать'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Следующая фраза'), findsOneWidget);
        expect(
          Navigator.of(tester.element(find.text('Свернуть текст'))).canPop(),
          isFalse,
        );
        await tester.tap(find.text('Свернуть текст'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Следующая фраза'), findsNothing);
        await tester.tap(find.text('Конспект'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Фонетический минимум'), findsOneWidget);
        expect(
          Navigator.of(tester.element(find.text('Конспект'))).canPop(),
          isFalse,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('supports voice dictation on LessonScreen with fake STT', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            chuvashSttServiceProvider.overrideWithValue(_FakeLessonStt()),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonScreen(lessonId: 1),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      final micBtn = find.byTooltip('Голосовой ввод');
      await tester.scrollUntilVisible(
        micBtn,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(micBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Остановить диктовку'));
      await tester.pumpAndSettle();

      final controller = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(controller.text, 'Ку кӗнеке.');
    });

    testWidgets(
      'AUD-010: stops active LessonScreen voice input on AppLifecycleState.paused',
      (tester) async {
        final stt = _FakeLessonStt();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              chuvashSttServiceProvider.overrideWithValue(stt),
            ],
            child: MaterialApp(
              theme: buildChuvashTheme(null, Brightness.light),
              home: const LessonScreen(lessonId: 1),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        final micBtn = find.byTooltip('Голосовой ввод');
        await tester.scrollUntilVisible(
          micBtn,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(micBtn);
        await tester.pumpAndSettle();

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        expect(stt.cancelCalls, 1);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
      },
    );

    test('LessonDetail handles malformed JSON safely', () {
      const broken = Lesson(
        id: 1,
        moduleIndex: 1,
        orderIndex: 1,
        title: 'Тест',
        level: 'A0',
        nuancesJson: '{not-json',
        grammarTextRu: 'Привет',
        grammarTextCvJson: '123',
        isCompleted: false,
      );
      const detail = LessonDetail(lesson: broken, plfs: [], exercises: []);
      expect(detail.nuances, isEmpty);
      expect(detail.grammarLinesCv, isEmpty);
    });

    testWidgets('F03: missing lessonId renders fallback without crashing', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonScreen(lessonId: 999),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Урок не найден'), findsOneWidget);
    });

    testWidgets('F03: SttUnavailable shows SnackBar and preserves typed text', (
      tester,
    ) async {
      final unavailableStt = _FakeLessonStt()
        ..unavailableReason = 'Модель не загружена';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            chuvashSttServiceProvider.overrideWithValue(unavailableStt),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonScreen(lessonId: 1),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      final micBtn = find.byTooltip('Голосовой ввод');
      await tester.scrollUntilVisible(
        micBtn,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Ку');
      await tester.tap(micBtn);
      await tester.pumpAndSettle();

      expect(find.text('Модель не загружена'), findsOneWidget);
      final controller = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(controller.text, 'Ку');
    });
  });
}

class _FakeLessonStt implements ChuvashSttService {
  int cancelCalls = 0;
  String? unavailableReason;

  @override
  Future<bool> isAvailable() async => unavailableReason == null;

  @override
  Future<SttResult> startListening() async {
    if (unavailableReason != null) {
      return SttUnavailable(unavailableReason!);
    }
    return const SttSuccess('');
  }

  @override
  Future<SttResult> stopAndTranscribe() async => const SttSuccess('Ку кӗнеке.');

  @override
  Future<void> cancelListening() async {
    cancelCalls++;
  }

  @override
  Future<void> dispose() async {}
}
