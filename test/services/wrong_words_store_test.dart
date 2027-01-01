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


  test('复习计划：答对拉长间隔 1→3 天，答错退回 1 天并清零连对', () async {
    final store = WrongWordStore.instance;
    final now = DateTime(2026, 12, 31, 12);
    await store.recordErrors(const ['Essen']);
    expect(store.dueEntries(now: now).map((e) => e.word), ['Essen']);

    await store.recordReview('Essen', correct: true, now: now);
    var entry = store.entries.value.single;
    expect(entry.streak, 1);
    expect(entry.reviewCount, 1);
    expect(entry.nextReviewAtMs, now.add(const Duration(days: 1)).millisecondsSinceEpoch);
    expect(store.dueEntries(now: now), isEmpty);
    expect(store.dueEntries(now: now.add(const Duration(days: 1))), hasLength(1));

    final day2 = now.add(const Duration(days: 1));
    await store.recordReview('Essen', correct: true, now: day2);
    entry = store.entries.value.single;
    expect(entry.streak, 2);
    expect(entry.nextReviewAtMs, day2.add(const Duration(days: 3)).millisecondsSinceEpoch);

    final day5 = day2.add(const Duration(days: 3));
    await store.recordReview('Essen', correct: false, now: day5);
    entry = store.entries.value.single;
    expect(entry.streak, 0);
    expect(entry.reviewCount, 3);
    expect(entry.nextReviewAtMs, day5.add(const Duration(days: 1)).millisecondsSinceEpoch);

    // 复习状态重启后仍在。
    WrongWordStore.instance.resetForTest();
    await WrongWordStore.instance.ensureLoaded();
    final restored = WrongWordStore.instance.entries.value.single;
    expect(restored.reviewCount, 3);
    expect(restored.nextReviewAtMs, day5.add(const Duration(days: 1)).millisecondsSinceEpoch);
  });

  test('再次听写写错会重新到期并清零连对，累计复习次数保留', () async {
    final store = WrongWordStore.instance;
    final now = DateTime(2026, 12, 31, 12);
    await store.recordErrors(const ['Tasche']);
    await store.recordReview('Tasche', correct: true, now: now);
    await store.recordErrors(const ['Tasche']);

    final entry = store.entries.value.single;
    expect(entry.nextReviewAtMs, isNull);
    expect(entry.streak, 0);
    expect(entry.reviewCount, 1);
    expect(store.dueEntries(now: now), hasLength(1));
  });

  test('答对到第 6 次仍按 30 天上限间隔排期', () {
    var streak = 0;
    var now = 0;
    for (var i = 0; i < 6; i++) {
      final r = nextWrongWordReview(nowMs: now, correct: true, streak: streak);
      streak = r.streak;
      now = r.nextReviewAtMs;
    }
    expect(streak, 6);
    expect(
      now,
      const Duration(days: 1 + 3 + 7 + 14 + 30 + 30).inMilliseconds,
    );
  });
}
