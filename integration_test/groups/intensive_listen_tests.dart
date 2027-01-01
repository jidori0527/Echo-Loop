/// 精听播放器集成测试
///
/// 验证精听播放器的 UI 展示、偷看字幕、导航、标注模式、完成对话框、
/// 退出保存断点、难句书签持久化。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/database/enums.dart';
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/intensive_listen_player_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/screens/intensive_listen_player_screen.dart';
import 'package:echo_loop/widgets/common/playback_controls.dart';
import 'package:echo_loop/widgets/practice/practice_progress_section.dart';
import 'package:echo_loop/widgets/practice/sentence_annotation_card.dart';

import '../helpers/g1app_helpers.dart';
import '../helpers/test_notifiers.dart';

const _audioId = 'test-audio-1';
const _route = '/collections/test-collection-1/test-audio-1/intensive-listen';

/// 精听播放器集成测试
void intensiveListenTests() {
  group('流程 6：精听播放器', () {
    /// 进入精听播放器前的会话与句子初始化。
    Future<void> prepareIntensiveListen(WidgetTester tester) async {
      await g1appWaitForApp(tester);
      final container = g1appAppContainer(tester);

      // 设置学习会话为精听模式
      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.intensiveListen,
          audioItemId: _audioId,
        ),
      );

      // 初始化精听播放器的句子数据
      final player = container.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      final sentences = createTestSentences();
      player.setTestSentences(sentences);
      player.setState(
        IntensiveListenState(
          currentSentenceIndex: 0,
          totalSentences: sentences.length,
        ),
      );
    }

    /// 导航到精听播放器的辅助方法
    Future<void> navigateToIntensiveListen(WidgetTester tester) async {
      await prepareIntensiveListen(tester);
      final container = g1appAppContainer(tester);
      container.read(appRouterProvider).push(_route);
      await g1appWaitFor(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '应进入精听播放器',
      );
      await g1appWaitFor(
        tester,
        find.byKey(playbackCenterIconKey(PlaybackToggleIcon.pause)),
        '精听进入后应自动播放',
      );
    }

    testWidgets('精听页面基本 UI', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 验证 AppBar 标题
      expect(find.text(l10n.intensiveListenAppBarTitle), findsOneWidget);

      // 验证进度条（可拖动进度条：多句时为吸附滑块，单句为 LinearProgressIndicator）
      expect(find.byType(PracticeProgressBar), findsOneWidget);

      // 验证播放控制按钮
      expect(find.byIcon(Icons.skip_previous_rounded), findsOneWidget);
      expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
      // 进入后自动播放 → 暂停图标
      expect(
        find.byKey(playbackCenterIconKey(PlaybackToggleIcon.pause)),
        findsOneWidget,
      );

      // 验证偷看和听不懂按钮
      expect(find.text(l10n.intensiveListenPeek), findsOneWidget);
      expect(find.text(l10n.intensiveListenUnclear), findsOneWidget);
    });

    testWidgets('偷看字幕：点击显示，再次点击隐藏', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 初始状态：文字隐藏
      expect(find.text('Test sentence number 1.'), findsNothing);

      // 第一次点击 "偷看字幕" 按钮
      await tester.tap(find.text(l10n.intensiveListenPeek));
      await g1appPump(tester, times: 8);

      // 验证点击后文本显示（统一可点词组件渲染为单个 RichText）；按钮文案翻转为隐藏字幕
      expect(
        find.textContaining('Test sentence number', findRichText: true),
        findsOneWidget,
      );
      expect(find.text(l10n.intensiveListenHideSubtitle), findsOneWidget);

      // 第二次点击（此时按钮文案为隐藏字幕）后文本隐藏
      await tester.tap(find.text(l10n.intensiveListenHideSubtitle));
      await g1appPump(tester, times: 8);

      // 验证再次点击后文本隐藏，按钮文案恢复为偷看字幕
      expect(
        find.textContaining('Test sentence number', findRichText: true),
        findsNothing,
      );
      expect(find.text(l10n.intensiveListenPeek), findsOneWidget);
    });

    testWidgets('上一句/下一句导航', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 初始在第 1 句（索引 0）
      expect(find.text(l10n.intensiveListenProgress(1, 5)), findsOneWidget);

      // 点击下一句
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenProgress(2, 5)),
        '应切到第 2 句',
      );

      // 验证进度变为 2/5
      expect(find.text(l10n.intensiveListenProgress(2, 5)), findsOneWidget);

      // 再点击下一句
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenProgress(3, 5)),
        '应切到第 3 句',
      );

      // 验证进度变为 3/5
      expect(find.text(l10n.intensiveListenProgress(3, 5)), findsOneWidget);

      // 点击上一句
      await tester.tap(find.byIcon(Icons.skip_previous_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenProgress(2, 5)),
        '应回到第 2 句',
      );

      // 验证进度回到 2/5
      expect(find.text(l10n.intensiveListenProgress(2, 5)), findsOneWidget);
    });

    testWidgets('标注模式进入', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 点击"听不太懂"进入标注模式（首次会先确认自动收藏说明）
      await g1appEnterAnnotationMode(tester);

      // 验证标注卡片出现
      expect(find.byType(SentenceAnnotationCard), findsOneWidget);
      // 当前标注页通过「下一句」按钮离开标注模式（不再显示继续按钮）
      expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
      // 偷看和听不懂按钮应消失
      expect(find.text(l10n.intensiveListenPeek), findsNothing);
      expect(find.text(l10n.intensiveListenUnclear), findsNothing);
    });

    testWidgets('标注模式退出', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);

      // 进入标注模式
      await g1appEnterAnnotationMode(tester);

      // 验证标注卡片存在
      expect(find.byType(SentenceAnnotationCard), findsWidgets);

      // 点击下一句离开标注模式
      await g1appLeaveAnnotationToNextSentence(tester);

      // 验证标注卡片消失
      expect(find.byType(SentenceAnnotationCard), findsNothing);
    });

    testWidgets('精听完成对话框', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      final container = g1appContainerOf(
        tester,
        find.byType(IntensiveListenPlayerScreen),
      );

      // 定位到最后一句，点击"下一句"触发完成
      final player = container.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      player.setState(
        player.state.copyWith(
          currentSentenceIndex: player.state.totalSentences - 1,
          isPlaying: false,
        ),
      );
      await g1appPump(tester);
      // 最后一句时，下一步按钮变为完成图标
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenCompleteTitle),
        '最后一题完成应弹出精听完成对话框',
      );

      // 验证完成对话框弹出
      expect(find.text(l10n.intensiveListenCompleteTitle), findsOneWidget);
      // v2：精听是第 1 步
      expect(find.textContaining('1/4'), findsOneWidget);
      // 完成后统一回计划页，由用户自选下一项：只有"完成"，没有"继续"
      expect(find.text(l10n.done), findsOneWidget);
      expect(find.textContaining(l10n.continueButton), findsNothing);
    });

    testWidgets('精听中退出保存断点', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 导航到第 3 句（索引 2）
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenProgress(2, 5)),
        '应切到第 2 句',
      );
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenProgress(3, 5)),
        '应切到第 3 句',
      );

      // 验证当前在第 3 句
      expect(find.text(l10n.intensiveListenProgress(3, 5)), findsOneWidget);

      // 点击返回按钮触发退出
      await tester.tap(find.byIcon(Icons.close).last);
      await g1appWaitFor(
        tester,
        find.text(l10n.exitIntensiveListenTitle),
        '应弹出退出确认对话框',
      );

      // 验证确认对话框弹出
      expect(find.text(l10n.exitIntensiveListenTitle), findsOneWidget);

      // 点击"退出"确认退出
      await tester.tap(find.text(l10n.confirmExit).last);
      await g1appWaitForAbsent(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '确认退出后应离开精听页面',
        timeout: const Duration(seconds: 10),
      );

      // 验证精听页面已退出
      expect(find.byType(IntensiveListenPlayerScreen), findsNothing);

      // 验证断点已保存（通过检查进度 state）
      final container2 = g1appAppContainer(tester);
      final progressState = container2.read(learningProgressProvider);
      final progress = progressState.progressMap[_audioId];
      expect(progress?.intensiveListenSentenceIndex, equals(2));
    });

    testWidgets('看不懂标记难句 → 退出 → 书签持久化到数据库', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 点击"听不太懂"进入标注模式 → 自动标记当前句子为难句
      await g1appEnterAnnotationMode(tester);

      // 验证进入标注模式
      expect(find.byType(SentenceAnnotationCard), findsOneWidget);

      // 切到下一句退出标注模式
      await g1appLeaveAnnotationToNextSentence(tester);

      // 点击关闭按钮触发退出
      await tester.tap(find.byIcon(Icons.close).last);
      await g1appWaitFor(
        tester,
        find.text(l10n.exitIntensiveListenTitle),
        '应弹出退出确认对话框',
      );

      // 确认退出对话框
      expect(find.text(l10n.exitIntensiveListenTitle), findsOneWidget);
      await tester.tap(find.text(l10n.confirmExit).last);
      // 退出对话框确认后路由 pop + 状态清理需要多帧。
      await g1appWaitForAbsent(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '确认退出后应离开精听页面',
        timeout: const Duration(seconds: 10),
      );

      // 验证精听页面已退出
      expect(find.byType(IntensiveListenPlayerScreen), findsNothing);

      // 验证书签已持久化到数据库
      final container2 = g1appAppContainer(tester);
      final bookmarkDao =
          container2.read(bookmarkDaoProvider) as TestBookmarkDao;
      final bookmarkedIndices = await bookmarkDao.getBookmarkedIndices(
        _audioId,
      );
      // 第一句（index 0）被标记为难句
      expect(bookmarkedIndices, contains(0));

      // 难句数快照字段当前未在 production 代码中被写入（仅 schema 保留），
      // 仅断言 bookmark 真实落库即可。
    });

    testWidgets('freePlay 模式退出时也持久化难句书签', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );

      // 导航到精听并设置为 freePlay 模式
      await g1appWaitForApp(tester);
      final container = g1appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.intensiveListen,
          audioItemId: _audioId,
          isFreePlay: true,
        ),
      );

      final player = container.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      final sentences = createTestSentences();
      player.setTestSentences(sentences);
      player.setState(
        IntensiveListenState(
          currentSentenceIndex: 0,
          totalSentences: sentences.length,
        ),
      );

      container.read(appRouterProvider).push(_route);
      await g1appWaitFor(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '应进入精听播放器',
      );
      await g1appWaitFor(
        tester,
        find.byKey(playbackCenterIconKey(PlaybackToggleIcon.pause)),
        '精听进入后应自动播放',
      );

      // 点击"听不太懂" → 标注模式 → 自动标记难句
      await g1appEnterAnnotationMode(tester);

      // 退出标注模式
      await g1appLeaveAnnotationToNextSentence(tester);

      // freePlay 模式点击关闭直接退出（无确认对话框）
      await tester.tap(find.byIcon(Icons.close).last);
      await g1appWaitForAbsent(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        'freePlay 模式关闭应直接退出精听页面',
        timeout: const Duration(seconds: 10),
      );

      // 验证精听页面已退出
      expect(find.byType(IntensiveListenPlayerScreen), findsNothing);

      // 验证书签已持久化到数据库
      final container2 = g1appAppContainer(tester);
      final bookmarkDao =
          container2.read(bookmarkDaoProvider) as TestBookmarkDao;
      final bookmarkedIndices = await bookmarkDao.getBookmarkedIndices(
        _audioId,
      );
      expect(bookmarkedIndices, contains(0));

      // 难句数快照字段当前未在 production 代码中被写入（仅 schema 保留），
      // 仅断言 bookmark 真实落库即可。
    });

    testWidgets('多句标记难句 → 退出 → 全部持久化', (tester) async {
      await tester.pumpWidget(
        createG1AppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await navigateToIntensiveListen(tester);
      final l10n = g1appL10n(tester);

      // 第 1 句：点击"听不太懂"，再切到下一句退出标注
      await g1appEnterAnnotationMode(tester);
      await g1appLeaveAnnotationToNextSentence(tester);

      // 导航到第 3 句（索引 2）
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      await g1appWaitFor(
        tester,
        find.text(l10n.intensiveListenProgress(3, 5)),
        '应切到第 3 句',
      );

      // 第 3 句：点击"听不太懂"
      await g1appEnterAnnotationMode(tester);
      await g1appLeaveAnnotationToNextSentence(tester);

      // 退出
      await tester.tap(find.byIcon(Icons.close).last);
      await g1appWaitFor(
        tester,
        find.text(l10n.exitIntensiveListenTitle),
        '应弹出退出确认对话框',
      );
      await tester.tap(find.text(l10n.confirmExit).last);
      await g1appWaitForAbsent(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '确认退出后应离开精听页面',
      );

      // 验证两个书签都已持久化
      final container2 = g1appAppContainer(tester);
      final bookmarkDao =
          container2.read(bookmarkDaoProvider) as TestBookmarkDao;
      final bookmarkedIndices = await bookmarkDao.getBookmarkedIndices(
        _audioId,
      );
      expect(bookmarkedIndices, containsAll([0, 2]));
      expect(bookmarkedIndices.length, equals(2));

      // 难句数快照字段当前未在 production 代码中被写入（仅 schema 保留），
      // 仅断言 bookmark 真实落库即可。
    });
  });
}
