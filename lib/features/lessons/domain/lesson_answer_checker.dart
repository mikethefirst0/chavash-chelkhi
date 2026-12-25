import '../../speech/domain/cer_answer_matcher.dart';

enum AnswerMatchKind { exact, diacriticSlip, mismatch }

class AnswerCheckResult {
  const AnswerCheckResult({required this.kind, required this.message});

  final AnswerMatchKind kind;
  final String message;
}

/// Compares learner input against [expectedCv] with gentle diacritic feedback.
AnswerCheckResult checkLessonAnswer(String input, String expectedCv) {
  final res = CerAnswerMatcher.match(input, expectedCv);
  return switch (res.verdict) {
    CerVerdict.exact || CerVerdict.acceptedFuzzy => AnswerCheckResult(
      kind: AnswerMatchKind.exact,
      message: res.message,
    ),
    CerVerdict.diacriticSlip => AnswerCheckResult(
      kind: AnswerMatchKind.diacriticSlip,
      message: res.message,
    ),
    CerVerdict.suffixError || CerVerdict.stemMismatch => AnswerCheckResult(
      kind: AnswerMatchKind.mismatch,
      message: res.message,
    ),
  };
}
