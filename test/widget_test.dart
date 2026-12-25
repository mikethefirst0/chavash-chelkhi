import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/lessons/data/lesson_repository.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lesson_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String _plain(InlineSpan span) => span.toPlainText();

void main() {
  const lesson = Lesson(
    id: 1,
    moduleIndex: 1,
    orderIndex: 1,
    title: 'Звук → слово → «Это…»',
    level: 'A0',
    nuancesJson: '["Отдельное «есть» не нужно."]',
    grammarTextRu: '— Что это?',
    grammarTextCvJson: '["— Ку мӗн?"]',
    isCompleted: false,
  );
  const detail = LessonDetail(
    lesson: lesson,
    plfs: [
      LessonPlf(
        id: 1,
        lessonId: 1,
        situationRu: 'Называем предмет',
        formulaRu: 'Это [предмет].',
        formulaCv: 'Ку + [X].',
        exampleCv: 'Ку кӗнеке.',
        exampleRu: 'Это книга.',
      ),
    ],
    exercises: [
      LessonExercise(
        id: 1,
        lessonId: 1,
        type: ExerciseType.onlyNew,
        polarity: Polarity.affirmative,
        promptRu: 'Это стол.',
        answerCv: 'Ку сӗтел.',
        orderIndex: 0,
      ),
    ],
  );

  Finder richTextContaining(String s) => find.byWidgetPredicate(
    (w) => w is RichText && _plain(w.text).contains(s),
  );

  testWidgets(
    'lesson player shows PLF table and reveals the key word by word',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            lessonDetailProvider(1).overrideWith((ref) async => detail),
          ],
          child: const MaterialApp(home: LessonScreen(lessonId: 1)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Звук → слово → «Это…»'), findsOneWidget);
      expect(richTextContaining('Ку + [X].'), findsOneWidget);
      expect(find.text('Отдельное «есть» не нужно.'), findsOneWidget);
      expect(find.text('Это стол.'), findsWidgets);
      expect(richTextContaining('Ку сӗтел.'), findsNothing);

      final hint = find.text('Нажмите, чтобы открыть по слову').first;
      await tester.ensureVisible(hint);
      await tester.pumpAndSettle();
      await tester.tap(hint);
      await tester.pump();
      expect(richTextContaining('Ку'), findsWidgets);
      expect(richTextContaining('Ку сӗтел.'), findsNothing);

      // Second tap on the same tile opens the next word.
      final partial = find.byWidgetPredicate(
        (w) => w is RichText && _plain(w.text) == 'Ку',
      );
      expect(partial, findsOneWidget);
      await tester.tap(partial);
      await tester.pump();
      expect(richTextContaining('Ку сӗтел.'), findsOneWidget);
    },
  );
}
