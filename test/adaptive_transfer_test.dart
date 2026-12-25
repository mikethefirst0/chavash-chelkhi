import 'dart:math';

import 'package:chuvash_chelkhe/core/backup/qr_frames.dart';
import 'package:chuvash_chelkhe/core/providers.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/adaptive_sets.dart';
import 'package:chuvash_chelkhe/features/lessons/presentation/personal_trainer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_db.dart';

void main() {
  test('QR rejects other transfers, missing and corrupt frames', () async {
    final rng = Random(1);
    final frames = progressFrames(List.generate(4000, (_) => rng.nextInt(256)));
    final collector = ProgressCollector();
    expect(collector.add('not a QR backup'), isFalse);
    expect(collector.add(frames.first), isTrue);
    expect(collector.add(progressFrames([1, 2]).first), isFalse);
    await expectLater(collector.unpack(), throwsFormatException);
    final broken = ProgressCollector();
    for (final f in frames) {
      broken.add(f.replaceFirst(RegExp(':([a-f0-9]{64}):'), ':${'a' * 64}:'));
    }
    await expectLater(broken.unpack(), throwsFormatException);
  });
  test(
    'local learner prioritizes hard items and respects type and keywords',
    () {
      final a = phraseBank.values.first;
      final b = phraseBank.values.last;
      final h = {a.key: true, b.key: false};
      final net = RecallNet()..fit(h);
      expect(net.difficulty(a), greaterThan(net.difficulty(b)));
      final set = makeSet(h, kind: PhraseKind.any, size: 10, random: Random(1));
      expect(set.first.key, a.key);
      for (final kind in PhraseKind.values) {
        final items = makeSet({}, kind: kind, size: 10);
        expect(items, isNotEmpty);
        expect(items.map((p) => p.key).toSet(), hasLength(items.length));
        if (kind != PhraseKind.any) {
          expect(items.every((p) => p.kind == kind), isTrue);
        }
      }
      final books = makeSet(
        {},
        kind: PhraseKind.statement,
        size: 10,
        query: 'книг',
      );
      expect(books, isNotEmpty);
      expect(
        books.every((p) => p.key.contains('книг') && !p.key.contains('?')),
        isTrue,
      );
    },
  );
  testWidgets('personal set saves and records recall locally', (tester) async {
    final db = await openSeededTestDb();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: PersonalTrainer()),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final f = find.text(label);
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap('Собрать тренировку');
    await tap('Сохранить набор');
    await tester.enterText(find.byType(TextField), 'Тема');
    await tap('Сохранить');
    expect(await db.getMeta('trainer.sets.v1'), contains('Тема'));
    await tap('Показать перевод');
    await tap('Трудно');
    expect(await db.getMeta('trainer.ratings.v1'), contains('true'));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
