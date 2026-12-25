import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;

import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../../../core/database/seed/chuvash_normalizer.dart';
import 'speech_model_manager.dart';

sealed class TtsResult {
  const TtsResult();
}

final class TtsPlayed extends TtsResult {
  const TtsPlayed();
}

final class TtsUnavailable extends TtsResult {
  const TtsUnavailable(this.reason);

  final String reason;
}

final class TtsError extends TtsResult {
  const TtsError(this.message);

  final String message;
}

abstract interface class ChuvashTtsService {
  Future<bool> isAvailable();
  Future<TtsResult> speak(String chuvashText);
  Future<void> stop();
  Future<void> dispose();
}

/// Offline Chuvash TTS using `facebook/mms-tts-chv` (VITS ONNX via `sherpa_onnx`)
/// and `just_audio` for playback.
///
/// Synthesis runs in a background `Isolate` into a unique temp WAV file, and
/// returns [TtsUnavailable] cleanly when model weights are not downloaded.
class SherpaOfflineTtsService implements ChuvashTtsService {
  static const _windows = MethodChannel('chelkhe/documents');
  SherpaOfflineTtsService(this._models);

  final SpeechModelManager _models;
  AudioPlayer? _player;
  String? _lastWavPath;
  int _speakGeneration = 0;

  @override
  Future<bool> isAvailable() => _models.isTtsReady();

  @override
  Future<TtsResult> speak(String chuvashText) async {
    if (!await isAvailable()) {
      return const TtsUnavailable(
        'Озвучка не загружена — скачай mms-tts-chv в Профиле.',
      );
    }
    final normalized = normalizeChuvash(chuvashText).trim();
    if (normalized.isEmpty) return const TtsPlayed();

    final gen = ++_speakGeneration;
    await _player?.stop();

    try {
      final dir = await _models.modelDirectory(SpeechModelId.mmsTtsChv);
      final tempDir = await getTemporaryDirectory();
      final wavPath = p.join(
        tempDir.path,
        'chuvash_tts_${DateTime.now().microsecondsSinceEpoch}.wav',
      );
      final ok = await Isolate.run(
        () => _synthesizeInIsolate(
          text: normalized,
          modelDirPath: dir.path,
          wavPath: wavPath,
        ),
      );
      if (gen != _speakGeneration) {
        _deleteFileQuietly(wavPath);
        return const TtsPlayed();
      }
      if (!ok) {
        _deleteFileQuietly(wavPath);
        return const TtsError('Модель не сгенерировала звук.');
      }

      final previous = _lastWavPath;
      _lastWavPath = wavPath;
      if (previous != null && previous != wavPath) {
        _deleteFileQuietly(previous);
      }

      if (Platform.isWindows) {
        final wav = File(wavPath);
        final stream = await wav.open();
        late final int rate;
        try {
          rate = ByteData.sublistView(await stream.read(44))
              .getUint32(28, Endian.little);
        } finally {
          await stream.close();
        }
        final size = await wav.length();
        if (gen != _speakGeneration) return const TtsPlayed();
        if (rate == 0 ||
            await _windows.invokeMethod<bool>('playSound', {'path': wavPath}) !=
                true) {
          return const TtsError('Не удалось воспроизвести звук.');
        }
        final timer = Stopwatch()..start();
        while (gen == _speakGeneration &&
            timer.elapsedMilliseconds * rate < (size - 44) * 1000) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        timer.stop();
        return const TtsPlayed();
      }
      _player ??= AudioPlayer();
      await _player!.setFilePath(wavPath);
      await _player!.play();
      return const TtsPlayed();
    } catch (e) {
      return TtsError('Ошибка озвучки: $e');
    }
  }

  static void _deleteFileQuietly(String path) {
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    _speakGeneration++;
    if (Platform.isWindows && _lastWavPath != null) {
      await _windows.invokeMethod<void>('stopSound');
    }
    await _player?.stop();
  }

  @override
  Future<void> dispose() async {
    _speakGeneration++;
    if (Platform.isWindows && _lastWavPath != null) {
      await _windows.invokeMethod<void>('stopSound');
    }
    await _player?.dispose();
    _player = null;
    if (_lastWavPath != null) {
      _deleteFileQuietly(_lastWavPath!);
      _lastWavPath = null;
    }
  }
}

bool _synthesizeInIsolate({
  required String text,
  required String modelDirPath,
  required String wavPath,
}) {
  sherpa.initBindings();
  final tts = sherpa.OfflineTts(
    sherpa.OfflineTtsConfig(
      model: sherpa.OfflineTtsModelConfig(
        vits: sherpa.OfflineTtsVitsModelConfig(
          model: p.join(modelDirPath, 'model.onnx'),
          tokens: p.join(modelDirPath, 'tokens.txt'),
        ),
        numThreads: 2,
        debug: false,
      ),
    ),
  );
  try {
    final audio = tts.generate(text: text, sid: 0, speed: 1.0);
    if (audio.samples.isEmpty) return false;
    return sherpa.writeWave(
      filename: wavPath,
      samples: audio.samples,
      sampleRate: audio.sampleRate,
    );
  } finally {
    tts.free();
  }
}
