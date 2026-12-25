import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/chuvash_char_bar.dart';
import '../../../app/widgets/cv_text.dart';
import '../../../core/providers.dart';
import '../data/dictionary_repository.dart';

/// Offline Chuvash-Russian FTS5 dictionary screen.
class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  late final TextEditingController _query = TextEditingController(
    text: widget.initialQuery,
  );
  List<DictionaryHit> _results = const [];
  bool _loading = true;
  int _searchGen = 0;

  @override
  void initState() {
    super.initState();
    _runSearch(widget.initialQuery);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String raw) async {
    final gen = ++_searchGen;
    setState(() => _loading = true);
    final repo = ref.read(dictionaryRepositoryProvider);
    final q = raw.trim();
    final hits = q.isEmpty ? await repo.listAll() : await repo.search(q);
    if (!mounted || gen != _searchGen) return;
    setState(() {
      _results = hits;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Словарь')),
      body: SafeArea(
        child: _DictionaryLookupBody(
          controller: _query,
          results: _results,
          loading: _loading,
          onQueryChanged: _runSearch,
        ),
      ),
    );
  }
}

/// Opens a quick modal bottom sheet for offline dictionary lookup inside lessons.
Future<void> showDictionaryLookupSheet(
  BuildContext context, {
  String initialQuery = '',
  String? contextHint,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollController) => _DictionarySheetContent(
          initialQuery: initialQuery,
          contextHint: contextHint,
          scrollController: scrollController,
        ),
      ),
    ),
  );
}

class LookupWords extends StatefulWidget {
  const LookupWords(
    this.value, {
    super.key,
    this.style,
    this.russian = false,
    this.onWord,
    this.rich,
  });
  final void Function(String word, int offset)? onWord;
  final String value;
  final TextStyle? style;
  final bool russian;
  final TextSpan? rich;
  @override
  State<LookupWords> createState() => _LookupWordsState();
}

class _LookupWordsState extends State<LookupWords> {
  final paragraph = GlobalKey();
  Match? selected;
  @override
  void didUpdateWidget(covariant LookupWords oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final onWord = widget.onWord;
    final russian = widget.russian;
    final style = widget.style;
    final c = Theme.of(context).colorScheme;
    final mark = selected;
    final rich =
        widget.rich ??
        (mark == null
            ? null
            : TextSpan(
                children: [
                  TextSpan(text: value.substring(0, mark.start)),
                  TextSpan(
                    text: mark.group(0),
                    style: TextStyle(
                      backgroundColor: c.primary,
                      color: c.onPrimary,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: c.onPrimary,
                    ),
                  ),
                  TextSpan(text: value.substring(mark.end)),
                ],
              ));
    return Semantics(
      hint: 'Коснитесь слова для перевода',
      onTap: () => showDictionaryLookupSheet(context),
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTapUp: (tap) {
          final render = paragraph.currentContext?.findRenderObject();
          if (render is! RenderParagraph) return;
          final offset = render
              .getPositionForOffset(render.globalToLocal(tap.globalPosition))
              .offset;
          for (final token in RegExp(
            r'[\p{L}\p{N}]+(?:-[\p{L}\p{N}]+)*',
            unicode: true,
          ).allMatches(value)) {
            if (offset >= token.start && offset <= token.end) {
              if (onWord != null) {
                onWord(token.group(0)!, offset);
              } else {
                setState(() => selected = token);
                showDictionaryLookupSheet(
                  context,
                  initialQuery: token.group(0)!,
                );
              }
              return;
            }
          }
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: rich != null
                ? Text.rich(rich, key: paragraph, style: style)
                : russian
                ? Text(value, key: paragraph, style: style)
                : CvText(value, key: paragraph, style: style),
          ),
        ),
      ),
    );
  }
}

class _DictionarySheetContent extends ConsumerStatefulWidget {
  const _DictionarySheetContent({
    required this.initialQuery,
    required this.contextHint,
    required this.scrollController,
  });

  final String initialQuery;
  final ScrollController scrollController;
  final String? contextHint;

  @override
  ConsumerState<_DictionarySheetContent> createState() =>
      _DictionarySheetContentState();
}

class _DictionarySheetContentState
    extends ConsumerState<_DictionarySheetContent> {
  late final TextEditingController _query = TextEditingController(
    text: widget.initialQuery,
  );
  List<DictionaryHit> _results = const [];
  bool _loading = true;
  int _searchGen = 0;

  @override
  void initState() {
    super.initState();
    _runSearch(widget.initialQuery);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String raw) async {
    final gen = ++_searchGen;
    setState(() => _loading = true);
    final repo = ref.read(dictionaryRepositoryProvider);
    final q = raw.trim();
    final hits = q.isEmpty ? await repo.listAll() : await repo.search(q);
    if (!mounted || gen != _searchGen) return;
    setState(() {
      _results = hits;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _DictionaryLookupBody(
      controller: _query,
      results: _results,
      loading: _loading,
      onQueryChanged: _runSearch,
      scrollController: widget.scrollController,
      contextHint: _query.text == widget.initialQuery
          ? widget.contextHint
          : null,
    );
  }
}

final savedWordsProvider = FutureProvider.autoDispose<List<DictionaryHit>>(
  (ref) => ref.watch(dictionaryRepositoryProvider).saved(),
);

class _DictionaryLookupBody extends ConsumerStatefulWidget {
  const _DictionaryLookupBody({
    required this.controller,
    required this.results,
    required this.loading,
    required this.onQueryChanged,
    this.scrollController,
    this.contextHint,
  });

  final TextEditingController controller;
  final List<DictionaryHit> results;
  final bool loading;
  final ValueChanged<String> onQueryChanged;
  final ScrollController? scrollController;
  final String? contextHint;

  @override
  ConsumerState<_DictionaryLookupBody> createState() => _LookupState();
}

class _LookupState extends ConsumerState<_DictionaryLookupBody> {
  bool savedOnly = false;
  @override
  Widget build(BuildContext context) {
    final saved =
        ref.watch(savedWordsProvider).value ?? const <DictionaryHit>[];
    final marked = saved.map((h) => h.lemmaCv).toSet();
    final controller = widget.controller;
    final loading = widget.loading;
    final scrollController = widget.scrollController;
    final onQueryChanged = widget.onQueryChanged;
    final q = controller.text.trim().toLowerCase();
    final results = savedOnly
        ? saved
              .where(
                (h) =>
                    h.lemmaCv.toLowerCase().contains(q) ||
                    h.translationRu.toLowerCase().contains(q),
              )
              .toList()
        : widget.results;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final hasQuery = controller.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onChanged: onQueryChanged,
              onSubmitted: onQueryChanged,
              decoration: InputDecoration(
                labelText: 'Поиск по-чувашски или по-русски',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: hasQuery
                    ? IconButton(
                        tooltip: 'Очистить поиск',
                        onPressed: () {
                          controller.clear();
                          onQueryChanged('');
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            if (widget.contextHint != null && box.maxHeight > 230)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * 0.27),
                child: SingleChildScrollView(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        widget.contextHint!,
                        style: text.bodyLarge?.copyWith(
                          height: 1.45,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (box.maxHeight > 335 && widget.contextHint == null)
              ChuvashCharBar(
                controller: controller,
                onInserted: () => onQueryChanged(controller.text),
              ),
            if (box.maxHeight > 230)
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FilterChip(
                        selected: savedOnly,
                        avatar: const Icon(Icons.bookmark_outline, size: 18),
                        label: Text(
                          'Мои слова · ${saved.length}',
                          overflow: TextOverflow.ellipsis,
                        ),
                        onSelected: (v) => setState(() => savedOnly = v),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Источники словаря',
                    icon: const Icon(Icons.info_outline),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        scrollable: true,
                        title: const Text('О словаре'),
                        content: const SelectableText(
                          'Учебные примеры: курс «Чӑваш чӗлхи». Дополнительные статьи: авторы Викисловаря, данные Kaikki / Wiktextract. Значения переведены и сокращены, формы отобраны и нормализованы. Возможны неточности.\n\nCC BY-SA 4.0\nhttps://creativecommons.org/licenses/by-sa/4.0/\nhttps://kaikki.org/ruwiktionary/Чувашский/\nhttps://kaikki.org/dictionary/Chuvash/\n\nАвторы: история статьи по заголовку слова на https://ru.wiktionary.org/wiki/ или https://en.wiktionary.org/wiki/',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Закрыть'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : results.isEmpty
                  ? Center(
                      child: Text(
                        savedOnly
                            ? (hasQuery
                                  ? 'В сохранённых словах нет совпадений.'
                                  : 'Нажмите закладку рядом со словом, чтобы добавить его сюда.')
                            : hasQuery
                            ? 'В словаре курса пока нет совпадений. Попробуйте основу слова или русский перевод.'
                            : 'Словарь курса ещё не загружен.',
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: scheme.outline),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final hit = results[index];
                        final exact =
                            q.isNotEmpty &&
                            (hit.lemmaCv.toLowerCase() == q ||
                                hit.translationRu.toLowerCase() == q);
                        return Card(
                          color: exact ? scheme.primaryContainer : null,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            trailing: IconButton(
                              tooltip: marked.contains(hit.lemmaCv)
                                  ? 'Убрать из моих слов'
                                  : 'Сохранить слово',
                              icon: Icon(
                                marked.contains(hit.lemmaCv)
                                    ? Icons.bookmark
                                    : Icons.bookmark_outline,
                                color: scheme.primary,
                              ),
                              onPressed: () async {
                                await ref
                                    .read(dictionaryRepositoryProvider)
                                    .bookmark(
                                      hit.lemmaCv,
                                      !marked.contains(hit.lemmaCv),
                                    );
                                if (mounted) ref.invalidate(savedWordsProvider);
                              },
                            ),
                            title: exact
                                ? Text(
                                    hit.lemmaCv,
                                    style: text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: scheme.onPrimaryContainer,
                                      decoration: TextDecoration.underline,
                                    ),
                                  )
                                : CvText(hit.lemmaCv, style: text.titleMedium),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hit.note?.isNotEmpty == true)
                                  Text(
                                    hit.note!,
                                    style: text.labelMedium?.copyWith(
                                      color: scheme.primary,
                                    ),
                                  ),
                                Text(hit.translationRu, style: text.bodyLarge),
                                if (hit.exampleCv != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: CvText(
                                      hit.exampleCv!,
                                      style: text.bodySmall,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
