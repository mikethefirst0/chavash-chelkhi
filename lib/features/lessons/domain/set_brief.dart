import 'dart:convert';

import '../../speech/data/sha256_util.dart';
import 'adaptive_sets.dart';

// Identifiers are derived from the source phrase, not from the user's data.
final _catalog = {
  for (final p in phraseBank.values)
    sha256Hex(utf8.encode(p.key)).substring(0, 8): p,
};

class SetBrief {
  SetBrief(this.kind, this.limit);
  final PhraseKind kind;
  final int limit;
  late final candidates = {
    for (final e in _catalog.entries)
      if (kind == PhraseKind.any || e.value.kind == kind) e.key: e.value,
  };

  ({String prompt, List<CoursePhrase> choices}) compact(String goal) {
    final words = normal(goal)
        .split(RegExp(r'[^а-яӑӗӳҫ]+'))
        .where((w) => w.length >= 3)
        .map((w) => w.length > 4 ? w.substring(0, 4) : w)
        .toSet();
    final ranked = [
      for (final p in candidates.values)
        (words.where(p.key.contains).length, p),
    ];
    ranked.sort((a, b) => b.$1.compareTo(a.$1));
    final choices = ranked.take(36).map((e) => e.$2).toList();
    final prompt = [
      'Задача: $goal',
      'Выбери до $limit подходящих фраз. Верни только массив номеров, например [2,1,3].',
      for (final (i, p) in choices.indexed) '${i + 1}. ${p.pair.ru}',
    ].join('\n');
    return (prompt: prompt, choices: choices);
  }

  List<CoursePhrase> parseCompact(String reply, List<CoursePhrase> choices) {
    const invalid = FormatException(
      'Модель не выбрала подходящие номера. Уточните тему или выберите фразы вручную.',
    );
    final match = RegExp(r'\[\s*\d+(?:\s*,\s*\d+)*\s*\]').firstMatch(reply);
    if (match == null) throw invalid;
    final selected = <CoursePhrase>{};
    for (final id in RegExp(r'\d+').allMatches(match.group(0)!)) {
      final k = int.tryParse(id.group(0)!) ?? 0;
      if (k < 1 ||
          k > choices.length ||
          !candidates.containsValue(choices[k - 1])) {
        throw invalid;
      }
      selected.add(choices[k - 1]);
    }
    return selected.take(limit).toList();
  }

  String prompt(String goal) {
    if (goal.trim().isEmpty) {
      throw const FormatException('Опишите ситуацию для тренировки.');
    }
    return [
      'Составь тренировку устной речи с русского на чувашский.',
      'Ситуация: ${goal.trim()}',
      'Тип: ${kind.label}. Выбери до $limit разных реплик из списка ниже.',
      'Начни с простых и закончи более длинными. Если уместно, выстрой диалог. Не добавляй нерелевантные реплики ради количества.',
      'Верни только JSON-массив строк с точными кодами из левой колонки в нужном порядке. Если подходящих реплик нет, верни []. Не пиши переводы и пояснения.',
      for (final e in candidates.entries) '${e.key} | ${e.value.pair.ru}',
    ].join('\n');
  }

  List<CoursePhrase> parse(String input) {
    if (input.length > 4096) {
      throw const FormatException(
        'Слишком длинный ответ. Вставьте только массив кодов.',
      );
    }
    final text = input
        .trim()
        .replaceFirst(RegExp(r'^```(?:json)?\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
    Object? result;
    try {
      result = jsonDecode(text);
    } on FormatException {
      throw const FormatException(
        'Нужен список кодов в квадратных скобках. Скопируйте ответ без пояснений.',
      );
    }
    if (result is! List || result.length > limit) {
      throw FormatException('Ожидается список не более чем из $limit кодов.');
    }
    if (result.isEmpty) {
      throw const FormatException(
        'Подходящих фраз не нашлось. Попробуйте более широкую тему.',
      );
    }
    final selected = <CoursePhrase>{};
    for (final id in result) {
      final item = id is String ? candidates[id.toLowerCase()] : null;
      if (item == null) {
        throw const FormatException(
          'Неизвестный код. Убедитесь, что тип фраз совпадает с запросом.',
        );
      }
      selected.add(item);
    }
    return selected.toList();
  }
}
