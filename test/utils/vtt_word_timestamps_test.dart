import 'package:echo_loop/utils/vtt_word_timestamps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseVttWordTimestamps', () {
    test('行内时间标记给词分配真实起止时间', () {
      const vtt = 'WEBVTT\n\n'
          '00:00:00.000 --> 00:00:03.000\n'
          'hello <00:00:01.000>world <00:00:01.500>again\n';
      final words = parseVttWordTimestamps(vtt);
      expect(words, isNotNull);
      expect(words!.map((w) => w.word).toList(), ['hello', 'world', 'again']);
      expect(words[0].startTime.inMilliseconds, 0);
      expect(words[0].endTime.inMilliseconds, 1000);
      expect(words[1].startTime.inMilliseconds, 1000);
      expect(words[1].endTime.inMilliseconds, 1500);
      expect(words[2].startTime.inMilliseconds, 1500);
      expect(words[2].endTime.inMilliseconds, 3000);
    });

    test('标记在句首：首词起点取标记时间，保留德语变音与 <c> 标签剥离', () {
      const vtt = 'WEBVTT\n\n'
          '00:00:00.000 --> 00:00:02.000\n'
          '<00:00:00.500><c>Über</c> <00:00:01.000><c>heiße</c> '
          '<00:00:01.500><c>Straße</c>\n';
      final words = parseVttWordTimestamps(vtt)!;
      expect(words.map((w) => w.word).toList(), ['Über', 'heiße', 'Straße']);
      expect(words[0].startTime.inMilliseconds, 500);
      expect(words[0].endTime.inMilliseconds, 1000);
      expect(words[1].startTime.inMilliseconds, 1000);
      expect(words[1].endTime.inMilliseconds, 1500);
      expect(words[2].startTime.inMilliseconds, 1500);
      expect(words[2].endTime.inMilliseconds, 2000);
    });

    test('多 cue、CRLF 与 mm:ss.mmm 短格式；无标记的 cue 在句内均分', () {
      const vtt = 'WEBVTT\r\n\r\n'
          '00:01.000 --> 00:02.000\r\n'
          'foo\r\n\r\n'
          '00:05.000 --> 00:06.000\r\n'
          'bar <00:05.300>baz\r\n';
      final words = parseVttWordTimestamps(vtt)!;
      expect(words.map((w) => w.word).toList(), ['foo', 'bar', 'baz']);
      expect(words[0].startTime.inMilliseconds, 1000);
      expect(words[0].endTime.inMilliseconds, 2000);
      expect(words[1].startTime.inMilliseconds, 5000);
      expect(words[1].endTime.inMilliseconds, 5300);
      expect(words[2].startTime.inMilliseconds, 5300);
      expect(words[2].endTime.inMilliseconds, 6000);
    });

    test('无行内时间戳的普通 VTT 返回 null（回退近似时间戳）', () {
      const vtt = 'WEBVTT\n\n'
          '00:00:00.000 --> 00:00:02.000\n'
          'Guten Tag!\n';
      expect(parseVttWordTimestamps(vtt), isNull);
    });

    test('行内标记晚于 cue 终点时夹紧到 cue 终点', () {
      const vtt = 'WEBVTT\n\n'
          '00:00:00.000 --> 00:00:01.000\n'
          'eins <00:00:02.000>zwei\n';
      final words = parseVttWordTimestamps(vtt)!;
      expect(words[0].endTime.inMilliseconds, 1000);
      expect(words[1].startTime.inMilliseconds, 1000);
      expect(words[1].endTime.inMilliseconds, 1000);
    });
  });
}
