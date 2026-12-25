/// Pure-Dart Chuvash orthography normalization and Markdown cleanup helpers.
///
/// Enforces canonical precomposed Cyrillic Chuvash letters:
/// `ӑ` (U+04D1), `ӗ` (U+04D7), `ӳ` (U+04F3), `ҫ` (U+04AB) and their uppercase
/// forms `Ӑ` (U+04D0), `Ӗ` (U+04D6), `Ӳ` (U+04F2), `Ҫ` (U+04AA).
library;

final _combiningReplacements = <RegExp, String>{
  RegExp('[aа]\u0306'): '\u04D1', // ӑ
  RegExp('[AА]\u0306'): '\u04D0', // Ӑ
  RegExp('[eе]\u0306'): '\u04D7', // ӗ
  RegExp('[EЕ]\u0306'): '\u04D6', // Ӗ
  RegExp('[yу]\u0308'): '\u04F3', // ӳ
  RegExp('[YУ]\u0308'): '\u04F2', // Ӳ
  RegExp('у\u030B'): '\u04F3', // ӳ
  RegExp('У\u030B'): '\u04F2', // Ӳ
  RegExp('[cс]\u0327'): '\u04AB', // ҫ
  RegExp('[CС]\u0327'): '\u04AA', // Ҫ
};

const _charReplacements = <String, String>{
  '\u0103': '\u04D1', // ă -> ӑ
  '\u0102': '\u04D0', // Ă -> Ӑ
  '\u0115': '\u04D7', // ĕ -> ӗ
  '\u0114': '\u04D6', // Ĕ -> Ӗ
  '\u00FF': '\u04F3', // ÿ -> ӳ
  '\u0178': '\u04F2', // Ÿ -> Ӳ
  '\u04F1': '\u04F3', // ӱ -> ӳ
  '\u04F0': '\u04F2', // Ӱ -> Ӳ
  '\u00E7': '\u04AB', // ç -> ҫ
  '\u00C7': '\u04AA', // Ç -> Ҫ
};

final _forbiddenPattern = RegExp(r'[ăĕÿçĂĔŸÇӱӰ\u0306\u0327\u0308\u030B]');
final _footnotePattern = RegExp(r'\[\^[^\]]+\]');
final _boldStarPattern = RegExp(r'\*\*(.+?)\*\*');
final _boldUnderPattern = RegExp(r'__(.+?)__');
final _escapePattern = RegExp(r'\\([\-*_{}()#+.!])');
final _whitespacePattern = RegExp(r'\s+');

/// Normalizes Latin lookalikes and decomposed combining characters into
/// canonical Cyrillic Chuvash `ӑ ӗ ӳ ҫ`.
String normalizeChuvash(String input) {
  var out = input;
  for (final entry in _combiningReplacements.entries) {
    out = out.replaceAll(entry.key, entry.value);
  }
  final buffer = StringBuffer();
  for (final rune in out.runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(_charReplacements[ch] ?? ch);
  }
  return buffer.toString();
}

/// Strips Markdown formatting, footnotes, and line-break backslashes,
/// collapses whitespace, and applies [normalizeChuvash].
String cleanMarkdownText(String input) {
  var out = input.replaceAll(_footnotePattern, '');
  out = out.replaceAll('`', '');
  out = out.replaceAllMapped(_boldStarPattern, (m) => m.group(1)!);
  out = out.replaceAllMapped(_boldUnderPattern, (m) => m.group(1)!);
  out = out.replaceAll(RegExp(r'\\+$'), '');
  out = out.replaceAllMapped(_escapePattern, (m) => m.group(1)!);
  out = out.replaceAll(_whitespacePattern, ' ').trim();
  return normalizeChuvash(out);
}

/// Returns `true` when [input] contains Latin lookalikes (`ă ĕ ÿ ç`),
/// non-Chuvash `ӱ`, or decomposed combining diacritics.
bool hasForbiddenChuvashLookalikes(String input) =>
    _forbiddenPattern.hasMatch(input);
