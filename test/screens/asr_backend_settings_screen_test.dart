/// 语音识别后端设置页：平台能力决定可用性与说明。
library;

import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/providers/asr_backend_provider.dart';
import 'package:echo_loop/screens/asr_backend_settings_screen.dart';
import 'package:echo_loop/screens/settings_screen.dart' show asrBackendLabel;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap({
  required SharedPreferences prefs,
  Locale locale = const Locale('zh'),
  AsrBackendCapabilities capabilities = const AsrBackendCapabilities(
    supportsOnDeviceRecognition: false,
  ),
}) => ProviderScope(
  overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    asrBackendCapabilitiesProvider.overrideWithValue(capabilities),
  ],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const AsrBackendSettingsScreen(),
  ),
);

Future<SharedPreferences> _prefs([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

void main() {
  testWidgets('当前平台不支持系统识别：无离线承诺，明确上传录音且不可选择', (tester) async {
    final prefs = await _prefs();
    await tester.pumpWidget(_wrap(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.textContaining('上传录音'), findsWidgets);
    expect(find.textContaining('离线可用'), findsNothing);
    expect(find.textContaining('免联网'), findsNothing);
    expect(find.textContaining('最准'), findsNothing);
    expect(find.text('不可用'), findsOneWidget);

    await tester.tap(find.text('系统识别'));
    await tester.pump();
    expect(prefs.getString('asr_backend'), isNull);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    final checkY = tester.getCenter(find.byIcon(Icons.check_circle)).dy;
    final cloudY = tester.getCenter(find.text('云端 Whisper（推荐）')).dy;
    expect((checkY - cloudY).abs(), lessThan(48));
  });

  testWidgets('已保存系统识别但平台不支持：提示实际仍上传云端识别', (tester) async {
    final prefs = await _prefs({'asr_backend': 'platform'});
    await tester.pumpWidget(_wrap(prefs: prefs));
    await tester.pumpAndSettle();

    expect(
      find.text('当前保存的是「系统识别」，但此设备不支持设备端识别；实际仍会录音并上传云端识别。'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('模拟 iOS：保留系统识别切换，持久化并重开读回选中', (tester) async {
    final prefs = await _prefs();
    const iosCapabilities = AsrBackendCapabilities(
      supportsOnDeviceRecognition: true,
    );
    await tester.pumpWidget(_wrap(prefs: prefs, capabilities: iosCapabilities));
    await tester.pumpAndSettle();

    expect(find.text('云端 Whisper（推荐）'), findsOneWidget);
    expect(find.text('系统识别'), findsOneWidget);
    expect(find.text('不可用'), findsNothing);
    expect(find.textContaining('离线可用'), findsNothing);
    expect(find.textContaining('免联网'), findsNothing);
    expect(find.textContaining('最准'), findsNothing);
    expect(find.text('Apple 系统语音识别，可能需联网，是否离线取决于系统，准确率因设备而异'), findsOneWidget);

    var checkY = tester.getCenter(find.byIcon(Icons.check_circle)).dy;
    final cloudY = tester.getCenter(find.text('云端 Whisper（推荐）')).dy;
    expect((checkY - cloudY).abs(), lessThan(48));

    await tester.tap(find.text('系统识别'));
    await tester.pumpAndSettle();
    expect(prefs.getString('asr_backend'), 'platform');
    expect(find.text('系统识别（不可用）'), findsNothing);
    checkY = tester.getCenter(find.byIcon(Icons.check_circle)).dy;
    final systemY = tester.getCenter(find.text('系统识别')).dy;
    expect((checkY - systemY).abs(), lessThan(48));

    // 用同一份 SharedPreferences 重建独立 ProviderScope，验证读回。
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_wrap(prefs: prefs, capabilities: iosCapabilities));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    checkY = tester.getCenter(find.byIcon(Icons.check_circle)).dy;
    expect(
      (checkY - tester.getCenter(find.text('系统识别')).dy).abs(),
      lessThan(48),
    );

    await tester.tap(find.text('云端 Whisper（推荐）'));
    await tester.pumpAndSettle();
    expect(prefs.getString('asr_backend'), 'server');
  });

  for (final code in ['zh', 'en', 'th']) {
    testWidgets('中英泰界面均使用本地化说明（$code）', (tester) async {
      final prefs = await _prefs();
      final locale = Locale(code);
      final l10n = lookupAppLocalizations(locale);
      await tester.pumpWidget(_wrap(prefs: prefs, locale: locale));
      await tester.pumpAndSettle();

      expect(find.text(l10n.speechRecognition), findsWidgets);
      expect(find.text(l10n.asrBackendIntro), findsOneWidget);
      expect(find.text(l10n.asrBackendCloudWhisperRecommended), findsOneWidget);
      expect(find.text(l10n.asrBackendCloudWhisperSubtitle), findsOneWidget);
      expect(
        find.text(l10n.asrBackendSystemUnavailableSubtitle),
        findsOneWidget,
      );
      expect(find.text(l10n.asrBackendUnavailable), findsOneWidget);
    });
  }

  test('设置入口摘要反映不可用状态', () {
    final zh = lookupAppLocalizations(const Locale('zh'));
    const unavailable = AsrBackendCapabilities(
      supportsOnDeviceRecognition: false,
    );
    const available = AsrBackendCapabilities(supportsOnDeviceRecognition: true);
    expect(asrBackendLabel(zh, AsrBackend.platform, unavailable), '系统识别（不可用）');
    expect(asrBackendLabel(zh, AsrBackend.platform, available), '系统识别');
    expect(asrBackendLabel(zh, AsrBackend.server, unavailable), '云端 Whisper');
  });
}
