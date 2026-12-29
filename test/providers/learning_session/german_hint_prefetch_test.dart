import 'dart:async';

import 'package:echo_loop/models/dictionary/dictionary_entry.dart';
import 'package:echo_loop/providers/learning_session/german_hint_prefetch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

DictionaryEntry _entry(
  String headword, {
  String? artikel,
  String? plural,
}) => DictionaryEntry(
  headword: headword,
  pronunciation: const Pronunciation(uk: '', us: ''),
  meanings: const [],
  commonExpressions: const [],
  wordFamily: const [],
  forms: [
    if (artikel != null) WordForm(form: artikel, label: 'Artikel'),
    if (plural != null) WordForm(form: plural, label: 'Plural'),
  ],
  etymology: '',
  learnerTips: const [],
);

/// 窄接口只暴露补全器需要的两个读取动作，避免 mock 具体 AiDictionarySource。
abstract interface class _HintSource {
  Future<AiDictionaryEntry?> read(String word);

  Future<AiDictionaryEntry?> lookup(String word);
}

class _MockHintSource extends Mock implements _HintSource {}

void main() {
  late _MockHintSource source;

  setUp(() {
    source = _MockHintSource();
  });

  GermanHintPrefetcher prefetcher({
    Duration budget = kGermanHintPrefetchBudget,
  }) => GermanHintPrefetcher(
    readCached: source.read,
    lookup: source.lookup,
    budget: budget,
  );

  test('缓存键保留大小写：Essen 餐与 essen 吃分开补查', () async {
    when(() => source.read(any())).thenAnswer((invocation) async {
      final word = invocation.positionalArguments.first as String;
      if (word == 'Essen') {
        return _entry('Essen', artikel: 'das', plural: 'die Essen');
      }
      if (word == 'essen') {
        return _entry('essen');
      }
      return null;
    });

    final hints = await prefetcher().load(['Essen', 'essen']);

    expect(hints['Essen'], 'das Essen · Plural: die Essen');
    expect(hints['essen'], isNull);
    verify(() => source.read('Essen')).called(1);
    verify(() => source.read('essen')).called(1);
  });

  test('全部命中缓存时不发补查请求', () async {
    final entries = {
      'apfel': _entry('Apfel', artikel: 'der', plural: 'die Äpfel'),
      'birne': _entry('Birne', artikel: 'die', plural: 'die Birnen'),
    };
    when(() => source.read(any())).thenAnswer((invocation) async {
      return entries[invocation.positionalArguments.first as String];
    });

    final hints = await prefetcher().load(['apfel', 'birne']);

    expect(hints, {
      'apfel': 'der Apfel · Plural: die Äpfel',
      'birne': 'die Birne · Plural: die Birnen',
    });
    verifyNever(() => source.lookup(any()));
  });

  test('部分未命中时只补查未命中词并合并结果', () async {
    when(() => source.read(any())).thenAnswer((invocation) async {
      final word = invocation.positionalArguments.first as String;
      if (word == 'apfel') {
        return _entry('Apfel', artikel: 'der', plural: 'die Äpfel');
      }
      return null;
    });
    when(() => source.lookup(any())).thenAnswer((invocation) async {
      final word = invocation.positionalArguments.first as String;
      if (word == 'birne') {
        return _entry('Birne', artikel: 'die', plural: 'die Birnen');
      }
      return null;
    });

    final hints = await prefetcher().load(['apfel', 'birne']);

    expect(hints, {
      'apfel': 'der Apfel · Plural: die Äpfel',
      'birne': 'die Birne · Plural: die Birnen',
    });
    verify(() => source.lookup('birne')).called(1);
    verifyNever(() => source.lookup('apfel'));
  });

  test('补查抛异常时只返回已命中的部分且不抛', () async {
    when(() => source.read(any())).thenAnswer((invocation) async {
      final word = invocation.positionalArguments.first as String;
      if (word == 'apfel') {
        return _entry('Apfel', artikel: 'der', plural: 'die Äpfel');
      }
      return null;
    });
    when(() => source.lookup(any())).thenAnswer((_) async {
      throw StateError('offline');
    });

    final hints = await prefetcher().load(['apfel', 'birne']);

    expect(hints, {'apfel': 'der Apfel · Plural: die Äpfel'});
  });

  test('未命中超过上限时最多补查 8 个词', () async {
    when(() => source.read(any())).thenAnswer((_) async => null);
    when(() => source.lookup(any())).thenAnswer((_) async => null);

    final words = [for (var i = 0; i < 10; i++) 'word$i'];
    await prefetcher().load(words);

    verify(() => source.lookup(any())).called(kGermanHintPrefetchMaxWords);
    for (var i = kGermanHintPrefetchMaxWords; i < 10; i++) {
      verifyNever(() => source.lookup('word$i'));
    }
  });

  test('总预算耗尽时按时返回已拿到结果', () async {
    when(() => source.read(any())).thenAnswer((_) async => null);
    final never = Completer<AiDictionaryEntry?>();
    when(() => source.lookup(any())).thenAnswer((invocation) {
      final word = invocation.positionalArguments.first as String;
      if (word == 'slow') return never.future;
      return Future.value(
        _entry('Birne', artikel: 'die', plural: 'die Birnen'),
      );
    });

    final stopwatch = Stopwatch()..start();
    final hints = await prefetcher(
      budget: const Duration(milliseconds: 120),
    ).load(['slow', 'birne']);
    stopwatch.stop();

    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
    expect(hints, {'birne': 'die Birne · Plural: die Birnen'});
  });

  test('缓存读取耗尽预算时也按时返回空结果', () async {
    final never = Completer<AiDictionaryEntry?>();
    when(() => source.read(any())).thenAnswer((_) => never.future);

    final stopwatch = Stopwatch()..start();
    final hints = await prefetcher(
      budget: const Duration(milliseconds: 100),
    ).load(['apfel']);
    stopwatch.stop();

    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
    expect(hints, isEmpty);
  });
}
