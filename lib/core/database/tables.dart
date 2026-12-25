import 'package:drift/drift.dart';

/// Kind of a lesson exercise (blueprint: only_new, drill, text).
enum ExerciseType { onlyNew, drill, text }

/// Utterance type of an exercise item (blueprint: `+`, `-`, `?`, or null).
enum Polarity {
  affirmative('+'),
  negative('-'),
  question('?');

  const Polarity(this.symbol);

  /// Symbol stored in the database.
  final String symbol;

  static Polarity fromSymbol(String symbol) =>
      values.firstWhere((p) => p.symbol == symbol);
}

/// Stores [Polarity] as `+`, `-`, `?`.
class PolarityConverter extends TypeConverter<Polarity, String> {
  const PolarityConverter();

  @override
  Polarity fromSql(String fromDb) => Polarity.fromSymbol(fromDb);

  @override
  String toSql(Polarity value) => value.symbol;
}

/// FSRS learning state as persisted (mirrors `fsrs.State`).
enum CardState { learning, review, relearning }

/// How the learner produced the answer.
enum InputMode { tap, text, voice }

@DataClassName('Lesson')
class Lessons extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get moduleIndex => integer()();
  IntColumn get orderIndex => integer()();
  TextColumn get title => text()();
  TextColumn get level => text()();

  /// JSON array of short Russian nuance strings (3–4 per lesson).
  TextColumn get nuancesJson => text().withDefault(const Constant('[]'))();
  TextColumn get grammarTextRu => text().withDefault(const Constant(''))();

  /// JSON array of Chuvash key lines matching [grammarTextRu] sentences.
  TextColumn get grammarTextCvJson =>
      text().withDefault(const Constant('[]'))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

@DataClassName('LessonPlf')
@TableIndex(name: 'lesson_plfs_lesson_id', columns: {#lessonId})
class LessonPlfs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lessonId =>
      integer().references(Lessons, #id, onDelete: KeyAction.cascade)();
  TextColumn get situationRu => text()();
  TextColumn get formulaRu => text()();
  TextColumn get formulaCv => text()();
  TextColumn get exampleCv => text()();
  TextColumn get exampleRu => text()();
}

@DataClassName('LessonExercise')
@TableIndex(
  name: 'lesson_exercises_lesson_order',
  columns: {#lessonId, #orderIndex},
)
class LessonExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lessonId =>
      integer().references(Lessons, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<ExerciseType>()();
  TextColumn get polarity => text().map(const PolarityConverter()).nullable()();
  TextColumn get promptRu => text()();
  TextColumn get answerCv => text()();
  IntColumn get orderIndex => integer()();
  TextColumn get sourceKey => text().nullable()();
}

@DataClassName('StudyCard')
@TableIndex(name: 'study_cards_lesson_id', columns: {#lessonId})
class StudyCards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lessonId =>
      integer().references(Lessons, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().nullable().references(
    LessonExercises,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get frontRu => text()();
  TextColumn get backCv => text()();
  TextColumn get hintJson => text().nullable()();
  TextColumn get audioKey => text().nullable()();
  TextColumn get sourceKey => text().nullable()();
}

/// Scheduling state of a card. A missing row means the card is new.
@DataClassName('FsrsStateRow')
@TableIndex(name: 'fsrs_states_due_reps', columns: {#dueUtc, #reps})
class FsrsStates extends Table {
  IntColumn get cardId =>
      integer().references(StudyCards, #id, onDelete: KeyAction.cascade)();
  TextColumn get state => textEnum<CardState>()();

  /// Learning/relearning step; null while in review.
  IntColumn get step => integer().nullable()();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  DateTimeColumn get dueUtc => dateTime()();
  DateTimeColumn get lastReviewUtc => dateTime().nullable()();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {cardId};
}

@DataClassName('ReviewLogRow')
@TableIndex(name: 'review_logs_reviewed_at', columns: {#reviewedAtUtc})
@TableIndex(name: 'review_logs_card_id', columns: {#cardId})
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId =>
      integer().references(StudyCards, #id, onDelete: KeyAction.cascade)();

  /// FSRS rating value: 1 again, 2 hard, 3 good, 4 easy.
  // Drift's generated table overrides `rating` with a GeneratedColumn; the
  // analyzer flags the self-reference inside `.check(...)`.
  // ignore: recursive_getters
  IntColumn get rating => integer().check(rating.isBetweenValues(1, 4))();
  DateTimeColumn get reviewedAtUtc => dateTime()();
  IntColumn get elapsedMs => integer().nullable()();
  TextColumn get inputMode => textEnum<InputMode>()();
  RealColumn get cerScore => real().nullable()();
  TextColumn get prevSnapshotJson => text().nullable()();
}

/// Single-row table (id = 1) with the micro-habit state.
@DataClassName('UserHabitRow')
class UserHabitState extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dailyGoalCards => integer().withDefault(const Constant(1))();
  IntColumn get easyStreakDays => integer().withDefault(const Constant(0))();
  IntColumn get currentStreakDays => integer().withDefault(const Constant(0))();
  IntColumn get freezeTokens => integer().withDefault(const Constant(1))();

  /// Local calendar day (stored as UTC midnight) when the goal was last met.
  DateTimeColumn get lastActiveDate => dateTime().nullable()();
  IntColumn get tiredModeUsedCount =>
      integer().withDefault(const Constant(0))();
}

@DataClassName('HumorTip')
class HumorTips extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()();
  TextColumn get jokeText => text()();
  TextColumn get techniqueTag => text()();
  IntColumn get shownCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastShownUtc => dateTime().nullable()();
}

/// Content type for post-B1 learning formats (`DECISIONS.md` Branch 4).
enum B1PlusContentType { story, shadowing, monologue }

/// Architectural groundwork for post-B1 stories, shadowing, and monologues.
@DataClassName('B1PlusItem')
@TableIndex(name: 'b1_plus_items_type', columns: {#type, #orderIndex})
class B1PlusItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<B1PlusContentType>()();
  TextColumn get title => text()();
  TextColumn get level => text().withDefault(const Constant('B1+'))();
  TextColumn get bodyCv => text()();
  TextColumn get translationRu => text().withDefault(const Constant(''))();
  TextColumn get audioKey => text().nullable()();
  TextColumn get metadataJson => text().withDefault(const Constant('{}'))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

/// Offline dictionary entries backing tap-to-lookup reading at B1+.
@DataClassName('DictionaryEntry')
@TableIndex(name: 'dictionary_entries_cv', columns: {#lemmaCv})
class DictionaryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get lemmaCv => text()();
  TextColumn get translationRu => text()();
  TextColumn get partOfSpeech => text().nullable()();
  TextColumn get exampleCv => text().nullable()();
}

/// Key-value metadata (seed content version, selected speech model, etc.).
@DataClassName('AppMetaRow')
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
