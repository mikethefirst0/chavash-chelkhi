// Builds assets/db/chuvash_seed.sqlite deterministically from docs/Chuv.md.
//
// Usage: dart run tool/build_seed_db.dart
import 'dart:convert';
import 'dart:io';

import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/database/seed/chuv_md_parser.dart';
import 'package:chuvash_chelkhe/core/database/seed/chuvash_normalizer.dart';
import 'package:chuvash_chelkhe/core/database/seed/dictionary_extractor.dart';
import 'package:chuvash_chelkhe/core/database/seed/humor_tips_seed.dart';
import 'package:chuvash_chelkhe/core/database/seed/seed_sync.dart';
import 'package:chuvash_chelkhe/core/database/seed/lemma.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/course_glossary.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/translation_scenes.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/practice_plans.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Deterministic due timestamp for initial unreviewed cards (year 2000 UTC).
final _initialDueUtc = DateTime.utc(2000, 1, 1);

Future<void> main() async {
  final sourceFile = File('docs/Chuv.md');
  if (!sourceFile.existsSync()) {
    stderr.writeln('Missing docs/Chuv.md at ${sourceFile.absolute.path}');
    exitCode = 1;
    return;
  }

  final markdown = sourceFile.readAsStringSync(encoding: utf8);
  final course = parseChuvMd(markdown);
  _validateParsedCourse(course);
  final courseWords = extractChuvashDictionary(markdown, course);
  final dictionary = <ParsedDictionaryEntry>[];
  const labels = {
    'noun': 'существительное',
    'verb': 'глагол',
    'adj': 'прилагательное',
    'adv': 'наречие',
    'pron': 'местоимение',
    'num': 'числительное',
    'conj': 'союз',
    'postp': 'послелог',
    'name': 'имя собственное',
    'suffix': 'суффикс',
    'phrase': 'выражение',
    'particle': 'частица',
    'intj': 'междометие',
    'det': 'определитель',
  };
  List<List<String>> rows(String name) =>
      File('tool/data/$name.tsv')
          .readAsLinesSync()
          .where((line) => line.trim().isNotEmpty)
          .map((line) => line.split('\t'))
          .toList();
  final parts = <String, Set<String>>{};
  final extra = rows('en_cv_ru');
  for (final row in [...rows('ru_pos'), ...extra]) {
    final part = labels[row[1]];
    if (part != null) (parts[row.first.toLowerCase()] ??= <String>{}).add(part);
  }
  for (final d in courseWords) {
    dictionary.add(
      ParsedDictionaryEntry(
        lemmaCv: d.lemmaCv,
        translationRu: d.translationRu,
        exampleCv: d.exampleCv,
        partOfSpeech:
            'Курс · ${parts[d.lemmaCv.toLowerCase()]?.join(', ') ?? 'словарь урока'}',
      ),
    );
  }
  _validateDictionary(dictionary);
  final known = {for (final d in dictionary) d.lemmaCv.toLowerCase()};
  for (final fields in [...rows('ruwiktionary_cv'), ...extra]) {
    final lemma = normalizeChuvash(fields.first);
    if (known.add(lemma.toLowerCase())) {
      dictionary.add(
        ParsedDictionaryEntry(
          lemmaCv: lemma,
          partOfSpeech: parts[lemma.toLowerCase()]?.join(' · '),
          translationRu: normalizeChuvash(fields.last),
        ),
      );
    }
  }
  final examples = <String, String>{};
  for (var id = 1; id <= 35; id++) {
    for (final block in translationScenes(id).first.blocks) {
      for (final sentence in block.cv.split(RegExp(r'(?<=[.?!])\s+'))) {
        for (final m in RegExp(
          r'[\p{L}]+(?:-[\p{L}]+)*',
          unicode: true,
        ).allMatches(sentence)) {
          examples.putIfAbsent(m.group(0)!.toLowerCase(), () => sentence);
        }
      }
    }
  }
  for (final entry in courseGlossary.entries) {
    if (!known.add(entry.key)) continue;
    dictionary.add(
      ParsedDictionaryEntry(
        lemmaCv: entry.key,
        translationRu: entry.value,
        partOfSpeech: 'Форма из урока',
        exampleCv: examples[entry.key],
      ),
    );
  }
  final heads = <String, ParsedDictionaryEntry>{};
  for (final entry in dictionary) {
    final key = entry.lemmaCv.toLowerCase();
    if (dictionaryLemma(key).toLowerCase() != key ||
        RegExp(r'[?.!]$').hasMatch(key)) {
      continue;
    }
    heads[key] = entry;
  }
  for (final e in baseMeanings.entries) {
    final old = heads[e.key];
    heads[e.key] = ParsedDictionaryEntry(
      lemmaCv: old?.lemmaCv ?? e.key,
      translationRu: e.value,
      partOfSpeech: old?.partOfSpeech ?? 'Словарь урока',
      exampleCv: old?.exampleCv,
    );
  }
  dictionary
    ..clear()
    ..addAll(heads.values);
  for (final word in courseGlossary.keys) {
    if (!heads.containsKey(dictionaryLemma(word).toLowerCase())) {
      throw StateError('Missing headword for $word: ${dictionaryLemma(word)}');
    }
  }
  await _buildReader(markdown);
  _validateDictionary(dictionary);
  if (dictionary.length < expectedSeedMinDictionaryCount) {
    throw StateError('Incomplete dictionary');
  }

  final outFile = File('assets/db/chuvash_seed.sqlite');
  await outFile.parent.create(recursive: true);
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final f = File('${outFile.path}$suffix');
    if (f.existsSync()) f.deleteSync();
  }

  final db = AppDatabase(NativeDatabase(outFile));
  try {
    await db.transaction(() async {
      await _insertCourse(db, course, dictionary);
    });

    final lessonsCount = await db.lessons.count().getSingle();
    final plfsCount = await db.lessonPlfs.count().getSingle();
    final exercisesCount = await db.lessonExercises.count().getSingle();
    final cardsCount = await db.studyCards.count().getSingle();
    final fsrsCount = await db.fsrsStates.count().getSingle();
    final tipsCount = await db.humorTips.count().getSingle();
    final dictCount = await db.dictionaryEntries.count().getSingle();

    if (lessonsCount != expectedSeedLessonCount ||
        fsrsCount != cardsCount ||
        tipsCount < 20 ||
        dictCount < 80 ||
        cardsCount == 0) {
      throw StateError(
        'Seed verification failed: lessons=$lessonsCount, cards=$cardsCount, '
        'fsrs=$fsrsCount, tips=$tipsCount, dict=$dictCount',
      );
    }

    // Rollback-journal mode keeps the asset a single self-contained file;
    // the app switches the copied file to WAL on open.
    await db.customStatement('PRAGMA journal_mode = DELETE');
    await db.customStatement('VACUUM');
    stdout.writeln(
      'Wrote ${outFile.path}: $lessonsCount lessons, $plfsCount PLFs, '
      '$exercisesCount exercises, $cardsCount cards, $fsrsCount FSRS states, '
      '$tipsCount humor tips, $dictCount dictionary entries (schema v${db.schemaVersion}).',
    );
  } finally {
    await db.close();
  }
}

Future<void> _buildReader(String md) async {
  final lessons = <String, List<Map<String, String>>>{};
  for (final part in md.split(RegExp(r'^## Урок ', multiLine: true)).skip(1)) {
    final id = part.split('.').first;
    final body = part.split(RegExp(r'^## ', multiLine: true)).first;
    final sections = <Map<String, String>>[];
    for (final chunk in body.split(RegExp(r'^### ', multiLine: true)).skip(1)) {
      final lines = chunk.split('\n');
      final title = lessonHeading(lines.first);
      final content = <String>[];
      var math = false;
      for (final raw in lines.skip(1)) {
        final line = raw.trim();
        if (line == r'$$') {
          math = !math;
          continue;
        }
        if (math ||
            line.isEmpty ||
            line.startsWith('___') ||
            line.startsWith('[^') ||
            line.contains('http') ||
            line.startsWith('#') ||
            line.startsWith('---')) {
          continue;
        }
        if (line.startsWith('|') && line.contains('---') ||
            line.startsWith('| :--')) {
          continue;
        }
        final clean = cleanMarkdownText(
          line.replaceFirst(RegExp(r'^>\s*'), '').replaceAll('**', ''),
        );
        if (clean.isEmpty || clean.contains('\\') || clean.contains(r'$')) {
          continue;
        }
        if (clean.startsWith('|')) {
          content.add(
            clean
                .split('|')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .join('   ·   '),
          );
        } else {
          content.add(clean);
        }
      }
      if (content.isNotEmpty) {
        sections.add({'title': title, 'text': content.join('\n')});
      }
    }
    if (sections.isEmpty) throw StateError('Missing lesson $id');
    lessons[id] = sections;
  }
  if (lessons.length != 35) throw StateError('Reader needs 35 lessons');
  for (final (i, plan) in practicePlans.indexed) {
    lessons['${practiceStart + i}'] = [
      {'title': 'Цель занятия', 'text': plan.goal},
      if (i >= 70) ...[
        {
          'title': 'Подготовка',
          'text': 'Прочитайте опорные реплики. Выпишите по одному ключевому слову из каждой ситуации. Закройте перевод и используйте слова как план ответа на чувашском.',
        },
        {
          'title': 'Устное выступление',
          'text': i < 80
              ? 'Говорите минуту. Свяжите не менее четырёх реплик, уточните одну деталь и подведите итог.'
              : i < 90
              ? 'Говорите две минуты. Дайте две версии, подкрепите каждую примером. Ответьте на возражение, затем сформулируйте вывод.'
              : 'Говорите три минуты. Разграничьте факт и предположение, представьте чужую позицию без искажения, дайте контраргумент. Сожмите вывод до 30 секунд без потери оговорок.',
        },
        {
          'title': 'Самопроверка',
          'text': 'Оцените по одному баллу за каждый пункт: задача решена, переходы между мыслями понятны, формы времени согласованы, вывод следует из сказанного. Повторите слабый фрагмент. Ключи относятся к опорам, свободная часть допускает разные ответы.',
        },
      ],
      for (final id in plan.sources)
        ...lessons['$id']!
            .where(
              (s) =>
                  s['title'] != 'Результат' && s['text']!.contains('   ·   '),
            )
            .take(2),
      {
        'title': 'Самостоятельная речь',
        'text': i.isEven
            ? 'Выберите три разные модели и переведите каждую без подсказок. Сверьтесь с ключом и повторите через минуту.'
            : 'Прочитайте диалог за обоих участников. Затем закройте перевод, поменяйтесь ролями и восстановите реплики.',
      },
    ];
  }
  stdout.writeln('${lessons.values.expand((s) => s).length} study sections');
  await File('assets/db/reader.json').writeAsString(jsonEncode(lessons));
}

Iterable<ParsedLesson> _practiceLessons(ParsedSeedCourse course) sync* {
  for (final (i, plan) in practicePlans.indexed) {
    final id = practiceStart + i;
    final sources = translationScenes(id);
    final base = course.lessons.firstWhere((l) => l.id == plan.sources.first);
    final pairs = <SpeechBlock>[];
    final phrases = <ParsedPlf>[];
    final drills = <SpeechBlock>[];
    final seen = <String>{};
    for (final scene in sources) {
      final candidates = scene.blocks
          .expand(sentencePairs)
          .where((s) => !seen.contains(s.ru))
          .toSet()
          .toList();
      for (final s in candidates.take(3)) {
        if (!seen.add(s.ru)) continue;
        pairs.add(s);
        if (phrases.isEmpty || phrases.last.situationRu != scene.title) {
          phrases.add(
            ParsedPlf(
              situationRu: scene.title,
              formulaRu: s.ru,
              formulaCv: s.cv,
              exampleRu: s.ru,
              exampleCv: s.cv,
            ),
          );
        }
      }
      drills.addAll(scene.blocks.take(2));
    }
    final exercises = <ParsedExercise>[];
    for (final (type, items) in [
      (ExerciseType.onlyNew, i.isEven ? pairs : drills),
      (ExerciseType.drill, i.isEven ? drills : pairs),
    ]) {
      for (final item in items) {
        exercises.add(
          ParsedExercise(
            type: type,
            polarity: inferPolarity(item.ru, item.cv),
            promptRu: item.ru,
            answerCv: item.cv,
            orderIndex: exercises.length,
          ),
        );
      }
    }
    final summary = [for (final s in sources) s.blocks.last];
    yield ParsedLesson(
      id: id,
      moduleIndex: 8 + i ~/ 10,
      orderIndex: 36 + i,
      title: plan.title,
      level: i >= 90
          ? 'C1'
          : i >= 80
          ? 'B2'
          : i >= 70
          ? 'B1+'
          : base.level,
      nuances: [
        plan.goal,
        i.isEven
            ? 'Сначала переведите отдельные реплики, затем соедините их без паузы.'
            : 'Сначала произнесите связную реплику. При повторении восстановите отдельно каждую фразу.',
        ...base.nuances.take(1),
      ],
      grammarTextRu: summary.map((s) => s.ru).join('\n'),
      grammarLinesCv: summary.map((s) => s.cv).toList(),
      plfs: phrases,
      exercises: exercises,
      cards: const [],
    );
  }
}

Future<void> _insertCourse(
  AppDatabase db,
  ParsedSeedCourse course,
  List<ParsedDictionaryEntry> dictionary,
) async {
  var nextExerciseId = 0;
  var nextCardId = 0;

  await db.batch((b) {
    for (final lesson in [...course.lessons, ..._practiceLessons(course)]) {
      b.insert(
        db.lessons,
        LessonsCompanion.insert(
          id: Value(lesson.id),
          moduleIndex: lesson.moduleIndex,
          orderIndex: lesson.orderIndex,
          title: lesson.title,
          level: lesson.level,
          nuancesJson: Value(jsonEncode(lesson.nuances)),
          grammarTextRu: Value(lesson.grammarTextRu),
          grammarTextCvJson: Value(jsonEncode(lesson.grammarLinesCv)),
        ),
      );

      for (final plf in lesson.plfs) {
        b.insert(
          db.lessonPlfs,
          LessonPlfsCompanion.insert(
            lessonId: lesson.id,
            situationRu: plf.situationRu,
            formulaRu: plf.formulaRu,
            formulaCv: plf.formulaCv,
            exampleCv: plf.exampleCv,
            exampleRu: plf.exampleRu,
          ),
        );
      }

      final exerciseIds = <int, int>{};
      for (var i = 0; i < lesson.exercises.length; i++) {
        final ex = lesson.exercises[i];
        nextExerciseId++;
        exerciseIds[i] = nextExerciseId;
        b.insert(
          db.lessonExercises,
          LessonExercisesCompanion.insert(
            id: Value(nextExerciseId),
            lessonId: lesson.id,
            type: ex.type,
            polarity: Value(ex.polarity),
            promptRu: ex.promptRu,
            answerCv: ex.answerCv,
            orderIndex: ex.orderIndex,
            sourceKey: Value('l${lesson.id}_${ex.type.name}_${ex.orderIndex}'),
          ),
        );
      }

      for (var cIdx = 0; cIdx < lesson.cards.length; cIdx++) {
        final card = lesson.cards[cIdx];
        nextCardId++;
        final linkedExerciseId = card.exerciseOrderIndex == null
            ? null
            : exerciseIds[card.exerciseOrderIndex!];
        b.insert(
          db.studyCards,
          StudyCardsCompanion.insert(
            id: Value(nextCardId),
            lessonId: lesson.id,
            exerciseId: Value(linkedExerciseId),
            frontRu: card.frontRu,
            backCv: card.backCv,
            hintJson: Value(card.hintJson),
            sourceKey: Value('l${lesson.id}_card_$cIdx'),
          ),
        );
        b.insert(
          db.fsrsStates,
          FsrsStatesCompanion.insert(
            cardId: Value(nextCardId),
            state: CardState.learning,
            step: const Value(0),
            dueUtc: _initialDueUtc,
          ),
        );
      }
    }

    b.insertAll(db.humorTips, [
      for (final tip in kHumorTipsSeed)
        HumorTipsCompanion.insert(
          category: tip.category,
          jokeText: tip.jokeText,
          techniqueTag: tip.techniqueTag,
        ),
    ]);
    b.insertAll(db.dictionaryEntries, [
      for (final d in dictionary)
        DictionaryEntriesCompanion.insert(
          lemmaCv: d.lemmaCv,
          translationRu: d.translationRu,
          partOfSpeech: Value(d.partOfSpeech),
          exampleCv: Value(d.exampleCv),
        ),
    ]);
    b.insert(
      db.appMeta,
      AppMetaCompanion.insert(
        key: kSeedContentVersionKey,
        value: kBundledSeedContentVersion,
      ),
    );
  });

  for (final d in dictionary) {
    await db.customStatement(
      'INSERT INTO dictionary_fts(lemma_cv, translation_ru, example_cv) '
      'VALUES (?, ?, ?)',
      [d.lemmaCv, d.translationRu, d.exampleCv ?? ''],
    );
  }
}

void _validateParsedCourse(ParsedSeedCourse course) {
  if (course.lessons.length != 42) {
    throw StateError(
      'Expected 42 lessons (35 + 7 checkpoints), got ${course.lessons.length}',
    );
  }
  final regularIds = <int>[];
  final checkpointIds = <int>[];
  for (final l in course.lessons) {
    if (l.id <= kModuleCheckpointIdBase) {
      regularIds.add(l.id);
    } else {
      checkpointIds.add(l.id);
      final onlyNewCount = l.exercises
          .where((e) => e.type == ExerciseType.onlyNew)
          .length;
      if (onlyNewCount < 12) {
        throw StateError(
          'Checkpoint ${l.id} has only $onlyNewCount onlyNew exercises (expected >= 12)',
        );
      }
    }
    if (l.plfs.isEmpty) {
      throw StateError('Lesson ${l.id} has no PLFs');
    }
    if (!l.exercises.any((e) => e.type == ExerciseType.onlyNew)) {
      throw StateError('Lesson ${l.id} has no onlyNew exercises');
    }
    if (l.cards.isEmpty) {
      throw StateError('Lesson ${l.id} has no study cards');
    }
    if (l.nuances.length < 2) {
      throw StateError('Lesson ${l.id} has fewer than 2 nuances');
    }
    final ruLines = l.grammarTextRu
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .length;
    if (ruLines == 0 || ruLines != l.grammarLinesCv.length) {
      throw StateError(
        'Lesson ${l.id} grammar line mismatch: ru=$ruLines cv=${l.grammarLinesCv.length}',
      );
    }

    final allTexts = <String>[
      l.title,
      ...l.nuances,
      l.grammarTextRu,
      ...l.grammarLinesCv,
      for (final p in l.plfs) ...[
        p.situationRu,
        p.formulaRu,
        p.formulaCv,
        p.exampleCv,
        p.exampleRu,
      ],
      for (final e in l.exercises) ...[e.promptRu, e.answerCv],
      for (final c in l.cards) ...[c.frontRu, c.backCv],
    ];
    for (final text in allTexts) {
      if (hasForbiddenChuvashLookalikes(text)) {
        throw StateError(
          'Forbidden Chuvash lookalike in lesson ${l.id}: $text',
        );
      }
    }
  }
  if (regularIds.length != 35 ||
      !List.generate(35, (i) => i + 1).every(regularIds.contains)) {
    throw StateError('Missing regular lessons 1..35: $regularIds');
  }
  if (checkpointIds.length != 7 ||
      !List.generate(
        7,
        (i) => kModuleCheckpointIdBase + i + 1,
      ).every(checkpointIds.contains)) {
    throw StateError('Missing module checkpoints 101..107: $checkpointIds');
  }
}

void _validateDictionary(List<ParsedDictionaryEntry> entries) {
  if (entries.length < 80) {
    throw StateError(
      'Expected at least 80 verified dictionary entries, got ${entries.length}',
    );
  }
  for (final e in entries) {
    if (e.lemmaCv.isEmpty || e.translationRu.isEmpty) {
      throw StateError('Empty dictionary entry: ${e.lemmaCv}');
    }
    if (hasForbiddenChuvashLookalikes(e.lemmaCv) ||
        hasForbiddenChuvashLookalikes(e.translationRu) ||
        (e.exampleCv != null && hasForbiddenChuvashLookalikes(e.exampleCv!))) {
      throw StateError(
        'Forbidden Chuvash lookalike in dictionary entry: ${e.lemmaCv}',
      );
    }
  }
}
