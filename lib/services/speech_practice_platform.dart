/// 录音识别平台桥接。
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/speech_practice_models.dart';
import '../providers/asr_backend_provider.dart';
import 'app_logger.dart';
import 'asr/server_asr_backend.dart';

/// 录音识别后端：默认自建网关 Whisper（德语打分最准），可切回系统识别。
///
/// 上层（跟读 / 复述 / 录音控制器）只认 [SpeechPracticeBackend]，切后端不动 UI。
final speechPracticeBackendProvider = Provider<SpeechPracticeBackend>((ref) {
  final backend = ref.watch(asrBackendProvider);
  return switch (backend) {
    AsrBackend.server => ServerAsrBackend(
      platform: SpeechPracticePlatform.instance,
    ),
    AsrBackend.platform => SpeechPracticePlatform.instance,
  };
});

/// 录音后端异常。
class SpeechPracticePlatformException implements Exception {
  /// 错误码。
  final String code;

  /// 错误消息。
  final String message;

  const SpeechPracticePlatformException(this.code, this.message);

  @override
  String toString() => 'SpeechPracticePlatformException($code, $message)';
}

/// 统一的录音后端接口。
abstract class SpeechPracticeBackend {
  /// 当前平台是否支持该能力。
  bool get isSupported;

  /// 获取麦克风权限状态。
  Future<SpeechPracticePermissionState> getPermissionStatus();

  /// 请求权限：默认请求麦克风；[onlyMic] 为 false 且后端需要系统识别时一并请求语音识别权限。
  Future<SpeechPracticePermissionState> requestPermissions({
    bool onlyMic = false,
  });

  /// 录音事件流。
  Stream<SpeechPracticeEvent> get events;

  /// 获取设备物理 RAM（字节数）。
  Future<int> getDeviceRamBytes() async => 0;

  /// 本后端是否使用设备端（系统）语音识别。
  ///
  /// true：录音结束后等待原生 `finalTranscriptReady` 并用其文本本地评分（不调云端）；
  /// false：录音结束后上传云端转写（[AsrBackend.server]）。
  bool get supportsOnDeviceRecognition => false;

  /// 设置原生语音识别开关（必须在 warmup 之前调用）。
  Future<void> setRecognitionEnabled(bool enabled) async {}

  /// 预热引擎：页面进入时调用，提前初始化 AVAudioEngine + tap。
  Future<void> warmup({String locale = 'de-DE'});

  /// 开始录音，返回录音文件路径。
  Future<String> startSession({
    required String promptId,
    String locale = 'de-DE',
    bool streamAudio = false,
  });

  /// 停止录音。
  Future<SpeechPracticeStopResult> stopSession();

  /// 返回裁剪结果和文件时长，范围不匹配时保留原录音。
  Future<String> trimRecording(String filePath, SpeechTrimRange range);

  /// 取消当前录音，并删除未完成的录音文件。
  Future<void> cancelSession();

  /// 删除临时录音文件。
  Future<void> deleteRecording(String filePath);

  /// 释放录音器与麦克风，恢复播放用的音频会话。
  Future<void> shutdown();
}

/// 原生录音识别桥接。
class SpeechPracticePlatform implements SpeechPracticeBackend {
  SpeechPracticePlatform();

  static SpeechPracticePlatform _instance = SpeechPracticePlatform();
  static const MethodChannel _channel = MethodChannel(
    'top.echo-loop/speech_practice',
  );
  static const EventChannel _eventChannel = EventChannel(
    'top.echo-loop/speech_practice/events',
  );

  Stream<SpeechPracticeEvent>? _events;

  /// 全局单例。
  static SpeechPracticePlatform get instance => _instance;

  /// 测试时替换单例。
  @visibleForTesting
  static SpeechPracticePlatform replaceInstance(
    SpeechPracticePlatform platform,
  ) {
    final old = _instance;
    _instance = platform;
    return old;
  }

  @override
  bool get isSupported =>
      !kIsWeb && (Platform.isIOS || Platform.isMacOS || Platform.isAndroid);

  @override
  Future<SpeechPracticePermissionState> getPermissionStatus() async {
    _ensureSupported();
    final result = await _invokeMap('getPermissionStatus');
    return _permissionStateFrom(result);
  }

  @override
  Future<SpeechPracticePermissionState> requestPermissions({
    bool onlyMic = false,
  }) async {
    _ensureSupported();
    final result = await _invokeMap('requestPermissions', {'onlyMic': onlyMic});
    return _permissionStateFrom(result);
  }

  SpeechPracticePermissionState _permissionStateFrom(
    Map<Object?, Object?> result,
  ) {
    final speechRaw = result['speechStatus'] as String?;
    return SpeechPracticePermissionState(
      microphone: _parsePermissionStatus(result['microphoneStatus'] as String?),
      // 未提供 speechStatus 的原生桥（如 macOS）保持旧口径：视为已授权。
      speech: speechRaw == null
          ? SpeechPracticePermissionStatus.granted
          : _parsePermissionStatus(speechRaw),
    );
  }

  @override
  Stream<SpeechPracticeEvent> get events {
    _ensureSupported();
    return _events ??= _eventChannel
        .receiveBroadcastStream()
        .map(
          (event) => _parseEvent(
            (event as Map<Object?, Object?>?) ?? <Object?, Object?>{},
          ),
        )
        .handleError((error) {
          throw _parseException(error);
        })
        .asBroadcastStream();
  }

  @override
  Future<int> getDeviceRamBytes() async {
    _ensureSupported();
    final result = await _invokeMap('getDeviceInfo');
    return (result['ramBytes'] as int?) ?? 0;
  }

  /// 目前只有 iOS 桥接实现了 SFSpeechRecognizer。
  @override
  bool get supportsOnDeviceRecognition => Platform.isIOS;

  @override
  Future<void> setRecognitionEnabled(bool enabled) async {
    _ensureSupported();
    try {
      await _invokeMap('setRecognitionEnabled', {'enabled': enabled});
    } on SpeechPracticePlatformException catch (error) {
      // macOS / Android 旧桥未实现该开关：退化为纯录音即可。
      AppLogger.log(
        'SpeechPlatform',
        '⚠ setRecognitionEnabled 不可用: ${error.code} ${error.message}',
      );
    }
    AppLogger.log('SpeechPlatform', '● setRecognitionEnabled=$enabled');
  }

  @override
  Future<void> warmup({String locale = 'de-DE'}) async {
    _ensureSupported();
    AppLogger.log('SpeechPlatform', '┌ warmup locale=$locale');
    await _invokeMap('warmup', {'locale': locale});
    AppLogger.log('SpeechPlatform', '└ warmup done');
  }

  @override
  Future<String> startSession({
    required String promptId,
    String locale = 'de-DE',
    bool streamAudio = false,
  }) async {
    _ensureSupported();
    AppLogger.log(
      'SpeechPlatform',
      '┌ startSession promptId=$promptId locale=$locale',
    );
    final result = await _invokeMap('startSession', {
      'promptId': promptId,
      'locale': locale,
      'streamAudio': streamAudio,
    });
    final filePath = result['filePath'] as String?;
    if (filePath == null || filePath.isEmpty) {
      AppLogger.log(
        'SpeechPlatform',
        '└ startSession failed: missing filePath',
      );
      throw const SpeechPracticePlatformException(
        'invalidResult',
        'Missing recording file path',
      );
    }
    AppLogger.log('SpeechPlatform', '└ startSession filePath=$filePath');
    return filePath;
  }

  @override
  Future<SpeechPracticeStopResult> stopSession() async {
    _ensureSupported();
    AppLogger.log('SpeechPlatform', '┌ stopSession');
    final result = await _invokeMap('stopSession');
    final diagnosticsValue = result['diagnostics'];
    final stopResult = SpeechPracticeStopResult(
      filePath: result['filePath'] as String?,
      diagnostics: diagnosticsValue is String ? diagnosticsValue : null,
    );
    AppLogger.log(
      'SpeechPlatform',
      '└ stopSession filePath=${stopResult.filePath ?? '(null)'}',
    );
    return stopResult;
  }

  @override
  Future<String> trimRecording(String filePath, SpeechTrimRange range) async {
    final result = await _invokeMap('trimRecording', {
      'filePath': filePath,
      'startMs': range.startMs,
      'endMs': range.endMs,
      'inputMs': range.inputMs,
    });
    final diagnostics = result['diagnostics'];
    if (diagnostics is! String) {
      throw const SpeechPracticePlatformException('invalidResult', '缺少裁剪结果');
    }
    return diagnostics;
  }

  @override
  Future<void> cancelSession() async {
    _ensureSupported();
    AppLogger.log('SpeechPlatform', '● cancelSession');
    await _invokeMap('cancelSession');
  }

  @override
  Future<void> deleteRecording(String filePath) async {
    _ensureSupported();
    AppLogger.log('SpeechPlatform', '● deleteRecording filePath=$filePath');
    await _invokeMap('deleteRecording', {'filePath': filePath});
  }

  @override
  Future<void> shutdown() async {
    _ensureSupported();
    AppLogger.log('SpeechPlatform', '● shutdown');
    await _invokeMap('shutdown');
  }

  void _ensureSupported() {
    if (!isSupported) {
      throw const SpeechPracticePlatformException(
        'notAvailable',
        'Speech practice is not supported on this platform',
      );
    }
  }

  Future<Map<Object?, Object?>> _invokeMap(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      final result = await _channel.invokeMethod<Object?>(method, arguments);
      return (result as Map<Object?, Object?>?) ?? <Object?, Object?>{};
    } on MissingPluginException {
      throw const SpeechPracticePlatformException(
        'notAvailable',
        'Speech practice plugin is not registered on this platform',
      );
    } on PlatformException catch (error) {
      throw SpeechPracticePlatformException(
        error.code,
        error.message ?? 'Unknown platform error',
      );
    }
  }

  SpeechPracticeEvent _parseEvent(Map<Object?, Object?> event) {
    final type = switch (event['type'] as String?) {
      'partialTranscriptUpdated' =>
        SpeechPracticeEventType.partialTranscriptUpdated,
      'finalTranscriptReady' => SpeechPracticeEventType.finalTranscriptReady,
      'realtimeAudioChunk' => SpeechPracticeEventType.realtimeAudioChunk,
      _ => SpeechPracticeEventType.error,
    };
    return SpeechPracticeEvent(
      type: type,
      promptId: (event['promptId'] as String?) ?? '',
      transcript: event['transcript'] as String?,
      errorCode: event['errorCode'] as String?,
      errorMessage: event['errorMessage'] as String?,
      audioChunk: event['audioChunk'] as Uint8List?,
    );
  }

  Exception _parseException(Object error) {
    if (error is PlatformException) {
      return SpeechPracticePlatformException(
        error.code,
        error.message ?? 'Unknown platform error',
      );
    }
    if (error is MissingPluginException) {
      return const SpeechPracticePlatformException(
        'notAvailable',
        'Speech practice plugin is not registered on this platform',
      );
    }
    return SpeechPracticePlatformException('unknown', error.toString());
  }

  SpeechPracticePermissionStatus _parsePermissionStatus(String? value) {
    return switch (value) {
      'granted' => SpeechPracticePermissionStatus.granted,
      'denied' => SpeechPracticePermissionStatus.denied,
      'restricted' => SpeechPracticePermissionStatus.restricted,
      _ => SpeechPracticePermissionStatus.notDetermined,
    };
  }
}
