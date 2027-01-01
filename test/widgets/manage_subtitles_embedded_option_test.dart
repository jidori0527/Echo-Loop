import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/collection_provider.dart';
import 'package:echo_loop/providers/tag_provider.dart';
import 'package:echo_loop/providers/learning_progress_provider.dart';
import 'package:echo_loop/providers/learning_session/learning_session_provider.dart';
import 'package:echo_loop/providers/learning_session/blind_listen_player_provider.dart';
import 'package:echo_loop/providers/settings_provider.dart';
import 'package:echo_loop/providers/transcription_task_provider.dart';
import 'package:echo_loop/services/embedded_subtitle_extractor.dart';
import 'package:echo_loop/services/transcription_api_client.dart';
import 'package:echo_loop/utils/app_data_dir.dart';
import 'package:echo_loop/widgets/manage_subtitles_sheet.dart';
import 'package:echo_loop/features/auth/providers/auth_providers.dart';
import 'package:echo_loop/features/auth/providers/auth_providers.dart';

import '../helpers/mock_providers.dart';
import '../helpers/test_app.dart';

const _extractedSrt = '1\n00:00:00,000 --> 00:00:01,000\nBonjour le monde\n';

/// 假提取器：记录 probe 与提取调用，避免触发 FFmpeg。
class _FakeEmbeddedSubtitleExtractor extends EmbeddedSubtitleExtractor {
  _FakeEmbeddedSubtitleExtractor(this.tracks);

  final List<EmbeddedSubtitleTrack> tracks;
  int probeCalls = 0;
  int extractTrackCalls = 0;
  int extractTextTrackCalls = 0;
  EmbeddedSubtitleTrack? lastTrack;

  @override
  Future<List<EmbeddedSubtitleTrack>> probe(String mediaPath) async {
    probeCalls++;
    return tracks;
  }

  @override
  Future<String> extractTextTrack(String mediaPath, {String? cacheKey}) async {
    extractTextTrackCalls++;
    throw StateError('手动提取不应再自动选择字幕轨');
  }

  @override
  Future<String> extractTrackSrt(
    String mediaPath,
    EmbeddedSubtitleTrack track, {
    String? cacheKey,
  }) async {
    extractTrackCalls++;
    lastTrack = track;
    return _extractedSrt;
  }
}

/// 内嵌字幕提取入口（管理字幕弹窗）：视频项显示，纯音频项不显示。
///
/// 单独成文件，因为 manage_subtitles_sheet_test.dart 整体在排除清单里（免登录相关
/// 断言与德语版冲突），放在那里跑不到。
void main() {
  Widget buildSheet(
    AudioItem audioItem, {
    EmbeddedSubtitleExtractor? embeddedSubtitleExtractor,
    TestAudioItemDao? audioItemDao,
  }) {
    final libraryState = AudioLibraryState(audioItems: [audioItem]);
    return createTestApp(
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => ManageSubtitlesSheet(
                audioItem: audioItem,
                embeddedSubtitleExtractor: embeddedSubtitleExtractor,
              ),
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
        if (audioItemDao != null)
          audioItemDaoProvider.overrideWithValue(audioItemDao),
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
          const AsyncData<SelfHostedSession?>(null),
        ),
        subscriptionEntitlementOverride(pro: true),
        ...learningSettingsOverrides(podcastTranscriptReminderShown: true),
      ]),
    );
  }

  Future<void> openEmbeddedExtract(WidgetTester tester) async {
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extract embedded subtitles'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Extract subtitles'));
    await tester.pumpAndSettle();
  }

  group('ManageSubtitlesSheet 内嵌字幕入口', () {
    late Directory dataDir;

    setUp(() async {
      dataDir = await Directory.systemTemp.createTemp('manage-subtitles-');
      appDataDirectoryOverride = dataDir;
    });

    tearDown(() async {
      appDataDirectoryOverride = null;
      await dataDir.delete(recursive: true);
    });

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

    testWidgets('无德语时弹出手选字幕轨，跳过图片与强制字幕，选择其它语言后只探测一次', (tester) async {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 1,
          subtitleOrdinal: 0,
          codec: 'hdmv_pgs_subtitle',
          language: 'ger',
          title: 'German PGS',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 1,
          codec: 'subrip',
          language: 'eng',
          title: 'English SDH',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 2,
          codec: 'subrip',
          language: 'ger',
          isForced: true,
          title: 'Forced German',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 4,
          subtitleOrdinal: 3,
          codec: 'ass',
          language: 'fra',
          title: 'French',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 5,
          subtitleOrdinal: 4,
          codec: 'subrip',
          language: 'und',
        ),
      ];
      final extractor = _FakeEmbeddedSubtitleExtractor(tracks);
      final dao = TestAudioItemDao();
      final item = createTestAudioItem(
        audioPath: 'videos/test.mp4',
        transcriptPath: null,
      );

      await tester.pumpWidget(
        buildSheet(
          item,
          embeddedSubtitleExtractor: extractor,
          audioItemDao: dao,
        ),
      );
      await tester.pumpAndSettle();
      await openEmbeddedExtract(tester);

      expect(
        find.byKey(const ValueKey('embedded-subtitle-track-picker')),
        findsOneWidget,
      );
      expect(find.text('Choose subtitle track'), findsOneWidget);
      expect(find.text('English · English SDH'), findsOneWidget);
      expect(find.text('FRA · French'), findsOneWidget);
      expect(find.text('Unknown language · Untitled'), findsOneWidget);
      expect(find.textContaining('German PGS'), findsNothing);
      expect(find.textContaining('Forced German'), findsNothing);
      expect(find.textContaining('German ·'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('embedded-subtitle-track-4')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('embedded-subtitle-track-confirm')),
      );
      await tester.pumpAndSettle();

      expect(extractor.probeCalls, 1);
      expect(extractor.extractTextTrackCalls, 0);
      expect(extractor.extractTrackCalls, 1);
      expect(extractor.lastTrack?.streamIndex, 4);
      expect(dao.transcriptSrtStore[item.id], contains('Bonjour le monde'));
      expect(find.byType(ManageSubtitlesSheet), findsNothing);
    });

    testWidgets('多轨德语排首，默认选第一条德语轨，取消不修改已有字幕', (tester) async {
      const oldSrt = '1\n00:00:00,000 --> 00:00:01,000\nAlte Untertitel\n';
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'subrip',
          language: 'eng',
          title: 'English',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'ass',
          language: 'ger',
          title: 'German SDH',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 4,
          subtitleOrdinal: 2,
          codec: 'subrip',
          language: 'fra',
          title: 'French',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 5,
          subtitleOrdinal: 3,
          codec: 'mov_text',
          language: 'de-AT',
          title: 'German 2',
        ),
      ];
      final extractor = _FakeEmbeddedSubtitleExtractor(tracks);
      final dao = TestAudioItemDao();
      final item = createTestAudioItem(
        audioPath: 'videos/test.mp4',
        transcriptPath: 'transcripts/test.srt',
      );
      dao.transcriptSrtStore[item.id] = oldSrt;

      await tester.pumpWidget(
        buildSheet(
          item,
          embeddedSubtitleExtractor: extractor,
          audioItemDao: dao,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Extract embedded subtitles'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Extract subtitles'));
      await tester.pumpAndSettle();

      expect(find.text('Overwrite existing subtitles?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Overwrite'));
      await tester.pumpAndSettle();

      expect(extractor.probeCalls, 1);
      expect(
        find.byKey(const ValueKey('embedded-subtitle-track-picker')),
        findsOneWidget,
      );

      final germanY = tester
          .getTopLeft(find.byKey(const ValueKey('embedded-subtitle-track-3')))
          .dy;
      final german2Y = tester
          .getTopLeft(find.byKey(const ValueKey('embedded-subtitle-track-5')))
          .dy;
      final englishY = tester
          .getTopLeft(find.byKey(const ValueKey('embedded-subtitle-track-2')))
          .dy;
      final frenchY = tester
          .getTopLeft(find.byKey(const ValueKey('embedded-subtitle-track-4')))
          .dy;
      expect(germanY, lessThan(englishY));
      expect(german2Y, lessThan(englishY));
      expect(germanY, lessThan(german2Y));
      expect(englishY, lessThan(frenchY));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('embedded-subtitle-track-3')),
          matching: find.byIcon(Icons.radio_button_checked),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('embedded-subtitle-track-2')),
          matching: find.byIcon(Icons.radio_button_unchecked),
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('embedded-subtitle-track-cancel')),
      );
      await tester.pumpAndSettle();

      expect(extractor.probeCalls, 1);
      expect(extractor.extractTrackCalls, 0);
      expect(dao.transcriptSrtStore[item.id], oldSrt);
      expect(
        find.byKey(const ValueKey('embedded-subtitle-track-picker')),
        findsNothing,
      );
      expect(find.byType(ManageSubtitlesSheet), findsOneWidget);
    });
  });
}
