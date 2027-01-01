// Echo Loop 德语版本地功能验收测试。
//
// 目标：不依赖外网、不读写设备真实数据、不依赖桌面窗口管理器，
// 在 Android dev 构建上逐项验证德语内容、设置持久化、学习计划、
// 字幕管理和查词历史的真实 UI 与真实数据库行为。
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'package:echo_loop/features/profile/domain/user_profile.dart';
import 'package:echo_loop/features/profile/providers/user_profile_provider.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/subtitle_text_prefs_provider.dart';
import 'package:echo_loop/providers/tts/german_voice_provider.dart';
import 'package:echo_loop/screens/asr_backend_settings_screen.dart';
import 'package:echo_loop/screens/dictionary_lookup_screen.dart';
import 'package:echo_loop/screens/dictionary_settings_screen.dart';
import 'package:echo_loop/screens/german_voice_settings_screen.dart';
import 'package:echo_loop/screens/learning_plan_screen.dart';
import 'package:echo_loop/screens/playback_settings_screen.dart';
import 'package:echo_loop/screens/settings_screen.dart';
import 'package:echo_loop/screens/subtitle_text_settings_screen.dart';
import 'package:echo_loop/services/speech_practice_platform.dart';
import 'package:echo_loop/widgets/manage_subtitles_sheet.dart';

import 'helpers/de_qa_support.dart';

class _EmptyUserProfileNotifier extends UserProfileNotifier {
  @override
  Future<UserProfile?> build() async => null;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final showcase = deQaRegisterShowcaseView();
  tearDownAll(showcase.unregister);
  final l10n = lookupAppLocalizations(const Locale('zh'));

  testWidgets('设置入口可达，语音识别后端切换后真实持久化', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    final container = env.createContainer(
      extra: [
        userProfileProvider.overrideWith(() => _EmptyUserProfileNotifier()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(home: const SettingsScreen()),
      ),
    );
    await deQaPump(tester, times: 8);

    await tester.scrollUntilVisible(
      find.text(l10n.germanVoiceSpeaker),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.germanVoiceSpeaker).first);
    await deQaWaitFor(
      tester,
      find.byType(GermanVoiceSettingsScreen),
      '应进入德语发音人设置',
    );
    expect(find.text(l10n.germanVoiceSpeaker), findsWidgets);
    expect(
      find.byIcon(Icons.check_circle),
      findsOneWidget,
      reason: '应有且仅有一个当前选中的发音人',
    );

    await deQaNavigateBack(tester);
    await deQaWaitFor(tester, find.byType(SettingsScreen), '应返回设置页');
    await deQaPump(tester);

    await tester.scrollUntilVisible(
      find.text(l10n.speechRecognition),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.speechRecognition).first);
    await deQaWaitFor(
      tester,
      find.byType(AsrBackendSettingsScreen),
      '应进入语音识别设置',
    );
    expect(find.text('系统识别'), findsOneWidget);

    final supportsOnDeviceRecognition =
        SpeechPracticePlatform.instance.supportsOnDeviceRecognition;
    if (supportsOnDeviceRecognition) {
      // 支持设备端识别的平台（iOS）：保留系统识别切换与持久化断言。
      await tester.tap(find.text('系统识别'));
      await deQaPump(tester, times: 6);
      expect(env.prefs.getString('asr_backend'), 'platform');

      // 用同一份 SharedPreferences 重建独立容器，验证设置真实落盘可读回。
      await tester.pumpWidget(const SizedBox.shrink());
      final reloaded = env.createContainer();
      addTearDown(reloaded.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: reloaded,
          child: deQaApp(home: const AsrBackendSettingsScreen()),
        ),
      );
      await deQaWaitFor(tester, find.byIcon(Icons.check_circle), '应显示选中勾');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      final checkY = tester.getCenter(find.byIcon(Icons.check_circle)).dy;
      final systemY = tester.getCenter(find.text('系统识别')).dy;
      expect((checkY - systemY).abs(), lessThan(48), reason: '重开后选中勾应位于系统识别行');
    } else {
      // 不支持的平台（Android）：系统识别真实不可用，不写入 platform。
      expect(find.text(l10n.asrBackendUnavailable), findsOneWidget);
      expect(
        find.text(l10n.asrBackendSystemUnavailableSubtitle),
        findsOneWidget,
      );
      expect(find.text(l10n.asrBackendCloudWhisperSubtitle), findsOneWidget);
      await tester.tap(find.text('系统识别'));
      await deQaPump(tester, times: 4);
      expect(env.prefs.getString('asr_backend'), isNot('platform'));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      final checkY = tester.getCenter(find.byIcon(Icons.check_circle)).dy;
      final cloudY = tester
          .getCenter(find.text(l10n.asrBackendCloudWhisperRecommended))
          .dy;
      final systemY = tester.getCenter(find.text('系统识别')).dy;
      expect((checkY - cloudY).abs(), lessThan(48), reason: '不可用平台仍应选中云端后端');
      expect((checkY - systemY).abs(), greaterThan(48));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('字幕文字设置：德语预览保留变音字符，字号/字重生效并持久化', (tester) async {
    _useDeQaViewport(tester);
    const previewText =
        'Deutsch zu lernen braucht Geduld und viel Übung. Hör genau zu und '
        'sprich jeden Satz laut nach, bis er sich natürlich anfühlt.';

    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    final container = env.createContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(home: const SubtitleTextSettingsScreen()),
      ),
    );
    await deQaWaitFor(tester, find.text(previewText), '应显示德语预览文本');
    expect(previewText.contains('Übung'), isTrue);
    expect(previewText.contains('Hör'), isTrue);
    expect(previewText.contains('natürlich'), isTrue);

    final initialSize =
        tester.widget<Text>(find.text(previewText)).style?.fontSize ?? 14;

    final fontSizeIncrease = find.byTooltip(l10n.subtitleFontSizeIncrease);
    expect(fontSizeIncrease, findsOneWidget);
    await tester.tap(fontSizeIncrease);
    await deQaPump(tester);
    expect(find.text('105%'), findsOneWidget);
    await tester.tap(fontSizeIncrease);
    await deQaPump(tester);
    expect(find.text('110%'), findsOneWidget);
    await deQaWaitUntil(
      tester,
      () => env.prefs.getInt(subtitleFontSizePercentKey) == 110,
      '字号偏好应写入 110%',
    );

    final increasedSize = tester
        .widget<Text>(find.text(previewText))
        .style
        ?.fontSize;
    expect(increasedSize, isNotNull);
    expect(increasedSize!, greaterThan(initialSize));

    final fontWeightIncrease = find.byTooltip(l10n.subtitleFontWeightIncrease);
    expect(fontWeightIncrease, findsOneWidget);
    await tester.tap(fontWeightIncrease);
    await deQaPump(tester);
    expect(find.text('105%'), findsOneWidget);
    await deQaWaitUntil(
      tester,
      () => env.prefs.getInt(subtitleFontWeightPercentKey) == 105,
      '字重偏好应写入 105%',
    );

    final weightStyle = tester.widget<Text>(find.text(previewText)).style!;
    expect(
      weightStyle.fontVariations?.any(
        (variation) => variation.axis == 'wght' && variation.value > 400,
      ),
      isTrue,
      reason: '加粗后应设置大于 400 的 wght 可变字重轴',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    final reloaded = env.createContainer();
    addTearDown(reloaded.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: reloaded,
        child: deQaApp(home: const SubtitleTextSettingsScreen()),
      ),
    );
    await deQaWaitFor(tester, find.text(previewText), '重开后应显示预览');
    expect(find.text('110%'), findsOneWidget);
    expect(find.text('105%'), findsOneWidget);
    final reloadedStyle = tester.widget<Text>(find.text(previewText)).style!;
    expect(reloadedStyle.fontSize, closeTo(increasedSize, 0.001));
    expect(
      reloadedStyle.fontVariations?.any(
        (variation) => variation.axis == 'wght' && variation.value > 400,
      ),
      isTrue,
      reason: '重开后应保留 105% 可变字重',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('词典设置：关闭默认源自动回退、锁定源不可关闭、开关真实持久化', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    final container = env.createContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(home: const DictionarySettingsScreen()),
      ),
    );
    await deQaWaitFor(tester, find.text('德语助手').last, '应显示德语词典源');
    expect(find.text('德语助手'), findsNWidgets(2), reason: '默认词典与词典源列表应各显示一行德语助手');

    // 关闭当前默认源「德语助手」，应自动回退到 Duden 并持久化。
    await deQaTapSwitchNear(tester, find.text('德语助手').last);
    await deQaPump(tester, times: 6);

    final rawAfterDisable = env.prefs.getString('dictionary_settings');
    expect(rawAfterDisable, isNotNull);
    final afterDisable = jsonDecode(rawAfterDisable!) as Map<String, dynamic>;
    expect(afterDisable['defaultSourceId'], 'duden');
    expect(
      (afterDisable['disabledIds'] as List<dynamic>),
      contains('dehelper'),
    );
    expect(
      find.text('德语助手'),
      findsOneWidget,
      reason: '禁用后仅保留词典源列表中的开关行，不再出现在默认词典列表',
    );
    final dehelperSwitch = deQaSwitchListTile('德语助手');
    expect(dehelperSwitch, findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(dehelperSwitch).value,
      isFalse,
      reason: '德语助手开关应关闭',
    );

    // 尝试关闭基础词典：应提示无法关闭且不写入禁用集合。
    final localSourceRow = find
        .ancestor(
          of: find.text(l10n.dictSourceLocal),
          matching: find.byType(ListTile),
        )
        .last;
    expect(localSourceRow, findsOneWidget);
    await tester.ensureVisible(localSourceRow);
    await deQaPump(tester, times: 3);
    await tester.tap(localSourceRow);
    await deQaPump(tester, times: 4);
    expect(
      find.text(l10n.dictSourceCannotDisable(l10n.dictSourceLocal)),
      findsOneWidget,
    );
    final afterLockedTap = jsonDecode(
      env.prefs.getString('dictionary_settings')!,
    ) as Map<String, dynamic>;
    expect(
      (afterLockedTap['disabledIds'] as List<dynamic>),
      isNot(contains('local')),
    );

    // 查词自动朗读开关关闭后写入偏好。
    // 前一步 ensureVisible 已把列表滚到「基础词典」档；此处顶部的开关已滚出
    // 视口，直接按几何中心点击会 warnIfMissed 而不生效，先滚回可见再点。
    final autoSpeakLabel = find.text(l10n.dictionaryAutoSpeakOnLookup);
    await tester.ensureVisible(autoSpeakLabel);
    await deQaPump(tester, times: 3);
    await deQaTapSwitchNear(tester, autoSpeakLabel);
    await deQaPump(tester, times: 4);
    final afterAutoSpeak = jsonDecode(
      env.prefs.getString('dictionary_settings')!,
    ) as Map<String, dynamic>;
    expect(afterAutoSpeak['autoSpeakOnLookup'], isFalse);

    // 重建容器验证持久化：德语助手仍被禁用。
    await tester.pumpWidget(const SizedBox.shrink());
    final reloaded = env.createContainer();
    addTearDown(reloaded.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: reloaded,
        child: deQaApp(home: const DictionarySettingsScreen()),
      ),
    );
    await deQaWaitFor(tester, find.text(l10n.dictionaryDefault), '重开后应显示词典设置');
    expect(find.text('德语助手'), findsOneWidget);
    final reloadedDehelperSwitch = deQaSwitchListTile('德语助手');
    expect(reloadedDehelperSwitch, findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(reloadedDehelperSwitch).value,
      isFalse,
    );
    final autoSpeakSwitch = deQaSwitchListTile(
      l10n.dictionaryAutoSpeakOnLookup,
    );
    expect(autoSpeakSwitch, findsOneWidget);
    expect(tester.widget<SwitchListTile>(autoSpeakSwitch).value, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('字幕管理：默认德语云端转录、自动合并记忆与本地入口切换真实生效', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    await deQaSeedAudio(env, id: 'de-sub-1', name: 'Guten Morgen – Übung');

    final container = env.createContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
      () => container.read(audioLibraryProvider.notifier).loadLibrary(),
    );
    final item = container.read(audioLibraryProvider).audioItems.single;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ManageSubtitlesSheet(audioItem: item),
                    );
                  },
                  child: const Text('open-subtitles'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open-subtitles'));
    await deQaWaitFor(tester, find.text(l10n.manageSubtitles), '应打开字幕管理');
    await deQaPump(tester);

    expect(find.text(l10n.startTranscription), findsOneWidget);
    expect(find.text(l10n.languageGerman), findsOneWidget);
    expect(find.text(l10n.autoMergeShortSentences), findsOneWidget);

    // 自动合并短句开关写真实偏好，重开后会沿用。
    final beforeMerge = env.prefs.getBool(
      'ai_transcription_auto_merge_enabled',
    );
    await deQaTapSwitchNear(tester, find.text(l10n.autoMergeShortSentences));
    final afterMerge = env.prefs.getBool('ai_transcription_auto_merge_enabled');
    expect(afterMerge, isNot(beforeMerge));

    // 语言菜单切到自动检测，胶囊真实更新。
    await tester.tap(find.text(l10n.languageGerman));
    await deQaPump(tester);
    expect(find.text(l10n.languageAutoDetect), findsWidgets);
    await tester.tap(find.text(l10n.languageAutoDetect).last);
    await deQaPump(tester);
    expect(find.text(l10n.languageAutoDetect), findsOneWidget);

    // 切到本地上传选项后主操作按钮随之切换。
    await tester.tap(find.text(l10n.localUpload));
    await deQaPump(tester);
    expect(find.text(l10n.uploadTranscript), findsOneWidget);

    // 关闭并重开 Sheet，验证自动合并偏好记忆。
    await tester.tapAt(const Offset(10, 10));
    await deQaPump(tester);
    await tester.tap(find.text('open-subtitles'));
    await deQaWaitFor(
      tester,
      find.text(l10n.autoMergeShortSentences),
      '重开字幕管理',
    );
    final switches = find.byType(Switch);
    final mergeLabelY = tester
        .getCenter(find.text(l10n.autoMergeShortSentences))
        .dy;
    var checked = false;
    for (var i = 0; i < switches.evaluate().length; i++) {
      if ((tester.getCenter(switches.at(i)).dy - mergeLabelY).abs() < 70) {
        checked = tester.widget<Switch>(switches.at(i)).value;
      }
    }
    expect(checked, afterMerge);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('学习计划：v2步骤顺序、暂停恢复持久化、重置进度真实写库', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    await deQaSeedAudio(
      env,
      id: 'de-plan-1',
      name: 'Übung macht den Meister',
      srt: deQaGermanSrt,
    );

    final container = env.createContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
      () => container.read(audioLibraryProvider.notifier).loadLibrary(),
    );
    await tester.runAsync(
      () => container.read(learningProgressProvider.notifier).loadAll(),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(
          home: const LearningPlanScreen(audioItemId: 'de-plan-1'),
        ),
      ),
    );
    await deQaWaitFor(
      tester,
      find.text(l10n.stepIntensiveListening),
      '计划页应显示首次学习步骤',
    );
    await deQaWaitUntil(
      tester,
      () => container
          .read(learningProgressProvider)
          .progressMap
          .containsKey('de-plan-1'),
      '计划页应创建学习进度',
    );
    await deQaPump(tester, times: 6);
    expect(find.text(l10n.stepIntensiveListening), findsOneWidget);
    expect(find.text(l10n.stepShadowing), findsOneWidget);
    expect(find.text(l10n.stepBlindListening), findsOneWidget);
    expect(find.text(l10n.stepRetelling), findsOneWidget);

    final intensiveY = tester
        .getCenter(find.text(l10n.stepIntensiveListening))
        .dy;
    final shadowingY = tester.getCenter(find.text(l10n.stepShadowing)).dy;
    final blindY = tester.getCenter(find.text(l10n.stepBlindListening)).dy;
    final retellY = tester.getCenter(find.text(l10n.stepRetelling)).dy;
    expect(intensiveY, lessThan(shadowingY));
    expect(shadowingY, lessThan(blindY));
    expect(blindY, lessThan(retellY));
    expect(
      find.text(l10n.stepProgress(0, 4)),
      findsWidgets,
      reason: '首次学习应有 0/4 进度',
    );
    expect(find.text(l10n.firstStudy), findsWidgets);

    // 用真实进度 Notifier 完成第一步，验证完成数推进与暂停入口出现。
    await tester.runAsync(
      () => container
          .read(learningProgressProvider.notifier)
          .completeCurrentSubStage('de-plan-1'),
    );
    await deQaWaitFor(tester, find.text(l10n.stepProgress(1, 4)), '应推进到 1/4');
    await deQaWaitFor(tester, find.text(l10n.pauseLearning), '应出现暂停学习');
    expect(find.text(l10n.pauseLearning), findsOneWidget);
    await tester.tap(find.text(l10n.pauseLearning));
    await deQaWaitFor(
      tester,
      find.text(l10n.pauseLearningConfirmTitle),
      '暂停确认',
    );
    await tester.tap(find.text(l10n.cancel));
    await deQaPump(tester);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text(l10n.pauseLearning));
    await deQaWaitFor(
      tester,
      find.text(l10n.pauseLearningConfirmTitle),
      '再次暂停确认',
    );
    await deQaTapDialogPrimary(tester);
    await deQaWaitFor(
      tester,
      find.textContaining(l10n.resumeLearning),
      '应显示恢复学习',
    );
    expect(find.textContaining(l10n.resumeLearning), findsOneWidget);

    // 重新从数据库加载，确认暂停状态不是仅内存变化。
    await tester.runAsync(
      () => container.read(learningProgressProvider.notifier).loadAll(),
    );
    await deQaPump(tester);
    expect(
      container
          .read(learningProgressProvider)
          .progressMap['de-plan-1']
          ?.isPaused,
      isTrue,
    );

    await tester.tap(find.textContaining(l10n.resumeLearning));
    await deQaWaitUntil(
      tester,
      () =>
          container
              .read(learningProgressProvider)
              .progressMap['de-plan-1']
              ?.isPaused ==
          false,
      '恢复学习后应取消暂停状态',
    );
    await deQaPump(tester, times: 4);
    await tester.runAsync(
      () => container.read(learningProgressProvider.notifier).loadAll(),
    );
    await deQaPump(tester);
    expect(
      container
          .read(learningProgressProvider)
          .progressMap['de-plan-1']
          ?.isPaused,
      isFalse,
    );

    // 通过计划页更多菜单重置进度。
    final moreMenu = find.byKey(const Key('learning_plan_more_menu'));
    expect(moreMenu, findsOneWidget);
    await tester.tap(moreMenu);
    await deQaWaitFor(tester, find.text(l10n.resetLearningProgress), '更多菜单');
    await tester.tap(find.text(l10n.resetLearningProgress));
    await deQaWaitFor(
      tester,
      find.text(l10n.resetLearningProgressConfirmTitle),
      '重置确认弹窗',
    );
    await deQaTapDialogPrimary(tester);
    await deQaWaitFor(tester, find.text(l10n.stepProgress(0, 4)), '重置后应回到 0/4');
    await tester.runAsync(
      () => container.read(learningProgressProvider.notifier).loadAll(),
    );
    await deQaPump(tester);
    expect(
      container.read(learningProgressProvider).completionsFor('de-plan-1'),
      isEmpty,
      reason: '重置应清除持久化的完成记录',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('学习计划：无字幕拦截与媒体丢失占位', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    await deQaSeedAudio(env, id: 'de-nosub-1', name: 'Ohne Untertitel');
    await deQaSeedAudio(
      env,
      id: 'de-missing-1',
      name: 'Datei verschwunden',
      srt: deQaGermanSrt,
      createMediaFile: false,
      relativeAudioPath: 'audios/not-found.wav',
    );

    final container = env.createContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
      () => container.read(audioLibraryProvider.notifier).loadLibrary(),
    );
    await tester.runAsync(
      () => container.read(learningProgressProvider.notifier).loadAll(),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(
          home: const LearningPlanScreen(audioItemId: 'de-nosub-1'),
        ),
      ),
    );
    await deQaWaitFor(tester, find.text(l10n.noTranscriptWarning), '无字幕应显示横幅');
    await deQaWaitUntil(
      tester,
      () => container
          .read(learningProgressProvider)
          .progressMap
          .containsKey('de-nosub-1'),
      '无字幕计划页应创建学习进度',
    );
    await deQaPump(tester);
    expect(find.text(l10n.addSubtitle), findsOneWidget);

    final intensiveStep = find.text(l10n.stepIntensiveListening);
    expect(intensiveStep, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(intensiveStep);
    await deQaWaitFor(tester, find.byType(SnackBar), '无字幕进入精听应给出拦截提示');
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(l10n.noTranscriptWarning),
      ),
      findsOneWidget,
      reason: '拦截提示应说明音频没有字幕',
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.byType(LearningPlanScreen),
      findsOneWidget,
      reason: '无字幕拦截后应停留在学习计划页',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await deQaPump(tester);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(
          home: const LearningPlanScreen(audioItemId: 'de-missing-1'),
        ),
      ),
    );
    await deQaWaitFor(tester, find.text(l10n.audioFileNotFound), '媒体丢失应显示占位提示');
    expect(
      find.text(l10n.startLearning),
      findsNothing,
      reason: '媒体未就绪时不应构建正常学习入口',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('查词历史：德语变音原样展示、倒序、清空确认与真实清库', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);

    await env.database.lookupHistoryDao.record(
      'Übung',
      DateTime(2026, 12, 23, 10, 0),
    );
    await env.database.lookupHistoryDao.record(
      'Straße',
      DateTime(2026, 12, 23, 10, 5),
    );

    final container = env.createContainer();
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/dictionary-lookup',
      routes: [
        GoRoute(
          path: '/dictionary-lookup',
          builder: (_, __) => const DictionaryLookupScreen(),
        ),
        GoRoute(
          path: '/study',
          builder: (_, __) => const Scaffold(body: Text('study-stub')),
        ),
        GoRoute(
          path: '/settings/dictionary',
          builder: (_, __) =>
              const Scaffold(body: Text('dictionary-settings-stub')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await deQaWaitFor(tester, find.text('Straße'), '应显示德语历史词');
    expect(find.text('Übung'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Straße')).dy,
      lessThan(tester.getCenter(find.text('Übung')).dy),
      reason: '历史应按最近查询倒序',
    );
    expect(find.text(l10n.lookupHistoryEmpty), findsNothing);

    final clearButton = find.byKey(
      const Key('dictionary-lookup-clear-history'),
    );
    expect(clearButton, findsOneWidget);

    // 取消清空：历史必须保留。
    await tester.tap(clearButton);
    await deQaWaitFor(tester, find.byType(AlertDialog), '清空确认弹窗');
    await tester.tap(find.text(l10n.cancel));
    await deQaPump(tester);
    expect(find.text('Straße'), findsOneWidget);
    expect(find.text('Übung'), findsOneWidget);

    // 确认清空：UI 与真实数据库都应清空。
    await tester.tap(clearButton);
    await deQaWaitFor(tester, find.byType(AlertDialog), '再次确认清空');
    await deQaTapDialogPrimary(tester);
    await deQaWaitFor(tester, find.text(l10n.lookupHistoryEmpty), '应显示空历史');
    expect(find.text('Straße'), findsNothing);
    expect(find.text('Übung'), findsNothing);
    final remaining = await env.database
        .select(env.database.lookupHistories)
        .get();
    expect(remaining, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('德语发音人：6 个候选均可勾选并真实持久化', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    final container = env.createContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(home: const GermanVoiceSettingsScreen()),
      ),
    );
    await deQaWaitFor(
      tester,
      find.text(kGermanVoices.first.name),
      '应显示德语发音人列表',
    );
    await deQaPump(tester, times: 4);

    expect(kGermanVoices, hasLength(6), reason: '应提供 6 个德语发音人');
    expect(
      kGermanVoices.map((voice) => voice.id).toSet(),
      hasLength(6),
      reason: '发音人 id 应互不重复',
    );
    for (final voice in kGermanVoices) {
      expect(find.text(voice.name), findsOneWidget, reason: '应显示 ${voice.id}');
    }

    Finder checkedIconForVoice(String voiceId) {
      final name = kGermanVoices
          .firstWhere((voice) => voice.id == voiceId)
          .name;
      return find.descendant(
        of: find.ancestor(of: find.text(name), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.check_circle),
      );
    }

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(checkedIconForVoice('de1'), findsOneWidget, reason: '默认应勾选 de1');
    expect(env.prefs.getString(kFishVoicePrefsKey), isNull);

    for (final voice in kGermanVoices.skip(1)) {
      await tester.tap(find.text(voice.name));
      await deQaPump(tester, times: 4);
      await deQaWaitUntil(
        tester,
        () => env.prefs.getString(kFishVoicePrefsKey) == voice.id,
        '${voice.id} 应写入偏好',
      );
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(
        checkedIconForVoice(voice.id),
        findsOneWidget,
        reason: '勾选应落在 ${voice.id} 行',
      );
    }

    await tester.tap(find.text(kGermanVoices.first.name));
    await deQaPump(tester, times: 4);
    await deQaWaitUntil(
      tester,
      () => env.prefs.getString(kFishVoicePrefsKey) == 'de1',
      'de1 应可重新勾选并写入偏好',
    );
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(checkedIconForVoice('de1'), findsOneWidget);

    final lastVoice = kGermanVoices.last;
    await tester.tap(find.text(lastVoice.name));
    await deQaPump(tester, times: 4);
    await deQaWaitUntil(
      tester,
      () => env.prefs.getString(kFishVoicePrefsKey) == lastVoice.id,
      '${lastVoice.id} 应写入偏好',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    final reloaded = env.createContainer();
    addTearDown(reloaded.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: reloaded,
        child: deQaApp(home: const GermanVoiceSettingsScreen()),
      ),
    );
    await deQaWaitFor(tester, find.text(lastVoice.name), '重开后应显示德语发音人列表');
    expect(env.prefs.getString(kFishVoicePrefsKey), lastVoice.id);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(
      checkedIconForVoice(lastVoice.id),
      findsOneWidget,
      reason: '重开后应保持 ${lastVoice.id} 勾选',
    );
    expect(checkedIconForVoice('de1'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('播放设置：播放间隔与跳过静音互斥并真实持久化', (tester) async {
    _useDeQaViewport(tester);
    final env = await DeQaEnvironment.create();
    addTearDown(env.dispose);
    final container = env.createContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: deQaApp(home: const PlaybackSettingsScreen()),
      ),
    );
    await deQaWaitFor(tester, deQaSwitchListTile(l10n.playGapTitle), '应显示播放设置');
    await deQaPump(tester, times: 4);

    final gapMaster = deQaSwitchListTile(l10n.playGapTitle);
    final gapVideo = deQaSwitchListTile(l10n.playGapVideoTitle);
    final gapAudio = deQaSwitchListTile(l10n.playGapAudioTitle);
    final skipSilence = deQaSwitchListTile(l10n.skipSilenceTitle);
    expect(gapMaster, findsOneWidget);
    expect(gapVideo, findsOneWidget);
    expect(gapAudio, findsOneWidget);
    expect(skipSilence, findsOneWidget);
    expect(tester.widget<SwitchListTile>(gapMaster).value, isTrue);
    expect(tester.widget<SwitchListTile>(gapVideo).value, isTrue);
    expect(tester.widget<SwitchListTile>(gapAudio).value, isFalse);
    expect(
      tester.widget<SwitchListTile>(skipSilence).onChanged,
      isNotNull,
      reason: '仅视频开启间隔时跳过静音仍应可用',
    );
    expect(find.text(l10n.skipSilenceDescription), findsOneWidget);
    expect(find.text(l10n.skipSilenceTakenOverByPlayGap), findsNothing);
    expect(find.text(l10n.silenceThreshold), findsOneWidget);

    await tester.tap(gapAudio);
    await deQaPump(tester, times: 4);
    await deQaWaitUntil(
      tester,
      () => env.prefs.getBool('play_gap_audio_enabled') == true,
      '音频播放间隔应写入偏好',
    );
    expect(tester.widget<SwitchListTile>(gapAudio).value, isTrue);
    expect(tester.widget<SwitchListTile>(skipSilence).value, isTrue);
    expect(
      tester.widget<SwitchListTile>(skipSilence).onChanged,
      isNull,
      reason: '视频与音频都开启间隔后跳过静音应被接管',
    );
    expect(find.text(l10n.skipSilenceTakenOverByPlayGap), findsOneWidget);
    expect(find.text(l10n.skipSilenceDescription), findsNothing);
    expect(find.text(l10n.silenceThreshold), findsNothing);
    expect(env.prefs.getBool('play_gap_audio_enabled'), isTrue);
    expect(
      env.prefs.containsKey('skip_silence_enabled'),
      isFalse,
      reason: '跳过静音被接管时不应写入开关值',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await deQaPump(tester);
    final reloaded = env.createContainer();
    addTearDown(reloaded.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: reloaded,
        child: deQaApp(home: const PlaybackSettingsScreen()),
      ),
    );
    await deQaWaitFor(
      tester,
      deQaSwitchListTile(l10n.playGapTitle),
      '重开后应显示播放设置',
    );
    await deQaWaitUntil(
      tester,
      () => tester
          .widget<SwitchListTile>(deQaSwitchListTile(l10n.playGapAudioTitle))
          .value,
      '重开后音频播放间隔应保持开启',
    );
    expect(
      tester
          .widget<SwitchListTile>(deQaSwitchListTile(l10n.skipSilenceTitle))
          .onChanged,
      isNull,
      reason: '重开后跳过静音仍应被间隔接管',
    );
    expect(find.text(l10n.skipSilenceTakenOverByPlayGap), findsOneWidget);
    expect(find.text(l10n.silenceThreshold), findsNothing);

    final reloadedMaster = deQaSwitchListTile(l10n.playGapTitle);
    expect(reloadedMaster, findsOneWidget);
    await tester.tap(reloadedMaster);
    await deQaPump(tester, times: 4);
    await deQaWaitUntil(
      tester,
      () => env.prefs.getBool('play_gap_enabled') == false,
      '播放间隔总开关应写入偏好',
    );
    expect(tester.widget<SwitchListTile>(reloadedMaster).value, isFalse);
    expect(deQaSwitchListTile(l10n.playGapVideoTitle), findsNothing);
    expect(deQaSwitchListTile(l10n.playGapAudioTitle), findsNothing);
    final skipAfterMasterOff = deQaSwitchListTile(l10n.skipSilenceTitle);
    expect(skipAfterMasterOff, findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(skipAfterMasterOff).onChanged,
      isNotNull,
      reason: '总开关关闭后跳过静音应恢复可用',
    );
    expect(find.text(l10n.skipSilenceDescription), findsOneWidget);
    expect(find.text(l10n.silenceThreshold), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await deQaPump(tester);
    final secondReload = env.createContainer();
    addTearDown(secondReload.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: secondReload,
        child: deQaApp(home: const PlaybackSettingsScreen()),
      ),
    );
    await deQaWaitFor(
      tester,
      deQaSwitchListTile(l10n.playGapTitle),
      '再次重开应显示播放设置',
    );
    await deQaWaitUntil(
      tester,
      () => !tester
          .widget<SwitchListTile>(deQaSwitchListTile(l10n.playGapTitle))
          .value,
      '重开后播放间隔总开关应保持关闭',
    );
    expect(deQaSwitchListTile(l10n.playGapVideoTitle), findsNothing);
    expect(deQaSwitchListTile(l10n.playGapAudioTitle), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

void _useDeQaViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(500, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
