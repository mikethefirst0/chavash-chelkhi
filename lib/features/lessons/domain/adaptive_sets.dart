import 'dart:math';

import 'translation_scenes.dart';

enum PhraseKind {
  any('Все фразы'),
  statement('Утверждения'),
  question('Вопросы'),
  negative('Отрицания');

  const PhraseKind(this.label);
  final String label;
}

String normal(String text) => text.trim().toLowerCase().replaceAll('ё', 'е');
final _negative = RegExp(r'(^|\s)(не|нет|нельзя|никогда|ничего)([\s,.!]|$)');

class CoursePhrase {
  CoursePhrase(this.lesson, this.pair);
  final int lesson;
  final SpeechBlock pair;
  String get key => normal(pair.ru);
  PhraseKind get kind => key.contains('?')
      ? PhraseKind.question
      : _negative.hasMatch(key)
      ? PhraseKind.negative
      : PhraseKind.statement;
  List<int> get features => [
    0,
    lesson,
    36 + kind.index,
    40 + min(8, key.split(' ').length),
    49 + (lesson - 1) ~/ 5,
  ];
}

final phraseBank = <String, CoursePhrase>{
  for (int l = 1; l <= 35; l++)
    for (final s in sourcePhrases(l))
      if (s.ru.trim().isNotEmpty && s.cv.trim().isNotEmpty)
        normal(s.ru): CoursePhrase(l, s),
};

// Sparse binary inputs -> 12 sigmoid units -> probability of a difficult recall.
// Fit only on this learner's answers; model weights never leave the device.
class RecallNet {
  final _rand = Random(73);
  late final _weights = List.generate(
    12,
    (_) => List.generate(56, (_) => _rand.nextDouble() - .5),
  );
  late final _out = List.generate(12, (_) => _rand.nextDouble() - .5);
  double _bias = 0;
  double _sig(double v) => 1 / (1 + exp(-v));
  List<double> _hidden(List<int> x) => [
    for (final w in _weights) _sig(x.fold<double>(0, (s, i) => s + w[i])),
  ];
  double _predict(List<double> h) {
    double z = _bias;
    for (int i = 0; i < h.length; i++) {
      z += _out[i] * h[i];
    }
    return _sig(z);
  }

  double difficulty(CoursePhrase p) => _predict(_hidden(p.features));
  void fit(Map<String, bool> history) {
    final data = [
      for (final e in history.entries)
        if (phraseBank[e.key] case final p?) (p.features, e.value ? 1.0 : 0.0),
    ];
    for (int epoch = 0; epoch < 32; epoch++) {
      data.shuffle(_rand);
      for (final (x, y) in data) {
        final h = _hidden(x);
        final step = .18 * (y - _predict(h));
        _bias += step;
        for (int i = 0; i < h.length; i++) {
          final gradient = step * _out[i] * h[i] * (1 - h[i]);
          for (final f in x) {
            _weights[i][f] += gradient;
          }
          _out[i] += step * h[i];
        }
      }
    }
  }
}

List<CoursePhrase> makeSet(
  Map<String, bool> history, {
  required PhraseKind kind,
  required int size,
  String query = '',
  Random? random,
}) {
  final net = RecallNet()..fit(history);
  final rng = random ?? Random();
  final words = normal(query)
      .split(RegExp(r'[,\s]+'))
      .where((s) => s.isNotEmpty);
  final scored = <(double, CoursePhrase)>[];
  for (final p in phraseBank.values) {
    if (kind != PhraseKind.any && p.kind != kind) continue;
    if (words.isNotEmpty &&
        !words.any((w) => p.key.contains(w) || normal(p.pair.cv).contains(w))) {
      continue;
    }
    final score =
        (history.isEmpty ? 0.0 : net.difficulty(p)) +
        (history[p.key] == true
            ? 0.45
            : history[p.key] == false
            ? -0.25
            : 0.0) +
        rng.nextDouble() * .22;
    scored.add((score, p));
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return scored.take(size).map((e) => e.$2).toList();
}
