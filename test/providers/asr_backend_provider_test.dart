/// 语音识别后端选择：当前平台不支持系统识别时不可选择。
library;

import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'package:echo_loop/providers/asr_backend_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProviderContainer _container(
  SharedPreferences prefs,
  AsrBackendCapabilities capabilities,
) => ProviderContainer(
  overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    asrBackendCapabilitiesProvider.overrideWithValue(capabilities),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('当前平台不支持系统识别时拒绝选择 platform 且不写偏好', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = _container(
      prefs,
      const AsrBackendCapabilities(supportsOnDeviceRecognition: false),
    );
    addTearDown(container.dispose);

    expect(container.read(asrBackendProvider), AsrBackend.server);
    await container
        .read(asrBackendProvider.notifier)
        .select(AsrBackend.platform);
    expect(container.read(asrBackendProvider), AsrBackend.server);
    expect(prefs.getString(kAsrBackendPrefsKey), isNull);
  });

  test('支持设备端识别的平台可选择 platform 并持久化读回', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const capabilities = AsrBackendCapabilities(
      supportsOnDeviceRecognition: true,
    );
    final container = _container(prefs, capabilities);
    addTearDown(container.dispose);

    await container
        .read(asrBackendProvider.notifier)
        .select(AsrBackend.platform);
    expect(container.read(asrBackendProvider), AsrBackend.platform);
    expect(prefs.getString(kAsrBackendPrefsKey), 'platform');

    final reloaded = _container(prefs, capabilities);
    addTearDown(reloaded.dispose);
    expect(reloaded.read(asrBackendProvider), AsrBackend.platform);
  });

  test('已有 platform 偏好在不支持平台时保留原值，可切换到云端', () async {
    SharedPreferences.setMockInitialValues({kAsrBackendPrefsKey: 'platform'});
    final prefs = await SharedPreferences.getInstance();
    final container = _container(
      prefs,
      const AsrBackendCapabilities(supportsOnDeviceRecognition: false),
    );
    addTearDown(container.dispose);

    expect(container.read(asrBackendProvider), AsrBackend.platform);
    await container
        .read(asrBackendProvider.notifier)
        .select(AsrBackend.platform);
    expect(container.read(asrBackendProvider), AsrBackend.platform);

    await container.read(asrBackendProvider.notifier).select(AsrBackend.server);
    expect(container.read(asrBackendProvider), AsrBackend.server);
    expect(prefs.getString(kAsrBackendPrefsKey), 'server');
  });
}
