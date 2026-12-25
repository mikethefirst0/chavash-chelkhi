import 'package:drift/drift.dart';

import '../app_database.dart';
import 'lemma.dart';

const kSeedContentVersionKey = 'seed_content_version';
const kBundledSeedContentVersion = '10';
const expectedSeedLessonCount = 142;
const expectedSeedLastCheckpointId = 107;
const expectedSeedTipCount = 24;
const expectedSeedMinPlfCount = 450;
const expectedSeedMinExerciseCount = 507;
const expectedSeedMinDictionaryCount = 2500;

final _initialDueUtc = DateTime.utc(2000, 1, 1);

class SeedSyncReport {
  const SeedSyncReport({
    required this.lessonsInserted,
    required this.lessonsUpdated,
    required this.cardsInserted,
    required this.tipsInserted,
  });

  final int lessonsInserted;
  final int lessonsUpdated;
  final int cardsInserted;
  final int tipsInserted;
}

String _cardSyncKey(String backCv) =>
    backCv.trim().toLowerCase().replaceAll(RegExp(r'[.!?]+$'), '');

/// Fast O(1) check whether [target] is missing lessons, checkpoints, PLFs,
/// exercises, humor tips, or has an older seed content version.
Future<bool> needsSeedSync(AppDatabase target) async {
  final version = await target.getMeta(kSeedContentVersionKey);
  if (version != kBundledSeedContentVersion) return true;

  final lessonsCount = await target.lessons.count().getSingle();
  if (lessonsCount < expectedSeedLessonCount) return true;

  final lastCheckpoint = await (target.select(
    target.lessons,
  )..where((l) => l.id.equals(expectedSeedLastCheckpointId))).getSingleOrNull();
  if (lastCheckpoint == null) return true;

  final plfCount = await target.lessonPlfs.count().getSingle();
  if (plfCount < expectedSeedMinPlfCount) return true;

  final exerciseCount = await target.lessonExercises.count().getSingle();
  if (exerciseCount < expectedSeedMinExerciseCount) return true;

  final tipCount = await target.humorTips.count().getSingle();
  if (tipCount < expectedSeedTipCount) return true;

  final dictCount = await target.dictionaryEntries.count().getSingle();
  if (dictCount < expectedSeedMinDictionaryCount) return true;

  return false;
}

/// Synchronizes all lessons, PLFs, exercises, new study cards (with initial
/// FSRS state), and missing humor tips from [seed] into [target] inside a
/// single transaction while preserving all user progress (`isCompleted`,
/// `FsrsStates`, `ReviewLogs`, `UserHabitState`, and `HumorTips` counters).
Future<SeedSyncReport> syncSeedIntoDatabase(
  AppDatabase target,
  AppDatabase seed,
) async {
  final seedLessons = await (seed.select(
    seed.lessons,
  )..orderBy([(l) => OrderingTerm.asc(l.id)])).get();
  if (seedLessons.isEmpty) {
    return const SeedSyncReport(
      lessonsInserted: 0,
      lessonsUpdated: 0,
      cardsInserted: 0,
      tipsInserted: 0,
    );
  }
  final seedPlfs = await (seed.select(
    seed.lessonPlfs,
  )..orderBy([(p) => OrderingTerm.asc(p.id)])).get();
  final seedExercises = await (seed.select(
    seed.lessonExercises,
  )..orderBy([(e) => OrderingTerm.asc(e.id)])).get();
  final seedCards = await (seed.select(
    seed.studyCards,
  )..orderBy([(c) => OrderingTerm.asc(c.id)])).get();
  final seedTips = await (seed.select(
    seed.humorTips,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  final seedDictionary = await (seed.select(
    seed.dictionaryEntries,
  )..orderBy([(d) => OrderingTerm.asc(d.id)])).get();

  final plfsByLesson = <int, List<LessonPlf>>{};
  for (final p in seedPlfs) {
    plfsByLesson.putIfAbsent(p.lessonId, () => []).add(p);
  }
  final exercisesByLesson = <int, List<LessonExercise>>{};
  for (final e in seedExercises) {
    exercisesByLesson.putIfAbsent(e.lessonId, () => []).add(e);
  }
  final cardsByLesson = <int, List<StudyCard>>{};
  for (final c in seedCards) {
    cardsByLesson.putIfAbsent(c.lessonId, () => []).add(c);
  }

  return target.transaction(() async {
    var lessonsInserted = 0;
    var lessonsUpdated = 0;
    var cardsInserted = 0;
    var tipsInserted = 0;

    final existingLessons = await target.select(target.lessons).get();
    final existingLessonIds = {for (final l in existingLessons) l.id};

    for (final seedLesson in seedLessons) {
      if (!existingLessonIds.contains(seedLesson.id)) {
        await target
            .into(target.lessons)
            .insert(
              LessonsCompanion.insert(
                id: Value(seedLesson.id),
                moduleIndex: seedLesson.moduleIndex,
                orderIndex: seedLesson.orderIndex,
                title: seedLesson.title,
                level: seedLesson.level,
                nuancesJson: Value(seedLesson.nuancesJson),
                grammarTextRu: Value(seedLesson.grammarTextRu),
                grammarTextCvJson: Value(seedLesson.grammarTextCvJson),
                isCompleted: const Value(false),
              ),
            );
        lessonsInserted++;
      } else {
        await (target.update(
          target.lessons,
        )..where((l) => l.id.equals(seedLesson.id))).write(
          LessonsCompanion(
            moduleIndex: Value(seedLesson.moduleIndex),
            orderIndex: Value(seedLesson.orderIndex),
            title: Value(seedLesson.title),
            level: Value(seedLesson.level),
            nuancesJson: Value(seedLesson.nuancesJson),
            grammarTextRu: Value(seedLesson.grammarTextRu),
            grammarTextCvJson: Value(seedLesson.grammarTextCvJson),
          ),
        );
        lessonsUpdated++;
      }

      // Replace PLFs for this lesson (no child FKs reference lesson_plfs).
      await (target.delete(
        target.lessonPlfs,
      )..where((p) => p.lessonId.equals(seedLesson.id))).go();
      for (final p in plfsByLesson[seedLesson.id] ?? const <LessonPlf>[]) {
        await target
            .into(target.lessonPlfs)
            .insert(
              LessonPlfsCompanion.insert(
                lessonId: seedLesson.id,
                situationRu: p.situationRu,
                formulaRu: p.formulaRu,
                formulaCv: p.formulaCv,
                exampleCv: p.exampleCv,
                exampleRu: p.exampleRu,
              ),
            );
      }

      // Upsert exercises by sourceKey first (in-place text update), falling
      // back to (type, promptRu, answerCv) for pre-v3 rows.
      final existingExercises = await (target.select(
        target.lessonExercises,
      )..where((e) => e.lessonId.equals(seedLesson.id))).get();
      final existingExBySourceKey = <String, LessonExercise>{
        for (final e in existingExercises)
          if (e.sourceKey != null) e.sourceKey!: e,
      };
      final existingExByText = <String, LessonExercise>{
        for (final e in existingExercises)
          '${e.type.name}|${e.promptRu}|${e.answerCv}': e,
      };
      final seedExIdToTargetExId = <int, int>{};
      for (final seedEx
          in exercisesByLesson[seedLesson.id] ?? const <LessonExercise>[]) {
        final textKey =
            '${seedEx.type.name}|${seedEx.promptRu}|${seedEx.answerCv}';
        final match =
            (seedEx.sourceKey != null
                ? existingExBySourceKey[seedEx.sourceKey!]
                : null) ??
            existingExByText[textKey];
        if (match != null) {
          await (target.update(
            target.lessonExercises,
          )..where((e) => e.id.equals(match.id))).write(
            LessonExercisesCompanion(
              type: Value(seedEx.type),
              promptRu: Value(seedEx.promptRu),
              answerCv: Value(seedEx.answerCv),
              orderIndex: Value(seedEx.orderIndex),
              polarity: Value(seedEx.polarity),
              sourceKey: Value(seedEx.sourceKey),
            ),
          );
          seedExIdToTargetExId[seedEx.id] = match.id;
        } else {
          final insertedExId = await target
              .into(target.lessonExercises)
              .insert(
                LessonExercisesCompanion.insert(
                  lessonId: seedLesson.id,
                  type: seedEx.type,
                  polarity: Value(seedEx.polarity),
                  promptRu: seedEx.promptRu,
                  answerCv: seedEx.answerCv,
                  orderIndex: seedEx.orderIndex,
                  sourceKey: Value(seedEx.sourceKey),
                ),
              );
          seedExIdToTargetExId[seedEx.id] = insertedExId;
        }
      }

      // Upsert StudyCards by sourceKey (in-place text update preserving card ID
      // & FsrsStates), falling back to _cardSyncKey(backCv) for pre-v3 rows.
      final existingCards = await (target.select(
        target.studyCards,
      )..where((c) => c.lessonId.equals(seedLesson.id))).get();
      final existingCardsBySourceKey = <String, StudyCard>{
        for (final c in existingCards)
          if (c.sourceKey != null) c.sourceKey!: c,
      };
      final existingCardsByText = <String, StudyCard>{
        for (final c in existingCards) _cardSyncKey(c.backCv): c,
      };
      for (final seedCard
          in cardsByLesson[seedLesson.id] ?? const <StudyCard>[]) {
        final textKey = _cardSyncKey(seedCard.backCv);
        final mappedExerciseId = seedCard.exerciseId == null
            ? null
            : seedExIdToTargetExId[seedCard.exerciseId!];
        final match =
            (seedCard.sourceKey != null
                ? existingCardsBySourceKey[seedCard.sourceKey!]
                : null) ??
            existingCardsByText[textKey];
        if (match != null) {
          await (target.update(
            target.studyCards,
          )..where((c) => c.id.equals(match.id))).write(
            StudyCardsCompanion(
              exerciseId: Value(mappedExerciseId),
              frontRu: Value(seedCard.frontRu),
              backCv: Value(seedCard.backCv),
              hintJson: Value(seedCard.hintJson),
              audioKey: Value(seedCard.audioKey),
              sourceKey: Value(seedCard.sourceKey),
            ),
          );
          continue;
        }
        final insertedCardId = await target
            .into(target.studyCards)
            .insert(
              StudyCardsCompanion.insert(
                lessonId: seedLesson.id,
                exerciseId: Value(mappedExerciseId),
                frontRu: seedCard.frontRu,
                backCv: seedCard.backCv,
                hintJson: Value(seedCard.hintJson),
                audioKey: Value(seedCard.audioKey),
                sourceKey: Value(seedCard.sourceKey),
              ),
            );
        await target
            .into(target.fsrsStates)
            .insert(
              FsrsStatesCompanion.insert(
                cardId: Value(insertedCardId),
                state: CardState.learning,
                step: const Value(0),
                dueUtc: _initialDueUtc,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        cardsInserted++;
      }
    }

    // Update wording without losing the display history or duplicating tips.
    for (final tip in seedTips) {
      if (const {
        'fsrs_efficiency',
        'spaced_repetition',
      }.contains(tip.techniqueTag)) {
        await (target.update(target.humorTips)
              ..where((h) => h.techniqueTag.equals(tip.techniqueTag)))
            .write(HumorTipsCompanion(jokeText: Value(tip.jokeText)));
      }
    }
    final existingTips = await target.select(target.humorTips).get();
    final existingTipTexts = {for (final t in existingTips) t.jokeText};
    for (final tip in seedTips) {
      if (existingTipTexts.add(tip.jokeText)) {
        await target
            .into(target.humorTips)
            .insert(
              HumorTipsCompanion.insert(
                category: tip.category,
                jokeText: tip.jokeText,
                techniqueTag: tip.techniqueTag,
              ),
            );
        tipsInserted++;
      }
    }

    // Course terms plus the attributed Russian Wiktionary supplement.
    if (seedDictionary.isNotEmpty) {
      await target.delete(target.dictionaryEntries).go();
      await target.customStatement('DELETE FROM dictionary_fts');
      await target.batch((b) {
        b.insertAll(target.dictionaryEntries, [
          for (final d in seedDictionary)
            DictionaryEntriesCompanion.insert(
              lemmaCv: d.lemmaCv,
              translationRu: d.translationRu,
              partOfSpeech: Value(d.partOfSpeech),
              exampleCv: Value(d.exampleCv),
            ),
        ]);
      });
      await target.customStatement(
        'INSERT INTO dictionary_fts(lemma_cv, translation_ru, example_cv) '
        "SELECT lemma_cv, translation_ru, coalesce(example_cv,'') FROM dictionary_entries",
      );
    }

    for (final row in await target.select(target.appMeta).get()) {
      final key = normalizeBookmarkKey(row.key);
      if (key != row.key) {
        await target.setMeta(key, row.value);
        await target.deleteMeta(row.key);
      }
    }
    await target.setMeta(kSeedContentVersionKey, kBundledSeedContentVersion);

    return SeedSyncReport(
      lessonsInserted: lessonsInserted,
      lessonsUpdated: lessonsUpdated,
      cardsInserted: cardsInserted,
      tipsInserted: tipsInserted,
    );
  });
}
