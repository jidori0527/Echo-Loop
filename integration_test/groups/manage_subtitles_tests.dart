/// 管理字幕集成测试
///
/// 验证管理字幕底部弹窗的完整流程：
/// - 打开弹窗、选项卡片切换
/// - 删除字幕确认流程
/// - AI 转录禁用逻辑（同语言已转录时）
/// - 覆盖确认对话框
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/models/audio_item.dart';

import '../../test/helpers/svg_icon_finder.dart';

import '../helpers/g2app_helpers.dart';
import '../helpers/g2b_helpers.dart';
import '../helpers/test_notifiers.dart';

/// 管理字幕相关集成测试
void manageSubtitlesTests() {
  group('流程：管理字幕', () {
    g2appTestHooks();

    testWidgets('无字幕音频 — 打开弹窗，显示选项卡片，本地上传默认选中', (tester) async {
      // 创建无字幕音频
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: createTestAudioItem(transcriptPath: null),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);
      final l10n = g2appL10n(tester);

      // 弹窗出现 — 标题可见
      expect(find.text(l10n.manageSubtitles), findsWidgets);

      // 两个选项卡片都可见
      expect(find.text(l10n.localUpload), findsOneWidget);
      expect(find.text(l10n.aiTranscription), findsOneWidget);

      // 无字幕音频打开管理字幕时，云端转录为默认选中，语言默认德语，
      // 合并短句偏好默认关闭。
      expect(g2appOptionSelected(tester, l10n.aiTranscription), isTrue);
      expect(g2appOptionSelected(tester, l10n.localUpload), isFalse);
      expect(find.text(l10n.selectLanguage), findsOneWidget);
      expect(find.text(l10n.languageGerman), findsOneWidget);
      expect(find.text(l10n.autoMergeShortSentences), findsOneWidget);
      final mergeSwitch = tester.widget<Switch>(find.byType(Switch));
      expect(mergeSwitch.value, isFalse);

      // 无字幕时不显示删除图标按钮
      expect(svgIcon('assets/icon/trash-bin.svg'), findsNothing);
    });

    testWidgets('有本地字幕音频 — 显示删除图标按钮', (tester) async {
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: AudioItem(
            id: 'test-audio-1',
            name: 'Test Audio',
            audioPath: 'audios/test.mp3',
            transcriptPath: 'transcripts/test.srt',
            addedDate: DateTime(2026, 1, 1),
            totalDuration: 120,
            transcriptSource: TranscriptSource.local,
          ),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);

      // 删除图标按钮可见
      expect(svgIcon('assets/icon/trash-bin.svg'), findsOneWidget);
    });

    testWidgets('删除字幕 — 确认后清除字幕', (tester) async {
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: AudioItem(
            id: 'test-audio-1',
            name: 'Test Audio',
            audioPath: 'audios/test.mp3',
            transcriptPath: 'transcripts/test.srt',
            addedDate: DateTime(2026, 1, 1),
            totalDuration: 120,
            transcriptSource: TranscriptSource.local,
          ),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);
      final l10n = g2appL10n(tester);

      // 点击删除图标按钮
      await tester.tap(svgIcon('assets/icon/trash-bin.svg'));
      await g2appWaitFor(
        tester,
        find.text(l10n.deleteSubtitleConfirm),
        '应弹出删除字幕确认对话框',
      );

      // 确认对话框出现
      expect(find.text(l10n.deleteSubtitleConfirm), findsOneWidget);

      // 点击“删除”确认
      await tester.tap(find.text(l10n.delete));
      await g2appWaitForAbsent(
        tester,
        svgIcon('assets/icon/trash-bin.svg'),
        '删除字幕确认后删除图标按钮应消失',
      );

      // 删除后删除图标按钮消失
      expect(svgIcon('assets/icon/trash-bin.svg'), findsNothing);
    });

    testWidgets('删除字幕 — 取消后无变化', (tester) async {
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: AudioItem(
            id: 'test-audio-1',
            name: 'Test Audio',
            audioPath: 'audios/test.mp3',
            transcriptPath: 'transcripts/test.srt',
            addedDate: DateTime(2026, 1, 1),
            totalDuration: 120,
            transcriptSource: TranscriptSource.local,
          ),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);
      final l10n = g2appL10n(tester);

      // 点击删除图标按钮
      await tester.tap(svgIcon('assets/icon/trash-bin.svg'));
      await g2appWaitFor(
        tester,
        find.text(l10n.deleteSubtitleConfirm),
        '应弹出删除字幕确认对话框',
      );

      // 点击“取消”
      await tester.tap(find.text(l10n.cancel));
      await g2appWaitForAbsent(
        tester,
        find.text(l10n.deleteSubtitleConfirm),
        '取消后应关闭删除确认对话框',
      );

      // 删除图标按钮仍在
      expect(svgIcon('assets/icon/trash-bin.svg'), findsOneWidget);
    });

    testWidgets('AI 已转录(de) — 同语言按钮禁用，切换语言后可用', (tester) async {
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: AudioItem(
            id: 'test-audio-1',
            name: 'Test Audio',
            audioPath: 'audios/test.mp3',
            transcriptPath: 'transcripts/test.srt',
            addedDate: DateTime(2026, 1, 1),
            totalDuration: 120,
            transcriptSource: TranscriptSource.ai,
            transcriptLanguage: 'de',
          ),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);
      final l10n = g2appL10n(tester);

      // 默认云端转录 + 德语，同语言已转录 → 按钮禁用并显示提示。
      expect(g2appOptionSelected(tester, l10n.aiTranscription), isTrue);
      expect(find.text(l10n.languageGerman), findsOneWidget);
      expect(find.text(l10n.alreadyTranscribedWithOption), findsOneWidget);
      final disabledButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(l10n.alreadyTranscribedWithOption),
          matching: find.byType(FilledButton),
        ),
      );
      expect(disabledButton.onPressed, isNull);

      // 打开语言菜单切到自动检测
      await tester.tap(find.text(l10n.languageGerman));
      await g2appWaitFor(
        tester,
        find.text(l10n.languageAutoDetect),
        '语言菜单应显示自动检测选项',
      );
      // 等弹出菜单展开动画完成再点击，避免菜单项尚未完全展开时点击落空。
      await g2appPump(tester);
      await tester.tap(find.text(l10n.languageAutoDetect).last);
      await g2appWaitFor(
        tester,
        find.text(l10n.startTranscription),
        '切换到自动检测后按钮应显示开始转录',
      );

      // 禁用提示消失，按钮恢复可用
      expect(find.text(l10n.alreadyTranscribedWithOption), findsNothing);
      expect(find.text(l10n.startTranscription), findsWidgets);
      final enabledButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, l10n.startTranscription),
      );
      expect(enabledButton.onPressed, isNotNull);
    });

    testWidgets('切换选项 — 按钮文字正确变化', (tester) async {
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: createTestAudioItem(transcriptPath: null),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);
      final l10n = g2appL10n(tester);

      // 无字幕音频默认云端转录选中 → 按钮文字为“开始转录”，语言选择器可见
      expect(
        find.widgetWithText(FilledButton, l10n.startTranscription),
        findsOneWidget,
      );
      expect(find.text(l10n.selectLanguage), findsOneWidget);

      // 切换到本地上传
      await tester.tap(find.text(l10n.localUpload));
      await g2appPump(tester);

      // 语言选择器消失，按钮文字变成上传字幕
      expect(find.text(l10n.selectLanguage), findsNothing);
      expect(
        find.widgetWithText(FilledButton, l10n.uploadTranscript),
        findsOneWidget,
      );
    });

    testWidgets('有字幕时选本地上传 — 弹覆盖确认', (tester) async {
      await tester.pumpWidget(
        g2bManageSubtitlesApp(
          audioItemOverride: AudioItem(
            id: 'test-audio-1',
            name: 'Test Audio',
            audioPath: 'audios/test.mp3',
            transcriptPath: 'transcripts/test.srt',
            addedDate: DateTime(2026, 1, 1),
            totalDuration: 120,
            transcriptSource: TranscriptSource.local,
          ),
        ),
      );
      await g2bOpenTestCollectionDetail(tester);
      await g2bOpenManageSubtitlesSheet(tester);
      final l10n = g2appL10n(tester);

      // 切换到本地上传
      await tester.tap(find.text(l10n.localUpload));
      await g2appPump(tester);

      // 点击上传按钮
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.uploadTranscript),
      );
      await g2appWaitFor(
        tester,
        find.text(l10n.overwriteExistingSubtitle),
        '应弹出覆盖确认对话框',
      );

      // 覆盖确认对话框出现
      expect(find.text(l10n.overwriteExistingSubtitle), findsOneWidget);

      // 取消 → 无变化
      await tester.tap(find.text(l10n.cancel));
      await g2appWaitForAbsent(
        tester,
        find.text(l10n.overwriteExistingSubtitle),
        '取消后应关闭覆盖确认对话框',
      );

      // 弹窗仍在（删除图标按钮仍可见）
      expect(svgIcon('assets/icon/trash-bin.svg'), findsOneWidget);
    });
  });
}
