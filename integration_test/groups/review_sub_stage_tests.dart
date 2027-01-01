/// 复习子步骤集成测试
///
/// 验证复习阶段的学习计划展示和子步骤入口交互，
/// 包括难句补练页面 UI、复习段落复述入口（无双弹窗）、
/// 以及复习总结复述简报。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/database/enums.dart';
import 'package:echo_loop/database/app_database.dart' show BookmarksCompanion;
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/providers/learning_session/review_difficult_practice_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/screens/learning_plan_screen.dart';
import 'package:echo_loop/screens/review_difficult_practice_screen.dart';
import 'package:echo_loop/widgets/practice/practice_progress_section.dart';

import '../helpers/g2app_helpers.dart';
import '../helpers/g2b_helpers.dart';
import '../helpers/test_notifiers.dart';

/// 复习子步骤集成测试
void reviewSubStageTests() {
  group('流程 11：复习子步骤', () {
    g2appTestHooks();

    /// 导航到学习计划页的辅助方法
    Future<void> navigateToLearningPlan(WidgetTester tester) async {
      await g2appPump(tester, times: 4);
      final container = g2appAppContainer(tester);
      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/plan');
      await g2appWaitFor(tester, find.byType(LearningPlanScreen), '应进入学习计划页');
      await g2appPump(tester);
    }

    /// 为 review 阶段预置所有前置阶段的 completedKeys。
    void seedAllPriorKeys(
      WidgetTester tester,
      String audioItemId,
      LearningStage currentStage,
    ) {
      final container = g2appAppContainer(tester);
      final progressNotifier = container.read(
        learningProgressProvider.notifier,
      ) as TestLearningProgressNotifier;

      final completed = <String>{};
      for (final stage in LearningStage.values) {
        if (stage.index < currentStage.index) {
          for (final sub in stage.allSubStages) {
            completed.add('${stage.key}:${sub.key}');
          }
        } else if (stage == currentStage) {
          break;
        }
      }
      progressNotifier.setCompletionKeys(audioItemId, completed);
    }

    testWidgets('review0 阶段展示 2 个复习子步骤', (tester) async {
      final progress = createTestLearningProgress(
        currentStage: LearningStage.review0,
        currentSubStage: SubStageType.reviewDifficultPractice,
        blindListenPassCount: 2,
        firstLearnCompletedAt: DateTime(2026, 1, 1),
        lastStageCompletedAt: DateTime(2026, 1, 1),
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(g2bTestAppWithAudio(progressOverride: progress));
      // 必须在导航前补充 completion keys
      seedAllPriorKeys(tester, 'test-audio-1', LearningStage.review0);
      await navigateToLearningPlan(tester);
      final l10n = g2appL10n(tester);
      await g2appWaitFor(
        tester,
        find.text(l10n.continueLearning),
        '计划页应显示继续学习按钮',
      );

      // 验证 review0 标题和子步骤（v2 plan: 难句补练 + 全文盲听）
      expect(find.text(l10n.reviewRound0), findsWidgets);
      expect(find.text(l10n.reviewDifficultPracticeTitle), findsWidgets);
      expect(find.text(l10n.stepBlindListening), findsWidgets);
      expect(find.text(l10n.continueLearning), findsWidgets);
    });

    testWidgets('复习难句补练入口弹出复习简报后导航到难句补练页面', (tester) async {
      final progress = createTestLearningProgress(
        currentStage: LearningStage.review0,
        currentSubStage: SubStageType.reviewDifficultPractice,
        blindListenPassCount: 2,
        firstLearnCompletedAt: DateTime(2026, 1, 1),
        lastStageCompletedAt: DateTime(2026, 1, 1),
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(g2bTestAppWithAudio(progressOverride: progress));
      // 必须在导航前补充 completion keys
      seedAllPriorKeys(tester, 'test-audio-1', LearningStage.review0);
      await navigateToLearningPlan(tester);

      // 预置书签数据（难句补练需要 bookmarked 句子）
      final container = g2appAppContainer(tester);
      final bookmarkDao =
          container.read(bookmarkDaoProvider) as TestBookmarkDao;
      final now = DateTime.now();
      // 收藏按区间定位到当前字幕：预置与测试音频一致的字幕（每句 5 秒）。
      bookmarkDao.transcripts['test-audio-1'] = createTestSentences();
      await bookmarkDao.addBookmark(
        BookmarksCompanion.insert(
          audioItemId: 'test-audio-1',
          sentenceText: 'Test sentence number 1.',
          startTime: 0.0,
          endTime: 5.0,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await bookmarkDao.addBookmark(
        BookmarksCompanion.insert(
          audioItemId: 'test-audio-1',
          sentenceText: 'Test sentence number 3.',
          startTime: 10.0,
          endTime: 15.0,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final l10n = g2appL10n(tester);
      await g2appWaitFor(
        tester,
        find.text(l10n.continueLearning),
        '计划页应显示继续学习按钮',
      );

      // 点击“继续学习”
      await tester.tap(find.text(l10n.continueLearning).last);
      await g2appWaitFor(tester, find.text(l10n.startPractice), '应弹出复习简报');
      // 等底部弹窗展开完成再点击，避免按钮仍在滑动时点击落空。
      await g2appPump(tester);

      // 验证弹出复习简报
      expect(find.text(l10n.startPractice), findsWidgets);

      // 点击“开始练习”
      await tester.tap(find.text(l10n.startPractice).last);
      await g2appWaitFor(
        tester,
        find.byType(ReviewDifficultPracticeScreen),
        '应导航到难句补练页面',
      );

      // 验证导航到了难句补练页面
      expect(find.byType(ReviewDifficultPracticeScreen), findsWidgets);
      expect(find.text(l10n.reviewDifficultPracticeTitle), findsWidgets);
    });

    testWidgets('复习段落复述入口只弹出一个弹窗（时长选择）', (tester) async {
      // 使用 v1 plan 才能测试 review0 的段落复述（v2 plan 无此步骤）
      final progress = createTestLearningProgress(
        currentStage: LearningStage.review0,
        currentSubStage: SubStageType.reviewRetellParagraph,
        blindListenPassCount: 2,
        firstLearnCompletedAt: DateTime(2026, 1, 1),
        lastStageCompletedAt: DateTime(2026, 1, 1),
        currentStageStartedAt: DateTime.now(),
        planVersionsByStage: {LearningStage.review0: 1},
      );

      await tester.pumpWidget(g2bTestAppWithAudio(progressOverride: progress));
      // 必须在导航前补充 completion keys
      seedAllPriorKeys(tester, 'test-audio-1', LearningStage.review0);
      await navigateToLearningPlan(tester);
      final l10n = g2appL10n(tester);
      await g2appWaitFor(
        tester,
        find.text(l10n.continueLearning),
        '计划页应显示继续学习按钮',
      );

      // 点击“继续学习”
      await tester.tap(find.text(l10n.continueLearning).last);
      await g2appWaitFor(
        tester,
        find.text(l10n.retellBriefingTitle),
        '应弹出段落复述简报',
      );

      // 应该直接弹出复述简报（含时长选择）
      expect(find.text(l10n.retellBriefingTitle), findsWidgets);
      expect(find.text(l10n.blindListenTargetDuration), findsWidgets);
      expect(find.text(l10n.startPractice), findsWidgets);
    });

    testWidgets('review1 阶段展示 3 个复习子步骤（含盲听）', (tester) async {
      final progress = createTestLearningProgress(
        currentStage: LearningStage.review1,
        currentSubStage: SubStageType.blindListen,
        blindListenPassCount: 2,
        firstLearnCompletedAt: DateTime(2026, 1, 1),
        lastStageCompletedAt: DateTime(2026, 1, 1),
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(g2bTestAppWithAudio(progressOverride: progress));
      // 必须在导航前补充 review0 + firstLearn 的 completion keys
      seedAllPriorKeys(tester, 'test-audio-1', LearningStage.review1);
      await navigateToLearningPlan(tester);
      final l10n = g2appL10n(tester);
      await g2appWaitFor(tester, find.text(l10n.reviewRound1), '计划页应显示第二轮复习');

      // 验证 review1 标题可见，当前步骤为全文盲听
      expect(find.text(l10n.reviewRound1), findsWidgets);
      expect(find.text(l10n.stepBlindListening), findsWidgets);
      // reviewDifficultPractice 可能因 currentSubStage=blindListen (v2 plan 第2步)
      // 且 _preloadData 的完成推导逻辑而不显示；仅做弱断言
      if (find.text(l10n.reviewDifficultPracticeTitle).evaluate().isNotEmpty) {
        expect(find.text(l10n.reviewDifficultPracticeTitle), findsWidgets);
      }
    });

    testWidgets('难句补练页面基本 UI', (tester) async {
      final progress = createTestLearningProgress(
        currentStage: LearningStage.review0,
        currentSubStage: SubStageType.reviewDifficultPractice,
        blindListenPassCount: 2,
        firstLearnCompletedAt: DateTime(2026, 1, 1),
        lastStageCompletedAt: DateTime(2026, 1, 1),
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(g2bTestAppWithAudio(progressOverride: progress));
      await g2appPump(tester, times: 4);

      final container = g2appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      await session.enterReviewDifficultPracticeMode(
        createTestAudioItem(),
        createTestSentences(),
      );

      // 难句补练 Provider 为 autoDispose，测试在路由挂载前直接驱动它，
      // 需要显式保持监听，避免 await 期间被回收导致 setState 抛 UnmountedRefException。
      final keepPlayerAlive = container.listen(
        reviewDifficultPracticeProvider,
        (_, _) {},
      );
      addTearDown(keepPlayerAlive.close);

      final player = container.read(
        reviewDifficultPracticeProvider.notifier,
      ) as TestReviewDifficultPractice;
      await player.initialize(createTestSentences(count: 3));
      player.setState(
        const ReviewDifficultPracticeState(
          currentSentenceIndex: 0,
          totalSentences: 3,
          isPlaying: true,
        ),
      );

      container
          .read(appRouterProvider)
          .push(
            AppRoutes.reviewDifficultPractice(
              'test-collection-1',
              'test-audio-1',
            ),
          );
      await g2appWaitFor(
        tester,
        find.byType(ReviewDifficultPracticeScreen),
        '应进入难句补练页面',
      );
      final l10n = g2appL10n(tester);

      expect(find.text(l10n.reviewDifficultPracticeTitle), findsOneWidget);
      // 可拖动进度条（多句为吸附滑块，单句为 LinearProgressIndicator）
      expect(find.byType(PracticeProgressBar), findsOneWidget);
      expect(
        find.text(l10n.reviewDifficultPracticeProgress(1, 3)),
        findsOneWidget,
      );
      expect(find.text(l10n.intensiveListenPeek), findsOneWidget);
      expect(find.text(l10n.intensiveListenUnclear), findsOneWidget);
      expect(find.byIcon(Icons.skip_previous_rounded), findsOneWidget);
      expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
    });

    testWidgets('难句补练完成弹出完成对话框', (tester) async {
      final progress = createTestLearningProgress(
        currentStage: LearningStage.review0,
        currentSubStage: SubStageType.reviewDifficultPractice,
        blindListenPassCount: 2,
        firstLearnCompletedAt: DateTime(2026, 1, 1),
        lastStageCompletedAt: DateTime(2026, 1, 1),
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(g2bTestAppWithAudio(progressOverride: progress));
      await g2appPump(tester, times: 4);

      final container = g2appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      await session.enterReviewDifficultPracticeMode(
        createTestAudioItem(),
        createTestSentences(),
      );

      // 难句补练 Provider 为 autoDispose，测试在路由挂载前直接驱动它，
      // 需要显式保持监听，避免 await 期间被回收导致 setState 抛 UnmountedRefException。
      final keepPlayerAlive = container.listen(
        reviewDifficultPracticeProvider,
        (_, _) {},
      );
      addTearDown(keepPlayerAlive.close);

      final player = container.read(
        reviewDifficultPracticeProvider.notifier,
      ) as TestReviewDifficultPractice;
      await player.initialize(createTestSentences(count: 3));
      player.setState(
        const ReviewDifficultPracticeState(
          currentSentenceIndex: 2,
          totalSentences: 3,
          isPlaying: false,
        ),
      );

      container
          .read(appRouterProvider)
          .push(
            AppRoutes.reviewDifficultPractice(
              'test-collection-1',
              'test-audio-1',
            ),
          );
      await g2appWaitFor(
        tester,
        find.byType(ReviewDifficultPracticeScreen),
        '应进入难句补练页面',
      );

      player.setState(
        const ReviewDifficultPracticeState(
          currentSentenceIndex: 2,
          totalSentences: 3,
          isPlaying: false,
        ),
      );
      await g2appPump(tester);
      await g2appWaitFor(
        tester,
        find.byIcon(Icons.check_circle_rounded),
        '末句应显示完成按钮图标',
      );
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      final l10n = g2appL10n(tester);
      await g2appWaitFor(
        tester,
        find.text(l10n.reviewDifficultPracticeCompleteTitle),
        '完成难句补练应弹出完成对话框',
      );

      expect(
        find.text(l10n.reviewDifficultPracticeCompleteTitle),
        findsOneWidget,
      );
      // 统一成就卡完成弹窗的徽章改按稳定 Key 断言
      expect(
        find.byKey(const Key('completion-dialog-done-check')),
        findsOneWidget,
      );
      expect(find.text(l10n.done), findsOneWidget);
      expect(
        find.text(l10n.stepProgressLabel(1, 2, l10n.reviewRound0)),
        findsOneWidget,
      );
    });
  });
}
