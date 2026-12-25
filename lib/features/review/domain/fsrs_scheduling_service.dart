import 'package:fsrs/fsrs.dart' as fsrs;

import '../../../core/database/tables.dart';

/// Immutable scheduling snapshot of one study card, independent of drift.
class CardSnapshot {
  const CardSnapshot({
    required this.cardId,
    required this.state,
    required this.dueUtc,
    this.step,
    this.stability,
    this.difficulty,
    this.lastReviewUtc,
    this.reps = 0,
    this.lapses = 0,
  });

  /// A never-reviewed card, due immediately.
  factory CardSnapshot.newCard(int cardId, DateTime nowUtc) => CardSnapshot(
    cardId: cardId,
    state: CardState.learning,
    step: 0,
    dueUtc: nowUtc.toUtc(),
  );

  final int cardId;
  final CardState state;
  final int? step;
  final double? stability;
  final double? difficulty;
  final DateTime dueUtc;
  final DateTime? lastReviewUtc;
  final int reps;
  final int lapses;

  bool get isNew => reps == 0;

  fsrs.Card toFsrsCard() => fsrs.Card(
    cardId: cardId,
    state: switch (state) {
      CardState.learning => fsrs.State.learning,
      CardState.review => fsrs.State.review,
      CardState.relearning => fsrs.State.relearning,
    },
    step: step,
    stability: stability,
    difficulty: difficulty,
    due: dueUtc.toUtc(),
    lastReview: lastReviewUtc?.toUtc(),
  );

  static CardState stateFromFsrs(fsrs.State s) => switch (s) {
    fsrs.State.learning => CardState.learning,
    fsrs.State.review => CardState.review,
    fsrs.State.relearning => CardState.relearning,
  };

  Map<String, Object?> toJsonMap() => {
    'cardId': cardId,
    'state': state.name,
    'step': step,
    'stability': stability,
    'difficulty': difficulty,
    'dueUtc': dueUtc.toUtc().toIso8601String(),
    'lastReviewUtc': lastReviewUtc?.toUtc().toIso8601String(),
    'reps': reps,
    'lapses': lapses,
  };

  factory CardSnapshot.fromJsonMap(Map<String, Object?> map) => CardSnapshot(
    cardId: (map['cardId'] as num).toInt(),
    state: CardState.values.byName(map['state'] as String),
    step: (map['step'] as num?)?.toInt(),
    stability: (map['stability'] as num?)?.toDouble(),
    difficulty: (map['difficulty'] as num?)?.toDouble(),
    dueUtc: DateTime.parse(map['dueUtc'] as String).toUtc(),
    lastReviewUtc: map['lastReviewUtc'] == null
        ? null
        : DateTime.parse(map['lastReviewUtc'] as String).toUtc(),
    reps: (map['reps'] as num?)?.toInt() ?? 0,
    lapses: (map['lapses'] as num?)?.toInt() ?? 0,
  );
}

/// Result of scheduling one review.
class ScheduleOutcome {
  const ScheduleOutcome({
    required this.next,
    required this.log,
    required this.isLapse,
  });

  /// Updated snapshot, including incremented `reps` / `lapses`.
  final CardSnapshot next;

  /// FSRS review log produced by `Scheduler.reviewCard`.
  final fsrs.ReviewLog log;

  /// True when a card in review state was forgotten (rated again).
  final bool isLapse;

  Duration get interval => next.dueUtc.difference(log.reviewDateTime);
}

/// Thin, pure wrapper around the fsrs 2.0 scheduler.
///
/// Uses the fsrs 2.0 record API: `final (:card, :reviewLog) =
/// scheduler.reviewCard(...)`. fsrs itself does not track repetition or lapse
/// counters, so they are derived here.
class FsrsSchedulingService {
  FsrsSchedulingService({fsrs.Scheduler? scheduler})
    : _scheduler = scheduler ?? fsrs.Scheduler();

  /// No interval fuzzing — reproducible intervals for tests and previews.
  FsrsSchedulingService.deterministic()
    : _scheduler = fsrs.Scheduler(enableFuzzing: false);

  final fsrs.Scheduler _scheduler;
  static final _previewScheduler = fsrs.Scheduler(enableFuzzing: false);

  ScheduleOutcome review(
    CardSnapshot current,
    fsrs.Rating rating, {
    required DateTime nowUtc,
    int? elapsedMs,
  }) {
    final (:card, :reviewLog) = _scheduler.reviewCard(
      current.toFsrsCard(),
      rating,
      reviewDateTime: nowUtc.toUtc(),
      reviewDuration: elapsedMs,
    );
    final isLapse =
        current.state == CardState.review && rating == fsrs.Rating.again;
    return ScheduleOutcome(
      next: CardSnapshot(
        cardId: card.cardId,
        state: CardSnapshot.stateFromFsrs(card.state),
        step: card.step,
        stability: card.stability,
        difficulty: card.difficulty,
        dueUtc: card.due,
        lastReviewUtc: card.lastReview,
        reps: current.reps + 1,
        lapses: current.lapses + (isLapse ? 1 : 0),
      ),
      log: reviewLog,
      isLapse: isLapse,
    );
  }

  /// Next interval for each rating, for the live preview on rating buttons.
  ///
  /// Uses a non-fuzzing scheduler so preview labels stay deterministic across
  /// rebuilds even when [_scheduler] has fuzzing enabled.
  Map<fsrs.Rating, Duration> previewIntervals(
    CardSnapshot current, {
    required DateTime nowUtc,
  }) {
    final normalizedNow = nowUtc.toUtc();
    final fsrsCard = current.toFsrsCard();
    return {
      for (final rating in fsrs.Rating.values)
        rating: _previewScheduler
            .reviewCard(fsrsCard, rating, reviewDateTime: normalizedNow)
            .card
            .due
            .difference(normalizedNow),
    };
  }
}
