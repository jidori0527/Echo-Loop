import 'package:flutter/material.dart';

import '../../features/dictation/widgets/german_keyboard.dart';
import '../../models/german_region.dart';
import '../../services/wrong_words_store.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/dictation_comparison.dart';

/// 单句听写训练底部弹层：播放当前句原声 → 输入听到的德语句子 → 词级比对纠错。
class DictationPracticeSheet extends StatefulWidget {
  const DictationPracticeSheet({
    super.key,
    required this.expectedText,
    required this.onPlay,
    this.region = GermanRegion.germany,
  });

  /// 原文（作为听写标准答案）
  final String expectedText;

  /// 地区变体归一（奥地利/瑞士词映射到标准德语）
  final GermanRegion region;

  /// 播放当前句原声（复用宿主页面的区间播放器）
  final Future<void> Function() onPlay;

  @override
  State<DictationPracticeSheet> createState() => _DictationPracticeSheetState();
}

class _DictationPracticeSheetState extends State<DictationPracticeSheet> {
  final TextEditingController _controller = TextEditingController();
  DictationResult? _result;
  DictationCheckMode _mode = DictationCheckMode.standard;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    final l10n = AppLocalizations.of(context)!;
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.dictationPracticeBlank)));
      return;
    }
    final result = compareDictation(
      widget.expectedText,
      _controller.text,
      region: widget.region,
      mode: _mode,
    );
    setState(() => _result = result);
    final wrong = result.words
        .where((w) => w.status != DictationWordStatus.correct)
        .map((w) => w.expected);
    WrongWordStore.instance.recordErrors(
      wrong,
      source: 'dictation',
      wrongTexts: {
        for (final pair in result.wrongPairs) pair.expected: pair.typed,
      },
      sourceSentence: widget.expectedText,
    );
  }

  void _reset() {
    setState(() {
      _controller.clear();
      _result = null;
    });
  }

  Future<void> _play() async {
    await widget.onPlay();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final result = _result;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.dictationPracticeTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.dictationPracticePrompt,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.dictationModeLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final mode in DictationCheckMode.values)
                    ChoiceChip(
                      label: Text(switch (mode) {
                        DictationCheckMode.lenient => l10n.dictationModeLenient,
                        DictationCheckMode.standard =>
                          l10n.dictationModeStandard,
                        DictationCheckMode.exam => l10n.dictationModeExam,
                      }),
                      selected: _mode == mode,
                      onSelected: (selected) {
                        // 切换判定模式后旧成绩不再有效，必须重新判定。
                        if (selected) {
                          setState(() {
                            _mode = mode;
                            _result = null;
                          });
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _play,
                icon: const Icon(Icons.volume_up_outlined),
                label: Text(l10n.dictationPracticePlay),
              ),
              const SizedBox(height: 12),
              GermanInputScope(
                child: TextField(
                  controller: _controller,
                  minLines: 2,
                  maxLines: 4,
                  keyboardType: germanKeyboardConfig.keyboardType,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: germanKeyboardConfig.enableSuggestions,
                  hintLocales: kGermanHintLocales,
                  smartQuotesType: SmartQuotesType.disabled,
                  smartDashesType: SmartDashesType.disabled,
                  decoration: InputDecoration(
                    hintText: l10n.dictationPracticeInputHint,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    // 答案被修改过，旧的判定结果立即作废（否则「先答对再改错」
                    // 仍显示全对），检查按钮重新出现。
                    if (_result != null) {
                      setState(() => _result = null);
                    } else {
                      setState(() {});
                    }
                  },
                  onSubmitted: (value) {
                    if (_result == null && value.trim().isNotEmpty) _check();
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (result == null)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _controller.text.trim().isEmpty ? null : _check,
                    child: Text(l10n.dictationPracticeCheck),
                  ),
                )
              else ...[
                Text(
                  l10n.dictationPracticeScore(
                    result.correctCount,
                    result.expectedCount,
                    result.accuracyPercent,
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _MarkedSentence(result: result),
                if (result.allCorrect)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.dictationPracticeAllCorrect,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF2E9B51),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (result.wrongPairs.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.dictationPracticeWrongTitle,
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  for (final pair in result.wrongPairs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${pair.expected}  ←  ${pair.typed.isEmpty ? '∅' : pair.typed}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
                if (result.extraWords.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.dictationPracticeExtraHint(
                      result.extraWords.join(' / '),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ],
                if (result.umlautWords.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.dictationPracticeUmlautHint(
                      result.umlautWords.join(' / '),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          _reset();
                          await _play();
                        },
                        child: Text(l10n.dictationPracticeRetry),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _play,
                        child: Text(l10n.dictationPracticePlay),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkedSentence extends StatelessWidget {
  const _MarkedSentence({required this.result});

  final DictationResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = <InlineSpan>[];
    for (final mark in result.words) {
      final color = switch (mark.status) {
        DictationWordStatus.correct => const Color(0xFF2E9B51),
        DictationWordStatus.wrong => theme.colorScheme.error,
        DictationWordStatus.missing => theme.colorScheme.error,
        DictationWordStatus.extra => theme.colorScheme.tertiary,
      };
      children.add(
        TextSpan(
          text: '${mark.expected} ',
          style: TextStyle(
            color: color,
            fontWeight: mark.status == DictationWordStatus.correct
                ? FontWeight.w500
                : FontWeight.w700,
            decoration: mark.status == DictationWordStatus.missing
                ? TextDecoration.underline
                : null,
          ),
        ),
      );
    }
    return Text.rich(
      TextSpan(children: children),
      style: theme.textTheme.bodyMedium,
    );
  }
}
