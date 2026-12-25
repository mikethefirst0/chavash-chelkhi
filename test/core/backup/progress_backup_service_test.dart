import 'dart:convert';
import 'dart:io';

import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/core/backup/progress_backup_service.dart';
import 'package:chuvash_chelkhe/core/backup/qr_frames.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/habit/domain/habit_policy.dart';
import 'package:chuvash_chelkhe/features/lessons/data/lesson_repository.dart';
import 'package:chuvash_chelkhe/features/profile/presentation/profile_screen.dart';
import 'package:chuvash_chelkhe/features/review/data/review_repository.dart';
import 'package:chuvash_chelkhe/features/review/domain/fsrs_scheduling_service.dart';
import 'package:chuvash_chelkhe/features/speech/data/sha256_util.dart';
import 'package:chuvash_chelkhe/features/speech/data/speech_model_manager.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../helpers/test_db.dart';

void main() {
  group('ProgressBackupService (WAL roundtrip + negative)', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('backup_wal_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    AppDatabase openWalFromSeed(File dbFile) {
      File('assets/db/chuvash_seed.sqlite').copySync(dbFile.path);
      return AppDatabase(
        NativeDatabase(
          dbFile,
          setup: (raw) {
            raw.execute('PRAGMA journal_mode = WAL;');
            raw.execute('PRAGMA foreign_keys = ON;');
          },
        ),
      );
    }

    test('exports and imports full progress across file-backed WAL SQLite databases with safety backup', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db1File = File(p.join(tempDir.path, 'db1.sqlite'));
      final db1 = openWalFromSeed(db1File);

      await LessonRepository(db1).markCompleted(1);
      await LessonRepository(db1).markCompleted(2);
      final reviewRepo1 = ReviewRepository(
        db1,
        FsrsSchedulingService.deterministic(),
      );
      await reviewRepo1.setDailyGoal(2);
      await reviewRepo1.submitReview(
        cardId: 1,
        rating: Rating.good,
        inputMode: InputMode.text,
        cerScore: 0.0,
        now: DateTime.utc(2026, 6, 1, 12),
      );
      await reviewRepo1.submitReview(
        cardId: 2,
        rating: Rating.hard,
        now: DateTime.utc(2026, 6, 1, 12, 1),
      );
      await db1.setMeta('selected_stt_model', 'whisperTurbo');
      await db1.setMeta('trainer.sets.v1', '{"test":["это книга."]}');

      final backupFile = File(p.join(tempDir.path, 'export.json'));
      final exportRes = await ProgressBackupService(db1)
          .exportToFile(backupFile);
      expect(exportRes.completedLessons, 2);
      expect(exportRes.reviewLogsCount, 2);
      expect(backupFile.existsSync(), isTrue);
      final original = await backupFile.readAsBytes();
      final frames = progressFrames(original);
      expect(frames.length, greaterThan(1));
      final collector = ProgressCollector();
      for (final frame in frames.reversed) {
        expect(collector.add(frame), isTrue);
        expect(collector.add(frame), isFalse);
      }
      final bytes = await collector.unpack();
      expect(bytes, orderedEquals(original));
      await backupFile.writeAsBytes(bytes);
      await db1.close();

      // Import into a brand-new WAL database (with existing lesson 5 progress
      // that should be captured in preImportSafetyFile).
      final db2File = File(p.join(tempDir.path, 'db2.sqlite'));
      final db2 = openWalFromSeed(db2File);
      await LessonRepository(db2).markCompleted(5);
      final safetyFile = File(p.join(tempDir.path, 'safety.json'));

      final importRes = await ProgressBackupService(db2)
          .importFromFile(backupFile, preImportSafetyFile: safetyFile);
      expect(importRes.completedLessons, 2);
      expect(importRes.reviewLogsRestored, 2);
      expect(await db2.getMeta('trainer.sets.v1'), '{"test":["это книга."]}');
      expect(safetyFile.existsSync(), isTrue);
      await db2.close();

      // Reopen db2 from disk and verify full restoration.
      final reopened = AppDatabase(
        NativeDatabase(
          db2File,
          setup: (raw) {
            raw.execute('PRAGMA journal_mode = WAL;');
            raw.execute('PRAGMA foreign_keys = ON;');
          },
        ),
      );
      addTearDown(reopened.close);

      final completed = await (reopened.select(
        reopened.lessons,
      )..where((l) => l.isCompleted.equals(true))).get();
      expect(completed.map((l) => l.id).toSet(), {1, 2});

      final c1State = await (reopened.select(
        reopened.fsrsStates,
      )..where((s) => s.cardId.equals(1))).getSingle();
      expect(c1State.reps, 1);
      expect(c1State.stability, isNotNull);

      expect(await reopened.reviewLogs.count().getSingle(), 2);
      final habit = await ReviewRepository(
        reopened,
        FsrsSchedulingService.deterministic(),
      ).loadHabit();
      expect(habit.dailyGoalCards, 2);
      expect(habit.currentStreakDays, 1);
      expect(await reopened.getMeta('selected_stt_model'), 'whisperTurbo');

      // Verify safety backup recorded lesson 5 before import overwrote it.
      final safetyMap =
          jsonDecode(safetyFile.readAsStringSync()) as Map<String, Object?>;
      final safetyPayload = safetyMap['payload'] as Map<String, Object?>;
      expect(safetyPayload['completedLessonIds'], [5]);
    });

    test('rejects corrupt, tampered, unsupported-version, and invalid-schema backups without mutating DB', () async {
      final db = await openSeededTestDb();
      await LessonRepository(db).markCompleted(1);
      final service = ProgressBackupService(db);

      final validFile = File(p.join(tempDir.path, 'valid.json'));
      await service.exportToFile(validFile);
      final validMap =
          jsonDecode(validFile.readAsStringSync()) as Map<String, dynamic>;

      Future<void> expectRejected(File f) async {
        await expectLater(
          service.importFromFile(f),
          throwsA(isA<BackupValidationException>()),
        );
        final l1 = await (db.select(
          db.lessons,
        )..where((l) => l.id.equals(1))).getSingle();
        expect(l1.isCompleted, isTrue);
      }

      // 1. Corrupt non-JSON
      final corrupt = File(p.join(tempDir.path, 'corrupt.json'))
        ..writeAsStringSync('{broken-json');
      await expectRejected(corrupt);

      // 2. Tampered payload (SHA-256 mismatch)
      final tamperedMap =
          jsonDecode(jsonEncode(validMap)) as Map<String, dynamic>;
      (tamperedMap['payload'] as Map<String, dynamic>)['completedLessonIds'] = [
        1,
      ];
      (tamperedMap['payload']
              as Map<String, dynamic>)['habit']['dailyGoalCards'] =
          10;
      final tampered = File(p.join(tempDir.path, 'tampered.json'))
        ..writeAsStringSync(jsonEncode(tamperedMap));
      await expectRejected(tampered);

      // 3. Unsupported formatVersion
      final wrongVer = Map<String, dynamic>.from(validMap)
        ..['formatVersion'] = 99;
      final wrongVerFile = File(p.join(tempDir.path, 'wrong_ver.json'))
        ..writeAsStringSync(jsonEncode(wrongVer));
      await expectRejected(wrongVerFile);

      // 4. Re-signed but invalid dailyGoalCards = 0
      final badHabitPayload =
          jsonDecode(jsonEncode(validMap['payload'])) as Map<String, dynamic>;
      (badHabitPayload['habit'] as Map<String, dynamic>)['dailyGoalCards'] = 0;
      final badHabitFile = File(p.join(tempDir.path, 'bad_habit.json'))
        ..writeAsStringSync(
          jsonEncode({
            'formatVersion': kBackupFormatVersion,
            'sha256': sha256Hex(
              utf8.encode(canonicalJsonEncode(badHabitPayload)),
            ),
            'payload': badHabitPayload,
          }),
        );
      await expectRejected(badHabitFile);

      // 5. Re-signed but unknown lessonId 9999
      final badLessonPayload =
          jsonDecode(jsonEncode(validMap['payload'])) as Map<String, dynamic>;
      badLessonPayload['completedLessonIds'] = [9999];
      final badLessonFile = File(p.join(tempDir.path, 'bad_lesson.json'))
        ..writeAsStringSync(
          jsonEncode({
            'formatVersion': kBackupFormatVersion,
            'sha256': sha256Hex(
              utf8.encode(canonicalJsonEncode(badLessonPayload)),
            ),
            'payload': badLessonPayload,
          }),
        );
      await expectRejected(badLessonFile);
    });
  });

  group('ProfileScreen Backup UI', () {
    testWidgets('saves backup and restores with confirmation dialog', (
      tester,
    ) async {
      final tempDir = Directory.systemTemp.createTempSync('backup_ui_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          try {
            tempDir.deleteSync(recursive: true);
          } catch (_) {}
        }
      });
      final db = await openSeededTestDb();
      await LessonRepository(db).markCompleted(1);
      final seededLessons = await db.select(db.lessons).get();

      final backupService = ProgressBackupService(
        db,
        backupDirProvider: () async => tempDir,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            lessonsProvider.overrideWith((ref) => Stream.value(seededLessons)),
            habitProvider.overrideWith(
              (ref) => Stream.value(const HabitSnapshot()),
            ),
            speechModelManagerProvider.overrideWithValue(
              SpeechModelManager(baseDirProvider: () async => tempDir),
            ),
            progressBackupServiceProvider.overrideWithValue(backupService),
          ],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final saveBtn = find.text('Сохранить копию');
      await tester.scrollUntilVisible(
        saveBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      for (
        var i = 0;
        i < 20 && find.textContaining('Копия сохранена').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump();
      }
      expect(find.textContaining('Копия сохранена'), findsOneWidget);

      // Mutate lesson 1 back to false, then restore via UI dialog.
      await (db.update(db.lessons)..where((l) => l.id.equals(1))).write(
        const LessonsCompanion(isCompleted: Value(false)),
      );

      final restoreBtn = find.text('Восстановить из копии');
      await tester.ensureVisible(restoreBtn);
      await tester.tap(restoreBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Восстановить прогресс?'), findsOneWidget);
      await tester.tap(find.text('Восстановить'));
      for (
        var i = 0;
        i < 40 &&
            find.textContaining('Прогресс восстановлен').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.textContaining('Прогресс восстановлен'), findsOneWidget);

      final l1 = await (db.select(
        db.lessons,
      )..where((l) => l.id.equals(1))).getSingle();
      expect(l1.isCompleted, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });
}
