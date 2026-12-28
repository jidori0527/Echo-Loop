import 'package:echo_loop/models/german_region.dart';
import 'package:echo_loop/services/speech_practice_matcher.dart';
import 'package:echo_loop/utils/dictation_comparison.dart';
import 'package:echo_loop/utils/german_region_variants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('德语地区变体归一', () {
    test('奥地利词 → 标准德语', () {
      expect(
        normalizeGermanRegionToken('semmel', GermanRegion.austria),
        'brötchen',
      );
      expect(
        normalizeGermanRegionToken('jänner', GermanRegion.austria),
        'januar',
      );
      expect(
        normalizeGermanRegionToken('semmel', GermanRegion.germany),
        'semmel',
      );
    });

    test('瑞士词与 ss 拼写 → 标准德语', () {
      expect(
        normalizeGermanRegionToken('velo', GermanRegion.switzerland),
        'fahrrad',
      );
      expect(
        normalizeGermanRegionToken('strasse', GermanRegion.switzerland),
        'straße',
      );
      expect(
        normalizeGermanRegionToken('velo', GermanRegion.germany),
        'velo',
      );
    });

    test('转写请求语言按地区变体编码', () {
      expect(germanApiLanguageForRegion('de', GermanRegion.germany), 'de');
      expect(germanApiLanguageForRegion('de', GermanRegion.austria), 'de-AT');
      expect(
        germanApiLanguageForRegion('de', GermanRegion.switzerland),
        'de-CH',
      );
      expect(germanApiLanguageForRegion('en', GermanRegion.austria), 'en');
      expect(germanApiLanguageForRegion('auto', GermanRegion.austria), 'auto');
    });

    test('跟读评分按地区容错（奥地利 Semmel / 瑞士 Velo）', () {
      final at = SpeechTranscriptMatcher(
        region: GermanRegion.austria,
      ).evaluate(
        referenceText: 'Ich kaufe eine Semmel.',
        transcript: 'ich kaufe eine Brötchen',
      );
      expect(at.score, 1.0);

      final ch = SpeechTranscriptMatcher(
        region: GermanRegion.switzerland,
      ).evaluate(
        referenceText: 'Mein Velo ist neu.',
        transcript: 'mein Fahrrad ist neu',
      );
      expect(ch.score, 1.0);

      final de = SpeechTranscriptMatcher(
        region: GermanRegion.germany,
      ).evaluate(
        referenceText: 'Mein Velo ist neu.',
        transcript: 'mein Fahrrad ist neu',
      );
      expect(de.score, lessThan(1.0));
    });

    test('听写比对按地区容错', () {
      final result = compareDictation(
        'Ich kaufe eine Semmel.',
        'Ich kaufe eine Brötchen',
        region: GermanRegion.austria,
      );
      expect(result.allCorrect, isTrue);
    });
  });
}
