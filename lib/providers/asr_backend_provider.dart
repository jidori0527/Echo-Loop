/// 语音识别后端设置（德语版）。
///
/// 两条链路：
/// - `server`（默认）：自建网关 `/api/v2/speech/transcribe`（Whisper Large-v3-Turbo，
///   德语打分最准，需联网）。
/// - `platform`：系统原生识别（SFSpeechRecognizer / Android SpeechRecognizer），
///   免联网、离线可用，但德语准确率明显低于云端。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/onboarding_survey/providers/onboarding_survey_provider.dart'
    show sharedPreferencesProvider;
import '../../services/app_logger.dart';

enum AsrBackend {
  /// 自建网关云端 Whisper。
  server,

  /// 系统原生识别。
  platform,
}

const String kAsrBackendPrefsKey = 'asr_backend';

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
