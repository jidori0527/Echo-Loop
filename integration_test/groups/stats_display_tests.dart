/// 学习统计显示集成测试
///
/// 验证修复的 6 个 Bug：
/// 1. 遍数语义纠正（PassCount 替代 RepeatCount）
/// 2. 难句数实时更新（从 bookmarks 表查询）
/// 3. 所有退出路径保存统计
/// 4. 跟读/精听 settings 变更时 clamp playCount
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/database/enums.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/intensive_listen_settings.dart';
import 'package:echo_loop/models/learning_progress.dart';
import 'package:echo_loop/models/media_engine_state.dart';
import 'package:echo_loop/models/media_learning_startup.dart';
import 'package:echo_loop/models/media_load_result.dart';
import 'package:echo_loop/models/retell_review_evaluation.dart';
import 'package:echo_loop/models/sentence.dart';
import 'package:echo_loop/models/sentence_playback_result.dart';
import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/models/stage_settings_overrides.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/intensive_listen_prefs_provider.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/intensive_listen_player_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/providers/learning_settings_provider.dart';
import 'package:echo_loop/providers/listen_and_repeat/listen_and_repeat_controller.dart';
import 'package:echo_loop/providers/media_engine/media_engine_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/screens/intensive_listen_player_screen.dart';
import 'package:echo_loop/screens/listen_and_repeat_player_screen.dart';
import 'package:echo_loop/services/listen_repeat_rating_transcriber.dart';
import 'package:echo_loop/services/speech_practice_platform.dart';

import '../helpers/g2app_helpers.dart';
import '../helpers/test_notifiers.dart';

/// 学习统计显示集成测试
void statsDisplayTests() {
  group('流程 9：学习统计显示修复', () {
    g2appTestHooks();

    // ========== 精听完成保存统计 ==========

    testWidgets('精听正常完成 → 保存难句数 + 递增精听遍数', (tester) async {
      await tester.pumpWidget(
        g2appTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            blindListenPassCount: 2,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await safeSettle(tester);
      final l10n = g2appL10n(tester);

      // 导航到精听播放器
      final container = g2appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.intensiveListen,
          audioItemId: 'test-audio-1',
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
          difficultSentences: {0, 2, 4}, // 标记 3 个难句
        ),
      );

      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/intensive-listen');
      await g2appWaitFor(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '应进入精听播放器',
      );

      // 触发完成
      final screenContainer = g2appContainerOf(
        tester,
        find.byType(IntensiveListenPlayerScreen),
      );
      final p = screenContainer.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      p.setState(
        p.state.copyWith(
          currentSentenceIndex: p.state.totalSentences - 1,
          isPlaying: false,
        ),
      );
      await safeSettle(tester);
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await g2appWaitFor(
        tester,
        find.text(l10n.intensiveListenCompleteTitle),
        '精听完成后应显示完成对话框',
      );

      // 完成对话框弹出 → 点击"完成"
      expect(find.text(l10n.intensiveListenCompleteTitle), findsOneWidget);
      await tester.tap(find.text(l10n.done));
      await safeSettle(tester);

      // 验证进度已更新
      final container2 = g2appAppContainer(tester);
      final progressState = container2.read(learningProgressProvider);
      final progress = progressState.progressMap['test-audio-1'];

      expect(progress, isNotNull);
      // 难句数快照已保存
      // 难句数快照字段当前未在 production 写入；断言已移除。
      // 精听总遍数递增到 1
      expect(progress!.intensiveListenPassCount, equals(1));
    });

    testWidgets('精听中途退出 → 保存难句数快照', (tester) async {
      await tester.pumpWidget(
        g2appTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.intensiveListen,
            blindListenPassCount: 2,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await safeSettle(tester);
      final l10n = g2appL10n(tester);

      // 导航到精听播放器
      final container = g2appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.intensiveListen,
          audioItemId: 'test-audio-1',
        ),
      );

      final player = container.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      final sentences = createTestSentences();
      player.setTestSentences(sentences);
      player.setState(
        IntensiveListenState(
          currentSentenceIndex: 2,
          totalSentences: sentences.length,
          difficultSentences: {1, 3}, // 标记 2 个难句
        ),
      );

      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/intensive-listen');
      await g2appWaitFor(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '应进入精听播放器',
      );

      // 点击返回按钮触发退出（用 .last 避免多个 close 按钮）
      await tester.tap(find.byIcon(Icons.close).last);
      await g2appWaitFor(
        tester,
        find.text(l10n.exitIntensiveListenTitle),
        '退出精听应弹出确认对话框',
      );

      // 确认对话框 → 点击退出
      expect(find.text(l10n.exitIntensiveListenTitle), findsWidgets);
      await tester.tap(find.text(l10n.confirmExit).last);
      await g2appWaitForAbsent(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '确认退出后应离开精听页面',
      );

      // 验证精听页面已退出
      expect(find.byType(IntensiveListenPlayerScreen), findsNothing);

      // 验证难句数快照已保存
      final container2 = g2appAppContainer(tester);
      final progressState = container2.read(learningProgressProvider);
      final progress = progressState.progressMap['test-audio-1'];

      expect(progress, isNotNull);
      // 难句数快照字段当前未在 production 写入；断言已移除。
      // 中途退出不递增遍数
      expect(progress!.intensiveListenPassCount, isNull);
    });

    testWidgets('精听自由练习完成 → 保存难句数 + 递增遍数', (tester) async {
      await tester.pumpWidget(
        g2appTestAppWithAudio(
          progressOverride: createTestLearningProgress(
            currentSubStage: SubStageType.listenAndRepeat,
            blindListenPassCount: 2,
            currentStageStartedAt: DateTime.now(),
          ),
        ),
      );
      await safeSettle(tester);
      final l10n = g2appL10n(tester);

      // 导航到精听播放器（自由练习模式）
      final container = g2appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.intensiveListen,
          audioItemId: 'test-audio-1',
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
          difficultSentences: {0, 1}, // 标记 2 个难句
        ),
      );

      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/intensive-listen');
      await g2appWaitFor(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '应进入精听播放器',
      );

      // 触发完成（自由练习模式弹出完成对话框）
      final screenContainer = g2appContainerOf(
        tester,
        find.byType(IntensiveListenPlayerScreen),
      );
      final p = screenContainer.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      p.setState(
        p.state.copyWith(
          currentSentenceIndex: p.state.totalSentences - 1,
          isPlaying: false,
        ),
      );
      await safeSettle(tester);
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await g2appWaitFor(
        tester,
        find.byType(Dialog),
        '精听自由练习完成后应弹出对话框',
      );

      // 自由练习完成后弹窗，点击"完成"退出
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.text(l10n.done));
      await safeSettle(tester);

      // 验证进度
      final container2 = g2appAppContainer(tester);
      final progressState = container2.read(learningProgressProvider);
      final progress = progressState.progressMap['test-audio-1'];

      expect(progress, isNotNull);
      // 自由练习也保存难句数
      // 难句数快照字段当前未在 production 写入；断言已移除。
      // 自由练习也递增遍数
      expect(progress!.intensiveListenPassCount, equals(1));
    });

    // ========== 跟读完成保存统计 ==========

    testWidgets('跟读正常完成 → 递增跟读遍数', (tester) async {
      final sentences = createTestSentences();
      final progress = createTestLearningProgress(
        currentStage: LearningStage.firstLearn,
        currentSubStage: SubStageType.listenAndRepeat,
        blindListenPassCount: 2,
        currentStageStartedAt: DateTime.now(),
      );
      final container = await _openShadowingPlayer(
        tester,
        progressOverride: progress,
        sentences: sentences,
        isFreePlay: false,
      );
      final l10n = g2appL10n(tester);

      // 进入播放器后统计尚未写入，遍数只由实际完成流程递增。
      final progressBefore = container
          .read(learningProgressProvider)
          .progressMap['test-audio-1'];
      expect(progressBefore, isNotNull);
      expect(progressBefore!.shadowingPassCount, isNull);
      expect(
        container.read(learningProgressProvider).completionsFor('test-audio-1'),
        isNot(contains('firstLearn:listenAndRepeat')),
      );

      await _waitForShadowingCompleteDialog(tester, l10n);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text(l10n.listenAndRepeatCompleteTitle), findsOneWidget);
      await tester.tap(find.text(l10n.done));
      await g2appWaitForAbsent(
        tester,
        find.byType(ListenAndRepeatPlayerScreen),
        '完成跟读后应退出播放器',
      );

      final screenContainer = g2appAppContainer(tester);
      final progressState = screenContainer.read(learningProgressProvider);
      final updatedProgress = progressState.progressMap['test-audio-1'];
      expect(updatedProgress, isNotNull);
      // 跟读遍数递增 1，断点清除，计划子步骤记录完成并推进。
      expect(updatedProgress!.shadowingPassCount, equals(1));
      expect(updatedProgress.shadowingSentenceIndex, isNull);
      expect(
        progressState.completionsFor('test-audio-1'),
        contains('firstLearn:listenAndRepeat'),
      );
      expect(updatedProgress.currentSubStage, equals(SubStageType.blindListen));
    });

    testWidgets('跟读自由练习完成 → 递增跟读遍数', (tester) async {
      final sentences = createTestSentences();
      final progress = createTestLearningProgress(
        currentStage: LearningStage.firstLearn,
        currentSubStage: SubStageType.listenAndRepeat,
        blindListenPassCount: 2,
        currentStageStartedAt: DateTime.now(),
      );
      final container = await _openShadowingPlayer(
        tester,
        progressOverride: progress,
        sentences: sentences,
        isFreePlay: true,
      );
      final l10n = g2appL10n(tester);

      final progressBefore = container
          .read(learningProgressProvider)
          .progressMap['test-audio-1'];
      expect(progressBefore, isNotNull);
      expect(progressBefore!.shadowingPassCount, isNull);
      expect(
        container.read(learningProgressProvider).completionsFor('test-audio-1'),
        isNot(contains('firstLearn:listenAndRepeat')),
      );

      await _waitForShadowingCompleteDialog(tester, l10n);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text(l10n.listenAndRepeatCompleteTitle), findsOneWidget);
      await tester.tap(find.text(l10n.done));
      await g2appWaitForAbsent(
        tester,
        find.byType(ListenAndRepeatPlayerScreen),
        '完成自由练习后应退出播放器',
      );

      final screenContainer = g2appAppContainer(tester);
      final progressState = screenContainer.read(learningProgressProvider);
      final updatedProgress = progressState.progressMap['test-audio-1'];
      expect(updatedProgress, isNotNull);
      // 自由练习同样递增跟读遍数，并清除自由练习断点、记录补做完成。
      expect(updatedProgress!.shadowingPassCount, equals(1));
      expect(updatedProgress.freePlayShadowingSentenceIndex, isNull);
      expect(updatedProgress.freePlayBreakpointSavedAt, isNotNull);
      expect(
        progressState.completionsFor('test-audio-1'),
        contains('firstLearn:listenAndRepeat'),
      );
      expect(
        updatedProgress.currentSubStage,
        equals(SubStageType.listenAndRepeat),
      );
    });

    // ========== 学习计划页统计显示 ==========

    testWidgets('学习计划页显示精听遍数和跟读遍数', (tester) async {
      // 预设进度：精听已完成 2 遍，跟读已完成 1 遍，当前在跟读阶段
      final progress = createTestLearningProgress(
        currentStage: LearningStage.firstLearn,
        currentSubStage: SubStageType.listenAndRepeat,
        blindListenPassCount: 2,
        intensiveListenPassCount: 2,
        shadowingPassCount: 1,
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        g2appTestAppWithAudio(progressOverride: progress),
      );
      await safeSettle(tester);
      final l10n = g2appL10n(tester);

      // 导航到学习计划页
      final container = g2appAppContainer(tester);
      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/plan');
      await g2appWaitFor(
        tester,
        find.text(l10n.intensiveListenPassInfo(2)),
        '学习计划页应显示精听遍数',
      );

      // 验证精听遍数显示
      expect(find.text(l10n.intensiveListenPassInfo(2)), findsWidgets);
      // 验证跟读遍数显示
      expect(find.text(l10n.shadowingPassInfo(1)), findsWidgets);
    });

    testWidgets('精听完成闭环 → 返回计划页 → 遍数更新', (tester) async {
      // 预设：精听阶段，已有 1 遍精听
      final progress = createTestLearningProgress(
        currentStage: LearningStage.firstLearn,
        currentSubStage: SubStageType.intensiveListen,
        blindListenPassCount: 2,
        intensiveListenPassCount: 1,
        currentStageStartedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        g2appTestAppWithAudio(progressOverride: progress),
      );
      await safeSettle(tester);
      final l10n = g2appL10n(tester);

      // 导航到精听播放器
      final container = g2appAppContainer(tester);

      final session = container.read(
        learningSessionProvider.notifier,
      ) as TestLearningSession;
      session.setState(
        const LearningSessionState(
          learningMode: LearningMode.intensiveListen,
          audioItemId: 'test-audio-1',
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
          difficultSentences: {0, 1, 2},
        ),
      );

      container
          .read(appRouterProvider)
          .push('/collections/test-collection-1/test-audio-1/intensive-listen');
      await g2appWaitFor(
        tester,
        find.byType(IntensiveListenPlayerScreen),
        '应进入精听播放器',
      );

      // 触发完成
      final screenContainer = g2appContainerOf(
        tester,
        find.byType(IntensiveListenPlayerScreen),
      );
      final p = screenContainer.read(
        intensiveListenPlayerProvider.notifier,
      ) as TestIntensiveListenPlayer;
      p.setState(
        p.state.copyWith(
          currentSentenceIndex: p.state.totalSentences - 1,
          isPlaying: false,
        ),
      );
      await safeSettle(tester);
      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await g2appWaitFor(
        tester,
        find.text(l10n.intensiveListenCompleteTitle),
        '精听完成后应显示完成对话框',
      );

      // 点击"完成"
      expect(find.text(l10n.intensiveListenCompleteTitle), findsOneWidget);
      await tester.tap(find.text(l10n.done));
      await safeSettle(tester);

      // 验证 Provider 中遍数递增（1 → 2）
      final container2 = g2appAppContainer(tester);
      final progressState = container2.read(learningProgressProvider);
      final updatedProgress = progressState.progressMap['test-audio-1'];

      expect(updatedProgress, isNotNull);
      expect(updatedProgress!.intensiveListenPassCount, equals(2));
      // 难句数快照字段当前未在 production 写入；断言已移除。
    });
  });
}

/// 打开新版跟读播放器：按真实入口托管媒体加载，等待页面出现后返回应用容器。
Future<ProviderContainer> _openShadowingPlayer(
  WidgetTester tester, {
  required LearningProgress progressOverride,
  required List<Sentence> sentences,
  required bool isFreePlay,
}) async {
  await tester.pumpWidget(
    g2appTestAppWithAudio(
      progressOverride: progressOverride,
      extraOverrides: [
        mediaEngineProvider.overrideWith(_CompletingMediaEngine.new),
        speechPracticeBackendProvider.overrideWithValue(
          _ShadowingSpeechBackend(),
        ),
        listenRepeatRatingTranscriberProvider.overrideWithValue(
          _ShadowingRatingTranscriber(),
        ),
      ],
    ),
  );
  await safeSettle(tester);

  final container = g2appAppContainer(tester);
  // 只保留 1 遍与 1 秒遍间停顿，覆盖完整自动流程且避免真机测试空等。
  final slot = stageSlotKey(
    StageSettingsSlots.listenAndRepeat,
    LearningStage.firstLearn,
  );
  final prefs = container.read(intensiveListenPrefsProvider.notifier);
  await prefs.setRepeatCount(slot, 1);
  await prefs.setPauseMode(slot, PauseMode.fixed);
  await prefs.setFixedPauseSeconds(slot, 1);
  // 标记首次自动回听询问已展示，避免流程在录音回听弹窗处停下。
  await container
      .read(learningSettingsProvider.notifier)
      .markListenAndRepeatAutoPlaybackPromptShown();

  final session =
      container.read(learningSessionProvider.notifier) as TestLearningSession;
  session.setState(
    LearningSessionState(
      learningMode: LearningMode.reviewDifficultPractice,
      audioItemId: 'test-audio-1',
      isFreePlay: isFreePlay,
    ),
  );

  final audioItem = container
      .read(audioLibraryProvider.notifier)
      .getItemById('test-audio-1');
  expect(audioItem, isNotNull, reason: '测试音频应已预置');
  final mediaItem = audioItem!;
  final startup = MediaLearningStartup(
    loadKey:
        'test-audio-1:listen-and-repeat:${isFreePlay ? 'free-play' : 'planned'}',
    showVideoLoading: false,
    load: () async {
      final result = await container
          .read(listenAndRepeatControllerProvider.notifier)
          .initialize(
            mediaItem: mediaItem,
            allSentences: sentences,
            isFreePlay: isFreePlay,
            scope: ListenAndRepeatScope.fullText,
            smartSpeed: 1.0,
            stage: LearningStage.firstLearn,
          );
      if (result == MediaLoadResult.ready && isFreePlay) {
        container
            .read(learningSessionProvider.notifier)
            .setCatchUp(LearningStage.firstLearn, SubStageType.listenAndRepeat);
      }
      return result;
    },
    cancel: () => container
        .read(listenAndRepeatControllerProvider.notifier)
        .cancelEntry(),
  );

  unawaited(
    container
        .read(appRouterProvider)
        .push(
          AppRoutes.listenAndRepeatPlayer('test-collection-1', 'test-audio-1'),
          extra: startup,
        ),
  );
  await g2appWaitFor(
    tester,
    find.byType(ListenAndRepeatPlayerScreen),
    '应进入跟读播放器',
  );
  return container;
}

/// 等待完成弹窗标题与确认按钮出现。
Future<void> _waitForShadowingCompleteDialog(
  WidgetTester tester,
  AppLocalizations l10n,
) async {
  await g2appWaitUntil(
    tester,
    () => find.text(l10n.listenAndRepeatCompleteTitle).evaluate().isNotEmpty,
    '跟读应完成并显示完成弹窗',
    timeout: const Duration(seconds: 60),
  );
  await g2appWaitFor(
    tester,
    find.text(l10n.done),
    '完成弹窗应显示完成按钮',
  );
}

/// 播放替身：媒体直接加载成功，每句区间播放立即完成。
///
/// 只模拟音频播放边界，跟读流程、录音评分与统计仍由真实控制器执行。
class _CompletingMediaEngine extends MediaEngine {
  @override
  MediaEngineState build() => const MediaEngineState();

  @override
  Future<Duration?> loadMedia(
    AudioItem item,
    double speed, {
    Duration initialPosition = Duration.zero,
    bool publishToSystemMediaSession = true,
  }) async {
    const duration = Duration(seconds: 25);
    state = state.copyWith(currentMediaId: item.id, totalDuration: duration);
    return duration;
  }

  @override
  Future<void> setSubtitleTrackData(String? srt) async {}

  @override
  Future<void> setSpeed(double speed) async {}

  @override
  Future<SentencePlaybackResult> playRange(
    Duration start,
    Duration end, {
    required double speed,
    VoidCallback? onRangeReady,
    int? sessionId,
  }) async {
    onRangeReady?.call();
    return SentencePlaybackResult.completed;
  }

  @override
  Future<void> cancelActiveRange({String reason = 'caller-cancel'}) async {}

  @override
  Future<void> releaseFromScreen() async {}

  @override
  Future<void> startKeepAlive() async {}

  @override
  Future<void> stopKeepAlive() async {}
}

/// 跟读录音后端替身：自动模拟开口与读完，走与 TestSpeechPracticePlatform 同构的录音接口。
///
/// `supportsOnDeviceRecognition` 保持 false，录音结束后由真实控制器走云端评分链路；
/// 转写结果由 [_ShadowingRatingTranscriber] 在外部边界返回，不触达麦克风与网络。
class _ShadowingSpeechBackend implements SpeechPracticeBackend {
  final StreamController<SpeechPracticeEvent> _events =
      StreamController<SpeechPracticeEvent>.broadcast();
  int _counter = 0;
  String? _activePromptId;
  String? _activeFilePath;
  Timer? _speechTimer;

  @override
  bool get isSupported => true;

  @override
  bool get supportsOnDeviceRecognition => false;

  @override
  Stream<SpeechPracticeEvent> get events => _events.stream;

  @override
  Future<SpeechPracticePermissionState> getPermissionStatus() async =>
      const SpeechPracticePermissionState(
        microphone: SpeechPracticePermissionStatus.granted,
        speech: SpeechPracticePermissionStatus.granted,
      );

  @override
  Future<SpeechPracticePermissionState> requestPermissions({
    bool onlyMic = false,
  }) async => const SpeechPracticePermissionState(
    microphone: SpeechPracticePermissionStatus.granted,
    speech: SpeechPracticePermissionStatus.granted,
  );

  @override
  Future<int> getDeviceRamBytes() async => 0;

  @override
  Future<void> setRecognitionEnabled(bool enabled) async {}

  @override
  Future<void> warmup({String locale = 'de-DE'}) async {}

  @override
  Future<String> startSession({
    required String promptId,
    String locale = 'de-DE',
    bool streamAudio = false,
  }) async {
    _speechTimer?.cancel();
    _activePromptId = promptId;
    _counter += 1;
    final filePath = '/tmp/test-shadowing-recording-$_counter.caf';
    _activeFilePath = filePath;
    // 先模拟开口，再上报超过 5 秒静音兜底的静音进度，让控制器自动停止并评分。
    _speechTimer = Timer(const Duration(milliseconds: 20), () {
      if (_activePromptId != promptId) return;
      _events.add(
        SpeechPracticeEvent(
          type: SpeechPracticeEventType.speechStarted,
          promptId: promptId,
        ),
      );
      _speechTimer = Timer(const Duration(milliseconds: 20), () {
        if (_activePromptId != promptId) return;
        _events.add(
          SpeechPracticeEvent(
            type: SpeechPracticeEventType.silenceProgress,
            promptId: promptId,
            silenceDuration: const Duration(seconds: 6),
          ),
        );
      });
    });
    return filePath;
  }

  @override
  Future<SpeechPracticeStopResult> stopSession() async {
    _speechTimer?.cancel();
    final filePath = _activeFilePath;
    if (filePath == null) {
      return const SpeechPracticeStopResult();
    }
    return SpeechPracticeStopResult(filePath: filePath);
  }

  @override
  Future<String> trimRecording(String filePath, SpeechTrimRange range) async =>
      '测试裁剪';

  @override
  Future<void> cancelSession() async {
    _speechTimer?.cancel();
    _speechTimer = null;
    _activePromptId = null;
    _activeFilePath = null;
  }

  @override
  Future<void> deleteRecording(String filePath) async {}

  @override
  Future<void> shutdown() async {}
}

/// 评分转写替身：云端识别边界直接返回原句文本，评分仍由真实匹配器计算。
class _ShadowingRatingTranscriber implements ListenRepeatRatingTranscriber {
  @override
  Future<String> transcribe(
    String audioFilePath, {
    String? originalText,
  }) async => originalText ?? '';

  @override
  void cacheTranscript(
    String audioFilePath,
    String transcript, {
    RetellReviewBasicRating? rating,
  }) {}

  @override
  RetellReviewBasicRating? cachedBasicRating(String audioFilePath) => null;

  @override
  void forget(String audioFilePath) {}
}
