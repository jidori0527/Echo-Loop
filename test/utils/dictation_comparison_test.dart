import 'package:echo_loop/utils/dictation_comparison.dart';
import 'package:echo_loop/models/german_region.dart';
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

    test('多写的词计入分母，并作为 extra 标出而不再静默忽略', () {
      final result = compareDictation('Ich lese.', 'Ich lese heute.');
      expect(result.correctCount, 2);
      expect(result.extraCount, 1);
      expect(result.extraWords, ['heute']);
      expect(
        result.words
            .where((w) => w.status == DictationWordStatus.extra)
            .map((w) => w.expected),
        ['heute'],
      );
      expect(result.accuracyPercent, 67);
    });

    test('standard 模式区分大小写、变音字母与 ß/ss', () {
      final mass = compareDictation(
        'die Maße',
        'die Masse',
        mode: DictationCheckMode.standard,
      );
      expect(mass.allCorrect, isFalse);

      final noun = compareDictation(
        'Das Essen ist gut.',
        'Das essen ist gut.',
        mode: DictationCheckMode.standard,
      );
      expect(noun.allCorrect, isFalse);

      final sharpS = compareDictation(
        'Ich heiße Anna.',
        'Ich heisse Anna.',
        mode: DictationCheckMode.standard,
      );
      expect(sharpS.allCorrect, isFalse);
      expect(sharpS.umlautWords, contains('heiße'));
    });

    test('瑞士地区 standard 模式允许 ss 替代 ß', () {
      final result = compareDictation(
        'Die Straße ist lang.',
        'Die Strasse ist lang.',
        region: GermanRegion.switzerland,
        mode: DictationCheckMode.standard,
      );
      expect(result.allCorrect, isTrue);
    });

    test('standard 模式区分名词大小写 Haus/haus', () {
      final noun = compareDictation(
        'Das Haus ist groß.',
        'Das haus ist groß.',
        mode: DictationCheckMode.standard,
      );
      expect(noun.allCorrect, isFalse);
      expect(noun.correctCount, 3);
      expect(noun.wrongPairs.single.expected, 'Haus');
      expect(noun.wrongPairs.single.typed, 'haus');

      final lenient = compareDictation(
        'Das Haus ist groß.',
        'Das haus ist groß',
        mode: DictationCheckMode.lenient,
      );
      expect(lenient.allCorrect, isTrue);
    });

    test('数字小数逗号不被吞掉：1,5≠15、3,50≠350', () {
      for (final (expected, typed) in [
        ('Das kostet 1,5 Euro.', 'Das kostet 15 Euro.'),
        ('Das kostet 3,50 Euro.', 'Das kostet 350 Euro.'),
      ]) {
        final result = compareDictation(
          expected,
          typed,
          mode: DictationCheckMode.standard,
        );
        expect(result.allCorrect, isFalse, reason: '$expected vs $typed');
        expect(result.correctCount, 3, reason: '$expected vs $typed');
        expect(
          result.wrongPairs.single.expected,
          expected.contains('1,5') ? '1,5' : '3,50',
        );
      }
      final thousands = compareDictation(
        'Das kostet 1.000 Euro.',
        'Das kostet 1000 Euro.',
        mode: DictationCheckMode.standard,
      );
      expect(thousands.allCorrect, isTrue);
    });

    test('漏写变音符号也给出提示，且不把普通大小写误报为变音', () {
      final missing = compareDictation(
        'Wir wohnen in München.',
        'Wir wohnen in Munchen.',
        mode: DictationCheckMode.standard,
      );
      expect(missing.allCorrect, isFalse);
      expect(missing.wrongPairs.single.typed, 'Munchen');
      expect(missing.umlautWords, contains('München'));

      final upper = compareDictation(
        'Über alles.',
        'Ueber alles.',
        mode: DictationCheckMode.standard,
      );
      expect(upper.allCorrect, isFalse);
      expect(upper.umlautWords, contains('Über'));

      final caseOnly = compareDictation(
        'Das Essen ist gut.',
        'Das essen ist gut.',
        mode: DictationCheckMode.standard,
      );
      expect(caseOnly.allCorrect, isFalse);
      expect(caseOnly.umlautWords, isEmpty);
    });

    test('exam 模式额外检查标点', () {
      final noPeriod = compareDictation(
        'Ich komme.',
        'Ich komme',
        mode: DictationCheckMode.exam,
      );
      expect(noPeriod.correctCount, 2);
      expect(noPeriod.punctuationMatches, isFalse);
      expect(noPeriod.allCorrect, isFalse);

      final exact = compareDictation(
        'Ich komme.',
        'Ich komme.',
        mode: DictationCheckMode.exam,
      );
      expect(exact.allCorrect, isTrue);
    });

    test('空输入全部 missing、0%', () {
      final result = compareDictation('Guten Morgen.', '');
      expect(result.correctCount, 0);
      expect(result.accuracyPercent, 0);
      expect(result.allCorrect, isFalse);
    });
  });

  group('听写比对（德语输入与地区变体强化）', () {
    test('组合变音符与预组字符等价（Unicode 规范化）', () {
      final decomposed = 'Gru\u0308ße aus Ko\u0308ln.';
      final result = compareDictation(
        'Grüße aus Köln.',
        decomposed,
        mode: DictationCheckMode.standard,
      );
      expect(result.allCorrect, isTrue);
      expect(result.accuracyPercent, 100);
    });

    test('输入 Che\u0301f 能识别为 Café 一类的外来词', () {
      final tokens = tokenizeDictation('Das Café ist gut.');
      expect(tokens, contains('Café'));
    });

    test('standard 不放过 Café → Caf 的缺字', () {
      final result = compareDictation(
        'Das Café ist gut.',
        'Das Caf ist gut.',
        mode: DictationCheckMode.standard,
      );
      expect(result.allCorrect, isFalse);
      expect(result.accuracyPercent, lessThan(100));
    });

    test('exam 模式检查标点所在位置，而非只看标点字符集合', () {
      final wrongOrder = compareDictation(
        'Wir essen, Oma!',
        'Wir, essen Oma!',
        mode: DictationCheckMode.exam,
      );
      expect(wrongOrder.punctuationMatches, isFalse);
      expect(wrongOrder.allCorrect, isFalse);

      final exact = compareDictation(
        'Wir essen, Oma!',
        'Wir essen, Oma!',
        mode: DictationCheckMode.exam,
      );
      expect(exact.punctuationMatches, isTrue);
    });

    test('奥地利变体 heuer 与 dieses Jahr 在三种模式都等价', () {
      for (final mode in DictationCheckMode.values) {
        final forward = compareDictation(
          'Ich fahre heuer nach Wien.',
          'Ich fahre dieses Jahr nach Wien.',
          region: GermanRegion.austria,
          mode: mode,
        );
        expect(forward.allCorrect, isTrue, reason: 'forward $mode');
        final backward = compareDictation(
          'Ich fahre dieses Jahr nach Wien.',
          'Ich fahre heuer nach Wien.',
          region: GermanRegion.austria,
          mode: mode,
        );
        expect(backward.allCorrect, isTrue, reason: 'backward $mode');
      }
    });
  });
}
