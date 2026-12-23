import 'dart:convert';

import 'package:echo_loop/models/dictionary/dictionary_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DictionaryEntry.fromJson', () {
    test('解析完整 v2 结构', () {
      final json = {
        'headword': 'vocabulary',
        'pronunciation': {'uk': 'vəˈkæb.jə.lər.i', 'us': 'vəˈkæb.jə.ler.i'},
        'meanings': [
          {
            'partOfSpeech': 'n.',
            'translation': ['词汇', '词汇量'],
            'definition': 'all the words known and used by a person',
            'usageNote': '不可数名词',
            'examples': [
              {
                'sentence': 'He has a wide vocabulary.',
                'translation': '他词汇量很大。',
              },
            ],
            'synonyms': ['lexicon', 'lexis'],
            'antonyms': <String>[],
          },
        ],
        'commonExpressions': [
          {
            'expression': 'expand one\'s vocabulary',
            'type': 'collocation',
            'meaning': '扩充词汇量',
            'example': {
              'sentence': 'Reading expands your vocabulary.',
              'translation': '阅读扩充词汇量。',
            },
          },
        ],
        'wordFamily': [
          {
            'word': 'vocabular',
            'partOfSpeech': 'adj.',
            'meaning': '词汇的',
            'example': {'sentence': '', 'translation': ''},
          },
        ],
        'forms': [
          {'form': 'vocabularies', 'label': '复数'},
        ],
        'etymology': '源自拉丁语 vocabulum。',
        'learnerTips': ['注意与 word 的区别。', '不可数，无复数。'],
      };

      final entry = DictionaryEntry.fromJson(json);

      expect(entry.headword, 'vocabulary');
      expect(entry.pronunciation.uk, 'vəˈkæb.jə.lər.i');
      expect(entry.pronunciation.us, 'vəˈkæb.jə.ler.i');
      expect(entry.meanings, hasLength(1));
      expect(entry.meanings.first.partOfSpeech, 'n.');
      expect(entry.meanings.first.translation, ['词汇', '词汇量']);
      expect(
        entry.meanings.first.definition,
        'all the words known and used by a person',
      );
      expect(
        entry.meanings.first.examples.first.sentence,
        'He has a wide vocabulary.',
      );
      expect(entry.meanings.first.synonyms, ['lexicon', 'lexis']);
      expect(entry.meanings.first.antonyms, isEmpty);
      expect(
        entry.commonExpressions.first.expression,
        "expand one's vocabulary",
      );
      expect(entry.wordFamily.first.word, 'vocabular');
      expect(entry.wordFamily.first.meaning, '词汇的');
      expect(entry.forms, hasLength(1));
      expect(entry.forms.first.form, 'vocabularies');
      expect(entry.forms.first.label, '复数');
      expect(entry.etymology, '源自拉丁语 vocabulum。');
      expect(entry.learnerTips, ['注意与 word 的区别。', '不可数，无复数。']);
      expect(entry.isEmpty, isFalse);
    });

    test('字段缺失/类型不符回退空串与空列表', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 123, // 类型不符
        'meanings': 'oops', // 类型不符
        // pronunciation/commonExpressions/wordFamily/etymology/learnerTips 全缺
      });

      expect(entry.headword, '');
      expect(entry.pronunciation.uk, '');
      expect(entry.pronunciation.us, '');
      expect(entry.meanings, isEmpty);
      expect(entry.commonExpressions, isEmpty);
      expect(entry.wordFamily, isEmpty);
      expect(entry.forms, isEmpty);
      expect(entry.etymology, '');
      expect(entry.learnerTips, isEmpty);
      expect(entry.isEmpty, isTrue);
    });

    test('learnerTips 非数组回退空列表，wordFamily.meaning 缺失回退空串', () {
      final entry = DictionaryEntry.fromJson({
        'learnerTips': '不是数组', // 类型不符
        'wordFamily': [
          {'word': 'runner', 'partOfSpeech': 'n.'}, // 缺 meaning
        ],
      });

      expect(entry.learnerTips, isEmpty);
      expect(entry.wordFamily.first.meaning, '');
    });

    test('meanings 内含非法元素被过滤', () {
      final entry = DictionaryEntry.fromJson({
        'meanings': [
          'not a map',
          {'partOfSpeech': 'v.', 'definition': '做'},
        ],
      });

      expect(entry.meanings, hasLength(1));
      expect(entry.meanings.first.partOfSpeech, 'v.');
      expect(entry.meanings.first.translation, isEmpty); // 缺 translation 兜底空列表
      expect(entry.meanings.first.usageNote, ''); // 缺失字段兜底
      expect(entry.meanings.first.examples, isEmpty);
    });

    test('translation 非数组回退空列表', () {
      final entry = DictionaryEntry.fromJson({
        'meanings': [
          {'partOfSpeech': 'n.', 'translation': '不是数组', 'definition': 'x'},
        ],
      });
      expect(entry.meanings.first.translation, isEmpty);
    });

    test('forms 非数组回退空列表，form/label 缺失回退空串', () {
      final entry = DictionaryEntry.fromJson({
        'forms': [
          {'form': 'ran'}, // 缺 label
          'not a map', // 非法元素被过滤
        ],
      });
      expect(entry.forms, hasLength(1));
      expect(entry.forms.first.form, 'ran');
      expect(entry.forms.first.label, '');

      final bad = DictionaryEntry.fromJson({'forms': '不是数组'});
      expect(bad.forms, isEmpty);
    });

    test('toJson / fromJson 往返一致', () {
      final json = {
        'headword': 'run',
        'pronunciation': {'uk': 'rʌn', 'us': 'rʌn'},
        'meanings': [
          {
            'partOfSpeech': 'v.',
            'definition': '跑',
            'usageNote': '',
            'examples': [
              {'sentence': 'I run.', 'translation': '我跑。'},
            ],
            'synonyms': <String>[],
            'antonyms': <String>[],
          },
        ],
        'commonExpressions': <Map<String, dynamic>>[],
        'wordFamily': <Map<String, dynamic>>[],
        'etymology': '',
        'learnerTips': <String>[],
      };

      final roundTrip = DictionaryEntry.fromJson(
        DictionaryEntry.fromJson(json).toJson(),
      );

      expect(roundTrip.headword, 'run');
      expect(roundTrip.meanings.first.definition, '跑');
      expect(roundTrip.meanings.first.examples.first.translation, '我跑。');
    });

    test('只有音标也不算空', () {
      final entry = DictionaryEntry.fromJson({
        'pronunciation': {'uk': 'test', 'us': ''},
      });
      expect(entry.isEmpty, isFalse);
    });
  });

  group('WordForm.fromJson', () {
    test('兼容网关 label+value：Haus 冠词、第二格与复数', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 'Haus',
        'forms': [
          {'label': 'Artikel', 'value': 'das'},
          {'label': 'Genitiv', 'value': 'des Hauses'},
          {'label': 'Plural', 'value': 'die Häuser'},
        ],
      });

      expect(entry.forms.map((f) => f.label).toList(), [
        'Artikel',
        'Genitiv',
        'Plural',
      ]);
      expect(entry.forms.map((f) => f.form).toList(), [
        'das',
        'des Hauses',
        'die Häuser',
      ]);
    });

    test('兼容网关 label+value：warten 动词变位与介词', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 'warten',
        'forms': [
          {'label': 'Präsens (er/sie/es)', 'value': 'wartet'},
          {'label': 'Präteritum', 'value': 'wartete'},
          {'label': 'Partizip II', 'value': 'gewartet'},
          {'label': 'Präposition', 'value': 'auf'},
        ],
      });

      expect(entry.forms.map((f) => (f.label, f.form)).toList(), [
        ('Präsens (er/sie/es)', 'wartet'),
        ('Präteritum', 'wartete'),
        ('Partizip II', 'gewartet'),
        ('Präposition', 'auf'),
      ]);
    });

    test('兼容网关 label+value：schön 比较级与最高级', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 'schön',
        'forms': [
          {'label': 'Komparativ', 'value': 'schöner'},
          {'label': 'Superlativ', 'value': 'am schönsten'},
        ],
      });

      expect(entry.forms.map((f) => f.form).toList(), [
        'schöner',
        'am schönsten',
      ]);
      expect(entry.forms.map((f) => f.label).toList(), [
        'Komparativ',
        'Superlativ',
      ]);
    });

    test('优先使用非空有效 form，旧格式保持可用', () {
      final preferred = WordForm.fromJson({
        'form': 'ging',
        'label': 'Präteritum',
        'value': 'geht',
      });
      expect(preferred.form, 'ging');
      expect(preferred.label, 'Präteritum');

      final legacy = WordForm.fromJson({'form': 'ran', 'label': '过去式'});
      expect(legacy.form, 'ran');
      expect(legacy.label, '过去式');

      final padded = WordForm.fromJson({'form': '  ran  ', 'label': '过去式'});
      expect(padded.form, 'ran');
    });

    test('form 空白或类型无效时回退 value，非字符串不会被强转', () {
      expect(
        WordForm.fromJson({'form': '   ', 'label': 'Artikel', 'value': 'das'})
            .form,
        'das',
      );
      expect(
        WordForm.fromJson({
          'form': 123,
          'label': 'Präteritum',
          'value': 'wartete',
        }).form,
        'wartete',
      );
      expect(
        WordForm.fromJson({'form': false, 'label': 'Artikel', 'value': 456})
            .form,
        '',
      );
      expect(
        WordForm.fromJson({
          'label': 'Plural',
          'value': ['die Häuser'],
        }).form,
        '',
      );
      expect(WordForm.fromJson({'label': 'Plural', 'value': '   '}).form, '');

      final badLabel = WordForm.fromJson({'label': 7, 'value': 'das'});
      expect(badLabel.form, 'das');
      expect(badLabel.label, '');
    });

    test('缓存往返：网关 label+value 仍按 form/label 旧格式保存并在读回后保留', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 'schön',
        'forms': [
          {'label': 'Komparativ', 'value': 'schöner'},
          {'label': 'Superlativ', 'value': 'am schönsten'},
        ],
      });

      final encoded = entry.toJson();
      expect(encoded['forms'], [
        {'form': 'schöner', 'label': 'Komparativ'},
        {'form': 'am schönsten', 'label': 'Superlativ'},
      ]);

      final cached = DictionaryEntry.fromJson(
        jsonDecode(jsonEncode(encoded)) as Map<String, dynamic>,
      );
      expect(cached.forms.map((f) => f.form).toList(), [
        'schöner',
        'am schönsten',
      ]);
      expect(cached.forms.map((f) => f.label).toList(), [
        'Komparativ',
        'Superlativ',
      ]);
    });

    test('类型无效的 value 经缓存往返仍为空串，不生成伪词形', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 'Haus',
        'forms': [
          {'label': 'Artikel', 'value': 123},
        ],
      });

      final cached = DictionaryEntry.fromJson(
        jsonDecode(jsonEncode(entry.toJson())) as Map<String, dynamic>,
      );
      expect(cached.forms.single.form, '');
      expect(cached.forms.single.label, 'Artikel');
    });

    test('仅含空白或无效词形的条目不视为有可展示内容', () {
      final entry = DictionaryEntry.fromJson({
        'headword': 'Haus',
        'forms': [
          {'label': 'Artikel', 'value': '   '},
          {'label': 'Plural', 'value': 456},
        ],
      });

      expect(entry.isEmpty, isTrue);
    });
  });

  group('MultiWordDictionaryEntry.fromJson', () {
    test('解析新多词表达结构', () {
      final entry = MultiWordDictionaryEntry.fromJson({
        'originalExpression': 'pretty busy',
        'naturalness': '',
        'category': '搭配',
        'pronunciationTips': ['pretty 可弱读。'],
        'keyPoints': [
          {
            'point': 'pretty 是程度副词，不是“漂亮”。',
            'sentence': 'It’s pretty cold today.',
            'translation': '今天挺冷的。',
          },
        ],
        'meanings': [
          {
            'translation': ['挺忙的'],
            'examples': [
              {
                'sentence': 'I’m pretty busy this afternoon.',
                'translation': '我今天下午挺忙的。',
              },
            ],
          },
        ],
        'similarExpressions': [
          {
            'expression': 'very busy',
            'difference': '语气更强。',
            'sentence': 'I’m very busy this week.',
            'translation': '我这周非常忙。',
          },
        ],
        'background': '',
      });

      final multi = entry;
      expect(multi.headword, 'pretty busy');
      expect(multi.category, '搭配');
      expect(multi.pronunciationTips, ['pretty 可弱读。']);
      expect(multi.keyPoints.first.point, 'pretty 是程度副词，不是“漂亮”。');
      expect(multi.keyPoints.first.sentence, 'It’s pretty cold today.');
      expect(multi.keyPoints.first.translation, '今天挺冷的。');
      expect(multi.meanings.first.translation, ['挺忙的']);
      expect(
        multi.meanings.first.examples.first.sentence,
        'I’m pretty busy this afternoon.',
      );
      expect(multi.similarExpressions.first.expression, 'very busy');
      expect(
        multi.similarExpressions.first.sentence,
        'I’m very busy this week.',
      );
      expect(multi.isEmpty, isFalse);
    });

    test('字段缺失/类型不符防御性回退', () {
      final entry = MultiWordDictionaryEntry.fromJson({
        'originalExpression': 123,
        'meanings': 'bad',
        'similarExpressions': [
          {'expression': 'very busy'},
          'bad',
        ],
      });

      expect(entry.headword, '');
      expect(entry.meanings, isEmpty);
      expect(entry.similarExpressions, hasLength(1));
      expect(entry.similarExpressions.first.expression, 'very busy');
      expect(entry.similarExpressions.first.difference, '');
    });

    test('toJson 不再写入 queryType 字段', () {
      final single = DictionaryEntry.fromJson({'headword': 'run'}).toJson();
      final multi = MultiWordDictionaryEntry.fromJson({
        'originalExpression': 'break a leg',
      }).toJson();

      expect(single, isNot(contains('queryType')));
      expect(multi, isNot(contains('queryType')));
    });
  });
}
