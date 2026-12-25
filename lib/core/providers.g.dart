// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in `main()` with the opened, seeded database (and in tests).

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// Overridden in `main()` with the opened, seeded database (and in tests).

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Overridden in `main()` with the opened, seeded database (and in tests).
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'7b884142d58689710a9f19182b927e669587e97d';

@ProviderFor(fsrsScheduling)
final fsrsSchedulingProvider = FsrsSchedulingProvider._();

final class FsrsSchedulingProvider
    extends
        $FunctionalProvider<
          FsrsSchedulingService,
          FsrsSchedulingService,
          FsrsSchedulingService
        >
    with $Provider<FsrsSchedulingService> {
  FsrsSchedulingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fsrsSchedulingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fsrsSchedulingHash();

  @$internal
  @override
  $ProviderElement<FsrsSchedulingService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FsrsSchedulingService create(Ref ref) {
    return fsrsScheduling(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FsrsSchedulingService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FsrsSchedulingService>(value),
    );
  }
}

String _$fsrsSchedulingHash() => r'f533492e0ba169d0ff5d89c61177395cf84a6c85';

@ProviderFor(reviewRepository)
final reviewRepositoryProvider = ReviewRepositoryProvider._();

final class ReviewRepositoryProvider
    extends
        $FunctionalProvider<
          ReviewRepository,
          ReviewRepository,
          ReviewRepository
        >
    with $Provider<ReviewRepository> {
  ReviewRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewRepositoryHash();

  @$internal
  @override
  $ProviderElement<ReviewRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReviewRepository create(Ref ref) {
    return reviewRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReviewRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReviewRepository>(value),
    );
  }
}

String _$reviewRepositoryHash() => r'097aeeb585a73a9f726743bc3ce336214b894254';

@ProviderFor(lessonRepository)
final lessonRepositoryProvider = LessonRepositoryProvider._();

final class LessonRepositoryProvider
    extends
        $FunctionalProvider<
          LessonRepository,
          LessonRepository,
          LessonRepository
        >
    with $Provider<LessonRepository> {
  LessonRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lessonRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lessonRepositoryHash();

  @$internal
  @override
  $ProviderElement<LessonRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LessonRepository create(Ref ref) {
    return lessonRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LessonRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LessonRepository>(value),
    );
  }
}

String _$lessonRepositoryHash() => r'6294ec2f192b7ac2d6ff00585edbf0b351c9431b';

@ProviderFor(lessonDetail)
final lessonDetailProvider = LessonDetailFamily._();

final class LessonDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<LessonDetail?>,
          LessonDetail?,
          FutureOr<LessonDetail?>
        >
    with $FutureModifier<LessonDetail?>, $FutureProvider<LessonDetail?> {
  LessonDetailProvider._({
    required LessonDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'lessonDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lessonDetailHash();

  @override
  String toString() {
    return r'lessonDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LessonDetail?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LessonDetail?> create(Ref ref) {
    final argument = this.argument as int;
    return lessonDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LessonDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lessonDetailHash() => r'6f585d7731b2a7a6799f68e58088270425e2cf1f';

final class LessonDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<LessonDetail?>, int> {
  LessonDetailFamily._()
    : super(
        retry: null,
        name: r'lessonDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LessonDetailProvider call(int lessonId) =>
      LessonDetailProvider._(argument: lessonId, from: this);

  @override
  String toString() => r'lessonDetailProvider';
}

@ProviderFor(habit)
final habitProvider = HabitProvider._();

final class HabitProvider
    extends
        $FunctionalProvider<
          AsyncValue<HabitSnapshot>,
          HabitSnapshot,
          Stream<HabitSnapshot>
        >
    with $FutureModifier<HabitSnapshot>, $StreamProvider<HabitSnapshot> {
  HabitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitHash();

  @$internal
  @override
  $StreamProviderElement<HabitSnapshot> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<HabitSnapshot> create(Ref ref) {
    return habit(ref);
  }
}

String _$habitHash() => r'e7f497a0bd52d48d1fbc6320c41b060634673376';

@ProviderFor(dueCount)
final dueCountProvider = DueCountProvider._();

final class DueCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  DueCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dueCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dueCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return dueCount(ref);
  }
}

String _$dueCountHash() => r'06bc54fae3c6d3b2ed07542be56f1cde99ff9d64';
