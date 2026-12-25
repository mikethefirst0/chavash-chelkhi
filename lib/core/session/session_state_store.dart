import 'dart:convert';

import '../database/app_database.dart';

/// Persisted snapshot of an unfinished FSRS review card session.
class ReviewSessionDraft {
  const ReviewSessionDraft({
    required this.cardId,
    required this.expectedReps,
    required this.typedAnswer,
    required this.revealed,
    required this.tiredMode,
    required this.reviewedInSession,
    required this.usedVoice,
    required this.savedAtUtc,
  });

  final int cardId;
  final int expectedReps;
  final String typedAnswer;
  final bool revealed;
  final bool tiredMode;
  final int reviewedInSession;
  final bool usedVoice;
  final DateTime savedAtUtc;

  Map<String, Object?> toJsonMap() => {
    'cardId': cardId,
    'expectedReps': expectedReps,
    'typedAnswer': typedAnswer,
    'revealed': revealed,
    'tiredMode': tiredMode,
    'reviewedInSession': reviewedInSession,
    'usedVoice': usedVoice,
    'savedAtUtc': savedAtUtc.toUtc().toIso8601String(),
  };

  static ReviewSessionDraft? tryFromJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final cardId = decoded['cardId'];
      final expectedReps = decoded['expectedReps'];
      final typedAnswer = decoded['typedAnswer'];
      final revealed = decoded['revealed'];
      final tiredMode = decoded['tiredMode'];
      final reviewedInSession = decoded['reviewedInSession'];
      final usedVoice = decoded['usedVoice'];
      final savedAtRaw = decoded['savedAtUtc'];
      if (cardId is! int ||
          cardId < 1 ||
          expectedReps is! int ||
          expectedReps < 0 ||
          typedAnswer is! String ||
          revealed is! bool ||
          tiredMode is! bool ||
          reviewedInSession is! int ||
          reviewedInSession < 0 ||
          usedVoice is! bool ||
          savedAtRaw is! String) {
        return null;
      }
      final savedAtUtc = DateTime.tryParse(savedAtRaw)?.toUtc();
      if (savedAtUtc == null) return null;
      return ReviewSessionDraft(
        cardId: cardId,
        expectedReps: expectedReps,
        typedAnswer: typedAnswer,
        revealed: revealed,
        tiredMode: tiredMode,
        reviewedInSession: reviewedInSession,
        usedVoice: usedVoice,
        savedAtUtc: savedAtUtc,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Persisted snapshot of an unfinished lesson practice session.
class LessonSessionDraft {
  const LessonSessionDraft({
    required this.lessonId,
    required this.practiceIndex,
    required this.typedAnswer,
    required this.drillFilter,
    required this.revealAllGrammar,
    required this.savedAtUtc,
  });

  final int lessonId;
  final int practiceIndex;
  final String typedAnswer;
  final Polarity? drillFilter;
  final bool revealAllGrammar;
  final DateTime savedAtUtc;

  Map<String, Object?> toJsonMap() => {
    'lessonId': lessonId,
    'practiceIndex': practiceIndex,
    'typedAnswer': typedAnswer,
    'drillFilter': drillFilter?.symbol,
    'revealAllGrammar': revealAllGrammar,
    'savedAtUtc': savedAtUtc.toUtc().toIso8601String(),
  };

  static LessonSessionDraft? tryFromJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final lessonId = decoded['lessonId'];
      final practiceIndex = decoded['practiceIndex'];
      final typedAnswer = decoded['typedAnswer'];
      final filterRaw = decoded['drillFilter'];
      final revealAllGrammar = decoded['revealAllGrammar'];
      final savedAtRaw = decoded['savedAtUtc'];
      if (lessonId is! int ||
          lessonId < 1 ||
          practiceIndex is! int ||
          practiceIndex < 0 ||
          typedAnswer is! String ||
          revealAllGrammar is! bool ||
          savedAtRaw is! String) {
        return null;
      }
      Polarity? drillFilter;
      if (filterRaw != null) {
        if (filterRaw is! String) return null;
        final matches = Polarity.values.where((p) => p.symbol == filterRaw);
        if (matches.isEmpty) return null;
        drillFilter = matches.first;
      }
      final savedAtUtc = DateTime.tryParse(savedAtRaw)?.toUtc();
      if (savedAtUtc == null) return null;
      return LessonSessionDraft(
        lessonId: lessonId,
        practiceIndex: practiceIndex,
        typedAnswer: typedAnswer,
        drillFilter: drillFilter,
        revealAllGrammar: revealAllGrammar,
        savedAtUtc: savedAtUtc,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Persists and restores unfinished review and lesson drafts in `AppMeta`.
class SessionStateStore {
  SessionStateStore(this._db);

  static const reviewDraftKey = 'session_review_v1';
  static String lessonDraftKey(int lessonId) => 'session_lesson_${lessonId}_v1';

  final AppDatabase _db;

  Future<ReviewSessionDraft?> loadReviewDraft() async {
    final raw = await _db.getMeta(reviewDraftKey);
    if (raw == null) return null;
    final parsed = ReviewSessionDraft.tryFromJson(raw);
    if (parsed == null) {
      await _db.deleteMeta(reviewDraftKey);
    }
    return parsed;
  }

  Future<void> saveReviewDraft(ReviewSessionDraft draft) =>
      _db.setMeta(reviewDraftKey, jsonEncode(draft.toJsonMap()));

  Future<void> clearReviewDraft() => _db.deleteMeta(reviewDraftKey);

  Future<LessonSessionDraft?> loadLessonDraft(int lessonId) async {
    final key = lessonDraftKey(lessonId);
    final raw = await _db.getMeta(key);
    if (raw == null) return null;
    final parsed = LessonSessionDraft.tryFromJson(raw);
    if (parsed == null || parsed.lessonId != lessonId) {
      await _db.deleteMeta(key);
      return null;
    }
    return parsed;
  }

  Future<void> saveLessonDraft(LessonSessionDraft draft) => _db.setMeta(
    lessonDraftKey(draft.lessonId),
    jsonEncode(draft.toJsonMap()),
  );

  Future<void> clearLessonDraft(int lessonId) =>
      _db.deleteMeta(lessonDraftKey(lessonId));
}
