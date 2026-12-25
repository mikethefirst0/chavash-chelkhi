import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/chuvash_icon.dart';
import '../../../core/providers.dart';
import '../../habit/domain/habit_policy.dart';
import '../../lessons/data/lesson_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessons = ref.watch(lessonsProvider);
    final habit = ref.watch(habitProvider);
    final due = ref.watch(dueCountProvider);
    final tip = ref.watch(humorTipProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: ChuvashIcon(ChuvashIcons.brand),
        ),
        titleSpacing: 4,
        title: Text(
          'Чӑваш чӗлхи',
          style: text.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.45,
          ),
        ),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 370)
            IconButton(
              tooltip: 'Словарь',
              onPressed: () => context.push('/dictionary'),
              icon: const Icon(Icons.menu_book_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (habit case AsyncData(value: final h)) _HabitCard(habit: h),
          if (lessons case AsyncData(value: final list))
            if (list.isNotEmpty)
              _CoursePath(
                modules: [
                  for (
                    var i = 1;
                    i <= (list.any((l) => l.moduleIndex > 7) ? 14 : 7);
                    i++
                  )
                    (
                      total: list.where((l) => l.moduleIndex == i).length,
                      done: list
                          .where((l) => l.moduleIndex == i && l.isCompleted)
                          .length,
                    ),
                ],
              ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const ChuvashIcon(ChuvashIcons.ornamentDiamond),
              title: const Text('Повторение карточек'),
              subtitle: Text(switch (due) {
                AsyncData(value: final n) when n > 0 => 'К повторению: $n',
                AsyncData() => 'На сегодня всё повторено',
                _ => '…',
              }),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                context.go('/review');
                ref.invalidate(dueCountProvider);
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bookmarks_outlined),
              title: const Text('Словарь и мои слова'),
              subtitle: const Text('Чувашский ↔ русский'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/dictionary'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Уроки', style: text.titleMedium),
          const SizedBox(height: 8),
          switch (lessons) {
            AsyncData(value: final list) => () {
              final uncompleted = list.where((l) => !l.isCompleted).toList();
              final preview = (uncompleted.isNotEmpty ? uncompleted : list)
                  .take(3);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final l in preview)
                    Card(
                      child: ListTile(
                        leading: ChuvashIcon(
                          l.isModuleCheckpoint
                              ? ChuvashIcons.ornamentDiamond
                              : ChuvashIcons.treeOfLife,
                        ),
                        title: Text(
                          l.isModuleCheckpoint
                              ? l.title
                              : 'Урок ${l.orderIndex}. ${l.title}',
                        ),
                        subtitle: Text('Модуль ${l.moduleIndex} · ${l.level}'),
                        trailing: l.isCompleted
                            ? const Icon(Icons.check_circle)
                            : const Icon(Icons.chevron_right),
                        onTap: () => context.push('/lesson/${l.id}'),
                      ),
                    ),
                  if (list.length > 3)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => context.go('/lessons'),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(
                          'Все уроки (${list.where((l) => !l.isModuleCheckpoint).length})',
                        ),
                      ),
                    ),
                ],
              );
            }(),
            AsyncError(:final error) => Text('Ошибка: $error'),
            _ => const LinearProgressIndicator(),
          },
          if (tip case AsyncData(value: final t?)) ...[
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  spacing: 12,
                  children: [
                    const Icon(Icons.lightbulb_outline),
                    Expanded(child: Text(t.jokeText)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CoursePath extends StatelessWidget {
  const _CoursePath({required this.modules});
  final List<({int total, int done})> modules;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final total = modules.fold<int>(0, (n, m) => n + m.total);
    final done = modules.fold<int>(0, (n, m) => n + m.done);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            c.primaryContainer,
            Color.alphaBlend(
              c.secondary.withValues(alpha: 0.09),
              c.primaryContainer,
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Путь к B1',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: c.onPrimaryContainer,
                  ),
                ),
              ),
              const ChuvashIcon(ChuvashIcons.treeOfLife, size: 36),
            ],
          ),
          Text(
            'Уроки и проверки: $done из $total',
            style: TextStyle(color: c.onPrimaryContainer),
          ),
          const SizedBox(height: 14),
          for (var start = 0; start < modules.length; start += 7)
            Row(
              children: [
                for (final (i, m) in modules.indexed.skip(start).take(7))
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        children: [
                          TweenAnimationBuilder<double>(
                            duration: Duration(
                              milliseconds:
                                  MediaQuery.disableAnimationsOf(context)
                                  ? 0
                                  : 420,
                            ),
                            tween: Tween(
                              begin: 0,
                              end: m.total == 0 ? 0 : m.done / m.total,
                            ),
                            builder: (_, value, _) => LinearProgressIndicator(
                              semanticsLabel:
                                  'Модуль ${i + 1}: ${m.done} из ${m.total}',
                              borderRadius: BorderRadius.circular(8),
                              minHeight: 9,
                              value: value,
                              backgroundColor: c.onPrimaryContainer.withValues(
                                alpha: 0.13,
                              ),
                              color: c.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${i + 1}',
                            style: TextStyle(color: c.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  const _HabitCard({required this.habit});

  final HabitSnapshot habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final goal = habit.dailyGoalCards;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 12,
              children: [
                const ChuvashIcon(
                  ChuvashIcons.sunRosette,
                  size: 40,
                  semanticLabel: 'Стрик',
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Стрик: ${habit.currentStreakDays} дн.',
                        style: text.titleLarge,
                      ),
                      Text(
                        goal == 1
                            ? 'Цель: 1 карточка в день · режим тюленя'
                            : 'Цель: $goal карточек в день',
                      ),
                    ],
                  ),
                ),
                Tooltip(
                  message: 'Заморозки хуплу: пропуск дня не сжигает стрик',
                  child: Semantics(
                    label: 'Заморозки хуплу: ${habit.freezeTokens}',
                    excludeSemantics: true,
                    child: Chip(label: Text('❄ ${habit.freezeTokens}')),
                  ),
                ),
              ],
            ),
            if (habit.shouldSuggestGoalIncrease)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '5 дней подряд больше минимума. '
                      'Поднимем цель до ${HabitPolicy.nextGoalStep(goal)}?',
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await ref
                            .read(reviewRepositoryProvider)
                            .setDailyGoal(HabitPolicy.nextGoalStep(goal));
                      } on Object catch (e) {
                        if (context.mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Не удалось обновить цель: $e'),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Давай'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
