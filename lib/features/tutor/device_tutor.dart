import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

class DeviceTutor {
  static const channel = MethodChannel('chelkhe/device_tutor');
  static const name = 'Qwen3‑0.6B';
  static Future<Map<String, dynamic>> status() async {
    if (!Platform.isAndroid) return {};
    try {
      return await channel.invokeMapMethod<String, dynamic>('status') ?? {};
    } on MissingPluginException {
      return {};
    } on PlatformException {
      return {};
    }
  }

  static Future<String> complete(
    String instruction,
    String question,
    List<({String question, String answer})> history,
  ) async {
    final prompt = [
      instruction,
      if (history.isNotEmpty) ...[
        'Предыдущий вопрос: ${shorten(history.last.question, 180)}',
        'Ответ: ${shorten(history.last.answer, 300)}',
      ],
      question,
    ].join('\n');
    final reply = await channel
        .invokeMethod<String>('ask', {'prompt': prompt})
        .timeout(const Duration(minutes: 3));
    if (reply == null || reply.trim().isEmpty) {
      throw PlatformException(code: 'empty');
    }
    return reply.trim();
  }

  static String shorten(String value, int limit) =>
      String.fromCharCodes(value.runes.take(limit));
}
