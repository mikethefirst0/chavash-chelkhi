import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/practice_plans.dart';

const int kModuleCheckpointIdBase = 100;

extension LessonKindX on Lesson {
  bool get isModuleCheckpoint =>
      id > kModuleCheckpointIdBase && id <= kModuleCheckpointIdBase + 7;
}

/// Returns the next lesson or module checkpoint ID in course order, or `null`
/// after the final practical lesson.
int? nextCourseLessonId(int currentId) {
  if (currentId == 107) return practiceStart;
  if (isPracticeId(currentId)) {
    return currentId < practiceEnd ? currentId + 1 : null;
  }
  if (currentId >= 1 && currentId <= 35) {
    if (currentId % 5 == 0) {
      return kModuleCheckpointIdBase + (currentId ~/ 5);
    }
    return currentId + 1;
  }
  if (currentId >= kModuleCheckpointIdBase + 1 &&
      currentId < kModuleCheckpointIdBase + 7) {
    return (currentId - kModuleCheckpointIdBase) * 5 + 1;
  }
  return null;
}

/// Everything the lesson player needs for one lesson.
class LessonDetail {
  const LessonDetail({
    required this.lesson,
    required this.plfs,
    required this.exercises,
  });

  final Lesson lesson;
  final List<LessonPlf> plfs;
  final List<LessonExercise> exercises;

  List<String> get nuances => _decodeStringList(lesson.nuancesJson);

  /// Russian grammar-text sentences (one per line).
  List<String> get grammarLinesRu => lesson.grammarTextRu
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .toList();

  /// Chuvash keys aligned with [grammarLinesRu].
  List<String> get grammarLinesCv =>
      _decodeStringList(lesson.grammarTextCvJson);

  static List<String> _decodeStringList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {}
    return const [];
  }

  List<LessonExercise> exercisesOf(ExerciseType type) =>
      exercises.where((e) => e.type == type).toList();
}

class LessonRepository {
  LessonRepository(this._db);

  final AppDatabase _db;

  Stream<List<Lesson>> watchLessons() =>
      (_db.select(_db.lessons)..orderBy([
            (l) => OrderingTerm.asc(l.moduleIndex),
            (l) => OrderingTerm.asc(l.orderIndex),
          ]))
          .watch();

  Future<LessonDetail?> getLesson(int lessonId) async {
    final lesson = await (_db.select(
      _db.lessons,
    )..where((l) => l.id.equals(lessonId))).getSingleOrNull();
    if (lesson == null) return null;
    final plfs =
        await (_db.select(_db.lessonPlfs)
              ..where((p) => p.lessonId.equals(lessonId))
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
    final exercises =
        await (_db.select(_db.lessonExercises)
              ..where((e) => e.lessonId.equals(lessonId))
              ..orderBy([(e) => OrderingTerm.asc(e.orderIndex)]))
            .get();
    return LessonDetail(lesson: lesson, plfs: plfs, exercises: exercises);
  }

  Future<void> markCompleted(int lessonId) =>
      (_db.update(_db.lessons)..where((l) => l.id.equals(lessonId))).write(
        const LessonsCompanion(isCompleted: Value(true)),
      );

  /// Returns today's tip if already shown on the current local calendar day,
  /// otherwise picks and marks the next tip (`DECISIONS.md` Branch 5).
  Future<HumorTip?> dailyHumorTip({DateTime? now}) async {
    final moment = now ?? DateTime.now();
    final local = moment.toLocal();
    final start = DateTime(local.year, local.month, local.day).toUtc();
    final end = DateTime(local.year, local.month, local.day + 1).toUtc();
    final existing =
        await (_db.select(_db.humorTips)
              ..where(
                (t) =>
                    t.lastShownUtc.isBiggerOrEqualValue(start) &
                    t.lastShownUtc.isSmallerThanValue(end),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.lastShownUtc)])
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing;
    return nextHumorTip(nowUtc: moment.toUtc());
  }

  /// Least-shown tip; bumps its counter so tips rotate.
  Future<HumorTip?> nextHumorTip({DateTime? nowUtc}) =>
      _db.transaction(() async {
        final tip =
            await (_db.select(_db.humorTips)
                  ..orderBy([
                    (t) => OrderingTerm.asc(t.shownCount),
                    (t) => OrderingTerm.asc(t.id),
                  ])
                  ..limit(1))
                .getSingleOrNull();
        if (tip == null) return null;
        await (_db.update(
          _db.humorTips,
        )..where((t) => t.id.equals(tip.id))).write(
          HumorTipsCompanion(
            shownCount: Value(tip.shownCount + 1),
            lastShownUtc: Value((nowUtc ?? DateTime.now()).toUtc()),
          ),
        );
        return tip;
      });
}
