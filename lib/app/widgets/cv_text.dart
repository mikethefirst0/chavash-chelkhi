import 'package:material_ui/material_ui.dart';

import '../theme/chuvash_tokens.dart';

const _backVowels = 'аӑоуыАӐОУЫ';
const _frontVowels = 'еӗиӳэЕӖИӲЭ';

/// Chuvash text with back-row / front-row vowels colour-coded, so vowel
/// harmony is visible without naming any grammar rule.
class CvText extends StatelessWidget {
  const CvText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final tokens = ChuvashTokens.of(context);
    final base = style ?? DefaultTextStyle.of(context).style;
    final spans = <TextSpan>[];
    final buffer = StringBuffer();

    void flush() {
      if (buffer.isEmpty) return;
      spans.add(TextSpan(text: buffer.toString()));
      buffer.clear();
    }

    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final color = _backVowels.contains(ch)
          ? tokens.backRow
          : _frontVowels.contains(ch)
          ? tokens.frontRow
          : null;
      if (color == null) {
        buffer.write(ch);
      } else {
        flush();
        spans.add(
          TextSpan(
            text: ch,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        );
      }
    }
    flush();
    return Text.rich(TextSpan(style: base, children: spans));
  }
}
