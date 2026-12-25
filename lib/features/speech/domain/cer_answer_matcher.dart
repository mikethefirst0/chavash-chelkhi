import 'dart:math' as math;

import '../../../core/database/seed/chuvash_normalizer.dart';

const double kCerAcceptanceThreshold = 0.15;

enum CerVerdict {
  exact,
  diacriticSlip,
  acceptedFuzzy,
  suffixError,
  stemMismatch,
}

class CerMatchResult {
  const CerMatchResult({
    required this.verdict,
    required this.cer,
    required this.accepted,
    required this.message,
    this.missedDiacritics = const [],
    this.suffixHint,
  });

  final CerVerdict verdict;
  final double cer;
  final bool accepted;
  final String message;
  final List<String> missedDiacritics;
  final String? suffixHint;
}

final _punctuationRe = RegExp(r'[.,!?;:—–\-«»"\x27]');
final _whitespaceRe = RegExp(r'\s+');

String _canonical(String raw) =>
    normalizeChuvash(raw)
        .toLowerCase()
        .replaceAll(_punctuationRe, ' ')
        .replaceAll(_whitespaceRe, ' ')
        .trim();

String _foldDiacritics(String s) => s
    .replaceAll('\u04D1', 'а') // ӑ -> а
    .replaceAll('\u04D7', 'е') // ӗ -> е
    .replaceAll('\u04F3', 'у') // ӳ -> у
    .replaceAll('\u04AB', 'с'); // ҫ -> с

int _levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  final aRunes = a.runes.toList();
  final bRunes = b.runes.toList();
  var prev = List<int>.generate(bRunes.length + 1, (j) => j);
  var curr = List<int>.filled(bRunes.length + 1, 0);

  for (var i = 1; i <= aRunes.length; i++) {
    curr[0] = i;
    for (var j = 1; j <= bRunes.length; j++) {
      final cost = aRunes[i - 1] == bRunes[j - 1] ? 0 : 1;
      curr[j] = math.min(
        math.min(curr[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + cost,
      );
    }
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }
  return prev[bRunes.length];
}

int _commonPrefixLength(String a, String b) {
  final ra = a.runes.toList();
  final rb = b.runes.toList();
  final limit = math.min(ra.length, rb.length);
  var i = 0;
  while (i < limit && ra[i] == rb[i]) {
    i++;
  }
  return i;
}

int _commonSuffixLength(String a, String b) {
  final ra = a.runes.toList();
  final rb = b.runes.toList();
  final limit = math.min(ra.length, rb.length);
  var i = 0;
  while (i < limit && ra[ra.length - 1 - i] == rb[rb.length - 1 - i]) {
    i++;
  }
  return i;
}

CerMatchResult? _detectSuffixError(
  String actual,
  String expected,
  double cer, {
  required bool requireDifferentEnding,
}) {
  if (actual.isEmpty) return null;
  final actWords = actual.split(' ');
  final expWords = expected.split(' ');
  final count = math.min(actWords.length, expWords.length);
  for (var i = 0; i < count; i++) {
    final aw = actWords[i];
    final ew = expWords[i];
    if (aw == ew) continue;
    final minLen = math.min(aw.runes.length, ew.runes.length);
    final prefix = _commonPrefixLength(aw, ew);
    if (minLen >= 3 && prefix >= 3 && prefix >= (minLen + 1) ~/ 2) {
      if (requireDifferentEnding && _commonSuffixLength(aw, ew) > 0) {
        continue;
      }
      return CerMatchResult(
        verdict: CerVerdict.suffixError,
        cer: cer,
        accepted: false,
        suffixHint: '$ew vs $aw',
        message: 'Проверь аффикс / окончание ($ew) — основа на месте.',
      );
    }
  }
  return null;
}

List<String> _collectMissedDiacritics(String actual, String expected) {
  const specials = {'\u04D1', '\u04D7', '\u04F3', '\u04AB'};
  final found = <String>{};
  final actWords = actual.split(' ');
  final expWords = expected.split(' ');
  final count = math.min(actWords.length, expWords.length);
  for (var w = 0; w < count; w++) {
    final ar = actWords[w].runes.toList();
    final er = expWords[w].runes.toList();
    if (ar.length != er.length) continue;
    for (var i = 0; i < er.length; i++) {
      final ec = String.fromCharCode(er[i]);
      final ac = String.fromCharCode(ar[i]);
      if (specials.contains(ec) && ac != ec) {
        found.add(ec);
      }
    }
  }
  if (found.isEmpty) {
    for (final r in expected.runes) {
      final ch = String.fromCharCode(r);
      if (specials.contains(ch) && !actual.contains(ch)) {
        found.add(ch);
      }
    }
  }
  return found.toList();
}

/// CER-based Chuvash answer matcher (`DECISIONS.md` Branch 3).
abstract final class CerAnswerMatcher {
  static double computeCer(String hypothesis, String reference) {
    final hyp = _canonical(hypothesis);
    final ref = _canonical(reference);
    if (ref.isEmpty) return hyp.isEmpty ? 0.0 : 1.0;
    return _levenshtein(hyp, ref) / math.max(1, ref.runes.length);
  }

  static CerMatchResult match(String input, String expectedCv) {
    final actual = _canonical(input);
    final expected = _canonical(expectedCv);

    if (actual.isNotEmpty && actual == expected) {
      return const CerMatchResult(
        verdict: CerVerdict.exact,
        cer: 0.0,
        accepted: true,
        message: 'Отлично! Совпадает с ключом.',
      );
    }

    if (actual.isNotEmpty &&
        _foldDiacritics(actual) == _foldDiacritics(expected)) {
      final missed = _collectMissedDiacritics(actual, expected);
      final letters = missed.isEmpty ? 'ӑ ӗ ӳ ҫ' : missed.join(', ');
      return CerMatchResult(
        verdict: CerVerdict.diacriticSlip,
        cer: computeCer(actual, expected),
        accepted: true,
        missedDiacritics: missed,
        message: 'Почти идеально! Обрати внимание на диакритику $letters.',
      );
    }

    final cer = computeCer(actual, expected);

    // AUD-001: Catch trailing grammatical suffix/person errors (e.g. -п vs -н,
    // -ра vs -ре) BEFORE fuzzy CER acceptance.
    final strictSuffix = _detectSuffixError(
      actual,
      expected,
      cer,
      requireDifferentEnding: true,
    );
    if (strictSuffix != null) return strictSuffix;

    if (actual.isNotEmpty && cer <= kCerAcceptanceThreshold) {
      return CerMatchResult(
        verdict: CerVerdict.acceptedFuzzy,
        cer: cer,
        accepted: true,
        message: 'Принято! (точность ${(100 - cer * 100).round()}%)',
      );
    }

    // Check word-level suffix/affix mismatch when stem prefix matches.
    final broadSuffix = _detectSuffixError(
      actual,
      expected,
      cer,
      requireDifferentEnding: false,
    );
    if (broadSuffix != null) return broadSuffix;

    return CerMatchResult(
      verdict: CerVerdict.stemMismatch,
      cer: cer,
      accepted: false,
      message: 'Есть отличие в форме — открой ключ и сверься.',
    );
  }
}
