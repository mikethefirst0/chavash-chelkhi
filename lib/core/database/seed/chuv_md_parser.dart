import 'dart:convert';

import '../tables.dart';
import 'chuvash_normalizer.dart';

class ParsedPlf {
  const ParsedPlf({
    required this.situationRu,
    required this.formulaRu,
    required this.formulaCv,
    required this.exampleCv,
    required this.exampleRu,
  });

  final String situationRu;
  final String formulaRu;
  final String formulaCv;
  final String exampleCv;
  final String exampleRu;
}

class ParsedExercise {
  const ParsedExercise({
    required this.type,
    required this.polarity,
    required this.promptRu,
    required this.answerCv,
    required this.orderIndex,
  });

  final ExerciseType type;
  final Polarity? polarity;
  final String promptRu;
  final String answerCv;
  final int orderIndex;
}

class ParsedCard {
  const ParsedCard({
    required this.frontRu,
    required this.backCv,
    required this.hintJson,
    this.exerciseOrderIndex,
  });

  final String frontRu;
  final String backCv;
  final String hintJson;

  /// Index inside [ParsedLesson.exercises] when derived from an exercise.
  final int? exerciseOrderIndex;
}

class ParsedLesson {
  const ParsedLesson({
    required this.id,
    required this.moduleIndex,
    required this.orderIndex,
    required this.title,
    required this.level,
    required this.nuances,
    required this.grammarTextRu,
    required this.grammarLinesCv,
    required this.plfs,
    required this.exercises,
    required this.cards,
  });

  final int id;
  final int moduleIndex;
  final int orderIndex;
  final String title;
  final String level;
  final List<String> nuances;
  final String grammarTextRu;
  final List<String> grammarLinesCv;
  final List<ParsedPlf> plfs;
  final List<ParsedExercise> exercises;
  final List<ParsedCard> cards;
}

class ParsedSeedCourse {
  const ParsedSeedCourse({required this.lessons});

  final List<ParsedLesson> lessons;
}

class _Subsection {
  _Subsection(this.title, this.lines);

  final String title;
  final List<String> lines;
}

class _MarkdownTable {
  const _MarkdownTable({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<String>> rows;
}

const int kModuleCheckpointIdBase = 100;

final _lessonHeaderRe = RegExp(r'^## Урок (\d+)\.\s*(.+)$');
final _stopSectionRe = RegExp(
  r'^## (?:Урок \d+|Итоговая|Сводная|Аудио|Контроль|План)|^# ',
);
final _h2HeaderRe = RegExp(r'^##\s+(.+)$');
final _subHeaderRe = RegExp(r'^###\s+(.+)$');
final _tableSepRe = RegExp(r'^\|\s*:?-{2,}:?\s*\|');
final _footnoteDefRe = RegExp(r'^\[\^[^\]]+\]:');
final _numberedKeyRe = RegExp(r'^(\d+)\.\s+(.+)$');

String _levelForModule(int moduleIndex) => switch (moduleIndex) {
  1 => 'A0',
  2 || 3 => 'A1',
  4 || 5 => 'A2',
  _ => 'B1',
};

Polarity inferPolarity(String promptRu, String answerCv) {
  final cv = answerCv.trim();
  final ru = promptRu.trim();
  if (cv.endsWith('?') || ru.endsWith('?')) return Polarity.question;
  final lower = cv.toLowerCase();
  if (RegExp(r'(^|\s)(мар|ҫук|ан)(\s|[.!?,]|$)').hasMatch(lower) ||
      RegExp(
        r'(маст|мест|марӑ|мерӗ|масть|месть|мас|мес)(ӑп|ӗп|ӑн|ӗн|тӑп|тӗп|тӑн|тӗн|ть|р|рӗ|рӑм|рӗм|рӑн|рӗн)?[.!]?$',
      ).hasMatch(lower)) {
    return Polarity.negative;
  }
  return Polarity.affirmative;
}

/// Deterministically parses all 35 lessons and 7 module checkpoints from `docs/Chuv.md`.
ParsedSeedCourse parseChuvMd(String markdown) {
  final lines = markdown.split(RegExp(r'\r?\n'));
  final lessons = <ParsedLesson>[];
  final seenGlobalCardBacks = <String>{};

  var i = 0;
  while (i < lines.length) {
    final match = _lessonHeaderRe.firstMatch(lines[i].trim());
    if (match == null) {
      i++;
      continue;
    }
    final lessonNum = int.parse(match.group(1)!);
    final rawTitle = match.group(2)!;
    i++;

    final body = <String>[];
    while (i < lines.length && !_stopSectionRe.hasMatch(lines[i].trim())) {
      body.add(lines[i]);
      i++;
    }

    final parsedLesson = _parseLesson(lessonNum, rawTitle, body);
    lessons.add(parsedLesson);
    for (final c in parsedLesson.cards) {
      seenGlobalCardBacks.add(_dedupKey(c.backCv));
    }

    if (lessonNum % 5 == 0) {
      final moduleIndex = lessonNum ~/ 5;
      final trailerLines = <String>[];
      while (i < lines.length) {
        final trimmed = lines[i].trim();
        if (_lessonHeaderRe.hasMatch(trimmed) ||
            trimmed.startsWith('# ') ||
            trimmed.startsWith('## План')) {
          break;
        }
        trailerLines.add(lines[i]);
        i++;
      }
      lessons.add(
        _parseModuleCheckpoint(moduleIndex, trailerLines, seenGlobalCardBacks),
      );
    }
  }

  return ParsedSeedCourse(lessons: lessons);
}

ParsedLesson _parseLesson(int lessonNum, String rawTitle, List<String> body) {
  final moduleIndex = ((lessonNum - 1) ~/ 5) + 1;
  final level = _levelForModule(moduleIndex);
  final title = cleanMarkdownText(rawTitle);
  final subsections = _splitSubsections(body);

  final onlyNew = <ParsedExercise>[];
  final drills = <ParsedExercise>[];
  final plfs = <ParsedPlf>[];
  final seenPlfKeys = <String>{};
  final seenDrillKeys = <String>{};

  void addPlf(ParsedPlf plf) {
    final key = _dedupKey(plf.exampleCv);
    if (key.isEmpty || plf.exampleRu.isEmpty) return;
    if (seenPlfKeys.add(key)) plfs.add(plf);
  }

  void addDrill(String prompt, String answer, {Polarity? polarity}) {
    final p = cleanMarkdownText(prompt);
    final a = cleanMarkdownText(answer);
    if (p.isEmpty || a.isEmpty) return;
    final key = '$p||${_dedupKey(a)}';
    if (seenDrillKeys.add(key)) {
      drills.add(
        ParsedExercise(
          type: ExerciseType.drill,
          polarity: polarity ?? inferPolarity(p, a),
          promptRu: p,
          answerCv: a,
          orderIndex: 0,
        ),
      );
    }
  }

  for (final sub in subsections) {
    final subTitle = lessonHeading(sub.title);
    final lowerTitle = subTitle.toLowerCase();
    final tables = _extractTables(sub.lines);

    if (lowerTitle.contains('упражнение')) {
      for (final table in tables) {
        if (table.headers.length < 2) continue;
        for (final row in table.rows) {
          if (row.length < 2) continue;
          final prompt = cleanMarkdownText(row[0]);
          final answer = cleanMarkdownText(row[1]);
          if (prompt.isEmpty || answer.isEmpty) continue;
          onlyNew.add(
            ParsedExercise(
              type: ExerciseType.onlyNew,
              polarity: inferPolarity(prompt, answer),
              promptRu: prompt,
              answerCv: answer,
              orderIndex: onlyNew.length,
            ),
          );
        }
      }
      continue;
    }

    if (lowerTitle.contains('домашняя тренировка') ||
        lowerTitle.contains('самостоятельная')) {
      continue;
    }

    // Extract PLFs and Drills from tables in non-exercise subsections.
    for (final table in tables) {
      _processContentTable(
        subTitle: subTitle,
        table: table,
        addPlf: addPlf,
        addDrill: addDrill,
      );
    }

    // Extract transformation drills and phrase pairs from blockquotes.
    for (final block in _extractBlockquotes(sub.lines)) {
      if (block.length == 2 &&
          !block[0].startsWith('—') &&
          _looksChuvash(block[0]) &&
          !_looksChuvash(block[1])) {
        addPlf(
          ParsedPlf(
            situationRu: subTitle.isEmpty ? title : subTitle,
            formulaRu: block[1],
            formulaCv: block[0],
            exampleCv: block[0],
            exampleRu: block[1],
          ),
        );
      }
      for (final line in block) {
        final arrowMatch = RegExp(r'^(.+?)\s*[→↔]\s*(.+)$').firstMatch(line);
        if (arrowMatch != null) {
          final left = cleanMarkdownText(arrowMatch.group(1)!);
          final right = cleanMarkdownText(arrowMatch.group(2)!);
          if (left.isNotEmpty && right.isNotEmpty && _looksChuvash(right)) {
            addDrill(left, right);
          }
          continue;
        }
        if (!line.startsWith('—') && line.contains(' — ')) {
          final (left, right) = _splitDashPair(line);
          if (left.isNotEmpty &&
              right.isNotEmpty &&
              _looksChuvash(left) &&
              !_looksChuvash(right)) {
            addPlf(
              ParsedPlf(
                situationRu: subTitle.isEmpty ? title : subTitle,
                formulaRu: right,
                formulaCv: left,
                exampleCv: left,
                exampleRu: right,
              ),
            );
          }
        }
      }
    }
  }

  // Fallback / supplement PLFs from onlyNew if fewer than 2 PLFs were found.
  if (plfs.length < 2) {
    for (final ex in onlyNew) {
      addPlf(
        ParsedPlf(
          situationRu: title,
          formulaRu: ex.promptRu,
          formulaCv: ex.answerCv,
          exampleCv: ex.answerCv,
          exampleRu: ex.promptRu,
        ),
      );
    }
  }

  // Prefer multi-word sentences for PLFs and cap at 14 per lesson.
  final sortedPlfs = [
    ...plfs.where((p) => p.exampleCv.contains(' ')),
    ...plfs.where((p) => !p.exampleCv.contains(' ')),
  ].take(14).toList();

  // Order exercises: onlyNew first, then drills (capped at 12 drills).
  final cappedDrills = drills.take(12).toList();
  final exercises = <ParsedExercise>[];
  var order = 0;
  for (final e in onlyNew) {
    exercises.add(
      ParsedExercise(
        type: e.type,
        polarity: e.polarity,
        promptRu: e.promptRu,
        answerCv: e.answerCv,
        orderIndex: order++,
      ),
    );
  }
  for (final d in cappedDrills) {
    exercises.add(
      ParsedExercise(
        type: d.type,
        polarity: d.polarity,
        promptRu: d.promptRu,
        answerCv: d.answerCv,
        orderIndex: order++,
      ),
    );
  }

  // Grammar text: prefer paired CV/RU dialogue or story blockquotes.
  final (grammarLinesRu, grammarLinesCv) = _extractGrammarDialogue(
    subsections,
    onlyNew,
    sortedPlfs,
  );

  // Nuances: 3–4 short Russian sentences from Результат and prose paragraphs.
  final nuances = _extractNuances(subsections);

  // Build StudyCards per DECISIONS.md Branch 1:
  // onlyNew + PLFs + key drills (target ~15-20 cards per lesson, max 20).
  final cards = _buildStudyCards(exercises, sortedPlfs);

  return ParsedLesson(
    id: lessonNum,
    moduleIndex: moduleIndex,
    orderIndex: lessonNum,
    title: title,
    level: level,
    nuances: nuances,
    grammarTextRu: grammarLinesRu.join('\n'),
    grammarLinesCv: grammarLinesCv,
    plfs: sortedPlfs,
    exercises: exercises,
    cards: cards,
  );
}

String lessonHeading(String raw) {
  final heading = cleanMarkdownText(raw)
      .replaceFirst(RegExp(r'^\d+[.)]\s+'), '');
  return switch (heading) {
    'Первая речевая модель' => 'Как спросить и назвать предмет',
    'Активные слова' => 'Слова урока',
    'Основная матрица' || 'Матрица урока' => 'Основные фразы',
    _ => heading,
  };
}

List<_Subsection> _splitSubsections(List<String> body) {
  final result = <_Subsection>[];
  var currentTitle = '';
  var currentLines = <String>[];

  for (final line in body) {
    final m = _subHeaderRe.firstMatch(line.trim());
    if (m != null) {
      if (currentTitle.isNotEmpty || currentLines.isNotEmpty) {
        result.add(_Subsection(currentTitle, currentLines));
      }
      currentTitle = m.group(1)!;
      currentLines = <String>[];
    } else {
      currentLines.add(line);
    }
  }
  if (currentTitle.isNotEmpty || currentLines.isNotEmpty) {
    result.add(_Subsection(currentTitle, currentLines));
  }
  return result;
}

List<_MarkdownTable> _extractTables(List<String> lines) {
  final tables = <_MarkdownTable>[];
  var i = 0;
  while (i + 1 < lines.length) {
    final headerLine = lines[i].trim();
    final sepLine = lines[i + 1].trim();
    if (headerLine.startsWith('|') && _tableSepRe.hasMatch(sepLine)) {
      final headers = _splitTableRow(headerLine);
      final rows = <List<String>>[];
      i += 2;
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        final row = _splitTableRow(lines[i].trim());
        if (row.isNotEmpty) rows.add(row);
        i++;
      }
      tables.add(_MarkdownTable(headers: headers, rows: rows));
    } else {
      i++;
    }
  }
  return tables;
}

List<String> _splitTableRow(String line) {
  var trimmed = line.trim();
  if (trimmed.startsWith('|')) trimmed = trimmed.substring(1);
  if (trimmed.endsWith('|')) trimmed = trimmed.substring(0, trimmed.length - 1);
  return trimmed.split('|').map((c) => cleanMarkdownText(c)).toList();
}

void _processContentTable({
  required String subTitle,
  required _MarkdownTable table,
  required void Function(ParsedPlf) addPlf,
  required void Function(String prompt, String answer, {Polarity? polarity})
  addDrill,
}) {
  if (table.headers.length < 2 || table.rows.isEmpty) return;
  final h0 = table.headers[0].toLowerCase();
  final h1 = table.headers[1].toLowerCase();
  final h2 = table.headers.length > 2 ? table.headers[2].toLowerCase() : '';

  // Skip Lesson 1 phonetic alphabet table.
  if (h0 == 'буква') return;

  // 2-column tables
  if (table.headers.length == 2) {
    if (_isRuHeader(h0) && _isCvHeader(h1)) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        final (cv, ru) = _splitDashPair(row[1], fallbackRu: row[0]);
        addPlf(
          ParsedPlf(
            situationRu: row[0] == ru ? subTitle : row[0],
            formulaRu: ru,
            formulaCv: cv,
            exampleCv: cv,
            exampleRu: ru,
          ),
        );
      }
      return;
    }
    if (_isCvHeader(h0) && _isRuHeader(h1)) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        addPlf(
          ParsedPlf(
            situationRu: subTitle,
            formulaRu: row[1],
            formulaCv: row[0],
            exampleCv: row[0],
            exampleRu: row[1],
          ),
        );
      }
      return;
    }
    if (h0 == 'элемент' && h1 == 'функция') {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        addPlf(
          ParsedPlf(
            situationRu: subTitle,
            formulaRu: row[1],
            formulaCv: row[0],
            exampleCv: row[0],
            exampleRu: row[1],
          ),
        );
      }
      return;
    }
    if ((h0 == 'побуждение' && h1 == 'запрет') ||
        (h0 == 'утверждение' && h1 == 'отрицание')) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        final (leftCv, leftRu) = _splitDashPair(row[0]);
        final (rightCv, rightRu) = _splitDashPair(row[1]);
        if (leftCv.isNotEmpty && leftRu.isNotEmpty) {
          addPlf(
            ParsedPlf(
              situationRu: table.headers[0],
              formulaRu: leftRu,
              formulaCv: leftCv,
              exampleCv: leftCv,
              exampleRu: leftRu,
            ),
          );
        }
        if (rightCv.isNotEmpty && rightRu.isNotEmpty) {
          addPlf(
            ParsedPlf(
              situationRu: table.headers[1],
              formulaRu: rightRu,
              formulaCv: rightCv,
              exampleCv: rightCv,
              exampleRu: rightRu,
            ),
          );
        }
        if (leftCv.isNotEmpty && rightCv.isNotEmpty) {
          final targetLabel = h1 == 'запрет' ? 'запрет' : 'отрицание';
          addDrill(
            '$leftCv → $targetLabel',
            rightCv,
            polarity: Polarity.negative,
          );
        }
      }
      return;
    }
    if (h0 == 'одному на «ты»' && h1.contains('вы')) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        addDrill('${row[0]} (на «вы»)', row[1], polarity: Polarity.affirmative);
      }
      return;
    }
    if (h0.contains('сейчас') && h1.contains('прошлом')) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        addDrill('${row[0]} (в прошлом)', row[1]);
      }
      return;
    }
    if (h0.contains('обычное') && h1.contains('возможность')) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        addDrill('${row[0]} (возможность)', row[1]);
      }
      return;
    }
    if (h0 == 'основа' ||
        h0 == 'действие' &&
            (h1.contains('форм') || h1.contains('необходимо'))) {
      for (final row in table.rows) {
        if (row.length < 2) continue;
        addDrill('${row[0]} ($h1)', row[1]);
      }
      return;
    }
    // Paired `CV — RU | CV — RU` contrast tables (e.g. Местонахождение | Движение)
    for (final row in table.rows) {
      if (row.length < 2) continue;
      if (row[0].contains(' — ')) {
        final (cv, ru) = _splitDashPair(row[0]);
        addPlf(
          ParsedPlf(
            situationRu: table.headers[0],
            formulaRu: ru,
            formulaCv: cv,
            exampleCv: cv,
            exampleRu: ru,
          ),
        );
      }
      if (row[1].contains(' — ')) {
        final (cv, ru) = _splitDashPair(row[1]);
        addPlf(
          ParsedPlf(
            situationRu: table.headers[1],
            formulaRu: ru,
            formulaCv: cv,
            exampleCv: cv,
            exampleRu: ru,
          ),
        );
      }
    }
    return;
  }

  // 3+ column tables
  if (h0 == 'утверждение' && h1 == 'вопрос' && h2 == 'отрицание') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      addDrill('${row[0]} → вопрос', row[1], polarity: Polarity.question);
      addDrill('${row[0]} → отрицание', row[2], polarity: Polarity.negative);
    }
    return;
  }
  if (h0 == 'утверждение' && h1 == 'отрицание' && h2.contains('перевод')) {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      addPlf(
        ParsedPlf(
          situationRu: 'Отрицание действия',
          formulaRu: row[2],
          formulaCv: row[1],
          exampleCv: row[1],
          exampleRu: row[2],
        ),
      );
      addDrill('${row[0]} → отрицание', row[1], polarity: Polarity.negative);
    }
    return;
  }
  if (h0 == 'сообщение' && h1 == 'просьба' && h2 == 'запрет') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      addDrill('${row[0]} → просьба', row[1], polarity: Polarity.affirmative);
      addDrill('${row[0]} → запрет', row[2], polarity: Polarity.negative);
    }
    return;
  }
  if (h0 == 'место' && h1 == 'где?' && h2 == 'куда?') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      final (cvWhere, ruWhere) = _splitDashPair(row[1]);
      final (cvTo, ruTo) = _splitDashPair(row[2]);
      addPlf(
        ParsedPlf(
          situationRu: '${row[0]}: где?',
          formulaRu: ruWhere,
          formulaCv: cvWhere,
          exampleCv: cvWhere,
          exampleRu: ruWhere,
        ),
      );
      addPlf(
        ParsedPlf(
          situationRu: '${row[0]}: куда?',
          formulaRu: ruTo,
          formulaCv: cvTo,
          exampleCv: cvTo,
          exampleRu: ruTo,
        ),
      );
    }
    return;
  }
  if (h0 == 'количество' &&
      (h1 == 'чувашский' || h1.contains('форма')) &&
      h2 == 'пример') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      final (cv, ru) = _splitDashPair(row[2], fallbackRu: row[0]);
      addPlf(
        ParsedPlf(
          situationRu: subTitle,
          formulaRu: row[0],
          formulaCv: row[1],
          exampleCv: cv,
          exampleRu: ru,
        ),
      );
    }
    return;
  }
  if (h0 == 'смысл' && h1 == 'утверждение' && h2 == 'отрицание') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      final (posCv, posRu) = _splitDashPair(row[1], fallbackRu: row[0]);
      final (negCv, negRu) = _splitDashPair(row[2], fallbackRu: row[0]);
      if (posCv.isNotEmpty) {
        addPlf(
          ParsedPlf(
            situationRu: row[0],
            formulaRu: posRu,
            formulaCv: posCv,
            exampleCv: posCv,
            exampleRu: posRu,
          ),
        );
      }
      if (negCv.isNotEmpty) {
        addPlf(
          ParsedPlf(
            situationRu: '${row[0]} (отрицание)',
            formulaRu: negRu,
            formulaCv: negCv,
            exampleCv: negCv,
            exampleRu: negRu,
          ),
        );
      }
      if (posCv.isNotEmpty && negCv.isNotEmpty) {
        addDrill('$posCv → отрицание', negCv, polarity: Polarity.negative);
      }
    }
    return;
  }
  if (h0 == 'участник' || h0 == 'действие' || h0 == 'значение') {
    for (final row in table.rows) {
      for (var c = 1; c < row.length && c < table.headers.length; c++) {
        if (row[0].isEmpty || row[c].isEmpty) continue;
        addDrill('${row[0]} (${table.headers[c]})', row[c]);
      }
    }
    return;
  }
  if (h1 == 'чувашский' && h2 == 'русский') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      addPlf(
        ParsedPlf(
          situationRu: row[0],
          formulaRu: row[2],
          formulaCv: row[1],
          exampleCv: row[1],
          exampleRu: row[2],
        ),
      );
    }
    return;
  }
  if (h0 == 'исходное слово' && h1 == 'новая форма' && h2 == 'значение') {
    for (final row in table.rows) {
      if (row.length < 3) continue;
      addPlf(
        ParsedPlf(
          situationRu: subTitle,
          formulaRu: row[2],
          formulaCv: '${row[0]} → ${row[1]}',
          exampleCv: row[1],
          exampleRu: row[2],
        ),
      );
    }
    return;
  }
  if (h0 == 'исходное слово') {
    for (final row in table.rows) {
      for (var c = 1; c < row.length && c < table.headers.length; c++) {
        if (row[0].isEmpty || row[c].isEmpty) continue;
        addDrill('${row[0]} (${table.headers[c]})', row[c]);
      }
    }
  }
}

bool _isRuHeader(String h) => const {
  'русский',
  'смысл',
  'задача',
  'ситуация',
  'вопрос / ответ',
  'русский смысл',
  'коммуникативная задача',
  'что отрицаем',
  'перевод',
  'значение',
  'значение в этих моделях',
  'число',
}.contains(h);

bool _isCvHeader(String h) =>
    h == 'чувашский' ||
    h == 'реплика' ||
    h == 'чувашская реплика' ||
    h == 'чувашская модель' ||
    h == 'пример' ||
    h == 'форма' ||
    h == 'модель' ||
    h == 'фраза';

(String, String) _splitDashPair(String raw, {String? fallbackRu}) {
  final idx = raw.indexOf(' — ');
  if (idx != -1) {
    final left = raw.substring(0, idx).trim();
    final right = raw.substring(idx + 3).trim();
    return (left, right);
  }
  return (raw.trim(), (fallbackRu ?? raw).trim());
}

List<List<String>> _extractBlockquotes(List<String> lines) {
  final blocks = <List<String>>[];
  var current = <String>[];
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.startsWith('>')) {
      final text = cleanMarkdownText(trimmed.substring(1));
      if (text.isNotEmpty) current.add(text);
    } else if (current.isNotEmpty) {
      blocks.add(current);
      current = <String>[];
    }
  }
  if (current.isNotEmpty) blocks.add(current);
  return blocks;
}

(List<String>, List<String>) _extractGrammarDialogue(
  List<_Subsection> subsections,
  List<ParsedExercise> onlyNew,
  List<ParsedPlf> plfs,
) {
  for (final sub in subsections) {
    final blocks = _extractBlockquotes(sub.lines);
    if (blocks.length >= 2) {
      // Find first pair of blockquotes with equal line count >= 2 where the
      // first block looks Chuvash (starts with dialogue dash or Chuvash words)
      // and the second block is its Russian translation.
      for (var b = 0; b + 1 < blocks.length; b++) {
        final first = blocks[b];
        final second = blocks[b + 1];
        if (first.length >= 2 &&
            first.length == second.length &&
            _looksChuvash(first.join(' ')) &&
            !_looksChuvash(second.join(' '))) {
          return (second, first);
        }
      }
    }
  }

  // Fallback for lessons without a standalone dialogue: pair verbatim
  // full-sentence items from onlyNew and PLFs (1:1 aligned).
  final ru = <String>[];
  final cv = <String>[];
  final seen = <String>{};

  for (final ex in onlyNew) {
    if (seen.add(_dedupKey(ex.answerCv))) {
      ru.add(ex.promptRu);
      cv.add(ex.answerCv);
    }
  }
  for (final p in plfs) {
    if (ru.length >= 8) break;
    if (p.exampleCv.contains(' ') && seen.add(_dedupKey(p.exampleCv))) {
      ru.add(p.exampleRu);
      cv.add(p.exampleCv);
    }
  }
  return (ru, cv);
}

List<String> _extractNuances(List<_Subsection> subsections) {
  final nuances = <String>[];
  var inMath = false;

  for (final sub in subsections) {
    final lower = sub.title.toLowerCase();
    if (lower.contains('домашняя') ||
        lower.contains('упражнение') ||
        lower.contains('самостоятельная')) {
      continue;
    }
    for (final raw in sub.lines) {
      final t = raw.trim();
      if (t.startsWith(r'$$')) {
        inMath = !inMath;
        continue;
      }
      if (inMath ||
          t.isEmpty ||
          t.startsWith('|') ||
          t.startsWith('>') ||
          t.startsWith('-') ||
          RegExp(r'^\d+\.').hasMatch(t) ||
          t.startsWith('_')) {
        continue;
      }
      final cleaned = cleanMarkdownText(t);
      if (cleaned.length < 25 || cleaned.length > 260) continue;
      if (cleaned.endsWith(':')) continue;
      if (!nuances.contains(cleaned)) {
        nuances.add(cleaned);
        if (nuances.length >= 4) return nuances;
      }
    }
  }
  return nuances;
}

List<ParsedCard> _buildStudyCards(
  List<ParsedExercise> exercises,
  List<ParsedPlf> plfs,
) {
  final cards = <ParsedCard>[];
  final seenBack = <String>{};

  // 1. All onlyNew exercises become FSRS cards.
  for (var i = 0; i < exercises.length; i++) {
    final ex = exercises[i];
    if (ex.type != ExerciseType.onlyNew) continue;
    final key = _dedupKey(ex.answerCv);
    if (seenBack.add(key)) {
      cards.add(
        ParsedCard(
          frontRu: ex.promptRu,
          backCv: ex.answerCv,
          hintJson: jsonEncode({
            'tokens': ex.answerCv.split(' '),
            'source': 'only_new',
          }),
          exerciseOrderIndex: i,
        ),
      );
    }
  }

  // 2. PLF examples not already covered.
  for (final plf in plfs) {
    if (cards.length >= 20) break;
    final key = _dedupKey(plf.exampleCv);
    if (seenBack.add(key)) {
      cards.add(
        ParsedCard(
          frontRu: plf.exampleRu,
          backCv: plf.exampleCv,
          hintJson: jsonEncode({
            'tokens': plf.exampleCv.split(' '),
            'source': 'plf',
            'situation': plf.situationRu,
          }),
        ),
      );
    }
  }

  // 3. Key drill transformations up to 20 cards per lesson.
  for (var i = 0; i < exercises.length; i++) {
    if (cards.length >= 20) break;
    final ex = exercises[i];
    if (ex.type != ExerciseType.drill) continue;
    final key = _dedupKey(ex.answerCv);
    if (seenBack.add(key)) {
      cards.add(
        ParsedCard(
          frontRu: ex.promptRu,
          backCv: ex.answerCv,
          hintJson: jsonEncode({
            'tokens': ex.answerCv.split(' '),
            'source': 'drill',
          }),
          exerciseOrderIndex: i,
        ),
      );
    }
  }

  return cards;
}

bool _looksChuvash(String s) {
  final lower = s.toLowerCase();
  return RegExp(r'[ӑӗӳҫ]').hasMatch(lower) ||
      RegExp(
        r'\b(ку|мӗн|кӗнеке|сӗтел|кӑранташ|эпӗ|эсӗ|вӑл|эпир|эсир|вӗсем|пур|ҫук|мар|килте|киле|шкул|хула|вула|ӗҫле|ҫыр|каят|пурӑн|пӗлет|пултарат|юрать|кӗр|тух|вулавӑш)\b',
      ).hasMatch(lower);
}

String _dedupKey(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'[.!?]+$'), '');

class _H2Section {
  _H2Section(this.title, this.lines);

  final String title;
  final List<String> lines;
}

List<_H2Section> _splitH2Sections(List<String> lines) {
  final sections = <_H2Section>[];
  var currentTitle = '';
  var currentLines = <String>[];

  for (final raw in lines) {
    final trimmed = raw.trim();
    if (_footnoteDefRe.hasMatch(trimmed) ||
        trimmed.startsWith('<span') ||
        trimmed.startsWith('<div') ||
        trimmed == '---' ||
        trimmed.startsWith('___')) {
      continue;
    }
    final m = _h2HeaderRe.firstMatch(trimmed);
    if (m != null) {
      if (currentTitle.isNotEmpty || currentLines.isNotEmpty) {
        sections.add(_H2Section(currentTitle, currentLines));
      }
      currentTitle = cleanMarkdownText(m.group(1)!);
      currentLines = <String>[];
    } else {
      currentLines.add(raw);
    }
  }
  if (currentTitle.isNotEmpty || currentLines.isNotEmpty) {
    sections.add(_H2Section(currentTitle, currentLines));
  }
  return sections;
}

ParsedLesson _parseModuleCheckpoint(
  int moduleIndex,
  List<String> trailerLines,
  Set<String> seenGlobalCardBacks,
) {
  final checkpointId = kModuleCheckpointIdBase + moduleIndex;
  final level = _levelForModule(moduleIndex);
  final startLesson = moduleIndex * 5 - 4;
  final endLesson = moduleIndex * 5;
  final title = 'Итоговая проверка: уроки $startLesson–$endLesson';

  final h2Sections = _splitH2Sections(trailerLines);
  final allSubsections = <_Subsection>[];
  final onlyNew = <ParsedExercise>[];
  final drills = <ParsedExercise>[];
  final plfs = <ParsedPlf>[];
  final seenPlfKeys = <String>{};
  final seenDrillKeys = <String>{};
  final extraNuances = <String>[];

  void addPlf(ParsedPlf plf) {
    final key = _dedupKey(plf.exampleCv);
    if (key.isEmpty || plf.exampleRu.isEmpty) return;
    if (seenPlfKeys.add(key)) plfs.add(plf);
  }

  void addDrill(String prompt, String answer, {Polarity? polarity}) {
    final p = cleanMarkdownText(prompt);
    final a = cleanMarkdownText(answer);
    if (p.isEmpty || a.isEmpty) return;
    final key = '$p||${_dedupKey(a)}';
    if (seenDrillKeys.add(key)) {
      drills.add(
        ParsedExercise(
          type: ExerciseType.drill,
          polarity: polarity ?? inferPolarity(p, a),
          promptRu: p,
          answerCv: a,
          orderIndex: 0,
        ),
      );
    }
  }

  for (final sec in h2Sections) {
    final lowerH2 = sec.title.toLowerCase();
    final subs = _splitSubsections(sec.lines);
    allSubsections.addAll(subs);

    if (lowerH2.contains('итоговая проверка')) {
      final promptsByNum = <int, String>{};
      final answersByNum = <int, String>{};

      for (final sub in subs) {
        final subLower = sub.title.toLowerCase();
        if (subLower.contains('ключ')) {
          for (final raw in sub.lines) {
            final m = _numberedKeyRe.firstMatch(raw.trim());
            if (m != null) {
              final num = int.parse(m.group(1)!);
              final ans = cleanMarkdownText(m.group(2)!);
              if (ans.isNotEmpty) answersByNum[num] = ans;
            }
          }
        } else if (subLower.contains('как оценивать')) {
          for (final table in _extractTables(sub.lines)) {
            for (final row in table.rows) {
              if (row.length < 3) continue;
              extraNuances.add('${row[0]}: ${row[1]} (${row[2]})');
              addPlf(
                ParsedPlf(
                  situationRu: row[0],
                  formulaRu: row[1],
                  formulaCv: row[2],
                  exampleCv: row[2],
                  exampleRu: row[1],
                ),
              );
            }
          }
        } else {
          for (final table in _extractTables(sub.lines)) {
            for (final row in table.rows) {
              if (row.length < 2) continue;
              final num = int.tryParse(row[0].trim());
              final prompt = cleanMarkdownText(row[1]);
              if (num != null && prompt.isNotEmpty) {
                promptsByNum[num] = prompt;
              }
            }
          }
        }
      }

      final nums = promptsByNum.keys.toList()..sort();
      for (final num in nums) {
        final prompt = promptsByNum[num]!;
        final answer = answersByNum[num];
        if (answer == null || answer.isEmpty) continue;
        onlyNew.add(
          ParsedExercise(
            type: ExerciseType.onlyNew,
            polarity: inferPolarity(prompt, answer),
            promptRu: prompt,
            answerCv: answer,
            orderIndex: onlyNew.length,
          ),
        );
      }
      continue;
    }

    if (lowerH2.contains('сводная')) {
      for (final sub in subs) {
        for (final table in _extractTables(sub.lines)) {
          if (table.headers.length < 2) continue;
          final h0 = table.headers[0].toLowerCase();
          final h1 = table.headers[1].toLowerCase();
          final h2 = table.headers.length > 2
              ? table.headers[2].toLowerCase()
              : '';
          if (table.headers.length >= 3 &&
              (h0.contains('что нужно') || h0.contains('что сообщаем'))) {
            for (final row in table.rows) {
              if (row.length < 3) continue;
              final (cv, ru) = _splitDashPair(row[2], fallbackRu: row[0]);
              addPlf(
                ParsedPlf(
                  situationRu: row[0],
                  formulaRu: row[0],
                  formulaCv: row[1],
                  exampleCv: cv,
                  exampleRu: ru,
                ),
              );
            }
          } else if (table.headers.length == 2 &&
              h0.contains('коммуникативная')) {
            for (final row in table.rows) {
              if (row.length < 2) continue;
              addPlf(
                ParsedPlf(
                  situationRu: row[0],
                  formulaRu: row[0],
                  formulaCv: row[1],
                  exampleCv: row[1],
                  exampleRu: row[0],
                ),
              );
            }
          } else if (table.headers.length >= 3 &&
              h0 == 'смысл' &&
              h1 == 'читать' &&
              h2 == 'работать') {
            for (final row in table.rows) {
              if (row.length < 3) continue;
              addPlf(
                ParsedPlf(
                  situationRu: row[0],
                  formulaRu: 'Читать / Работать',
                  formulaCv: '${row[1]} / ${row[2]}',
                  exampleCv: row[1],
                  exampleRu: '${row[0]} (читать)',
                ),
              );
              addDrill('${row[0]} (читать)', row[1]);
              addDrill('${row[0]} (работать)', row[2]);
            }
          }
        }
      }
      continue;
    }

    if (lowerH2.contains('контроль переноса')) {
      for (final sub in subs) {
        for (final table in _extractTables(sub.lines)) {
          for (final row in table.rows) {
            if (row.length < 2) continue;
            extraNuances.add('${row[0]}: ${row[1]}');
          }
        }
        final joined = sub.lines.join('\n');
        if (joined.contains(r'\neq')) {
          final contrastMatches = RegExp(
            r'\\text\{([^}]+)\}\s*\\neq\s*\\text\{([^}]+)\}',
          ).allMatches(joined);
          for (final m in contrastMatches) {
            final left = normalizeChuvash(m.group(1)!.trim());
            final right = normalizeChuvash(m.group(2)!.trim());
            extraNuances.add('Контраст модуля: $left ≠ $right');
          }
        }
      }
    }
  }

  // Supplement PLFs from checkpoint items when summary tables are absent.
  if (plfs.length < 4) {
    for (final ex in onlyNew) {
      if (plfs.length >= 6) break;
      addPlf(
        ParsedPlf(
          situationRu: title,
          formulaRu: ex.promptRu,
          formulaCv: ex.answerCv,
          exampleCv: ex.answerCv,
          exampleRu: ex.promptRu,
        ),
      );
    }
  }

  // Supplement drills from checkpoint items so polarity filters stay useful.
  if (drills.length < 4) {
    for (final ex in onlyNew.where((e) => e.polarity != Polarity.affirmative)) {
      addDrill(ex.promptRu, ex.answerCv, polarity: ex.polarity);
    }
    var affAdded = 0;
    for (final ex in onlyNew.where((e) => e.polarity == Polarity.affirmative)) {
      if (affAdded >= 2) break;
      addDrill(ex.promptRu, ex.answerCv, polarity: ex.polarity);
      affAdded++;
    }
  }

  final cappedPlfs = plfs.take(14).toList();
  final cappedDrills = drills.take(12).toList();
  final exercises = <ParsedExercise>[];
  var order = 0;
  for (final e in onlyNew) {
    exercises.add(
      ParsedExercise(
        type: e.type,
        polarity: e.polarity,
        promptRu: e.promptRu,
        answerCv: e.answerCv,
        orderIndex: order++,
      ),
    );
  }
  for (final d in cappedDrills) {
    exercises.add(
      ParsedExercise(
        type: d.type,
        polarity: d.polarity,
        promptRu: d.promptRu,
        answerCv: d.answerCv,
        orderIndex: order++,
      ),
    );
  }

  // Prefer standalone dialogue (e.g. Module 2 «Итоговая самостоятельная речь»),
  // otherwise pair up to 10 checkpoint items 1:1.
  final (grammarLinesRu, grammarLinesCv) = _extractGrammarDialogue(
    allSubsections,
    onlyNew.take(10).toList(),
    cappedPlfs,
  );

  // Nuances: prose paragraphs from checkpoint/summary/transfer + extra table nuances.
  final proseSubs = <_Subsection>[];
  for (final sec in h2Sections) {
    if (sec.title.toLowerCase().contains('аудио')) continue;
    proseSubs.addAll(_splitSubsections(sec.lines));
  }
  final nuances = _extractNuances(proseSubs);
  for (final extra in extraNuances) {
    if (nuances.length >= 4) break;
    if (!nuances.contains(extra)) nuances.add(extra);
  }
  if (nuances.length < 2) {
    const fallbackNote =
        'Итоговая проверка объединяет модели всех пяти уроков модуля.';
    if (!nuances.contains(fallbackNote)) nuances.add(fallbackNote);
  }

  // StudyCards: prioritize checkpoint sentences not yet covered in lessons 1–35.
  final cards = <ParsedCard>[];
  final seenInCheckpoint = <String>{};
  for (var idx = 0; idx < exercises.length; idx++) {
    final ex = exercises[idx];
    if (ex.type != ExerciseType.onlyNew) continue;
    final key = _dedupKey(ex.answerCv);
    if (seenGlobalCardBacks.contains(key) || !seenInCheckpoint.add(key)) {
      continue;
    }
    seenGlobalCardBacks.add(key);
    cards.add(
      ParsedCard(
        frontRu: ex.promptRu,
        backCv: ex.answerCv,
        hintJson: jsonEncode({
          'tokens': ex.answerCv.split(' '),
          'source': 'checkpoint',
        }),
        exerciseOrderIndex: idx,
      ),
    );
    if (cards.length >= 16) break;
  }
  if (cards.isEmpty) {
    for (var idx = 0; idx < exercises.length && cards.length < 4; idx++) {
      final ex = exercises[idx];
      if (ex.type != ExerciseType.onlyNew) continue;
      cards.add(
        ParsedCard(
          frontRu: ex.promptRu,
          backCv: ex.answerCv,
          hintJson: jsonEncode({
            'tokens': ex.answerCv.split(' '),
            'source': 'checkpoint',
          }),
          exerciseOrderIndex: idx,
        ),
      );
    }
  }

  return ParsedLesson(
    id: checkpointId,
    moduleIndex: moduleIndex,
    orderIndex: checkpointId,
    title: title,
    level: level,
    nuances: nuances,
    grammarTextRu: grammarLinesRu.join('\n'),
    grammarLinesCv: grammarLinesCv,
    plfs: cappedPlfs,
    exercises: exercises,
    cards: cards,
  );
}
