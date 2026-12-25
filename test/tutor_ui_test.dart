import 'package:chuvash_chelkhe/features/tutor/tutor_client.dart';
import 'package:chuvash_chelkhe/features/tutor/tutor_chat.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/adaptive_sets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets('offline check without model and clear attempt', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final p = phraseBank.values.first;
    await tester.pumpWidget(MaterialApp(home: TutorChat(phrase: p)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), p.pair.cv);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить на устройстве'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Совпадает с ключом'), findsOneWidget);
    expect(find.text('Подключить модель'), findsOneWidget);
    await tester.tap(find.text('Попробовать ещё раз'));
    await tester.pumpAndSettle();
    expect(find.text('Ключ курса'), findsNothing);
  });
  testWidgets('settings round trip and direct access to tutor follow-ups', (
    tester,
  ) async {
    await TutorStore.save(
      TutorConfig('http://127.0.0.1:11434/v1', 'demo', 'test-only'),
    );
    expect((await TutorStore.read())!.hasKey, isTrue);
    await tester.pumpWidget(
      MaterialApp(home: TutorChat(phrase: phraseBank.values.first)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сразу открыть разбор'));
    await tester.pumpAndSettle();
    expect(find.text('Как запомнить?'), findsOneWidget);
    expect(find.text('Объяснить ответ'), findsOneWidget);
    expect(find.textContaining('test-only'), findsNothing);
    await TutorStore.clear();
    expect(await TutorStore.read(), isNull);
  });
}
