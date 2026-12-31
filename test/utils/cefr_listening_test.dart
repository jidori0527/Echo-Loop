import 'dart:math';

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

    test('只答对 C2 两题仍没有通过等级，不能跳过 A1–C1', () {
      final answers = {
        for (var i = 0; i < cefrListeningQuestions.length; i++)
          i: cefrListeningQuestions[i].level == GermanCefrLevel.c2
              ? cefrListeningQuestions[i].correctIndex
              : (cefrListeningQuestions[i].correctIndex + 1) % 3,
      };
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 2);
      expect(outcome.passedLevel, isNull);
    });

    test('A1 错一道、其余全对 → C2（不再因一道基础题跌到 A1 以下）', () {
      final answers = <int, int>{};
      for (var i = 0; i < cefrListeningQuestions.length; i++) {
        final q = cefrListeningQuestions[i];
        final isFirstA1 = q.level == GermanCefrLevel.a1 && i == 0;
        answers[i] = isFirstA1 ? (q.correctIndex + 1) % 3 : q.correctIndex;
      }
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 11);
      expect(outcome.passedLevel, GermanCefrLevel.c2);
    });

    test('C2 错一道、其余全对 → C1', () {
      final answers = <int, int>{};
      for (var i = 0; i < cefrListeningQuestions.length; i++) {
        final q = cefrListeningQuestions[i];
        final isFirstC2 = q.level == GermanCefrLevel.c2 && i == 10;
        answers[i] = isFirstC2 ? (q.correctIndex + 1) % 3 : q.correctIndex;
      }
      final outcome = scoreCefrListening(answers);
      expect(outcome.correctCount, 11);
      expect(outcome.passedLevel, GermanCefrLevel.c1);
    });

    test('正确答案不会是同题唯一最长的选项（避免只挑最长答案）', () {
      for (final q in cefrListeningQuestions) {
        final correctLength = q.options[q.correctIndex].length;
        final longestOther = q.options
            .where((o) => o != q.options[q.correctIndex])
            .map((o) => o.length)
            .reduce((a, b) => a > b ? a : b);
        expect(
          correctLength <= longestOther,
          isTrue,
          reason: '${q.question} 的正确答案是唯一最长的选项',
        );
      }
    });

    test('随机题序与选项顺序保持题目和选项映射正确', () {
      final session = buildCefrListeningSession(random: Random(42));
      expect(session.length, cefrListeningQuestions.length);
      expect(session.map((v) => v.questionIndex).toSet(), {
        for (var i = 0; i < cefrListeningQuestions.length; i++) i,
      });
      for (final view in session) {
        expect(view.optionOrder.toSet(), {
          for (var i = 0; i < view.question.options.length; i++) i,
        });
        expect(view.question.options[view.originalOptionIndex(0)], isNotEmpty);
      }
    });

    test('多次随机后正确答案在界面上的位置不会固定', () {
      final correctPositions = <int>{};
      for (var seed = 0; seed < 40; seed++) {
        final session = buildCefrListeningSession(random: Random(seed));
        for (final view in session) {
          final displayIndex = view.optionOrder.indexOf(
            view.question.correctIndex,
          );
          correctPositions.add(displayIndex);
        }
      }
      expect(correctPositions.length, greaterThan(1));
    });

    test('每级恰好 2 题', () {
      for (final level in GermanCefrLevel.values) {
        expect(cefrListeningQuestions.where((q) => q.level == level).length, 2);
      }
    });
  });

  group('CEFR 听力测评等级证据', () {
    test('目标等级自身答对 0 题时不能靠低等级加权分拿到该等级', () {
      final answers = <int, int>{};
      for (var i = 0; i < cefrListeningQuestions.length; i++) {
        final q = cefrListeningQuestions[i];
        final isB1 = q.level == GermanCefrLevel.b1;
        final correctLevels = {
          GermanCefrLevel.a1,
          GermanCefrLevel.a2,
          GermanCefrLevel.b2,
        };
        answers[i] = !isB1 && correctLevels.contains(q.level)
            ? q.correctIndex
            : (q.correctIndex + 1) % 3;
      }
      final outcome = scoreCefrListening(answers);
      expect(outcome.passedLevel, GermanCefrLevel.a2);
      expect(outcome.correctByLevel[GermanCefrLevel.b1], 0);
    });

    test('随机作答基线：B1 及以上与 B2 及以上的理论概率下降', () {
      // 枚举 3^12 份答卷（每题 3 选项），统计按当前规则能拿到的等级。
      var b1Plus = 0;
      var b2Plus = 0;
      const weights = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6];
      const thresholds = [2, 6, 12, 20, 30, 40];
      final levels = List.generate(12, (i) => i ~/ 2);
      for (var code = 0; code < 531441; code++) {
        var c = code;
        final correct = List<bool>.filled(12, false);
        for (var i = 0; i < 12; i++) {
          correct[i] = c % 3 == 0;
          c ~/= 3;
        }
        var weighted = 0;
        for (var i = 0; i < 12; i++) {
          if (correct[i]) weighted += weights[i];
        }
        var cumCorrect = 0;
        var passed = -1;
        var lowerLevelsHaveEvidence = true;
        for (var level = 0; level < 6; level++) {
          var own = 0;
          for (var i = 0; i < 12; i++) {
            if (levels[i] == level && correct[i]) own++;
          }
          cumCorrect += own;
          if (weighted >= thresholds[level] &&
              cumCorrect / (2 * (level + 1)) >= 0.5 &&
              lowerLevelsHaveEvidence &&
              own >= 1) {
            passed = level;
          }
          lowerLevelsHaveEvidence = lowerLevelsHaveEvidence && own >= 1;
        }
        if (passed >= 2) b1Plus++;
        if (passed >= 3) b2Plus++;
      }
      final total = 531441;
      expect(b1Plus / total, lessThan(0.2691));
      expect(b2Plus / total, lessThan(0.1082));
      // 记录当前口径的精确概率，便于报告与回归。
      // ignore: avoid_print
      print('CEFR random baseline B1+ ${b1Plus}/$total '
          '${(b1Plus * 100 / total).toStringAsFixed(2)}% '
          'B2+ ${b2Plus}/$total ${(b2Plus * 100 / total).toStringAsFixed(2)}%');
    });
  });
}
