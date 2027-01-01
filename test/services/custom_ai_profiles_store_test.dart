/// 自定义 AI 多配置存储测试：迁移、保存、切换、删除、重新加载。
library;

import 'dart:convert';

import 'package:echo_loop/services/custom_ai_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

const _configA = CustomAiConfig(
  baseUrl: 'https://a.example.com',
  apiKey: 'sk-a',
  model: 'model-a',
);

const _configB = CustomAiConfig(
  baseUrl: 'https://b.example.com/',
  apiKey: 'sk-b',
  model: 'model-b',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    CustomAiConfigStore.debugReset();
  });

  tearDown(() => CustomAiConfigStore.debugReset());

  test('旧版单配置首次加载时迁移为一条已激活配置', () async {
    FlutterSecureStorage.setMockInitialValues({
      'custom_ai_config_v1': jsonEncode(
        const CustomAiConfig(
          baseUrl: 'https://api.deepseek.com/',
          apiKey: 'sk-old',
          model: 'deepseek-chat',
        ).toJson(),
      ),
    });
    CustomAiConfigStore.debugReset();

    await CustomAiConfigStore.load();

    expect(CustomAiConfigStore.profiles, hasLength(1));
    final profile = CustomAiConfigStore.profiles.single;
    expect(profile.name, 'api.deepseek.com');
    expect(profile.config.baseUrl, 'https://api.deepseek.com');
    expect(profile.config.model, 'deepseek-chat');
    expect(CustomAiConfigStore.activeProfile?.id, profile.id);
    expect(CustomAiConfigStore.current?.model, 'deepseek-chat');

    const storage = FlutterSecureStorage();
    expect(await storage.read(key: 'custom_ai_config_v1'), isNull);
    expect(await storage.read(key: 'custom_ai_profiles_v1'), isNotNull);
  });

  test('可保存多套配置并在它们之间切换', () async {
    await CustomAiConfigStore.load();

    final a = await CustomAiConfigStore.saveProfile(
      name: 'A 配置',
      config: _configA,
    );
    expect(CustomAiConfigStore.profiles, hasLength(1));
    expect(CustomAiConfigStore.current?.model, 'model-a');

    final b = await CustomAiConfigStore.saveProfile(
      name: 'B 配置',
      config: _configB,
    );
    expect(CustomAiConfigStore.profiles, hasLength(2));
    expect(CustomAiConfigStore.activeProfile?.id, b.id);
    // 保存时规范化了尾部斜杠。
    expect(CustomAiConfigStore.current?.baseUrl, 'https://b.example.com');
    expect(CustomAiConfigStore.current?.model, 'model-b');

    await CustomAiConfigStore.setActiveProfile(a.id);
    expect(CustomAiConfigStore.activeProfile?.id, a.id);
    expect(CustomAiConfigStore.current?.model, 'model-a');
  });

  test('新增配置名称为空时默认使用域名', () async {
    await CustomAiConfigStore.load();
    final profile = await CustomAiConfigStore.saveProfile(
      name: '   ',
      config: _configA,
    );
    expect(profile.name, 'a.example.com');
    expect(profile.label, 'a.example.com');
  });

  test('更新已有配置不会新增条目，保存后设为当前', () async {
    await CustomAiConfigStore.load();
    final a = await CustomAiConfigStore.saveProfile(
      name: 'A 配置',
      config: _configA,
    );
    final b = await CustomAiConfigStore.saveProfile(
      name: 'B 配置',
      config: _configB,
    );
    expect(CustomAiConfigStore.activeProfile?.id, b.id);

    await CustomAiConfigStore.saveProfile(
      id: a.id,
      name: 'A 新名字',
      config: const CustomAiConfig(
        baseUrl: 'https://a2.example.com',
        apiKey: 'sk-a2',
        model: 'model-a2',
      ),
    );

    expect(CustomAiConfigStore.profiles, hasLength(2));
    expect(CustomAiConfigStore.snapshot.activeId, a.id);
    expect(CustomAiConfigStore.current?.model, 'model-a2');
    expect(CustomAiConfigStore.activeProfile?.name, 'A 新名字');
  });

  test('重新加载后恢复配置列表与当前选择', () async {
    await CustomAiConfigStore.load();
    final a = await CustomAiConfigStore.saveProfile(
      name: 'A 配置',
      config: _configA,
    );
    await CustomAiConfigStore.saveProfile(name: 'B 配置', config: _configB);
    await CustomAiConfigStore.setActiveProfile(a.id);

    CustomAiConfigStore.debugReset();
    await CustomAiConfigStore.load();

    expect(CustomAiConfigStore.profiles, hasLength(2));
    expect(CustomAiConfigStore.activeProfile?.id, a.id);
    expect(CustomAiConfigStore.current?.model, 'model-a');
  });

  test('删除当前配置后自动切到剩余配置，删光回到默认模型', () async {
    await CustomAiConfigStore.load();
    final a = await CustomAiConfigStore.saveProfile(
      name: 'A 配置',
      config: _configA,
    );
    final b = await CustomAiConfigStore.saveProfile(
      name: 'B 配置',
      config: _configB,
    );

    await CustomAiConfigStore.deleteProfile(b.id);
    expect(CustomAiConfigStore.profiles.map((p) => p.id), [a.id]);
    expect(CustomAiConfigStore.activeProfile?.id, a.id);
    expect(CustomAiConfigStore.current?.model, 'model-a');

    await CustomAiConfigStore.deleteProfile(a.id);
    expect(CustomAiConfigStore.profiles, isEmpty);
    expect(CustomAiConfigStore.snapshot.activeId, isNull);
    expect(CustomAiConfigStore.current, isNull);
  });

  test('缺少模型或 Base URL 的配置拒绝保存', () async {
    await CustomAiConfigStore.load();
    await expectLater(
      CustomAiConfigStore.saveProfile(
        name: '坏的',
        config: const CustomAiConfig(
          baseUrl: 'https://a.example.com',
          apiKey: 'sk-a',
          model: '  ',
        ),
      ),
      throwsArgumentError,
    );
    expect(CustomAiConfigStore.profiles, isEmpty);
  });

  test('可切回内置默认模型，重载后仍保持默认且配置不丢', () async {
    await CustomAiConfigStore.load();
    final a = await CustomAiConfigStore.saveProfile(
      name: 'A 配置',
      config: _configA,
    );
    final b = await CustomAiConfigStore.saveProfile(
      name: 'B 配置',
      config: _configB,
    );
    expect(CustomAiConfigStore.current?.model, 'model-b');

    await CustomAiConfigStore.useDefault();
    expect(CustomAiConfigStore.snapshot.isUsingDefault, isTrue);
    expect(CustomAiConfigStore.current, isNull);
    expect(CustomAiConfigStore.profiles.map((p) => p.id), [a.id, b.id]);

    CustomAiConfigStore.debugReset();
    await CustomAiConfigStore.load();
    expect(CustomAiConfigStore.snapshot.isUsingDefault, isTrue);
    expect(CustomAiConfigStore.current, isNull);
    expect(CustomAiConfigStore.profiles, hasLength(2));

    await CustomAiConfigStore.setActiveProfile(a.id);
    expect(CustomAiConfigStore.current?.model, 'model-a');
    expect(CustomAiConfigStore.snapshot.isUsingDefault, isFalse);
  });

  test('处于默认模型时以 activate:false 新增配置不会自动切换', () async {
    await CustomAiConfigStore.load();
    await CustomAiConfigStore.saveProfile(name: 'A 配置', config: _configA);
    await CustomAiConfigStore.useDefault();

    final b = await CustomAiConfigStore.saveProfile(
      name: 'B 配置',
      config: _configB,
      activate: false,
    );

    expect(CustomAiConfigStore.snapshot.isUsingDefault, isTrue);
    expect(CustomAiConfigStore.current, isNull);
    expect(CustomAiConfigStore.profiles.map((p) => p.id), contains(b.id));
  });

  test('clear 清空全部配置', () async {
    await CustomAiConfigStore.load();
    await CustomAiConfigStore.saveProfile(name: 'A', config: _configA);
    await CustomAiConfigStore.saveProfile(name: 'B', config: _configB);

    await CustomAiConfigStore.clear();

    expect(CustomAiConfigStore.profiles, isEmpty);
    expect(CustomAiConfigStore.current, isNull);
    CustomAiConfigStore.debugReset();
    await CustomAiConfigStore.load();
    expect(CustomAiConfigStore.profiles, isEmpty);
  });
}
