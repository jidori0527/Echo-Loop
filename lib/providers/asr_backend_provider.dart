/// 语音识别后端设置（德语版）。
///
/// 两条链路：
/// - `server`（默认）：录音上传自建网关（Whisper Large-v3-Turbo，德语更准，需联网）。
/// - `platform`：系统原生识别。仅 iOS 提供设备端识别（是否离线取决于系统）；
///   Android 等平台桥接只负责录音，实际仍上传云端转写，不提供离线识别。
library;

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/onboarding_survey/providers/onboarding_survey_provider.dart'
    show sharedPreferencesProvider;
import '../../services/app_logger.dart';

enum AsrBackend {
  /// 自建网关云端 Whisper。
  server,

  /// 系统原生识别（仅 iOS 为设备端识别，其它平台仍走云端转写）。
  platform,
}

const String kAsrBackendPrefsKey = 'asr_backend';

/// 平台能力：系统识别是否真正在设备端执行。
///
/// 与 `SpeechPracticePlatform.supportsOnDeviceRecognition` 保持一致：只有 iOS
/// 原生桥接实现了 SFSpeechRecognizer；Android 桥接只负责录音，后续仍上传云端。
/// 测试通过覆盖该 Provider 模拟 iOS / Android。
class AsrBackendCapabilities {
  const AsrBackendCapabilities({required this.supportsOnDeviceRecognition});

  /// 是否支持设备端系统识别。
  final bool supportsOnDeviceRecognition;

  /// 指定后端在当前平台是否可选。
  bool supports(AsrBackend backend) =>
      backend != AsrBackend.platform || supportsOnDeviceRecognition;
}

final asrBackendCapabilitiesProvider = Provider<AsrBackendCapabilities>((ref) {
  return AsrBackendCapabilities(
    supportsOnDeviceRecognition: !kIsWeb && Platform.isIOS,
  );
});

final asrBackendProvider = NotifierProvider<AsrBackendNotifier, AsrBackend>(
  AsrBackendNotifier.new,
);

class AsrBackendNotifier extends Notifier<AsrBackend> {
  @override
  AsrBackend build() {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final stored = prefs.getString(kAsrBackendPrefsKey);
      if (stored == 'platform') return AsrBackend.platform;
      if (stored == 'server') return AsrBackend.server;
    } catch (_) {}
    return AsrBackend.server;
  }

  Future<void> select(AsrBackend backend) async {
    final capabilities = ref.read(asrBackendCapabilitiesProvider);
    if (!capabilities.supports(backend)) {
      AppLogger.log('AsrBackend', '当前平台不支持 ${backend.name}，忽略选择');
      return;
    }
    if (state == backend) return;
    state = backend;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kAsrBackendPrefsKey, backend.name);
    } catch (e) {
      AppLogger.log('AsrBackend', '写 SP 失败: $e');
    }
  }
}
