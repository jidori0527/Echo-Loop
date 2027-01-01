/// g1app 组集成测试公共辅助。
///
/// 集中处理应用启动门控隔离、异步等待与按当前界面语言查找文案，
/// 避免在 group 文件中硬编码英文文案或依赖真实启动流程与文件 IO。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:echo_loop/database/app_database.dart'
    show AppDatabase, configureAppDatabaseConnection;
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/features/media_readiness/media_readiness.dart';
import 'package:echo_loop/features/media_readiness/media_readiness_provider.dart';
import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/user_region/user_region_bootstrapper.dart';
import 'package:echo_loop/features/user_region/user_region_providers.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/main.dart';
import 'package:echo_loop/models/app_update_info.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/learning_progress.dart';
import 'package:echo_loop/providers/app_update_provider.dart';
import 'package:echo_loop/providers/startup_bootstrap_provider.dart';
import 'package:echo_loop/router/main_shell.dart';
import 'package:echo_loop/services/user_id_service.dart';
import 'package:echo_loop/widgets/practice/sentence_annotation_card.dart';

import 'test_notifiers.dart';

/// 启动门控替身：本地初始化视为已完成，不访问真实设备文件与启动副作用。
class _G1ReadyLocalStartupController extends LocalStartupController {
  @override
  Future<StartupReport> build() async => const StartupReport([]);
}

/// 版本更新检查替身：不访问网络与本地偏好。
///
/// 测试包信息版本号是合成值，低于远端发布版本时，冷启动的后台更新检查会弹出
/// 软更新弹窗并遮住导航壳，导致用例的首个真实 UI 点击被弹窗遮罩吞掉；该弹窗
/// 不是 g1app 用例的验证对象，这里统一隔离，避免网络时序影响导航路径。
class _G1StaticAppUpdate extends AppUpdate {
  @override
  AppUpdateState build() => const AppUpdateInitial();

  @override
  Future<AppUpdateResult> manualCheck() async =>
      const AppUpdateResult(type: AppUpdateType.none);

  @override
  Future<void> dismiss() async {
    state = const AppUpdateDismissed();
  }
}

/// 创建预置测试音频的 g1app 测试应用。
///
/// 额外隔离应用启动门控与媒体文件存在性检查：集成测试运行在真实设备上，
/// 设备上没有测试音频文件且启动流程异步完成，直接导航会停留在启动页。
Widget createG1AppWithAudio({
  LearningProgress? progressOverride,
  AudioItem? audioItemOverride,
  String audioItemId = 'test-audio-1',
}) {
  // 集成测试入口不执行 lib/main.dart，需自行提供内存数据库。
  final database = AppDatabase(
    NativeDatabase.memory(setup: configureAppDatabaseConnection),
  );
  addTearDown(database.close);

  return createTestAppWithAudio(
    progressOverride: progressOverride,
    audioItemOverride: audioItemOverride,
    extraOverrides: [
      appDatabaseProvider.overrideWithValue(database),
      localStartupProvider.overrideWith(_G1ReadyLocalStartupController.new),
      appUpdateProvider.overrideWith(_G1StaticAppUpdate.new),
      // 集成测试不执行 lib/main.dart，匿名用户 ID 的 late 初始化不会启动；
      // 登录态分析同步会读取该 Provider，用合成 ID 覆盖避免后台抛 LateInitializationError。
      userIdProvider.overrideWithValue(
        Future<String>.value('g1app-anonymous-id'),
      ),
      userRegionBootstrapProvider.overrideWith(
        (ref) async => const UserRegionBootstrapResult(
          isChinaUser: false,
          source: UserRegionDecisionSource.systemFallback,
          remoteConfig: RemoteConfig.defaults,
        ),
      ),
      mediaReadinessProvider(audioItemId).overrideWithValue(const MediaReady()),
    ],
  );
}

/// 当前应用主 ProviderContainer（不注册监听依赖）。
ProviderContainer g1appAppContainer(WidgetTester tester) {
  final app = find.byType(EchoLoopApp);
  expect(app, findsWidgets, reason: '应用根节点尚未挂载');
  return ProviderScope.containerOf(tester.element(app.first), listen: false);
}

/// 指定节点所在子树中的 ProviderContainer（不注册监听依赖）。
ProviderContainer g1appContainerOf(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets, reason: '目标页面未挂载');
  return ProviderScope.containerOf(tester.element(finder.first), listen: false);
}

/// 读取当前界面语言文案；调用前需确保应用导航树已渲染。
AppLocalizations g1appL10n(WidgetTester tester) {
  final navigator = find.byType(Navigator);
  expect(navigator, findsWidgets, reason: '应用尚未渲染，无法读取界面文案');
  return AppLocalizations.of(tester.element(navigator.first))!;
}

/// 推进若干帧并给真实异步留出调度时间。
Future<void> g1appPump(WidgetTester tester, {int times = 6}) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pump();
}

/// 等待目标节点出现，出现后再多推两帧让路由/状态动画稳定。
Future<void> g1appWaitFor(
  WidgetTester tester,
  Finder finder,
  String reason, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待超时：$reason');
    }
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  for (var i = 0; i < 2; i++) {
    await tester.pump(const Duration(milliseconds: 120));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
}

/// 等待目标节点从界面消失。
Future<void> g1appWaitForAbsent(
  WidgetTester tester,
  Finder finder,
  String reason, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (finder.evaluate().isNotEmpty) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待超时：$reason');
    }
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await g1appPump(tester, times: 2);
}

/// 等待应用主壳渲染完成。
Future<void> g1appWaitForApp(WidgetTester tester) async {
  await g1appWaitFor(tester, find.byType(MainShell), '应用主壳尚未就绪');
  await g1appPump(tester);
}

/// 点击精听页「听不太懂」进入标注模式。
///
/// 首次点击会先弹出自动收藏说明弹窗，确认后再进入标注模式；已在其他用例
/// 写入偏好时直接进入。两条路径都按真实界面交互处理。
Future<void> g1appEnterAnnotationMode(WidgetTester tester) async {
  final l10n = g1appL10n(tester);
  final unclearButton = find.text(l10n.intensiveListenUnclear);
  await g1appWaitFor(tester, unclearButton, '精听页应显示「听不太懂」按钮');
  await tester.tap(unclearButton.last);

  final card = find.byType(SentenceAnnotationCard);
  final confirm = find.text(l10n.unclearAutoSaveDialogConfirm);
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (card.evaluate().isEmpty && confirm.evaluate().isEmpty) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待超时：点击「听不太懂」后应弹出自动收藏说明或进入标注模式');
    }
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }

  if (card.evaluate().isEmpty) {
    await tester.tap(confirm.last);
    await g1appPump(tester, times: 2);
  }
  await g1appWaitFor(
    tester,
    card,
    '点击「听不太懂」后应进入句子标注模式',
  );
}

/// 通过「下一句」离开句子标注模式（当前界面没有「继续」按钮）。
Future<void> g1appLeaveAnnotationToNextSentence(WidgetTester tester) async {
  final nextButton = find.byIcon(Icons.skip_next_rounded);
  expect(nextButton, findsWidgets, reason: '精听页应显示下一句按钮');
  await tester.tap(nextButton.last);
  await g1appPump(tester, times: 8);
  await g1appWaitForAbsent(
    tester,
    find.byType(SentenceAnnotationCard),
    '切到下一句后应退出标注模式',
  );
}
