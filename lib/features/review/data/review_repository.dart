import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fsrs/fsrs.dart' as fsrs;

import '../../../core/database/app_database.dart';
import '../../habit/domain/habit_policy.dart';
import '../domain/fsrs_scheduling_service.dart';

/// A study card that is due now, together with its scheduling snapshot.
class DueCard {
  const DueCard({required this.card, required this.snapshot});

  final StudyCard card;
  final CardSnapshot snapshot;
}

class ReviewResult {
  const ReviewResult({required this.outcome, required this.habitUpdate});

  final ScheduleOutcome outcome;
  final HabitUpdate habitUpdate;
}

class ReviewStats {
  const ReviewStats({
    required this.totalReviews,
    required this.reviewsToday,
    required this.cleanDiacriticReviews,
  });

  final int totalReviews;
  final int reviewsToday;
  final int cleanDiacriticReviews;
}

class CardNotFoundException implements Exception {
  const CardNotFoundException(this.cardId);

  final int cardId;

  @override
  String toString() => 'CardNotFoundException: no study card with id $cardId';
}

class ReviewConflictException implements Exception {
  const ReviewConflictException(
    this.cardId,
    this.expectedReps,
    this.actualReps,
  );

  final int cardId;
  final int expectedReps;
  final int actualReps;

  @override
  String toString() =>
      'ReviewConflictException: card $cardId expected reps=$expectedReps, got $actualReps';
}

/// Persists reviews: FSRS state, review log and habit state change together.
class ReviewRepository {
  ReviewRepository(this._db, this._scheduler, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final FsrsSchedulingService _scheduler;
  final DateTime Function() _clock;

  /// The next card to study: overdue reviews first, then new cards.
  Future<DueCard?> nextDueCard({DateTime? now}) async {
    final nowUtc = (now ?? _clock()).toUtc();
    final states = _db.fsrsStates;
    final cards = _db.studyCards;
    final isNewCard = states.cardId.isNull() | states.reps.equals(0);
    final query =
        _db.select(cards).join([
            leftOuterJoin(states, states.cardId.equalsExp(cards.id)),
          ])
          ..where(
            states.cardId.isNull() |
                states.dueUtc.isSmallerOrEqualValue(nowUtc),
          )
          ..orderBy([
            OrderingTerm.asc(isNewCard),
            OrderingTerm.asc(states.dueUtc),
            OrderingTerm.asc(cards.id),
          ])
          ..limit(1);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final card = row.readTable(cards);
    final state = row.readTableOrNull(states);
    return DueCard(
      card: card,
      snapshot: state == null
          ? CardSnapshot.newCard(card.id, nowUtc)
          : _snapshotFrom(state),
    );
  }

  /// Returns [cardId] as a [DueCard] if it exists and is currently due.
  Future<DueCard?> dueCardById(int cardId, {DateTime? now}) async {
    final nowUtc = (now ?? _clock()).toUtc();
    final states = _db.fsrsStates;
    final cards = _db.studyCards;
    final query = _db.select(cards).join([
      leftOuterJoin(states, states.cardId.equalsExp(cards.id)),
    ])..where(cards.id.equals(cardId));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final card = row.readTable(cards);
    final state = row.readTableOrNull(states);
    if (state != null && state.dueUtc.toUtc().isAfter(nowUtc)) {
      return null;
    }
    return DueCard(
      card: card,
      snapshot: state == null
          ? CardSnapshot.newCard(card.id, nowUtc)
          : _snapshotFrom(state),
    );
  }

  /// Number of cards due at [now] (new cards included).
  Future<int> dueCount({DateTime? now}) async {
    final nowUtc = (now ?? _clock()).toUtc();
    final states = _db.fsrsStates;
    final cards = _db.studyCards;
    final count = cards.id.count();
    final query =
        _db.selectOnly(cards).join([
            leftOuterJoin(states, states.cardId.equalsExp(cards.id)),
          ])
          ..addColumns([count])
          ..where(
            states.cardId.isNull() |
                states.dueUtc.isSmallerOrEqualValue(nowUtc),
          );
    return (await query.getSingle()).read(count) ?? 0;
  }

  Future<CardSnapshot?> snapshotFor(int cardId) async {
    final row = await (_db.select(
      _db.fsrsStates,
    )..where((s) => s.cardId.equals(cardId))).getSingleOrNull();
    return row == null ? null : _snapshotFrom(row);
  }

  /// Reviews [cardId] with [rating] in a single SQLite transaction:
  /// upserts `FsrsStates` (reps/lapses), appends `ReviewLogs` and updates
  /// `UserHabitState`. Either everything is written or nothing is.
  Future<ReviewResult> submitReview({
    required int cardId,
    required fsrs.Rating rating,
    InputMode inputMode = InputMode.tap,
    int? elapsedMs,
    double? cerScore,
    DateTime? now,
    int? expectedReps,
    bool tiredMode = false,
  }) {
    final moment = now ?? _clock();
    final nowUtc = moment.toUtc();
    final today = calendarDay(moment.toLocal());

    return _db.transaction(() async {
      final card = await (_db.select(
        _db.studyCards,
      )..where((c) => c.id.equals(cardId))).getSingleOrNull();
      if (card == null) throw CardNotFoundException(cardId);

      final current =
          await snapshotFor(cardId) ?? CardSnapshot.newCard(cardId, nowUtc);
      if (expectedReps != null && current.reps != expectedReps) {
        throw ReviewConflictException(cardId, expectedReps, current.reps);
      }
      final outcome = _scheduler.review(
        current,
        rating,
        nowUtc: nowUtc,
        elapsedMs: elapsedMs,
      );
      final next = outcome.next;

      await _db
          .into(_db.fsrsStates)
          .insertOnConflictUpdate(
            FsrsStatesCompanion.insert(
              cardId: Value(cardId),
              state: next.state,
              step: Value(next.step),
              stability: Value(next.stability),
              difficulty: Value(next.difficulty),
              dueUtc: next.dueUtc.toUtc(),
              lastReviewUtc: Value(next.lastReviewUtc?.toUtc()),
              reps: Value(next.reps),
              lapses: Value(next.lapses),
            ),
          );

      await _db
          .into(_db.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              cardId: cardId,
              rating: outcome.log.rating.value,
              reviewedAtUtc: outcome.log.reviewDateTime.toUtc(),
              elapsedMs: Value(elapsedMs),
              inputMode: inputMode,
              cerScore: Value(cerScore),
              prevSnapshotJson: Value(jsonEncode(current.toJsonMap())),
            ),
          );

      final habit = await _loadHabit();
      final update = HabitPolicy.onReview(
        habit,
        today: today,
        reviewsToday: await _reviewsOn(today),
        reviewsYesterday: await _reviewsOn(
          today.subtract(const Duration(days: 1)),
        ),
        tiredMode: tiredMode,
      );
      if (update.habit != habit) await _saveHabit(update.habit);

      return ReviewResult(outcome: outcome, habitUpdate: update);
    });
  }

  /// Reverts the most recent review for [cardId] using its stored snapshot.
  Future<bool> undoLastReview(int cardId) => _db.transaction(() async {
    final latestLog =
        await (_db.select(_db.reviewLogs)
              ..where((l) => l.cardId.equals(cardId))
              ..orderBy([(l) => OrderingTerm.desc(l.id)])
              ..limit(1))
            .getSingleOrNull();
    if (latestLog == null || latestLog.prevSnapshotJson == null) return false;

    final prev = CardSnapshot.fromJsonMap(
      (jsonDecode(latestLog.prevSnapshotJson!) as Map).cast<String, Object?>(),
    );
    await _db
        .into(_db.fsrsStates)
        .insertOnConflictUpdate(
          FsrsStatesCompanion.insert(
            cardId: Value(cardId),
            state: prev.state,
            step: Value(prev.step),
            stability: Value(prev.stability),
            difficulty: Value(prev.difficulty),
            dueUtc: prev.dueUtc.toUtc(),
            lastReviewUtc: Value(prev.lastReviewUtc?.toUtc()),
            reps: Value(prev.reps),
            lapses: Value(prev.lapses),
          ),
        );
    await (_db.delete(
      _db.reviewLogs,
    )..where((l) => l.id.equals(latestLog.id))).go();
    return true;
  });

  Future<HabitSnapshot> loadHabit() => _loadHabit();

  Future<ReviewStats> loadReviewStats({DateTime? now}) async {
    final moment = now ?? _clock();
    final today = calendarDay(moment.toLocal());
    final logs = _db.reviewLogs;
    final total = await logs.count().getSingle();
    final todayCount = await _reviewsOn(today);
    final cleanCountExpr = logs.id.count();
    final cleanQuery = _db.selectOnly(logs)
      ..addColumns([cleanCountExpr])
      ..where(
        logs.rating.isBiggerOrEqualValue(3) &
            (logs.inputMode.equalsValue(InputMode.text) |
                logs.inputMode.equalsValue(InputMode.voice)) &
            logs.cerScore.equals(0.0),
      );
    final cleanCount = (await cleanQuery.getSingle()).read(cleanCountExpr) ?? 0;
    return ReviewStats(
      totalReviews: total,
      reviewsToday: todayCount,
      cleanDiacriticReviews: cleanCount,
    );
  }

  Stream<HabitSnapshot> watchHabit() => (_db.select(
    _db.userHabitState,
  )..where((h) => h.id.equals(habitRowId))).watchSingle().map(_habitFrom);

  /// «Я устал»: records that the learner switched to the passive mode.
  Future<void> registerTiredMode() => _db.customUpdate(
    'UPDATE user_habit_state '
    'SET tired_mode_used_count = tired_mode_used_count + 1 WHERE id = ?',
    variables: [Variable.withInt(habitRowId)],
    updates: {_db.userHabitState},
  );

  /// Accepting the gentle auto-escalation offer (or lowering the goal).
  Future<void> setDailyGoal(int cards) {
    if (cards < 1) throw ArgumentError.value(cards, 'cards', 'must be >= 1');
    return (_db.update(
      _db.userHabitState,
    )..where((h) => h.id.equals(habitRowId))).write(
      UserHabitStateCompanion(
        dailyGoalCards: Value(cards),
        // A fresh goal starts a fresh «over the minimum» run.
        easyStreakDays: const Value(0),
      ),
    );
  }

  Future<int> _reviewsOn(DateTime day) async {
    // [day] is a local calendar day; convert its local bounds to UTC.
    final start = DateTime(day.year, day.month, day.day).toUtc();
    final end = DateTime(day.year, day.month, day.day + 1).toUtc();
    final logs = _db.reviewLogs;
    final count = logs.id.count();
    final query = _db.selectOnly(logs)
      ..addColumns([count])
      ..where(
        logs.reviewedAtUtc.isBiggerOrEqualValue(start) &
            logs.reviewedAtUtc.isSmallerThanValue(end),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  Future<HabitSnapshot> _loadHabit() async => _habitFrom(
    await (_db.select(
      _db.userHabitState,
    )..where((h) => h.id.equals(habitRowId))).getSingle(),
  );

  Future<void> _saveHabit(HabitSnapshot h) =>
      (_db.update(
        _db.userHabitState,
      )..where((t) => t.id.equals(habitRowId))).write(
        UserHabitStateCompanion(
          dailyGoalCards: Value(h.dailyGoalCards),
          currentStreakDays: Value(h.currentStreakDays),
          easyStreakDays: Value(h.easyStreakDays),
          freezeTokens: Value(h.freezeTokens),
          lastActiveDate: Value(h.lastActiveDate),
          tiredModeUsedCount: Value(h.tiredModeUsedCount),
        ),
      );

  static HabitSnapshot _habitFrom(UserHabitRow r) => HabitSnapshot(
    dailyGoalCards: r.dailyGoalCards,
    currentStreakDays: r.currentStreakDays,
    easyStreakDays: r.easyStreakDays,
    freezeTokens: r.freezeTokens,
    lastActiveDate: r.lastActiveDate == null
        ? null
        : calendarDay(r.lastActiveDate!.toUtc()),
    tiredModeUsedCount: r.tiredModeUsedCount,
  );

  static CardSnapshot _snapshotFrom(FsrsStateRow r) => CardSnapshot(
    cardId: r.cardId,
    state: r.state,
    step: r.step,
    stability: r.stability,
    difficulty: r.difficulty,
    dueUtc: r.dueUtc.toUtc(),
    lastReviewUtc: r.lastReviewUtc?.toUtc(),
    reps: r.reps,
    lapses: r.lapses,
  );
}
