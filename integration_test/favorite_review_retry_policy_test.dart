/// 收藏复习「听不懂」重试卡出队规则的 macOS 交互测试。
///
/// 走真实复习页面、FSRS 调度与内存数据库，验证：
/// - 默认设置（提前学习 20 分钟、到期插队开启）：新卡「听不懂」1 分钟后到期，
///   到期后插队到剩余普通卡之前；
/// - 在复习设置面板把提前学习改为 2 分钟、关闭插队后，回到旧顺序：
///   到期重试卡排在普通卡之后，普通卡用尽后在 2 分钟窗口内提前出现；
/// - 收藏词汇复习同样按共用设置装配出队规则。
///
/// 插队依赖真实到期时间；为避免设备上真实等待约 1 分钟拖到外部 no_progress
/// 阈值，句子用例通过 Provider 注入同引用的 1 秒学习步长 Profile（真实 FSRS
/// 调度与到期判断不变），等待到期本身仍由有截止时间的 pump 轮询检查真实
/// 到期条件。数据库与应用目录都是临时的，不读写本机复习数据。
///
/// 运行：flutter test integration_test/favorite_review_retry_policy_test.dart -d macos --flavor dev
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart' as db;
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/features/memory_scheduler/application/memory_profile_registry.dart';
import 'package:echo_loop/features/memory_scheduler/config/memory_profiles.dart';
import 'package:echo_loop/features/memory_scheduler/domain/memory_namespaces.dart';
import 'package:echo_loop/features/memory_scheduler/domain/memory_profile.dart';
import 'package:echo_loop/features/memory_scheduler/domain/memory_scheduler_commands.dart';
import 'package:echo_loop/features/memory_scheduler/domain/memory_subject_ref.dart';
import 'package:echo_loop/features/memory_scheduler/providers/memory_scheduler_providers.dart';
import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart'
    show sharedPreferencesProvider;
import 'package:echo_loop/features/rating_prompt/data/rating_prompt_task_completion_store.dart';
import 'package:echo_loop/features/rating_prompt/rating_prompt_providers.dart';
import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/user_region/user_region_bootstrapper.dart';
import 'package:echo_loop/features/user_region/user_region_providers.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/providers/audio_engine/audio_engine_provider.dart';
import 'package:echo_loop/providers/favorite_review_settings_provider.dart';
import 'package:echo_loop/providers/learning_session/bookmark_review_provider.dart';
import 'package:echo_loop/providers/learning_session/favorite_vocabulary_review_provider.dart';
import 'package:echo_loop/providers/media_engine/media_engine_provider.dart';
import 'package:echo_loop/providers/sentence_ai_provider.dart';
import 'package:echo_loop/screens/bookmark_review_screen.dart';
import 'package:echo_loop/screens/favorite_vocabulary_review_screen.dart';
import 'package:echo_loop/services/app_logger.dart';
import 'package:echo_loop/services/media_session_router.dart';
import 'package:echo_loop/services/sentence_ai_api_client.dart';
import 'package:echo_loop/theme/app_theme.dart';
import 'package:echo_loop/utils/app_data_dir.dart';
import 'package:echo_loop/utils/time_format.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../test/helpers/mock_providers.dart';
import 'helpers/h1_helpers.dart';

const _audioId = 'retry-policy-audio';

/// 句子用例注入的快速 FSRS Profile：与默认 Profile 同引用，只把学习步长
/// 缩短为 1 秒，仍由真实 FSRS 调度计算到期时间，避免在设备上真实等待 1 分钟。
final _fastLearningProfileRegistry = StaticMemoryProfileRegistry(
  profiles: [
    MemoryProfile(
      ref: kFsrsDefaultProfileRef,
      modelId: kFsrsDefaultProfile.modelId,
      parameters: {
        ...kFsrsDefaultProfile.parameters,
        'learningStepsSeconds': <int>[1, 600],
      },
      enableFuzzing: kFsrsDefaultProfile.enableFuzzing,
    ),
  ],
  defaultsByNamespace: {'*': kFsrsDefaultProfileRef},
);

class _NoopSentenceAiApiClient extends SentenceAiApiClient {
  _NoopSentenceAiApiClient() : super.withDio(Dio());
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  late Directory appDir;
  late db.AppDatabase database;

  /// 引擎每次选卡的日志：`next source=<来源> card=<namespace:subjectId>`。
  List<String> nextLogs() => [
    for (final entry in AppLogger.instance.entries)
      if (entry.tag == 'ScheduledFlashcardEngine' &&
          entry.message.startsWith('next '))
        entry.message,
  ];

  /// 最近一次选卡的来源与卡片，形如 `dueRetry:saved_sentence:s-a`。
  String lastNext() {
    final message = nextLogs().last;
    final source = RegExp(r'source=(\S+)').firstMatch(message)!.group(1);
    final card = RegExp(r'card=(\S+)').firstMatch(message)!.group(1);
    return '$source:$card';
  }

  setUpAll(() async {
    initTimeago();
    if (Platform.isMacOS) {
      await windowManager.ensureInitialized();
      await windowManager.show();
      await windowManager.focus();
      await windowManager.setAlwaysOnTop(true);
    }
  });

  tearDownAll(() async {
    if (Platform.isMacOS) {
      await windowManager.setAlwaysOnTop(false);
      await windowManager.hide();
    }
  });

  setUp(() async {
    appDir = await Directory.systemTemp.createTemp('retry-policy-test-');
    appDataDirectoryOverride = appDir;
    database = db.AppDatabase(
      NativeDatabase.memory(setup: db.configureAppDatabaseConnection),
    );
    AppLogger.instance.clear();
  });

  tearDown(() async {
    await database.close();
    appDataDirectoryOverride = null;
    await appDir.delete(recursive: true);
  });

  ProviderContainer schedulerContainer() {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// 三句收藏 a、b、c，按到期先后排序。
  Future<void> seedSentences() async {
    final session = await FFmpegKit.executeWithArguments([
      '-y',
      '-f',
      'lavfi',
      '-i',
      'sine=frequency=440:duration=12',
      '-c:a',
      'aac',
      '${appDir.path}/review.m4a',
    ]);
    expect(ReturnCode.isSuccess(await session.getReturnCode()), isTrue);
    final now = DateTime.now();
    await database
        .into(database.audioItems)
        .insert(
          db.AudioItemsCompanion.insert(
            id: _audioId,
            name: 'Retry Lesson',
            audioPath: const Value('review.m4a'),
            addedDate: now,
            updatedAt: now,
          ),
        );
    final scheduler = schedulerContainer().read(memorySchedulerProvider);
    for (final (index, id, text, minutesAgo) in [
      (0, 'a', 'Sentence alpha.', 3),
      (1, 'b', 'Sentence bravo.', 2),
      (2, 'c', 'Sentence charlie.', 1),
    ]) {
      final subjectId = 's-$id';
      await database
          .into(database.bookmarks)
          .insert(
            db.BookmarksCompanion.insert(
              memorySubjectId: Value(subjectId),
              audioItemId: _audioId,
              sentenceText: text,
              startTime: 1.0 + index * 3,
              endTime: 3.0 + index * 3,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await scheduler.ensureSchedule(
        EnsureMemoryScheduleCommand(
          subject: MemorySubjectRef(
            namespace: kSavedSentenceNamespace,
            subjectId: subjectId,
          ),
          profile: kFsrsDefaultProfileRef,
          occurredAt: now.subtract(Duration(minutes: minutesAgo)),
        ),
      );
    }
  }

  /// 两个收藏单词 w1、w2，按到期先后排序。
  Future<void> seedWords() async {
    final now = DateTime.now();
    final scheduler = schedulerContainer().read(memorySchedulerProvider);
    for (final (word, minutesAgo) in [('alpha', 2), ('bravo', 1)]) {
      final subjectId = 'w-$word';
      await database
          .into(database.savedWords)
          .insert(
            db.SavedWordsCompanion.insert(
              word: word,
              memorySubjectId: Value(subjectId),
              sentenceText: Value('The word $word is here.'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await scheduler.ensureSchedule(
        EnsureMemoryScheduleCommand(
          subject: MemorySubjectRef(
            namespace: kSavedWordOrPhraseNamespace,
            subjectId: subjectId,
          ),
          profile: kFsrsDefaultProfileRef,
          occurredAt: now.subtract(Duration(minutes: minutesAgo)),
        ),
      );
    }
  }

  Future<SharedPreferences> preparePrefs(Map<String, Object?> favorites) async {
    SharedPreferences.setMockInitialValues({
      'favorite_review_settings_v1': jsonEncode({
        'hasShownAutoAdvancePrompt': true,
        'order': 'dueAt',
        'autoPlayFront': false,
        'autoPlayBack': false,
        ...favorites,
      }),
      // 关闭 AI 自动讲解，避免测试访问网络。
      'bookmark_review_settings_v1': jsonEncode({
        'autoShowAiExplanation': false,
      }),
    });
    return SharedPreferences.getInstance();
  }

  Future<ProviderContainer> pumpHost(
    WidgetTester tester,
    SharedPreferences prefs, {
    List<Override> extraOverrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // 先让窗口尺寸生效，避免首帧按真实窗口尺寸布局导致点按落在视口外。
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: dedupeOverrides([
          appDatabaseProvider.overrideWithValue(database),
          sharedPreferencesProvider.overrideWithValue(prefs),
          audioEngineProvider.overrideWith(TestAudioEngine.new),
          mediaSessionRouterProvider.overrideWithValue(
            MediaSessionRouter(defaultHandler: BaseAudioHandler()),
          ),
          sentenceAiNotifierProvider.overrideWithValue(
            SentenceAiNotifier(
              cacheDao: createStubbedMockCacheDao(),
              apiClient: _NoopSentenceAiApiClient(),
            ),
          ),
          ...learningSettingsOverrides(),
          ...studyTimeOverrides(),
          analyticsOverride(),
          usageOverride(),
          dictionaryServiceOverride(),
          ratingPromptTaskCompletionStoreProvider.overrideWithValue(
            RatingPromptTaskCompletionStore(prefs),
          ),
          userRegionBootstrapProvider.overrideWith(
            (ref) async => const UserRegionBootstrapResult(
              isChinaUser: false,
              source: UserRegionDecisionSource.systemFallback,
              remoteConfig: RemoteConfig.defaults,
            ),
          ),
          ...extraOverrides,
        ]),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SizedBox.expand()),
        ),
      ),
    );
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  testWidgets('收藏句子：默认设置下到期的「听不懂」卡插队，改为 2 分钟并关闭插队后恢复旧顺序', (tester) async {
    await h1RunBounded(
      tester,
      seedSentences,
      reason: '生成测试音频与写入收藏数据',
      timeout: const Duration(seconds: 30),
    );
    final prefs = await preparePrefs(const {});
    final container = await pumpHost(
      tester,
      prefs,
      extraOverrides: [
        memoryProfileRegistryProvider.overrideWithValue(
          _fastLearningProfileRegistry,
        ),
      ],
    );

    final review = container.read(bookmarkReviewProvider.notifier);
    BookmarkReviewState state() => container.read(bookmarkReviewProvider);
    String details() {
      final current = state();
      final logs = nextLogs();
      final recent = logs.length <= 8 ? logs : logs.sublist(logs.length - 8);
      return '当前卡=${current.currentCard?.memorySubjectId} '
          '文本=${current.currentCard?.sentence.text} '
          'face=${current.face.name} '
          '提交中=${current.isSubmittingRating} '
          '预览就绪=${current.preview != null} '
          'remaining=${current.remainingCount}/初始=${current.initialTotal} '
          '完成摘要=${current.completionSummary != null}\n'
          '最近选卡日志：\n${recent.join('\n')}';
    }

    addTearDown(
      () => h1CleanupReviewSession(
        tester,
        review.disposeSession,
        reason: '收藏句复习会话收尾',
      ),
    );

    /// 在当前卡片上翻面并评分，等待下一张卡就绪。
    Future<void> rate(String rating) async {
      final reveal = find.byKey(const Key('bookmark-review-reveal-zone'));
      await h1WaitFor(tester, reveal, reason: '应显示可翻面的正面', details: details);
      await h1PumpFrames(tester, rounds: 2);
      await tester.tap(reveal);
      final button = find.byKey(Key('flashcard-rating-$rating'));
      await h1WaitFor(tester, button, reason: '翻面后应显示评分按钮', details: details);
      await h1PumpUntil(
        tester,
        () =>
            state().face == BookmarkReviewFace.back &&
            state().preview != null &&
            !state().isSubmittingRating,
        reason: '翻面后应完成评分预览',
        details: details,
      );
      final beforeNext = nextLogs().length;
      await tester.tap(button);
      await h1PumpUntil(
        tester,
        () =>
            nextLogs().length > beforeNext &&
            !state().isSubmittingRating &&
            state().face == BookmarkReviewFace.front,
        reason: '评分后应进入下一张卡（$rating）',
        details: details,
      );
      expect(tester.takeException(), isNull);
    }

    /// 等待指定收藏句的调度到期；轮询真实到期条件而不是固定 sleep。
    Future<void> waitUntilRetryDue(String subjectId) async {
      await h1PumpUntilValue<DateTime>(
        tester,
        () async {
          final rows =
              await (database.select(database.memorySchedules)..where(
                    (row) =>
                        row.namespace.equals(kSavedSentenceNamespace) &
                        row.subjectId.equals(subjectId),
                  ))
                  .get();
          if (rows.isEmpty) {
            throw StateError('收藏句 $subjectId 缺少调度快照');
          }
          return rows.first.dueAt.toUtc();
        },
        // drift 默认按秒存储 DateTime：内存中的重试到期时间可能比库里的
        // dueAt 晚不足 1 秒，多等 1 秒再翻下一张，确保评 b 时 a 已真正到期。
        (dueAt) => DateTime.now().toUtc().isAfter(
          dueAt.add(const Duration(milliseconds: 1050)),
        ),
        reason: '收藏句 $subjectId 的重试卡应到期',
        timeout: const Duration(seconds: 15),
        details: (dueAt) =>
            'subject=$subjectId dueAt=${dueAt?.toIso8601String()} '
            'now=${DateTime.now().toUtc().toIso8601String()}',
      );
    }

    await h1RunBounded(tester, review.initialize, reason: '收藏句复习初始化');
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const BookmarkReviewScreen()),
      ),
    );
    await h1WaitFor(
      tester,
      find.byKey(const Key('bookmark-review-reveal-zone')),
      reason: '进入复习后应显示正面卡片',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 4);
    await h1PumpUntil(
      tester,
      () =>
          state().initialTotal == 3 &&
          nextLogs().isNotEmpty &&
          AppLogger.instance.entries.any(
            (entry) => entry.message.contains(
              'retryPolicy=learnAheadMinutes=20 prioritizeDueRetries=true',
            ),
          ),
      reason: '默认应为提前 20 分钟、开启插队并加载 3 张卡',
      details: details,
    );
    expect(state().initialTotal, 3);
    expect(lastNext(), 'pending:saved_sentence:s-a');
    expect(
      AppLogger.instance.entries.any(
        (entry) => entry.message.contains(
          'retryPolicy=learnAheadMinutes=20 prioritizeDueRetries=true',
        ),
      ),
      isTrue,
      reason: '默认应为提前 20 分钟、开启插队',
    );

    // 设置面板显示默认 20 分钟。
    await tester.tap(find.byKey(const Key('bookmark-review-settings')));
    final learnAhead = find.byKey(const Key('favorite-review-learn-ahead'));
    await h1WaitFor(
      tester,
      learnAhead,
      reason: '设置面板应显示提前学习选项',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 2);
    await tester.ensureVisible(learnAhead);
    await h1PumpFrames(tester, rounds: 2);
    expect(
      find.descendant(of: learnAhead, matching: find.text('20 分钟')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('bookmark-review-settings-close')));
    await h1WaitForAbsent(
      tester,
      learnAhead,
      reason: '设置面板应关闭',
      details: details,
    );

    // a 听不懂 → b；等 a 到期后评 b，a 插队到 c 之前。
    await rate('again');
    expect(lastNext(), 'pending:saved_sentence:s-b');
    await waitUntilRetryDue('s-a');
    await rate('good');
    expect(lastNext(), 'dueRetry:saved_sentence:s-a');
    await rate('good');
    expect(lastNext(), 'pending:saved_sentence:s-c');
    await rate('good');
    expect(lastNext(), startsWith('none:'));
    expect(state().completionSummary, isNotNull);

    // 设置面板改为 2 分钟；插队开关在开发者选项，这里直接写共用设置。
    await h1RunBounded(tester, review.disposeSession, reason: '退出第一段收藏句复习');
    Navigator.of(tester.element(find.byType(BookmarkReviewScreen))).pop();
    await h1WaitForAbsent(
      tester,
      find.byType(BookmarkReviewScreen),
      reason: '退出后应关闭复习页',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 2);
    await h1RunBounded(tester, () async {
      await database.delete(database.memorySchedules).go();
      await database.delete(database.memoryReviewEvents).go();
      final scheduler = schedulerContainer().read(memorySchedulerProvider);
      final now = DateTime.now();
      for (final (id, minutesAgo) in [('a', 3), ('b', 2), ('c', 1)]) {
        await scheduler.ensureSchedule(
          EnsureMemoryScheduleCommand(
            subject: MemorySubjectRef(
              namespace: kSavedSentenceNamespace,
              subjectId: 's-$id',
            ),
            profile: kFsrsDefaultProfileRef,
            occurredAt: now.subtract(Duration(minutes: minutesAgo)),
          ),
        );
      }
    }, reason: '重置收藏句调度快照');
    final settings = container.read(favoriteReviewSettingsProvider);
    await h1RunBounded(
      tester,
      () => container
          .read(favoriteReviewSettingsProvider.notifier)
          .update(settings.copyWith(shouldPrioritizeDueRetries: false)),
      reason: '关闭重试卡插队',
    );
    AppLogger.instance.clear();
    await h1RunBounded(tester, review.initialize, reason: '重新初始化收藏句复习');
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const BookmarkReviewScreen()),
      ),
    );
    await h1WaitFor(
      tester,
      find.byKey(const Key('bookmark-review-reveal-zone')),
      reason: '重新进入复习后应显示正面卡片',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 4);
    await tester.tap(find.byKey(const Key('bookmark-review-settings')));
    await h1WaitFor(
      tester,
      learnAhead,
      reason: '设置面板应显示提前学习选项',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 2);
    await tester.ensureVisible(learnAhead);
    await h1PumpFrames(tester, rounds: 2);
    await tester.tap(learnAhead);
    await h1WaitFor(
      tester,
      find.text('2 分钟'),
      reason: '提前学习下拉应显示 2 分钟选项',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 4);
    await tester.tap(find.text('2 分钟').last);
    await h1PumpUntil(
      tester,
      () =>
          container.read(favoriteReviewSettingsProvider).learnAheadMinutes == 2,
      reason: '提前学习应更新为 2 分钟',
      details: details,
    );
    // 等下拉菜单关闭动画结束，避免关闭按钮被菜单遮罩挡住。
    await h1PumpFrames(tester, rounds: 4);
    await tester.tap(find.byKey(const Key('bookmark-review-settings-close')));
    await h1WaitForAbsent(
      tester,
      learnAhead,
      reason: '设置面板应关闭',
      details: details,
    );
    final savedJson = await h1PumpUntilValue<String>(
      tester,
      () async => prefs.getString('favorite_review_settings_v1') ?? '',
      (raw) {
        if (raw.isEmpty) return false;
        final decoded = jsonDecode(raw) as Map<String, Object?>;
        return decoded['learnAheadMinutes'] == 2 &&
            decoded['prioritizeDueRetries'] == false;
      },
      reason: '复习设置应写入偏好',
      details: (raw) => 'favorite_review_settings=${raw ?? ''}',
    );
    final saved = jsonDecode(savedJson) as Map<String, Object?>;
    expect(saved['learnAheadMinutes'], 2);
    expect(saved['prioritizeDueRetries'], isFalse);

    // 设置在会话开始时读取：重新进入复习后生效。
    await h1RunBounded(tester, review.disposeSession, reason: '退出第二段收藏句复习');
    AppLogger.instance.clear();
    await h1RunBounded(tester, review.initialize, reason: '重新初始化收藏句复习');
    await h1PumpUntil(
      tester,
      () =>
          state().initialTotal == 3 &&
          nextLogs().isNotEmpty &&
          AppLogger.instance.entries.any(
            (entry) => entry.message.contains(
              'retryPolicy=learnAheadMinutes=2 prioritizeDueRetries=false',
            ),
          ),
      reason: '重新进入复习应读取 2 分钟、不插队的重试设置',
      details: details,
    );
    expect(
      AppLogger.instance.entries.any(
        (entry) => entry.message.contains(
          'retryPolicy=learnAheadMinutes=2 prioritizeDueRetries=false',
        ),
      ),
      isTrue,
    );
    expect(lastNext(), 'pending:saved_sentence:s-a');

    // 旧行为：a 到期后仍排在 b、c 之后；普通卡用尽时 a 已到期，在窗口内出现。
    await rate('again');
    expect(lastNext(), 'pending:saved_sentence:s-b');
    await waitUntilRetryDue('s-a');
    await rate('good');
    expect(lastNext(), 'pending:saved_sentence:s-c');
    await rate('good');
    expect(lastNext(), 'learnAheadRetry:saved_sentence:s-a');
    await rate('good');
    expect(lastNext(), startsWith('none:'));

    await h1RunBounded(tester, review.disposeSession, reason: '退出收藏句复习');
    await h1PumpFrames(tester, rounds: 2);
  });

  testWidgets('收藏词汇：共用设置装配出队规则，普通卡用尽后提前展示窗口内的重试卡', (tester) async {
    await h1RunBounded(
      tester,
      seedWords,
      reason: '写入收藏词汇与调度数据',
      timeout: const Duration(seconds: 30),
    );
    final prefs = await preparePrefs(const {});
    final container = await pumpHost(tester, prefs);

    final review = container.read(favoriteVocabularyReviewProvider.notifier);
    FavoriteVocabularyReviewState state() =>
        container.read(favoriteVocabularyReviewProvider);
    String details() {
      final current = state();
      final logs = nextLogs();
      final recent = logs.length <= 8 ? logs : logs.sublist(logs.length - 8);
      return '当前卡=${current.currentCard?.memorySubjectId} '
          'face=${current.face.name} '
          '提交中=${current.isSubmittingRating} '
          '预览就绪=${current.preview != null} '
          'remaining=${current.remainingCount}/初始=${current.initialTotal} '
          '完成摘要=${current.completionSummary != null}\n'
          '最近选卡日志：\n${recent.join('\n')}';
    }

    addTearDown(
      () => h1CleanupReviewSession(
        tester,
        review.disposeSession,
        reason: '收藏词汇复习会话收尾',
      ),
    );

    Future<void> rate(String rating) async {
      final reveal = find.byKey(
        const Key('favorite-vocabulary-review-reveal-zone'),
      );
      await h1WaitFor(tester, reveal, reason: '应显示可翻面的正面', details: details);
      await h1PumpFrames(tester, rounds: 2);
      await tester.tap(reveal);
      final button = find.byKey(Key('flashcard-rating-$rating'));
      await h1WaitFor(tester, button, reason: '翻面后应显示评分按钮', details: details);
      await h1PumpUntil(
        tester,
        () =>
            state().face == FavoriteVocabularyReviewFace.back &&
            state().preview != null &&
            !state().isSubmittingRating,
        reason: '翻面后应完成评分预览',
        details: details,
      );
      final beforeNext = nextLogs().length;
      await tester.tap(button);
      await h1PumpUntil(
        tester,
        () =>
            nextLogs().length > beforeNext &&
            !state().isSubmittingRating &&
            state().face == FavoriteVocabularyReviewFace.front,
        reason: '评分后应进入下一张卡（$rating）',
        details: details,
      );
      expect(tester.takeException(), isNull);
    }

    await h1RunBounded(tester, review.initialize, reason: '收藏词汇复习初始化');
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const FavoriteVocabularyReviewScreen(),
        ),
      ),
    );
    await h1WaitFor(
      tester,
      find.byKey(const Key('favorite-vocabulary-review-reveal-zone')),
      reason: '进入词汇复习后应显示正面卡片',
      details: details,
    );
    await h1PumpFrames(tester, rounds: 4);
    await h1PumpUntil(
      tester,
      () =>
          nextLogs().isNotEmpty &&
          state().currentCard != null &&
          AppLogger.instance.entries.any(
            (entry) => entry.message.contains(
              'retryPolicy=learnAheadMinutes=20 prioritizeDueRetries=true',
            ),
          ),
      reason: '收藏词汇复习应读取共用默认重试策略',
      details: details,
    );
    expect(
      AppLogger.instance.entries.any(
        (entry) => entry.message.contains(
          'retryPolicy=learnAheadMinutes=20 prioritizeDueRetries=true',
        ),
      ),
      isTrue,
    );
    expect(lastNext(), 'pending:saved_word_or_phrase:w-alpha');

    await rate('again');
    expect(lastNext(), 'pending:saved_word_or_phrase:w-bravo');
    // 重试卡 1 分钟后才到期：不插队，但普通卡用尽后在 20 分钟窗口内提前出现。
    await rate('good');
    expect(lastNext(), 'learnAheadRetry:saved_word_or_phrase:w-alpha');
    await rate('good');
    expect(lastNext(), startsWith('none:'));
    expect(
      container.read(favoriteVocabularyReviewProvider).completionSummary,
      isNotNull,
    );

    await h1RunBounded(tester, review.disposeSession, reason: '退出收藏词汇复习');
    await h1PumpFrames(tester, rounds: 2);
  });
}
