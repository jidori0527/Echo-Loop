import 'package:echo_loop/utils/german_input_assist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('germanTransliterationAlternatives', () {
    test('ae/oe/ue 生成对应变音候选且不含原输入', () {
      expect(germanTransliterationAlternatives('schoen'), contains('schön'));
      expect(germanTransliterationAlternatives('Schoen'), contains('Schön'));
      expect(germanTransliterationAlternatives('fuer'), contains('für'));
      expect(germanTransliterationAlternatives('haeuser'), contains('häuser'));
      for (final r in germanTransliterationAlternatives('schoen')) {
        expect(r, isNot('schoen'));
      }
    });

    test('ss 生成 ß 候选，纯变音候选排在 ß 之前', () {
      expect(germanTransliterationAlternatives('strasse'), contains('straße'));
      expect(germanTransliterationAlternatives('Strasse'), contains('Straße'));
      expect(germanTransliterationAlternatives('gross'), contains('groß'));
      final mixed = germanTransliterationAlternatives('muesse');
      expect(mixed, isNotEmpty);
      expect(mixed.length, lessThanOrEqualTo(4));
      // 只换 umlaut 的候选 muesse->müesse 在前，含 ß 的在后。
      expect(mixed.first.contains('ß'), isFalse);
    });

    test('没有可替换转写或含数字空白时返回空', () {
      expect(germanTransliterationAlternatives('Haus'), isEmpty);
      expect(germanTransliterationAlternatives('schön'), isEmpty);
      expect(germanTransliterationAlternatives(''), isEmpty);
      expect(germanTransliterationAlternatives('   '), isEmpty);
      expect(germanTransliterationAlternatives('abc123ae'), isEmpty);
      expect(germanTransliterationAlternatives('strasse!'), isEmpty);
      expect(germanTransliterationAlternatives('a' * 60), isEmpty);
    });

    test('组合数量有上限且不重复', () {
      final result = germanTransliterationAlternatives('aeaeaeaeae');
      expect(result.length, lessThanOrEqualTo(4));
      expect(result.toSet().length, result.length);
      expect(result, isNot(contains('aeaeaeaeae')));
    });
  });

  group('insertGermanChar', () {
    test('折叠光标处插入并把光标移到插入字符之后', () {
      final v = insertGermanChar(
        const TextEditingValue(
          text: 'sch_n',
          selection: TextSelection.collapsed(offset: 3),
        ),
        'ö',
      );
      expect(v.text, 'schö_n');
      expect(v.selection.baseOffset, 4);
      expect(v.selection.extentOffset, 4);
    });

    test('选中区间时替换选中文本', () {
      final v = insertGermanChar(
        const TextEditingValue(
          text: 'schoen',
          selection: TextSelection(baseOffset: 3, extentOffset: 5),
        ),
        'ö',
      );
      expect(v.text, 'schön');
      expect(v.selection.baseOffset, 4);
    });

    test('非法 selection（如 -1）回退到末尾追加不崩溃', () {
      final v = insertGermanChar(
        const TextEditingValue(
          text: 'Strase',
          selection: TextSelection.collapsed(offset: -1),
        ),
        'ß',
      );
      expect(v.text, 'Straseß');
      expect(v.selection.baseOffset, 7);
    });
  });
}
