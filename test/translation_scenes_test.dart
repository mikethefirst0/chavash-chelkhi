import 'dart:io';
import 'dart:convert';

import 'package:chuvash_chelkhe/features/lessons/domain/course_glossary.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/linked_text.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/translation_scenes.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/translation_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Every lesson has notes and every reading token has a contextual gloss',
    () {
      final data =
          jsonDecode(File('assets/db/reader.json').readAsStringSync()) as Map;
      final words = RegExp(r'[\p{L}\p{N}]+(?:-[\p{L}\p{N}]+)*', unicode: true);
      final boundaries = RegExp(r'(?<=[.?!])\s+');
      for (var i = 1; i <= 35; i++) {
        expect((data['$i'] as List).length, greaterThanOrEqualTo(8));
        for (final b in translationScenes(i).first.blocks) {
          final ru = b.ru.split(boundaries);
          final cv = b.cv.split(boundaries);
          expect(cv.length, ru.length);
          for (var j = 0; j < ru.length; j++) {
            for (final russian in [true, false]) {
              for (final token in words.allMatches(russian ? ru[j] : cv[j])) {
                expect(
                  courseHint(
                    token.group(0)!,
                    russian ? cv[j] : ru[j],
                    fromRussian: russian,
                  ),
                  isNotNull,
                  reason: '$i: ${token.group(0)} / ${ru[j]}',
                );
              }
            }
          }
        }
      }
    },
  );
  test(
    'Each Russian block and key use paired rows from the course in order',
    () {
      final rows = File('docs/Chuv.md')
          .readAsLinesSync()
          .where((s) => s.startsWith('|'))
          .map(
            (s) => s
                .split('|')
                .skip(1)
                .map((x) => x.trim().replaceAll(RegExp(r'[`*]'), ''))
                .toList(),
          )
          .where((p) => p.length >= 2 && p[0].isNotEmpty && p[1].isNotEmpty)
          .toList();
      bool paired(String ru, String cv) {
        if (ru.isEmpty || cv.isEmpty) return ru.isEmpty && cv.isEmpty;
        return rows.any(
          (p) =>
              ru.startsWith(p[0]) &&
              cv.startsWith(p[1]) &&
              paired(
                ru.substring(p[0].length).trimLeft(),
                cv.substring(p[1].length).trimLeft(),
              ),
        );
      }

      for (var id = 1; id <= 35; id++) {
        final scenes = translationScenes(id);
        expect(scenes.first.blocks.length, greaterThanOrEqualTo(2));
        for (final b in scenes.first.blocks) {
          expect(paired(b.ru, b.cv), isTrue, reason: '$id: ${b.ru}');
        }
        final count = scenes
            .expand((s) => s.blocks)
            .map((b) => b.ru.split(' ').length)
            .reduce((a, b) => a + b);
        expect(count, lessThanOrEqualTo(320));
        if (id >= 4) {
          expect(
            count,
            greaterThanOrEqualTo(210),
            reason: 'lesson $id: $count',
          );
        }
      }
      expect(translationScenes(101), isEmpty);
    },
  );

  testWidgets('Single inline passage: tap, translation, navigation and hints', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.dictionaryEntries)
        .insert(
          DictionaryEntriesCompanion.insert(
            lemmaCv: 'мӗн',
            translationRu: 'что',
          ),
        );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildChuvashTheme(null, Brightness.light),
          home: Scaffold(
            body: ListView(
              children: [
                InlineReading(
                  title: 'На столе',
                  blocks: translationScenes(1).first.blocks,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final passage = find.byWidgetPredicate(
      (w) =>
          w is RichText &&
          w.text.toPlainText().startsWith('Что это? Это книга.'),
    );
    expect(passage, findsOneWidget);
    await tester.tapAt(tester.getTopLeft(passage) + const Offset(6, 15));
    await tester.pumpAndSettle();
    expect(find.textContaining('Что · мӗн'), findsOneWidget);
    final translation = tester.widget<LinkedTranslation>(
      find.byType(LinkedTranslation),
    );
    expect(translation.focus!.translations, contains('мӗн'));
    expect(translation.focus!.start, 0);
    await tester.ensureVisible(find.text('В мои слова'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('В мои слова'));
    await tester.pumpAndSettle();
    expect(find.text('В моих словах'), findsOneWidget);
    expect(await db.getMeta('vocab:мӗн'), '1');
    await tester.tap(find.text('В моих словах'));
    await tester.pumpAndSettle();
    expect(await db.getMeta('vocab:мӗн'), isNull);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.ensureVisible(find.byTooltip('Следующая фраза'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Следующая фраза'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<LinkedTranslation>(find.byType(LinkedTranslation)).answer,
      'Ку кӗнеке.',
    );
    await tester.ensureVisible(find.byTooltip('Показать перевод текста'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Показать перевод текста'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<LinkedTranslation>(find.byType(LinkedTranslation)).answer,
      'Это книга.',
    );
    await tester.ensureVisible(find.byTooltip('Действия с фразой'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Действия с фразой'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Первые буквы'));
    await tester.pumpAndSettle();
    expect(find.text('Э… к…'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
