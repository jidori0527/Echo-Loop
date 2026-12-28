import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:echo_loop/models/favorites_export/favorites_export_data.dart';
import 'package:echo_loop/services/favorites_export/favorites_anki_tsv_builder.dart';

void main() {
  test('生成 Anki 指令头与卡片行，字段内 tab / 换行不出现在行中', () {
    const document = FavoritesExportDocument(
      sentenceGroups: [
        FavoriteSentenceGroup(
          sourceName: 'Tagesschau',
          sentences: [
            FavoriteSentence(
              text: 'Guten Tag.\nWie geht es?',
              translation: '你好。',
            ),
            FavoriteSentence(text: 'Ohne Übersetzung.'),
          ],
        ),
      ],
      vocabulary: [
        FavoriteVocabularyEntry(
          term: 'die Tasche',
          isPhrase: false,
          phonetic: '/ˈtaʃə/',
          definition: 'n. 包',
          formsHint: 'die Tasche · Plural: die Taschen',
          example: FavoriteExample(
            text: 'Meine Tasche\tist neu.',
            translation: '我的包是新的。',
          ),
          sourceSentence: 'Die Tasche steht dort.',
        ),
        FavoriteVocabularyEntry(term: 'auf jeden Fall', isPhrase: true),
      ],
    );

    final lines = utf8
        .decode(buildFavoritesAnkiTsvBytes(document))
        .split('\n');

    expect(lines[0], '#separator:tab');
    expect(lines[1], '#html:true');
    expect(lines[2], '#columns:正面\t背面\t标签');
    expect(lines[3], '#tags column:3');

    // 句子卡：原文换行转 <br>，译文缺失时背面留空
    expect(lines[4], 'Guten Tag.<br>Wie geht es?\t你好。\techoloop 句子');
    expect(lines[5], 'Ohne Übersetzung.\t\techoloop 句子');

    // 词汇卡：音标 → 释义 → 例句（tab 转空格，含译文）→ 来源句
    expect(
      lines[6],
      'die Tasche\t'
      '/ˈtaʃə/<br>n. 包<br>die Tasche · Plural: die Taschen<br>'
      '例句：Meine Tasche ist neu.<br>'
      '我的包是新的。<br>来源句：Die Tasche steht dort.\t'
      'echoloop 德语 词汇',
    );
    expect(lines[7], 'auf jeden Fall\t\techoloop 德语 词汇');
  });

  test('词汇卡带来源素材时输出来源素材行', () {
    const document = FavoritesExportDocument(
      vocabulary: [
        FavoriteVocabularyEntry(
          term: 'aufstehen',
          isPhrase: false,
          sourceName: 'Tagesschau',
          sourceSentence: 'Ich stehe früh auf.',
        ),
      ],
    );
    final lines = utf8
        .decode(buildFavoritesAnkiTsvBytes(document))
        .split('\n');
    expect(
      lines[4],
      'aufstehen\t来源素材：Tagesschau<br>来源句：Ich stehe früh auf.\t'
      'echoloop 德语 词汇',
    );
  });

  test('空文档只输出指令头', () {
    final lines = utf8
        .decode(buildFavoritesAnkiTsvBytes(const FavoritesExportDocument()))
        .split('\n');

    expect(lines.where((line) => line.isNotEmpty).length, 4);
  });
}
