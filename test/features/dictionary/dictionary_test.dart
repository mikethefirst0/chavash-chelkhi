import 'dart:convert';
import 'dart:io';

import 'package:chuvash_chelkhe/app/theme/chuvash_tokens.dart';
import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:chuvash_chelkhe/core/database/seed/chuv_md_parser.dart';
import 'package:chuvash_chelkhe/core/database/seed/chuvash_normalizer.dart';
import 'package:chuvash_chelkhe/core/database/seed/dictionary_extractor.dart';
import 'package:chuvash_chelkhe/core/database/seed/seed_sync.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/dictionary/data/dictionary_repository.dart';
import 'package:chuvash_chelkhe/features/dictionary/presentation/dictionary_screen.dart';
import 'package:chuvash_chelkhe/features/lessons/data/lesson_repository.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/lesson_screen.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  group('extractChuvashDictionary (Chuv.md)', () {
    test(
      'extracts >= 80 verified Chuvash-Russian entries with canonical Cyrillic',
      () {
        final md = File('docs/Chuv.md').readAsStringSync(encoding: utf8);
        final course = parseChuvMd(md);
        final entries = extractChuvashDictionary(md, course);

        expect(entries.length, greaterThanOrEqualTo(80));
        for (final e in entries) {
          expect(e.lemmaCv.trim(), isNotEmpty);
          expect(e.translationRu.trim(), isNotEmpty);
          expect(hasForbiddenChuvashLookalikes(e.lemmaCv), isFalse);
          expect(hasForbiddenChuvashLookalikes(e.translationRu), isFalse);
          if (e.exampleCv != null) {
            expect(hasForbiddenChuvashLookalikes(e.exampleCv!), isFalse);
          }
        }
        final book = entries.firstWhere((e) => e.lemmaCv == 'кӗнеке');
        expect(book.translationRu, contains('книга'));
      },
    );
  });

  group('SQLite WAL FTS5 Dictionary & v3->v4 sync', () {
    late Directory tempDir;
    late File seedCopy;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dict_wal_test_');
      seedCopy = File(p.join(tempDir.path, 'seed_wal.sqlite'));
      File('assets/db/chuvash_seed.sqlite').copySync(seedCopy.path);
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test('searches Chuvash, Latin lookalikes, Russian, prefixes, and rejects unsafe FTS5 syntax', () async {
      final db = AppDatabase(
        NativeDatabase(
          seedCopy,
          setup: (raw) {
            raw.execute('PRAGMA journal_mode = WAL;');
            raw.execute('PRAGMA foreign_keys = ON;');
          },
        ),
      );
      addTearDown(db.close);
      final repo = DictionaryRepository(db);

      expect(await repo.count(), greaterThanOrEqualTo(2500));
      final notes = await db.select(db.dictionaryEntries).get();
      expect(
        notes.any(
          (r) => r.partOfSpeech?.contains('Перевод с английского') ?? false,
        ),
        isFalse,
      );
      final topics = await db.select(db.lessonPlfs).get();
      expect(
        topics.where((r) => RegExp(r'^\d+[.)]\s').hasMatch(r.situationRu)),
        isEmpty,
      );
      expect(topics.first.situationRu, 'Как спросить и назвать предмет');
      final inflected = (await repo.search('кӗнекесене')).first;
      expect(inflected.lemmaCv, 'кӗнеке');
      expect(notes.any((e) => e.lemmaCv.endsWith('-и')), isFalse);
      expect((await repo.search('Кӗнеке-и?')).first.lemmaCv, 'кӗнеке');
      expect((await repo.search('вулатӑн-и')).first.lemmaCv, 'вула');
      await repo.bookmark('кӗнеке-и', true);
      await repo.bookmark('кӗнекесене', true);
      expect((await repo.saved()).single.lemmaCv, 'кӗнеке');
      await repo.bookmark('кӗнеке', false);
      expect(inflected.translationRu, contains('книга'));
      final extra = (await repo.search('петух')).first;
      expect(extra.lemmaCv, 'автан');
      await repo.bookmark(extra.lemmaCv, true);
      expect((await repo.saved()).single.lemmaCv, extra.lemmaCv);
      await repo.bookmark(extra.lemmaCv, false);
      expect(await repo.saved(), isEmpty);

      // Canonical Chuvash
      final exact = await repo.search('кӗнеке');
      expect(exact.any((h) => h.translationRu.contains('книга')), isTrue);

      // Latin lookalike normalization
      final lookalike = await repo.search('кĕнеке');
      expect(lookalike.any((h) => h.lemmaCv == 'кӗнеке'), isTrue);

      // Russian query
      final ru = await repo.search('книга');
      expect(ru.any((h) => h.lemmaCv == 'кӗнеке'), isTrue);

      // Prefix query
      final prefix = await repo.search('кӗне');
      expect(prefix.any((h) => h.lemmaCv == 'кӗнеке'), isTrue);

      // Negative: empty, punctuation, FTS5 syntax-breaking inputs never throw
      for (final bad in [
        '',
        '   ',
        '...',
        '""',
        'OR NOT (*)',
        '---',
        "'drop table",
        'абракадабранесуществующееслово',
      ]) {
        expect(await repo.search(bad), isEmpty);
        expect(await repo.lookupWord(bad), isEmpty);
      }
    });

    test('syncSeedIntoDatabase upgrades v3 DB (0 dict rows) to v4 while preserving user progress', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final seedDb = AppDatabase(NativeDatabase(seedCopy));
      addTearDown(seedDb.close);

      final targetFile = File(p.join(tempDir.path, 'target_v3.sqlite'));
      File('assets/db/chuvash_seed.sqlite').copySync(targetFile.path);
      final target = AppDatabase(NativeDatabase(targetFile));
      addTearDown(target.close);

      // Simulate a v3 database before dictionary seeding.
      await target.delete(target.dictionaryEntries).go();
      await target.customStatement('DELETE FROM dictionary_fts');
      await target.setMeta(kSeedContentVersionKey, '3');
      await target.setMeta('vocab:кӗнеке-и', '1');
      await target.setMeta('vocab:кӗнеке', '1');
      await LessonRepository(target).markCompleted(1);

      expect(await needsSeedSync(target), isTrue);
      await syncSeedIntoDatabase(target, seedDb);
      expect(
        (await DictionaryRepository(target).saved()).single.lemmaCv,
        'кӗнеке',
      );
      expect(await target.getMeta('vocab:кӗнеке-и'), null);
      expect(await needsSeedSync(target), isFalse);
      expect(
        await target.getMeta(kSeedContentVersionKey),
        kBundledSeedContentVersion,
      );
      expect(
        await target.dictionaryEntries.count().getSingle(),
        greaterThanOrEqualTo(80),
      );

      final l1 = await (target.select(
        target.lessons,
      )..where((l) => l.id.equals(1))).getSingle();
      expect(l1.isCompleted, isTrue);

      final hits = await target.searchDictionaryFts('кӗнеке');
      expect(hits, isNotEmpty);
    });
  });

  group('Dictionary UI & Lesson lookup sheet', () {
    testWidgets(
      'DictionaryScreen searches FTS5 and shows warm empty state on no match',
      (tester) async {
        final tempDir = Directory.systemTemp.createTempSync('dict_ui_');
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'ui.sqlite'));
        File('assets/db/chuvash_seed.sqlite').copySync(dbFile.path);
        final db = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildChuvashTheme(null, Brightness.light),
              home: const DictionaryScreen(),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'кӗнеке');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('книга'), findsWidgets);

        await tester.enterText(find.byType(TextField), 'абракадабра');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('В словаре курса пока нет совпадений'),
          findsOneWidget,
        );
      },
    );

    testWidgets('LessonScreen AppBar dictionary button opens lookup sheet', (
      tester,
    ) async {
      final tempDir = Directory.systemTemp.createTempSync('dict_sheet_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'sheet.sqlite'));
      File('assets/db/chuvash_seed.sqlite').copySync(dbFile.path);
      final db = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const LessonScreen(lessonId: 1),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Словарь'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Поиск по-чувашски или по-русски'), findsOneWidget);
    });
    testWidgets('A tap on a key opens the selected word, not the whole line', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: buildChuvashTheme(null, Brightness.light),
            home: const Scaffold(body: LookupWords('Ку кӗнеке.')),
          ),
        ),
      );
      await tester.tapAt(
        tester.getTopLeft(find.byType(LookupWords)) + const Offset(5, 24),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Ку',
      );
    });
  });
}
