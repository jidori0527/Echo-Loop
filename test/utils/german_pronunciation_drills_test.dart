import 'dart:math';

import 'package:echo_loop/utils/german_pronunciation_drills.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('发音训练题库：14 题，选项不同且词尾清化题已替换为可辨清浊词', () {
    expect(pronunciationDrillItems.length, 14);
    final pairs = <String>{};
    for (final item in pronunciationDrillItems) {
      expect(item.first, isNot(item.second));
      pairs.add('${item.first}/${item.second}');
      expect(item.category, isNot('Auslaut'));
    }
    expect(pairs.length, 14);
    expect(
      pronunciationDrillItems.any((i) => i.first == 'Rad' || i.first == 'Bund'),
      isFalse,
    );
  });

  test('每轮训练打乱题序与播放词，不再固定左右交替', () {
    final correctSides = <int>{};
    for (var seed = 0; seed < 30; seed++) {
      final session = buildPronunciationDrillSession(random: Random(seed));
      expect(session.length, pronunciationDrillItems.length);
      expect(
        session.map((i) => '${i.first}/${i.second}').toSet(),
        pronunciationDrillItems.map((i) => '${i.first}/${i.second}').toSet(),
      );
      for (final item in session) {
        correctSides.add(item.correctSide);
      }
    }
    expect(correctSides, {0, 1});

    final firstOrder = buildPronunciationDrillSession(random: Random(5))
        .map((i) => '${i.first}/${i.second}')
        .toList();
    final secondOrder = buildPronunciationDrillSession(random: Random(5))
        .map((i) => '${i.first}/${i.second}')
        .toList();
    expect(secondOrder, firstOrder);
  });
}
