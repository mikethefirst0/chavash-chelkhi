import 'habit_policy.dart';

/// Self-ironic achievement progress (blueprint §3).
class AchievementStatus {
  const AchievementStatus({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final int progress;
  final int target;

  bool get unlocked => progress >= target;
}

/// Evaluates all 5 self-ironic achievements from persisted habit & review stats.
List<AchievementStatus> evaluateAchievements({
  required HabitSnapshot habit,
  required int totalReviews,
  required int cleanDiacriticReviews,
}) => [
  AchievementStatus(
    id: 'one_warrior',
    title: 'Один в поле воин',
    description: 'Выполнил дневную цель в 1 карточку',
    progress: habit.currentStreakDays >= 1 || totalReviews >= 1 ? 1 : 0,
    target: 1,
  ),
  AchievementStatus(
    id: 'ten_in_a_row',
    title: 'Десятка с дивана',
    description: '10 карточек повторено без надрыва',
    progress: totalReviews.clamp(0, 10),
    target: 10,
  ),
  AchievementStatus(
    id: 'couch_chuvash',
    title: 'Чувашский на диване',
    description: '3 раза нажал «Я устал», но не бросил',
    progress: habit.tiredModeUsedCount.clamp(0, 3),
    target: 3,
  ),
  AchievementStatus(
    id: 'diacritics_master',
    title: 'Повелитель ӑ-ӗ-ӳ-ҫ',
    description: '50 карточек без ошибок в диакритике',
    progress: cleanDiacriticReviews.clamp(0, 50),
    target: 50,
  ),
  AchievementStatus(
    id: 'huplu_keeper',
    title: 'Хранитель хуплу',
    description: 'Стрик 7 дней подряд с заботой о себе',
    progress: habit.currentStreakDays.clamp(0, 7),
    target: 7,
  ),
];
