import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/database/daos/audio_item_dao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

AppDatabase _createDb() => AppDatabase(
  NativeDatabase.memory(
    setup: (db) {
      db.execute('PRAGMA foreign_keys = ON');
    },
  ),
);

void main() {
  late AppDatabase db;

  setUp(() {
    db = _createDb();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seed({
    String? srt,
    String? words,
    int sentences = 0,
    int wordCount = 0,
    int? source,
    String? language,
  }) {
    return db.audioItemDao.upsert(
      AudioItemsCompanion(
        id: const Value('a1'),
        name: const Value('A1'),
        addedDate: Value(DateTime.utc(2026)),
        updatedAt: Value(DateTime.utc(2026)),
        transcriptSrt: Value(srt),
        wordTimestampsJson: Value(words),
        sentenceCount: Value(sentences),
        wordCount: Value(wordCount),
        transcriptSource: Value(source),
        transcriptLanguage: Value(language),
      ),
    );
  }

  test('覆盖旧字幕前自动记历史（旧 SRT/词级/计数/来源），同内容不重复记', () async {
    await seed(
      srt: 'old-srt',
      words: '[{"word":"hallo"}]',
      sentences: 6,
      wordCount: 12,
      source: 1,
      language: 'de',
    );
    await db.audioItemDao.saveTranscriptContent(
      'a1',
      srt: 'new-srt',
      wordTimestampsJson: '[]',
    );
    final versions = await db.audioItemDao.listSubtitleVersions('a1');
    expect(versions, hasLength(1));
    expect(versions.first.transcriptSrt, 'old-srt');
    expect(versions.first.wordTimestampsJson, '[{"word":"hallo"}]');
    expect(versions.first.sentenceCount, 6);
    expect(versions.first.wordCount, 12);
    expect(versions.first.transcriptSource, 1);
    expect(versions.first.transcriptLanguage, 'de');

    // 相同内容再写一次不记录
    await db.audioItemDao.saveTranscriptContent(
      'a1',
      srt: 'new-srt',
      wordTimestampsJson: '[]',
    );
    expect(await db.audioItemDao.listSubtitleVersions('a1'), hasLength(1));
  });

  test('清空字幕保留历史，恢复后字段全部还原', () async {
    await seed(
      srt: 'good-srt',
      words: '[{"word":"eins"}]',
      sentences: 4,
      wordCount: 9,
      source: 1,
      language: 'de',
    );
    await db.audioItemDao.updateTranscriptSrt('a1', null);
    expect(await db.audioItemDao.getTranscriptSrt('a1'), isNull);
    final version = (await db.audioItemDao.listSubtitleVersions('a1')).single;
    expect(version.transcriptSrt, 'good-srt');

    // 模拟删除流程：词级时间戳随后也被清空
    await db.audioItemDao.updateWordTimestamps('a1', null);
    expect(await db.audioItemDao.restoreSubtitleVersion(version.id), isTrue);
    final row = await db.audioItemDao.getById('a1');
    expect(row?.transcriptSrt, 'good-srt');
    expect(row?.wordTimestampsJson, '[{"word":"eins"}]');
    expect(row?.sentenceCount, 4);
    expect(row?.wordCount, 9);
    expect(row?.transcriptSource, 1);
    expect(row?.transcriptLanguage, 'de');
    // 恢复前是空字幕，不记历史
    expect(await db.audioItemDao.listSubtitleVersions('a1'), hasLength(1));
  });

  test('恢复前当前内容也进历史，可再撤回；不存在的版本返回 false', () async {
    await seed(srt: 'v1');
    await db.audioItemDao.saveTranscriptContent(
      'a1',
      srt: 'v2',
      wordTimestampsJson: null,
    );
    final v1 = (await db.audioItemDao.listSubtitleVersions('a1')).single;
    expect(v1.transcriptSrt, 'v1');

    expect(await db.audioItemDao.restoreSubtitleVersion(v1.id), isTrue);
    expect(await db.audioItemDao.getTranscriptSrt('a1'), 'v1');
    final after = await db.audioItemDao.listSubtitleVersions('a1');
    expect(after, hasLength(2));
    expect(after.first.transcriptSrt, 'v2'); // 最新在最前

    expect(
      await db.audioItemDao.restoreSubtitleVersion(after.first.id),
      isTrue,
    );
    expect(await db.audioItemDao.getTranscriptSrt('a1'), 'v2');
    // 相同字幕内容不重复存档
    expect(await db.audioItemDao.listSubtitleVersions('a1'), hasLength(2));
    expect(await db.audioItemDao.restoreSubtitleVersion(999999), isFalse);
  });

  test('硬删除素材时同时清理该素材的字幕历史', () async {
    await seed(srt: 'v1');
    await db.audioItemDao.saveTranscriptContent(
      'a1',
      srt: 'v2',
      wordTimestampsJson: null,
    );
    expect(await db.audioItemDao.listSubtitleVersions('a1'), hasLength(1));

    await db.audioItemDao.hardDeleteMany({'a1'});

    expect(await db.audioItemDao.listSubtitleVersions('a1'), isEmpty);
    expect(await db.audioItemDao.getById('a1'), isNull);
  });

  test('历史版本最多保留 kMaxSubtitleVersions 条，裁剪最旧', () async {
    await seed(srt: 'srt-0');
    for (var i = 1; i <= 25; i++) {
      await db.audioItemDao.saveTranscriptContent(
        'a1',
        srt: 'srt-$i',
        wordTimestampsJson: null,
      );
    }
    final versions = await db.audioItemDao.listSubtitleVersions(
      'a1',
      limit: 100,
    );
    expect(versions, hasLength(kMaxSubtitleVersions));
    expect(versions.first.transcriptSrt, 'srt-24');
    expect(versions.last.transcriptSrt, 'srt-5');
  });

  test('v82 旧库升到 v84 自动建 subtitle_versions 表', () async {
    final directory = Directory.systemTemp.createTempSync('v82_v83_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(NativeDatabase(file));
    await database.audioItemDao.upsert(
      AudioItemsCompanion.insert(
        id: 'legacy',
        name: 'legacy',
        addedDate: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        transcriptSrt: const Value('legacy-srt'),
      ),
    );
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('DROP TABLE subtitle_versions');
      raw.execute('PRAGMA user_version = 82');
    } finally {
      raw.close();
    }

    database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);

    expect(database.schemaVersion, 84);
    expect(AppDatabase.currentSchemaVersion, 84);
    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
        .get();
    expect(
      tables.map((row) => row.read<String>('name')),
      contains('subtitle_versions'),
    );
    expect(await database.audioItemDao.listSubtitleVersions('legacy'), isEmpty);
  });

  test('v83 德语版旧库升到 v84 补齐社区列与合集统计', () async {
    final directory = Directory.systemTemp.createTempSync('v83_v84_fork_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/echo_loop.db');

    var database = AppDatabase(NativeDatabase(file));
    await database.audioItemDao.upsert(
      AudioItemsCompanion.insert(
        id: 'legacy',
        name: 'legacy',
        addedDate: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
    await database.close();

    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('ALTER TABLE audio_items DROP COLUMN community_tags_json');
      raw.execute(
        'ALTER TABLE audio_items DROP COLUMN key_vocabulary_json',
      );
      raw.execute('ALTER TABLE collections DROP COLUMN vocabulary_count');
      raw.execute('ALTER TABLE collections DROP COLUMN difficulty_min');
      raw.execute('ALTER TABLE collections DROP COLUMN difficulty_max');
      raw.execute('PRAGMA user_version = 83');
    } finally {
      raw.close();
    }

    database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);

    expect(database.schemaVersion, 84);
    final audioCols = await database
        .customSelect("PRAGMA table_info('audio_items')")
        .get();
    expect(
      audioCols.map((row) => row.read<String>('name')),
      containsAll(['community_tags_json', 'key_vocabulary_json']),
    );
    final collectionCols = await database
        .customSelect("PRAGMA table_info('collections')")
        .get();
    expect(
      collectionCols.map((row) => row.read<String>('name')),
      containsAll(['vocabulary_count', 'difficulty_min', 'difficulty_max']),
    );
  });
}
