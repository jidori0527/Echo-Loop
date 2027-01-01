import 'features/mini_player/providers/mini_player_provider.dart';
import 'features/mini_player/services/mini_window_service.dart';
import 'features/mini_player/widgets/mini_player_host.dart';
import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import 'l10n/app_localizations.dart';
import 'utils/time_format.dart';
import 'utils/echo_loop_scroll_behavior.dart';
import 'database/app_database.dart';
import 'database/providers.dart';
import 'config/client_distribution.dart';
import 'providers/package_info_provider.dart';
import 'providers/download_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/startup_bootstrap_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'providers/review_reminder_provider.dart';
import 'services/notification_tap_router_bridge.dart';
import 'analytics/analytics_providers.dart';
import 'analytics/analytics_service.dart';
import 'analytics/models/event_names.dart';
import 'providers/learning_settings_provider.dart';
import 'providers/intensive_listen_prefs_provider.dart';
import 'providers/blind_listen_prefs_provider.dart';
import 'providers/retell_prefs_provider.dart';
import 'providers/difficult_practice_prefs_provider.dart';
import 'providers/new_user_guide_provider.dart';
import 'services/app_logger.dart';
import 'services/app_window_service.dart';
import 'services/startup_trace.dart';
import 'services/app_update_migration.dart';
import 'services/custom_ai_config.dart';
import 'services/media_kit_debug_initializer.dart';
import 'services/user_id_service.dart';
import 'widgets/app_notice_presenter.dart';
import 'widgets/daily_goal_check_in_presenter.dart';
import 'widgets/app_startup_gate.dart';
import 'features/onboarding_survey/data/onboarding_survey_storage.dart';
import 'features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'features/remote_config/remote_config_providers.dart';
import 'features/remote_config/remote_config_service.dart';
import 'features/user_region/user_region_providers.dart';
import 'features/user_region/user_region_bootstrapper.dart';

void main() async {
  final startupTrace = StartupTrace();
  registerStartupTrace(startupTrace);
  startupTrace.mark('dart_main_enter');
  WidgetsFlutterBinding.ensureInitialized();
  startupTrace.mark('flutter_binding_ready');
  final appWindowActivator = WindowManagerAppWindowActivator();
  await appWindowActivator.initialize();
  if (isMiniPlayerSupported) {
    await WindowManagerMiniWindowService().ensureMainWindow();
  }
  startupTrace.runSync('timeago_initialize', initTimeago);

  final packageInfo = await startupTrace.run(
    'package_info',
    PackageInfo.fromPlatform,
  );

  final prefs = await startupTrace.run(
    'shared_preferences',
    SharedPreferences.getInstance,
  );
  // SecureStorage 在新装设备上可能较慢。立即并行启动匿名 ID 初始化，但不能让它
  // 阻塞首帧；完成后再作为本地分析事件属性登记。
  final anonymousIdReady = startUserIdService(prefs);
  // 自定义 AI 配置（SecureStorage）：同样不阻塞首帧，AI 请求前即已就绪。
  unawaited(CustomAiConfigStore.load());
  final analyticsService = await startupTrace.run(
    'analytics_initialize',
    () => initializeAnalyticsWithFallback(prefs),
  );
  final distribution = clientDistribution;
  if (distribution != null) {
    try {
      await analyticsService.setUserProperty(
        UserProperties.installSource,
        distribution.headerValue,
      );
    } catch (error, stackTrace) {
      AppLogger.log('Analytics', 'install source registration failed: $error');
      AppLogger.log('Analytics', stackTrace.toString());
    }
  }
  unawaited(_registerAnonymousIdWhenReady(anonymousIdReady, analyticsService));
  await runAppUpdateMigrations(prefs);
  // 德语版关闭演示模式：上游 demo DB 是英文内容，德语版不再加载。
  const isDemoMode = false;

  // 远程配置：启动期只同步读取本地缓存/默认值，不触发网络请求。
  final initialRemoteConfig = RemoteConfigService.create(
    prefs: prefs,
    appVersion: packageInfo.version,
  ).loadInitialFromCache();

  final isFirstLaunch = !(prefs.getBool('first_launch_done') ?? false);
  if (isFirstLaunch) {
    await startupTrace.run(
      'first_launch_marker_write',
      () => prefs.setBool('first_launch_done', true),
    );
  }

  final onboardingCompleted = OnboardingSurveyStorage.readIsCompletedSync(
    prefs,
  );

  final initialLearningSettings = LearningSettings.fromPrefsSync(
    prefs,
    defaults: initialRemoteConfig.defaultSettings.learning,
  );

  final initialIntensiveListenPrefs = intensiveListenPrefsFromPrefsSync(prefs);
  final initialBlindListenPrefs = blindListenPrefsFromPrefsSync(prefs);
  final initialRetellPrefs = retellPrefsFromPrefsSync(prefs);
  final initialDifficultPracticePrefs = difficultPracticePrefsFromPrefsSync(
    prefs,
  );

  final initialUiLocale = readInitialUiLocaleSync(prefs);
  final initialAiTranscriptionAutoMergeEnabled =
      readInitialAiTranscriptionAutoMergeEnabledSync(prefs);

  const dbFileName = 'echo_loop.db';
  final database = AppDatabase(openConnectionWithName(dbFileName));
  initAppDatabase(database);
  startupTrace.mark(
    'database_instance_registered',
    fields: {'demoMode': isDemoMode},
  );

  startupTrace.mark('run_app_invoked');
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        analyticsServiceProvider.overrideWithValue(analyticsService),
        packageInfoProvider.overrideWithValue(packageInfo),
        isFirstLaunchProvider.overrideWithValue(isFirstLaunch),
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialOnboardingCompletedProvider.overrideWithValue(onboardingCompleted),
        initialLearningSettingsProvider.overrideWithValue(
          initialLearningSettings,
        ),
        initialIntensiveListenPrefsProvider.overrideWithValue(
          initialIntensiveListenPrefs,
        ),
        initialBlindListenPrefsProvider.overrideWithValue(initialBlindListenPrefs),
        initialRetellPrefsProvider.overrideWithValue(initialRetellPrefs),
        initialDifficultPracticePrefsProvider.overrideWithValue(
          initialDifficultPracticePrefs,
        ),
        initialUiLocaleProvider.overrideWithValue(initialUiLocale),
        initialAiTranscriptionAutoMergeEnabledProvider.overrideWithValue(
          initialAiTranscriptionAutoMergeEnabled,
        ),
        initialRemoteConfigProvider.overrideWithValue(initialRemoteConfig),
        startupDemoModeProvider.overrideWithValue(isDemoMode),
      ],
      child: EchoLoopApp(windowActivator: appWindowActivator),
    ),
  );
}

/// 匿名 ID 是本地分析事件的附加属性，迟到不得阻塞首帧。
Future<void> _registerAnonymousIdWhenReady(
  Future<String> anonymousIdReady,
  AnalyticsService analyticsService,
) async {
  try {
    final anonymousId = await anonymousIdReady;
    await analyticsService.registerSuperProperties({
      'app_anonymous_id': anonymousId,
    });
  } catch (error, stackTrace) {
    AppLogger.log('Analytics', 'anonymous ID initialization failed: $error');
    AppLogger.log('Analytics', stackTrace.toString());
  }
}

class EchoLoopApp extends ConsumerStatefulWidget {
  const EchoLoopApp({super.key, this.windowActivator});

  final AppWindowActivator? windowActivator;

  @override
  ConsumerState<EchoLoopApp> createState() => _EchoLoopAppState();
}

class _EchoLoopAppState extends ConsumerState<EchoLoopApp>
    with WidgetsBindingObserver {
  StreamSubscription<NotificationIntent>? _intentSubscription;
  ProviderSubscription<AsyncValue<StartupReport>>? _localStartupSubscription;
  ProviderSubscription<AsyncValue<UserRegionBootstrapResult>>?
  _userRegionStartupSubscription;
  late final ShowcaseView _showcase;
  bool _hasLoggedRouterCreated = false;
  bool _didStartLocalEffects = false;

  @override
  void initState() {
    super.initState();
    activeStartupTrace?.mark('app_widget_init_state');
    _localStartupSubscription = ref.listenManual<AsyncValue<StartupReport>>(
      localStartupProvider,
      (_, next) {
        if (next.hasValue) unawaited(_startAfterLocalDataReady());
      },
      fireImmediately: true,
    );
    _userRegionStartupSubscription = ref
        .listenManual<AsyncValue<UserRegionBootstrapResult>>(
          userRegionBootstrapProvider,
          (_, next) {
            final result = next.value;
            if (result == null) return;
            ref
                .read(remoteConfigProvider.notifier)
                .adoptStartupConfig(result.remoteConfig);
            unawaited(_startAfterLocalDataReady());
          },
          fireImmediately: true,
        );

    WidgetsBinding.instance.addObserver(this);

    // 新手引导 showcase 控制器全局注册。
    _showcase = ShowcaseView.register(
      enableAutoScroll: true,
      onFinish: GuideShowcaseBus.fireEnd,
      onDismiss: (_) => GuideShowcaseBus.fireEnd(),
    );
  }

  /// 依次启动所有不属于首帧关键路径的本地预热任务。
  Future<void> _startAfterLocalDataReady() async {
    if (!mounted || _didStartLocalEffects) return;
    if (!ref.read(localStartupProvider).hasValue ||
        !ref.read(userRegionBootstrapProvider).hasValue) {
      return;
    }
    _didStartLocalEffects = true;
    activeStartupTrace?.mark('main_navigation_released');

    // 下载注册表和媒体预热都可能访问文件系统，统一放到首帧后。
    unawaited(startRegisteredDownloads(ref));
    _scheduleMediaKitPrewarm();

    final bridge = ref.read(notificationTapRouterBridgeProvider);
    _intentSubscription = bridge.intents.listen(_handleNotificationIntent);
    final pendingIntent = bridge.takePendingIntent();
    if (pendingIntent != null) _handleNotificationIntent(pendingIntent);
  }

  /// 业务内容提交后再预热，不让原生播放器依赖阻塞进入学习页。
  void _scheduleMediaKitPrewarm() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        Future<void>(() {
          activeStartupTrace?.runSync(
            'media_kit_initialize',
            ensureMediaKitInitialized,
          );
        }).catchError((Object _) {}),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _intentSubscription?.cancel();
    _localStartupSubscription?.close();
    _userRegionStartupSubscription?.close();
    _showcase.unregister();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    activeStartupTrace?.mark(
      'app_lifecycle_changed',
      fields: {'state': state.name},
    );
    AppLogger.log('Lifecycle', 'state=${state.name}');
  }

  void _handleNotificationIntent(NotificationIntent intent) {
    if (!mounted) return;
    switch (intent) {
      case OpenStudyTasks():
        ref.read(appRouterProvider).go(AppRoutes.study);
      case OpenFavorites():
        ref.read(appRouterProvider).go(AppRoutes.favorites);
      case OpenAudioLearningPlan(:final audioId):
        final router = ref.read(appRouterProvider);
        router.go(AppRoutes.study);
        router.push(AppRoutes.audioLearningPlan(audioId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(appRouterProvider);
    if (!_hasLoggedRouterCreated) {
      _hasLoggedRouterCreated = true;
      activeStartupTrace?.mark('router_created');
    }

    return MaterialApp.router(
      title: 'Echo Loop',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const EchoLoopScrollBehavior(),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: const [Locale('en'), Locale('zh', 'CN'), Locale('th')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => MiniPlayerHost(
        child: DailyGoalCheckInPresenter(
          child: AppStartupGate(
            child: AppNoticePresenter(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
