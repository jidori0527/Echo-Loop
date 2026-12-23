/// g2b 组集成测试公共辅助。
///
/// 只补充 g2b 独有的启动隔离、导航与默认设置覆盖：资源库 → 合集详情 → 管理字幕弹窗，
/// 平台与数据库隔离、界面文案读取继续复用 g2app_helpers。
library;

import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/learning_progress.dart';
import 'package:echo_loop/providers/settings_provider.dart';
import 'package:echo_loop/providers/startup_bootstrap_provider.dart';
import 'package:echo_loop/router/main_shell.dart';
import 'package:echo_loop/widgets/manage_subtitles_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'g2app_helpers.dart';

/// 本地启动门控替身：故意让本地初始化保持失败态，挂载主壳与路由树，
/// 避免非首屏后台任务（第三方 SDK、远程配置定时器和启动预热）在 widget 测试中
/// 产生未捕获异常与悬挂定时器；被测页面与业务 Provider 仍使用真实实现或既有替身。
class _G2bFailedLocalStartupController extends LocalStartupController {
  @override
  Future<StartupReport> build() async => throw StateError('g2b 测试不执行本地启动后台任务');
}

/// g2b 测试应用：在 g2app 基础上隔离本地启动成功后的后台副作用。
Widget g2bTestAppWithAudio({
  LearningProgress? progressOverride,
  AudioItem? audioItemOverride,
  String audioItemId = 'test-audio-1',
  List<Override> extraOverrides = const [],
}) {
  return g2appTestAppWithAudio(
    progressOverride: progressOverride,
    audioItemOverride: audioItemOverride,
    audioItemId: audioItemId,
    extraOverrides: <Override>[
      localStartupProvider.overrideWith(_G2bFailedLocalStartupController.new),
      ...extraOverrides,
    ],
  );
}

/// 管理字幕测试应用：显式固定默认设置（合并短句偏好为关闭）。
Widget g2bManageSubtitlesApp({AudioItem? audioItemOverride}) {
  return g2bTestAppWithAudio(
    audioItemOverride: audioItemOverride,
    extraOverrides: <Override>[
      appSettingsProvider.overrideWith(
        () => G2appAppSettings(const AppSettingsState()),
      ),
    ],
  );
}

/// 通过底部导航或侧边导航进入资源库，再打开测试合集详情页。
Future<void> g2bOpenTestCollectionDetail(WidgetTester tester) async {
  await g2appWaitFor(tester, find.byType(MainShell), '应用主壳尚未就绪');
  await g2appPump(tester);
  final l10n = g2appL10n(tester);

  final navigationBar = find.byType(NavigationBar);
  if (navigationBar.evaluate().isNotEmpty) {
    await tester.tap(
      find
          .descendant(of: navigationBar, matching: find.text(l10n.library))
          .first,
    );
  } else {
    final navigationRail = find.byType(NavigationRail);
    await g2appWaitFor(tester, navigationRail, '应显示底部或侧边导航');
    await tester.tap(
      find
          .descendant(of: navigationRail, matching: find.text(l10n.library))
          .first,
    );
  }

  await g2appWaitFor(tester, find.text('Test Collection'), '资源库应显示测试合集');
  await tester.tap(find.text('Test Collection').first);
  await g2appWaitFor(tester, find.text('Test Audio'), '合集详情应显示测试音频');
  await g2appPump(tester);
}

/// 打开音频条目菜单并进入「管理字幕」底部弹窗。
Future<void> g2bOpenManageSubtitlesSheet(WidgetTester tester) async {
  final l10n = g2appL10n(tester);
  final menuButton = find.byKey(const Key('audio_list_tile_menu_hit_area'));
  await g2appWaitFor(tester, menuButton, '音频条目应显示更多菜单入口');
  await tester.tap(menuButton.last);
  await g2appWaitFor(tester, find.text(l10n.exportSubtitleFile), '音频菜单应显示字幕入口');
  await tester.tap(find.text(l10n.exportSubtitleFile).last);
  await g2appWaitFor(tester, find.byType(ManageSubtitlesSheet), '应打开管理字幕弹窗');
  await g2appPump(tester);
}
