import 'package:echo_loop/models/dictionary/dictionary_entry.dart';
import 'package:echo_loop/utils/german_forms.dart';
import 'package:flutter_test/flutter_test.dart';

DictionaryEntry _entry({
  required String headword,
  List<WordForm> forms = const [],
}) => DictionaryEntry(
  headword: headword,
  pronunciation: const Pronunciation(uk: '', us: ''),
  meanings: const [],
  commonExpressions: const [],
  wordFamily: const [],
  forms: forms,
  etymology: '',
  learnerTips: const [],
);

void main() {
  group('germanFormsHint', () {
    test('名词带冠词与复数：拼成「冠词 + 词头 · Plural」', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'Tasche',
          forms: const [
            WordForm(label: 'Artikel', form: 'die'),
            WordForm(label: 'Plural', form: 'die Taschen'),
          ],
        ),
      );
      expect(hint, 'die Tasche · Plural: die Taschen');
    });

    test('只有冠词时只输出冠词 + 词头', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'Haus',
          forms: const [WordForm(label: 'Artikel', form: 'das')],
        ),
      );
      expect(hint, 'das Haus');
    });

    test('词头已带冠词时不重复', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'der Baum',
          forms: const [
            WordForm(label: 'Artikel', form: 'der'),
            WordForm(label: 'Plural', form: 'die Bäume'),
          ],
        ),
      );
      expect(hint, 'der Baum · Plural: die Bäume');
    });

    test('模型不确定给出 der/die/das 占位时不加冠词，只保留复数', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'Tasche',
          forms: const [
            WordForm(label: 'Artikel', form: 'der/die/das'),
            WordForm(label: 'Plural', form: 'die Taschen'),
          ],
        ),
      );
      expect(hint, 'Tasche · Plural: die Taschen');
    });

    test('无 forms / 非词典条目时返回 null', () {
      expect(germanFormsHint(_entry(headword: 'laufen')), isNull);
      expect(germanFormsHint(null), isNull);
    });

    test('动词带 Präsens/Präteritum/Partizip II/Präposition 时依次拼出', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'warten',
          forms: const [
            WordForm(label: 'Präsens', form: 'wartet'),
            WordForm(label: 'Präteritum', form: 'wartete'),
            WordForm(label: 'Partizip II', form: 'gewartet'),
            WordForm(label: 'Präposition', form: 'auf + Akkusativ'),
          ],
        ),
      );
      expect(
        hint,
        'warten · Präsens: wartet · Präteritum: wartete · '
        'Partizip II: gewartet · Präposition: auf + Akkusativ',
      );
    });

    test('形容词带 Komparativ/Superlativ 时拼出', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'schön',
          forms: const [
            WordForm(label: 'Komparativ', form: 'schöner'),
            WordForm(label: 'Superlativ', form: 'am schönsten'),
          ],
        ),
      );
      expect(hint, 'schön · Komparativ: schöner · Superlativ: am schönsten');
    });

    test('复合词 Bestandteile 也进提示', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'Bundeskanzler',
          forms: const [
            WordForm(label: 'Artikel', form: 'der'),
            WordForm(label: 'Bestandteile', form: 'Bund + Kanzler'),
          ],
        ),
      );
      expect(hint, 'der Bundeskanzler · Bestandteile: Bund + Kanzler');
    });

    test('复数里已带冠词时按原样保留', () {
      final hint = germanFormsHint(
        _entry(
          headword: 'Kind',
          forms: const [
            WordForm(label: 'Artikel', form: 'das'),
            WordForm(label: 'Plural', form: 'die Kinder'),
          ],
        ),
      );
      expect(hint, 'das Kind · Plural: die Kinder');
    });
  });

  group('germanLemma', () {
    test('复数与屈折折叠到同一词元', () {
      expect(germanLemma('Kinder'), germanLemma('Kind'));
      expect(germanLemma('kind'), 'kind');
      expect(germanLemma('Häuser'), germanLemma('Haus'));
      expect(germanLemma('Schule'), germanLemma('Schulen'));
      expect(germanLemma('Tasche'), germanLemma('Taschen'));
      expect(germanLemma('arbeitete'), germanLemma('arbeiten'));
      expect(germanLemma('arbeitet'), germanLemma('arbeiten'));
    });

    test('变音折叠与 ß→ss', () {
      expect(germanLemma('Straße'), 'strass');
      expect(germanLemma('Straßen'), germanLemma('Straße'));
      expect(germanLemma('Äpfel'), germanLemma('Apfel'));
      expect(germanLemma('schön'), 'schön');
    });

    test('折叠会误并不同真词时保持分离', () {
      expect(germanLemma('schön'), isNot(germanLemma('schon')));
      expect(germanLemma('wurde'), isNot(germanLemma('würde')));
      expect(germanLemma('Maße'), isNot(germanLemma('Masse')));
      expect(germanLemma('Leiter'), isNot(germanLemma('leiten')));
      expect(germanLemma('Miete'), isNot(germanLemma('mieten')));
      expect(germanLemma('Steuer'), isNot(germanLemma('steuern')));
      expect(germanLemma('Lehrer'), isNot(germanLemma('lehren')));
      // 变音折叠后撞上基础词的误合并（Küchen/Kuchen、wäre/Ware）。
      expect(germanLemma('Küchen'), isNot(germanLemma('Kuchen')));
      expect(germanLemma('wäre'), isNot(germanLemma('Ware')));
      expect(germanLemma('schöner'), germanLemma('schön'));

      // 词干元音变化的不规则动词：变位形归到同一词元。
      expect(germanLemma('liest'), germanLemma('lesen'));
      expect(germanLemma('las'), germanLemma('lesen'));
      expect(germanLemma('gelesen'), germanLemma('lesen'));
      expect(germanLemma('kann'), germanLemma('können'));
      expect(germanLemma('konnte'), germanLemma('können'));
      expect(germanLemma('gekonnt'), germanLemma('können'));
      expect(germanLemma('spricht'), germanLemma('sprechen'));
      expect(germanLemma('gesprochen'), germanLemma('sprechen'));
    });

    test('短词与例外词不被削空或误并', () {
      expect(germanLemma('die'), 'die');
      expect(germanLemma('ist'), 'ist');
      expect(germanLemma('Basis'), 'basis');
      expect(germanLemma('Virus'), 'virus');
      expect(germanLemma('Abend'), 'abend');
      expect(germanLemma('Jugend'), 'jugend');
      expect(germanLemma('Seite'), 'seite');
      expect(germanLemma('heute'), 'heute');
      expect(germanLemma('Karte'), 'karte');
    });
  });

  group('德语名词候选与词典冠词', () {
    test('germanNounCandidates 忽略句首词、去重并保序', () {
      expect(
        germanNounCandidates('Der große Mann kauft frisches Brot und Milch.'),
        ['Mann', 'Brot', 'Milch'],
      );
      expect(germanNounCandidates('\nFrau kommt'), isEmpty); // 段首词仍视为句首
      expect(germanNounCandidates('Der Mann und der Mann'), ['Mann']);
      expect(germanNounCandidates('nur klein'), isEmpty);
    });
  });

  group('德语名词冠词与格变格', () {
    test('germanBaseArticle 取单一 Artikel，忽略不确定占位', () {
      final entry = _entry(
        headword: 'Frau',
        forms: const [WordForm(label: 'Artikel', form: 'die')],
      );
      expect(germanBaseArticle(entry), 'die');
      final uncertain = _entry(
        headword: 'Kind',
        forms: const [WordForm(label: 'Artikel', form: 'der/die/das')],
      );
      expect(germanBaseArticle(uncertain), isNull);
    });

    test('定冠词四格变格表覆盖三性', () {
      expect(germanDefiniteArticleDeclension('der'), {
        'nom': 'der',
        'akk': 'den',
        'dat': 'dem',
        'gen': 'des',
      });
      expect(germanDefiniteArticleDeclension('die'), {
        'nom': 'die',
        'akk': 'die',
        'dat': 'der',
        'gen': 'der',
      });
      expect(germanDefiniteArticleDeclension('das'), {
        'nom': 'das',
        'akk': 'das',
        'dat': 'dem',
        'gen': 'des',
      });
      expect(germanDefiniteArticleDeclension('der/die/das'), isNull);
      expect(germanPluralArticleDeclension(), {
        'nom': 'die',
        'akk': 'die',
        'dat': 'den',
        'gen': 'der',
      });
    });
  });
}
