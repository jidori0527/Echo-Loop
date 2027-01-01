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

  group('isStopword', () {
    test('小写停用词返回 true', () {
      expect(isStopword('the'), isTrue);
      expect(isStopword('and'), isTrue);
      expect(isStopword('with'), isTrue);
      expect(isStopword('from'), isTrue);
      expect(isStopword('have'), isTrue);
    });

    test('大小写不敏感', () {
      expect(isStopword('The'), isTrue);
      expect(isStopword('AND'), isTrue);
      expect(isStopword('With'), isTrue);
    });

    test('带标点的停用词也能识别', () {
      expect(isStopword('the,'), isTrue);
      expect(isStopword('and.'), isTrue);
      expect(isStopword('"with"'), isTrue);
      expect(isStopword('(from)'), isTrue);
      expect(isStopword('the;'), isTrue);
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
