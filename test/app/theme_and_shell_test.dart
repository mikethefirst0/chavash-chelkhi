import 'dart:io';

import 'package:chuvash_chelkhe/app/app.dart';
import 'package:chuvash_chelkhe/app/theme/appearance.dart';
import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/app/widgets/chuvash_icon.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/habit/domain/habit_policy.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ChuvashTokens & Material You theme', () {
    test(
      'fallback palette matches embroidery hex constants and vowel harmony',
      () {
        expect(ChuvashTokens.light.scarlet, const Color(0xFFB71C1C));
        expect(ChuvashTokens.light.ochre, const Color(0xFFC68B2C));
        expect(ChuvashTokens.light.linen, const Color(0xFFFAF6F0));
        expect(ChuvashTokens.light.conifer, const Color(0xFF2E6B5E));

        expect(ChuvashTokens.light.hardVowelAccent, ChuvashTokens.light.ochre);
        expect(
          ChuvashTokens.light.softVowelAccent,
          ChuvashTokens.light.conifer,
        );
        expect(
          ChuvashTokens.light.backRowContainer,
          isNot(ChuvashTokens.light.frontRowContainer),
        );
      },
    );

    test('copyWith and lerp interpolate all fields', () {
      const a = ChuvashTokens.light;
      const b = ChuvashTokens.dark;
      final mid = a.lerp(b, 0.5);
      expect(mid.scarlet, Color.lerp(a.scarlet, b.scarlet, 0.5));
      expect(
        mid.backRowContainer,
        Color.lerp(a.backRowContainer, b.backRowContainer, 0.5),
      );
      final copied = a.copyWith(scarlet: Colors.black);
      expect(copied.scarlet, Colors.black);
      expect(copied.ochre, a.ochre);
    });

    test('buildChuvashTheme builds fallback and dynamic Material 3 themes', () {
      final fallbackLight = buildChuvashTheme(null, Brightness.light);
      expect(fallbackLight.useMaterial3, isTrue);
      expect(fallbackLight.extension<ChuvashTokens>(), ChuvashTokens.light);

      final fallbackDark = buildChuvashTheme(null, Brightness.dark);
      expect(fallbackDark.extension<ChuvashTokens>(), ChuvashTokens.dark);

      final dynamicScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
      final dynamicTheme = buildChuvashTheme(dynamicScheme, Brightness.light);
      expect(dynamicTheme.extension<ChuvashTokens>(), isNotNull);
    });
  });

  group('Chuvash SVG icons', () {
    test('all 4 vector SVG files exist on disk and contain <svg', () {
      for (final icon in ChuvashIcons.values) {
        final file = File(icon.assetPath);
        expect(file.existsSync(), isTrue, reason: 'Missing ${icon.assetPath}');
        expect(file.readAsStringSync(), contains('<svg'));
      }
    });

    testWidgets('ChuvashIcon renders all 4 vector assets', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildChuvashTheme(null, Brightness.light),
          home: const Scaffold(
            body: Row(
              children: [
                ChuvashIcon(ChuvashIcons.treeOfLife),
                ChuvashIcon(ChuvashIcons.sunRosette),
                ChuvashIcon(ChuvashIcons.ornamentDiamond),
                ChuvashIcon(ChuvashIcons.micOrnament, color: Colors.red),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChuvashIcon), findsNWidgets(4));
    });
  });

  group('StatefulShellRoute navigation', () {
    late AppDatabase db;
    late List<Lesson> seededLessons;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeeded();
      seededLessons = await db.select(db.lessons).get();
    });

    tearDown(() async {
      await db.close();
    });

    Future<void> pumpApp(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
    }

    testWidgets('appearance controls update MaterialApp and persist the mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            lessonsProvider.overrideWith((ref) => Stream.value(seededLessons)),
            habitProvider.overrideWith(
              (ref) => Stream.value(const HabitSnapshot(currentStreakDays: 3)),
            ),
            humorTipProvider.overrideWith((ref) async => null),
          ],
          child: const ChuvashApp(),
        ),
      );
      await pumpApp(tester);
      expect(find.byTooltip('Настройки'), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Профиль'),
        ),
      );
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Настройки'));
      await tester.pumpAndSettle();
      for (final (label, mode) in [
        ('Тёмная', ThemeMode.dark),
        ('Светлая', ThemeMode.light),
        ('Как на устройстве', ThemeMode.system),
      ]) {
        await tester.tap(find.text(label));
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          mode,
        );
        expect(decodeTheme(await db.getMeta(appearanceKey)), mode);
      }
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
    testWidgets(
      'switches across Home, Lessons, Review, Profile and opens Lesson 1',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              fsrsSchedulingProvider.overrideWithValue(
                FsrsSchedulingService.deterministic(),
              ),
              lessonsProvider.overrideWith(
                (ref) => Stream.value(seededLessons),
              ),
              habitProvider.overrideWith(
                (ref) =>
                    Stream.value(const HabitSnapshot(currentStreakDays: 3)),
              ),
              humorTipProvider.overrideWith((ref) async => null),
            ],
            child: const ChuvashApp(),
          ),
        );
        await pumpApp(tester);

        // Home branch
        expect(find.text('Главная'), findsOneWidget);
        expect(find.text('Уроки'), findsWidgets);
        expect(find.text('Повтор'), findsOneWidget);
        expect(find.text('Профиль'), findsOneWidget);

        // Switch to Lessons tab
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Уроки'),
          ),
        );
        await pumpApp(tester);
        expect(find.text('Уроки курса'), findsOneWidget);
        expect(find.text('Модуль 1 · A0'), findsOneWidget);

        // Open Lesson 1 (pushed onto root navigator above shell)
        await tester.tap(find.textContaining('Звук → слово → «Это…»'));
        await pumpApp(tester);
        expect(find.text('Речевые формулы'), findsOneWidget);

        // Pop back to Lessons tab
        await tester.pageBack();
        await pumpApp(tester);
        expect(find.text('Уроки курса'), findsOneWidget);

        // Switch to Review tab
        await tester.tap(find.text('Повтор'));
        await pumpApp(tester);
        expect(find.text('Повторение'), findsOneWidget);
        expect(find.text('Показать ответ'), findsOneWidget);

        // Switch to Profile tab
        await tester.tap(find.text('Профиль'));
        await pumpApp(tester);
        await tester.scrollUntilVisible(
          find.text('Подсветка сингармонизма'),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Подсветка сингармонизма'), findsOneWidget);
        expect(find.text('Твёрдый ряд: а ӑ о у ы'), findsOneWidget);
        expect(find.text('Мягкий ряд: е ӗ и ӳ э'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });
}
