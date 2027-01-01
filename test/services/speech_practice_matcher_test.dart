import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/services/speech_practice_matcher.dart';

void main() {
  group('SpeechTranscriptMatcher（德语版）', () {
    final matcher = SpeechTranscriptMatcher();

    test('低于 50% 时不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Der schnelle braune Fuchs springt über den faulen Hund',
        transcript: 'Fuchs springt über Hund',
      );

      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
      expect(result.matchedTokenCount, 4);
      expect(result.totalTargetTokenCount, 9);
    });

    test('字面相同的德语句子可通过，忽略大小写与标点', () {
      final result = matcher.evaluate(
        referenceText: 'Ich heiße Franziska Binder.',
        transcript: 'ich heisse franziska binder',
      );

      // heiße 与 heisse 经 ß→ss 归一后一致
      expect(result.status, SpeechPracticeAttemptStatus.passed);
      expect(result.matchedTokenCount, 4);
      expect(result.totalTargetTokenCount, 4);
    });

    test('ß 与 ss 视为同一个词（ASR 两种写法都会出现）', () {
      final result = matcher.evaluate(
        referenceText: 'Wir gehen die Straße entlang.',
        transcript: 'wir gehen die Strasse entlang',
      );

      expect(result.status, SpeechPracticeAttemptStatus.passed);
      expect(result.matchedTokenCount, 5);
    });

    test('阿拉伯数字展开成德语数词后再比对', () {
      final result = matcher.evaluate(
        referenceText: 'Ich bin 21 Jahre alt.',
        transcript: 'ich bin einundzwanzig jahre alt',
      );

      expect(result.status, SpeechPracticeAttemptStatus.passed);
      expect(result.matchedTokenCount, 5);
      expect(result.totalTargetTokenCount, 5);
    });

    test('三位数字（价格/年份）也能展开', () {
      final result = matcher.evaluate(
        referenceText: 'Das kostet 199 Euro.',
        transcript: 'das kostet einhundertneunundneunzig euro',
      );

      expect(result.status, SpeechPracticeAttemptStatus.passed);
      expect(result.matchedTokenCount, 4);
    });

    test('没有识别出字母词时返回 noEnglishDetected', () {
      final result = matcher.evaluate(
        referenceText: 'Guten Morgen',
        transcript: '你好 123',
      );

      expect(result.status, SpeechPracticeAttemptStatus.noEnglishDetected);
      expect(result.recognizedEnglishTokenCount, 0);
    });

    test('乱序单词不会被全部命中', () {
      final result = matcher.evaluate(
        referenceText: 'die Katze sitzt auf der Matte',
        transcript: 'Matte die Katze sitzt',
      );

      expect(result.matchedTokenCount, 3);
      expect(result.totalTargetTokenCount, 6);
    });

    test('弯撇号与直撇号归一对齐、变音字母按拉丁词识别', () {
      final curly = matcher.evaluate(
        referenceText: 'Wie geht’s dir?',
        transcript: "wie geht's dir",
      );
      expect(curly.status, SpeechPracticeAttemptStatus.passed);
      expect(curly.matchedTokenCount, 3);

      final umlaut = matcher.evaluate(
        referenceText: 'Öl und süße Früchte',
        transcript: 'öl und süsse früchte',
      );
      expect(umlaut.status, SpeechPracticeAttemptStatus.passed);
      expect(umlaut.matchedTokenCount, 4);
    });

    test('生成 transcript 高亮片段', () {
      final result = matcher.evaluate(
        referenceText: 'Ich mag diese Idee wirklich',
        transcript: 'ich mag diese Sache wirklich',
      );

      expect(result.transcriptSegments, isNotEmpty);
      expect(
        result.transcriptSegments.where((segment) => segment.isMatched).length,
        greaterThanOrEqualTo(3),
      );
      expect(
        result.referenceSegments.where((segment) => segment.isMatched).length,
        greaterThanOrEqualTo(3),
      );
    });

    test('复述口径：否定词只在一边出现时得分减半，不能判通过', () {
      final result = matcher.evaluate(
        referenceText: 'Ich komme heute.',
        transcript: 'ich komme heute nicht',
        retellMode: true,
      );
      expect(result.matchedTokenCount, 3);
      expect(result.score, closeTo(0.5 * (2 * 3 / 7), 0.001));
      expect(result.score, lessThan(0.5));
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('复述口径：多说词也扣分（F1），完全一致仍近 1.0', () {
      const reference = 'Der Mann gibt dem Kind ein Buch';
      final extra = matcher.evaluate(
        referenceText: reference,
        transcript: 'also der Mann gibt dem Kind ein Buch ja',
        retellMode: true,
      );
      expect(extra.score, lessThan(1.0));

      final exact = matcher.evaluate(
        referenceText: reference,
        transcript: 'der mann gibt dem kind ein buch',
        retellMode: true,
      );
      expect(exact.score, closeTo(1.0, 0.001));
    });

    test('跟读漏冠词不通过（即使覆盖率仍高）', () {
      final result = matcher.evaluate(
        referenceText: 'Ich habe gestern im großen Kaufhaus einen neuen roten Mantel gekauft',
        transcript:
            'ich habe gestern im großen kaufhaus neuen roten mantel gekauft',
      );
      expect(result.score, greaterThanOrEqualTo(0.85));
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('跟读漏否定词不通过（nicht/kein 等，避免意思相反仍通过）', () {
      final result = matcher.evaluate(
        referenceText: 'Ich kann heute leider nicht mit dir kommen.',
        transcript: 'Ich kann heute leider mit dir kommen.',
      );
      expect(result.score, greaterThanOrEqualTo(0.85));
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('跟读语序错误不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Der Hund beißt den Mann',
        transcript: 'der hund den mann beißt',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('德语金额：千分位 + 小数（1.234,56）按口语展开并逐词命中', () {
      final result = matcher.evaluate(
        referenceText: 'Das kostet 1.234,56 Euro.',
        transcript: 'das kostet eintausendzweihundertvierunddreißig Komma fünf sechs euro',
      );
      expect(result.score, closeTo(1.0, 0.001));
      expect(result.status, SpeechPracticeAttemptStatus.passed);
    });

    test('德语日期 28.12.2026 读作序数词并逐词命中', () {
      final result = matcher.evaluate(
        referenceText: 'Am 28.12.2026 ist der Termin.',
        transcript: 'am achtundzwanzigsten zwölften zweitausendsechsundzwanzig ist der termin',
      );
      expect(result.score, closeTo(1.0, 0.001));
    });

    test('德语时间 14:30 → vierzehn uhr dreißig', () {
      final result = matcher.evaluate(
        referenceText: 'Der Zug kommt um 14:30 an.',
        transcript: 'der zug kommt um vierzehn uhr dreißig an',
      );
      expect(result.score, closeTo(1.0, 0.001));
    });

    test('跟读容许多说出否定词直接改变句意时判不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Ich komme heute.',
        transcript: 'Ich komme heute nicht.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
      expect(result.score, lessThan(0.85));
    });

    test('跟读时间说错分钟不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Der Zug kommt um 14:30 an.',
        transcript: 'Der Zug kommt um vierzehn Uhr vierzig an.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('跟读整点时间不额外要求 null，14:30 Uhr 也不重复 uhr', () {
      final eight = matcher.evaluate(
        referenceText: 'Ich komme um 8:00 Uhr.',
        transcript: 'Ich komme um acht Uhr.',
      );
      expect(eight.status, SpeechPracticeAttemptStatus.passed);
      expect(eight.score, closeTo(1.0, 0.001));

      final half = matcher.evaluate(
        referenceText: 'Der Zug kommt um 14:30 Uhr an.',
        transcript: 'Der Zug kommt um vierzehn Uhr dreißig an.',
      );
      expect(half.status, SpeechPracticeAttemptStatus.passed);
      expect(half.score, closeTo(1.0, 0.001));

      // 口语里整点只说小时数（«um acht»）也应当通过。
      final hourOnly = matcher.evaluate(
        referenceText: 'Ich komme um 8:00.',
        transcript: 'Ich komme um acht.',
      );
      expect(hourOnly.status, SpeechPracticeAttemptStatus.passed);
      expect(hourOnly.score, closeTo(1.0, 0.001));
    });

    test('跟读数词读错不通过（neun → zehn）', () {
      final result = matcher.evaluate(
        referenceText: 'Ich habe morgen um neun einen Termin.',
        transcript: 'Ich habe morgen um zehn einen Termin.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('跟读阿拉伯数字与德语数词仍等价', () {
      final result = matcher.evaluate(
        referenceText: 'Ich kaufe 2 Bücher.',
        transcript: 'Ich kaufe zwei Bücher.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.passed);
    });

    test('跟读口径仍是原文召回率：多说的词不影响得分', () {
      final result = matcher.evaluate(
        referenceText: 'Der Mann gibt dem Kind ein Buch',
        transcript: 'der mann gibt dem kind ein buch ähm',
      );
      expect(result.score, closeTo(1.0, 0.001));
    });
  });

  group('SpeechTranscriptMatcher 语义校验强化', () {
    final matcher = SpeechTranscriptMatcher();

    test('dreißig 读成 vierzig 必须判不通过（ß 归一后仍是数词）', () {
      final result = matcher.evaluate(
        referenceText: 'Die Fahrkarte kostet heute genau dreißig Euro pro Person.',
        transcript: 'die fahrkarte kostet heute genau vierzig euro pro person',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
      expect(result.score, lessThan(0.85));
    });

    test('阿拉伯数字 30 读成 40 与德语数词口径一致', () {
      final result = matcher.evaluate(
        referenceText: 'Die Fahrkarte kostet heute genau 30 Euro pro Person.',
        transcript: 'die fahrkarte kostet heute genau 40 euro pro person',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('数字 1 允许按语法读成 einen / ein', () {
      final euro = matcher.evaluate(
        referenceText: 'Ich habe 1 Euro.',
        transcript: 'Ich habe einen Euro.',
      );
      expect(euro.status, SpeechPracticeAttemptStatus.passed);
      expect(euro.score, closeTo(1.0, 0.001));

      final uhr = matcher.evaluate(
        referenceText: 'Der Zug fährt um 1:00 Uhr ab.',
        transcript: 'Der Zug fährt um ein Uhr ab.',
      );
      expect(uhr.status, SpeechPracticeAttemptStatus.passed);
    });

    test('多说一个数词改变金额也判不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Ich bezahle heute 20 Euro.',
        transcript: 'Ich bezahle heute 20 000 Euro.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('原文 2 Äpfel 说成 2 oder 3 Äpfel 判不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Wir kaufen heute 2 Äpfel.',
        transcript: 'Wir kaufen heute 2 oder 3 Äpfel.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('反义可分前缀把 ausschalten 说成 einschalten 判不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Man muss das Gerät vor der Reparatur immer ausschalten.',
        transcript: 'Man muss das Gerät vor der Reparatur immer einschalten.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
      expect(result.score, lessThan(0.85));
    });

    test('句中名词关键事实读错（Berlin → München）判不通过', () {
      final result = matcher.evaluate(
        referenceText: 'Ich fahre morgen mit dem Zug nach Berlin.',
        transcript: 'Ich fahre morgen mit dem Zug nach München.',
      );
      expect(result.status, SpeechPracticeAttemptStatus.belowThreshold);
    });

    test('单字跟读出现两个候选词或别的词都不通过', () {
      for (final transcript in ['Kirche Kirsche', 'Kirsche', 'kirche kirsche']) {
        final result = matcher.evaluate(
          referenceText: 'Kirche',
          transcript: transcript,
        );
        expect(result.status, SpeechPracticeAttemptStatus.belowThreshold,
            reason: transcript);
      }
      final exact = matcher.evaluate(
        referenceText: 'Kirche',
        transcript: 'Kirche',
      );
      expect(exact.status, SpeechPracticeAttemptStatus.passed);
      final sharpS = matcher.evaluate(
        referenceText: 'Straße',
        transcript: 'Strasse',
      );
      expect(sharpS.status, SpeechPracticeAttemptStatus.passed);
    });
  });
}
