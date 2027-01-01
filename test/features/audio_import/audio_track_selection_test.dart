import 'package:echo_loop/features/audio_import/audio_transcode_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('多音轨视频选轨：德语优先', () {
    AudioTrackInfo track(int index, String? language) => AudioTrackInfo(
      streamIndex: index,
      ordinal: index,
      language: language,
    );

    test('eng 在前 ger 在后 → 选 ger 轨', () {
      final picked = selectPreferredAudioTrack([
        track(1, 'eng'),
        track(2, 'ger'),
      ]);
      expect(picked, isNotNull);
      expect(picked!.streamIndex, 2);
    });

    test('标记为 de/deu/de-DE 都识别为德语', () {
      for (final tag in ['de', 'deu', 'ger', 'de-DE', 'DE_at']) {
        final picked = selectPreferredAudioTrack([
          track(1, 'eng'),
          track(2, tag),
        ]);
        expect(picked!.streamIndex, 2, reason: 'tag=$tag');
      }
    });

    test('没有德语音轨 → 取第一条音轨', () {
      final picked = selectPreferredAudioTrack([
        track(3, 'eng'),
        track(5, 'fra'),
      ]);
      expect(picked!.streamIndex, 3);
    });

    test('未标语言/空标签不视为德语，仍回退第一条', () {
      final picked = selectPreferredAudioTrack([
        track(1, null),
        track(2, '   '),
      ]);
      expect(picked!.streamIndex, 1);
    });

    test('没有任何音轨 → null', () {
      expect(selectPreferredAudioTrack(const []), isNull);
    });
  });
}
