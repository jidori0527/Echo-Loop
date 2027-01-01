/// g2app 组集成测试公共辅助。
///
/// 统一读取当前界面语言文案、隔离平台通道与本地存储边界，并用内存数据库
/// 支撑收藏/统计等真实业务写入；被测页面、流程引擎与业务断言保持真实实现。
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart' show AppDatabase, configureAppDatabaseConnection;
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/features/media_readiness/media_readiness.dart';
import 'package:echo_loop/features/media_readiness/media_readiness_provider.dart';
import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/user_region/user_region_bootstrapper.dart';
import 'package:echo_loop/features/user_region/user_region_providers.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/main.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/learning_progress.dart';
import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/providers/learning_session/retell_player_provider.dart';
import 'package:echo_loop/providers/settings_provider.dart';
import 'package:echo_loop/providers/startup_bootstrap_provider.dart';
import 'package:echo_loop/services/speech_permission_service.dart';
import 'package:echo_loop/services/user_id_service.dart';
import 'package:echo_loop/utils/app_data_dir.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'test_notifiers.dart';

/// 启动门控替身：直接视为本地初始化完成，避免设备文件检查与启动副作用。
class _G2ReadyLocalStartupController extends LocalStartupController {
  @override
  Future<StartupReport> build() async => const StartupReport([]);
}

/// 测试用屏幕常亮平台替身，避免测试环境缺少原生通道时抛异常。
class _G2WakelockPlatform extends WakelockPlusPlatformInterface {
  @override
  bool get isMock => true;

  @override
  Future<void> toggle({required bool enable}) async {}

  @override
  Future<bool> get enabled async => false;
}

/// 麦克风权限直接放行，避免测试环境弹出系统授权或不可用提示。
class G2appGrantedSpeechPermissionService implements SpeechPermissionService {
  const G2appGrantedSpeechPermissionService();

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

/// 可指定初始设置的 AppSettings 替身，供字幕管理合并短句偏好等场景使用。
class G2appAppSettings extends TestAppSettings {
  final AppSettingsState initialState;

  G2appAppSettings(this.initialState);

  @override
  AppSettingsState build() => initialState;
}

/// 复述播放器替身：补齐与生产实现一致的最后一段完成信号，避免测试直接改状态伪造完成。
class G2appRetellPlayer extends TestRetellPlayer {
  @override
  Future<void> goToNextParagraph() async {
    if (state.currentParagraphIndex >= state.totalParagraphs - 1) {
      state = state.copyWith(
        isPlaying: false,
        isRetellCountdown: false,
        stepFinished: true,
      );
      return;
    }
    await super.goToNextParagraph();
  }
}

late AppDatabase _g2appDatabase;
Directory? _g2appDataDir;
int _g2appPlatformHookRefCount = 0;
WakelockPlusPlatformInterface? _g2appOriginalWakelock;

const List<MethodChannel> _g2appAppLinksChannels = [
  MethodChannel('com.llfbandit.app_links/events'),
  MethodChannel('com.llfbandit.app_links/messages'),
];

void _g2appInstallPlatformMocks() {
  if (_g2appPlatformHookRefCount == 0) {
    _g2appOriginalWakelock = WakelockPlusPlatformInterface.instance;
    WakelockPlusPlatformInterface.instance = _G2WakelockPlatform();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in _g2appAppLinksChannels) {
      messenger.setMockMethodCallHandler(channel, (call) async => null);
    }
  }
  _g2appPlatformHookRefCount += 1;
}

void _g2appRestorePlatformMocks() {
  _g2appPlatformHookRefCount = (_g2appPlatformHookRefCount - 1).clamp(
    0,
    1 << 20,
  );
  if (_g2appPlatformHookRefCount != 0) return;
  final original = _g2appOriginalWakelock;
  if (original != null) {
    WakelockPlusPlatformInterface.instance = original;
    _g2appOriginalWakelock = null;
  }
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final channel in _g2appAppLinksChannels) {
    messenger.setMockMethodCallHandler(channel, null);
  }
}

/// 在当前 group 内注册 g2app 所需的平台与内存数据库钩子。
void g2appTestHooks() {
  setUpAll(_g2appInstallPlatformMocks);
  tearDownAll(_g2appRestorePlatformMocks);
  setUp(() async {
    _g2appDataDir = await Directory.systemTemp.createTemp('g2app_test_');
    appDataDirectoryOverride = _g2appDataDir;
    _g2appDatabase = AppDatabase(
      NativeDatabase.memory(setup: configureAppDatabaseConnection),
    );
  });
  tearDown(() async {
    appDataDirectoryOverride = null;
    final dir = _g2appDataDir;
    _g2appDataDir = null;
    if (dir != null && await dir.exists()) {
      await dir.delete(recursive: true);
    }
    await _g2appDatabase.close();
  });
}

/// 当前界面语言文案；调用前应用需已渲染出 Scaffold。
AppLocalizations g2appL10n(WidgetTester tester) {
  final scaffolds = find.byType(Scaffold);
  if (scaffolds.evaluate().isNotEmpty) {
    return AppLocalizations.of(tester.element(scaffolds.first))!;
  }
  final app = find.byType(EchoLoopApp);
  expect(app, findsWidgets, reason: '应用尚未挂载，无法读取界面文案');
  final navigator = find.byType(Navigator);
  expect(navigator, findsWidgets, reason: '应用尚未渲染导航树，无法读取界面文案');
  return AppLocalizations.of(tester.element(navigator.first))!;
}

/// 应用主 ProviderContainer（不注册监听依赖）。
ProviderContainer g2appAppContainer(WidgetTester tester) {
  final app = find.byType(EchoLoopApp);
  expect(app, findsWidgets, reason: '应用根节点尚未挂载');
  return ProviderScope.containerOf(tester.element(app.first), listen: false);
}

/// 指定节点所在子树中的 ProviderContainer（不注册监听依赖）。
ProviderContainer g2appContainerOf(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets, reason: '目标节点未挂载');
  return ProviderScope.containerOf(tester.element(finder.first), listen: false);
}

/// 推进若干帧并给真实异步留出调度时间。
Future<void> g2appPump(WidgetTester tester, {int times = 6}) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pump();
}

/// 等待目标节点出现。
Future<void> g2appWaitFor(
  WidgetTester tester,
  Finder finder,
  String reason, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  await g2appWaitUntil(
    tester,
    () => finder.evaluate().isNotEmpty,
    reason,
    timeout: timeout,
  );
}

/// 等待目标节点消失。
Future<void> g2appWaitForAbsent(
  WidgetTester tester,
  Finder finder,
  String reason, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  await g2appWaitUntil(
    tester,
    () => finder.evaluate().isEmpty,
    reason,
    timeout: timeout,
  );
}

/// 推进真实异步事件与 Flutter 帧，直到条件成立或超时失败。
Future<void> g2appWaitUntil(
  WidgetTester tester,
  bool Function() condition,
  String reason, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待超时：$reason');
    }
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pump();
}

/// g2app 公共 override：内存数据库、语音权限放行与补齐完成信号的复述替身。
List<Override> g2appBaseOverrides({String audioItemId = 'test-audio-1'}) => [
  appDatabaseProvider.overrideWithValue(_g2appDatabase),
  speechPermissionServiceProvider.overrideWithValue(
    const G2appGrantedSpeechPermissionService(),
  ),
  // 集成测试不执行 lib/main.dart，匿名用户 ID 的 late 初始化不会启动；
  // 登录态分析同步会读取该 Provider，用合成 ID 覆盖避免后台抛 LateInitializationError。
  userIdProvider.overrideWithValue(Future<String>.value('g2app-anonymous-id')),
  retellPlayerProvider.overrideWith(() => G2appRetellPlayer()),
  localStartupProvider.overrideWith(_G2ReadyLocalStartupController.new),
  userRegionBootstrapProvider.overrideWith(
    (ref) async => const UserRegionBootstrapResult(
      isChinaUser: false,
      source: UserRegionDecisionSource.systemFallback,
      remoteConfig: RemoteConfig.defaults,
    ),
  ),
  mediaReadinessProvider(audioItemId).overrideWithValue(const MediaReady()),
];

/// 创建预置测试音频的 g2app 测试应用。
Widget g2appTestAppWithAudio({
  LearningProgress? progressOverride,
  AudioItem? audioItemOverride,
  String audioItemId = 'test-audio-1',
  List<Override> extraOverrides = const [],
}) {
  return createTestAppWithAudio(
    progressOverride: progressOverride,
    audioItemOverride: audioItemOverride,
    extraOverrides: [
      ...g2appBaseOverrides(audioItemId: audioItemId),
      ...extraOverrides,
    ],
  );
}

/// 管理字幕选项卡片是否处于选中态（卡片为 InkWell，内含 radio 指示器）。
bool g2appOptionSelected(WidgetTester tester, String title) {
  final tile = find
      .ancestor(of: find.text(title), matching: find.byType(InkWell))
      .first;
  return find
      .descendant(of: tile, matching: find.byIcon(Icons.radio_button_checked))
      .evaluate()
      .isNotEmpty;
}
