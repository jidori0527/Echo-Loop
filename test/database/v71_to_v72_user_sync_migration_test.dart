import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('v71→v72 保留旧社区订阅及资料，新增同步表且数据持久', () async {
    final directory = Directory.systemTemp.createTempSync('user_sync_v71_v72_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');
    var database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await database.collectionDao.upsert(
      CollectionsCompanion.insert(
        id: 'legacy-local',
        name: '旧版合集',
        createdDate: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        source: const Value('community'),
        remoteId: const Value('remote-1'),
      ),
    );
    await database.audioItemDao.upsert(
      AudioItemsCompanion.insert(
        id: 'audio-1',
        name: '旧音频',
        addedDate: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
    await database.collectionDao.addAudio('legacy-local', 'audio-1');
    await database.close();
    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('DROP TABLE sync_mutations');
      raw.execute('DROP TABLE sync_authoritative_records');
      raw.execute('DROP TABLE sync_client_states');
      raw.execute('PRAGMA user_version = 71');
    } finally {
      raw.close();
    }
    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    expect(
      (await database.collectionDao.getByRemoteId('remote-1'))?.name,
      '旧版合集',
    );
    expect(await database.collectionDao.getAudioIds('legacy-local'), [
      'audio-1',
    ]);
    expect((await database.audioItemDao.getById('audio-1'))?.name, '旧音频');
    final syncTables = (await database
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type='table' "
              "AND name IN ('sync_client_states','sync_mutations',"
              "'sync_authoritative_records')",
            )
            .get())
        .map((row) => row.read<String>('name'))
        .toSet();
    expect(syncTables, {
      'sync_client_states',
      'sync_mutations',
      'sync_authoritative_records',
    });
    for (final table in ['sync_client_states', 'sync_mutations', 'sync_authoritative_records']) {
      final count = await database
          .customSelect('SELECT COUNT(*) AS c FROM $table')
          .getSingle();
      expect(count.read<int>('c'), 0);
    }
    await database.close();
    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    addTearDown(database.close);
    expect(
      (await database.collectionDao.getByRemoteId('remote-1'))?.name,
      '旧版合集',
    );
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), AppDatabase.currentSchemaVersion);
    expect(
      await database.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });
}
