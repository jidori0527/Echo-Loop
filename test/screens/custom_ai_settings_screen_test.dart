/// 自定义 AI 多配置页面测试：列表展示、点击切换、新增入口。
library;

import 'dart:convert';

import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/screens/custom_ai_profile_editor_screen.dart';
import 'package:echo_loop/screens/custom_ai_settings_screen.dart';
import 'package:echo_loop/services/custom_ai_config.dart';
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
  });

  tearDown(() => CustomAiConfigStore.debugReset());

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

    await tester.pumpWidget(
      localized(const CustomAiProfileEditorScreen()),
    );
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
}
