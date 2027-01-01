import 'package:echo_loop/services/embedded_subtitle_extractor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('常见文本字幕编码可转换', () {
    for (final codec in const [
      'subrip',
      'srt',
      'ass',
      'ssa',
      'webvtt',
      'mov_text',
    ]) {
      expect(isTextSubtitleCodec(codec), isTrue, reason: codec);
      expect(isTextSubtitleCodec(codec.toUpperCase()), isTrue, reason: codec);
    }
  });

  test('图片字幕编码不会误判为文本', () {
    for (final codec in const [
      'hdmv_pgs_subtitle',
      'dvd_subtitle',
      'dvb_subtitle',
      'xsub',
      '',
    ]) {
      expect(isTextSubtitleCodec(codec), isFalse, reason: codec);
    }
  });

  group('selectManualTextTracks', () {
    test('跳过图片与强制字幕，德语轨排首且组内保持原顺序', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 1,
          subtitleOrdinal: 0,
          codec: 'hdmv_pgs_subtitle',
          language: 'ger',
          title: 'German PGS',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 1,
          codec: 'subrip',
          language: 'eng',
          title: 'English',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 2,
          codec: 'subrip',
          language: 'ger',
          isForced: true,
          title: 'Forced German',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 4,
          subtitleOrdinal: 3,
          codec: 'ass',
          language: 'de-CH',
          title: 'German SDH',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 5,
          subtitleOrdinal: 4,
          codec: 'subrip',
          language: 'fra',
          title: 'French',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 6,
          subtitleOrdinal: 5,
          codec: 'mov_text',
          language: 'ger',
          title: 'Deutsch',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 7,
          subtitleOrdinal: 6,
          codec: 'subrip',
          title: 'Unlabeled',
        ),
      ];

      final result = selectManualTextTracks(tracks);

      expect(result.map((t) => t.streamIndex).toList(), [4, 6, 2, 5, 7]);
    });

    test('无德语轨时仍返回其它语言文本轨', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'subrip',
          language: 'eng',
          title: 'English',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'ass',
          language: 'ja',
          title: 'Japanese',
        ),
      ];

      final result = selectManualTextTracks(tracks);

      expect(result.map((t) => t.streamIndex).toList(), [2, 3]);
    });

    test('只有图片或强制字幕时返回空列表', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'hdmv_pgs_subtitle',
          language: 'ger',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'dvd_subtitle',
          language: 'eng',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 4,
          subtitleOrdinal: 2,
          codec: 'subrip',
          language: 'ger',
          isForced: true,
        ),
      ];

      expect(selectManualTextTracks(tracks), isEmpty);
    });
  });

  group('extractTrackSrt', () {
    test('拒绝图片字幕轨，不进入转换', () async {
      const extractor = EmbeddedSubtitleExtractor();
      const imageTrack = EmbeddedSubtitleTrack(
        streamIndex: 2,
        subtitleOrdinal: 0,
        codec: 'hdmv_pgs_subtitle',
        language: 'eng',
      );

      await expectLater(
        extractor.extractTrackSrt('/tmp/test.mkv', imageTrack),
        throwsA(
          isA<EmbeddedSubtitleException>().having(
            (e) => e.kind,
            'kind',
            'no-text-track',
          ),
        ),
      );
    });
  });

  group('selectPreferredTextTrack', () {
    test('多轨中德语轨被选中（即使不是第一条）', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'subrip',
          language: 'eng',
          title: 'English',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'ass',
          language: 'ger',
          title: 'German',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 4,
          subtitleOrdinal: 2,
          codec: 'subrip',
          language: 'fra',
        ),
      ];

      final selected = selectPreferredTextTrack(tracks);

      expect(selected?.streamIndex, 3);
      expect(selected?.title, 'German');
    });

    test('无德语轨时退化为第一条文本轨', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'subrip',
          language: 'eng',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'ass',
          language: 'fra',
        ),
      ];

      expect(selectPreferredTextTrack(tracks)?.streamIndex, 2);
    });

    test('图片字幕轨（pgs）被跳过', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'hdmv_pgs_subtitle',
          language: 'ger',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'subrip',
          language: 'eng',
        ),
      ];

      // 德语 PGS 是图片轨，不能因为语言标记而抢占文本轨。
      expect(selectPreferredTextTrack(tracks)?.streamIndex, 3);
    });

    test('语言标记大小写与地区变体均识别为德语', () {
      for (final language in const [
        'DE',
        'Ger',
        'DEU',
        'de-DE',
        'de-AT',
        'de-CH',
        'DE_at',
        'de_CH',
      ]) {
        final tracks = [
          const EmbeddedSubtitleTrack(
            streamIndex: 2,
            subtitleOrdinal: 0,
            codec: 'subrip',
            language: 'eng',
          ),
          EmbeddedSubtitleTrack(
            streamIndex: 3,
            subtitleOrdinal: 1,
            codec: 'subrip',
            language: language,
          ),
        ];

        expect(
          selectPreferredTextTrack(tracks)?.streamIndex,
          3,
          reason: language,
        );
      }
    });

    test('强制字幕轨被跳过，即使标记为德语', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'subrip',
          language: 'ger',
          isForced: true,
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'subrip',
          language: 'de-AT',
        ),
      ];

      expect(selectPreferredTextTrack(tracks)?.streamIndex, 3);
    });

    test('只有强制文本轨时返回 null', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'subrip',
          language: 'deu',
          isForced: true,
        ),
      ];

      expect(selectPreferredTextTrack(tracks), isNull);
    });

    test('无文本轨返回 null', () {
      const tracks = [
        EmbeddedSubtitleTrack(
          streamIndex: 2,
          subtitleOrdinal: 0,
          codec: 'hdmv_pgs_subtitle',
          language: 'ger',
        ),
        EmbeddedSubtitleTrack(
          streamIndex: 3,
          subtitleOrdinal: 1,
          codec: 'dvd_subtitle',
          language: 'eng',
        ),
      ];

      expect(selectPreferredTextTrack(tracks), isNull);
    });

    test('空轨列表返回 null', () {
      expect(selectPreferredTextTrack(const []), isNull);
    });
  });
}
