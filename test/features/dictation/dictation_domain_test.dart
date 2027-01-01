// 听写领域逻辑测试：分词归一化、整句听写判分、挖空与作答。
import 'package:echo_loop/features/dictation/domain/cloze_exercise.dart';
import 'package:echo_loop/features/dictation/domain/dictation_attempt.dart';
import 'package:echo_loop/features/dictation/domain/dictation_grader.dart';
import 'package:echo_loop/features/dictation/domain/dictation_word.dart';
import 'package:echo_loop/features/dictation/domain/sentence_practice_mode.dart';
import 'package:echo_loop/models/german_region.dart';
import 'package:echo_loop/utils/dictation_comparison.dart';
import 'package:echo_loop/utils/stopwords.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<String> normalized(String text) =>
      tokenizeDictationWords(text).map((word) => word.normalized).toList();

  group('分词与归一化', () {
    test('忽略大小写、标点与撇号样式', () {
      expect(normalized('“I’d go,” she said — OK?'), [
        "i'd",
        'go',
        'she',
        'said',
        'ok',
      ]);
    });

    test('连字符两侧视为独立单词', () {
      expect(normalized('a well-known fact'), normalized('a well known fact'));
    });

    test('缩写点、千分位和时间', () {
      expect(normalized('The U.S. paid 1,000 at 10:30 a.m.'), [
        'the',
        'us',
        'paid',
        '1000',
        'at',
        '10:30',
        'am',
      ]);
      expect(normalized('The 3rd one costs 3.5.'), [
        'the',
        '3rd',
        'one',
        'costs',
        '3.5',
      ]);
    });

    test('数字小数逗号不与拼接后的整数等价，千分位仍归一', () {
      expect(normalized('1,5 Liter'), ['1,5', 'liter']);
      expect(normalized('3,50 Euro'), ['3,50', 'euro']);
      expect(normalized('Die Rente beträgt 1.000 Euro'), [
        'die',
        'rente',
        'beträgt',
        '1000',
        'euro',
      ]);
    });

    test('组合变音符经 NFC 归一后与预组字符一致', () {
      expect(normalized('Gru\u0308\u00dfe'), normalized('Grüße'));
      expect(normalized('Cafe\u0301'), normalized('Café'));
    });

    test('句末单个字母不吞掉下一句', () {
      expect(normalized('So do I. Then we left.'), [
        'so',
        'do',
        'i',
        'then',
        'we',
        'left',
      ]);
    });
  });

  group('整句听写判分（统一新版判分）', () {
    test('漏写一个词只影响该词', () {
      final grade = gradeDictation(
        reference: 'I went to the market.',
        input: 'I went the market',
      );
      expect(grade.matchedReferenceIndexes, {0, 1, 3, 4});
      expect(grade.matchedInputIndexes, {0, 1, 2, 3});
      expect(grade.isPerfect, isFalse);
    });

    test('严格模式区分名词大小写 Haus/haus，宽松模式忽略大小写', () {
      final strict = gradeDictation(
        reference: 'Das Haus ist groß.',
        input: 'Das haus ist groß.',
      );
      expect(strict.matchedReferenceIndexes, {0, 2, 3});
      expect(strict.isPerfect, isFalse);

      final lenient = gradeDictation(
        reference: 'Das Haus ist groß.',
        input: 'Das haus ist groß.',
        mode: DictationCheckMode.lenient,
      );
      expect(lenient.isPerfect, isTrue);
    });

    test('数字 1,5≠15、3,50≠350 且千分位 1,000 等价 1000', () {
      final decimal = gradeDictation(
        reference: 'Das kostet 1,5 Euro.',
        input: 'Das kostet 15 Euro.',
      );
      expect(decimal.isPerfect, isFalse);
      expect(decimal.matchedReferenceIndexes, {0, 1, 3});

      final trailingZero = gradeDictation(
        reference: 'Das kostet 3,50 Euro.',
        input: 'Das kostet 350 Euro.',
      );
      expect(trailingZero.isPerfect, isFalse);

      final thousands = gradeDictation(
        reference: 'Das kostet 1.000 Euro.',
        input: 'Das kostet 1000 Euro.',
      );
      expect(thousands.isPerfect, isTrue);
    });

    test('NFC 组合字符与预组字符判为相同', () {
      final grade = gradeDictation(
        reference: 'Die Grüße sind schön.',
        input: 'Die Gru\u0308\u00dfe sind scho\u0308n.',
      );
      expect(grade.isPerfect, isTrue);
    });

    test('严格模式区分变音符，反馈保留错词信息', () {
      final grade = gradeDictation(
        reference: 'Wir fahren nach München.',
        input: 'Wir fahren nach Muenchen.',
      );
      expect(grade.isPerfect, isFalse);
      expect(grade.matchedReferenceIndexes, {0, 1, 2});
      expect(grade.matchedInputIndexes, {0, 1, 2});
      final result = compareDictation(
        'Wir fahren nach München.',
        'Wir fahren nach Muenchen.',
        mode: DictationCheckMode.standard,
      );
      expect(
        result.wrongPairs.map((pair) => pair.expected),
        contains('München'),
      );
      expect(result.umlautWords, contains('München'));
    });

    test('瑞士地区 strict 允许 ss 替代 ß，德国不允许', () {
      final swiss = gradeDictation(
        reference: 'Die Straße ist lang.',
        input: 'Die Strasse ist lang.',
        region: GermanRegion.switzerland,
        mode: DictationCheckMode.standard,
      );
      expect(swiss.isPerfect, isTrue);

      final germany = gradeDictation(
        reference: 'Die Straße ist lang.',
        input: 'Die Strasse ist lang.',
        region: GermanRegion.germany,
        mode: DictationCheckMode.standard,
      );
      expect(germany.isPerfect, isFalse);
    });

    test('写错与多写的词标为错误', () {
      final grade = gradeDictation(
        reference: 'She sells shells',
        input: 'She sell the shells',
      );
      expect(grade.correctCount, 2);
      expect(grade.matchedInputIndexes, {0, 3});
    });

    test('原句全对但多写时不算全部正确', () {
      final grade = gradeDictation(reference: 'Go home', input: 'Go home now');
      expect(grade.correctCount, 2);
      expect(grade.isPerfect, isFalse);
    });

    test('空输入得 0 分', () {
      final grade = gradeDictation(reference: 'Go home', input: '  ');
      expect(grade.correctCount, 0);
      expect(grade.totalCount, 2);
    });
  });

  group('挖空', () {
    const sentence =
        'Der große braune Fuchs springt über den faulen schlafenden Hund';

    ClozeExercise generate(String text, [int ratio = 40]) =>
        ClozeExercise.generate(text: text, blankRatioPercent: ratio);

    test('按比例挖空、优先实词、按原文顺序排列', () {
      final blanks = generate(sentence).blanks;
      expect(blanks, hasLength(4));
      expect(blanks.every((blank) => !isStopword(blank.text)), isTrue);
      expect(blanks.map((b) => b.normalized), isNot(contains('der')));
      final starts = blanks.map((b) => b.start).toList();
      expect(starts, [...starts]..sort());
    });

    test('相同句子得到相同题目', () {
      expect(
        generate(sentence).blanks.map((b) => b.start),
        generate(sentence).blanks.map((b) => b.start),
      );
    });

    test('最多 10 个空，至少 1 个空', () {
      final longText = List.generate(60, (i) => 'word$i').join(' ');
      expect(generate(longText, 80).blanks, hasLength(kMaxBlanksPerSentence));
      expect(generate('Yes.', 20).blanks, hasLength(1));
    });

    test('没有单词的句子不挖空', () {
      expect(generate('♪ ...').blanks, isEmpty);
    });
  });

  group('作答', () {
    DictationAttempt start(
      SentencePracticeMode mode,
      String text, {
      GermanRegion region = GermanRegion.germany,
      DictationCheckMode checkMode = DictationCheckMode.standard,
    }) => DictationAttempt.start(
      mode: mode,
      text: text,
      blankRatioPercent: 80,
      region: region,
      checkMode: checkMode,
    );

    test('填空严格模式区分大小写，重做清空答案但题目不变', () {
      var attempt = start(
        SentencePracticeMode.typedCloze,
        'Brown foxes jump',
      ) as TypedClozeAttempt;
      final blanks = attempt.exercise.blanks;
      attempt = attempt.withInputAt(0, ' ${blanks[0].text.toUpperCase()} ');
      expect(attempt.isCorrectAt(0), isFalse);
      attempt = attempt.withInputAt(0, ' ${blanks[0].text} ');
      expect(attempt.isCorrectAt(0), isTrue);
      expect(attempt.isCorrectAt(1), isFalse);
      expect(attempt.correctCount, 1);

      final restarted = attempt.checked().restarted();
      expect(restarted.isChecked, isFalse);
      expect(restarted.isUnanswered, isTrue);
      expect(restarted.exercise, same(attempt.exercise));
      expect(restarted.checkMode, DictationCheckMode.standard);
    });

    test('填空宽松模式忽略大小写；严格模式空串仍判错', () {
      final strict = start(
        SentencePracticeMode.typedCloze,
        'Brown foxes jump',
      ) as TypedClozeAttempt;
      final lenient = start(
        SentencePracticeMode.typedCloze,
        'Brown foxes jump',
        checkMode: DictationCheckMode.lenient,
      ) as TypedClozeAttempt;
      final first = strict.exercise.blanks.first.text;
      expect(
        lenient.withInputAt(0, first.toUpperCase()).isCorrectAt(0),
        isTrue,
      );
      expect(strict.withInputAt(0, '').isCorrectAt(0), isFalse);
    });

    test('填空按地区判定：瑞士允许 ss 替代 ß，德国要求 ß', () {
      final swiss = start(
        SentencePracticeMode.typedCloze,
        'Die Straße ist lang',
        region: GermanRegion.switzerland,
      ) as TypedClozeAttempt;
      final germany = start(
        SentencePracticeMode.typedCloze,
        'Die Straße ist lang',
      ) as TypedClozeAttempt;
      final blankIndex = swiss.exercise.blanks.indexWhere(
        (blank) => blank.text == 'Straße',
      );
      expect(blankIndex, greaterThanOrEqualTo(0));
      expect(
        swiss.withInputAt(blankIndex, 'Strasse').isCorrectAt(blankIndex),
        isTrue,
      );
      expect(
        germany.withInputAt(blankIndex, 'Strasse').isCorrectAt(blankIndex),
        isFalse,
      );
      expect(
        germany.withInputAt(blankIndex, 'Straße').isCorrectAt(blankIndex),
        isTrue,
      );
    });

    test('选词依次填入空位，取回后优先补回原空位', () {
      var attempt = start(
        SentencePracticeMode.wordBankCloze,
        'big cat sat big',
      ) as WordBankClozeAttempt;
      expect(attempt.options, hasLength(3));
      attempt = attempt.withOptionPlaced(2).withOptionPlaced(0);
      expect(attempt.placements, [2, 0, null]);
      expect(attempt.withOptionPlaced(2).placements, [2, 0, null]);

      attempt = attempt.withBlankSelected(0);
      expect(attempt.isOptionUsed(2), isFalse);
      expect(attempt.withOptionPlaced(1).placements, [1, 0, null]);
    });

    test('选词听写：可先填后面的空，填完后回到前面的空位', () {
      final attempt = (start(
        SentencePracticeMode.wordBankCloze,
        'big cat sat big',
      ) as WordBankClozeAttempt).withBlankSelected(2).withOptionPlaced(1);
      expect(attempt.placements, [null, null, 1]);
      expect(attempt.activeBlank, 0);

      final filled = attempt.withOptionPlaced(0).withOptionPlaced(2);
      expect(filled.placements, [0, 2, 1]);
      expect(filled.activeBlank, isNull);
    });

    test('盲听没有作答内容', () {
      expect(
        () => start(SentencePracticeMode.blindListening, 'Hi'),
        throwsArgumentError,
      );
    });
  });
}
