import 'package:echo_loop/utils/cefr_listening_test.dart';
import 'package:echo_loop/utils/german_difficulty_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CEFR 听力测评计分', () {
    test('全对 → C2，12/12', () {
      final answers = {
        for (var i = 0; i < cefrListeningQuestions.length; i++)
          i: cefrListeningQuestions[i].correctIndex,
      };
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 12);
      expect(outcome.passedLevel, GermanCefrLevel.c2);
    });

    test('只对 A1 两题 → A1', () {
      final answers = {
        for (var i = 0; i < cefrListeningQuestions.length; i++)
          i: cefrListeningQuestions[i].level == GermanCefrLevel.a1
              ? cefrListeningQuestions[i].correctIndex
              : (cefrListeningQuestions[i].correctIndex + 1) % 3,
      };
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 2);
      expect(outcome.passedLevel, GermanCefrLevel.a1);
    });

    test('A1、A2 全对而 B1 只对一题 → A2', () {
      final answers = <int, int>{};
      for (var i = 0; i < cefrListeningQuestions.length; i++) {
        final q = cefrListeningQuestions[i];
        if (q.level == GermanCefrLevel.a1 || q.level == GermanCefrLevel.a2) {
          answers[i] = q.correctIndex;
        } else if (q.level == GermanCefrLevel.b1 && i == 4) {
          answers[i] = q.correctIndex;
        } else {
          answers[i] = (q.correctIndex + 1) % 3;
        }
      }
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 5);
      expect(outcome.passedLevel, GermanCefrLevel.a2);
    });

    test('全错 → 没有通过等级', () {
      final answers = {
        for (var i = 0; i < cefrListeningQuestions.length; i++)
          i: (cefrListeningQuestions[i].correctIndex + 1) % 3,
      };
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 0);
      expect(outcome.passedLevel, isNull);
    });

    test('每级恰好 2 题', () {
      for (final level in GermanCefrLevel.values) {
        expect(
          cefrListeningQuestions.where((q) => q.level == level).length,
          2,
        );
      }
    });
  });
}
