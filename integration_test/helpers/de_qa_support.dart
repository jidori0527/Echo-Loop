// 德语版本地验收测试支撑：只隔离设备持久化边界，不替身业务逻辑。
//
// 使用真实 Drift 内存库、临时应用目录与 SharedPreferences mock 存储，
// 通过真实 Screen / Sheet / Provider 执行 UI 与持久化断言。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/user_region/user_region_bootstrapper.dart';
import 'package:echo_loop/features/user_region/user_region_providers.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/providers/new_user_guide_provider.dart';
import 'package:echo_loop/providers/package_info_provider.dart';
import 'package:echo_loop/theme/app_theme.dart';
import 'package:echo_loop/utils/app_data_dir.dart';
import 'package:echo_loop/utils/time_format.dart';

import '../../test/helpers/mock_providers.dart' show analyticsOverride;

/// 独立的本地测试环境，销毁时只清临时目录与内存数据库。
class DeQaEnvironment {
  DeQaEnvironment._(this.appDir, this.database, this.prefs);

  final Directory appDir;
  final AppDatabase database;
  final SharedPreferences prefs;

  static Future<DeQaEnvironment> create({
    Map<String, Object> extraPrefs = const {},
  }) async {
    initTimeago();
    final appDir = await Directory.systemTemp.createTemp('de_qa_');
    appDataDirectoryOverride = appDir;

    final guideSeen = <String, Object>{
      for (final id in GuideFlowIds.all) 'guide_v1_${id}_seen': true,
    };
    SharedPreferences.setMockInitialValues({
      ...guideSeen,
      'first_launch_done': true,
      ...extraPrefs,
    });
    final prefs = await SharedPreferences.getInstance();

    final database = AppDatabase(NativeDatabase.memory());
    await database.customSelect('SELECT 1').get();

    return DeQaEnvironment._(appDir, database, prefs);
  }

  List<Override> baseOverrides() => [
    appDatabaseProvider.overrideWithValue(database),
    sharedPreferencesProvider.overrideWithValue(prefs),
    isFirstLaunchProvider.overrideWithValue(false),
    initialOnboardingCompletedProvider.overrideWithValue(true),
    userRegionBootstrapProvider.overrideWith(
      (ref) async => const UserRegionBootstrapResult(
        isChinaUser: false,
        source: UserRegionDecisionSource.systemFallback,
        remoteConfig: RemoteConfig.defaults,
      ),
    ),
    packageInfoProvider.overrideWithValue(
      PackageInfo(
        appName: 'Echo Loop',
        packageName: 'app.echoloop',
        version: '1.0.0',
        buildNumber: '120',
      ),
    ),
    analyticsOverride(),
  ];

  ProviderContainer createContainer({List<Override> extra = const []}) {
    return ProviderContainer(overrides: [...baseOverrides(), ...extra]);
  }

  Future<void> dispose() async {
    appDataDirectoryOverride = null;
    await database.close();
    if (await appDir.exists()) {
      await appDir.delete(recursive: true);
    }
  }
}

Widget deQaApp({required Widget home}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    locale: const Locale('zh'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
}

/// 在真实异步与帧推进之间等待目标出现。
Future<void> deQaWaitFor(
  WidgetTester tester,
  Finder finder,
  String reason, {
  Duration timeout = const Duration(seconds: 12),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
  }
  fail('等待超时: $reason');
}

/// 在真实异步与帧推进之间等待任意条件成立（如偏好写入或异步设置加载）。
Future<void> deQaWaitUntil(
  WidgetTester tester,
  bool Function() condition,
  String reason, {
  Duration timeout = const Duration(seconds: 12),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (condition()) return;
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
  }
  fail('等待超时: $reason');
}

/// 推进若干帧并给真实 I/O 留出调度时间。
Future<void> deQaPump(
  WidgetTester tester, {
  int times = 4,
  Duration delay = const Duration(milliseconds: 40),
}) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => Future<void>.delayed(delay));
  }
  await tester.pump();
}

/// 注册集成测试用的全局 ShowcaseView，供真实页面内的 GuideTarget 构建。
ShowcaseView deQaRegisterShowcaseView() {
  return ShowcaseView.register(
    enableAutoScroll: true,
    onFinish: GuideShowcaseBus.fireEnd,
    onDismiss: (_) => GuideShowcaseBus.fireEnd(),
  );
}

/// 点击当前页 AppBar 的实际返回按钮。
///
/// 中文界面下返回按钮 tooltip 不是英文 "Back"，不能直接用 [WidgetTester.pageBack]。
Future<void> deQaNavigateBack(WidgetTester tester) async {
  final backButton = find.byType(BackButton);
  expect(backButton, findsOneWidget, reason: '应有且仅有一个返回按钮');
  await tester.tap(backButton);
  await deQaPump(tester);
}

/// 按标题定位一行 [SwitchListTile]，避免按垂直距离误判相邻开关。
Finder deQaSwitchListTile(String title) {
  return find.byWidgetPredicate((widget) {
    if (widget is! SwitchListTile) return false;
    final titleWidget = widget.title;
    return titleWidget is Text && titleWidget.data == title;
  });
}

/// 找到与标签同一行的 Switch 并点击，避免依赖内部 ListTile 结构。
Future<void> deQaTapSwitchNear(WidgetTester tester, Finder label) async {
  final labelY = tester.getCenter(label).dy;
  final switches = find.byType(Switch);
  var bestIndex = -1;
  var bestDistance = double.infinity;
  for (var i = 0; i < switches.evaluate().length; i++) {
    final center = tester.getCenter(switches.at(i));
    final distance = (center.dy - labelY).abs();
    if (distance < bestDistance) {
      bestDistance = distance;
      bestIndex = i;
    }
  }
  expect(bestDistance, lessThan(70), reason: '找不到与标签同一行的开关: $label');
  await tester.tap(switches.at(bestIndex));
  await deQaPump(tester);
}

/// 点击 AlertDialog 的最后一个按钮（通常是主操作/确认）。
Future<void> deQaTapDialogPrimary(WidgetTester tester) async {
  final buttons = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
  expect(buttons, findsWidgets, reason: '对话框应包含操作按钮');
  await tester.tap(buttons.last);
  await deQaPump(tester);
}

/// 生成合法的单声道 16bit 静音 WAV，供真实播放器加载路径使用。
Uint8List deQaSilentWav({int sampleRate = 8000, double seconds = 0.5}) {
  final sampleCount = (sampleRate * seconds).round();
  final dataSize = sampleCount * 2;
  final bytes = ByteData(44 + dataSize);

  void writeAscii(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little);
  bytes.setUint16(22, 1, Endian.little);
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  bytes.setUint32(40, dataSize, Endian.little);

  return bytes.buffer.asUint8List();
}

const String deQaGermanSrt = '''
1
00:00:00,000 --> 00:00:01,000
Guten Morgen! Hören Sie bitte genau zu.

2
00:00:01,000 --> 00:00:02,000
Die Übung macht den Meister – Straße, Größe, Äpfel.
''';

/// 写入一条真实数据库音频记录，并按需创建本地媒体文件与字幕列。
Future<void> deQaSeedAudio(
  DeQaEnvironment env, {
  required String id,
  required String name,
  String? srt,
  bool createMediaFile = true,
  String? relativeAudioPath,
}) async {
  final now = DateTime(2026, 12, 23, 10);
  final audioPath = relativeAudioPath ?? 'audios/$id.wav';

  if (createMediaFile) {
    final file = File('${env.appDir.path}/$audioPath');
    await file.create(recursive: true);
    await file.writeAsBytes(deQaSilentWav());
  }

  await env.database
      .into(env.database.audioItems)
      .insert(
        AudioItemsCompanion.insert(
          id: id,
          name: name,
          addedDate: now,
          updatedAt: now,
          audioPath: Value(audioPath),
          transcriptPath: const Value<String?>(null),
          totalDuration: const Value(2),
          sentenceCount: Value(srt == null ? 0 : 2),
          wordCount: Value(srt == null ? 0 : 12),
          transcriptSource: Value<int?>(srt == null ? null : 0),
          transcriptSrt: Value<String?>(srt),
          transcriptLanguage: srt == null
              ? const Value<String?>(null)
              : const Value<String?>('de'),
          audioContentStatus: const Value<int?>(0),
        ),
      );
}
