/// gdra 集成测试共用替身。
///
/// 难句跟读、段落复述、难句复习进入页面时会确认麦克风权限；真机或模拟器上
/// 系统权限尚未授予时会弹出模态权限弹窗，拦截页面上的拖动手势。集成测试
/// 按已授权的真实用户路径进入页面，避免权限弹窗挡住分栏分隔条。
library;

import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/services/speech_permission_service.dart';
import 'package:flutter_riverpod/misc.dart';

/// 麦克风权限直接放行的测试替身。
class GrantedSpeechPermissionService implements SpeechPermissionService {
  const GrantedSpeechPermissionService();

  static const _granted = SpeechPracticePermissionState(
    microphone: SpeechPracticePermissionStatus.granted,
    speech: SpeechPracticePermissionStatus.granted,
  );

  @override
  bool get isSupported => true;

  @override
  Future<SpeechPracticePermissionState> getStatus() async => _granted;

  @override
  Future<SpeechPracticePermissionState> request() async => _granted;

  @override
  Future<void> openAppSettings() async {}
}

/// 注入已授权录音权限服务的 Provider override。
final Override grantedSpeechPermissionOverride = speechPermissionServiceProvider
    .overrideWithValue(const GrantedSpeechPermissionService());
