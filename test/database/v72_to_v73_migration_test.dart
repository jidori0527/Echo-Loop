import 'dart:io';

import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/utils/german_forms.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('v72 → v73 learned_word_forms 补列并回填词元', () async {
    final directory = await Directory.systemTemp.createTemp('db-v73-test-');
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

    final raw = sqlite.sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 72');
    raw.execute('ALTER TABLE learned_word_forms DROP COLUMN lemma');
    raw.close();

    final migrated = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await migrated.customSelect('SELECT 1').get();
    final rows = await migrated
        .customSelect('SELECT word_form, lemma FROM learned_word_forms')
        .get();
    final byForm = {for (final r in rows) r.read<String>('word_form'): r.read<String?>('lemma')};

    expect(migrated.schemaVersion, 73);
    expect(byForm['kinder'], germanLemma('kinder'));
    expect(byForm['haus'], germanLemma('haus'));
    expect(await migrated.learnedWordFormDao.countLemmas(), 2);
    await migrated.close();
  });
}
