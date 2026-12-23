/// 跨页面学习流程端到端测试
///
/// 验证集成测试最核心的价值：页面间状态传递和流程连贯性。
/// 包含 2 个测试场景：盲听完成闭环、精听断点续学。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/database/enums.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/blind_listen_player_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/screens/blind_listen_player_screen.dart';
import 'package:echo_loop/widgets/common/playback_controls.dart';
import 'package:echo_loop/widgets/dialogs/step_complete_dialog.dart';

import '../helpers/g1app_helpers.dart';
import '../helpers/test_notifiers.dart';

/// 跨页面学习流程端到端测试
void learningFlowTests() {
  group('流程 7：跨页面学习闭环', () {
    testWidgets('盲听完成 → 返回学习计划页 → 进度更新', (tester) async {
      // v2：盲听是第 3 步。把进度置于盲听步骤（已开始学习），验证盲听完成闭环。
      final progress = createTestLearningProgress(
        currentStage: LearningStage.firstLearn,
        currentSubStage: SubStageType.blindListen,
        currentStageStartedAt: DateTime.now(),
      );
      await tester.pumpWidget(createG1AppWithAudio(progressOverride: progress));
      await g1appWaitForApp(tester);

      // === 1. 导航到学习计划页 ===
      final appContainer = g1appAppContainer(tester);
      appContainer
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/plan');
      final l10n = g1appL10n(tester);
      // v2 盲听步骤已开始 → 底部按钮显示"继续学习"
      final continueLearningButton = find.text(l10n.continueLearning);
      await g1appWaitFor(tester, continueLearningButton, '学习计划页应显示继续学习按钮');

      expect(continueLearningButton, findsWidgets);

      // === 2. 点击"继续学习" → 弹出盲听段落选择面板 ===
      await tester.tap(continueLearningButton.last);
      await g1appWaitFor(
        tester,
        find.text(l10n.startPractice),
        '继续学习后应弹出盲听段落选择面板',
      );
      await tester.tap(find.text(l10n.startPractice).last);

      // === 3. 进入盲听播放器 ===
      await g1appWaitFor(
        tester,
        find.byType(BlindListenPlayerScreen),
        '开始练习后应进入盲听播放器',
      );
      await g1appWaitFor(
        tester,
        find.byKey(playbackCenterIconKey(PlaybackToggleIcon.pause)),
        '盲听进入后应自动播放',
      );

      expect(find.byType(BlindListenPlayerScreen), findsWidgets);

      // === 4. 模拟盲听完成（达到目标遍数）===
      final container = g1appContainerOf(
        tester,
        find.byType(BlindListenPlayerScreen),
      );
      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;

      // 设置已达目标遍数
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.blindListen,
          audioItemId: 'test-audio-1',
          blindListenPassCount: 2,
          targetBlindListenPasses: 2,
        ),
      );
      await g1appPump(tester, times: 2);

      // 通过 blindListenPlayer 状态变化触发完成回调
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

      // 再设为"播放结束"触发完成（stepFinished=true 表示自然完成）
      player.setState(
        player.state.copyWith(isPlaying: false, stepFinished: true),
      );
      await g1appWaitFor(
        tester,
        find.byType(StepCompleteDialog),
        '盲听完成后应弹出完成对话框',
      );

      // === 5. 完成对话框（已无难度选择器）→ 点击"完成"返回计划 ===
      expect(find.byType(StepCompleteDialog), findsWidgets);

      // 点击 "完成"（返回计划页查看进度更新）
      await tester.tap(find.text(l10n.done).last);
      await g1appWaitForAbsent(
        tester,
        find.byType(BlindListenPlayerScreen),
        '完成后应返回学习计划页',
      );

      // === 6. 返回学习计划页 → 验证进度更新 ===
      // 盲听页面已退出
      expect(find.byType(BlindListenPlayerScreen), findsNothing);

      // 验证进度更新：盲听完成后底部按钮仍为"继续学习"
      expect(find.text(l10n.continueLearning), findsWidgets);

      // 验证完成标记（绿色勾）出现在已完成步骤
      expect(find.byIcon(Icons.check), findsWidgets);
    });

    testWidgets('精听断点续学验证', (tester) async {
      // === 1. 设置初始进度：精听阶段 + 断点在第 3 句（索引 2）===
      final progress = createTestLearningProgress(
        currentStage: LearningStage.firstLearn,
        currentSubStage: SubStageType.intensiveListen,
        blindListenPassCount: 2,
        intensiveListenSentenceIndex: 2,
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(createG1AppWithAudio(progressOverride: progress));
      await g1appWaitForApp(tester);

      // === 2. 导航到学习计划页 ===
      final container = g1appAppContainer(tester);
      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/plan');
      final l10n = g1appL10n(tester);
      // v2：精听是入口子步骤，底部按钮显示"开始学习"（点按从断点续播）
      await g1appWaitFor(
        tester,
        find.text(l10n.startLearning),
        '学习计划页应显示开始学习按钮',
      );
      expect(find.text(l10n.startLearning), findsOneWidget);

      // === 3. 验证断点进度数据正确保存 ===
      // 通过读取 Provider state 验证断点值（复用上方 container）
      final progressState = container.read(learningProgressProvider);
      final savedProgress = progressState.progressMap['test-audio-1'];
      expect(savedProgress, isNotNull);
      expect(savedProgress!.intensiveListenSentenceIndex, equals(2));
      expect(
        savedProgress.currentSubStage,
        equals(SubStageType.intensiveListen),
      );
    });
  });
}
