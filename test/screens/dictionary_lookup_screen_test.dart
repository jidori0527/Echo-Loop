import 'package:dio/dio.dart';
import 'package:echo_loop/database/app_database.dart';
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/providers/dictionary/dictionary_registry.dart';
import 'package:echo_loop/services/dictionary_service.dart';
import 'package:drift/native.dart';

import 'dart:typed_data';

import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'package:echo_loop/providers/dictionary/lookup_controller.dart';
import 'package:echo_loop/providers/dictionary/lookup_history_provider.dart';
import 'package:echo_loop/models/dictionary/dictionary_entry.dart';
import 'package:echo_loop/models/dictionary/dictionary_lookup_result.dart';
import 'package:echo_loop/providers/pronunciation/pronunciation_providers.dart';
import 'package:echo_loop/providers/saved_sense_group_provider.dart';
import 'package:echo_loop/providers/saved_word_provider.dart';
import 'package:echo_loop/screens/dictionary_lookup_screen.dart';
import 'package:echo_loop/widgets/dictionary/lookup_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// 不发起真实词典请求的查词 controller：状态恒为空，只验证页面的路由与布局。
class _SilentLookupController extends DictionaryLookupController {
  @override
  DictionaryLookupState build(String word, {String? preferredSourceId}) {
    return DictionaryLookupState(
      selectedSourceId: preferredSourceId ?? 'local',
      bySource: const {},
    );
  }
}

/// 返回固定 AI 词组结果的 controller，用于验证例句预热。
class _AiResultLookupController extends DictionaryLookupController {
  @override
  DictionaryLookupState build(String word, {String? preferredSourceId}) {
    return DictionaryLookupState(
      selectedSourceId: 'ai',
      bySource: {'ai': LookupLoaded(AiDictResult(_multiEntry()))},
    );
  }
}

/// 记录 TTS 增量预热的文本，替代真实合成。
final List<String> _prewarmedExamples = [];

MultiWordDictionaryEntry _multiEntry() => MultiWordDictionaryEntry(
  originalExpression: 'machine learning',
  naturalness: '',
  category: '术语',
  pronunciationTips: const [],
  keyPoints: const [],
  meanings: const [
    MultiWordMeaning(
      translation: ['机器学习'],
      examples: [
        ExampleSentence(
          sentence: 'Machine learning improves recommendations.',
          translation: '机器学习改善推荐。',
        ),
      ],
    ),
  ],
  similarExpressions: const [
    SimilarExpression(
      expression: 'deep learning',
      difference: '深度学习是机器学习子领域。',
      sentence: 'Deep learning powers image recognition.',
      translation: '深度学习支持图像识别。',
    ),
  ],
  background: '',
);

/// 无收藏的词集合，避免测试触达真实数据库流。
class _EmptySavedWordTexts extends SavedWordTexts {
  @override
  Stream<Set<String>> build() => Stream.value(const <String>{});
}

/// 无收藏的意群集合，避免测试触达真实数据库流。
class _EmptySavedSenseGroupTexts extends SavedSenseGroupTexts {
  @override
  Stream<Set<String>> build() => Stream.value(const <String>{});
}

/// 记录标题发音预热请求，替代真实的 CDN 与 TTS 调用。
final List<String> _prewarmedWords = [];

/// 记录自动朗读的单词，替代真实播放。
final List<String> _spokenWords = [];

class _RecordingTextPlayback extends TextPlaybackController {
  @override
  Future<void> prewarmWord(String word, {required Object owner}) async {
    _prewarmedWords.add(word);
  }

  @override
  Future<void> speak(String text, {String? key}) async {
    _spokenWords.add(text);
  }

  @override
  Future<void> prewarmText(String text, {required Object owner}) async {
    _prewarmedWords.add(text);
  }

  @override
  Future<void> prewarmTexts(
    Iterable<String> texts, {
    required Object owner,
  }) async {
    _prewarmedExamples.addAll(texts);
  }

  @override
  Future<void> stop() async {}
}

/// 按查询词返回固定的词典 API 响应，模拟线上 `/api/v1/dictionary` 的行为。
class _FakeDictionaryAdapter implements HttpClientAdapter {
  _FakeDictionaryAdapter(this.bodies);

  final Map<String, String> bodies;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final word = options.queryParameters['word'] as String;
    final body = bodies[word];
    if (body == null) return ResponseBody.fromString('', 404);
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// 线上 `GET /api/v1/dictionary/en_zh-CN?word=hellos` 的真实返回。
const _hellosJson =
    '{"tags":[],"collins":0,"headword":"hellos","phonetic":"heˈləuz",'
    '"definitions":[{"pos":"n","examples":[],'
    '"translations":["喂( hello的复数形式 )"]}]}';

/// 线上 `GET /api/v1/dictionary/en_zh-CN?word=hello` 的真实返回。
const _helloJson =
    '{"tags":["zk","gk"],"collins":3,"headword":"hello","phonetic":"hә\'lәu",'
    '"definitions":[{"pos":"interj","examples":[],"translations":["喂","嘿"]}]}';

LookupHistory _history(String word, int id) =>
    LookupHistory(id: id, word: word, lookedUpAt: DateTime(2026, 1, 1));

late SharedPreferences _sharedPreferences;

Widget _buildScreen({
  List<LookupHistory> history = const [],
  bool useRealHistory = false,
  DictionaryLookupController Function()? lookupController,
  bool useRealLookup = false,
  DictionaryService? dictionaryService,
  AppDatabase? database,
}) {
  return createTestScreen(
    const DictionaryLookupScreen(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_sharedPreferences),
      if (!useRealHistory)
        lookupHistoryProvider.overrideWith((ref) => Stream.value(history)),
      if (!useRealLookup)
        // Riverpod 3：类 family 覆盖改用 overrideWith2，回调按参数逐个建实例。
        dictionaryLookupControllerProvider.overrideWith2(
          (_) => lookupController?.call() ?? _SilentLookupController(),
        ),
      if (dictionaryService != null)
        dictionaryServiceProvider.overrideWithValue(dictionaryService),
      if (database != null) appDatabaseProvider.overrideWithValue(database),
      savedWordTextsProvider.overrideWith(_EmptySavedWordTexts.new),
      savedSenseGroupTextsProvider.overrideWith(_EmptySavedSenseGroupTexts.new),
      activeSavedWordProvider.overrideWith((ref, word) => Stream.value(null)),
      textPlaybackProvider.overrideWith(_RecordingTextPlayback.new),
    ],
  );
}

/// 聚焦的 TextField 光标会持续闪烁，pumpAndSettle 无法收敛，这里只推进有限帧。
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _typeQuery(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

/// 真实数据库流和写入依赖真实事件循环，FakeAsync 下需跳出后推进一帧。
Future<void> _flushRealDatabase(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await _settle(tester);
}

/// 清空搜索框并让历史列表刷新完成。
Future<void> _clearQueryAndShowHistory(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.clear));
  await _settle(tester);
  await _flushRealDatabase(tester);
}

/// 真实数据库的查询流在释放时会留下零延时 Timer，需在测试体内卸载并推进帧。
Future<void> _disposeRealHistoryScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  group('DictionaryLookupScreen', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      _sharedPreferences = await SharedPreferences.getInstance();
    });

    testWidgets('打开即自动聚焦搜索框', (tester) async {
      await tester.pumpWidget(_buildScreen());
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode?.hasFocus ?? false, isTrue);
    });

    testWidgets('空输入时显示最近查询，点击整行进入词典详情', (tester) async {
      await tester.pumpWidget(
        _buildScreen(history: [_history('apple', 1), _history('banana', 2)]),
      );
      await _settle(tester);

      expect(
        find.byKey(const Key('dictionary-lookup-history')),
        findsOneWidget,
      );
      await tester.tap(find.text('banana'));
      await _settle(tester);

      expect(find.byType(LookupDetailView), findsOneWidget);
    });

    testWidgets('德语版不显示英文拼写词表建议', (tester) async {
      // 德语版不使用英文 SCOWL 词表做补全，输入前缀不出现英文建议。
      await tester.pumpWidget(_buildScreen());
      await _settle(tester);

      await _typeQuery(tester, 'APP');
      await _settle(tester);

      // 正向：输入已生效，否则下面的 findsNothing 是空真
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'APP',
      );
      expect(find.text('app'), findsNothing);
      expect(find.text('apple'), findsNothing);
      expect(find.text('application'), findsNothing);
      expect(find.text('apply'), findsNothing);
    });

    testWidgets('无建议时仍可直接回车查询输入内容', (tester) async {
      await tester.pumpWidget(_buildScreen());
      await _settle(tester);

      await _typeQuery(tester, 'Zyzzyva');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);

      expect(find.byType(LookupDetailView), findsOneWidget);
      final detail = tester.widget<LookupDetailView>(
        find.byType(LookupDetailView),
      );
      expect(detail.query, 'Zyzzyva');
    });

    testWidgets('未收录的词提交后同样写入查词历史', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(_buildScreen(database: db));
      await _settle(tester);

      await _typeQuery(tester, 'Zyzzyva');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);

      // 真实 SQLite 的 stream 依赖真实异步 I/O，需跳出 FakeAsync 才能收到结果。
      final rows = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(rows!.map((row) => row.word), ['Zyzzyva']);
    });

    testWidgets('确认查词后立即后台预热标题发音', (tester) async {
      _prewarmedWords.clear();
      await tester.pumpWidget(_buildScreen());
      await _settle(tester);

      await _typeQuery(tester, 'Zyzzyva');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);

      expect(_prewarmedWords, ['Zyzzyva']);
    });

    testWidgets('AI 词组结果的例句到达后立即后台预热发音', (tester) async {
      _prewarmedExamples.clear();
      await tester.pumpWidget(
        _buildScreen(
          lookupController: _AiResultLookupController.new,
        ),
      );
      await _settle(tester);

      await _typeQuery(tester, 'machine learning');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);

      expect(
        _prewarmedExamples,
        containsAll([
          'Machine learning improves recommendations.',
          'Deep learning powers image recognition.',
        ]),
      );
    });

    testWidgets('查询屈折形 hellos 时显示 hellos 自己的词条', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = _FakeDictionaryAdapter({
          'hellos': _hellosJson,
          'hello': _helloJson,
        });
      final service = DictionaryService(
        cacheDao: db.dictionaryCacheDao,
        dio: dio,
        dictId: 'en_zh-CN',
      );
      await tester.pumpWidget(
        _buildScreen(
          useRealLookup: true,
          dictionaryService: service,
        ),
      );
      await _settle(tester);

      // 德语版不显示英文词表建议，改为直接键入并提交屈折形。
      await _typeQuery(tester, 'hellos');
      await _settle(tester);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('hello的复数形式'), findsOneWidget);
      expect(find.text('喂, 嘿'), findsNothing);
    });

    testWidgets('重复查询屈折形 hellos 仍显示 hellos 自己的词条', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = _FakeDictionaryAdapter({
          'hellos': _hellosJson,
          'hello': _helloJson,
        });
      final service = DictionaryService(
        cacheDao: db.dictionaryCacheDao,
        dio: dio,
        dictId: 'en_zh-CN',
      );
      await tester.pumpWidget(
        _buildScreen(
          useRealLookup: true,
          dictionaryService: service,
        ),
      );
      await _settle(tester);

      await _typeQuery(tester, 'hellos');
      await _settle(tester);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      expect(find.textContaining('hello的复数形式'), findsOneWidget);

      // 回到输入框，重新输入同一个屈折形并再次提交。
      await tester.tap(find.byType(TextField));
      await _settle(tester);
      await _typeQuery(tester, 'hellos');
      await _settle(tester);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);

      expect(find.textContaining('hello的复数形式'), findsOneWidget);
      expect(find.text('喂, 嘿'), findsNothing);
    });

    testWidgets('输入框失焦时不会误展示上一次的旧详情', (tester) async {
      await tester.pumpWidget(
        _buildScreen(),
      );
      await _settle(tester);

      await _typeQuery(tester, 'hello');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      expect(find.byType(LookupDetailView), findsOneWidget);

      // 用户再次点击输入框编辑；随后焦点离开（例如点击列表），输入框文本仍是 hello。
      await tester.tap(find.byType(TextField));
      await _settle(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await _settle(tester);

      expect(find.byType(LookupDetailView), findsNothing);
      // 德语版不显示英文词表建议，此处只校验输入文本未被清空、无旧详情残留。
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'hello',
      );
    });

    testWidgets('词组详情同样显示收藏按钮', (tester) async {
      await tester.pumpWidget(_buildScreen());
      await _settle(tester);

      await _typeQuery(tester, 'hello kitty');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);

      expect(find.byType(LookupDetailView), findsOneWidget);
      expect(find.byKey(const Key('lookup-detail-bookmark')), findsOneWidget);
    });

    testWidgets('打开详情默认自动朗读单词，关闭后不再朗读', (tester) async {
      _spokenWords.clear();
      await tester.pumpWidget(_buildScreen());
      await _settle(tester);

      await _typeQuery(tester, 'Zyzzyva');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      expect(_spokenWords, ['Zyzzyva']);

      // 关闭设置后，再次查词不朗读。
      await tester.tap(find.byKey(const Key('dictionary-lookup-settings')));
      await _settle(tester);
      final autoSpeak = find.byKey(const Key('lookup-settings-auto-speak'));
      expect(tester.widget<SwitchListTile>(autoSpeak).value, isTrue);
      await tester.tap(autoSpeak);
      await _settle(tester);
      expect(tester.widget<SwitchListTile>(autoSpeak).value, isFalse);
      await tester.tap(find.byKey(const Key('lookup-settings-close')));
      await _settle(tester);

      _spokenWords.clear();
      await _typeQuery(tester, 'Zyzzyva');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      expect(_spokenWords, isEmpty);
    });

    testWidgets('自动展开 AI 查词只在查词页右上角设置中开关', (tester) async {
      await tester.pumpWidget(_buildScreen());
      await _settle(tester);

      await tester.tap(find.byKey(const Key('dictionary-lookup-settings')));
      await _settle(tester);

      final autoAi = find.byKey(const Key('lookup-settings-auto-ai'));
      expect(tester.widget<SwitchListTile>(autoAi).value, isFalse);

      await tester.tap(autoAi);
      await _settle(tester);
      expect(tester.widget<SwitchListTile>(autoAi).value, isTrue);
    });

    testWidgets('真实数据库：查词后历史保留大小写，重新打开页面仍可读取', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(_buildScreen(database: db, useRealHistory: true));
      await _settle(tester);

      await _typeQuery(tester, 'Haus');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _flushRealDatabase(tester);

      final rows = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(rows!.map((row) => row.word), ['Haus']);

      await _clearQueryAndShowHistory(tester);
      expect(
        find.byKey(const Key('dictionary-lookup-history')),
        findsOneWidget,
      );
      expect(find.text('Haus'), findsOneWidget);
      expect(find.text('haus'), findsNothing);

      // 重新打开页面，历史仍从真实数据库读取最近输入写法。
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_buildScreen(database: db, useRealHistory: true));
      await _settle(tester);
      await _flushRealDatabase(tester);
      expect(find.text('Haus'), findsOneWidget);
      expect(find.text('haus'), findsNothing);
      await _disposeRealHistoryScreen(tester);
    });

    testWidgets('真实数据库：先前小写记录重查同词后只一条并更新最近输入', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.runAsync(
        () => db.lookupHistoryDao.record('haus', DateTime(2026, 1, 1)),
      );
      await tester.pumpWidget(_buildScreen(database: db, useRealHistory: true));
      await _settle(tester);
      await _flushRealDatabase(tester);
      expect(find.text('haus'), findsOneWidget);

      await _typeQuery(tester, 'Haus');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _flushRealDatabase(tester);
      await _clearQueryAndShowHistory(tester);

      expect(find.text('Haus'), findsOneWidget);
      expect(find.text('haus'), findsNothing);
      final rows = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(rows!.map((row) => row.word), ['Haus']);

      // 再查回小写，同一条历史更新为最新输入写法。
      await _typeQuery(tester, 'haus');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _flushRealDatabase(tester);
      await _clearQueryAndShowHistory(tester);

      expect(find.text('haus'), findsOneWidget);
      expect(find.text('Haus'), findsNothing);
      final after = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(after!, hasLength(1));
      expect(after.single.word, 'haus');
      await _disposeRealHistoryScreen(tester);
    });

    testWidgets('真实数据库：历史读取保留变音字母、ß 与词组写法', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.runAsync(() async {
        final dao = db.lookupHistoryDao;
        await dao.record('Häuser', DateTime(2026, 1, 1, 0, 0, 1));
        await dao.record('Straße', DateTime(2026, 1, 1, 0, 0, 2));
        await dao.record('Strasse', DateTime(2026, 1, 1, 0, 0, 3));
        await dao.record('Mädchen', DateTime(2026, 1, 1, 0, 0, 4));
        await dao.record('Guten Morgen', DateTime(2026, 1, 1, 0, 0, 5));
      });
      await tester.pumpWidget(_buildScreen(database: db, useRealHistory: true));
      await _settle(tester);
      await _flushRealDatabase(tester);

      expect(find.text('Häuser'), findsOneWidget);
      expect(find.text('Mädchen'), findsOneWidget);
      expect(find.text('Straße'), findsOneWidget);
      expect(find.text('Strasse'), findsOneWidget);
      expect(find.text('Guten Morgen'), findsOneWidget);

      // 词组输入折叠多余空白与大小写后只保留一条，并显示最近输入写法。
      await _typeQuery(tester, 'guten  morgen');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _flushRealDatabase(tester);
      await _clearQueryAndShowHistory(tester);

      expect(find.text('guten morgen'), findsOneWidget);
      expect(find.text('Guten Morgen'), findsNothing);
      final rows = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(rows!.where((row) => row.word == 'guten morgen'), hasLength(1));
      await _disposeRealHistoryScreen(tester);
    });

    testWidgets('真实数据库：撇号与 ß/ss 边界按归一化语义处理', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(_buildScreen(database: db, useRealHistory: true));
      await _settle(tester);

      // Straße 与 Strasse 是不同词，不合并。
      await _typeQuery(tester, 'Straße');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _clearQueryAndShowHistory(tester);

      await _typeQuery(tester, 'Strasse');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _clearQueryAndShowHistory(tester);

      expect(find.text('Straße'), findsOneWidget);
      expect(find.text('Strasse'), findsOneWidget);

      // 弯撇号提交后统一为直撇号，再次输入直撇号只保留最近输入写法。
      await _typeQuery(tester, 'It’s');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _clearQueryAndShowHistory(tester);

      expect(find.text("It's"), findsOneWidget);

      await _typeQuery(tester, "it's");
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      await _clearQueryAndShowHistory(tester);

      expect(find.text("it's"), findsOneWidget);
      expect(find.text("It's"), findsNothing);
      final rows = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(rows, hasLength(3));
      expect(
        rows!.map((row) => row.word),
        containsAll(["it's", 'Strasse', 'Straße']),
      );
      await _disposeRealHistoryScreen(tester);
    });

    testWidgets('真实数据库：确认后清空历史并显示空状态', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.runAsync(() async {
        await db.lookupHistoryDao.record('Haus', DateTime(2026, 1, 1, 0, 0, 1));
        await db.lookupHistoryDao.record(
          'Straße',
          DateTime(2026, 1, 1, 0, 0, 2),
        );
      });
      await tester.pumpWidget(_buildScreen(database: db, useRealHistory: true));
      await _settle(tester);
      await _flushRealDatabase(tester);
      expect(find.text('Haus'), findsOneWidget);
      expect(find.text('Straße'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('dictionary-lookup-clear-history')),
      );
      await _settle(tester);
      expect(find.text('Clear all lookup history?'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Clear'),
        ),
      );
      await _settle(tester);
      await _flushRealDatabase(tester);

      expect(find.text('Words you look up will appear here'), findsOneWidget);
      expect(find.text('Haus'), findsNothing);
      expect(find.text('Straße'), findsNothing);
      final rows = await tester.runAsync(
        () => db.lookupHistoryDao.watchRecent().first,
      );
      expect(rows, isEmpty);
      await _disposeRealHistoryScreen(tester);
    });
  });
}
