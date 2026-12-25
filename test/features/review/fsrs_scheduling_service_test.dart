import 'package:chuvash_chelkhe/core/database/tables.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;

void main() {
  final service = FsrsSchedulingService.deterministic();
  final t0 = DateTime.utc(2026, 3, 10, 12);

  CardSnapshot graduate() {
    // learning step 0 --good--> step 1 --good--> review
    final s1 = service.review(
      CardSnapshot.newCard(1, t0),
      Rating.good,
      nowUtc: t0,
    );
    final t1 = s1.next.dueUtc;
    return service.review(s1.next, Rating.good, nowUtc: t1).next;
  }

  group('FsrsSchedulingService', () {
    test('new card + good advances learning step without leaving learning', () {
      final out = service.review(
        CardSnapshot.newCard(1, t0),
        Rating.good,
        nowUtc: t0,
      );
      expect(out.next.state, CardState.learning);
      expect(out.next.step, 1);
      expect(out.interval, const Duration(minutes: 10));
      expect(out.next.reps, 1);
      expect(out.next.lapses, 0);
      expect(out.next.stability, isNotNull);
      expect(out.next.difficulty, isNotNull);
      expect(out.log.rating, Rating.good);
      expect(out.log.reviewDateTime, t0);
    });

    test('new card + again stays at step 0 for one minute', () {
      final out = service.review(
        CardSnapshot.newCard(1, t0),
        Rating.again,
        nowUtc: t0,
      );
      expect(out.next.state, CardState.learning);
      expect(out.next.step, 0);
      expect(out.interval, const Duration(minutes: 1));
      expect(
        out.isLapse,
        isFalse,
        reason: 'forgetting while learning is not a lapse',
      );
      expect(out.next.lapses, 0);
    });

    test('new card + easy graduates straight to review in days', () {
      final out = service.review(
        CardSnapshot.newCard(1, t0),
        Rating.easy,
        nowUtc: t0,
      );
      expect(out.next.state, CardState.review);
      expect(out.next.step, isNull);
      expect(out.interval.inDays, greaterThanOrEqualTo(1));
    });

    test('two goods graduate the card to review', () {
      final card = graduate();
      expect(card.state, CardState.review);
      expect(card.step, isNull);
      expect(card.reps, 2);
      expect(card.lapses, 0);
      expect(
        card.dueUtc.difference(card.lastReviewUtc!).inDays,
        greaterThanOrEqualTo(1),
      );
    });

    test('again on a review card is a lapse and moves to relearning', () {
      final card = graduate();
      final out = service.review(card, Rating.again, nowUtc: card.dueUtc);
      expect(out.isLapse, isTrue);
      expect(out.next.state, CardState.relearning);
      expect(out.next.step, 0);
      expect(out.next.lapses, 1);
      expect(out.next.reps, 3);
      expect(out.interval, const Duration(minutes: 10));
      expect(out.next.stability!, lessThan(card.stability!));
    });

    test('relearning + good returns to review', () {
      final lapsed = service
          .review(graduate(), Rating.again, nowUtc: graduate().dueUtc)
          .next;
      final out = service.review(lapsed, Rating.good, nowUtc: lapsed.dueUtc);
      expect(out.next.state, CardState.review);
      expect(out.next.lapses, 1, reason: 'recovering does not add lapses');
    });

    test('preview intervals are ordered again < hard < good < easy', () {
      final card = graduate();
      final p = service.previewIntervals(card, nowUtc: card.dueUtc);
      expect(p.keys, unorderedEquals(Rating.values));
      expect(p[Rating.again]!, lessThan(p[Rating.hard]!));
      expect(p[Rating.hard]!, lessThanOrEqualTo(p[Rating.good]!));
      expect(p[Rating.good]!, lessThan(p[Rating.easy]!));
    });

    test('preview does not mutate the snapshot', () {
      final card = graduate();
      service.previewIntervals(card, nowUtc: card.dueUtc);
      expect(card.state, CardState.review);
      expect(card.reps, 2);
    });

    test('non-UTC review time is normalised to UTC', () {
      final local = t0.toLocal();
      final out = service.review(
        CardSnapshot.newCard(1, t0),
        Rating.good,
        nowUtc: local,
      );
      expect(out.log.reviewDateTime.isUtc, isTrue);
      expect(out.log.reviewDateTime, t0);
    });
  });
}
