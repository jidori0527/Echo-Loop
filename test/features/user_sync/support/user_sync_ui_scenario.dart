import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/features/community_collections/data/community_collection_api.dart';
import 'package:echo_loop/features/community_collections/data/community_collection_repository.dart';
import 'package:echo_loop/features/user_sync/application/user_sync_service.dart';
import 'package:echo_loop/features/user_sync/application/sync_manager.dart';
import 'package:echo_loop/features/user_sync/data/sync_repository.dart';
import 'package:echo_loop/features/user_sync/providers/user_sync_providers.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../integration_test/helpers/app_interaction_simulator.dart';
import 'memory_sync_server.dart';
import 'sync_test_tile.dart';

/// 单一场景同时用于 widget 回归和已有原生交互模拟器入口。
void userSyncUiScenario({bool hasCloudHistory = false}) {
  testWidgets(hasCloudHistory ? '社区订阅三种策略显示及云端替换警告' : '社区订阅首次选择完整往返并保留安全确认日志', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('zh'));
    final database = AppDatabase(
      NativeDatabase.memory(setup: configureAppDatabaseConnection),
    );
    final repository = SyncRepository(
      database: database,
      createClientId: () => 'ui-client',
    );
    final directory = Directory.systemTemp.createTempSync('user-sync-ui-');
    final apiDio = Dio();
    final collections = CommunityCollectionRepository(
      database: database,
      api: CommunityCollectionApi.withDio(apiDio),
      docsDir: () async => directory,
    );
    final server = MemoryServer()..version = hasCloudHistory ? 3 : 0;
    final service = UserSyncService(
      repository: repository,
      collections: collections,
      createRemote: (_) => server,
      currentUserId: () => 'user-a',
      refreshLocal: () async {},
      refreshContent: (_) async {},
    );
    final container = ProviderContainer(
      overrides: [userSyncServiceProvider.overrideWithValue(service)],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.runAsync(() async {
        await service.dispose();
        await database.close();
        apiDio.close();
        directory.deleteSync(recursive: true);
      });
    });
    final simulator = AppInteractionSimulator(tester);
    // 会话建立时会自动完成首次同步并写出安全确认日志，记在启动前也要核验。
    simulator.markLogBaseline();
    await tester.runAsync(() async {
      await database.collectionDao.upsert(
        CollectionsCompanion.insert(
          id: 'legacy',
          name: '旧订阅',
          source: const Value('community'),
          remoteId: const Value(collectionId),
          createdDate: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      );
      await service.onSessionChanged('user-a');
    });
    await simulator.launch(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: ListView(children: [SyncTestTile()])),
        ),
      ),
    );
    await simulator.waitFor(find.widgetWithText(ListTile, '同步数据'));
    if (hasCloudHistory) {
      await simulator.tap(
        find.widgetWithText(ListTile, '同步数据'),
        action: 'open_initial_sync_choice',
      );
      expect(find.text(l10n.userSyncTitle), findsOneWidget);
      expect(find.text(l10n.userSyncScope), findsOneWidget);
      expect(find.text(l10n.userSyncDeferredSetupHint), findsOneWidget);
      expect(find.textContaining('本机订阅'), findsNothing);
      expect(find.text(l10n.userSyncCloud), findsOneWidget);
      expect(find.text(l10n.userSyncMerge), findsOneWidget);
      expect(find.text(l10n.userSyncLocal), findsOneWidget);
      await simulator.tap(
        find.text(l10n.userSyncCloud),
        action: 'select_cloud_subscriptions',
      );
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('学习记录尚未上云'), findsNothing);
      final syncCompleted = service.states.firstWhere(
        (state) =>
            state.phase == SyncPhase.idle &&
            !state.awaitingChoice &&
            !state.isInitializing,
      );
      await tester.runAsync(() async {
        await simulator.tap(
          find.text(l10n.userSyncStart),
          action: 'confirm_initial_sync_choice',
        );
        await syncCompleted.timeout(const Duration(seconds: 10));
      });
    } else {
      expect(find.byType(AlertDialog), findsNothing);
    }
    // 后台轮询可持续安排帧；等待明确业务目标，不要求原生窗口全局静止。
    await tester.pump(const Duration(milliseconds: 100));
    final client = await tester.runAsync(
      () => repository.getOrCreateClient('user-a'),
    );
    expect(client!.firstSyncCompleted, isTrue);
    expect(client.acknowledgedMutationId, hasCloudHistory ? 0 : 1);
    expect(server.subscribed, !hasCloudHistory);
    final messages = simulator.logsSinceLaunch
        .map((entry) => entry.message)
        .toList();
    final choice = messages.indexWhere(
      (message) => message.contains('event=initial_choice_saved'),
    );
    final completed = messages.indexWhere(
      (message) => message.contains('event=first_sync_completed'),
    );
    expect(choice, greaterThanOrEqualTo(0));
    expect(completed, greaterThan(choice));
    final expectedStrategy = hasCloudHistory ? 'cloud' : 'merge';
    expect(
      messages.any(
        (message) => message.contains(
          'event=initial_choice_saved strategy=$expectedStrategy',
        ),
      ),
      isTrue,
    );
    expect(messages.any((message) => message.contains('同步业务失败')), isFalse);
  });
}
