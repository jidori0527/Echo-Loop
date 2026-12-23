/// 盲听播放器集成测试
///
/// 验证盲听播放器的 UI 展示、播放控制、倒计时、完成对话框和退出确认。
/// 包含 6 个测试场景。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/providers/learning_session/blind_listen_player_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/screens/blind_listen_player_screen.dart';
import 'package:echo_loop/widgets/common/countdown_ring.dart';
import 'package:echo_loop/widgets/common/playback_controls.dart';
import 'package:echo_loop/widgets/dialogs/step_complete_dialog.dart';
import 'package:echo_loop/widgets/practice/practice_progress_section.dart';

import '../helpers/g1app_helpers.dart';
import '../helpers/test_notifiers.dart';

/// 盲听播放器集成测试
void blindListenTests() {
  group('流程 5：盲听播放器', () {
    /// 导航到盲听播放器的辅助方法
    Future<void> navigateToBlindListen(WidgetTester tester) async {
      await g1appWaitForApp(tester);
      final container = g1appAppContainer(tester);
      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/blind-listen');
      await g1appWaitFor(
        tester,
        find.byType(BlindListenPlayerScreen),
        '应进入盲听播放器',
      );
      await g1appWaitFor(
        tester,
        find.byKey(playbackCenterIconKey(PlaybackToggleIcon.pause)),
        '盲听进入后应自动播放',
      );
    }

    /// 获取盲听页所在 ProviderContainer 辅助方法
    ProviderContainer getContainer(WidgetTester tester) {
      return g1appContainerOf(tester, find.byType(BlindListenPlayerScreen));
    }

    testWidgets('盲听页面基本 UI', (tester) async {
      await tester.pumpWidget(createG1AppWithAudio());
      await navigateToBlindListen(tester);
      final l10n = g1appL10n(tester);

      // 验证 AppBar 标题
      expect(find.text(l10n.blindListenAppBarTitle), findsOneWidget);

      // 验证耳机图标（播放中时出现在状态提示区域）
      expect(find.byIcon(Icons.headphones), findsOneWidget);

      // 验证播放按钮区域存在（进入后自动播放，所以显示暂停图标）
      expect(
        find.byKey(playbackCenterIconKey(PlaybackToggleIcon.pause)),
        findsOneWidget,
      );

      // 验证段落底部控制栏和进度条
      expect(find.byType(PlaybackControls), findsOneWidget);
      expect(find.byType(PracticeProgressBar), findsOneWidget);
    });

    testWidgets('播放/暂停切换', (tester) async {
      await tester.pumpWidget(createG1AppWithAudio());
      await navigateToBlindListen(tester);

      final pauseIcon = find.byKey(
        playbackCenterIconKey(PlaybackToggleIcon.pause),
      );
      final playIcon = find.byKey(
        playbackCenterIconKey(PlaybackToggleIcon.play),
      );

      // 进入后自动播放，显示暂停图标
      expect(pauseIcon, findsOneWidget);

      // 点击暂停
      await tester.tap(pauseIcon);
      await g1appPump(tester);

      // 验证变为播放图标
      expect(playIcon, findsOneWidget);
      expect(pauseIcon, findsNothing);

      // 再点击恢复播放
      await tester.tap(playIcon);
      await g1appPump(tester);

      // 验证变回暂停图标
      expect(pauseIcon, findsOneWidget);
    });

    testWidgets('第一遍完成显示倒计时覆盖层', (tester) async {
      await tester.pumpWidget(createG1AppWithAudio());
      await navigateToBlindListen(tester);

      final container = getContainer(tester);

      // 直接设置 blindListenPlayer 状态为段间停顿倒计时
      // 这模拟段落播放完成后进入倒计时的状态
      final player = container.read(
        blindListenPlayerProvider.notifier,
      ) as TestBlindListenPlayer;
      player.setState(
        player.state.copyWith(
          isPlaying: false,
          isPauseCountdown: true,
          pauseRemaining: const Duration(seconds: 3),
          pauseDuration: const Duration(seconds: 5),
        ),
      );
      await g1appPump(tester);

      // 验证主播放按钮外的环形倒计时出现（isPauseCountdown=true 时渲染）
      expect(find.byType(PlaybackCountdownRing), findsOneWidget);
    });

    testWidgets('达到目标遍数弹出完成对话框', (tester) async {
      await tester.pumpWidget(createG1AppWithAudio());
      await navigateToBlindListen(tester);
      final l10n = g1appL10n(tester);

      final container = getContainer(tester);

      // 设置会话状态：第 2 遍，目标 2 遍（hasRemainingPasses = false）
      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.blindListen,
          audioItemId: 'test-audio-1',
          blindListenPassCount: 2,
          targetBlindListenPasses: 2,
        ),
      );
      await g1appPump(tester, times: 2);

      // 通过 blindListenPlayer 状态变化触发完成回调：
      // ref.listen 检查：最后一段 + 之前活跃 + 现在空闲
      final player = container.read(
        blindListenPlayerProvider.notifier,
      ) as TestBlindListenPlayer;
      // 先设为"正在播放最后一段"
      player.setState(
        player.state.copyWith(
          isPlaying: true,
          currentParagraphIndex: 0,
          totalParagraphs: 1,
        ),
      );
      await g1appPump(tester, times: 2);

      // 再设为"播放结束"（stepFinished=true 表示自然完成）
      player.setState(
        player.state.copyWith(isPlaying: false, stepFinished: true),
      );
      await g1appWaitFor(
        tester,
        find.byType(StepCompleteDialog),
        '达到目标遍数应弹出完成对话框',
      );

      // 验证完成对话框弹出
      expect(find.byType(StepCompleteDialog), findsOneWidget);
      expect(find.text(l10n.blindListenComplete), findsOneWidget);
      // 难度选择器已移除
      expect(find.text(l10n.selectDifficulty), findsNothing);
      // v2：盲听是第 3 步；完成后统一回计划页，只有完成、没有继续按钮
      expect(find.text(l10n.done), findsOneWidget);
      expect(find.textContaining(l10n.continueButton), findsNothing);
      // 验证步骤进度（盲听为 3/4）
      expect(find.textContaining('3/4'), findsOneWidget);
    });

    testWidgets('完成盲听并退出', (tester) async {
      await tester.pumpWidget(createG1AppWithAudio());
      await navigateToBlindListen(tester);
      final l10n = g1appL10n(tester);

      final container = getContainer(tester);

      // 设置会话状态：达到目标遍数
      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.blindListen,
          audioItemId: 'test-audio-1',
          blindListenPassCount: 2,
          targetBlindListenPasses: 2,
        ),
      );
      await g1appPump(tester, times: 2);

      // 通过 blindListenPlayer 状态变化触发完成
      final player = container.read(
        blindListenPlayerProvider.notifier,
      ) as TestBlindListenPlayer;
      player.setState(
        player.state.copyWith(
          isPlaying: true,
          currentParagraphIndex: 0,
          totalParagraphs: 1,
        ),
      );
      await g1appPump(tester, times: 2);

      player.setState(
        player.state.copyWith(isPlaying: false, stepFinished: true),
      );
      await g1appWaitFor(
        tester,
        find.byType(StepCompleteDialog),
        '盲听完成应弹出完成对话框',
      );

      // 完成对话框已无难度选择器，直接点击"完成"返回计划
      await tester.tap(find.text(l10n.done).last);
      await g1appWaitForAbsent(
        tester,
        find.byType(BlindListenPlayerScreen),
        '完成盲听并确认后应退出盲听页面',
      );

      // 验证盲听页面已退出（不再显示盲听播放器）
      expect(find.byType(BlindListenPlayerScreen), findsNothing);
    });

    testWidgets('播放中退出弹出确认对话框', (tester) async {
      await tester.pumpWidget(createG1AppWithAudio());
      await navigateToBlindListen(tester);
      final l10n = g1appL10n(tester);

      final container = getContainer(tester);

      // 确保处于正常学习模式（非自由练习）且播放中
      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.blindListen,
          audioItemId: 'test-audio-1',
          isFreePlay: false,
        ),
      );

      // BlindListenPlayer 进入后自动播放（isPlaying=true）
      final player = container.read(
        blindListenPlayerProvider.notifier,
      ) as TestBlindListenPlayer;
      player.setState(player.state.copyWith(isPlaying: true));
      await g1appPump(tester);

      // 点击返回按钮
      final backButton = find.byIcon(Icons.close).last;
      await tester.tap(backButton);
      await g1appWaitFor(
        tester,
        find.text(l10n.exitBlindListenTitle),
        '应弹出退出确认对话框',
      );

      // 验证确认对话框弹出
      expect(find.text(l10n.exitBlindListenTitle), findsOneWidget);

      // 点击"取消"不退出
      await tester.tap(find.text(l10n.cancel).last);
      await g1appPump(tester);

      // 验证仍在盲听页面
      expect(find.byType(BlindListenPlayerScreen), findsOneWidget);

      // 再次点击返回
      await tester.tap(find.byIcon(Icons.close).last);
      await g1appWaitFor(
        tester,
        find.text(l10n.exitBlindListenTitle),
        '应再次弹出退出确认对话框',
      );

      // 点击"退出"确认退出
      await tester.tap(find.text(l10n.confirmExit).last);
      await g1appWaitForAbsent(
        tester,
        find.byType(BlindListenPlayerScreen),
        '确认退出后应离开盲听页面',
        timeout: const Duration(seconds: 10),
      );

      // 验证盲听页面已退出
      expect(find.byType(BlindListenPlayerScreen), findsNothing);
    });
  });
}
