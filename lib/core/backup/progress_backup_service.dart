import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/speech/data/sha256_util.dart';
import '../database/app_database.dart';
import '../database/seed/seed_sync.dart';
import '../database/seed/lemma.dart';

const kBackupFormatVersion = 1;
final _initialDueUtc = DateTime.utc(2000, 1, 1);

class BackupValidationException implements Exception {
  const BackupValidationException(this.message);

  final String message;

  @override
  String toString() => 'BackupValidationException: $message';
}

class BackupExportResult {
  const BackupExportResult({
    required this.filePath,
    required this.completedLessons,
    required this.fsrsStatesCount,
    required this.reviewLogsCount,
    required this.sha256,
    required this.exportedAtUtc,
  });

  final String filePath;
  final int completedLessons;
  final int fsrsStatesCount;
  final int reviewLogsCount;
  final String sha256;
  final DateTime exportedAtUtc;
}

class BackupImportResult {
  const BackupImportResult({
    required this.completedLessons,
    required this.fsrsStatesRestored,
    required this.reviewLogsRestored,
    this.preImportBackupPath,
  });

  final int completedLessons;
  final int fsrsStatesRestored;
  final int reviewLogsRestored;
  final String? preImportBackupPath;
}

/// Deterministic canonical JSON encoder (sorted map keys) for stable SHA-256.
String canonicalJsonEncode(Object? value) => jsonEncode(_canonicalize(value));

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return <String, Object?>{for (final k in keys) k: _canonicalize(value[k])};
  }
  if (value is List) {
    return [for (final item in value) _canonicalize(item)];
  }
  return value;
}

/// WAL-safe offline export and schema/SHA-256-validated atomic import of user
/// learning progress (`ADR-004`, `FR-015`, `NFR-002`).
class ProgressBackupService {
  ProgressBackupService(
    this._db, {
    Future<Directory> Function()? backupDirProvider,
  }) : _backupDirProvider = backupDirProvider ?? _defaultBackupDir;

  final AppDatabase _db;
  final Future<Directory> Function() _backupDirProvider;

  static Future<Directory> _defaultBackupDir() async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'backups'));
  }

  Future<File> defaultBackupFile() async {
    final dir = await _backupDirProvider();
    return File(p.join(dir.path, 'chuvash_chelkhe_backup_v1.json'));
  }

  Future<File> preImportSafetyFile() async {
    final dir = await _backupDirProvider();
    return File(p.join(dir.path, 'pre_import_safety_v1.json'));
  }

  Future<void> _bestEffortWalCheckpoint(String mode) async {
    try {
      await _db.customStatement('PRAGMA wal_checkpoint($mode)');
    } catch (_) {
      // In-memory SQLite databases or non-WAL modes may ignore checkpoints.
    }
  }

  Future<BackupExportResult> exportToFile(File target) async {
    await _bestEffortWalCheckpoint('PASSIVE');
    final exportedAtUtc = DateTime.now().toUtc();

    final payload = await _db.transaction(() async {
      final completedRows =
          await (_db.select(_db.lessons)
                ..where((l) => l.isCompleted.equals(true))
                ..orderBy([(l) => OrderingTerm.asc(l.id)]))
              .get();
      final completedLessonIds = [for (final l in completedRows) l.id];

      final cards = await _db.select(_db.studyCards).get();
      final cardById = {for (final c in cards) c.id: c};

      final fsrsRows = await (_db.select(
        _db.fsrsStates,
      )..orderBy([(s) => OrderingTerm.asc(s.cardId)])).get();
      final fsrsList = <Map<String, Object?>>[
        for (final s in fsrsRows)
          {
            'cardId': s.cardId,
            'sourceKey': cardById[s.cardId]?.sourceKey,
            'state': s.state.name,
            'step': s.step,
            'stability': s.stability,
            'difficulty': s.difficulty,
            'dueUtc': s.dueUtc.toUtc().toIso8601String(),
            'lastReviewUtc': s.lastReviewUtc?.toUtc().toIso8601String(),
            'reps': s.reps,
            'lapses': s.lapses,
          },
      ];

      final logRows = await (_db.select(
        _db.reviewLogs,
      )..orderBy([(r) => OrderingTerm.asc(r.id)])).get();
      final logsList = <Map<String, Object?>>[
        for (final r in logRows)
          {
            'cardId': r.cardId,
            'sourceKey': cardById[r.cardId]?.sourceKey,
            'rating': r.rating,
            'reviewedAtUtc': r.reviewedAtUtc.toUtc().toIso8601String(),
            'elapsedMs': r.elapsedMs,
            'inputMode': r.inputMode.name,
            'cerScore': r.cerScore,
            'prevSnapshotJson': r.prevSnapshotJson,
          },
      ];

      final habitRow = await (_db.select(
        _db.userHabitState,
      )..where((h) => h.id.equals(habitRowId))).getSingle();

      final tipRows = await (_db.select(
        _db.humorTips,
      )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
      final tipsList = <Map<String, Object?>>[
        for (final t in tipRows)
          if (t.shownCount > 0 || t.lastShownUtc != null)
            {
              'jokeText': t.jokeText,
              'shownCount': t.shownCount,
              'lastShownUtc': t.lastShownUtc?.toUtc().toIso8601String(),
            },
      ];

      final metaRows = await _db.select(_db.appMeta).get();
      final userMeta = <String, String>{
        for (final m in metaRows)
          if (m.key != kSeedContentVersionKey) m.key: m.value,
      };

      return <String, Object?>{
        'completedLessonIds': completedLessonIds,
        'fsrsStates': fsrsList,
        'reviewLogs': logsList,
        'habit': <String, Object?>{
          'dailyGoalCards': habitRow.dailyGoalCards,
          'easyStreakDays': habitRow.easyStreakDays,
          'currentStreakDays': habitRow.currentStreakDays,
          'freezeTokens': habitRow.freezeTokens,
          'lastActiveDate': habitRow.lastActiveDate?.toUtc().toIso8601String(),
          'tiredModeUsedCount': habitRow.tiredModeUsedCount,
        },
        'humorTips': tipsList,
        'userMeta': userMeta,
      };
    });

    final digest = sha256Hex(utf8.encode(canonicalJsonEncode(payload)));
    final envelope = <String, Object?>{
      'formatVersion': kBackupFormatVersion,
      'exportedAtUtc': exportedAtUtc.toIso8601String(),
      'sha256': digest,
      'payload': payload,
    };

    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.tmp');
    if (tmp.existsSync()) tmp.deleteSync();
    await tmp.writeAsString(
      const JsonEncoder.withIndent('  ').convert(envelope),
      encoding: utf8,
      flush: true,
    );
    if (target.existsSync()) target.deleteSync();
    await tmp.rename(target.path);

    return BackupExportResult(
      filePath: target.path,
      completedLessons: (payload['completedLessonIds'] as List).length,
      fsrsStatesCount: (payload['fsrsStates'] as List).length,
      reviewLogsCount: (payload['reviewLogs'] as List).length,
      sha256: digest,
      exportedAtUtc: exportedAtUtc,
    );
  }

  Future<BackupImportResult> importFromFile(
    File source, {
    File? preImportSafetyFile,
  }) async {
    if (!source.existsSync()) {
      throw BackupValidationException('Файл резервной копии не найден.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(await source.readAsString(encoding: utf8));
    } catch (e) {
      throw BackupValidationException('Некорректный JSON резервной копии: $e');
    }
    if (decoded is! Map) {
      throw const BackupValidationException(
        'Резервная копия должна быть JSON-объектом.',
      );
    }
    if (decoded['formatVersion'] != kBackupFormatVersion) {
      throw BackupValidationException(
        'Неподдерживаемая версия формата: ${decoded['formatVersion']}.',
      );
    }
    final expectedSha = decoded['sha256'];
    final payload = decoded['payload'];
    if (expectedSha is! String || payload is! Map) {
      throw const BackupValidationException(
        'Отсутствует контрольная сумма SHA-256 или данные payload.',
      );
    }

    final actualSha = sha256Hex(utf8.encode(canonicalJsonEncode(payload)));
    if (actualSha != expectedSha.toLowerCase()) {
      throw const BackupValidationException(
        'Нарушена целостность резервной копии (несовпадение SHA-256).',
      );
    }

    final validated = await _validatePayload(payload);

    String? safetyPath;
    if (preImportSafetyFile != null) {
      final safety = await exportToFile(preImportSafetyFile);
      safetyPath = safety.filePath;
    }

    await _db.transaction(() async {
      await _db
          .update(_db.lessons)
          .write(const LessonsCompanion(isCompleted: Value(false)));
      for (final lessonId in validated.completedLessonIds) {
        await (_db.update(_db.lessons)..where((l) => l.id.equals(lessonId)))
            .write(const LessonsCompanion(isCompleted: Value(true)));
      }

      // Reset all existing FSRS states to initial defaults, then apply restored rows.
      await _db
          .update(_db.fsrsStates)
          .write(
            FsrsStatesCompanion(
              state: const Value(CardState.learning),
              step: const Value(0),
              stability: const Value(null),
              difficulty: const Value(null),
              dueUtc: Value(_initialDueUtc),
              lastReviewUtc: const Value(null),
              reps: const Value(0),
              lapses: const Value(0),
            ),
          );
      for (final s in validated.fsrsStates) {
        await _db
            .into(_db.fsrsStates)
            .insertOnConflictUpdate(
              FsrsStatesCompanion.insert(
                cardId: Value(s.cardId),
                state: s.state,
                step: Value(s.step),
                stability: Value(s.stability),
                difficulty: Value(s.difficulty),
                dueUtc: s.dueUtc,
                lastReviewUtc: Value(s.lastReviewUtc),
                reps: Value(s.reps),
                lapses: Value(s.lapses),
              ),
            );
      }

      await _db.delete(_db.reviewLogs).go();
      if (validated.reviewLogs.isNotEmpty) {
        await _db.batch((b) {
          b.insertAll(_db.reviewLogs, [
            for (final r in validated.reviewLogs)
              ReviewLogsCompanion.insert(
                cardId: r.cardId,
                rating: r.rating,
                reviewedAtUtc: r.reviewedAtUtc,
                elapsedMs: Value(r.elapsedMs),
                inputMode: r.inputMode,
                cerScore: Value(r.cerScore),
                prevSnapshotJson: Value(r.prevSnapshotJson),
              ),
          ]);
        });
      }

      await (_db.update(
        _db.userHabitState,
      )..where((h) => h.id.equals(habitRowId))).write(
        UserHabitStateCompanion(
          dailyGoalCards: Value(validated.dailyGoalCards),
          easyStreakDays: Value(validated.easyStreakDays),
          currentStreakDays: Value(validated.currentStreakDays),
          freezeTokens: Value(validated.freezeTokens),
          lastActiveDate: Value(validated.lastActiveDate),
          tiredModeUsedCount: Value(validated.tiredModeUsedCount),
        ),
      );

      await _db
          .update(_db.humorTips)
          .write(
            const HumorTipsCompanion(
              shownCount: Value(0),
              lastShownUtc: Value(null),
            ),
          );
      for (final tip in validated.humorTips) {
        await (_db.update(
          _db.humorTips,
        )..where((t) => t.jokeText.equals(tip.jokeText))).write(
          HumorTipsCompanion(
            shownCount: Value(tip.shownCount),
            lastShownUtc: Value(tip.lastShownUtc),
          ),
        );
      }

      await (_db.delete(
        _db.appMeta,
      )..where((m) => m.key.equals(kSeedContentVersionKey).not())).go();
      for (final entry in validated.userMeta.entries) {
        await _db.setMeta(entry.key, entry.value);
      }
    });

    await _bestEffortWalCheckpoint('TRUNCATE');

    return BackupImportResult(
      completedLessons: validated.completedLessonIds.length,
      fsrsStatesRestored: validated.fsrsStates.length,
      reviewLogsRestored: validated.reviewLogs.length,
      preImportBackupPath: safetyPath,
    );
  }

  Future<_ValidatedBackup> _validatePayload(Map<dynamic, dynamic> pMap) async {
    final completedRaw = pMap['completedLessonIds'];
    final fsrsRaw = pMap['fsrsStates'];
    final logsRaw = pMap['reviewLogs'];
    final habitRaw = pMap['habit'];
    final tipsRaw = pMap['humorTips'] ?? const <Object?>[];
    final metaRaw = pMap['userMeta'] ?? const <String, Object?>{};

    if (completedRaw is! List ||
        fsrsRaw is! List ||
        logsRaw is! List ||
        habitRaw is! Map ||
        tipsRaw is! List ||
        metaRaw is! Map) {
      throw const BackupValidationException(
        'Нарушена структура разделов резервной копии.',
      );
    }

    final existingLessonIds = {
      for (final l in await _db.select(_db.lessons).get()) l.id,
    };
    final completedIds = <int>[];
    for (final id in completedRaw) {
      if (id is! int || !existingLessonIds.contains(id)) {
        throw BackupValidationException(
          'Неизвестный идентификатор урока в копии: $id.',
        );
      }
      completedIds.add(id);
    }

    final cards = await _db.select(_db.studyCards).get();
    final cardIdBySourceKey = <String, int>{
      for (final c in cards)
        if (c.sourceKey != null) c.sourceKey!: c.id,
    };
    final cardIdSet = {for (final c in cards) c.id};

    int resolveCardId(Map<dynamic, dynamic> row) {
      final sk = row['sourceKey'];
      if (sk is String && cardIdBySourceKey.containsKey(sk)) {
        return cardIdBySourceKey[sk]!;
      }
      final cid = row['cardId'];
      if (cid is int && cardIdSet.contains(cid)) {
        return cid;
      }
      throw BackupValidationException(
        'Карточка не найдена в текущей базе (sourceKey=$sk, cardId=$cid).',
      );
    }

    final fsrsStates = <_RestoredFsrs>[];
    for (final item in fsrsRaw) {
      if (item is! Map) {
        throw const BackupValidationException('Некорректная запись FSRS.');
      }
      final cardId = resolveCardId(item);
      final stateName = item['state'];
      final state = CardState.values
          .where((s) => s.name == stateName)
          .firstOrNull;
      final dueRaw = item['dueUtc'];
      final dueUtc = dueRaw is String
          ? DateTime.tryParse(dueRaw)?.toUtc()
          : null;
      final lastRaw = item['lastReviewUtc'];
      DateTime? lastReviewUtc;
      if (lastRaw != null) {
        lastReviewUtc = lastRaw is String
            ? DateTime.tryParse(lastRaw)?.toUtc()
            : null;
        if (lastReviewUtc == null) {
          throw const BackupValidationException(
            'Некорректная дата lastReviewUtc.',
          );
        }
      }
      final step = item['step'];
      final stability = item['stability'];
      final difficulty = item['difficulty'];
      final reps = item['reps'];
      final lapses = item['lapses'];
      if (state == null ||
          dueUtc == null ||
          (step != null && step is! int) ||
          (stability != null && stability is! num) ||
          (difficulty != null && difficulty is! num) ||
          reps is! int ||
          reps < 0 ||
          lapses is! int ||
          lapses < 0) {
        throw const BackupValidationException(
          'Некорректные параметры FSRS в резервной копии.',
        );
      }
      fsrsStates.add(
        _RestoredFsrs(
          cardId: cardId,
          state: state,
          step: step as int?,
          stability: (stability as num?)?.toDouble(),
          difficulty: (difficulty as num?)?.toDouble(),
          dueUtc: dueUtc,
          lastReviewUtc: lastReviewUtc,
          reps: reps,
          lapses: lapses,
        ),
      );
    }

    final reviewLogs = <_RestoredLog>[];
    for (final item in logsRaw) {
      if (item is! Map) {
        throw const BackupValidationException('Некорректная запись ReviewLog.');
      }
      final cardId = resolveCardId(item);
      final rating = item['rating'];
      final reviewedRaw = item['reviewedAtUtc'];
      final reviewedAtUtc = reviewedRaw is String
          ? DateTime.tryParse(reviewedRaw)?.toUtc()
          : null;
      final elapsedMs = item['elapsedMs'];
      final inputName = item['inputMode'];
      final inputMode = InputMode.values
          .where((m) => m.name == inputName)
          .firstOrNull;
      final cerScore = item['cerScore'];
      final prevSnapshot = item['prevSnapshotJson'];
      if (rating is! int ||
          rating < 1 ||
          rating > 4 ||
          reviewedAtUtc == null ||
          (elapsedMs != null && elapsedMs is! int) ||
          inputMode == null ||
          (cerScore != null && cerScore is! num) ||
          (prevSnapshot != null && prevSnapshot is! String)) {
        throw const BackupValidationException(
          'Некорректная запись истории повторений в копии.',
        );
      }
      reviewLogs.add(
        _RestoredLog(
          cardId: cardId,
          rating: rating,
          reviewedAtUtc: reviewedAtUtc,
          elapsedMs: elapsedMs as int?,
          inputMode: inputMode,
          cerScore: (cerScore as num?)?.toDouble(),
          prevSnapshotJson: prevSnapshot as String?,
        ),
      );
    }

    final dailyGoal = habitRaw['dailyGoalCards'];
    final easyStreak = habitRaw['easyStreakDays'];
    final currentStreak = habitRaw['currentStreakDays'];
    final freezeTokens = habitRaw['freezeTokens'];
    final tiredCount = habitRaw['tiredModeUsedCount'];
    final lastActiveRaw = habitRaw['lastActiveDate'];
    DateTime? lastActiveDate;
    if (lastActiveRaw != null) {
      lastActiveDate = lastActiveRaw is String
          ? DateTime.tryParse(lastActiveRaw)?.toUtc()
          : null;
      if (lastActiveDate == null) {
        throw const BackupValidationException(
          'Некорректная дата lastActiveDate в привычках.',
        );
      }
    }
    if (dailyGoal is! int ||
        dailyGoal < 1 ||
        easyStreak is! int ||
        easyStreak < 0 ||
        currentStreak is! int ||
        currentStreak < 0 ||
        freezeTokens is! int ||
        freezeTokens < 0 ||
        tiredCount is! int ||
        tiredCount < 0) {
      throw const BackupValidationException(
        'Некорректные параметры привычек в резервной копии.',
      );
    }

    final tips = <_RestoredTip>[];
    for (final t in tipsRaw) {
      if (t is! Map) {
        throw const BackupValidationException('Некорректная запись HumorTip.');
      }
      final joke = t['jokeText'];
      final shownCount = t['shownCount'];
      final lastShownRaw = t['lastShownUtc'];
      DateTime? lastShownUtc;
      if (lastShownRaw != null) {
        lastShownUtc = lastShownRaw is String
            ? DateTime.tryParse(lastShownRaw)?.toUtc()
            : null;
        if (lastShownUtc == null) {
          throw const BackupValidationException(
            'Некорректная дата lastShownUtc.',
          );
        }
      }
      if (joke is! String || shownCount is! int || shownCount < 0) {
        throw const BackupValidationException('Некорректная запись совета.');
      }
      tips.add(
        _RestoredTip(
          jokeText: joke,
          shownCount: shownCount,
          lastShownUtc: lastShownUtc,
        ),
      );
    }

    final userMeta = <String, String>{};
    for (final entry in metaRaw.entries) {
      if (entry.key is! String || entry.value is! String) {
        throw const BackupValidationException('Некорректные метаданные копии.');
      }
      final k = entry.key as String;
      if (k != kSeedContentVersionKey) {
        userMeta[normalizeBookmarkKey(k)] = entry.value as String;
      }
    }

    return _ValidatedBackup(
      completedLessonIds: completedIds,
      fsrsStates: fsrsStates,
      reviewLogs: reviewLogs,
      dailyGoalCards: dailyGoal,
      easyStreakDays: easyStreak,
      currentStreakDays: currentStreak,
      freezeTokens: freezeTokens,
      lastActiveDate: lastActiveDate,
      tiredModeUsedCount: tiredCount,
      humorTips: tips,
      userMeta: userMeta,
    );
  }
}

class _ValidatedBackup {
  const _ValidatedBackup({
    required this.completedLessonIds,
    required this.fsrsStates,
    required this.reviewLogs,
    required this.dailyGoalCards,
    required this.easyStreakDays,
    required this.currentStreakDays,
    required this.freezeTokens,
    required this.lastActiveDate,
    required this.tiredModeUsedCount,
    required this.humorTips,
    required this.userMeta,
  });

  final List<int> completedLessonIds;
  final List<_RestoredFsrs> fsrsStates;
  final List<_RestoredLog> reviewLogs;
  final int dailyGoalCards;
  final int easyStreakDays;
  final int currentStreakDays;
  final int freezeTokens;
  final DateTime? lastActiveDate;
  final int tiredModeUsedCount;
  final List<_RestoredTip> humorTips;
  final Map<String, String> userMeta;
}

class _RestoredFsrs {
  const _RestoredFsrs({
    required this.cardId,
    required this.state,
    required this.step,
    required this.stability,
    required this.difficulty,
    required this.dueUtc,
    required this.lastReviewUtc,
    required this.reps,
    required this.lapses,
  });

  final int cardId;
  final CardState state;
  final int? step;
  final double? stability;
  final double? difficulty;
  final DateTime dueUtc;
  final DateTime? lastReviewUtc;
  final int reps;
  final int lapses;
}

class _RestoredLog {
  const _RestoredLog({
    required this.cardId,
    required this.rating,
    required this.reviewedAtUtc,
    required this.elapsedMs,
    required this.inputMode,
    required this.cerScore,
    required this.prevSnapshotJson,
  });

  final int cardId;
  final int rating;
  final DateTime reviewedAtUtc;
  final int? elapsedMs;
  final InputMode inputMode;
  final double? cerScore;
  final String? prevSnapshotJson;
}

class _RestoredTip {
  const _RestoredTip({
    required this.jokeText,
    required this.shownCount,
    required this.lastShownUtc,
  });

  final String jokeText;
  final int shownCount;
  final DateTime? lastShownUtc;
}
