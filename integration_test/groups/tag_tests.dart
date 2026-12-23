/// 标签管理集成测试
///
/// 验证标签的创建、关联音频、显示标签 chips、删除标签等管理流程。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/widgets/edit_tag_membership_sheet.dart';

import '../../test/helpers/svg_icon_finder.dart';
import '../helpers/g1app_helpers.dart';

const _collectionName = 'Test Collection';
const _audioName = 'Test Audio';

void _useCompactViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(500, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

/// 通过底部导航进入资源库，并打开测试合集详情页。
Future<void> _goToTestAudioList(WidgetTester tester) async {
  await g1appWaitForApp(tester);
  final l10n = g1appL10n(tester);
  final navigationBar = find.byType(NavigationBar);
  if (navigationBar.evaluate().isNotEmpty) {
    await tester.tap(
      find
          .descendant(of: navigationBar, matching: find.text(l10n.library))
          .first,
    );
  } else {
    await tester.tap(
      find
          .descendant(
            of: find.byType(NavigationRail),
            matching: find.text(l10n.library),
          )
          .first,
    );
  }
  await g1appWaitFor(tester, find.text(_collectionName), '资源库应显示测试合集');
  await tester.tap(find.text(_collectionName).first);
  await g1appWaitFor(tester, find.text(_audioName), '合集详情应显示测试音频');
  await g1appPump(tester);
}

/// 打开音频条目菜单并进入「管理标签」底部面板。
Future<void> _openManageTagsSheet(WidgetTester tester) async {
  final l10n = g1appL10n(tester);
  final menuButton = find.byKey(const Key('audio_list_tile_menu_hit_area'));
  await g1appWaitFor(tester, menuButton, '音频条目应显示更多菜单入口');
  await tester.tap(menuButton.last);
  await g1appWaitFor(
    tester,
    find.text(l10n.audioMenuMoreActions),
    '音频菜单应显示「更多」子菜单',
  );
  await tester.tap(find.text(l10n.audioMenuMoreActions).last);
  await g1appWaitFor(tester, find.text(l10n.manageTags), '更多子菜单应显示「管理标签」');
  await tester.tap(find.text(l10n.manageTags).last);
  await g1appWaitFor(tester, find.byType(EditTagMembershipSheet), '应打开标签管理面板');
  await g1appPump(tester);
}

/// 标签管理相关集成测试
void tagTests() {
  group('流程 9：标签管理', () {
    testWidgets('创建标签并关联音频后显示彩色 chip', (tester) async {
      _useCompactViewport(tester);
      await tester.pumpWidget(createG1AppWithAudio());
      await _goToTestAudioList(tester);

      // 验证音频项存在
      expect(find.text(_audioName), findsOneWidget);

      // 打开管理标签面板
      await _openManageTagsSheet(tester);
      final l10n = g1appL10n(tester);

      // BottomSheet 应出现 — 显示空状态文本
      expect(find.text(l10n.noTagsYet), findsWidgets);

      // 点击"创建标签"
      await tester.tap(find.text(l10n.createTag).first);
      await g1appWaitFor(tester, find.byType(TextField), '创建标签对话框应显示输入框');

      // 输入标签名称
      await tester.enterText(find.byType(TextField), 'Business English');
      await g1appPump(tester);

      // 点击添加按钮
      await tester.tap(find.text(l10n.add).last);
      await g1appWaitFor(tester, find.byType(CheckboxListTile), '新标签应出现在标签列表');
      await g1appPump(tester);

      // 即时生效 — 标签自动创建并关联
      // 标签在 Sheet 列表中显示且自动勾选
      final checkbox = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(checkbox.value, isTrue);

      // 关闭 BottomSheet — 点击 Sheet 外部（屏幕顶部 scrim 区域）
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      await tester.tapAt(Offset(size.width / 2, 10));
      await g1appWaitForAbsent(
        tester,
        find.byType(EditTagMembershipSheet),
        '关闭标签面板',
      );

      // 返回音频列表 — 应能看到彩色标签 chip
      expect(find.text('Business English'), findsAtLeast(1));
    });

    testWidgets('删除标签后从列表和音频中移除', (tester) async {
      _useCompactViewport(tester);
      await tester.pumpWidget(createG1AppWithAudio());
      await _goToTestAudioList(tester);
      await _openManageTagsSheet(tester);
      final l10n = g1appL10n(tester);

      // 先创建一个标签
      await tester.tap(find.text(l10n.createTag).first);
      await g1appWaitFor(tester, find.byType(TextField), '创建标签对话框应显示输入框');
      await tester.enterText(find.byType(TextField), 'ToDelete');
      await g1appPump(tester);
      await tester.tap(find.text(l10n.add).last);
      await g1appWaitFor(tester, find.text('ToDelete'), '新标签应出现在标签列表');

      // 标签已创建且关联
      expect(find.text('ToDelete'), findsAtLeast(1));

      // 点击删除按钮
      final deleteButton = find.descendant(
        of: find.byType(EditTagMembershipSheet),
        matching: svgIcon('assets/icon/trash-bin.svg'),
      );
      await g1appWaitFor(tester, deleteButton, '标签行应显示删除按钮');
      await tester.tap(deleteButton.first);
      await g1appWaitFor(tester, find.text(l10n.deleteTag), '点击删除应弹出确认对话框');

      // 确认对话框应出现
      expect(find.text(l10n.deleteTag), findsOneWidget);

      // 确认删除
      await tester.tap(find.text(l10n.delete).last);
      await g1appWaitFor(tester, find.text(l10n.noTagsYet), '删除后应回到标签空状态');

      // Sheet 内标签消失，回到空状态
      expect(find.text(l10n.noTagsYet), findsOneWidget);

      // 关闭 BottomSheet
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      await tester.tapAt(Offset(size.width / 2, 10));
      await g1appWaitForAbsent(
        tester,
        find.byType(EditTagMembershipSheet),
        '关闭标签面板',
      );

      // 音频列表上也不再有标签 chip
      expect(find.text('ToDelete'), findsNothing);
    });
  });
}
