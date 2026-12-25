import 'dart:convert';

import 'package:chuvash_chelkhe/features/lessons/domain/adaptive_sets.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/set_brief.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/set_composer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final all = SetBrief(PhraseKind.any, 5);
  final questions = SetBrief(PhraseKind.question, 5);
  test('brief only contains allowed Russian prompts and unique ids', () {
    expect(all.candidates.length, phraseBank.length);
    final prompt = questions.prompt('Дорога до библиотеки');
    expect(prompt, contains('Дорога до библиотеки'));
    expect(prompt, contains(questions.candidates.keys.first));
    expect(prompt, isNot(contains(questions.candidates.values.first.pair.cv)));
    expect(() => questions.prompt('  '), throwsFormatException);
  });
  test(
    'import validates every id and retains the order without duplicates',
    () {
      final ids = questions.candidates.keys.take(2).toList();
      final outside = all.candidates.keys.firstWhere(
        (id) => !questions.candidates.containsKey(id),
      );
      final list = jsonEncode([ids.last, ids.first, ids.last]);
      expect(questions.parse('```json\n$list\n```'), [
        questions.candidates[ids.last],
        questions.candidates[ids.first],
      ]);
      for (final input in [
        '[]',
        '{}',
        '["unknown"]',
        '[1]',
        jsonEncode([ids.first, outside]),
        jsonEncode(questions.candidates.keys.take(6).toList()),
        'x' * 4097,
      ]) {
        expect(() => questions.parse(input), throwsFormatException);
      }
    },
  );
  testWidgets('chat import, preview, reorder, remove and start', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    List<CoursePhrase>? received;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                received = await Navigator.push<List<CoursePhrase>>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SetComposer(brief: all, ai: true),
                  ),
                );
              },
              child: const Text('Старт'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Старт'));
    await tester.pumpAndSettle();
    final ids = all.candidates.keys.take(2).toList();
    await tester.enterText(find.byType(TextField).last, jsonEncode(ids));
    await tester.ensureVisible(find.text('Проверить набор'));
    await tester.tap(find.text('Проверить набор'));
    await tester.pumpAndSettle();
    expect(find.text('Порядок фраз'), findsOneWidget);
    await tester.tap(find.byTooltip('Переместить выше').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Убрать из набора').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Начать · 1 из 5'));
    await tester.pumpAndSettle();
    expect(received, [all.candidates[ids.last]]);
  });
  testWidgets('manual selection survives search changes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SetComposer(brief: questions, ai: false)),
    );
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'XXXXXX');
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNothing);
    await tester.tap(find.text('Выбрано: 1'));
    await tester.pumpAndSettle();
    expect(
      find.text(questions.candidates.values.first.pair.cv),
      findsOneWidget,
    );
    await tester.tap(find.text('Добавить фразы'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsWidgets);
  });
}
