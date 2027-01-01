/// 德语特化版的行为基线。
///
/// 这些是 fork 刻意偏离上游的产品决策，必须由本文件守住；
/// 上游自带用例中与之冲突的部分见 `tool/fork_test_exclusions.txt`。
library;

import 'dart:convert';
import 'dart:io';

import 'package:echo_loop/config/api_config.dart';
import 'package:echo_loop/database/enums.dart';
import 'package:echo_loop/features/auth/providers/auth_providers.dart';
import 'package:echo_loop/models/dictionary/dictionary_settings.dart';
import 'package:echo_loop/models/intensive_listen_settings.dart';
import 'package:echo_loop/models/retell_settings.dart';
import 'package:echo_loop/models/stage_settings_overrides.dart';
import 'package:echo_loop/providers/asr_backend_provider.dart';
import 'package:echo_loop/providers/intensive_listen_prefs_provider.dart';
import 'package:echo_loop/providers/learning_settings_provider.dart'
    show sharedPreferencesProvider;
import 'package:echo_loop/providers/tts/german_voice_provider.dart';
import 'package:echo_loop/services/tts/gateway_tts_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('免登录自建网关', () {
    test('始终提供 self-hosted 会话，isAuthenticated 为 true', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(supabaseSessionProvider, (_, __) {});

      final session = await container.read(supabaseSessionProvider.future);
      expect(session, isNotNull);
      expect(session!.user.id, 'self-hosted-user');
      expect(container.read(isAuthenticatedProvider), isTrue);
    });

    // 上游 v1.1.6 起把付费 gate 从本地 featureAccess provider 移到「后端配额拒绝」：
    // 客户端只按 402/quota rejection 弹引导，不再本地预判。德语版走自建网关、
    // 网关不返回配额拒绝，因此免登录全开由网关侧保证，此处不再有本地断言点。
  });

  group('德语化默认值', () {
    test('词典默认源是德语助手', () {
      expect(DictionarySettings.defaultId, 'dehelper');
    });

    test('德语音色默认 de1，且预设在可选列表内', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(germanTtsVoiceProvider), 'de1');
      expect(kGermanVoices.map((v) => v.id), contains('de1'));
      expect(kGermanVoices.every((v) => v.id.startsWith('de')), isTrue);
    });

    test('TTS 合成走自建网关而不是公共 Edge 端点', () {
      expect(
        kGatewayTtsEndpoint,
        'https://echoloop.1122275.xyz/v1/audio/speech',
      );
    });

    test('语音识别默认走云端 Whisper', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(asrBackendProvider), AsrBackend.server);
    });

    test('后端基址走自建网关', () {
      expect(apiBaseUrl, 'https://echoloop.1122275.xyz');
    });

    test('德语学习默认值：复述不自动播放、跟读默认全文', () async {
      expect(const RetellSettings().autoPlayOnEnter, isFalse);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialIntensiveListenPrefsProvider.overrideWithValue(
            intensiveListenPrefsFromPrefsSync(prefs),
          ),
        ],
      );
      addTearDown(container.dispose);

      final slot = stageSlotKey(
        StageSettingsSlots.listenAndRepeat,
        LearningStage.firstLearn,
      );
      expect(
        container
            .read(intensiveListenPrefsProvider.notifier)
            .listenAndRepeatScopeFor(slot),
        ListenAndRepeatScope.fullText,
      );
    });
  });

  group('学习内容语言', () {
    test('泰语界面学习路径不再写英语，并明确指向德语', () {
      final th = jsonDecode(
        File('lib/l10n/app_th.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final key in [
        'discoverEntrySubtitleA',
        'guideRetellSkipDescription',
        'listenAndRepeatRecognitionNoEnglish',
        'onboardingExamPrompt',
        'onboardingQ1Prompt',
        'onboardingSummaryHeadline',
        'authWelcomeBackSubtitle',
      ]) {
        final value = th[key] as String? ?? '';
        expect(value, contains('เยอรมัน'), reason: '$key 应说明德语');
        expect(value, isNot(contains('อังกฤษ')), reason: '$key 残留英语表述');
      }
    });

    test('德语学习内容预览与字幕语言默认值', () {
      final screen = File('lib/screens/subtitle_text_settings_screen.dart')
          .readAsStringSync();
      expect(screen, contains('Deutsch zu lernen'));
      expect(screen, isNot(contains('Learning a language')));

      final sheet = File('lib/widgets/manage_subtitles_sheet.dart')
          .readAsStringSync();
      expect(sheet, contains("String _selectedLanguage = 'de';"));
      expect(
        sheet,
        contains("_buildLanguageMenuItem('de', l10n.languageGerman"),
      );
    });

    test('源码里不再残留英语版产品的品牌与示例串', () {
      const forbidden = <String>[
        '英语听说 E 筋经',
        'assets/demo/A1 - Class Information',
        'wordlist-en_US',
      ];
      final hits = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final text = entity.readAsStringSync();
        for (final needle in forbidden) {
          if (text.contains(needle)) hits.add('${entity.path}: $needle');
        }
      }
      expect(hits, isEmpty);
    });
  });
}
