import 'dart:convert';
import 'dart:io';

import 'package:chuvash_chelkhe/features/tutor/tutor_client.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/set_brief.dart';
import 'package:chuvash_chelkhe/features/lessons/domain/adaptive_sets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HTTPS or loopback only, saved key sticks to original endpoint', () {
    for (final bad in [
      'http://example.org',
      'http://localhost.example.com',
      'https://u:p@example.org/v1',
      'https://example.org/v1?x=1',
      'file:///tmp/a',
      '',
    ]) {
      expect(() => TutorConfig(bad, 'model', ''), throwsA(isA<TutorError>()));
    }
    final c = TutorConfig('https://example.org/v1/', 'model', 'test-only');
    expect(c.endpoint.path, '/v1/chat/completions');
    expect(c.change(c.base, 'other', '').hasKey, isTrue);
    expect(c.change(c.base, 'other', '', remove: true).hasKey, isFalse);
    expect(c.change('https://another.example.org', 'm', '').hasKey, isFalse);
    expect(c.change('https://example.org/different', 'm', '').hasKey, isFalse);
  });
  test('loopback chat validates response ids, limits history and handles repeated requests', () async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => http.close(force: true));
    final cfg = TutorConfig('http://127.0.0.1:${http.port}/v1', 'demo', '');
    final client = TutorClient();
    addTearDown(client.cancel);
    final brief = SetBrief(PhraseKind.question, 5);
    final ids = brief.candidates.keys.take(3).toList();
    final inputs = <Map>[];
    http.listen((r) async {
      expect(r.uri.path, '/v1/chat/completions');
      expect(r.method, 'POST');
      expect(r.headers.value(HttpHeaders.authorizationHeader), isNull);
      inputs.add(jsonDecode(await utf8.decoder.bind(r).join()) as Map);
      r.response.headers.contentType = ContentType.json;
      r.response.write(
        jsonEncode({
          'choices': [
            {
              'message': {
                'content': inputs.length == 1 ? jsonEncode(ids) : 'Подсказка',
              },
            },
          ],
        }),
      );
      await r.response.close();
    });
    final response = await client.ask(
      cfg,
      'Выбери коды',
      brief.prompt('Поездка'),
    );
    expect(brief.parse(response), ids.map((id) => brief.candidates[id]));
    expect(
      await client.ask(
        cfg,
        'Репетитор',
        'Вопрос',
        history: List.generate(7, (i) => (question: 'q$i', answer: 'a$i')),
      ),
      'Подсказка',
    );
    expect(inputs.last['messages'], hasLength(10));
    expect(inputs.last['messages'][1]['content'], 'q3');
    expect(inputs.last['messages'].last['content'], 'Вопрос');
    expect(inputs.last['stream'], isFalse);
  });
  test(
    'redirects are not followed, errors do not reflect response content',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final cfg = TutorConfig('http://127.0.0.1:${server.port}', 'demo', '');
      var count = 0;
      server.listen((r) async {
        await r.drain<void>();
        r.response.statusCode = [307, 401, 200][count++];
        r.response.headers.set('location', '/other');
        r.response.write('internal error body');
        await r.response.close();
      });
      final client = TutorClient();
      addTearDown(client.cancel);
      for (var i = 1; i <= 3; i++) {
        await expectLater(
          client.ask(cfg, 'test', 'test'),
          throwsA(
            isA<TutorError>().having(
              (e) => e.message,
              'safe error',
              isNot(contains('internal error')),
            ),
          ),
        );
        expect(count, i);
      }
    },
  );
}
