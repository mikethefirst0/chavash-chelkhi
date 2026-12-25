import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'sha256_util.dart';

enum SpeechModelId { whisperSmall, whisperTurbo, sileroVad, mmsTtsChv }

class DownloadCancelToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

class SpeechModelSpec {
  const SpeechModelSpec({
    required this.id,
    required this.folderName,
    required this.displayName,
    required this.description,
    required this.approxSizeMb,
    required this.files,
    this.minFileBytes = const {},
    this.expectedSha256 = const {},
  });

  final SpeechModelId id;
  final String folderName;
  final String displayName;
  final String description;
  final int approxSizeMb;

  /// Map of relative filename -> download URL.
  final Map<String, String> files;

  /// Minimum expected byte size per file to reject empty/HTML error payloads.
  final Map<String, int> minFileBytes;

  /// Optional pinned lowercase SHA-256 hex digests per file.
  final Map<String, String> expectedSha256;
}

enum SpeechModelState { notDownloaded, downloading, ready, error }

class SpeechModelStatus {
  const SpeechModelStatus({
    required this.id,
    required this.state,
    this.progress = 0.0,
    this.errorMessage,
  });

  final SpeechModelId id;
  final SpeechModelState state;
  final double progress;
  final String? errorMessage;

  bool get isReady => state == SpeechModelState.ready;
}

const Map<SpeechModelId, SpeechModelSpec> kSpeechModelSpecs = {
  SpeechModelId.whisperSmall: SpeechModelSpec(
    id: SpeechModelId.whisperSmall,
    folderName: 'whisper-chuvash-small',
    displayName: 'Whisper Chuvash Small',
    description: 'Быстрая офлайн-диктовка (CER ~5.35%, language="russian")',
    approxSizeMb: 250,
    files: {
      'encoder.onnx': 'https://huggingface.co/SpeechCollector/whisper-chuvash-small/resolve/main/onnx/encoder.int8.onnx',
      'decoder.onnx': 'https://huggingface.co/SpeechCollector/whisper-chuvash-small/resolve/main/onnx/decoder.int8.onnx',
      'tokens.txt': 'https://huggingface.co/SpeechCollector/whisper-chuvash-small/resolve/main/onnx/tokens.txt',
    },
    minFileBytes: {
      'encoder.onnx': 1024 * 1024,
      'decoder.onnx': 1024 * 1024,
      'tokens.txt': 64,
    },
  ),
  SpeechModelId.whisperTurbo: SpeechModelSpec(
    id: SpeechModelId.whisperTurbo,
    folderName: 'whisper-chuvash-turbo',
    displayName: 'Whisper Chuvash Turbo',
    description: 'Точная офлайн-диктовка (CER ~3.63%, больше ОЗУ)',
    approxSizeMb: 800,
    files: {
      'encoder.onnx': 'https://huggingface.co/SpeechCollector/whisper-chuvash-turbo/resolve/main/onnx/encoder.int8.onnx',
      'decoder.onnx': 'https://huggingface.co/SpeechCollector/whisper-chuvash-turbo/resolve/main/onnx/decoder.int8.onnx',
      'tokens.txt': 'https://huggingface.co/SpeechCollector/whisper-chuvash-turbo/resolve/main/onnx/tokens.txt',
    },
    minFileBytes: {
      'encoder.onnx': 1024 * 1024,
      'decoder.onnx': 1024 * 1024,
      'tokens.txt': 64,
    },
  ),
  SpeechModelId.sileroVad: SpeechModelSpec(
    id: SpeechModelId.sileroVad,
    folderName: 'silero-vad',
    displayName: 'Silero VAD',
    description: 'Детектор речи для отсечения тишины перед STT',
    approxSizeMb: 2,
    files: {
      'silero_vad.onnx': 'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx',
    },
    minFileBytes: {'silero_vad.onnx': 100 * 1024},
  ),
  SpeechModelId.mmsTtsChv: SpeechModelSpec(
    id: SpeechModelId.mmsTtsChv,
    folderName: 'mms-tts-chv',
    displayName: 'MMS TTS Chuvash',
    description: 'Офлайн-озвучка чувашских фраз (VITS ONNX)',
    approxSizeMb: 45,
    files: {
      'model.onnx': 'https://huggingface.co/facebook/mms-tts-chv/resolve/main/onnx/model.onnx',
      'tokens.txt': 'https://huggingface.co/facebook/mms-tts-chv/resolve/main/onnx/tokens.txt',
    },
    minFileBytes: {'model.onnx': 1024 * 1024, 'tokens.txt': 32},
  ),
};

/// Manages on-demand download, verification, and deletion of ONNX speech models.
class SpeechModelManager {
  SpeechModelManager({
    Future<Directory> Function()? baseDirProvider,
    HttpClient Function()? httpClientFactory,
    Map<SpeechModelId, SpeechModelSpec>? specs,
    this._isUnmeteredNetwork,
    this._loadPersistedSttModel,
    this._savePersistedSttModel,
    this.selectedSttModel = SpeechModelId.whisperSmall,
  }) : _baseDirProvider = baseDirProvider ?? _defaultBaseDir,
       _httpClientFactory = httpClientFactory ?? HttpClient.new,
       _specs = specs ?? kSpeechModelSpecs;

  final Future<Directory> Function() _baseDirProvider;
  final HttpClient Function() _httpClientFactory;
  final Map<SpeechModelId, SpeechModelSpec> _specs;
  final Future<bool> Function()? _isUnmeteredNetwork;
  final Future<String?> Function()? _loadPersistedSttModel;
  final Future<void> Function(String)? _savePersistedSttModel;

  SpeechModelId selectedSttModel;

  static Future<Directory> _defaultBaseDir() async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'speech_models'));
  }

  Future<SpeechModelId> initPersistedSelection() async {
    final saved = await _loadPersistedSttModel?.call();
    if (saved == SpeechModelId.whisperTurbo.name) {
      selectedSttModel = SpeechModelId.whisperTurbo;
    } else if (saved == SpeechModelId.whisperSmall.name) {
      selectedSttModel = SpeechModelId.whisperSmall;
    }
    return selectedSttModel;
  }

  void selectSttModel(SpeechModelId id) {
    if (id != SpeechModelId.whisperSmall && id != SpeechModelId.whisperTurbo) {
      throw ArgumentError.value(id, 'id', 'Must be a Whisper STT model');
    }
    selectedSttModel = id;
    _savePersistedSttModel?.call(id.name);
  }

  Future<Directory> modelDirectory(SpeechModelId id) async {
    final base = await _baseDirProvider();
    return Directory(p.join(base.path, _specs[id]!.folderName));
  }

  Future<SpeechModelStatus> checkStatus(SpeechModelId id) async {
    final spec = _specs[id]!;
    final dir = await modelDirectory(id);
    if (!dir.existsSync()) {
      return SpeechModelStatus(id: id, state: SpeechModelState.notDownloaded);
    }
    for (final name in spec.files.keys) {
      final f = File(p.join(dir.path, name));
      final minBytes = spec.minFileBytes[name] ?? 1;
      if (!f.existsSync() || f.lengthSync() < minBytes) {
        return SpeechModelStatus(id: id, state: SpeechModelState.notDownloaded);
      }
    }
    return SpeechModelStatus(
      id: id,
      state: SpeechModelState.ready,
      progress: 1.0,
    );
  }

  Future<bool> isSttReady() async {
    final stt = await checkStatus(selectedSttModel);
    final vad = await checkStatus(SpeechModelId.sileroVad);
    return stt.isReady && vad.isReady;
  }

  Future<bool> isTtsReady() async =>
      (await checkStatus(SpeechModelId.mmsTtsChv)).isReady;

  /// Downloads all files for [id] atomically via `.part` files (with optional
  /// HTTP `Range` resume).
  ///
  /// Verifies minimum file sizes and optional pinned SHA-256 digests before
  /// renaming. Never throws on network errors; returns [SpeechModelState.error].
  Future<SpeechModelStatus> downloadModel(
    SpeechModelId id, {
    void Function(double progress)? onProgress,
    Duration timeout = const Duration(seconds: 15),
    bool allowCellular = false,
    bool enableResume = true,
    DownloadCancelToken? cancelToken,
  }) async {
    final spec = _specs[id]!;
    if (!allowCellular &&
        _isUnmeteredNetwork != null &&
        !(await _isUnmeteredNetwork())) {
      return SpeechModelStatus(
        id: id,
        state: SpeechModelState.error,
        errorMessage: 'Загрузка моделей рекомендуется по Wi-Fi.',
      );
    }

    final dir = await modelDirectory(id);
    final client = _httpClientFactory()..connectionTimeout = timeout;

    try {
      await dir.create(recursive: true);
      final entries = spec.files.entries.toList();
      for (var i = 0; i < entries.length; i++) {
        if (cancelToken?.isCancelled ?? false) {
          throw const HttpException('Загрузка отменена');
        }
        final entry = entries[i];
        final target = File(p.join(dir.path, entry.key));
        final part = File('${target.path}.part');
        final legacyTmp = File('${target.path}.tmp');
        if (legacyTmp.existsSync()) legacyTmp.deleteSync();
        if (!enableResume && part.existsSync()) {
          part.deleteSync();
        }

        await _downloadSingleFileWithResume(
          client: client,
          uri: Uri.parse(entry.value),
          part: part,
          timeout: timeout,
          enableResume: enableResume,
          cancelToken: cancelToken,
          onFileProgress: (fileFrac) {
            onProgress?.call((i + fileFrac) / entries.length);
          },
        );

        final minBytes = spec.minFileBytes[entry.key] ?? 1;
        final actualSize = part.lengthSync();
        if (actualSize < minBytes) {
          part.deleteSync();
          throw FormatException(
            'Файл ${entry.key} повреждён или неполный ($actualSize байт)',
          );
        }
        final expectedHash = spec.expectedSha256[entry.key]?.toLowerCase();
        if (expectedHash != null && expectedHash.isNotEmpty) {
          final actualHash = await sha256FileHex(part);
          if (actualHash != expectedHash) {
            part.deleteSync();
            throw FormatException('Несовпадение SHA-256 для ${entry.key}');
          }
        }

        if (target.existsSync()) target.deleteSync();
        await part.rename(target.path);
        onProgress?.call((i + 1) / entries.length);
      }

      return SpeechModelStatus(
        id: id,
        state: SpeechModelState.ready,
        progress: 1.0,
      );
    } catch (e) {
      // Clean up legacy .tmp files; keep non-empty .part files when resume is
      // enabled and the failure was not a FormatException (integrity/header).
      if (dir.existsSync()) {
        for (final entity in dir.listSync()) {
          if (entity is! File) continue;
          if (entity.path.endsWith('.tmp')) {
            try {
              entity.deleteSync();
            } catch (_) {}
          } else if (entity.path.endsWith('.part') &&
              (!enableResume || e is FormatException)) {
            try {
              entity.deleteSync();
            } catch (_) {}
          }
        }
      }
      return SpeechModelStatus(
        id: id,
        state: SpeechModelState.error,
        errorMessage: 'Не удалось скачать модель: $e',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _downloadSingleFileWithResume({
    required HttpClient client,
    required Uri uri,
    required File part,
    required Duration timeout,
    required bool enableResume,
    required DownloadCancelToken? cancelToken,
    required void Function(double fileFraction) onFileProgress,
  }) async {
    var allowRange = enableResume && part.existsSync() && part.lengthSync() > 0;
    for (var attempt = 0; attempt < 2; attempt++) {
      final existingBytes = allowRange && part.existsSync()
          ? part.lengthSync()
          : 0;
      final request = await client.getUrl(uri).timeout(timeout);
      if (existingBytes > 0) {
        request.headers.set(HttpHeaders.rangeHeader, 'bytes=$existingBytes-');
      }
      final response = await request.close().timeout(timeout);

      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
          existingBytes > 0 &&
          attempt == 0) {
        await response.drain<void>();
        if (part.existsSync()) part.deleteSync();
        allowRange = false;
        continue;
      }

      final isPartial = response.statusCode == HttpStatus.partialContent;
      final isOk = response.statusCode == HttpStatus.ok;
      if (!isPartial && !isOk) {
        await response.drain<void>();
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }

      var baseBytes = 0;
      var totalBytes = response.contentLength;
      FileMode mode = FileMode.write;
      if (isPartial) {
        if (existingBytes <= 0) {
          await response.drain<void>();
          throw const FormatException('Неожиданный ответ 206 без Range');
        }
        final contentRange = response.headers.value(
          HttpHeaders.contentRangeHeader,
        );
        if (contentRange == null ||
            !contentRange.toLowerCase().startsWith('bytes $existingBytes-')) {
          await response.drain<void>();
          if (part.existsSync()) part.deleteSync();
          throw FormatException('Некорректный Content-Range: $contentRange');
        }
        baseBytes = existingBytes;
        mode = FileMode.append;
        final slashIdx = contentRange.indexOf('/');
        if (slashIdx != -1) {
          final parsedTotal = int.tryParse(
            contentRange.substring(slashIdx + 1).trim(),
          );
          if (parsedTotal != null && parsedTotal > 0) {
            totalBytes = parsedTotal;
          }
        }
        if (totalBytes <= 0 && response.contentLength > 0) {
          totalBytes = existingBytes + response.contentLength;
        }
      }

      final sink = part.openWrite(mode: mode);
      var received = baseBytes;
      try {
        await for (final chunk in response.timeout(timeout)) {
          if (cancelToken?.isCancelled ?? false) {
            throw const HttpException('Загрузка отменена');
          }
          sink.add(chunk);
          received += chunk.length;
          if (totalBytes > 0) {
            onFileProgress((received / totalBytes).clamp(0.0, 1.0));
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
      return;
    }
  }

  Future<void> deleteModel(SpeechModelId id) async {
    final dir = await modelDirectory(id);
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }
}
