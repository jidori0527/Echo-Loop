/// 字幕对白破折号清理测试。
library;

import 'package:echo_loop/utils/subtitle_dialogue_dash.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('stripDialogueDashPrefix', () {
    test('去掉行首 "- " 对白破折号', () {
      expect(stripDialogueDashPrefix('- Wer ist Yara?'), 'Wer ist Yara?');
      expect(stripDialogueDashPrefix('- Deine Tante?'), 'Deine Tante?');
    });

    test('兼容 en dash / em dash / 连续破折号', () {
      expect(stripDialogueDashPrefix('– Deine Tante?'), 'Deine Tante?');
      expect(stripDialogueDashPrefix('— Wer ist Yara?'), 'Wer ist Yara?');
      expect(stripDialogueDashPrefix('- - Hallo'), 'Hallo');
    });

    test('多行文本逐行清理', () {
      const input = '- Wer ist Yara?\n- Deine Tante?\nDie kenn ich nicht.';
      expect(
        stripDialogueDashPrefix(input),
        'Wer ist Yara?\nDeine Tante?\nDie kenn ich nicht.',
      );
    });

    test('不动词中连字符 / 数字区间 / 负数', () {
      for (final text in const [
        'E-Mail',
        '1990–1995',
        '-5 Grad',
        'Well-known fact.',
      ]) {
        expect(stripDialogueDashPrefix(text), text, reason: text);
      }
    });

    test('只有破折号或空白时原样保留', () {
      expect(stripDialogueDashPrefix('- '), '- ');
      expect(stripDialogueDashPrefix('—'), '—');
    });

    test('SRT 文本只清对白行，时间与序号行不动', () {
      const srt =
          '1\n'
          '00:00:01,000 --> 00:00:02,000\n'
          '- Wer ist Yara?\n'
          '\n'
          '2\n'
          '00:00:02,000 --> 00:00:03,000\n'
          '– Deine Tante?\n';
      const expected =
          '1\n'
          '00:00:01,000 --> 00:00:02,000\n'
          'Wer ist Yara?\n'
          '\n'
          '2\n'
          '00:00:02,000 --> 00:00:03,000\n'
          'Deine Tante?\n';
      expect(stripDialogueDashPrefix(srt), expected);
    });

    test('无匹配时返回等值文本', () {
      expect(stripDialogueDashPrefix('Hello'), 'Hello');
    });
  });
}
