import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/dictionary/data/dictionary_repository.dart';
import '../features/habit/domain/achievements.dart';
import '../features/habit/domain/habit_policy.dart';
import '../features/lessons/data/lesson_repository.dart';
import '../features/review/data/review_repository.dart';
import '../features/review/domain/fsrs_scheduling_service.dart';
import '../features/speech/data/offline_stt_service.dart';
import '../features/speech/data/offline_tts_service.dart';
import '../features/speech/data/speech_model_manager.dart';
import '../features/speech/domain/local_tutor_service.dart';
import 'backup/progress_backup_service.dart';
import 'database/app_database.dart';
import 'session/session_state_store.dart';

part 'providers.g.dart';

/// Overridden in `main()` with the opened, seeded database (and in tests).
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) =>
    throw UnimplementedError('appDatabaseProvider must be overridden');

@Riverpod(keepAlive: true)
FsrsSchedulingService fsrsScheduling(Ref ref) => FsrsSchedulingService();

@Riverpod(keepAlive: true)
ReviewRepository reviewRepository(Ref ref) => ReviewRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(fsrsSchedulingProvider),
);

@Riverpod(keepAlive: true)
LessonRepository lessonRepository(Ref ref) =>
    LessonRepository(ref.watch(appDatabaseProvider));

// Defined manually because `riverpod_generator` runs before `drift_dev` and
// cannot resolve Drift-generated data classes (`Lesson`, `HumorTip`).
final lessonsProvider = StreamProvider.autoDispose<List<Lesson>>(
  (ref) => ref.watch(lessonRepositoryProvider).watchLessons(),
);

@riverpod
Future<LessonDetail?> lessonDetail(Ref ref, int lessonId) =>
    ref.watch(lessonRepositoryProvider).getLesson(lessonId);

@riverpod
Stream<HabitSnapshot> habit(Ref ref) =>
    ref.watch(reviewRepositoryProvider).watchHabit();

@riverpod
Future<int> dueCount(Ref ref) => ref.watch(reviewRepositoryProvider).dueCount();

final humorTipProvider = FutureProvider.autoDispose<HumorTip?>(
  (ref) => ref.watch(lessonRepositoryProvider).dailyHumorTip(),
);

final achievementsProvider =
    FutureProvider.autoDispose<List<AchievementStatus>>((ref) async {
      final repo = ref.watch(reviewRepositoryProvider);
      final habit = await repo.loadHabit();
      final stats = await repo.loadReviewStats();
      return evaluateAchievements(
        habit: habit,
        totalReviews: stats.totalReviews,
        cleanDiacriticReviews: stats.cleanDiacriticReviews,
      );
    });

final speechModelManagerProvider = Provider<SpeechModelManager>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SpeechModelManager(
    loadPersistedSttModel: () => db.getMeta('selected_stt_model'),
    savePersistedSttModel: (value) => db.setMeta('selected_stt_model', value),
  );
});

final chuvashSttServiceProvider = Provider<ChuvashSttService>((ref) {
  final service = SherpaOfflineSttService(
    ref.watch(speechModelManagerProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final chuvashTtsServiceProvider = Provider<ChuvashTtsService>((ref) {
  final service = SherpaOfflineTtsService(
    ref.watch(speechModelManagerProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final localTutorServiceProvider = Provider<LocalTutorService>(
  (ref) => const StubLocalTutorService(),
);

final sessionStateStoreProvider = Provider<SessionStateStore>(
  (ref) => SessionStateStore(ref.watch(appDatabaseProvider)),
);

final dictionaryRepositoryProvider = Provider<DictionaryRepository>(
  (ref) => DictionaryRepository(ref.watch(appDatabaseProvider)),
);

final progressBackupServiceProvider = Provider<ProgressBackupService>(
  (ref) => ProgressBackupService(ref.watch(appDatabaseProvider)),
);
