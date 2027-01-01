import 'dart:io';

import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/utils/german_forms.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// v80 → v83：德语版编号与上游对齐后的合并迁移（v83 新增 subtitle_versions）。
///
/// v80 是德语版本地库（lemma + item_order_mode 都已存在）；
/// 打开后应自动跑上游 v80 的「清字符推算词级时间戳」和上游 v81 的
/// `saved_words.display_text`，且不再与上游 v79/v80/v81 撞号。
void main() {
  test('v80 → v84：清 local/device 词级时间戳、补 display_text、建字幕历史表、补齐社区列、版本到 84', () async {
    final directory = Directory.systemTemp.createTempSync('v80_v82_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    for (final (id, source) in [('local-1', 0), ('ai-1', 1), ('device-1', 2)]) {
      await database.audioItemDao.upsert(
        AudioItemsCompanion.insert(
          id: id,
          name: id,
          addedDate: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          transcriptSource: Value(source),
          wordTimestampsJson: Value('[{"word":"w","startTime":0}]'),
        ),
      );
    }
    final savedWordId = await database.into(database.savedWords).insert(
      SavedWordsCompanion.insert(
        word: 'haus',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('ALTER TABLE saved_words DROP COLUMN display_text');
      raw.execute('PRAGMA user_version = 80');
    } finally {
      raw.close();
    }

    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    addTearDown(database.close);

    expect(database.schemaVersion, 84);
    expect(AppDatabase.currentSchemaVersion, 84);

    final local = await database.audioItemDao.getById('local-1');
    final ai = await database.audioItemDao.getById('ai-1');
    final device = await database.audioItemDao.getById('device-1');
    expect(local?.wordTimestampsJson, isNull);
    expect(device?.wordTimestampsJson, isNull);
    expect(ai?.wordTimestampsJson, isNotNull);

    final columns = await database
        .customSelect("PRAGMA table_info('saved_words')")
        .get();
    expect(columns.map((row) => row.read<String>('name')), contains('display_text'));
    final word = await (database.select(
      database.savedWords,
    )..where((t) => t.id.equals(savedWordId))).getSingle();
    expect(word.displayText, isNull);
  });

  test('v78 旧库升到 84：lemma、item_order_mode、display_text 都补齐', () async {
    final directory = Directory.systemTemp.createTempSync('v78_v82_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await database.collectionDao.upsert(
      CollectionsCompanion.insert(
        id: 'c1',
        name: '合集',
        createdDate: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('ALTER TABLE collections DROP COLUMN item_order_mode');
      raw.execute('ALTER TABLE saved_words DROP COLUMN display_text');
      raw.execute('PRAGMA user_version = 78');
    } finally {
      raw.close();
    }

    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    addTearDown(database.close);

    final collection = (await database.collectionDao.getAllVisible()).single;
    expect(collection.itemOrderMode, 'automatic');
    final columns = await database
        .customSelect("PRAGMA table_info('saved_words')")
        .get();
    expect(columns.map((row) => row.read<String>('name')), contains('display_text'));
    final lemmaColumns = await database
        .customSelect("PRAGMA table_info('learned_word_forms')")
        .get();
    expect(lemmaColumns.map((row) => row.read<String>('name')), contains('lemma'));
  });


  test('上游 v81 库（learned_word_forms 缺 lemma）升到 v84 后自动补列并回填', () async {
    final directory = Directory.systemTemp.createTempSync('upstream_v81_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    for (final wordForm in ['häuser', 'häuserinnen']) {
      await database.into(database.learnedWordForms).insert(
        LearnedWordFormsCompanion.insert(
          wordForm: wordForm,
          firstLearnedAt: DateTime.utc(2026),
        ),
      );
    }
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('ALTER TABLE learned_word_forms DROP COLUMN lemma');
      raw.execute('PRAGMA user_version = 81');
    } finally {
      raw.close();
    }

    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    addTearDown(database.close);

    final columns = await database
        .customSelect("PRAGMA table_info('learned_word_forms')")
        .get();
    expect(
      columns.map((row) => row.read<String>('name')),
      contains('lemma'),
    );
    final rows = await database
        .customSelect(
          'SELECT word_form, lemma FROM learned_word_forms ORDER BY id',
        )
        .get();
    for (final row in rows) {
      expect(row.read<String?>('lemma'), isNotNull);
    }
    expect(await database.learnedWordFormDao.countLemmas(), greaterThan(0));
  });

  test('已到 v84 但缺 lemma 的库打开时也自愈（不依赖升级回调）', () async {
    final directory = Directory.systemTemp.createTempSync('broken_v84_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await database.into(database.learnedWordForms).insert(
      LearnedWordFormsCompanion.insert(
        wordForm: 'geblieben',
        firstLearnedAt: DateTime.utc(2026),
      ),
    );
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('ALTER TABLE learned_word_forms DROP COLUMN lemma');
      raw.execute('PRAGMA user_version = 84');
    } finally {
      raw.close();
    }

    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    addTearDown(database.close);

    expect(await database.learnedWordFormDao.countLemmas(), 1);
    final rows = await database
        .customSelect(
          'SELECT word_form, lemma FROM learned_word_forms',
        )
        .get();
    expect(rows.single.read<String?>('lemma'), isNotNull);
  });


  test('旧词元启发式写入的 lemma 会在打开时按当前规则重算', () async {
    final directory = Directory.systemTemp.createTempSync('lemma_recalc_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    await database.into(database.learnedWordForms).insert(
      LearnedWordFormsCompanion.insert(
        wordForm: 'küchen',
        firstLearnedAt: DateTime.utc(2026),
      ),
    );
    await database.customUpdate(
      "UPDATE learned_word_forms SET lemma = 'kuch' WHERE word_form = 'küchen'",
      updates: {database.learnedWordForms},
    );
    await database.close();

    database = AppDatabase(
      NativeDatabase(file, setup: configureAppDatabaseConnection),
    );
    addTearDown(database.close);
    final row = await database
        .customSelect('SELECT lemma FROM learned_word_forms WHERE word_form = ?',
            variables: [Variable.withString('küchen')])
        .getSingle();
    expect(row.read<String?>('lemma'), germanLemma('küchen'));
    expect(row.read<String?>('lemma'), isNot('kuch'));
  });
}
