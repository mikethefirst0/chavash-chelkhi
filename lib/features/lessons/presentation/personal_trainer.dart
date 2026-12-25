import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../domain/adaptive_sets.dart';
import '../domain/set_brief.dart';
import 'set_composer.dart';
import '../../tutor/tutor_chat.dart';

class PersonalTrainer extends ConsumerStatefulWidget {
  const PersonalTrainer({super.key});
  @override
  ConsumerState<PersonalTrainer> createState() => _PersonalTrainerState();
}

class _PersonalTrainerState extends ConsumerState<PersonalTrainer> {
  static const ratingsKey = 'trainer.ratings.v1', setsKey = 'trainer.sets.v1';
  final history = <String, bool>{}, local = <String, bool>{};
  final sets = <String, List<String>>{};
  final query = TextEditingController();
  PhraseKind kind = PhraseKind.any;
  int size = 10, pos = 0;
  bool loading = true, reveal = false, busy = false;
  List<CoursePhrase> items = [];
  String? warning;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final db = ref.read(appDatabaseProvider);
      final rows = await db
          .customSelect(
            'SELECT c.front_ru, r.rating FROM review_logs r JOIN study_cards c ON c.id=r.card_id ORDER BY r.id DESC LIMIT 1500',
          )
          .get();
      for (final r in rows) {
        final key = normal(r.read<String>('front_ru'));
        if (phraseBank.containsKey(key)) {
          history.putIfAbsent(key, () => r.read<int>('rating') <= 2);
        }
      }
      final ratings = jsonDecode(await db.getMeta(ratingsKey) ?? '{}');
      if (ratings is Map) {
        for (final e in ratings.entries) {
          if (phraseBank.containsKey(e.key) && e.value is bool) {
            local[e.key as String] = e.value as bool;
          }
        }
      }
      history.addAll(local);
      final saved = jsonDecode(await db.getMeta(setsKey) ?? '{}');
      if (saved is Map) {
        for (final e in saved.entries) {
          if (e.key is! String || e.value is! List) continue;
          final keys = (e.value as List)
              .whereType<String>()
              .where(phraseBank.containsKey)
              .toSet()
              .take(20)
              .toList();
          if (keys.isNotEmpty) sets[e.key as String] = keys;
        }
      }
    } on Object {
      warning = 'Не удалось прочитать историю.';
    }
    if (mounted) setState(() => loading = false);
  }

  void open(List<CoursePhrase> list) => setState(() {
    items = list;
    pos = 0;
    reveal = false;
    warning = list.isEmpty
        ? 'Нет совпадений. Попробуйте основу слова, например «книг», или уберите фильтр.'
        : null;
  });
  Future<void> compose(bool ai) async {
    final result = await Navigator.of(context).push<List<CoursePhrase>>(
      MaterialPageRoute(
        builder: (_) => SetComposer(brief: SetBrief(kind, size), ai: ai),
      ),
    );
    if (mounted && result != null && result.isNotEmpty) open(result);
  }

  Future<void> save() async {
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        String value = '';
        return AlertDialog(
          title: const Text('Название набора'),
          content: TextField(
            autofocus: true,
            maxLength: 50,
            onChanged: (s) => value = s.trim(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (value.isNotEmpty) Navigator.pop(ctx, value);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
    if (!mounted || name == null) return;
    if (sets.containsKey(name)) {
      setState(() => warning = 'Такое название уже есть. Выберите другое.');
      return;
    }
    await persist({...sets, name: items.map((e) => e.key).toList()});
  }

  Future<void> persist(Map<String, List<String>> next) async {
    setState(() => busy = true);
    try {
      await ref.read(appDatabaseProvider).setMeta(setsKey, jsonEncode(next));
      sets
        ..clear()
        ..addAll(next);
      warning = items.isEmpty ? null : 'Набор сохранён';
    } on Object {
      warning = 'Не удалось сохранить набор.';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> rate(bool difficult) async {
    setState(() => busy = true);
    final key = items[pos].key;
    try {
      await ref
          .read(appDatabaseProvider)
          .setMeta(ratingsKey, jsonEncode({...local, key: difficult}));
      history[key] = local[key] = difficult;
      pos++;
      reveal = false;
      warning = null;
    } on Object {
      warning = 'Не удалось сохранить оценку. Попробуйте снова.';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final done = pos >= items.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Мои тренировки')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (warning != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(warning!),
                    ),
                  if (items.isEmpty) ...[
                    Text('Соберите свой набор', style: t.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      history.isEmpty
                          ? 'Первый набор собирается по фильтрам. Оценивайте ответы, чтобы обучить локальную нейросеть.'
                          : 'Локальная нейросеть учитывает оценки по ${history.length} фразам и чаще предлагает трудные.',
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: query,
                      decoration: const InputDecoration(
                        labelText: 'Слова или части слов',
                        hintText: 'книг, чита, библиотек',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final k in PhraseKind.values)
                          ChoiceChip(
                            label: Text(k.label),
                            selected: kind == k,
                            onSelected: (_) => setState(() => kind = k),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Сколько фраз включить', style: t.titleSmall),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final n in [5, 10, 20])
                          ChoiceChip(
                            label: Text('До $n'),
                            selected: size == n,
                            onSelected: (_) => setState(() => size = n),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () => open(
                              makeSet(
                                history,
                                kind: kind,
                                size: size,
                                query: query.text,
                              ),
                            ),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Собрать тренировку'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Локальный подбор работает без интернета. Для ручного выбора и ИИ-чата используются выбранные тип и размер набора.',
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: busy ? null : () => compose(true),
                      icon: const Icon(Icons.forum_outlined),
                      label: const Text('Собрать через ИИ-чат'),
                    ),
                    TextButton.icon(
                      onPressed: busy ? null : () => compose(false),
                      icon: const Icon(Icons.checklist),
                      label: const Text('Выбрать фразы вручную'),
                    ),
                    if (sets.isNotEmpty) ...[
                      const Divider(height: 32),
                      Text('Мои наборы', style: t.titleLarge),
                      for (final e in sets.entries)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(e.key),
                          subtitle: Text('Фраз: ${e.value.length}'),
                          onTap: busy
                              ? null
                              : () => open(
                                  e.value.map((k) => phraseBank[k]!).toList(),
                                ),
                          trailing: IconButton(
                            tooltip: 'Удалить набор',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: busy
                                ? null
                                : () async {
                                    final yes = await showDialog<bool>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: const Text('Удалить набор?'),
                                        content: Text(e.key),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(c),
                                            child: const Text('Отмена'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(c, true),
                                            child: const Text('Удалить'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (yes == true && mounted) {
                                      await persist({...sets}..remove(e.key));
                                    }
                                  },
                          ),
                        ),
                    ],
                  ] else ...[
                    LinearProgressIndicator(value: pos / items.length),
                    const SizedBox(height: 16),
                    if (!done) ...[
                      Text(
                        'Переведите на чувашский · ${pos + 1} из ${items.length}',
                        style: t.labelLarge,
                      ),
                      Card(
                        color: colors.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                items[pos].pair.ru,
                                style: t.headlineSmall?.copyWith(
                                  color: colors.onSecondaryContainer,
                                ),
                              ),
                              if (reveal) ...[
                                const Divider(height: 32),
                                SelectableText(
                                  items[pos].pair.cv,
                                  style: t.headlineSmall?.copyWith(
                                    color: colors.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (!reveal)
                        FilledButton(
                          onPressed: () => setState(() => reveal = true),
                          child: const Text('Показать перевод'),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          children: [
                            OutlinedButton(
                              onPressed: busy ? null : () => rate(true),
                              child: const Text('Трудно'),
                            ),
                            FilledButton(
                              onPressed: busy ? null : () => rate(false),
                              child: const Text('Помню'),
                            ),
                          ],
                        ),
                      TextButton.icon(
                        onPressed: busy
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TutorChat(phrase: items[pos]),
                                ),
                              ),
                        icon: const Icon(Icons.school_outlined),
                        label: const Text('Разобрать с репетитором'),
                      ),
                    ] else ...[
                      Text(
                        'Готово · ${items.length} из ${items.length}',
                        style: t.headlineSmall,
                      ),
                      for (final p in items)
                        ListTile(
                          title: Text(p.pair.ru),
                          subtitle: Text(p.pair.cv),
                          trailing: Icon(
                            history[p.key] == true ? Icons.replay : Icons.check,
                          ),
                        ),
                      if (items.any((p) => history[p.key] == true))
                        FilledButton(
                          onPressed: () => open(
                            items.where((p) => history[p.key] == true).toList(),
                          ),
                          child: const Text('Повторить трудные'),
                        ),
                    ],
                    const Divider(height: 32),
                    OutlinedButton.icon(
                      onPressed: busy ? null : save,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Сохранить набор'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              items = [];
                              warning = null;
                            }),
                      child: const Text('К выбору тренировки'),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
