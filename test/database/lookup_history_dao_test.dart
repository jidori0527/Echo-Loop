import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/database/tables/lookup_histories.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  DateTime at(int second) => DateTime(2026, 1, 1, 0, 0, second);

  group('LookupHistoryDao', () {
    test('最近查询排在前面', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('apple', at(1));
      await dao.record('banana', at(2));

      final rows = await dao.watchRecent().first;

      expect(rows.map((row) => row.word), ['banana', 'apple']);
    });

    test('同一词只保留一条并刷新查询时间', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('apple', at(1));
      await dao.record('banana', at(2));
      await dao.record('apple', at(3));

      final rows = await dao.watchRecent().first;

      expect(rows.map((row) => row.word), ['apple', 'banana']);
      expect(rows.first.lookedUpAt, at(3));
    });

    test('超过上限时裁剪为最近的 20 条', () async {
      final dao = db.lookupHistoryDao;
      for (var i = 0; i < kLookupHistoryLimit + 5; i++) {
        await dao.record('word$i', at(i));
      }

      final rows = await dao.watchRecent().first;

      expect(rows, hasLength(kLookupHistoryLimit));
      expect(rows.first.word, 'word${kLookupHistoryLimit + 4}');
      expect(rows.last.word, 'word5');
    });

    test('清空后没有历史', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('apple', at(1));

      await dao.clear();

      expect(await dao.watchRecent().first, isEmpty);
    });

    test('旧小写记录重查后更新为最近输入写法并保持倒序', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('Apfel', at(0));
      await dao.record('haus', at(1));
      await dao.record('Haus', at(2));

      final rows = await dao.watchRecent().first;

      expect(rows.map((row) => row.word), ['Haus', 'Apfel']);
      expect(rows.first.lookedUpAt, at(2));
    });

    test('Haus 重复查询只保留一条并刷新时间', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('Haus', at(1));
      await dao.record('Haus', at(2));

      final rows = await dao.watchRecent().first;

      expect(rows, hasLength(1));
      expect(rows.single.word, 'Haus');
      expect(rows.single.lookedUpAt, at(2));
    });

    test('Häuser 重查只保留一条并更新大小写', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('Häuser', at(1));
      await dao.record('häuser', at(2));

      final rows = await dao.watchRecent().first;

      expect(rows, hasLength(1));
      expect(rows.single.word, 'häuser');
      expect(rows.single.lookedUpAt, at(2));
    });

    test('变音字母区分不同词，不折叠成普通字母', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('Häuser', at(1));
      await dao.record('Hauser', at(2));
      await dao.record('Mädchen', at(3));
      await dao.record('Madchen', at(4));

      final rows = await dao.watchRecent().first;

      expect(rows.map((row) => row.word), [
        'Madchen',
        'Mädchen',
        'Hauser',
        'Häuser',
      ]);
    });

    test('Straße 与 Strasse 不合并，同词大小写仍更新为最近输入', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('Straße', at(1));
      await dao.record('Strasse', at(2));
      await dao.record('straße', at(3));

      final rows = await dao.watchRecent().first;

      expect(rows.map((row) => row.word), ['straße', 'Strasse']);
      expect(rows.first.lookedUpAt, at(3));
    });

    test('弯撇号与直撇号按 normalizeWord 去重，保留最近输入写法', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('It’s', at(1));
      await dao.record("it's", at(2));

      final rows = await dao.watchRecent().first;

      expect(rows, hasLength(1));
      expect(rows.single.word, "it's");
      expect(rows.single.lookedUpAt, at(2));
    });

    test('词组按空白与大小写归一化去重，保留最近输入写法', () async {
      final dao = db.lookupHistoryDao;
      await dao.record('Guten Morgen', at(1));
      await dao.record('guten morgen', at(2));

      final rows = await dao.watchRecent().first;

      expect(rows, hasLength(1));
      expect(rows.single.word, 'guten morgen');
      expect(rows.single.lookedUpAt, at(2));
    });
  });
}
