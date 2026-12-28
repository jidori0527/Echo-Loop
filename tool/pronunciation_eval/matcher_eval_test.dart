/// 真实录音发音评估 harness（由网关 scripts/eval_real_pronunciation.py 调用）。
///
/// 从环境变量 `PRONUNCIATION_EVAL_INPUT` 读取 JSON 用例数组
/// （`[{id, reference, transcript, retellMode}]`），逐条调用
/// `SpeechTranscriptMatcher.evaluate`，把结果写到 `PRONUNCIATION_EVAL_OUTPUT`
/// 指定的 JSON 文件。两个环境变量都没设置时本测试不做事（全量测试照常通过）。
library;

import 'dart:convert';
import 'dart:io';

import 'package:echo_loop/services/speech_practice_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('real recording pronunciation eval', () {
    final inputPath = Platform.environment['PRONUNCIATION_EVAL_INPUT'];
    final outputPath = Platform.environment['PRONUNCIATION_EVAL_OUTPUT'];
    if (inputPath == null ||
        inputPath.isEmpty ||
        outputPath == null ||
        outputPath.isEmpty) {
      // ignore: avoid_print
      print('PRONUNCIATION_EVAL_INPUT 未设置，跳过真实录音评估');
      return;
    }

    final raw = jsonDecode(File(inputPath).readAsStringSync()) as List<dynamic>;
    expect(raw, isNotEmpty, reason: '评估输入为空');

    final matcher = SpeechTranscriptMatcher(german: true);
    final lettersOnly = RegExp(r'[^\p{Script=Latin}]', unicode: true);
    final results = <Map<String, dynamic>>[];
    for (final item in raw) {
      final entry = item as Map<String, dynamic>;
      final result = matcher.evaluate(
        referenceText: entry['reference'] as String,
        transcript: entry['transcript'] as String,
        retellMode: entry['retellMode'] == true,
      );
      final missedWords = result.referenceSegments
          .where((segment) => !segment.isMatched)
          .map((segment) => segment.text.replaceAll(lettersOnly, ''))
          .where((text) => text.isNotEmpty)
          .toList();
      results.add({
        'id': entry['id'],
        'score': result.score,
        'matchedTokenCount': result.matchedTokenCount,
        'totalTargetTokenCount': result.totalTargetTokenCount,
        'status': result.status.name,
        'missedWords': missedWords,
      });
    }

    File(outputPath).writeAsStringSync(jsonEncode(results));
    expect(results, hasLength(raw.length));
  });
}
