/// Micro-habit rules from blueprint section 2 («Метод минимальных усилий»).
///
/// Pure functions over [HabitSnapshot]; persistence lives in the repository.
library;

/// A local calendar day, normalised to UTC midnight for storage/comparison.
DateTime calendarDay(DateTime localMoment) =>
    DateTime.utc(localMoment.year, localMoment.month, localMoment.day);

class HabitSnapshot {
  const HabitSnapshot({
    this.dailyGoalCards = 1,
    this.currentStreakDays = 0,
    this.easyStreakDays = 0,
    this.freezeTokens = 1,
    this.lastActiveDate,
    this.tiredModeUsedCount = 0,
  });

  final int dailyGoalCards;
  final int currentStreakDays;

  /// Consecutive days on which the learner did more than the daily goal.
  final int easyStreakDays;

  /// «Заморозка хуплу»: each token covers one missed day.
  final int freezeTokens;

  /// Calendar day the daily goal was last met.
  final DateTime? lastActiveDate;
  final int tiredModeUsedCount;

  /// Offer a gentle +1–2 goal increase only after 5 «over the minimum» days.
  bool get shouldSuggestGoalIncrease =>
      easyStreakDays >= HabitPolicy.escalationAfterDays;

  HabitSnapshot copyWith({
    int? dailyGoalCards,
    int? currentStreakDays,
    int? easyStreakDays,
    int? freezeTokens,
    DateTime? lastActiveDate,
    int? tiredModeUsedCount,
  }) => HabitSnapshot(
    dailyGoalCards: dailyGoalCards ?? this.dailyGoalCards,
    currentStreakDays: currentStreakDays ?? this.currentStreakDays,
    easyStreakDays: easyStreakDays ?? this.easyStreakDays,
    freezeTokens: freezeTokens ?? this.freezeTokens,
    lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    tiredModeUsedCount: tiredModeUsedCount ?? this.tiredModeUsedCount,
  );

  @override
  bool operator ==(Object other) =>
      other is HabitSnapshot &&
      other.dailyGoalCards == dailyGoalCards &&
      other.currentStreakDays == currentStreakDays &&
      other.easyStreakDays == easyStreakDays &&
      other.freezeTokens == freezeTokens &&
      other.lastActiveDate == lastActiveDate &&
      other.tiredModeUsedCount == tiredModeUsedCount;

  @override
  int get hashCode => Object.hash(
    dailyGoalCards,
    currentStreakDays,
    easyStreakDays,
    freezeTokens,
    lastActiveDate,
    tiredModeUsedCount,
  );

  @override
  String toString() =>
      'HabitSnapshot(goal: $dailyGoalCards, streak: $currentStreakDays, '
      'easy: $easyStreakDays, freeze: $freezeTokens, last: $lastActiveDate)';
}

/// What changed after a review.
class HabitUpdate {
  const HabitUpdate({
    required this.habit,
    this.goalReachedNow = false,
    this.frozenDaysUsed = 0,
    this.streakReset = false,
    this.freezeTokenEarned = false,
  });

  final HabitSnapshot habit;

  /// The review that just happened completed today's goal.
  final bool goalReachedNow;

  /// Missed days covered by freeze tokens (streak paused, not burned).
  final int frozenDaysUsed;
  final bool streakReset;
  final bool freezeTokenEarned;
}

abstract final class HabitPolicy {
  static const escalationAfterDays = 5;
  static const maxFreezeTokens = 2;

  /// A freeze token is earned every this many streak days.
  static const freezeTokenEveryDays = 7;

  /// Gentle escalation ladder from `DECISIONS.md` Branch 2: 1 -> 3 -> 5 -> 10 (+2).
  static int nextGoalStep(int currentGoal) {
    if (currentGoal < 3) return 3;
    if (currentGoal < 5) return 5;
    if (currentGoal < 10) return 10;
    return currentGoal + 2;
  }

  /// Applies one review.
  ///
  /// [reviewsToday] includes the review being applied; [reviewsYesterday] is
  /// the total for the previous calendar day.
  static HabitUpdate onReview(
    HabitSnapshot habit, {
    required DateTime today,
    required int reviewsToday,
    required int reviewsYesterday,
    bool tiredMode = false,
  }) {
    final day = calendarDay(today);
    final goal = habit.dailyGoalCards;
    final goalMetToday =
        habit.lastActiveDate != null && !day.isAfter(habit.lastActiveDate!);

    if (!goalMetToday && (reviewsToday >= goal || tiredMode)) {
      return _onGoalReached(
        habit,
        day: day,
        exceededYesterday: reviewsYesterday > goal,
      );
    }
    if (reviewsToday == goal + 1) {
      // First time today the learner went beyond the minimum.
      final easy = reviewsYesterday > goal ? habit.easyStreakDays + 1 : 1;
      return HabitUpdate(habit: habit.copyWith(easyStreakDays: easy));
    }
    return HabitUpdate(habit: habit);
  }

  static HabitUpdate _onGoalReached(
    HabitSnapshot habit, {
    required DateTime day,
    required bool exceededYesterday,
  }) {
    final last = habit.lastActiveDate;
    if (last != null && !day.isAfter(last)) {
      // Already counted today (e.g. the goal was lowered mid-day).
      return HabitUpdate(habit: habit);
    }

    final gapDays = last == null ? null : day.difference(last).inDays;
    var streak = habit.currentStreakDays;
    var tokens = habit.freezeTokens;
    var frozen = 0;
    var reset = false;

    if (gapDays == null) {
      streak = 1;
    } else if (gapDays == 1) {
      streak += 1;
    } else {
      final missed = gapDays - 1;
      if (tokens >= missed) {
        tokens -= missed;
        frozen = missed;
        streak += 1;
      } else {
        streak = 1;
        reset = true;
      }
    }

    var earned = false;
    if (streak % freezeTokenEveryDays == 0 && tokens < maxFreezeTokens) {
      tokens += 1;
      earned = true;
    }

    // The easy streak only survives if yesterday was also «over the minimum».
    final easy = (gapDays == 1 && exceededYesterday) ? habit.easyStreakDays : 0;

    return HabitUpdate(
      habit: habit.copyWith(
        currentStreakDays: streak,
        freezeTokens: tokens,
        easyStreakDays: easy,
        lastActiveDate: day,
      ),
      goalReachedNow: true,
      frozenDaysUsed: frozen,
      streakReset: reset,
      freezeTokenEarned: earned,
    );
  }
}
