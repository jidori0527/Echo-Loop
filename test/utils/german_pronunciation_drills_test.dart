import 'package:echo_loop/utils/german_pronunciation_drills.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('发音训练题库：14 题，正确项左右交替，选项不同', () {
    expect(pronunciationDrillItems.length, 14);
    for (var i = 0; i < pronunciationDrillItems.length; i++) {
      final item = pronunciationDrillItems[i];
      expect(item.first, isNot(item.second));
      expect(item.correctSide, i % 2);
      expect(item.correctWord, i % 2 == 0 ? item.first : item.second);
    }
  });
}
