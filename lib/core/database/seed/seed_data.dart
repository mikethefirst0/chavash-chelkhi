import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';

/// Lesson 1 of module 1 from `docs/Chuv.md` («Урок 1. Звук → слово → «Это…»»).
///
/// Only forms that appear verbatim in Chuv.md are used. Chuvash letters are
/// the Cyrillic ӑ ӗ ӳ ҫ (U+04D1, U+04D7, U+04F3, U+04AB), never the Latin
/// look-alikes ă ĕ ÿ ç.
const lesson1Id = 1;

/// Inserts all bundled content in one batch. Assumes an empty content set.
Future<void> insertSeedContent(AppDatabase db) async {
  await db.batch((b) {
    b.insert(
      db.lessons,
      LessonsCompanion.insert(
        id: const Value(lesson1Id),
        moduleIndex: 1,
        orderIndex: 1,
        title: 'Звук → слово → «Это…»',
        level: 'A0',
        nuancesJson: Value(
          jsonEncode(const [
            'В фразе «Это книга» отдельное «есть» не нужно: просто Ку кӗнеке.',
            'Ӑ и Ӗ — короткие «проглоченные» гласные. Не тяните их в русские «а» и «е».',
            'Ҫ — мягкий шипяще-свистящий звук, а не русское «ц».',
            'Кӗнеке учите на слух: согласный между гласными может звучать звонче.',
          ]),
        ),
        // One sentence per line; line i is keyed by grammarTextCvJson[i].
        grammarTextRu: const Value(
          '— Что это?\n— Это книга.\n— Что это?\n— Это стол.\n'
          '— Что это?\n— Это карандаш.',
        ),
        grammarTextCvJson: Value(
          jsonEncode(const [
            '— Ку мӗн?',
            '— Ку кӗнеке.',
            '— Ку мӗн?',
            '— Ку сӗтел.',
            '— Ку мӗн?',
            '— Ку кӑранташ.',
          ]),
        ),
      ),
    );

    b.insertAll(db.lessonPlfs, [
      LessonPlfsCompanion.insert(
        lessonId: lesson1Id,
        situationRu: 'Указываем на предмет и спрашиваем, что это',
        formulaRu: 'Что это?',
        formulaCv: 'Ку мӗн?',
        exampleCv: 'Ку мӗн?',
        exampleRu: 'Что это?',
      ),
      LessonPlfsCompanion.insert(
        lessonId: lesson1Id,
        situationRu: 'Называем предмет, на который указываем',
        formulaRu: 'Это [предмет].',
        formulaCv: 'Ку + [X].',
        exampleCv: 'Ку кӗнеке.',
        exampleRu: 'Это книга.',
      ),
    ]);

    // «Только новое» — Chuv.md, урок 1, раздел 5.
    const onlyNew = [
      ('Это книга.', 'Ку кӗнеке.', Polarity.affirmative),
      ('Что это?', 'Ку мӗн?', Polarity.question),
      ('Это стол.', 'Ку сӗтел.', Polarity.affirmative),
      ('Это карандаш.', 'Ку кӑранташ.', Polarity.affirmative),
    ];
    // «Техника речи» — Chuv.md, урок 1, раздел 4 (проговаривание).
    const drills = [
      ('книга → «Это …»', 'Ку кӗнеке.', Polarity.affirmative),
      ('карандаш → «Это …»', 'Ку кӑранташ.', Polarity.affirmative),
      ('стол → «Это …»', 'Ку сӗтел.', Polarity.affirmative),
      ('Ку мӗн? (показываем на стол)', 'Ку сӗтел.', Polarity.affirmative),
    ];

    var exerciseId = 0;
    var order = 0;
    for (final (prompt, answer, polarity) in onlyNew) {
      exerciseId++;
      b.insert(
        db.lessonExercises,
        LessonExercisesCompanion.insert(
          id: Value(exerciseId),
          lessonId: lesson1Id,
          type: ExerciseType.onlyNew,
          polarity: Value(polarity),
          promptRu: prompt,
          answerCv: answer,
          orderIndex: order++,
        ),
      );
      // Every «Только новое» item becomes an FSRS study card.
      b.insert(
        db.studyCards,
        StudyCardsCompanion.insert(
          id: Value(exerciseId),
          lessonId: lesson1Id,
          exerciseId: Value(exerciseId),
          frontRu: prompt,
          backCv: answer,
          hintJson: Value(jsonEncode({'tokens': answer.split(' ')})),
        ),
      );
    }
    for (final (prompt, answer, polarity) in drills) {
      exerciseId++;
      b.insert(
        db.lessonExercises,
        LessonExercisesCompanion.insert(
          id: Value(exerciseId),
          lessonId: lesson1Id,
          type: ExerciseType.drill,
          polarity: Value(polarity),
          promptRu: prompt,
          answerCv: answer,
          orderIndex: order++,
        ),
      );
    }

    b.insertAll(db.humorTips, [
      HumorTipsCompanion.insert(
        category: 'spacing',
        jokeText:
            'Мозг как кот: если гладить каждые 5 секунд — сбежит. '
            'Повторяй с интервалами, FSRS сам скажет когда.',
        techniqueTag: 'spaced_repetition',
      ),
      HumorTipsCompanion.insert(
        category: 'sleep',
        jokeText:
            'Лучший репетитор работает бесплатно и по ночам — это сон. '
            'Одна карточка перед сном, и он займётся остальным.',
        techniqueTag: 'sleep_consolidation',
      ),
      HumorTipsCompanion.insert(
        category: 'speaking',
        jokeText:
            'Соседи думают, что ты разговариваешь со столом. '
            'Так и есть: «Ку сӗтел». Произноси вслух!',
        techniqueTag: 'speak_aloud',
      ),
      HumorTipsCompanion.insert(
        category: 'habit',
        jokeText:
            'Правило двух минут: открыть приложение и сделать одну карточку. '
            'Тюлени тоже начинали с малого.',
        techniqueTag: 'two_minute_rule',
      ),
    ]);
  });
}
