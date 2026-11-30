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
}
