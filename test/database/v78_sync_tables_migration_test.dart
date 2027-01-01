import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 正式版 v72 没有同步表，升级到 v77 后仍可能缺失。
  for (final version in [72, 77]) {
    test('v$version 缺少同步表时升级后补建同步表', () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            configureAppDatabaseConnection(raw);
            raw.execute('CREATE TABLE collections (id TEXT PRIMARY KEY)');
            raw.execute('PRAGMA user_version = $version');
          },
        ),
      );
      addTearDown(db.close);
      for (final table in ['sync_client_states', 'sync_mutations', 'sync_authoritative_records']) {
        final count = await db
            .customSelect('SELECT COUNT(*) AS c FROM $table')
            .getSingle();
        expect(count.read<int>('c'), 0);
      }
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });
  }
}
