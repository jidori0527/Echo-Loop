/// 引导问卷末页答案摘要、权限选择与自适应布局测试。
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:echo_loop/features/onboarding_survey/data/onboarding_survey_storage.dart';
import 'package:echo_loop/features/onboarding_survey/data/user_onboarding_sync_service.dart';
import 'package:echo_loop/features/onboarding_survey/models/onboarding_question.dart';
import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'package:echo_loop/features/onboarding_survey/providers/user_onboarding_sync_provider.dart';
import 'package:echo_loop/features/onboarding_survey/screens/onboarding_survey_screen.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/providers/notification_permission_provider.dart';
import 'package:echo_loop/router/app_router.dart';
import 'package:echo_loop/services/notification_permission_reporter.dart';
import 'package:echo_loop/services/speech_permission_service.dart';
import 'package:echo_loop/theme/app_theme.dart';

import '../../../helpers/mock_providers.dart';

class _NoopOnboardingSync implements OnboardingSync {
  @override
  Future<void> onAppResumed() async {}

  @override
  Future<void> onLocalAnswersChanged() async {}

  @override
  Future<void> onSessionChanged({required bool isSignedIn}) async {}
}

class _FakeNotificationReporter implements NotificationPermissionReporter {
  _FakeNotificationReporter({this.grant = true, this.throwOnRequest = false});

  bool grant;
  bool throwOnRequest;
  int requestCount = 0;

  @override
  bool get isSupported => true;

  @override
  Future<NotificationAuthorization> getAuthorizationStatus() async => grant
      ? NotificationAuthorization.authorized
      : NotificationAuthorization.denied;

  @override
  Future<bool> requestAuthorization() async {
    requestCount += 1;
    if (throwOnRequest) throw StateError('notification request failed');
    return grant;
  }

  @override
  Future<void> openSettings() async {}
}

class _FakeSpeechPermissionService implements SpeechPermissionService {
  _FakeSpeechPermissionService({
    this.micStatus = SpeechPracticePermissionStatus.granted,
    this.throwOnRequest = false,
  });

  final SpeechPracticePermissionStatus micStatus;
  bool throwOnRequest;
  int requestCount = 0;

  @override
  bool get isSupported => true;

  @override
  Future<SpeechPracticePermissionState> getStatus() async =>
      SpeechPracticePermissionState(
        microphone: micStatus,
        speech: SpeechPracticePermissionStatus.granted,
      );

  @override
  Future<SpeechPracticePermissionState> request() async {
    requestCount += 1;
    if (throwOnRequest) throw StateError('speech request failed');
    return SpeechPracticePermissionState(
      microphone: micStatus,
      speech: SpeechPracticePermissionStatus.granted,
    );
  }

  @override
  Future<void> openAppSettings() async {}
}

Widget _wrap({
  required SharedPreferences prefs,
  required _FakeNotificationReporter notificationReporter,
  required _FakeSpeechPermissionService speechPermissionService,
  Locale locale = const Locale('zh', 'CN'),
  bool initialOnboardingCompleted = false,
  bool startAtStudy = false,
}) {
  final router = GoRouter(
    initialLocation: startAtStudy
        ? AppRoutes.study
        : AppRoutes.onboardingSurvey,
    redirect: (context, state) {
      final path = state.uri.path;
      if (path == AppRoutes.onboardingSurvey) return null;
      if (!OnboardingSurveyStorage(prefs).isCompleted) {
        return AppRoutes.onboardingSurvey;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboardingSurvey,
        builder: (_, __) => const OnboardingSurveyScreen(),
      ),
      GoRoute(
        path: AppRoutes.study,
        builder: (_, __) => const Scaffold(body: Text('STUDY_PLACEHOLDER')),
      ),
    ],
  );

  return ProviderScope(
    overrides: dedupeOverrides([
      sharedPreferencesProvider.overrideWithValue(prefs),
      initialOnboardingCompletedProvider.overrideWithValue(
        initialOnboardingCompleted,
      ),
      onboardingSyncProvider.overrideWithValue(_NoopOnboardingSync()),
      analyticsOverride(),
      notificationPermissionReporterProvider.overrideWithValue(
        notificationReporter,
      ),
      speechPermissionServiceProvider.overrideWithValue(
        speechPermissionService,
      ),
    ]),
    child: MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      supportedLocales: const [Locale('zh', 'CN'), Locale('en'), Locale('th')],
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}

Future<void> _pick(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle(const Duration(milliseconds: 600));
}

bool _switchValue(WidgetTester tester, String key) {
  return tester.widget<SwitchListTile>(find.byKey(ValueKey(key))).value;
}

Future<void> _tapSwitch(WidgetTester tester, String key) async {
  final tile = find.byKey(ValueKey(key));
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(find.descendant(of: tile, matching: find.byType(Switch)));
  await tester.pump();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('摘要页展示可核对的答案摘要，并可返回对应题目修改', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 20 分钟');
    await _pick(tester, '小红书');

    expect(find.text('你的选择'), findsOneWidget);
    expect(find.text('学习目标'), findsOneWidget);
    expect(find.text('工作沟通'), findsOneWidget);
    expect(find.text('每日练习'), findsOneWidget);
    expect(find.text('约 20 分钟'), findsOneWidget);
    expect(find.text('来源'), findsOneWidget);
    expect(find.text('小红书'), findsOneWidget);
    expect(find.text('考试类型'), findsNothing);

    final editSource = find.byKey(
      const ValueKey('onboarding_summary_edit_referral_source'),
    );
    await tester.ensureVisible(editSource);
    await tester.tap(editSource);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你是从哪里知道我们的？'), findsOneWidget);

    await _pick(tester, '微信');
    expect(find.text('你的选择'), findsOneWidget);
    expect(find.text('微信'), findsOneWidget);
    expect(find.text('小红书'), findsNothing);
  });

  testWidgets('考试分支摘要展示考试类型', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '应对考试');
    await _pick(tester, 'DSD I/II');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '应用商店');

    expect(find.text('考试类型'), findsOneWidget);
    expect(find.text('DSD I/II'), findsOneWidget);
    expect(find.text('应对考试'), findsOneWidget);
    expect(find.text('约 10 分钟'), findsOneWidget);
    expect(find.text('应用商店'), findsOneWidget);
  });

  testWidgets('其他来源明确标为选填，可留空继续，且保持 50 字上限', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '其他');

    expect(find.textContaining('选填'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(
      field.maxLength,
      OnboardingReferralSource.referralOtherTextMaxLength,
    );
    expect(field.maxLength, 50);

    await tester.ensureVisible(find.widgetWithText(FilledButton, '继续'));
    await tester.tap(find.widgetWithText(FilledButton, '继续'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你的选择'), findsOneWidget);
    expect(find.text('其他'), findsOneWidget);

    final editSource = find.byKey(
      const ValueKey('onboarding_summary_edit_referral_source'),
    );
    await tester.ensureVisible(editSource);
    await tester.tap(editSource);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你是从哪里知道我们的？'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'a' * 60);
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text.length,
      50,
    );

    await tester.ensureVisible(find.widgetWithText(FilledButton, '继续'));
    await tester.tap(find.widgetWithText(FilledButton, '继续'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.textContaining('a' * 50), findsOneWidget);
    expect(find.textContaining('a' * 51), findsNothing);

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    final answers = OnboardingSurveyStorage(prefs).loadAnswers();
    expect(answers?.referralSource, OnboardingReferralSource.other);
    expect(answers?.referralOtherText, 'a' * 50);
  });

  testWidgets('权限开关默认开启，返回重选保留状态，关闭项不请求', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final reporter = _FakeNotificationReporter();
    final speech = _FakeSpeechPermissionService();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: reporter,
        speechPermissionService: speech,
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 20 分钟');
    await _pick(tester, '小红书');

    expect(find.byType(Switch), findsNWidgets(2));
    expect(
      _switchValue(tester, 'onboarding_permission_notification_switch'),
      isTrue,
    );
    expect(
      _switchValue(tester, 'onboarding_permission_microphone_switch'),
      isTrue,
    );
    expect(find.text('关闭后不会立即请求，可稍后在设置中开启'), findsOneWidget);

    await _tapSwitch(tester, 'onboarding_permission_microphone_switch');
    expect(
      _switchValue(tester, 'onboarding_permission_microphone_switch'),
      isFalse,
    );

    await tester.tap(find.text('上一步'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你是从哪里知道我们的？'), findsOneWidget);
    await _pick(tester, '小红书');

    expect(find.text('你的选择'), findsOneWidget);
    expect(
      _switchValue(tester, 'onboarding_permission_notification_switch'),
      isTrue,
    );
    expect(
      _switchValue(tester, 'onboarding_permission_microphone_switch'),
      isFalse,
    );

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(reporter.requestCount, 1);
    expect(speech.requestCount, 0);
  });

  testWidgets('两项权限都关闭时不请求，仍可完成问卷', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final reporter = _FakeNotificationReporter();
    final speech = _FakeSpeechPermissionService();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: reporter,
        speechPermissionService: speech,
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '朋友推荐');

    await _tapSwitch(tester, 'onboarding_permission_notification_switch');
    await _tapSwitch(tester, 'onboarding_permission_microphone_switch');

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(reporter.requestCount, 0);
    expect(speech.requestCount, 0);
    expect(OnboardingSurveyStorage(prefs).isCompleted, isTrue);
  });

  testWidgets('仅开启录音权限时只请求录音', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final reporter = _FakeNotificationReporter();
    final speech = _FakeSpeechPermissionService();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: reporter,
        speechPermissionService: speech,
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '朋友推荐');

    await _tapSwitch(tester, 'onboarding_permission_notification_switch');
    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(reporter.requestCount, 0);
    expect(speech.requestCount, 1);
  });

  testWidgets('用户拒绝权限仍能继续进入学习页', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final reporter = _FakeNotificationReporter(grant: false);
    final speech = _FakeSpeechPermissionService(
      micStatus: SpeechPracticePermissionStatus.denied,
    );
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: reporter,
        speechPermissionService: speech,
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '朋友推荐');

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(reporter.requestCount, 1);
    expect(speech.requestCount, 1);
    expect(OnboardingSurveyStorage(prefs).isCompleted, isTrue);
  });

  testWidgets('权限请求异常时仍能继续进入学习页', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final reporter = _FakeNotificationReporter(throwOnRequest: true);
    final speech = _FakeSpeechPermissionService(throwOnRequest: true);
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: reporter,
        speechPermissionService: speech,
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '朋友推荐');

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(reporter.requestCount, 1);
    expect(speech.requestCount, 1);
    expect(OnboardingSurveyStorage(prefs).isCompleted, isTrue);
  });

  testWidgets('从摘要返回修改目标后重选，摘要更新且开关状态保留', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '朋友推荐');
    await _tapSwitch(tester, 'onboarding_permission_microphone_switch');

    final editGoal = find.byKey(const ValueKey('onboarding_summary_edit_goal'));
    await tester.ensureVisible(editGoal);
    await tester.tap(editGoal);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你练习德语听说的主要目标是什么？'), findsOneWidget);

    await _pick(tester, '应对考试');
    await _pick(tester, 'DSD I/II');
    await _pick(tester, '30 分钟以上');
    await _pick(tester, '应用商店');

    expect(find.text('考试类型'), findsOneWidget);
    expect(find.text('DSD I/II'), findsOneWidget);
    expect(find.text('应对考试'), findsOneWidget);
    expect(find.text('30 分钟以上'), findsOneWidget);
    expect(find.text('应用商店'), findsOneWidget);
    expect(
      _switchValue(tester, 'onboarding_permission_notification_switch'),
      isTrue,
    );
    expect(
      _switchValue(tester, 'onboarding_permission_microphone_switch'),
      isFalse,
    );
  });

  testWidgets('完成问卷后模拟重启：直接进入学习页且不重复请求权限', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final reporter = _FakeNotificationReporter();
    final speech = _FakeSpeechPermissionService();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: reporter,
        speechPermissionService: speech,
      ),
    );
    await tester.pumpAndSettle();

    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '朋友推荐');
    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(reporter.requestCount, 1);
    expect(speech.requestCount, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final restartedReporter = _FakeNotificationReporter();
    final restartedSpeech = _FakeSpeechPermissionService();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: restartedReporter,
        speechPermissionService: restartedSpeech,
        initialOnboardingCompleted: true,
        startAtStudy: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
    expect(find.text('你练习德语听说的主要目标是什么？'), findsNothing);
    expect(restartedReporter.requestCount, 0);
    expect(restartedSpeech.requestCount, 0);
    final saved = OnboardingSurveyStorage(prefs).loadAnswers();
    expect(saved?.goal, OnboardingGoal.work);
    expect(saved?.dailyMinutes, OnboardingDailyMinutes.m10);
    expect(saved?.referralSource, OnboardingReferralSource.friend);
  });

  testWidgets('英文与泰语界面展示本地化答案摘要与权限提示', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await _pick(tester, 'Daily conversation');
    await _pick(tester, 'About 10 minutes');
    await _pick(tester, 'Reddit');

    expect(find.text('Your answers'), findsOneWidget);
    expect(find.text('Goal'), findsOneWidget);
    expect(find.text('Daily conversation'), findsOneWidget);
    expect(find.text('Daily practice'), findsOneWidget);
    expect(find.text('About 10 minutes'), findsOneWidget);
    expect(find.text('Source'), findsOneWidget);
    expect(find.text('Reddit'), findsOneWidget);
    expect(find.text('Exam'), findsNothing);
    expect(find.text('Edit'), findsWidgets);
    expect(
      find.text(
        "Turned-off permissions aren't requested now; you can enable them later in Settings.",
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final thPrefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: thPrefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
        locale: const Locale('th'),
      ),
    );
    await tester.pumpAndSettle();
    await _pick(tester, 'บทสนทนาในชีวิตประจำวัน');
    await _pick(tester, 'ประมาณ 10 นาที');
    await _pick(tester, 'เพื่อน');

    expect(find.text('ตัวเลือกของคุณ'), findsOneWidget);
    expect(find.text('เป้าหมาย'), findsOneWidget);
    expect(find.text('บทสนทนาในชีวิตประจำวัน'), findsOneWidget);
    expect(find.text('การฝึกทุกวัน'), findsOneWidget);
    expect(find.text('ประมาณ 10 นาที'), findsOneWidget);
    expect(find.text('แหล่งที่มา'), findsOneWidget);
    expect(find.text('เพื่อน'), findsOneWidget);
    expect(find.text('แก้ไข'), findsWidgets);
    expect(
      find.text(
        'สิทธิ์ที่ปิดจะไม่ถูกขอในตอนนี้ คุณสามารถเปิดได้ภายหลังในการตั้งค่า',
      ),
      findsOneWidget,
    );
  });

  testWidgets('窄屏下摘要可滚动，主按钮首屏可见可点', (tester) async {
    tester.view.physicalSize = const Size(320 * 2, 568 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();
    await _pick(tester, '工作沟通');
    await _pick(tester, '约 20 分钟');
    await _pick(tester, '小红书');

    expect(tester.takeException(), isNull);
    expect(find.text('开始学习').hitTestable(), findsOneWidget);
    final buttonRect = tester.getRect(
      find.widgetWithText(FilledButton, '开始学习'),
    );
    expect(buttonRect.top, greaterThanOrEqualTo(0));
    expect(buttonRect.bottom, lessThanOrEqualTo(568));

    final scrollable = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Scrollable),
    );
    expect(scrollable, findsOneWidget);
    final scrollState = tester.state<ScrollableState>(scrollable);
    expect(scrollState.position.maxScrollExtent, greaterThan(0));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(scrollState.position.pixels, greaterThan(0));
    expect(
      tester.widget<Scrollable>(scrollable).axisDirection,
      AxisDirection.down,
    );
    expect(find.text('开始学习').hitTestable(), findsOneWidget);

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
  });

  testWidgets('横屏 1600x900 摘要无溢出且主按钮可见', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();
    await _pick(tester, '工作沟通');
    await _pick(tester, '约 20 分钟');
    await _pick(tester, '小红书');

    expect(tester.takeException(), isNull);
    expect(find.text('你的选择'), findsOneWidget);
    expect(find.text('学习目标'), findsOneWidget);
    expect(find.text('开始学习').hitTestable(), findsOneWidget);
    final buttonRect = tester.getRect(
      find.widgetWithText(FilledButton, '开始学习'),
    );
    expect(buttonRect.bottom, lessThanOrEqualTo(900));
    final summaryRect = tester.getRect(
      find.byKey(const ValueKey('onboarding_summary_answers')),
    );
    expect(summaryRect.width, lessThanOrEqualTo(480));
    expect(find.text('系统通知'), findsOneWidget);
    expect(find.text('录音'), findsOneWidget);

    await tester.tap(find.text('开始学习'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('STUDY_PLACEHOLDER'), findsOneWidget);
  });

  testWidgets('其他来源输入时键盘弹起仍可滚动并继续，跨页返回保留文本', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        notificationReporter: _FakeNotificationReporter(),
        speechPermissionService: _FakeSpeechPermissionService(),
      ),
    );
    await tester.pumpAndSettle();
    await _pick(tester, '工作沟通');
    await _pick(tester, '约 10 分钟');
    await _pick(tester, '其他');

    await tester.ensureVisible(find.byType(TextField));
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '同事推荐');
    await tester.pump();

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final continueButton = find.widgetWithText(FilledButton, '继续');
    await tester.ensureVisible(continueButton);
    await tester.pumpAndSettle();
    expect(continueButton.hitTestable(), findsOneWidget);
    await tester.tap(continueButton);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你的选择'), findsOneWidget);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('上一步'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('你是从哪里知道我们的？'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '同事推荐');

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '同事推荐2');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '同事推荐2',
    );
  });
}
