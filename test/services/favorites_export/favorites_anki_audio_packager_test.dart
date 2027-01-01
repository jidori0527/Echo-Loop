import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:echo_loop/models/favorites_export/favorites_export_data.dart';
import 'package:echo_loop/services/favorites_export/favorites_anki_audio_packager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_io/io.dart';

FavoritesExportDocument _doc({
  FavoriteAudioClip? sentenceClip,
  FavoriteAudioClip? wordClip,
  FavoriteAudioClip? badClip,
}) {
  return FavoritesExportDocument(
    sentenceGroups: [
      FavoriteSentenceGroup(
        sourceName: 'Folge 1',
        sourceMedia: FavoriteSourceMedia.audio,
        sentences: [
          FavoriteSentence(
            text: 'Ich stehe früh auf.',
            translation: '我起得早。',
            audio: sentenceClip,
          ),
        ],
      ),
    ],
    vocabulary: [
      FavoriteVocabularyEntry(
        term: 'aufstehen',
        isPhrase: false,
        definition: 'v. 起床',
        audio: wordClip,
      ),
      if (badClip != null)
        FavoriteVocabularyEntry(
          term: 'kaputt',
          isPhrase: false,
          definition: 'adj. 坏的',
          audio: badClip,
        ),
    ],
  );
}

void main() {
  test('packager 打包 notes.txt + media 音频 + README，失败片段跳过', () async {
    final rendered = <String>[];
    final packager = FavoritesAnkiAudioPackager(
      resolveSourcePath: (rel) async => '/data/$rel',
      renderClip: ({
        required sourcePath,
        required startMs,
        required endMs,
        required outputPath,
      }) async {
        if (sourcePath.contains('bad')) throw Exception('clip failed');
        rendered.add('${sourcePath.contains('good')}');
        await File(outputPath).writeAsBytes(
          utf8.encode('AUDIO|$sourcePath|$startMs|$endMs'),
        );
      },
    );
    final zip = await packager.buildZip(
      _doc(
        sentenceClip: const FavoriteAudioClip(
          sourcePath: 'audio/good.m4a',
          startMs: 1000,
          endMs: 2000,
          fileName: 'el_sentence_aaa.m4a',
        ),
        wordClip: const FavoriteAudioClip(
          sourcePath: 'audio/good.m4a',
          startMs: 3000,
          endMs: 4000,
          fileName: 'el_word_bbb.m4a',
        ),
        badClip: const FavoriteAudioClip(
          sourcePath: 'audio/bad.m4a',
          startMs: 5000,
          endMs: 6000,
          fileName: 'el_word_ccc.m4a',
        ),
      ),
    );

    final archive = ZipDecoder().decodeBytes(zip);
    final names = archive.files.map((f) => f.name).toList();
    expect(names, containsAll(['notes.txt', 'README.txt']));
    expect(names, contains('media/el_sentence_aaa.m4a'));
    expect(names, contains('media/el_word_bbb.m4a'));
    expect(names, isNot(contains('media/el_word_ccc.m4a')));

    final notes = utf8.decode(
      archive.findFile('notes.txt')!.content as List<int>,
    );
    expect(notes, contains('<br>[sound:el_sentence_aaa.m4a]'));
    expect(notes, contains('[sound:el_word_bbb.m4a]'));
    expect(notes, isNot(contains('el_word_ccc.m4a')));
    expect(notes, contains('#separator:tab'));

    final wordClip = utf8.decode(
      archive.findFile('media/el_word_bbb.m4a')!.content as List<int>,
    );
    expect(wordClip, 'AUDIO|/data/audio/good.m4a|3000|4000');
    final readme = utf8.decode(
      archive.findFile('README.txt')!.content as List<int>,
    );
    expect(readme, contains('collection.media'));

    // bad 片段没去调渲染（source 路径含 bad 时 resolve 后抛出）
    expect(rendered.length, 2);
  });

  test('没有音频片段时仍返回合法 ZIP（无 sound 引用）', () async {
    final packager = FavoritesAnkiAudioPackager(
      resolveSourcePath: (rel) async => rel,
      renderClip: ({
        required sourcePath,
        required startMs,
        required endMs,
        required outputPath,
      }) async {},
    );
    final zip = await packager.buildZip(_doc());
    final archive = ZipDecoder().decodeBytes(zip);
    final notes = utf8.decode(
      archive.findFile('notes.txt')!.content as List<int>,
    );
    expect(notes, isNot(contains('[sound:')));
    expect(notes, contains('Ich stehe früh auf.'));
  });


  test('打包过程按片段回调进度，取消时抛 AnkiExportCancelled', () async {
    final progressed = <String>[];
    final packager = FavoritesAnkiAudioPackager(
      resolveSourcePath: (rel) async => '/data/$rel',
      renderClip: ({
        required sourcePath,
        required startMs,
        required endMs,
        required outputPath,
      }) async {
        await File(outputPath).writeAsBytes(utf8.encode('AUDIO'));
      },
    );
    final doc = _doc(
      sentenceClip: const FavoriteAudioClip(
        sourcePath: 'audio/good.m4a',
        startMs: 1000,
        endMs: 2000,
        fileName: 'el_sentence_prog.m4a',
      ),
      wordClip: const FavoriteAudioClip(
        sourcePath: 'audio/good.m4a',
        startMs: 3000,
        endMs: 4000,
        fileName: 'el_word_prog.m4a',
      ),
    );

    await packager.buildZip(
      doc,
      onProgress: (completed, total) => progressed.add('$completed/$total'),
    );
    expect(progressed.first, '0/2');
    expect(progressed.last, '2/2');
    expect(progressed, contains('1/2'));

    await expectLater(
      packager.buildZip(doc, isCancelled: () => true),
      throwsA(isA<AnkiExportCancelled>()),
    );
  });
}
