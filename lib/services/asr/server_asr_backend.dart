/// 独服云端 Whisper 打分后端。
///
/// 组合 Native 录音 + 自建网关同步接口：录音本身由平台桥接完成，转写与打分
/// 由控制器直接调 `/api/v1/evaluate-listen-repeat` / `evaluate-review-basic`
/// （带音频的那一次请求已完成转写），本后端只转发平台事件，不再额外转写一遍。
library;

import 'dart:async';

import '../../models/speech_practice_models.dart';
import '../app_logger.dart';
import '../speech_practice_platform.dart';

class ServerAsrBackend implements SpeechPracticeBackend {
  final SpeechPracticePlatform _platform;

  StreamController<SpeechPracticeEvent>? _mergedController;
  StreamSubscription<SpeechPracticeEvent>? _platformSubscription;

  ServerAsrBackend({required this._platform});

  @override
  bool get isSupported => _platform.isSupported;

  @override
  Future<SpeechPracticePermissionState> getPermissionStatus() =>
      _platform.getPermissionStatus();

  @override
  Future<SpeechPracticePermissionState> requestPermissions({
    bool onlyMic = false,
  }) => _platform.requestPermissions(onlyMic: onlyMic);

  @override
  bool get supportsOnDeviceRecognition => false;

  @override
  Future<void> setRecognitionEnabled(bool enabled) =>
      _platform.setRecognitionEnabled(enabled);

  @override
  Future<int> getDeviceRamBytes() => _platform.getDeviceRamBytes();

  @override
  Stream<SpeechPracticeEvent> get events {
    final existing = _mergedController;
    if (existing != null && !existing.isClosed) return existing.stream;

    final controller = StreamController<SpeechPracticeEvent>.broadcast();
    _mergedController = controller;

    // 直接透传平台事件：转写由控制器的云端 evaluate-* 请求完成，
    // 这里不再调用 /api/v2/speech/transcribe（结果没人消费，属于重复转写）。
    _platformSubscription = _platform.events.listen(
      controller.add,
      onError: controller.addError,
    );

    return controller.stream;
  }

  @override
  Future<void> warmup({String locale = 'de-DE'}) =>
      _platform.warmup(locale: locale);

  @override
  Future<String> startSession({
    required String promptId,
    String locale = 'de-DE',
    bool streamAudio = false,
  }) async {
    AppLogger.log(
      'ServerASR',
      '┌ startSession promptId=$promptId locale=$locale',
    );
    final filePath = await _platform.startSession(
      promptId: promptId,
      locale: locale,
      streamAudio: streamAudio,
    );
    AppLogger.log('ServerASR', '└ startSession filePath=$filePath');
    return filePath;
  }

  @override
  Future<SpeechPracticeStopResult> stopSession() async {
    final result = await _platform.stopSession();
    AppLogger.log(
      'ServerASR',
      '└ stopSession filePath=${result.filePath ?? '(null)'}',
    );
    return result;
  }

  @override
  Future<String> trimRecording(String filePath, SpeechTrimRange range) =>
      _platform.trimRecording(filePath, range);

  @override
  Future<void> cancelSession() => _platform.cancelSession();

  @override
  Future<void> deleteRecording(String filePath) =>
      _platform.deleteRecording(filePath);

  @override
  Future<void> shutdown() async {
    await _platformSubscription?.cancel();
    _platformSubscription = null;
    await _mergedController?.close();
    _mergedController = null;
    await _platform.shutdown();
  }
}
