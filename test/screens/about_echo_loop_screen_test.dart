/// AboutEchoLoopScreen 测试
///
/// 德语版里这个页面是更新检查、FAQ、反馈、条款的唯一入口，
/// 因此断言三件事：版本号渲染、入口齐全、外链指向本仓库而不是上游。
///
/// 文案断言一律从 [AppLocalizations] 取值，避免文案微调就把测试打挂。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/providers/app_update_provider.dart';
import 'package:echo_loop/models/app_update_info.dart';
import 'package:echo_loop/providers/package_info_provider.dart';
import 'package:echo_loop/screens/about_echo_loop_screen.dart';

import '../helpers/mock_providers.dart';
import '../helpers/test_app.dart';

/// 记录 manualCheck 调用次数；页面点击「检查更新」时必须走这条路径。
class _RecordingAppUpdate extends TestAppUpdate {
  static int calls = 0;

  @override
  Future<AppUpdateResult> manualCheck() async {
    calls++;
    return super.manualCheck();
  }
}

void main() {
  final packageInfo = PackageInfo(
    appName: 'Echo Loop',
    packageName: 'top.echo-loop',
    version: '1.1.4',
    buildNumber: '2001',
  );

  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  List<Override> overrides() => [
    packageInfoProvider.overrideWithValue(packageInfo),
    appUpdateProvider.overrideWith(() => _RecordingAppUpdate()),
  ];

  Future<void> pumpAbout(WidgetTester tester) async {
    await tester.pumpWidget(
      createTestScreen(const AboutEchoLoopScreen(), overrides: overrides()),
    );
    await tester.pumpAndSettle();
  }

  group('AboutEchoLoopScreen', () {
    testWidgets('渲染版本号（version+build）', (tester) async {
      await pumpAbout(tester);

      expect(find.textContaining('1.1.4'), findsOneWidget);
      expect(find.text('Echo Loop'), findsWidgets);
    });

    testWidgets('帮助区包含 FAQ、反馈、检查更新三个入口', (tester) async {
      await pumpAbout(tester);

      expect(find.text('FAQ'), findsOneWidget);
      expect(find.text(l10n.feedback), findsOneWidget);
      expect(find.text(l10n.checkForUpdate), findsOneWidget);
    });

    testWidgets('应用信息区仅保留隐私说明与源码入口，不显示不适用条款', (tester) async {
      await pumpAbout(tester);

      expect(find.text(l10n.termsOfService), findsNothing);
      expect(find.text(l10n.privacyPolicy), findsOneWidget);
      expect(find.text(l10n.viewSourceCode), findsOneWidget);
      expect(find.text(l10n.feedback), findsOneWidget);
    });

    testWidgets('隐私政策改为应用内说明，不再提供上游外链', (tester) async {
      await pumpAbout(tester);

      await tester.ensureVisible(find.text(l10n.privacyPolicy));
      await tester.tap(find.text(l10n.privacyPolicy));
      await tester.pumpAndSettle();

      expect(find.text(l10n.privacyPolicyLocalNote), findsOneWidget);
      expect(find.text(l10n.privacyPolicyUpstreamAction), findsNothing);
      expect(find.text(l10n.ok), findsOneWidget);
    });

    testWidgets('点击检查更新会调用 manualCheck', (tester) async {
      _RecordingAppUpdate.calls = 0;
      await pumpAbout(tester);

      await tester.tap(find.text(l10n.checkForUpdate));
      await tester.pumpAndSettle();

      expect(_RecordingAppUpdate.calls, 1);
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
    });
  });
}
