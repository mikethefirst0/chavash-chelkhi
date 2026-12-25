/// Clean interface for future on-device mini-LLM tutor (`DECISIONS.md` Branch 6).
///
/// No LLM weights are bundled in MVP; [StubLocalTutorService] returns `null`
/// cleanly so callers fall back to static PLF hints.
abstract interface class LocalTutorService {
  bool get isAvailable;

  Future<String?> explainMistake({
    required String promptRu,
    required String userCv,
    required String expectedCv,
    required List<String> lessonPlfs,
  });

  Future<String?> generateMnemonic({
    required String frontRu,
    required String backCv,
    required int lapses,
  });
}

class StubLocalTutorService implements LocalTutorService {
  const StubLocalTutorService();

  @override
  bool get isAvailable => false;

  @override
  Future<String?> explainMistake({
    required String promptRu,
    required String userCv,
    required String expectedCv,
    required List<String> lessonPlfs,
  }) async => null;

  @override
  Future<String?> generateMnemonic({
    required String frontRu,
    required String backCv,
    required int lapses,
  }) async => null;
}
