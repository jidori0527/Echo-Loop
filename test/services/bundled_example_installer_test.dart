import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/services/app_logger.dart';
import 'package:echo_loop/services/bundled_example_installer.dart';
import 'package:echo_loop/utils/app_data_dir.dart';

AppDatabase _createDb() {
  return AppDatabase(
    NativeDatabase.memory(
      setup: (db) {
        db.execute('PRAGMA foreign_keys = ON');
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase db;
  late SharedPreferences prefs;
  BundledExampleInstaller installer() {
    return BundledExampleInstaller(db, prefs, assetBundle: _FakeAssets());
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'bundled_example_installer_',
    );
    appDataDirectoryOverride = tempDir;
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = _createDb();
    AppLogger.instance.clear();
  });

  tearDown(() async {
    appDataDirectoryOverride = null;
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('空库首次安装 4 条带完整德语字幕的示例', () async {
    await installer().installOnFirstLaunch();

    final collections = await db.collectionDao.getAllActive();
    expect(collections, hasLength(1));
    expect(collections.single.id, BundledExampleInstaller.collectionId);
    expect(collections.single.name, '德语示例');

    final audioIds = await db.collectionDao.getAudioIds(
      BundledExampleInstaller.collectionId,
    );
    expect(audioIds, [
      'bundled-example-audio-a1',
      'bundled-example-audio-a2',
      'bundled-example-audio-b1',
      'bundled-example-audio-b2',
    ]);

    final items = await db.audioItemDao.getAllActive();
    expect(items, hasLength(4));
    for (final item in items) {
      expect(item.audioPath, startsWith('audios/'));
      expect(item.transcriptPath, isNull);
      expect(item.transcriptSrt, isNotEmpty);
      expect(item.wordTimestampsJson, isNotEmpty);
      expect(item.transcriptSource, 1);
      expect(item.transcriptLanguage, 'de');
      expect(await File('${tempDir.path}/${item.audioPath}').exists(), isTrue);
    }
    final a1 = await db.audioItemDao.getById('bundled-example-audio-a1');
    expect(a1!.name, 'A1 - Im Café');
    expect(a1.totalDuration, 18);
    expect(a1.sentenceCount, 6);
    expect(a1.wordCount, 45);
    expect(a1.transcriptSrt, contains('Guten Tag'));
    expect(a1.wordTimestampsJson, contains('"Guten"'));
    expect(prefs.getBool('bundled_example_installed'), isTrue);
    expect(AppLogger.instance.entries.last.message, '安装完成：4 条示例已写入');
  });

  test('已安装示例后再次启动时跳过安装', () async {
    await installer().installOnFirstLaunch();
    final audioFile = File('${tempDir.path}/audios/A1 - Im Café.m4a');
    await audioFile.writeAsString('user-edited');

    await installer().installOnFirstLaunch();

    expect(await db.audioItemDao.getAllActive(), hasLength(4));
    expect(await audioFile.readAsString(), 'user-edited');
    expect(AppLogger.instance.entries.last.message, '安装跳过：此前已处理');
  });

  test('用户手动删光示例后不会重新安装', () async {
    await installer().installOnFirstLaunch();
    await db.audioItemDao.hardDeleteMany({
      'bundled-example-audio-a1',
      'bundled-example-audio-a2',
      'bundled-example-audio-b1',
      'bundled-example-audio-b2',
    });

    await installer().installOnFirstLaunch();

    expect(await db.audioItemDao.getAllActive(), isEmpty);
    expect(AppLogger.instance.entries.last.message, '安装跳过：此前已处理');
  });

  test('非空用户库且无旧示例时不自动插入 examples', () async {
    final now = DateTime.now();
    await db
        .into(db.audioItems)
        .insert(
          AudioItemsCompanion.insert(
            id: 'user-audio-1',
            name: 'User Audio',
            audioPath: const Value('audios/user.m4a'),
            addedDate: now,
            updatedAt: now,
          ),
        );

    await installer().installOnFirstLaunch();

    final items = await db.audioItemDao.getAllActive();
    expect(items, hasLength(1));
    expect(items.single.id, 'user-audio-1');
    expect(
      await db.collectionDao.getById(BundledExampleInstaller.collectionId),
      isNull,
    );
    expect(prefs.getBool('bundled_example_installed'), isTrue);
    expect(AppLogger.instance.entries.last.message, '安装跳过：已有用户音频，已标记为完成');
  });
}

class _FakeAssets extends AssetBundle {
  static const _assets = {
    'assets/demo/A1 - Im Café.m4a': 'a1',
    'assets/demo/A1 - Im Café.srt': 'Guten Tag! Was möchten Sie bestellen?',
    'assets/demo/A1 - Im Café.words.json': '[{"word":"Guten"}]',
    'assets/demo/A2 - Die neue Wohnung.m4a': 'a2',
    'assets/demo/A2 - Die neue Wohnung.srt': 'Hallo Frau Meier.',
    'assets/demo/A2 - Die neue Wohnung.words.json': '[{"word":"Hallo"}]',
    'assets/demo/B1 - Beim Arzt.m4a': 'b1',
    'assets/demo/B1 - Beim Arzt.srt': 'Guten Morgen.',
    'assets/demo/B1 - Beim Arzt.words.json': '[{"word":"Guten"}]',
    'assets/demo/B2 - Das Bewerbungsgespräch.m4a': 'b2',
    'assets/demo/B2 - Das Bewerbungsgespräch.srt': 'Vielen Dank.',
    'assets/demo/B2 - Das Bewerbungsgespräch.words.json': '[{"word":"Vielen"}]',
  };

  @override
  Future<ByteData> load(String key) async {
    final value = _assets[key];
    if (value == null) {
      throw StateError('Missing fake asset: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(value)));
  }
}
