import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart' show PlatformException;

import 'device_tutor.dart';

class TutorError implements Exception {
  const TutorError(this.message);
  final String message;
}

class TutorConfig {
  factory TutorConfig.device() =>
      TutorConfig._(Uri.parse('device:qwen3'), DeviceTutor.name, '');
  bool get onDevice => endpoint.scheme == 'device';
  TutorConfig._(this.endpoint, this.model, this._token);
  final Uri endpoint;
  final String model;
  final String _token;
  bool get hasKey => _token.isNotEmpty;
  String get base =>
      endpoint.toString().replaceFirst(RegExp(r'/chat/completions$'), '');
  factory TutorConfig(String url, String model, String token) {
    final raw = url.trim();
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        raw.contains(RegExp(r'[\s\\]')) ||
        !(uri.scheme == 'https' ||
            uri.scheme == 'http' &&
                const ['localhost', '127.0.0.1'].contains(uri.host))) {
      throw const TutorError(
        'Укажите адрес HTTPS без параметров. HTTP доступен только для localhost и 127.0.0.1.',
      );
    }
    if (model.trim().isEmpty || model.length > 160) {
      throw const TutorError('Укажите идентификатор модели.');
    }
    if (token.trim().isNotEmpty &&
        !RegExp(r'^[!-~]+$').hasMatch(token.trim())) {
      throw const TutorError('Проверьте формат ключа.');
    }
    var path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    if (path.isEmpty) path = '/v1';
    if (!path.endsWith('/chat/completions')) path += '/chat/completions';
    return TutorConfig._(uri.replace(path: path), model.trim(), token.trim());
  }
  TutorConfig change(
    String url,
    String nextModel,
    String key, {
    bool remove = false,
  }) {
    final next = TutorConfig(url, nextModel, key);
    if (!remove && key.trim().isEmpty && next.endpoint == endpoint) {
      return TutorConfig._(endpoint, next.model, _token);
    }
    return next;
  }
}

class TutorStore {
  static const _store = FlutterSecureStorage();
  static const _name = 'cv_tutor_v1';
  static const _mode = 'cv_tutor_mode';
  static Future<TutorConfig?> read() async {
    try {
      final mode = await _store.read(key: _mode);
      if (mode == 'device') return TutorConfig.device();
      final server = await readServer();
      if (server != null) return server;
      if ((await DeviceTutor.status())['ready'] == true) {
        return TutorConfig.device();
      }
      return null;
    } on Object {
      throw const TutorError('Не удалось открыть настройки репетитора.');
    }
  }

  static Future<TutorConfig?> readServer() async {
    try {
      final value = await _store.read(key: _name);
      if (value == null) return null;
      final map = jsonDecode(value) as Map;
      return TutorConfig(
        map['url'] as String,
        map['model'] as String,
        map['key'] as String,
      );
    } on Object {
      throw const TutorError('Не удалось открыть защищённое хранилище.');
    }
  }

  static Future<void> save(TutorConfig c) async {
    if (!c.onDevice) {
      await _store.write(
        key: _name,
        value: jsonEncode({'url': c.base, 'model': c.model, 'key': c._token}),
      );
    }
    await _store.write(key: _mode, value: c.onDevice ? 'device' : 'server');
  }

  static Future<void> clear() async {
    await _store.delete(key: _name);
    await _store.delete(key: _mode);
  }
}

typedef Turn = ({String question, String answer});

class TutorClient {
  HttpClient? _active;
  void cancel() {
    _active?.close(force: true);
    _active = null;
  }

  Future<String> ask(
    TutorConfig config,
    String instruction,
    String question, {
    List<Turn> history = const [],
  }) async {
    if (config.onDevice) {
      try {
        return await DeviceTutor.complete(instruction, question, history);
      } on PlatformException catch (e) {
        throw TutorError(switch (e.code) {
          'missing' => 'Скачайте модель в профиле.',
          'busy' => 'Модель занята. Подождите завершения операции.',
          'length' => 'Сократите запрос для локальной модели.',
          _ => 'Не удалось запустить модель. Освободите память и повторите.',
        });
      } on Object {
        throw const TutorError(
          'Локальная модель не ответила. Запрос не отправлялся в сеть.',
        );
      }
    }
    if (_active != null) throw const TutorError('Дождитесь ответа.');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    _active = client;
    try {
      return await _call(
        client,
        config,
        instruction,
        question,
        history,
      ).timeout(const Duration(seconds: 90));
    } on TutorError {
      rethrow;
    } on TimeoutException {
      throw const TutorError(
        'Ответ не получен за 90 секунд. Попробуйте ещё раз.',
      );
    } on FormatException {
      throw const TutorError(
        'Нет текстового ответа. Проверьте совместимость сервера.',
      );
    } on Object {
      throw const TutorError(
        'Нет соединения. Проверьте адрес, доступность модели и сеть.',
      );
    } finally {
      client.close(force: true);
      if (_active == client) _active = null;
    }
  }

  Future<String> _call(
    HttpClient client,
    TutorConfig c,
    String system,
    String question,
    List<Turn> history,
  ) async {
    final req = await client.postUrl(c.endpoint);
    req.followRedirects = false;
    req.headers.contentType = ContentType.json;
    if (c.hasKey) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${c._token}');
    }
    req.add(
      utf8.encode(
        jsonEncode({
          'model': c.model,
          'stream': false,
          'messages': [
            {'role': 'system', 'content': system},
            for (final t in history.skip(
              history.length > 4 ? history.length - 4 : 0,
            )) ...[
              {'role': 'user', 'content': t.question},
              {'role': 'assistant', 'content': t.answer},
            ],
            {'role': 'user', 'content': question},
          ],
        }),
      ),
    );
    final response = await req.close();
    if (response.statusCode != 200) {
      throw TutorError(switch (response.statusCode) {
        401 ||
        403 => 'Сервер отклонил доступ. Проверьте ключ и права на модель.',
        404 => 'Не найден адрес или модель. Проверьте путь API и имя модели.',
        429 => 'Исчерпан лимит сервера. Повторите позже.',
        400 ||
        413 ||
        422 => 'Сервер не принял запрос. Проверьте модель и размер контекста.',
        _ => 'Ошибка сервера: HTTP ${response.statusCode}.',
      });
    }
    final bytes = <int>[];
    await for (final part in response) {
      if (bytes.length + part.length > 512 * 1024) {
        throw const TutorError('Слишком большой ответ сервера.');
      }
      bytes.addAll(part);
    }
    final data = jsonDecode(utf8.decode(bytes));
    if (data case {
      'choices': [{'message': {'content': final String text}}, ...],
    }) {
      if (text.trim().isNotEmpty && text.length <= 6000) return text.trim();
    }
    throw const FormatException();
  }
}
