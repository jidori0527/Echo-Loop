/// 自定义 AI 多配置页面测试：列表展示、点击切换、新增入口。
library;

import 'dart:convert';

import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/screens/custom_ai_profile_editor_screen.dart';
import 'package:echo_loop/screens/custom_ai_settings_screen.dart';
import 'package:echo_loop/services/custom_ai_config.dart';
import 'package:echo_loop/services/custom_ai_connectivity_tester.dart';
import 'package:echo_loop/services/custom_ai_runtime.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

final _profiles = {
  'activeId': 'a',
  'profiles': [
    {
      'id': 'a',
      'name': '配置 A',
      'baseUrl': 'https://a.example.com',
      'apiKey': 'sk-a',
      'model': 'model-a',
    },
    {
      'id': 'b',
      'name': '配置 B',
      'baseUrl': 'https://b.example.com',
      'apiKey': 'sk-b',
      'model': 'model-b',
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'custom_ai_profiles_v1': jsonEncode(_profiles),
    });
    CustomAiConfigStore.debugReset();
    CustomAiRuntimeStore.debugReset();
  });

  tearDown(() {
    CustomAiConfigStore.debugReset();
    CustomAiRuntimeStore.debugReset();
  });

  Widget localized(Widget home, {Locale locale = const Locale('zh')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('zh'),
  }) async {
    await CustomAiConfigStore.load();
    await tester.pumpWidget(
      localized(const CustomAiSettingsScreen(), locale: locale),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('列出已保存配置并点一下即可切换', (tester) async {
    await pumpScreen(tester);

    expect(find.text('配置 A'), findsOneWidget);
    expect(find.text('配置 B'), findsOneWidget);
    expect(find.text('当前'), findsOneWidget);
    expect(CustomAiConfigStore.current?.model, 'model-a');

    await tester.tap(find.text('配置 B'));
    await tester.pumpAndSettle();

    expect(CustomAiConfigStore.current?.model, 'model-b');
    expect(CustomAiConfigStore.snapshot.activeId, 'b');
    expect(find.text('已切换到「配置 B」'), findsOneWidget);
  });

  testWidgets('空列表显示新增入口，点开进入新增配置页', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await pumpScreen(tester);

    expect(find.text('还没有保存的配置'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('custom-ai-empty-add-button')));
    await tester.pumpAndSettle();

    expect(find.text('新增 AI 配置'), findsOneWidget);
    expect(find.text('保存并切换'), findsOneWidget);
  });

  testWidgets('新增配置保存后落库并成为当前配置', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    CustomAiConfigStore.debugReset();
    await CustomAiConfigStore.load();

    await tester.pumpWidget(localized(const CustomAiProfileEditorScreen()));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'DeepSeek 官方');
    await tester.enterText(fields.at(1), 'https://api.deepseek.com/');
    await tester.enterText(fields.at(2), 'sk-test');
    await tester.enterText(fields.at(3), 'deepseek-chat');
    await tester.tap(find.text('保存并切换'));
    await tester.pumpAndSettle();

    expect(CustomAiConfigStore.profiles, hasLength(1));
    expect(CustomAiConfigStore.current?.baseUrl, 'https://api.deepseek.com');
    expect(CustomAiConfigStore.current?.model, 'deepseek-chat');
    expect(CustomAiConfigStore.activeProfile?.name, 'DeepSeek 官方');
  });

  testWidgets('泰语界面全部走 l10n，不回落中文/英文硬编码', (tester) async {
    await pumpScreen(tester, locale: const Locale('th'));

    expect(find.text('โมเดล AI ที่กำหนดเอง'), findsOneWidget);
    expect(find.text('ปัจจุบัน'), findsOneWidget);
    expect(find.text('เพิ่มโปรไฟล์'), findsWidgets);
  });

  testWidgets('始终提供内置默认模型入口，点击即可切回且不丢配置', (tester) async {
    await pumpScreen(tester);

    expect(find.text('内置默认模型'), findsOneWidget);
    expect(CustomAiConfigStore.current?.model, 'model-a');

    await tester.tap(find.byKey(const ValueKey('custom-ai-default-profile')));
    await tester.pumpAndSettle();

    expect(CustomAiConfigStore.current, isNull);
    expect(CustomAiConfigStore.snapshot.isUsingDefault, isTrue);
    expect(CustomAiConfigStore.profiles, hasLength(2));
    expect(find.text('已切回内置默认模型'), findsOneWidget);
  });

  testWidgets('当前配置卡片区分展示配置模型与实际返回模型', (tester) async {
    CustomAiRuntimeStore.record(
      configuredModel: 'model-a',
      actualModel: 'model-a-2026-01',
      provider: 'custom',
      baseUrl: 'https://a.example.com',
    );
    await pumpScreen(tester);

    expect(find.textContaining('配置模型: model-a'), findsOneWidget);
    expect(find.textContaining('实际返回模型: model-a-2026-01'), findsOneWidget);
  });

  testWidgets('切换配置后旧的实际模型回报不再显示', (tester) async {
    CustomAiRuntimeStore.record(
      configuredModel: 'model-a',
      actualModel: 'model-a-actual',
      provider: 'custom',
      baseUrl: 'https://a.example.com',
    );
    await pumpScreen(tester);
    expect(find.textContaining('实际返回模型: model-a-actual'), findsOneWidget);

    await tester.tap(find.text('配置 B'));
    await tester.pumpAndSettle();

    expect(find.textContaining('model-a-actual'), findsNothing);
    expect(find.textContaining('尚未收到实际模型回报'), findsWidgets);
  });

  testWidgets('编辑器连通测试展示配置模型与实际模型', (tester) async {
    await CustomAiConfigStore.load();
    await tester.pumpWidget(
      localized(
        CustomAiProfileEditorScreen(
          connectivityTest: (baseUrl, apiKey, model) async {
            return const CustomAiConnectivityResult(
              configuredModel: 'deepseek-chat',
              actualModel: 'deepseek-v3.2',
              latencyMs: 320,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '测试配置');
    await tester.enterText(fields.at(1), 'https://api.deepseek.com');
    await tester.enterText(fields.at(2), 'sk-test');
    await tester.enterText(fields.at(3), 'deepseek-chat');
    await tester.tap(find.byKey(const ValueKey('custom-ai-test-button')));
    await tester.pumpAndSettle();

    expect(find.text('连接成功（320 ms）'), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('custom-ai-configured-model-value')),
          )
          .data,
      'deepseek-chat',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('custom-ai-actual-model-value')),
          )
          .data,
      'deepseek-v3.2',
    );
    expect(find.text('与配置不同'), findsOneWidget);
  });

  testWidgets('编辑器连通测试失败时显示明确原因', (tester) async {
    await CustomAiConfigStore.load();
    await tester.pumpWidget(
      localized(
        CustomAiProfileEditorScreen(
          connectivityTest: (baseUrl, apiKey, model) async {
            throw const CustomAiConnectivityException(
              message: '自定义 AI 鉴权失败：HTTP 401 密钥无效',
              code: 'custom_ai_upstream_auth',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), 'https://api.deepseek.com');
    await tester.enterText(fields.at(2), 'sk-bad');
    await tester.enterText(fields.at(3), 'deepseek-chat');
    await tester.tap(find.byKey(const ValueKey('custom-ai-test-button')));
    await tester.pumpAndSettle();

    expect(find.text('连通测试失败：自定义 AI 鉴权失败：HTTP 401 密钥无效'), findsOneWidget);
  });
}
