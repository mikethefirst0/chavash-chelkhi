import 'package:chuvash_chelkhe/features/habit/domain/habit_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime day(int d) => DateTime.utc(2026, 3, d);

  /// Simulates finishing exactly the goal (goal = 1) on [d].
  HabitUpdate meetGoal(HabitSnapshot h, int d, {int yesterday = 1}) =>
      HabitPolicy.onReview(
        h,
        today: day(d),
        reviewsToday: h.dailyGoalCards,
        reviewsYesterday: yesterday,
      );

  group('HabitPolicy streak', () {
    test('first goal ever starts a 1-day streak', () {
      final u = meetGoal(const HabitSnapshot(), 10, yesterday: 0);
      expect(u.goalReachedNow, isTrue);
      expect(u.habit.currentStreakDays, 1);
      expect(u.habit.lastActiveDate, day(10));
    });

    test('consecutive days increment the streak', () {
      var h = const HabitSnapshot();
      for (var d = 10; d < 14; d++) {
        h = meetGoal(h, d).habit;
      }
      expect(h.currentStreakDays, 4);
    });

    test('below goal changes nothing', () {
      const h = HabitSnapshot(dailyGoalCards: 3);
      final u = HabitPolicy.onReview(
        h,
        today: day(10),
        reviewsToday: 2,
        reviewsYesterday: 0,
      );
      expect(u.goalReachedNow, isFalse);
      expect(u.habit, h);
    });

    test('same day is never counted twice', () {
      final h = meetGoal(const HabitSnapshot(), 10, yesterday: 0).habit;
      final again = meetGoal(h, 10);
      expect(again.goalReachedNow, isFalse);
      expect(again.habit.currentStreakDays, 1);
    });

    test('missed day is covered by a freeze token (soft pause)', () {
      final h = HabitSnapshot(
        currentStreakDays: 4,
        freezeTokens: 1,
        lastActiveDate: day(10),
      );
      final u = meetGoal(h, 12, yesterday: 0);
      expect(u.frozenDaysUsed, 1);
      expect(u.streakReset, isFalse);
      expect(u.habit.currentStreakDays, 5);
      expect(u.habit.freezeTokens, 0);
    });

    test('gap larger than freeze tokens resets the streak to 1', () {
      final h = HabitSnapshot(
        currentStreakDays: 9,
        freezeTokens: 1,
        lastActiveDate: day(10),
      );
      final u = meetGoal(h, 14, yesterday: 0);
      expect(u.streakReset, isTrue);
      expect(u.habit.currentStreakDays, 1);
      expect(
        u.habit.freezeTokens,
        1,
        reason: 'tokens are not wasted on a lost streak',
      );
    });

    test('every 7 streak days earns a freeze token, capped at 2', () {
      final h = HabitSnapshot(
        currentStreakDays: 6,
        freezeTokens: 1,
        lastActiveDate: day(10),
      );
      final u = meetGoal(h, 11);
      expect(u.habit.currentStreakDays, 7);
      expect(u.freezeTokenEarned, isTrue);
      expect(u.habit.freezeTokens, 2);

      final capped = meetGoal(
        HabitSnapshot(
          currentStreakDays: 13,
          freezeTokens: 2,
          lastActiveDate: day(10),
        ),
        11,
      );
      expect(capped.freezeTokenEarned, isFalse);
      expect(capped.habit.freezeTokens, 2);
    });
  });

  group('HabitPolicy auto-escalation', () {
    /// One day where the learner does 2 cards with goal 1.
    HabitSnapshot overachieve(HabitSnapshot h, int d, int yesterdayCount) {
      h = HabitPolicy.onReview(
        h,
        today: day(d),
        reviewsToday: 1,
        reviewsYesterday: yesterdayCount,
      ).habit;
      return HabitPolicy.onReview(
        h,
        today: day(d),
        reviewsToday: 2,
        reviewsYesterday: yesterdayCount,
      ).habit;
    }

    test('suggested only after 5 consecutive days above the minimum', () {
      var h = const HabitSnapshot();
      h = overachieve(h, 10, 0);
      for (var d = 11; d <= 13; d++) {
        h = overachieve(h, d, 2);
      }
      expect(h.easyStreakDays, 4);
      expect(h.shouldSuggestGoalIncrease, isFalse);
      h = overachieve(h, 14, 2);
      expect(h.easyStreakDays, 5);
      expect(h.shouldSuggestGoalIncrease, isTrue);
    });

    test('a minimum-only day breaks the easy streak', () {
      var h = const HabitSnapshot();
      h = overachieve(h, 10, 0);
      h = overachieve(h, 11, 2);
      expect(h.easyStreakDays, 2);
      // Day 12: only the goal. Day 13: goal reached, yesterday was minimal.
      h = HabitPolicy.onReview(
        h,
        today: day(12),
        reviewsToday: 1,
        reviewsYesterday: 2,
      ).habit;
      h = HabitPolicy.onReview(
        h,
        today: day(13),
        reviewsToday: 1,
        reviewsYesterday: 1,
      ).habit;
      expect(h.easyStreakDays, 0);
      expect(h.currentStreakDays, 4, reason: 'the main streak is unaffected');
    });

    test('AUD-002: lowering goal mid-day or tiredMode=true with goal > 1 still saves streak', () {
      const lowered = HabitSnapshot(dailyGoalCards: 1);
      final loweredUpdate = HabitPolicy.onReview(
        lowered,
        today: day(10),
        reviewsToday: 3,
        reviewsYesterday: 0,
      );
      expect(loweredUpdate.goalReachedNow, isTrue);
      expect(loweredUpdate.habit.currentStreakDays, 1);

      const tired = HabitSnapshot(dailyGoalCards: 5);
      final tiredUpdate = HabitPolicy.onReview(
        tired,
        today: day(10),
        reviewsToday: 1,
        reviewsYesterday: 0,
        tiredMode: true,
      );
      expect(tiredUpdate.goalReachedNow, isTrue);
      expect(tiredUpdate.habit.currentStreakDays, 1);
    });

    test('F05: clock moving backwards (today < lastActiveDate) preserves streak and freezeTokens', () {
      final h = HabitSnapshot(
        currentStreakDays: 5,
        freezeTokens: 2,
        lastActiveDate: day(15),
      );
      final u = HabitPolicy.onReview(
        h,
        today: day(12),
        reviewsToday: 1,
        reviewsYesterday: 0,
      );
      expect(u.goalReachedNow, isFalse);
      expect(u.streakReset, isFalse);
      expect(u.frozenDaysUsed, 0);
      expect(u.habit.currentStreakDays, 5);
      expect(u.habit.freezeTokens, 2);
      expect(u.habit.lastActiveDate, day(15));
    });
  });
}
