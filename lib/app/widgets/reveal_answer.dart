import 'package:material_ui/material_ui.dart';

/// Answer key that opens word by word (tap) or entirely (eye button / [revealAll]).
class RevealAnswer extends StatefulWidget {
  const RevealAnswer({
    super.key,
    required this.answer,
    required this.builder,
    this.revealAll = false,
  });

  final String answer;
  final bool revealAll;

  /// Renders the visible part of the answer (e.g. with [CvText]).
  final Widget Function(BuildContext context, String visible) builder;

  @override
  State<RevealAnswer> createState() => _RevealAnswerState();
}

class _RevealAnswerState extends State<RevealAnswer> {
  late List<String> _words = widget.answer.split(' ');
  late int _shown = widget.revealAll ? _words.length : 0;

  bool get _complete => _shown >= _words.length;

  @override
  void didUpdateWidget(covariant RevealAnswer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer) {
      _words = widget.answer.split(' ');
      _shown = widget.revealAll ? _words.length : 0;
    } else if (oldWidget.revealAll != widget.revealAll) {
      _shown = widget.revealAll ? _words.length : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: !_complete,
            label: _shown == 0
                ? 'Открыть ответ по слову'
                : 'Открыто $_shown из ${_words.length} слов. Нажмите для следующего слова',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _complete ? null : () => setState(() => _shown++),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _shown == 0
                      ? Text(
                          'Нажмите, чтобы открыть по слову',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        )
                      : widget.builder(context, _words.take(_shown).join(' ')),
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: _complete ? 'Скрыть ответ' : 'Показать ответ целиком',
          icon: Icon(_complete ? Icons.visibility_off : Icons.visibility),
          onPressed: () =>
              setState(() => _shown = _complete ? 0 : _words.length),
        ),
      ],
    );
  }
}
