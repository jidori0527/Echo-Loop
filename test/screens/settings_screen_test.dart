/// SettingsScreen 测试
///
/// 测试设置页面的渲染和交互。
library;


import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:echo_loop/providers/app_update_provider.dart';
import 'package:echo_loop/providers/developer_options_provider.dart';
import 'package:echo_loop/providers/favorite_review_settings_provider.dart';
import 'package:echo_loop/providers/notification_permission_provider.dart';
import 'package:echo_loop/services/notification_permission_reporter.dart';
import 'package:echo_loop/screens/settings_screen.dart';
import 'package:echo_loop/providers/settings_provider.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/collection_provider.dart';
import 'package:echo_loop/features/user_region/user_region_providers.dart';
import 'package:echo_loop/providers/package_info_provider.dart';
import 'package:echo_loop/theme/app_theme.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../helpers/mock_providers.dart';
import '../helpers/test_app.dart';
import '../helpers/toast_helpers.dart';

class _FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final List<LaunchOptions> options = [];
  final List<String> urls = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions launchOptions) async {
    urls.add(url);
    options.add(launchOptions);
    return true;
  }

  @override
  // ignore: deprecated_member_use
  Future<bool> launch(
    String url, {
    required bool useSafariVC,
    required bool useWebView,
    required bool enableJavaScript,
    required bool enableDomStorage,
    required bool universalLinksOnly,
    required Map<String, String> headers,
    String? webOnlyWindowName,
  }) async => true;
}

class _MockNotificationPermissionReporter extends Mock
    implements NotificationPermissionReporter {}

void main() {
  final testPackageInfo = PackageInfo(
    appName: 'Echo Loop',
    packageName: 'top.echo-loop',
    version: '1.0.0',
    buildNumber: '1',
  );

  // 词典设置等同步读取 SharedPreferences 的 provider 需注入实例
  late SharedPreferences prefs;
  late _FakeUrlLauncher urlLauncher;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    urlLauncher = _FakeUrlLauncher();
    UrlLauncherPlatform.instance = urlLauncher;
  });

  List<Override> buildOverrides({
    AppSettingsState settings = const AppSettingsState(),
    bool showDeveloperOptions = true,
    PackageInfo? packageInfo,
    bool isChinaUser = false,
    StateProvider<bool>? simulatedChinaUserProvider,
  }) {
    return [
      ...learningSettingsOverrides(prefs: prefs),
      appSettingsProvider.overrideWith(() => TestAppSettings(settings)),
      showDeveloperOptionsProvider.overrideWith(
        () => _TestDeveloperOptions(showDeveloperOptions),
      ),
      audioLibraryProvider.overrideWith(() => TestAudioLibrary()),
      collectionListProvider.overrideWith(() => TestCollectionList()),
      packageInfoProvider.overrideWithValue(packageInfo ?? testPackageInfo),
      appUpdateProvider.overrideWith(() => TestAppUpdate()),
      isChinaUserProvider.overrideWith((ref) {
        final simulatedProvider = simulatedChinaUserProvider;
        return simulatedProvider == null
            ? isChinaUser
            : ref.watch(simulatedProvider);
      }),
      analyticsOverride(),
    ];
  }

  group('SettingsScreen', () {
    Finder findSvgAsset(String assetName) {
      return find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader is SvgAssetLoader &&
            (widget.bytesLoader as SvgAssetLoader).assetName == assetName,
      );
    }

    group('渲染', () {




      testWidgets('显示主题设置项', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Theme'), findsOneWidget);
        // 默认 system 模式（主题和语言都显示"Follow System"）
        expect(find.text('Follow System'), findsAtLeast(1));
      });

      testWidgets('显示语言设置项', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        expect(find.text('App Language'), findsOneWidget);
        // 默认跟随系统
        expect(find.text('Follow System'), findsAtLeast(1));
      });

      testWidgets('设置页保留德语语音与语音识别入口', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        expect(find.text('German Voice'), findsOneWidget);
        expect(find.text('Speech Recognition'), findsOneWidget);
      });

      testWidgets('普通设置项使用 SVG 图标替代 emoji', (tester) async {
        // 提醒设置项仅在支持系统通知的平台显示；固定为支持，避免结果随 CI 宿主平台变化。
        final reporter = _MockNotificationPermissionReporter();
        when(() => reporter.isSupported).thenReturn(true);
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: [
              ...buildOverrides(showDeveloperOptions: false),
              notificationPermissionReporterProvider.overrideWithValue(
                reporter,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(findSvgAsset('assets/icon/locale.svg'), findsOneWidget);
        expect(findSvgAsset('assets/icon/speak.svg'), findsOneWidget);
        expect(findSvgAsset('assets/icon/bell.svg'), findsOneWidget);
        // 书柜图标：学习设置 + 错词本两行。
        expect(findSvgAsset('assets/icon/book-shelf.svg'), findsNWidgets(2));
        expect(findSvgAsset('assets/icon/play-pause.svg'), findsOneWidget);
        // 德语版「语音识别」与「词典设置」两行都使用 locale-1.svg。
        expect(findSvgAsset('assets/icon/locale-1.svg'), findsNWidgets(2));

        await tester.scrollUntilVisible(find.text('Clear Cache'), 200);
        await tester.pumpAndSettle();
        expect(findSvgAsset('assets/icon/trash-bin.svg'), findsOneWidget);

        await tester.scrollUntilVisible(find.text('About Echo Loop'), 200);
        await tester.pumpAndSettle();
        await tester.tap(find.text('About Echo Loop'));
        await tester.pumpAndSettle();
        expect(findSvgAsset('assets/icon/refresh.svg'), findsOneWidget);
        expect(findSvgAsset('assets/icon/lock.svg'), findsOneWidget);
        expect(findSvgAsset('assets/icon/feedback.svg'), findsOneWidget);
        expect(findSvgAsset('assets/icon/help.svg'), findsOneWidget);

        for (final emoji in [
          '👤',
          '💎',
          '🎨',
          '🌐',
          '🗣️',
          '🔔',
          '📚',
          '🎙️',
          '🔊',
          '▶️',
          '📖',
          '💾',
          '🗑️',
          '🔄',
          '📜',
          '🔒',
          '✉️',
          '👥',
        ]) {
          expect(find.text(emoji), findsNothing);
        }
      });

      testWidgets('深色主题下单色 SVG 使用高对比主题前景色', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            Theme(data: AppTheme.dark(), child: const SettingsScreen()),
            overrides: buildOverrides(showDeveloperOptions: false),
          ),
        );
        await tester.pumpAndSettle();

        final expectedColor = AppTheme.dark().colorScheme.onSurfaceVariant;
        final paletteIcon = tester.widget<SvgPicture>(
          findSvgAsset('assets/icon/artist-palette.svg'),
        );
        expect(paletteIcon.colorFilter, isNull);

        const homeAssets = [
          'assets/icon/speak.svg',
          'assets/icon/play-pause.svg',
          'assets/icon/trash-bin.svg',
        ];

        for (final asset in homeAssets) {
          await tester.scrollUntilVisible(findSvgAsset(asset), 200);
          await tester.pumpAndSettle();
          final icon = tester.widget<SvgPicture>(findSvgAsset(asset));
          expect(
            icon.colorFilter,
            ColorFilter.mode(expectedColor, BlendMode.srcIn),
            reason: asset,
          );
        }

        await tester.scrollUntilVisible(find.text('About Echo Loop'), 200);
        await tester.tap(find.text('About Echo Loop'));
        await tester.pumpAndSettle();
        const aboutAssets = [
          'assets/icon/refresh.svg',
          'assets/icon/lock.svg',
          'assets/icon/feedback.svg',
          'assets/icon/help.svg',
        ];
        for (final asset in aboutAssets) {
          final icon = tester.widget<SvgPicture>(findSvgAsset(asset));
          expect(
            icon.colorFilter,
            ColorFilter.mode(expectedColor, BlendMode.srcIn),
            reason: asset,
          );
        }
      });

      testWidgets('设置首页显示精简入口，关于信息收纳在二级页面', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('Clear Cache'), 200);
        await tester.pumpAndSettle();

        expect(find.text('Data & Storage'), findsOneWidget);
        await tester.scrollUntilVisible(find.text('About Echo Loop'), 200);
        await tester.pumpAndSettle();
        expect(find.text('Other'), findsOneWidget);
        expect(find.text('Join Community'), findsNothing);
        expect(find.text('Feedback & Suggestions'), findsOneWidget);
        expect(
          tester
              .widget<SvgPicture>(findSvgAsset('assets/icon/app-icon.svg'))
              .colorFilter,
          isNull,
        );
        expect(find.text('FAQ'), findsNothing);

        await tester.tap(find.text('About Echo Loop'));
        await tester.pumpAndSettle();

        expect(find.text('Help & Support'), findsOneWidget);
        expect(find.text('App Information'), findsOneWidget);
        expect(find.text('Echo'), findsNothing);
        expect(find.text('Echo Loop'), findsOneWidget);
        expect(find.text('Terms of Service'), findsNothing);
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('FAQ'), findsOneWidget);
        expect(find.text('Feedback & Suggestions'), findsOneWidget);
        expect(find.text('Open Source Project'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Version 1.0.0+1 (Debug)'),
          200,
        );
        expect(find.text('Version 1.0.0+1 (Debug)'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Version 1.0.0+1 (Debug)')).dy,
          greaterThan(tester.getCenter(find.text('Open Source Project')).dy),
        );

        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Version 1.0.0+1 (Debug)'),
          200,
        );
        expect(find.text('Version 1.0.0+1 (Debug)'), findsOneWidget);
      });












      testWidgets('显示外观标题', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Appearance & Sound'), findsOneWidget);
      });

      testWidgets('开发者选项关闭时不显示开发者分组', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: buildOverrides(showDeveloperOptions: false),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Developer'), findsNothing);
        expect(find.text('Time Machine'), findsNothing);
      });

      testWidgets('连续点击设置首页版本号可开启开发者选项', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: buildOverrides(showDeveloperOptions: false),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Version 1.0.0+1 (Debug)'),
          200,
        );

        for (var tap = 0; tap < 7; tap++) {
          await tester.tap(find.text('Version 1.0.0+1 (Debug)'));
        }
        await tester.pumpAndSettle();
        // toast 自带滚动列表，关闭后再滚动页面，避免匹配到多个 Scrollable。
        await dismissToasts(tester);
        await tester.scrollUntilVisible(find.text('Developer'), 200);

        expect(find.text('Developer'), findsOneWidget);
      });

      testWidgets('版本号显示在开发者选项之前', (tester) async {
        // 高视口让版本号与开发者入口同时构建，直接比较两者位置。
        await tester.binding.setSurfaceSize(const Size(800, 4000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getCenter(find.text('Version 1.0.0+1 (Debug)')).dy,
          lessThan(tester.getCenter(find.text('Developer')).dy),
        );
      });

      testWidgets('平台返回非数字构建号时版本展示不会重复', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: buildOverrides(
              showDeveloperOptions: false,
              packageInfo: PackageInfo(
                appName: 'Echo Loop',
                packageName: 'top.echo-loop',
                version: '1.1.0',
                buildNumber: '1.1.0',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('About Echo Loop'), 200);
        await tester.ensureVisible(find.text('About Echo Loop'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('About Echo Loop'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Version 1.1.0 (Debug)'),
          200,
        );
        expect(find.text('Version 1.1.0 (Debug)'), findsOneWidget);
        expect(find.text('Version 1.1.0+1.1.0 (Debug)'), findsNothing);

        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Version 1.1.0 (Debug)'),
          200,
        );
        expect(find.text('Version 1.1.0 (Debug)'), findsOneWidget);
        expect(find.text('Version 1.1.0+1.1.0 (Debug)'), findsNothing);
      });

      testWidgets('开发者区域仅保留选定工具，已删除功能不再出现', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        final titles = <String>{};
        // 遍历至开发者区域末尾，避免未构建的离屏入口造成误判。
        for (var step = 0; step < 30; step++) {
          for (final tile in tester.widgetList<ListTile>(
            find.byType(ListTile),
          )) {
            if (tile.title case Text(:final data?)) titles.add(data);
          }
          if (titles.contains('内部存储')) break;
          await tester.drag(find.byType(ListView).first, const Offset(0, -300));
          await tester.pumpAndSettle();
        }

        expect(
          titles,
          containsAll([
            'Time Machine',
            '日志',
            'Reset New User Guide',
            'Reset Onboarding Survey',
            '复习：到期「听不懂」卡插队',
            '词典查询',
            '偏好设置',
            '内部存储',
          ]),
        );
        // 德语版关闭了 Demo Mode，并保留已删除功能不再出现的约束。
        expect(titles.contains('Demo Mode'), isFalse);
        expect(
          titles.intersection({
            'Analytics',
            '版本号覆盖',
            'ASR 引擎测试',
            '字幕自动校准',
            '订阅调试',
          }),
          isEmpty,
        );
      });

      testWidgets('开发者可反复预览 AI 停用提醒，不提供订阅入口', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();
        const title = '模拟 AI 暂时停用提醒';
        await tester.scrollUntilVisible(find.text(title), 200);
        await tester.pumpAndSettle();
        for (var i = 0; i < 2; i++) {
          await tester.tap(find.text(title));
          await tester.pumpAndSettle();
          expect(
            find.text('AI assistance is taking a short break'),
            findsOneWidget,
          );
          expect(find.text('Resumes at'), findsOneWidget);
          expect(find.text('Upgrade Now'), findsNothing);
          await tester.tap(find.text('Got it'));
          await tester.pumpAndSettle();
        }
      });

      testWidgets('开发者选项可切换收藏复习到期「听不懂」卡插队，默认开启', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        final title = find.text('复习：到期「听不懂」卡插队');
        await tester.scrollUntilVisible(title, 200);
        await tester.pumpAndSettle();
        final toggle = find.ancestor(
          of: title,
          matching: find.byType(SwitchListTile),
        );
        expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

        await tester.tap(toggle);
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(SettingsScreen)),
        );
        expect(
          container
              .read(favoriteReviewSettingsProvider)
              .shouldPrioritizeDueRetries,
          isFalse,
        );
        expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      });

      testWidgets('开发者选项关闭时不显示复习插队开关', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: buildOverrides(showDeveloperOptions: false),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('复习：到期「听不懂」卡插队', skipOffstage: false), findsNothing);
      });

      testWidgets('开发者选项开启且未设置时时显示系统时间文案', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        // 滚动到开发者区域
        await tester.scrollUntilVisible(find.text('Time Machine'), 200);
        await tester.pumpAndSettle();

        expect(find.text('Developer'), findsOneWidget);
        expect(find.text('Time Machine'), findsOneWidget);
        expect(find.text('Use system time'), findsOneWidget);
      });

      testWidgets('开发者选项开启且已设置时时显示当前调试时间', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: buildOverrides(
              settings: AppSettingsState(
                timeMachineDateTime: DateTime(2026, 3, 11, 22, 15),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 滚动到开发者区域
        await tester.scrollUntilVisible(find.text('Time Machine'), 200);
        await tester.pumpAndSettle();

        // 调试时间显示在 Time Machine 对话框中，先点击打开
        await tester.tap(find.text('Time Machine'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Debug time:'), findsOneWidget);
      });
    });

    group('交互', () {
      testWidgets('点击 FAQ 后使用系统外部浏览器打开帮助文档', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('About Echo Loop'), 200);
        await tester.pumpAndSettle();
        await tester.tap(find.text('About Echo Loop'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('FAQ'));
        await tester.pump();

        expect(urlLauncher.urls, [
          'https://github.com/jidori0527/Echo-Loop#readme',
        ]);
        expect(
          urlLauncher.options.single.mode,
          PreferredLaunchMode.externalApplication,
        );
      });

      testWidgets('点击主题设置弹出选择对话框', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        // 点击主题设置项
        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();

        // 应弹出对话框，显示三个选项
        expect(find.text('Light Mode'), findsOneWidget);
        expect(find.text('Dark Mode'), findsOneWidget);
        // 对话框标题 + 列表中的 Follow System
        expect(find.text('Follow System'), findsAtLeast(1));
        expect(find.byIcon(Icons.brightness_auto_rounded), findsOneWidget);
        expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
        expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
        expect(find.text('⚙️'), findsNothing);
        expect(find.text('☀️'), findsNothing);
        expect(find.text('🌛'), findsNothing);
      });

      testWidgets('选择 Dark 主题后状态更新', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        // 打开主题选择对话框
        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();

        // 选择 Dark Mode
        await tester.tap(find.text('Dark Mode'));
        await tester.pumpAndSettle();

        // 对话框关闭后，应显示 Dark Mode
        expect(find.text('Dark Mode'), findsOneWidget);
      });

      testWidgets('点击语言设置弹出选择对话框', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        // 点击语言设置项
        await tester.tap(find.text('App Language'));
        await tester.pumpAndSettle();

        // 应弹出对话框，显示三个选项
        expect(find.text('Follow System'), findsAtLeast(1));
        expect(find.text('English'), findsAtLeast(1));
        expect(find.text('简体中文'), findsAtLeast(1));
      });

      testWidgets('点击时光机弹出设置对话框', (tester) async {
        await tester.pumpWidget(
          createTestScreen(const SettingsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Time Machine'), 200);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Time Machine'));
        await tester.pumpAndSettle();

        expect(find.text('Select date'), findsOneWidget);
        expect(find.text('Select time'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget);
      });

      testWidgets('点击恢复系统时间并保存后清除时光机', (tester) async {
        await tester.pumpWidget(
          createTestScreen(
            const SettingsScreen(),
            overrides: buildOverrides(
              settings: AppSettingsState(
                timeMachineDateTime: DateTime(2026, 3, 11, 22, 15),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Time Machine'), 200);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Time Machine'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Use system time'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Use system time'), findsOneWidget);
        expect(find.text('Debug time: 2026-03-11 22:15'), findsNothing);
      });
    });
  });
}

/// 测试用 DeveloperOptions Notifier，固定返回指定值。
class _TestDeveloperOptions extends DeveloperOptions {
  final bool _value;
  _TestDeveloperOptions(this._value);

  @override
  bool build() => _value;

  @override
  Future<void> setEnabled(bool value) async {
    state = value;
  }
}
