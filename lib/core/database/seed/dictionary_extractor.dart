import 'chuv_md_parser.dart';
import 'chuvash_normalizer.dart';

class ParsedDictionaryEntry {
  const ParsedDictionaryEntry({
    required this.lemmaCv,
    required this.translationRu,
    this.partOfSpeech,
    this.exampleCv,
  });

  final String lemmaCv;
  final String translationRu;
  final String? partOfSpeech;
  final String? exampleCv;
}

/// Extracts verified Chuvash-Russian vocabulary entries strictly from
/// `docs/Chuv.md` vocabulary tables (`| Чувашский | Русский |` and
/// `| Чувашский | Значение в этих моделях |`).
List<ParsedDictionaryEntry> extractChuvashDictionary(
  String markdown,
  ParsedSeedCourse course,
) {
  final examplePool = <String>[
    for (final lesson in course.lessons) ...[
      for (final plf in lesson.plfs) plf.exampleCv,
      for (final ex in lesson.exercises) ex.answerCv,
    ],
  ];

  final lines = markdown.split(RegExp(r'\r?\n'));
  final byKey = <String, _MutableEntry>{};

  var inVocabTable = false;
  for (var i = 0; i < lines.length; i++) {
    final trimmed = lines[i].trim();
    if (!trimmed.startsWith('|')) {
      inVocabTable = false;
      continue;
    }

    final cells = _splitMarkdownRow(trimmed);
    if (cells.length < 2) {
      inVocabTable = false;
      continue;
    }

    if (_isSeparatorRow(cells)) {
      continue;
    }

    final c0 = cleanMarkdownText(cells[0]);
    final c1 = cleanMarkdownText(cells[1]);
    final h0 = c0.toLowerCase();
    final h1 = c1.toLowerCase();

    if (h0.startsWith('чувашский') &&
        (h1.startsWith('русский') || h1.startsWith('значение'))) {
      inVocabTable = true;
      continue;
    }

    if (!inVocabTable) continue;
    if (c0.isEmpty || c1.isEmpty) continue;
    if (hasForbiddenChuvashLookalikes(c0) ||
        hasForbiddenChuvashLookalikes(c1)) {
      continue;
    }

    final key = c0.toLowerCase();
    final entry = byKey.putIfAbsent(
      key,
      () => _MutableEntry(
        lemmaCv: c0,
        translations: <String>[],
        exampleCv: _findExampleForLemma(c0, examplePool),
      ),
    );
    if (!entry.translations.contains(c1)) {
      entry.translations.add(c1);
    }
  }

  return [
    for (final e in byKey.values)
      ParsedDictionaryEntry(
        lemmaCv: e.lemmaCv,
        translationRu: e.translations.join('; '),
        exampleCv: e.exampleCv,
      ),
  ];
}

List<String> _splitMarkdownRow(String line) {
  var body = line.trim();
  if (body.startsWith('|')) body = body.substring(1);
  if (body.endsWith('|')) body = body.substring(0, body.length - 1);
  return body.split('|').map((c) => c.trim()).toList();
}

bool _isSeparatorRow(List<String> cells) =>
    cells.every((c) => RegExp(r'^:?-{2,}:?$').hasMatch(c));

String? _findExampleForLemma(String lemmaCv, List<String> pool) {
  final stem = lemmaCv.split(RegExp(r'[\s,;(/]+')).first.toLowerCase();
  if (stem.length < 2) return null;
  for (final candidate in pool) {
    final lower = candidate.toLowerCase();
    if (lower.contains(stem) && !hasForbiddenChuvashLookalikes(candidate)) {
      return candidate;
    }
  }
  return null;
}

class _MutableEntry {
  _MutableEntry({
    required this.lemmaCv,
    required this.translations,
    required this.exampleCv,
  });

  final String lemmaCv;
  final List<String> translations;
  final String? exampleCv;
}
