import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../domain/adaptive_sets.dart';
import '../domain/set_brief.dart';
import '../../tutor/tutor_client.dart';
import '../../tutor/tutor_settings.dart';

class SetComposer extends StatefulWidget {
  const SetComposer({super.key, required this.brief, required this.ai});
  final SetBrief brief;
  final bool ai;
  @override
  State<SetComposer> createState() => _SetComposerState();
}

class _SetComposerState extends State<SetComposer> {
  final goal = TextEditingController(), answer = TextEditingController();
  final chosen = <CoursePhrase>[];
  final client = TutorClient();
  bool requesting = false;
  String search = '';
  String? error;
  bool copied = false;
  late bool ai = widget.ai;
  bool preview = false;
  @override
  void dispose() {
    client.cancel();
    goal.dispose();
    answer.dispose();
    super.dispose();
  }

  Future<void> generate() async {
    if (requesting) return;
    setState(() {
      requesting = true;
      error = null;
    });
    try {
      final prompt = widget.brief.prompt(goal.text);
      var c = await TutorStore.read();
      if (!mounted) return;
      c ??= await editTutor(context);
      if (!mounted || c == null) return;
      if (c.onDevice) {
        final batch = widget.brief.compact(goal.text);
        final response = await client.ask(
          c,
          'Выбирай только номера из списка. Нужен JSON без пояснений.',
          batch.prompt,
        );
        if (!mounted) return;
        final items = widget.brief.parseCompact(response, batch.choices);
        setState(() {
          chosen
            ..clear()
            ..addAll(items);
          ai = false;
          preview = true;
        });
        FocusScope.of(context).unfocus();
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Собрать тренировку?'),
          content: SingleChildScrollView(
            child: Text(
              'Сервер: ${c!.endpoint.authority}\nМодель: ${c.model}\n\nБудут отправлены описание и русские фразы курса с кодами. Без оценок и истории. Сервис может взимать плату.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Отправить'),
            ),
          ],
        ),
      );
      if (!mounted || ok != true) return;
      final response = await client.ask(
        c,
        'Выбирай только предоставленные коды. Верни JSON-массив строк без пояснений.',
        prompt,
      );
      if (!mounted) return;
      final list = widget.brief.parse(response);
      setState(() {
        chosen
          ..clear()
          ..addAll(list);
        ai = false;
        preview = true;
      });
      FocusScope.of(context).unfocus();
    } on TutorError catch (e) {
      if (mounted) setState(() => error = e.message);
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => requesting = false);
    }
  }

  Future<void> copy() async {
    try {
      final prompt = widget.brief.prompt(goal.text);
      await Clipboard.setData(ClipboardData(text: prompt));
      if (mounted) {
        setState(() {
          copied = true;
          error = null;
        });
      }
    } on FormatException catch (e) {
      setState(() => error = e.message);
    } on Object {
      if (mounted) {
        setState(() => error = 'Буфер обмена недоступен. Попробуйте ещё раз.');
      }
    }
  }

  void importAnswer() {
    try {
      final list = widget.brief.parse(answer.text);
      setState(() {
        chosen
          ..clear()
          ..addAll(list);
        error = null;
        ai = false;
        preview = true;
      });
      FocusScope.of(context).unfocus();
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.brief;
    final t = Theme.of(context).textTheme;
    final rows = preview
        ? chosen
        : b.candidates.values
              .where(
                (p) =>
                    p.key.contains(search) ||
                    normal(p.pair.cv).contains(search),
              )
              .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          ai
              ? 'Запрос для ИИ'
              : preview
              ? 'Порядок фраз'
              : 'Выбор фраз',
        ),
      ),
      bottomNavigationBar: ai
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: FilledButton.icon(
                  onPressed: chosen.isEmpty
                      ? null
                      : () => Navigator.pop(context, chosen.toList()),
                  icon: const Icon(Icons.play_arrow),
                  label: Text('Начать · ${chosen.length} из ${b.limit}'),
                ),
              ),
            ),
      body: SafeArea(
        child: ai
            ? Column(
                children: [
                  Expanded(
                    child: ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          '${b.kind.label} · до ${b.limit} фраз',
                          style: t.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: goal,
                          enabled: !requesting,
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 400,
                          onChanged: (_) => setState(() {
                            copied = false;
                            error = null;
                          }),
                          decoration: const InputDecoration(
                            labelText: 'Что хотите отработать?',
                            hintText: 'Спросить дорогу до библиотеки и уточнить, где выходить из автобуса',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const Text(
                          'Отправьте задание своей модели или скопируйте запрос для другого чата. Оценки и история занятий не включаются.',
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: requesting ? null : generate,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Собрать в приложении'),
                        ),
                        if (requesting) const LinearProgressIndicator(),
                        OutlinedButton.icon(
                          onPressed: requesting ? null : copy,
                          icon: Icon(copied ? Icons.check : Icons.copy),
                          label: Text(
                            copied ? 'Запрос скопирован' : 'Скопировать запрос',
                          ),
                        ),
                        const Divider(height: 32),
                        Text('Ответ из ИИ-чата', style: t.titleMedium),
                        const SizedBox(height: 8),
                        const Text(
                          'Вставьте запрос в выбранный чат. Скопируйте ответ со списком кодов и вставьте сюда. Переводы будут взяты из курса.',
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: answer,
                          onChanged: (_) {
                            if (error != null) setState(() => error = null);
                          },
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 4096,
                          decoration: const InputDecoration(
                            labelText: 'Список кодов',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: requesting ? null : importAnswer,
                        icon: const Icon(Icons.playlist_add_check),
                        label: const Text('Проверить набор'),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(b.kind.label, style: t.titleMedium),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            search = '';
                            preview = !preview;
                          }),
                          child: Text(
                            preview
                                ? 'Добавить фразы'
                                : 'Выбрано: ${chosen.length}',
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!preview)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: TextField(
                        onChanged: (v) => setState(() => search = normal(v)),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Поиск на двух языках',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        preview
                            ? 'Выберите фразы, чтобы начать.'
                            : 'По этому запросу ничего нет.',
                      ),
                    ),
                  Expanded(
                    child: ListView.builder(
                      key: ValueKey(preview),
                      itemCount: rows.length,
                      itemBuilder: (context, i) {
                        final p = rows[i];
                        final selected = chosen.contains(p);
                        if (preview) {
                          return ListTile(
                            title: Text(p.pair.ru),
                            subtitle: Text(p.pair.cv),
                            leading: IconButton(
                              tooltip: 'Переместить выше',
                              onPressed: i == 0
                                  ? null
                                  : () => setState(() {
                                      chosen.removeAt(i);
                                      chosen.insert(i - 1, p);
                                    }),
                              icon: const Icon(Icons.arrow_upward),
                            ),
                            trailing: IconButton(
                              tooltip: 'Убрать из набора',
                              onPressed: () =>
                                  setState(() => chosen.removeAt(i)),
                              icon: const Icon(Icons.close),
                            ),
                          );
                        }
                        return CheckboxListTile(
                          title: Text(p.pair.ru),
                          subtitle: Text(p.pair.cv),
                          value: selected,
                          onChanged: !selected && chosen.length >= b.limit
                              ? null
                              : (v) => setState(() {
                                  if (v == true) {
                                    chosen.add(p);
                                  } else {
                                    chosen.remove(p);
                                  }
                                }),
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
