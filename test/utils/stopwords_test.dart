import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/utils/stopwords.dart';

void main() {
  group('德语停用词', () {
    test('德语冠词/代词/介词/连词被过滤', () {
      expect(isStopword('der'), isTrue);
      expect(isStopword('die'), isTrue);
      expect(isStopword('das'), isTrue);
      expect(isStopword('und'), isTrue);
      expect(isStopword('ich'), isTrue);
      expect(isStopword('für'), isTrue);
      expect(isStopword('über'), isTrue);
    });

    test('ü 不会被标点正则剥掉', () {
      expect(isStopword('über,'), isTrue);
      expect(isStopword('Über'), isTrue);
      expect(isStopword('Kaffee'), isFalse);
      expect(isStopword('Straße'), isFalse);
    });

    test('高频缩合介词、代词与情态动词被过滤', () {
      for (final word in [
        'zum',
        'zur',
        'vom',
        'beim',
        'ins',
        'aufs',
        'fürs',
        'übers',
        'ihn',
        'ihm',
        'ihnen',
        'man',
        'was',
        'dieser',
        'welche',
        'nichts',
        'würde',
        'könnte',
        'hätte',
        'wäre',
        'deshalb',
        'trotzdem',
        'vielleicht',
      ]) {
        expect(isStopword(word), isTrue, reason: '$word 应为德语停用词');
      }
      for (final word in ['Bahnhof', 'Termin', 'arbeiten', 'schnell', 'Zug']) {
        expect(isStopword(word), isFalse, reason: '$word 不应被当作停用词');
      }
    });
  });

  group('只使用德语停用词', () {
    test('英语功能词与常见词不被误判为停用词', () {
      for (final word in [
        'the',
        'and',
        'with',
        'from',
        'have',
        'Not',
        'Still',
        'also',
        'Most',
        'Mine',
      ]) {
        expect(isStopword(word), isFalse, reason: '$word 是英语词，不应被吞');
      }
    });

    test('德语停用词大小写不敏感', () {
      expect(isStopword('Der'), isTrue);
      expect(isStopword('UND'), isTrue);
      expect(isStopword('Mit'), isTrue);
    });

    test('带标点的德语停用词也能识别', () {
      expect(isStopword('der,'), isTrue);
      expect(isStopword('und.'), isTrue);
      expect(isStopword('"mit"'), isTrue);
      expect(isStopword('(von)'), isTrue);
      expect(isStopword('der;'), isTrue);
    });

    test('非停用词返回 false', () {
      expect(isStopword('beautiful'), isFalse);
      expect(isStopword('sunset'), isFalse);
      expect(isStopword('algorithm'), isFalse);
      expect(isStopword('practice'), isFalse);
    });

    test('空字符串返回 false', () {
      expect(isStopword(''), isFalse);
    });

    test('纯标点返回 false', () {
      expect(isStopword('...'), isFalse);
      expect(isStopword(','), isFalse);
    });
  });
}
