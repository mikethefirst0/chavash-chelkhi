import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/chuvash_tokens.dart';

/// Quick insertion bar for canonical Cyrillic Chuvash letters `ӑ ӗ ӳ ҫ`.
class ChuvashCharBar extends StatefulWidget {
  const ChuvashCharBar({super.key, required this.controller, this.onInserted});

  final TextEditingController controller;
  final VoidCallback? onInserted;

  @override
  State<ChuvashCharBar> createState() => _ChuvashCharBarState();
}

class _ChuvashCharBarState extends State<ChuvashCharBar> {
  static const _lowerChars = ['ӑ', 'ӗ', 'ӳ', 'ҫ'];
  static const _upperChars = ['Ӑ', 'Ӗ', 'Ӳ', 'Ҫ'];

  bool _uppercase = false;

  void _insert(String symbol) {
    HapticFeedback.selectionClick();
    final value = widget.controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final text = value.text.replaceRange(
      selection.start,
      selection.end,
      symbol,
    );
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: selection.start + symbol.length,
      ),
    );
    widget.onInserted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = ChuvashTokens.of(context);
    final text = Theme.of(context).textTheme;
    final chars = _uppercase ? _upperChars : _lowerChars;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < chars.length; i++)
          Semantics(
            button: true,
            label: 'Вставить чувашскую букву ${chars[i]}',
            excludeSemantics: true,
            child: ActionChip(
              backgroundColor: switch (i) {
                0 => tokens.backRowContainer,
                1 || 2 => tokens.frontRowContainer,
                _ => null,
              },
              label: Text(
                chars[i],
                style: text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: switch (i) {
                    0 => tokens.hardVowelAccent,
                    1 || 2 => tokens.softVowelAccent,
                    _ => null,
                  },
                ),
              ),
              tooltip: 'Вставить ${chars[i]}',
              onPressed: () => _insert(chars[i]),
            ),
          ),
        Semantics(
          button: true,
          toggled: _uppercase,
          label: _uppercase
              ? 'Переключить на строчные чувашские буквы'
              : 'Переключить на заглавные чувашские буквы',
          excludeSemantics: true,
          child: FilterChip(
            label: const Text('Аа'),
            tooltip: _uppercase ? 'Строчные ӑ ӗ ӳ ҫ' : 'Заглавные Ӑ Ӗ Ӳ Ҫ',
            selected: _uppercase,
            onSelected: (v) {
              HapticFeedback.selectionClick();
              setState(() => _uppercase = v);
            },
          ),
        ),
      ],
    );
  }
}
