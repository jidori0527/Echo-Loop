import 'package:echo_loop/utils/german_difficulty_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('德语难度分析', () {
    test('简单短句 → A1', () {
      final result = analyzeGermanDifficulty(
        'Ich heiße Anna. Ich wohne in Berlin. Ich komme aus Polen.',
        durationSeconds: 20,
      );
      expect(result.level, GermanCefrLevel.a1);
      expect(result.wordCount, 11);
    });

    test('中等句长 + 从句 + 正常语速 → B1', () {
      final result = analyzeGermanDifficulty(
        'Ich lerne seit drei Monaten Deutsch, weil ich in Deutschland arbeiten und studieren möchte.',
        durationSeconds: 8,
      );
      expect(result.level, GermanCefrLevel.b1);
    });

    test('长句 + 快语速 + 虚拟式/复合长词密集 → C1 或 C2', () {
      final result = analyzeGermanDifficulty(
        'Obwohl die wirtschaftliche Entwicklung in verschiedenen europäischen Ländern unterschiedlich verlaufen wäre, hätten die verantwortlichen Entscheidungsträger rechtzeitig Maßnahmen ergreifen müssen, damit die Bevölkerung nicht benachteiligt würde.',
        durationSeconds: 10,
      );
      expect(
        [GermanCefrLevel.c1, GermanCefrLevel.c2],
        contains(result.level),
      );
    });

    test('过滤 SRT 序号/时间码/标签，且词数不足返回 null', () {
      const shortSrt = '1\n00:00:00,000 --> 00:00:02,000\n<i>Guten Morgen.</i>\n';
      expect(plainTextFromSrt(shortSrt), 'Guten Morgen.');
      expect(estimateGermanDifficultyFromSrt(shortSrt), isNull);

      const srt = '''
1
00:00:00,000 --> 00:00:03,000
Ich lerne seit drei Monaten Deutsch,

2
00:00:03,000 --> 00:00:06,000
weil ich in Deutschland arbeiten möchte.
''';
      expect(estimateGermanDifficultyFromSrt(srt), GermanCefrLevel.b1);
    });
  });
}
