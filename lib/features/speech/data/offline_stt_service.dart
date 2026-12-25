import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../../../core/database/seed/chuvash_normalizer.dart';
import 'speech_model_manager.dart';

sealed class SttResult {
  const SttResult();
}

final class SttSuccess extends SttResult {
  const SttSuccess(this.transcript);

  final String transcript;
}

final class SttUnavailable extends SttResult {
  const SttUnavailable(this.reason);

  final String reason;
}

final class SttError extends SttResult {
  const SttError(this.message);

  final String message;
}

abstract interface class ChuvashSttService {
  Future<bool> isAvailable();
  Future<SttResult> startListening();
  Future<SttResult> stopAndTranscribe();
  Future<void> cancelListening();
  Future<void> dispose();
}

/// Offline Chuvash STT powered by `sherpa_onnx` Whisper (`language: 'russian'`)
/// + Silero VAD + `record` 16kHz PCM stream.
///
/// Falls back cleanly to [SttUnavailable] when model files or mic permission
/// are absent. Heavy native FFI decoding runs in a background `Isolate`.
class SherpaOfflineSttService implements ChuvashSttService {
  SherpaOfflineSttService(this._models);

  /// 30 seconds at 16 kHz mono (~1.9 MB Float32).
  static const int maxPcmSamples = 16000 * 30;

  final SpeechModelManager _models;

  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _audioSub;
  final List<double> _pcmBuffer = [];
  bool _listening = false;

  @override
  Future<bool> isAvailable() => _models.isSttReady();

  @override
  Future<SttResult> startListening() async {
    if (_listening) return const SttSuccess('');
    if (!await isAvailable()) {
      return const SttUnavailable(
        'Офлайн-диктовка не загружена — продолжай текстом или скачай модель в Профиле.',
      );
    }

    try {
      _recorder ??= AudioRecorder();
      if (!await _recorder!.hasPermission()) {
        return const SttUnavailable(
          'Нет доступа к микрофону — введи ответ текстом.',
        );
      }

      _pcmBuffer.clear();
      final stream = await _recorder!.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      _listening = true;
      _audioSub = stream.listen((bytes) {
        if (!_listening || _pcmBuffer.length >= maxPcmSamples) return;
        final samples = _pcm16ToFloat32(bytes);
        final remaining = maxPcmSamples - _pcmBuffer.length;
        if (samples.length <= remaining) {
          _pcmBuffer.addAll(samples);
        } else {
          _pcmBuffer.addAll(samples.sublist(0, remaining));
        }
      });
      return const SttSuccess('');
    } catch (e) {
      _listening = false;
      return SttError('Не удалось запустить диктовку: $e');
    }
  }

  @override
  Future<SttResult> stopAndTranscribe() async {
    if (!_listening) {
      return const SttUnavailable('Диктовка не активна.');
    }
    try {
      _listening = false;
      await _audioSub?.cancel();
      _audioSub = null;
      await _recorder?.stop();

      if (_pcmBuffer.isEmpty) {
        return const SttSuccess('');
      }

      final samples = Float32List.fromList(_pcmBuffer);
      _pcmBuffer.clear();

      final sttDir = await _models.modelDirectory(_models.selectedSttModel);
      final vadDir = await _models.modelDirectory(SpeechModelId.sileroVad);
      final raw = await Isolate.run(
        () => _decodeInIsolate(
          samples: samples,
          sttDirPath: sttDir.path,
          vadDirPath: vadDir.path,
        ),
      );
      return SttSuccess(normalizeChuvash(raw.trim()));
    } catch (e) {
      _pcmBuffer.clear();
      return SttError('Ошибка распознавания: $e');
    }
  }

  @override
  Future<void> cancelListening() async {
    _listening = false;
    await _audioSub?.cancel();
    _audioSub = null;
    try {
      await _recorder?.stop();
    } catch (_) {}
    _pcmBuffer.clear();
  }

  static Float32List _pcm16ToFloat32(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    final count = bytes.lengthInBytes ~/ 2;
    final out = Float32List(count);
    for (var i = 0; i < count; i++) {
      out[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return out;
  }

  @override
  Future<void> dispose() async {
    await cancelListening();
    await _recorder?.dispose();
    _recorder = null;
  }
}

String _decodeInIsolate({
  required Float32List samples,
  required String sttDirPath,
  required String vadDirPath,
}) {
  sherpa.initBindings();
  final vad = sherpa.VoiceActivityDetector(
    config: sherpa.VadModelConfig(
      sileroVad: sherpa.SileroVadModelConfig(
        model: p.join(vadDirPath, 'silero_vad.onnx'),
        threshold: 0.5,
        minSilenceDuration: 0.5,
        minSpeechDuration: 0.25,
        windowSize: 512,
      ),
      sampleRate: 16000,
      numThreads: 1,
    ),
    bufferSizeInSeconds: 30,
  );

  final recognizer = sherpa.OfflineRecognizer(
    sherpa.OfflineRecognizerConfig(
      model: sherpa.OfflineModelConfig(
        whisper: sherpa.OfflineWhisperModelConfig(
          encoder: p.join(sttDirPath, 'encoder.onnx'),
          decoder: p.join(sttDirPath, 'decoder.onnx'),
          // Base Whisper tokenizer has no `chv` token; `russian` keeps Cyrillic decoding.
          language: 'russian',
          task: 'transcribe',
        ),
        tokens: p.join(sttDirPath, 'tokens.txt'),
        numThreads: 2,
        debug: false,
      ),
    ),
  );

  try {
    final speech = <double>[];
    const windowSize = 512;
    for (var offset = 0; offset < samples.length; offset += windowSize) {
      final end = (offset + windowSize).clamp(0, samples.length);
      vad.acceptWaveform(samples.sublist(offset, end));
      while (!vad.isEmpty()) {
        speech.addAll(vad.front().samples);
        vad.pop();
      }
    }
    vad.flush();
    while (!vad.isEmpty()) {
      speech.addAll(vad.front().samples);
      vad.pop();
    }

    final targetSamples = speech.isNotEmpty
        ? Float32List.fromList(speech)
        : samples;
    final stream = recognizer.createStream();
    try {
      stream.acceptWaveform(samples: targetSamples, sampleRate: 16000);
      recognizer.decode(stream);
      return recognizer.getResult(stream).text;
    } finally {
      stream.free();
    }
  } finally {
    recognizer.free();
    vad.free();
  }
}
