import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/database/seed/lemma.dart';
import '../../dictionary/presentation/dictionary_screen.dart';
import '../domain/course_glossary.dart';

final wordPattern = RegExp(r'[\p{L}\p{N}]+(?:-[\p{L}\p{N}]+)*', unicode: true);

/// The source offset distinguishes repeated occurrences of the same word.
class WordFocus {
  WordFocus(this.word, this.start, this.other, {required this.fromRussian});
  final String word;
  final int start;
  final String other;
  final bool fromRussian;
  late final String? gloss = courseHint(word, other, fromRussian: fromRussian);
  late final Set<String> translations = {
    for (final m in wordPattern.allMatches(other.toLowerCase()))
      if (fromRussian
          ? _includes(gloss, m.group(0)!)
          : _includes(courseHint(m.group(0)!, word, fromRussian: true), word))
        m.group(0)!,
  };
  String? get lemma =>
      fromRussian ? translations.firstOrNull : word.toLowerCase();
  static bool _includes(String? text, String token) =>
      text != null &&
      wordPattern
          .allMatches(text.toLowerCase())
          .any((w) => w.group(0) == token.toLowerCase());
}

TextSpan linkedSpan(
  BuildContext context,
  String text, {
  WordFocus? focus,
  bool target = false,
}) {
  final c = Theme.of(context).colorScheme;
  final spans = <TextSpan>[];
  var cursor = 0;
  if (focus != null) {
    for (final m in wordPattern.allMatches(text)) {
      if (target
          ? !focus.translations.contains(m.group(0)!.toLowerCase())
          : m.start != focus.start) {
        continue;
      }
      if (cursor < m.start) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: TextStyle(
            color: c.onPrimary,
            backgroundColor: c.primary,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: c.onPrimary,
            decorationThickness: 1.5,
          ),
        ),
      );
      cursor = m.end;
    }
  }
  spans.add(TextSpan(text: text.substring(cursor)));
  return TextSpan(
    style: TextStyle(
      color: c.onPrimaryContainer,
      backgroundColor: c.primaryContainer,
      fontWeight: FontWeight.w600,
    ),
    children: spans,
  );
}

class LinkedTranslation extends StatelessWidget {
  const LinkedTranslation({
    super.key,
    required this.answer,
    required this.fromRussian,
    this.focus,
    this.number,
    this.onClose,
    this.compact = false,
  });
  final VoidCallback? onClose;
  final bool compact;
  final String answer;
  final bool fromRussian;
  final WordFocus? focus;
  final int? number;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: c.primaryContainer.withValues(alpha: 0.45),
          border: Border(left: BorderSide(color: c.primary, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.translate, size: 17, color: c.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${compact
                        ? "Словарь"
                        : fromRussian
                        ? "Чувашский"
                        : "Русский"}${number == null ? "" : " · фраза $number"}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: c.primary,
                    ),
                  ),
                ),
                if (onClose != null)
                  IconButton(
                    tooltip: 'Скрыть подсказку',
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (!compact)
              Text.rich(
                linkedSpan(context, answer, focus: focus, target: true),
                style: theme.textTheme.titleMedium?.copyWith(
                  height: 1.5,
                  fontSize: 18,
                ),
              ),
            if (focus case final f?) ...[
              const Divider(height: 18),
              _WordRow(key: ValueKey((f.word, f.start, answer)), focus: f),
            ],
          ],
        ),
      ),
    );
  }
}

class _WordRow extends ConsumerStatefulWidget {
  const _WordRow({super.key, required this.focus});
  final WordFocus focus;
  @override
  ConsumerState<_WordRow> createState() => _WordRowState();
}

class _WordRowState extends ConsumerState<_WordRow> {
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final f = widget.focus;
    final c = Theme.of(context).colorScheme;
    final lemma = f.lemma == null ? null : dictionaryLemma(f.lemma!);
    final saved =
        ref
            .watch(savedWordsProvider)
            .value
            ?.any((h) => h.lemmaCv.toLowerCase() == lemma?.toLowerCase()) ??
        false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          f.gloss == null ? f.word : '${f.word} · ${f.gloss}',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (lemma != null && courseGlossary.containsKey(f.lemma))
              TextButton.icon(
                icon: Icon(
                  saved ? Icons.bookmark_added : Icons.bookmark_add_outlined,
                  size: 20,
                ),
                label: Text(saved ? 'В моих словах' : 'В мои слова'),
                style: TextButton.styleFrom(foregroundColor: c.primary),
                onPressed: busy
                    ? null
                    : () async {
                        final repo = ref.read(dictionaryRepositoryProvider);
                        setState(() => busy = true);
                        try {
                          final hits = await repo.search(lemma);
                          final exact = hits
                              .where(
                                (h) =>
                                    h.lemmaCv.toLowerCase() ==
                                    lemma.toLowerCase(),
                              )
                              .firstOrNull;
                          if (exact == null) {
                            throw StateError('Нет точного совпадения');
                          }
                          await repo.bookmark(exact.lemmaCv, !saved);
                          if (mounted) ref.invalidate(savedWordsProvider);
                        } on Object catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Не удалось изменить список слов.',
                                ),
                              ),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      },
              ),
            TextButton.icon(
              onPressed: () => showDictionaryLookupSheet(
                context,
                initialQuery: lemma ?? f.word,
              ),
              icon: const Icon(Icons.menu_book_outlined, size: 18),
              label: const Text('Словарь'),
            ),
          ],
        ),
      ],
    );
  }
}
