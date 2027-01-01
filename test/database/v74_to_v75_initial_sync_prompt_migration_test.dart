import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late Directory directory;
  late File file;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('sync-prompt-migration-');
    file = File('${directory.path}/test.sqlite');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  AppDatabase open() =>
      AppDatabase(NativeDatabase(file, setup: configureAppDatabaseConnection));

  test('v74→v75 新增推迟标记默认关闭并保留已有同步状态', () async {
    var database = open();
    await database.into(database.syncClientStates).insert(
      SyncClientStatesCompanion.insert(
        userId: 'user-a',
        clientId: 'migration-client',
        firstSyncCompleted: const Value(true),
        pullCursor: const Value(7),
        updatedAt: DateTime.utc(2026),
      ),
    );
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    raw.execute(
      'ALTER TABLE sync_client_states DROP COLUMN initial_choice_deferred',
    );
    raw.execute('PRAGMA user_version = 74');
    raw.close();

    database = open();
    addTearDown(database.close);
    final migrated = await database.select(database.syncClientStates).getSingle();

    expect(migrated.clientId, 'migration-client');
    expect(migrated.firstSyncCompleted, isTrue);
    expect(migrated.pullCursor, 7);
    expect(migrated.initialChoiceDeferred, isFalse);
  });
}
