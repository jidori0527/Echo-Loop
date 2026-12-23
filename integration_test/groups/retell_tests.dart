/// 复述播放器集成测试
///
/// 验证复述播放器的 UI 展示、段落导航、显示模式切换、
/// 完成对话框、退出保存断点和设置面板。
/// 包含 8 个测试场景。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/database/enums.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/retell_player_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/screens/retell_player_screen.dart';
import 'package:echo_loop/widgets/practice/practice_progress_section.dart';
import 'package:echo_loop/models/retell_settings.dart';
import 'package:echo_loop/models/sentence.dart';

import '../helpers/g2app_helpers.dart';
import '../helpers/g2b_helpers.dart';
import '../helpers/test_notifiers.dart';

/// 创建测试用段落列表（3 段，每段 2-3 句）
List<List<Sentence>> _createTestParagraphs() {
  return [
    // 段落 1：2 句
    [
      Sentence(
        index: 0,
        text: 'The quick brown fox jumps over the lazy dog.',
        startTime: Duration.zero,
        endTime: const Duration(seconds: 5),
      ),
      Sentence(
        index: 1,
        text: 'A wonderful serenity has taken possession of my soul.',
        startTime: const Duration(seconds: 5),
        endTime: const Duration(seconds: 10),
      ),
    ],
    // 段落 2：3 句
    [
      Sentence(
        index: 2,
        text: 'I should be incapable of drawing a single stroke.',
        startTime: const Duration(seconds: 10),
        endTime: const Duration(seconds: 15),
      ),
      Sentence(
        index: 3,
        text: 'The beautiful morning light fills the entire room.',
        startTime: const Duration(seconds: 15),
        endTime: const Duration(seconds: 20),
      ),
      Sentence(
        index: 4,
        text: 'Everything seems perfectly arranged and harmonious.',
        startTime: const Duration(seconds: 20),
        endTime: const Duration(seconds: 25),
      ),
    ],
    // 段落 3：2 句
    [
      Sentence(
        index: 5,
        text: 'The magnificent castle overlooked the peaceful valley below.',
        startTime: const Duration(seconds: 25),
        endTime: const Duration(seconds: 30),
      ),
      Sentence(
        index: 6,
        text: 'Ancient traditions continue throughout generations.',
        startTime: const Duration(seconds: 30),
        endTime: const Duration(seconds: 35),
      ),
    ],
  ];
}

/// 创建测试用关键词映射
Map<int, Set<int>> _createTestKeywords() {
  return {
    0: {2, 3}, // "brown", "fox"
    1: {1, 3}, // "wonderful", "serenity"
    3: {1, 3}, // "beautiful", "morning"
    5: {1, 5}, // "magnificent", "peaceful"
  };
}

/// 复述播放器集成测试
void retellTests() {
  group('流程 10：复述播放器', () {
    g2appTestHooks();

    /// 导航到复述播放器的辅助方法
    ///
    /// 设置 LearningSession 为复述模式，
    /// 初始化 RetellPlayer 段落数据。
    Future<void> navigateToRetell(WidgetTester tester) async {
      await g2appPump(tester, times: 4);
      final container = g2appAppContainer(tester);

      // 设置学习会话为复述模式
      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.retell,
          audioItemId: 'test-audio-1',
        ),
      );

      // 初始化复述播放器
      final player =
          container.read(retellPlayerProvider.notifier) as TestRetellPlayer;
      final paragraphs = _createTestParagraphs();
      final keywords = _createTestKeywords();
      player.setTestParagraphs(paragraphs);
      player.setTestKeywords(keywords);
      player.setState(
        RetellPlayerState(
          currentParagraphIndex: 0,
          totalParagraphs: paragraphs.length,
          phase: RetellPhase.listening,
          isPlaying: true,
          playingSentenceIndex: 0,
        ),
      );

      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/retell');
      await g2appWaitFor(tester, find.byType(RetellPlayerScreen), '应进入段落复述页');
    }

    /// 获取 ProviderContainer 辅助方法
    ProviderContainer getContainer(WidgetTester tester) {
      return g2appContainerOf(tester, find.byType(RetellPlayerScreen));
    }

    Finder appBarTuneButton() => find.widgetWithIcon(IconButton, Icons.tune);

    Future<void> openSettingsSheet(WidgetTester tester) async {
      final l10n = g2appL10n(tester);
      await tester.tap(appBarTuneButton());
      await g2appWaitFor(
        tester,
        find.text(l10n.retellSettingsTitle),
        '应打开复述设置面板',
      );
      await g2appPump(tester);
    }

    testWidgets('复述页面基本 UI', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      // 验证 AppBar 标题
      expect(find.text(l10n.retellTitle), findsOneWidget);

      // 验证进度条（多段为可拖动吸附滑块，统一用 PracticeProgressBar 判定）
      expect(find.byType(PracticeProgressBar), findsOneWidget);

      // 验证段落进度信息
      expect(find.text(l10n.retellParagraphProgress(1, 3)), findsWidgets);

      // 验证播放控制按钮（listening phase）
      expect(find.byIcon(Icons.skip_previous_rounded), findsOneWidget);
      expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);

      // 验证 AppBar 操作按钮（显示模式 + 设置）
      expect(find.byIcon(Icons.tune), findsOneWidget);
    });

    testWidgets('段落导航 — 上一段/下一段', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);

      final container = getContainer(tester);
      expect(container.read(retellPlayerProvider).currentParagraphIndex, 0);

      // 点击下一段
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g2appWaitUntil(
        tester,
        () => container.read(retellPlayerProvider).currentParagraphIndex == 1,
        '应切到第 2 段',
      );

      // 验证推进到第 2 段（索引 1）
      expect(container.read(retellPlayerProvider).currentParagraphIndex, 1);

      // 切段清理在索引更新后仍会持有过渡保护，等它释放后再点上一段，
      // 避免按钮在过渡期被忽略；不放宽导航断言。
      await g2appPump(tester, times: 4);

      // 点击上一段
      await tester.tap(find.byIcon(Icons.skip_previous_rounded));
      await g2appWaitUntil(
        tester,
        () => container.read(retellPlayerProvider).currentParagraphIndex == 0,
        '应回到第 1 段',
      );

      // 验证回到第 1 段（索引 0）
      expect(container.read(retellPlayerProvider).currentParagraphIndex, 0);
    });

    testWidgets('显示模式 SegmentedButton 切换', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      // 验证三个显示模式按钮存在
      expect(find.text(l10n.retellDisplayHideAll), findsOneWidget);
      expect(find.text(l10n.retellDisplayKeywordsOnly), findsOneWidget);
      expect(find.text(l10n.retellDisplayShowAll), findsOneWidget);

      // listening 阶段默认模式 hideAll
      final container = getContainer(tester);
      expect(
        container.read(retellPlayerProvider).displayMode,
        RetellDisplayMode.hideAll,
      );

      // listening 阶段即可切换显示模式（无需等到 retelling）
      // 点击“全部显示”
      await tester.tap(find.text(l10n.retellDisplayShowAll));
      await g2appPump(tester);
      expect(
        container.read(retellPlayerProvider).displayMode,
        RetellDisplayMode.showAll,
      );

      // 点击“全部隐藏”
      await tester.tap(find.text(l10n.retellDisplayHideAll));
      await g2appPump(tester);
      expect(
        container.read(retellPlayerProvider).displayMode,
        RetellDisplayMode.hideAll,
      );
    });

    testWidgets('复述完成对话框 — 完成退出', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      final container = getContainer(tester);

      // 定位到最后一段，然后点击“下一段”触发完成
      final player =
          container.read(retellPlayerProvider.notifier) as TestRetellPlayer;
      player.setState(
        player.state.copyWith(
          currentParagraphIndex: player.state.totalParagraphs - 1,
          isPlaying: false,
        ),
      );
      await g2appPump(tester);

      // 最后一段时，下一步按钮图标变为 check_circle_rounded
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await g2appWaitFor(
        tester,
        find.text(l10n.retellCompleteTitle),
        '完成最后一段应弹出完成对话框',
      );

      // 验证完成对话框弹出（统一成就卡徽章）
      expect(
        find.byKey(const Key('completion-dialog-done-check')),
        findsOneWidget,
      );
      expect(find.text(l10n.retellCompleteTitle), findsOneWidget);

      // 验证统计信息（成就卡统计 chip：数值 3 + 标签）
      expect(find.text('3'), findsWidgets);
      expect(find.text(l10n.statParagraphs), findsWidgets);

      // 复述是首次学习的最后一步，按钮显示“完成首次学习”
      expect(find.text(l10n.completeFirstStudy), findsOneWidget);
    });

    testWidgets('复述完成对话框 — 再来一遍', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      final container = getContainer(tester);

      // 定位到最后一段，点击“下一段”触发完成
      final player =
          container.read(retellPlayerProvider.notifier) as TestRetellPlayer;
      player.setState(
        player.state.copyWith(
          currentParagraphIndex: player.state.totalParagraphs - 1,
          isPlaying: false,
        ),
      );
      await g2appPump(tester);
      // 最后一段时，下一步按钮图标变为 check_circle_rounded
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await g2appWaitFor(
        tester,
        find.text(l10n.completeFirstStudy),
        '完成对话框应显示完成首次学习按钮',
      );

      // 复述是末步骤，完成对话框显示“完成首次学习”
      // 点击“完成首次学习”按钮
      await tester.tap(find.text(l10n.completeFirstStudy));
      await g2appWaitForAbsent(
        tester,
        find.byType(RetellPlayerScreen),
        '完成首次学习后应退出段落复述页',
      );

      // 对话框关闭，页面已退出（完成首次学习后返回计划页）
      expect(find.byType(RetellPlayerScreen), findsNothing);
    });

    testWidgets('复述中退出保存断点', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      // 导航到第 2 段
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g2appWaitFor(
        tester,
        find.text(l10n.retellParagraphProgress(2, 3)),
        '应显示第 2 段进度',
      );
      await g2appPump(tester, times: 4);

      // 验证当前在第 2 段
      expect(find.text(l10n.retellParagraphProgress(2, 3)), findsWidgets);

      // 点击关闭按钮触发退出（已授权权限覆盖下只应存在 AppBar 关闭按钮）
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await g2appWaitFor(
        tester,
        find.text(l10n.retellExitConfirmTitle),
        '退出复述应弹出确认对话框',
      );

      // 验证确认对话框弹出
      expect(find.text(l10n.retellExitConfirmTitle), findsOneWidget);

      // 点击确认退出
      await tester.tap(find.text(l10n.ok));
      await g2appWaitForAbsent(
        tester,
        find.byType(RetellPlayerScreen),
        '确认退出后应关闭段落复述页',
      );

      // 验证复述页面已退出
      expect(find.byType(RetellPlayerScreen), findsNothing);

      // 验证断点已保存（第 2 段第一句的全局句子索引 = 2）
      final container2 = g2appAppContainer(tester);
      final progressState = container2.read(learningProgressProvider);
      final progress = progressState.progressMap['test-audio-1'];
      expect(progress?.retellSentenceIndex, equals(2));
    });

    testWidgets('设置按钮弹出设置面板', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      // 验证设置按钮存在
      final settingsButton = appBarTuneButton();
      expect(settingsButton, findsOneWidget);

      // 点击设置按钮
      await openSettingsSheet(tester);

      // 验证设置面板弹出（包含重复次数和停顿模式）
      expect(find.text(l10n.retellSettingsTitle), findsOneWidget);
      expect(find.text(l10n.retellRepeatCount), findsOneWidget);
      // “自动”出现在控制模式和停顿模式两处
      expect(find.text(l10n.listenAndRepeatControlModeAuto), findsWidgets);
    });

    testWidgets('设置面板 — 可见词生成方式和比例', (tester) async {
      await tester.pumpWidget(
        g2bTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.retell,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToRetell(tester);
      final l10n = g2appL10n(tester);

      // 打开设置面板
      await openSettingsSheet(tester);

      // 验证可见词生成方式区域存在（3 个选项，弱断言避免 mount 计数差异）
      expect(find.text(l10n.retellKeywordMethod), findsWidgets);
      expect(find.text(l10n.retellKeywordMethodOff), findsWidgets);
      expect(find.text(l10n.retellKeywordMethodRandom), findsWidgets);
      // AI 选项暂时隐藏（功能未实现）
      expect(find.text(l10n.retellKeywordMethodAi), findsNothing);

      // 默认 random → 比例区域可见
      expect(find.text(l10n.retellKeywordRatio), findsWidgets);
      final mediumPercent = '${KeywordRatio.medium.percent}%';
      final easyPercent = '${KeywordRatio.easy.percent}%';
      expect(find.text(mediumPercent), findsWidgets);
      expect(find.text(easyPercent), findsWidgets);

      // 设置面板内容超过一屏，比例选项可能位于折叠区之外，先滚到可见位置再点击。
      await tester.ensureVisible(find.text(easyPercent).first);
      await g2appPump(tester);

      // 点击 30% 比例
      await tester.tap(find.text(easyPercent).first);
      await g2appPump(tester);

      final container = getContainer(tester);
      final settings = container.read(retellPlayerProvider).settings;
      expect(settings.keywordRatio, equals(KeywordRatio.easy));

      // 切换到“关闭” → 比例区域消失
      await tester.ensureVisible(find.text(l10n.retellKeywordMethodOff).first);
      await g2appPump(tester);
      await tester.tap(find.text(l10n.retellKeywordMethodOff).first);
      await g2appPump(tester);

      expect(
        container.read(retellPlayerProvider).settings.keywordMethod,
        equals(KeywordMethod.off),
      );
      expect(find.text(l10n.retellKeywordRatio), findsNothing);
    });
  });
}
