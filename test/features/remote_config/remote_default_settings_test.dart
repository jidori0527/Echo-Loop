import 'dart:convert';

import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/remote_config/remote_config_providers.dart';
import 'package:echo_loop/features/remote_config/remote_default_settings.dart';
import 'package:echo_loop/providers/bookmark_review_settings_provider.dart';
import 'package:echo_loop/providers/learning_settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

RemoteConfig _config({
  Map<String, Object?> learning = const {},
  Map<String, Object?> sentenceReview = const {},
}) => RemoteConfig.fromJson({
  'version': 1,
  'defaultSettings': {'learning': learning, 'sentenceReview': sentenceReview},
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, SharedPreferences)> makeContainer({
    Map<String, Object> stored = const {},
    RemoteConfig initial = RemoteConfig.defaults,
  }) async {
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialRemoteConfigProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(container.dispose);
    return (container, prefs);
  }

  group('解析', () {
    test('旧后端没有该字段时，学习设置与内置默认值完全一致', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final config = RemoteConfig.fromJson({'version': 1});

      expect(
        LearningSettings.fromPrefsSync(
          prefs,
          defaults: config.defaultSettings.learning,
        ),
        const LearningSettings(),
      );
      expect(
        config.defaultSettings.sentenceReview,
        RemoteSentenceReviewDefaults.builtIn,
      );
    });

    test('类型错误的字段逐项回退，其余字段仍生效，缓存往返不丢失', () {
      final parsed = _config(
        learning: {'autoShowAiAnalysis': true, 'autoShowAiTranslation': 'no'},
        sentenceReview: {'autoShowAiSenseGroups': true},
      );
      final restored = RemoteConfig.fromJson(
        jsonDecode(jsonEncode(parsed.toJson())),
      ).defaultSettings;

      expect(
        restored.learning,
        const RemoteLearningDefaults(autoShowAiAnalysis: true),
      );
      expect(
        restored.sentenceReview,
        const RemoteSentenceReviewDefaults(autoShowAiSenseGroups: true),
      );
    });

    test('每个学习默认值都能被远程反转', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final flipped = RemoteLearningDefaults.fromJson({
        for (final entry in RemoteLearningDefaults.builtIn.toJson().entries)
          entry.key: !(entry.value! as bool),
      });

      expect(
        LearningSettings.fromPrefsSync(prefs, defaults: flipped),
        const LearningSettings(
          autoShowAiExplanation: false,
          autoShowAiAnalysis: true,
          autoShowAiTranslation: false,
          autoShowAiSenseGroups: true,
          autoSaveOnUnclear: false,
          showStudyRecommendation: false,
          autoShowDailyShare: false,
        ),
      );
    });
  });

  group('学习设置', () {
    test('运行中收到新默认值立即生效，不写入偏好，用户的选择不变', () async {
      final (container, prefs) = await makeContainer(
        stored: {LearningSettingsKeys.autoShowAiTranslation: true},
      );
      container.listen(learningSettingsProvider, (_, _) {});

      container
          .read(remoteConfigProvider.notifier)
          .adoptStartupConfig(
            _config(
              learning: {
                'autoShowAiTranslation': false,
                'autoShowAiSenseGroups': true,
              },
            ),
          );

      final settings = container.read(learningSettingsProvider);
      expect(settings.autoShowAiTranslation, isTrue);
      expect(settings.autoShowAiSenseGroups, isTrue);
      expect(
        prefs.containsKey(LearningSettingsKeys.autoShowAiSenseGroups),
        isFalse,
      );
    });

    test('用户改回内置默认值后，远程默认值不再覆盖', () async {
      final initial = _config(learning: {'autoShowAiAnalysis': true});
      final (container, _) = await makeContainer(initial: initial);
      expect(
        container.read(learningSettingsProvider).autoShowAiAnalysis,
        isTrue,
      );

      await container
          .read(learningSettingsProvider.notifier)
          .setAutoShowAiAnalysis(false);
      container.read(learningSettingsProvider.notifier).reloadFromPrefs();

      expect(
        container.read(learningSettingsProvider).autoShowAiAnalysis,
        isFalse,
      );
    });
  });

  group('收藏句子复习设置', () {
    test('修改其他选项不会固化远程默认值，修改过的 AI 选项保留', () async {
      final (container, prefs) = await makeContainer(
        initial: _config(sentenceReview: {'autoShowAiAnalysis': true}),
      );
      container.listen(bookmarkReviewSettingsProvider, (_, _) {});
      final notifier = container.read(bookmarkReviewSettingsProvider.notifier);
      expect(
        container.read(bookmarkReviewSettingsProvider).autoShowAiAnalysis,
        isTrue,
      );

      await notifier.update(
        container
            .read(bookmarkReviewSettingsProvider)
            .copyWith(showVideo: false),
      );
      await notifier.update(
        container
            .read(bookmarkReviewSettingsProvider)
            .copyWith(autoShowAiTranslation: false),
      );
      final stored =
          jsonDecode(prefs.getString('bookmark_review_settings_v1')!) as Map;
      expect(stored.containsKey('autoShowAiAnalysis'), isFalse);
      expect(stored['autoShowAiTranslation'], isFalse);

      container
          .read(remoteConfigProvider.notifier)
          .adoptStartupConfig(
            _config(
              sentenceReview: {
                'autoShowAiAnalysis': false,
                'autoShowAiTranslation': true,
              },
            ),
          );

      final settings = container.read(bookmarkReviewSettingsProvider);
      expect(settings.showVideo, isFalse);
      expect(settings.autoShowAiAnalysis, isFalse);
      expect(settings.autoShowAiTranslation, isFalse);
    });
  });

}
