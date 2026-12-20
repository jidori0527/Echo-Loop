import 'dart:io';

import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/utils/german_forms.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('v73 → v74 learned_word_forms 补列并回填词元，同时补网盘来源列', () async {
    final directory = await Directory.systemTemp.createTemp('db-v74-test-');
    addTearDown(() async {
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    final file = File('${directory.path}/legacy.db');

    final seed = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await seed.customSelect('SELECT 1').get();
    await seed.learnedWordFormDao.insertIfAbsentAll({
      'kinder': DateTime(2026, 3, 12, 10),
      'haus': DateTime(2026, 3, 12, 10),
    });
    await seed.close();

    // 模拟德语版 v73 库：有 lemma 列，但 collections 还没有网盘来源三列。
    final raw = sqlite.sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 73');
    raw.execute('ALTER TABLE learned_word_forms DROP COLUMN lemma');
    for (final column in [
      'cloud_provider',
      'cloud_account_id',
      'cloud_folder_path',
    ]) {
      raw.execute('ALTER TABLE collections DROP COLUMN $column');
    }
    raw.close();

    final migrated = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await migrated.customSelect('SELECT 1').get();
    final rows = await migrated
        .customSelect('SELECT word_form, lemma FROM learned_word_forms')
        .get();
    final byForm = {
      for (final r in rows)
        r.read<String>('word_form'): r.read<String?>('lemma'),
    };

    expect(migrated.schemaVersion, AppDatabase.currentSchemaVersion);
    expect(byForm['kinder'], germanLemma('kinder'));
    expect(byForm['haus'], germanLemma('haus'));
    expect(await migrated.learnedWordFormDao.countLemmas(), 2);
    final columns = await migrated
        .customSelect(
          "SELECT name FROM pragma_table_info('collections') WHERE name IN "
          "('cloud_provider','cloud_account_id','cloud_folder_path')",
        )
        .get();
    expect(columns.map((r) => r.read<String>('name')).toSet(), {
      'cloud_provider',
      'cloud_account_id',
      'cloud_folder_path',
    });
    await migrated.close();
  });
}
