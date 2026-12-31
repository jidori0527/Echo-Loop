import 'package:echo_loop/services/wrong_words_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    WrongWordStore.instance.resetForTest();
    await WrongWordStore.instance.ensureLoaded();
  });

  test('听写错词自动收集、重复累加，清空后持久化为空', () async {
    await WrongWordStore.instance.recordErrors(
      const ['München', 'Brot', 'München'],
      source: 'dictation',
    );
    var entries = WrongWordStore.instance.entries.value;
    expect(entries.map((e) => e.word), containsAll(['München', 'Brot']));
    expect(entries.firstWhere((e) => e.word == 'München').count, 1);

    await WrongWordStore.instance.recordErrors(const ['München']);
    entries = WrongWordStore.instance.entries.value;
    expect(entries.firstWhere((e) => e.word == 'München').count, 2);

    await WrongWordStore.instance.remove('Brot');
    expect(
      WrongWordStore.instance.entries.value.map((e) => e.word),
      isNot(contains('Brot')),
    );

    await WrongWordStore.instance.clear();
    expect(WrongWordStore.instance.entries.value, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(WrongWordStore.storageKey), isNull);
  });

  test('错词保存错误拼写与来源句', () async {
    await WrongWordStore.instance.recordErrors(
      const ['Essen'],
      source: 'dictation',
      wrongTexts: const {'Essen': 'essen'},
      sourceSentence: 'Das Essen ist gut.',
    );
    final entry = WrongWordStore.instance.entries.value.single;
    expect(entry.wrongText, 'essen');
    expect(entry.sourceSentence, 'Das Essen ist gut.');
  });

  test('重启后从本地恢复错词本', () async {
    await WrongWordStore.instance.recordErrors(const ['Tasche']);
    WrongWordStore.instance.resetForTest();
    await WrongWordStore.instance.ensureLoaded();
    expect(
      WrongWordStore.instance.entries.value.map((e) => e.word),
      ['Tasche'],
    );
  });

  test('错词历史不再被 200 条展示上限截断', () async {
    final words = [for (var i = 0; i < 260; i++) 'Wort$i'];
    await WrongWordStore.instance.recordErrors(words);
    expect(WrongWordStore.instance.entries.value, hasLength(260));
    // 重启后仍然完整恢复。
    WrongWordStore.instance.resetForTest();
    await WrongWordStore.instance.ensureLoaded();
    expect(WrongWordStore.instance.entries.value, hasLength(260));
  });
}
