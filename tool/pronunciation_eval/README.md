# 真实录音发音评估 harness

`matcher_eval_test.dart` 是 `SpeechTranscriptMatcher` 的批量评估入口，由网关脚本
`scripts/eval_real_pronunciation.py`（`/opt/data/workspace/echoloop-gateway`）调用，
用 App 复述评估真实留样录音（`data/review-debug/*.m4a`）跑一遍评分链路。

- 输入：环境变量 `PRONUNCIATION_EVAL_INPUT` 指向 JSON 数组
  `[{id, reference, transcript, retellMode}]`
- 输出：环境变量 `PRONUNCIATION_EVAL_OUTPUT` 指向 JSON 文件
  `[{id, score, matchedTokenCount, totalTargetTokenCount, status, missedWords}]`
- 两个环境变量未设置时测试直接通过（普通 `flutter test` 不受影响）

手动运行：

```bash
cd /opt/data/repos/echoloop-fork
PRONUNCIATION_EVAL_INPUT=/tmp/in.json PRONUNCIATION_EVAL_OUTPUT=/tmp/out.json \
  flutter test --no-pub tool/pronunciation_eval/matcher_eval_test.dart
```
