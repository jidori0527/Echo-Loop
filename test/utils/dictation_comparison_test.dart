import 'package:echo_loop/utils/dictation_comparison.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('听写比对', () {
    test('忽略大小写、标点与 ß/ss 差异，全对', () {
      final result = compareDictation(
        'Ich heiße Anna und wohne in München.',
        'ich heisse anna und wohne in münchen',
      );
      expect(result.allCorrect, isTrue);
      expect(result.accuracyPercent, 100);
      expect(result.correctCount, 7);
      expect(result.expectedCount, 7);
      expect(result.wrongPairs, isEmpty);
      expect(result.umlautWords, isEmpty);
    });

    test('漏词定位到 missing 且扣分', () {
      final result = compareDictation(
        'Der Mann kauft ein Buch.',
        'Der Mann kauft Buch.',
      );
      expect(result.correctCount, 4);
      expect(result.expectedCount, 5);
      expect(result.accuracyPercent, 80);
      expect(
        result.words
            .where((w) => w.status == DictationWordStatus.missing)
            .map((w) => w.expected),
        ['ein'],
      );
    });

    test('错词成对记录并给出 umlaut 提示', () {
      final result = compareDictation(
        'Ich wohne in München.',
        'Ich wohne in Muenchen.',
      );
      expect(result.correctCount, 3);
      expect(result.accuracyPercent, 75);
      expect(result.wrongPairs.single.expected, 'München');
      expect(result.wrongPairs.single.typed, 'Muenchen');
      expect(result.umlautWords, ['München']);
      expect(result.allCorrect, isFalse);
    });

    test('多写的词计入分母', () {
      final result = compareDictation('Ich lese.', 'Ich lese heute.');
      expect(result.correctCount, 2);
      expect(result.extraCount, 1);
      expect(result.accuracyPercent, 67);
    });

    test('空输入全部 missing、0%', () {
      final result = compareDictation('Guten Morgen.', '');
      expect(result.correctCount, 0);
      expect(result.accuracyPercent, 0);
      expect(result.allCorrect, isFalse);
    });
  });
}
