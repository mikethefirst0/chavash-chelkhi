import 'package:chuvash_chelkhe/features/tutor/tutor_client.dart';
import 'package:chuvash_chelkhe/features/tutor/device_tutor.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/adaptive_sets.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/set_brief.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  tearDown(() => messenger.setMockMethodCallHandler(DeviceTutor.channel, null));
  test(
    'device choice survives restart and does not destroy server settings',
    () async {
      final server = TutorConfig('https://example.org/v1', 'test', '');
      await TutorStore.save(server);
      await TutorStore.save(TutorConfig.device());
      expect((await TutorStore.read())!.onDevice, isTrue);
      expect((await TutorStore.readServer())!.endpoint, server.endpoint);
      await TutorStore.save(server);
      expect((await TutorStore.read())!.onDevice, isFalse);
    },
  );
  test(
    'device calls use only the channel, recent context and no remote fallback',
    () async {
      String? prompt;
      var calls = 0;
      messenger.setMockMethodCallHandler(DeviceTutor.channel, (call) async {
        calls++;
        expect(call.method, 'ask');
        prompt = call.arguments['prompt'] as String;
        if (calls == 2) throw PlatformException(code: 'missing');
        return 'Краткое объяснение';
      });
      final client = TutorClient();
      addTearDown(client.cancel);
      final result = await client.ask(
        TutorConfig.device(),
        'Задача',
        'Уточнение',
        history: [
          (question: 'первый', answer: 'ответ'),
          (question: 'последний', answer: 'подсказка'),
        ],
      );
      expect(result, 'Краткое объяснение');
      expect(prompt, contains('последний'));
      expect(prompt, isNot(contains('первый')));
      await expectLater(
        client.ask(TutorConfig.device(), 'вопрос', 'данные'),
        throwsA(
          isA<TutorError>().having(
            (e) => e.message,
            'local failure',
            contains('Скачайте'),
          ),
        ),
      );
      expect(calls, 2);
    },
  );
  test('compact local selection rejects out-of-bank indices', () {
    final brief = SetBrief(PhraseKind.question, 5);
    final b = brief.compact('библиотека');
    expect(b.choices.length, lessThanOrEqualTo(36));
    expect(b.choices.every((p) => p.kind == PhraseKind.question), isTrue);
    expect(brief.parseCompact('[2,1,2]', b.choices), [
      b.choices[1],
      b.choices[0],
    ]);
    for (final x in ['[0]', '[1,999]', '[]', 'текст']) {
      expect(() => brief.parseCompact(x, b.choices), throwsFormatException);
    }
  });
}
