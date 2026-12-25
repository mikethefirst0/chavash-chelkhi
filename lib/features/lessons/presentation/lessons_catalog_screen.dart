import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/chuvash_icon.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../data/lesson_repository.dart';
import 'personal_trainer.dart';

const _moduleTitles = <int, String>{
  1: 'Базовые опоры и движение',
  2: 'Действия, отрицания и просьбы',
  3: 'Люди, город и помощь',
  4: 'Множественное число, желания и нужда',
  5: 'Прошедшее время и рассказ',
  6: 'Умения, возможности и кафе',
  7: 'Числа, время, транспорт и маршрут',
  8: 'Практика: предметы и направление',
  9: 'Практика: занятия и просьбы',
  10: 'Практика: вопросы о людях и городе',
  11: 'Практика: желания и обязанности',
  12: 'Практика: рассказ о прошлом',
  13: 'Практика: умения, разрешения и заказы',
  14: 'Практика: покупки, расписание и дорога',
  15: 'B1+ · Связный рассказ и уточнение',
  16: 'B2 · Сравнение и аргументация',
  17: 'C1 · Дискуссия и критический пересказ',
};

const _levelFilters = ['Все', 'A0', 'A1', 'A2', 'B1', 'B1+', 'B2', 'C1'];

/// Core and practice modules with level filtering.
class LessonsCatalogScreen extends ConsumerStatefulWidget {
  const LessonsCatalogScreen({super.key});

  @override
  ConsumerState<LessonsCatalogScreen> createState() =>
      _LessonsCatalogScreenState();
}

class _LessonsCatalogScreenState extends ConsumerState<LessonsCatalogScreen> {
  String _selectedLevel = 'Все';
  bool _practice = false;

  @override
  Widget build(BuildContext context) {
    final lessons = ref.watch(lessonsProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Уроки курса'),
        actions: [
          if (lessons.value?.any((l) => l.moduleIndex > 7) ?? false)
            TextButton(
              onPressed: () => setState(() {
                _practice = !_practice;
                _selectedLevel = 'Все';
              }),
              child: Text(_practice ? 'Весь курс' : 'Практика'),
            ),
        ],
      ),
      body: switch (lessons) {
        AsyncData(value: final list) => _CatalogBody(
          key: ValueKey(_practice),
          lessons: _practice
              ? list.where((l) => l.moduleIndex > 7).toList()
              : list,
          selectedLevel: _selectedLevel,
          onSelectLevel: (level) => setState(() => _selectedLevel = level),
          text: text,
          scheme: scheme,
        ),
        AsyncError(:final error) => Center(child: Text('Ошибка: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _CatalogBody extends StatelessWidget {
  const _CatalogBody({
    super.key,
    required this.lessons,
    required this.selectedLevel,
    required this.onSelectLevel,
    required this.text,
    required this.scheme,
  });

  final List<Lesson> lessons;
  final String selectedLevel;
  final ValueChanged<String> onSelectLevel;
  final TextTheme text;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final units = lessons.where((l) => !l.isModuleCheckpoint);
    final completedTotal = units.where((l) => l.isCompleted).length;
    final checks = lessons.where((l) => l.isModuleCheckpoint);
    final filtered = selectedLevel == 'Все'
        ? lessons
        : lessons.where((l) => l.level == selectedLevel).toList();

    final grouped = <int, List<Lesson>>{};
    for (final lesson in filtered) {
      grouped.putIfAbsent(lesson.moduleIndex, () => []).add(lesson);
    }
    final moduleIds = grouped.keys.toList()..sort();

    final items = <_CatalogItem>[
      const _HeaderItem(),
      for (final moduleIndex in moduleIds) ...[
        _ModuleHeaderItem(
          moduleIndex: moduleIndex,
          lessons: grouped[moduleIndex]!,
        ),
        for (final l in grouped[moduleIndex]!) _LessonItem(lesson: l),
      ],
      const _RoadmapItem(),
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, index) => switch (items[index]) {
        _HeaderItem() => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      const ChuvashIcon(ChuvashIcons.treeOfLife, size: 28),
                      Expanded(
                        child: Text(
                          'Пройдено: $completedTotal из ${units.length} уроков',
                          style: text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  if (checks.isNotEmpty)
                    Text(
                      'Проверки: ${checks.where((l) => l.isCompleted).length} из ${checks.length}',
                      style: text.labelMedium,
                    ),
                  LinearProgressIndicator(
                    value: units.isEmpty ? 0 : completedTotal / units.length,
                    semanticsLabel: 'Прогресс курса',
                    semanticsValue: units.isEmpty
                        ? '0%'
                        : '${((completedTotal / units.length) * 100).round()}%',
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PersonalTrainer(),
                          ),
                        ),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Персональная тренировка'),
                  ),
                  if (const ['B1+', 'B2', 'C1'].contains(selectedLevel))
                    const Text(
                      'Уровень задания по устной речи. Опорные фразы взяты из базового курса.',
                    ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final level in _levelFilters)
                        ChoiceChip(
                          label: Text(level),
                          selected: selectedLevel == level,
                          onSelected: (_) => onSelectLevel(level),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        _ModuleHeaderItem(:final moduleIndex, :final lessons) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: _ModuleHeader(
            moduleIndex: moduleIndex,
            lessons: lessons,
            text: text,
          ),
        ),
        _LessonItem(:final lesson) => Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: lesson.isCompleted
                  ? scheme.primary
                  : scheme.secondaryContainer,
              foregroundColor: lesson.isCompleted
                  ? scheme.onPrimary
                  : scheme.onSecondaryContainer,
              child: lesson.isCompleted
                  ? const Icon(Icons.done)
                  : lesson.isModuleCheckpoint
                  ? const Icon(Icons.flag_outlined)
                  : Text('${lesson.orderIndex}'),
            ),
            title: Text(
              lesson.isModuleCheckpoint
                  ? lesson.title
                  : 'Урок ${lesson.orderIndex}. ${lesson.title}',
            ),
            subtitle: Text(
              lesson.isModuleCheckpoint
                  ? 'Итоговая проверка · ${lesson.level}'
                  : 'Уровень ${lesson.level}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/lesson/${lesson.id}'),
          ),
        ),
        _RoadmapItem() => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Card(
            color: scheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  const Row(
                    spacing: 12,
                    children: [
                      ChuvashIcon(ChuvashIcons.ornamentDiamond, size: 32),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text('Практикумы B1+ · B2 · C1'),
                            Text(
                              'От связного пересказа к дискуссии. Используйте словарь, чтобы подобрать слова для своего ответа.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/dictionary'),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Открыть словарь'),
                  ),
                ],
              ),
            ),
          ),
        ),
      },
    );
  }
}

sealed class _CatalogItem {
  const _CatalogItem();
}

final class _HeaderItem extends _CatalogItem {
  const _HeaderItem();
}

final class _ModuleHeaderItem extends _CatalogItem {
  const _ModuleHeaderItem({required this.moduleIndex, required this.lessons});

  final int moduleIndex;
  final List<Lesson> lessons;
}

final class _LessonItem extends _CatalogItem {
  const _LessonItem({required this.lesson});

  final Lesson lesson;
}

final class _RoadmapItem extends _CatalogItem {
  const _RoadmapItem();
}

class _ModuleHeader extends StatelessWidget {
  const _ModuleHeader({
    required this.moduleIndex,
    required this.lessons,
    required this.text,
  });

  final int moduleIndex;
  final List<Lesson> lessons;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final completed = lessons.where((l) => l.isCompleted).length;
    final level = lessons.first.level;
    final subtitle = _moduleTitles[moduleIndex];
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Модуль $moduleIndex · $level', style: text.titleMedium),
                if (subtitle != null) Text(subtitle, style: text.bodySmall),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                '$completed / ${lessons.length}',
                style: text.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
