import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/collection_provider.dart';
import 'package:echo_loop/providers/tag_provider.dart';
import 'package:echo_loop/providers/listening_practice/listening_practice_provider.dart';
import 'package:echo_loop/providers/audio_engine/audio_engine_provider.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/providers/learning_session/blind_listen_player_provider.dart';
import 'package:echo_loop/providers/settings_provider.dart';
import 'package:echo_loop/providers/transcription_task_provider.dart';
import 'package:echo_loop/services/transcription_api_client.dart';
import 'package:echo_loop/widgets/manage_subtitles_sheet.dart';
import 'package:echo_loop/features/auth/providers/auth_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/mock_providers.dart';
import '../helpers/test_app.dart';

/// 内嵌字幕提取入口（管理字幕弹窗）：视频项显示，纯音频项不显示。
///
/// 单独成文件，因为 manage_subtitles_sheet_test.dart 整体在排除清单里（免登录相关
/// 断言与德语版冲突），放在那里跑不到。
void main() {
  Widget buildSheet(AudioItem audioItem) {
    final libraryState = AudioLibraryState(audioItems: [audioItem]);
    return createTestApp(
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => ManageSubtitlesSheet(audioItem: audioItem),
            );
          },
          child: const Text('Open'),
        ),
      ),
      overrides: dedupeOverrides([
        analyticsOverride(),
        appSettingsProvider.overrideWith(
          () => TestAppSettings(const AppSettingsState(locale: Locale('en'))),
        ),
        audioLibraryProvider.overrideWith(() => TestAudioLibrary(libraryState)),
        collectionListProvider.overrideWith(() => TestCollectionList()),
        tagListProvider.overrideWith(() => TestTagList()),
        listeningPracticeProvider.overrideWith(() => TestListeningPractice()),
        audioEngineProvider.overrideWith(() => TestAudioEngine()),
        learningProgressProvider.overrideWith(
          () => TestLearningProgressNotifier(const LearningProgressState()),
        ),
        learningSessionProvider.overrideWith(() => TestLearningSession()),
        blindListenPlayerProvider.overrideWith(() => TestBlindListenPlayer()),
        transcriptionTaskManagerProvider.overrideWith(
          () => TestTranscriptionTaskManager(),
        ),
        transcriptionApiClientProvider.overrideWith(
          (ref) => createTestTranscriptionApiClient(),
        ),
        supabaseSessionProvider.overrideWithValue(
          const AsyncData<Session?>(null),
        ),
        subscriptionEntitlementOverride(pro: true),
        ...learningSettingsOverrides(podcastTranscriptReminderShown: true),
      ]),
    );
  }

  group('ManageSubtitlesSheet 内嵌字幕入口', () {
    testWidgets('视频音频：显示内嵌字幕提取选项，选中后按钮文案切换', (tester) async {
      final item = createTestAudioItem(
        audioPath: 'videos/test.mp4',
        transcriptPath: null,
      );
      await tester.pumpWidget(buildSheet(item));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Extract embedded subtitles'), findsOneWidget);

      await tester.tap(find.text('Extract embedded subtitles'));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(FilledButton, 'Extract subtitles'),
        findsOneWidget,
      );
    });

    testWidgets('纯音频：不显示内嵌字幕提取选项', (tester) async {
      final item = createTestAudioItem(transcriptPath: null);
      await tester.pumpWidget(buildSheet(item));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Extract embedded subtitles'), findsNothing);
    });

    testWidgets('AI 转录默认语言为德语，语音语言菜单提供德语与自动检测', (tester) async {
      final item = createTestAudioItem(transcriptPath: null);
      await tester.pumpWidget(buildSheet(item));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('German'), findsOneWidget);
      expect(find.text('English'), findsNothing);

      await tester.tap(find.text('German'));
      await tester.pumpAndSettle();

      expect(find.text('Auto Detect'), findsOneWidget);
      expect(find.text('German'), findsWidgets);
    });
  });
}
