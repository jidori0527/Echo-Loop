/// k3 集成测试辅助：真实步骤卡点击与简报弹窗交互。
///
/// 设备端（MuMu）实测：点选步骤卡后弹窗会被「跳过」回调迅速关闭（见
/// /opt/data/reports/echo-de-120/mumu/run06/learning_plan_free_order.log）。
/// 这里统一改为点选步骤卡真实的 InkWell 容器中心，并按真机节奏等待 800ms，
/// 让弹窗入场动画完成后由用例再做业务断言。辅助函数只驱动真实 UI，
/// 不替身任何业务逻辑。
library;

import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 按时间推进帧（设备端为真实时间等待，主机 widget 测试跟随绑定假时钟）。
Future<void> k3PumpFor(WidgetTester tester, [int milliseconds = 300]) async {
  final end = tester.binding.clock.now().add(
    Duration(milliseconds: milliseconds),
  );
  do {
    await tester.pump(const Duration(milliseconds: 50));
  } while (tester.binding.clock.now().isBefore(end));
}

/// 步骤卡真实可点击容器（最近的 InkWell 祖先）。
Finder k3StepCardTapTarget(String title) => find
    .ancestor(of: find.text(title).first, matching: find.byType(InkWell))
    .first;

/// 按真实 UI 路径点击步骤卡容器，并等待 800ms 让简报弹窗入场动画结束。
Future<void> k3TapStepCard(WidgetTester tester, String title) async {
  final target = k3StepCardTapTarget(title);
  await tester.ensureVisible(target);
  await k3PumpFor(tester);
  await tester.tap(target);
  await k3PumpFor(tester, 800);
}

/// 在难句跟读简报弹窗内把「跟读范围」下拉切到「仅收藏」。
///
/// 下拉按钮用 IndexedStack 承载全部选项文案，需用 hitTestable 限定到当前
/// 可见的那一项；菜单展开动画约 300ms，展开后再点菜单项。
Future<void> k3SelectListenAndRepeatScopeDifficultOnly(
  WidgetTester tester,
  AppLocalizations l10n,
) async {
  await tester.tap(
    find.text(l10n.listenAndRepeatScopeFullText).hitTestable().last,
  );
  await k3PumpFor(tester, 360);
  await tester.tap(
    find.text(l10n.listenAndRepeatScopeDifficultOnly).hitTestable().last,
  );
  await k3PumpFor(tester, 360);
}

/// 点击弹窗外遮罩关闭底部简报弹窗（真实用户手势路径）。
Future<void> k3DismissSheetByBarrierTap(WidgetTester tester) async {
  final logicalSize = tester.view.physicalSize / tester.view.devicePixelRatio;
  await tester.tapAt(Offset(logicalSize.width / 2, 12));
  await k3PumpFor(tester, 400);
}

/// 等待 [finder] 从界面消失（弹窗退场等）。
Future<void> k3WaitForGone(
  WidgetTester tester,
  Finder finder,
  String reason,
) async {
  for (var i = 0; i < 30 && finder.evaluate().isNotEmpty; i++) {
    await k3PumpFor(tester, 100);
  }
  expect(finder, findsNothing, reason: reason);
}
