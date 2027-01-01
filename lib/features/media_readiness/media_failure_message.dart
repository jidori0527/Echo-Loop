import '../../l10n/app_localizations.dart';
import '../audio_import/audio_import_models.dart';

/// 下载中的说明，已知进度时带百分比。占位页与播放提示共用，保证两处一致。
String mediaDownloadingText(AppLocalizations l10n, double? progress) {
  if (progress == null) return l10n.audioDownloadInProgress;
  final percent = (progress * 100).clamp(0, 100).round();
  return '${l10n.audioDownloadInProgress} $percent%';
}

/// 把下载错误映射为面向用户的补充说明；无法归类时返回 null（只显示通用失败文案）。
String? mediaFailureDetail(AppLocalizations l10n, Object error) {
  if (error is! AudioImportException) return null;
  return switch (error.code) {
    AudioImportFailureCode.invalidUrl ||
    AudioImportFailureCode.unsupportedScheme ||
    AudioImportFailureCode.unsupportedFormat ||
    AudioImportFailureCode.notAudio => l10n.audioUrlUnsupported,
    AudioImportFailureCode.network => l10n.downloadErrorNetwork,
    AudioImportFailureCode.storage => l10n.downloadErrorStorage,
    AudioImportFailureCode.duplicate => error.message,
    AudioImportFailureCode.canceled => l10n.cancel,
    AudioImportFailureCode.unknown =>
      error.message.isEmpty ? null : error.message,
  };
}