import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/dictation/widgets/german_keyboard.dart';
import '../l10n/app_localizations.dart';
import '../providers/german_region_provider.dart';
import '../services/wrong_words_store.dart';
import '../utils/dictation_comparison.dart';

/// 错词复习：按到期顺序逐词补全原句 / 纠正拼写；
/// 答对把间隔拉长到 1→3→7→14→30 天，答错退回 1 天并清零连对。
class WrongWordReviewScreen extends ConsumerStatefulWidget {
  const WrongWordReviewScreen({super.key, this.store, this.now});

  /// 测试注入；默认用全局错词本。
  final WrongWordStore? store;

  /// 测试注入的「当前时间」；默认系统时间。
  final DateTime? now;

  @override
  ConsumerState<WrongWordReviewScreen> createState() =>
      _WrongWordReviewScreenState();
}

class _WrongWordReviewScreenState extends ConsumerState<WrongWordReviewScreen> {
  late final WrongWordStore _store;
  late final List<WrongWordEntry> _queue;
  final TextEditingController _controller = TextEditingController();

  int _index = 0;
  int _correct = 0;
  bool _answered = false;
  bool? _lastCorrect;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? WrongWordStore.instance;
    _queue = _store.dueEntries(now: widget.now);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_answered) {
      setState(() {
        _index++;
        _answered = false;
        _lastCorrect = null;
        _controller.clear();
      });
      return;
    }
    final input = _controller.text.trim();
    if (input.isEmpty) return;
    final entry = _queue[_index];
    final ok = compareDictation(
      entry.word,
      input,
      region: ref.read(germanRegionProvider),
      mode: DictationCheckMode.standard,
    ).allCorrect;
    setState(() {
      _answered = true;
      _lastCorrect = ok;
      if (ok) _correct++;
    });
    unawaited(_store.recordReview(entry.word, correct: ok, now: widget.now));
  }

  String? _blankOut(String sentence, String word) {
    final pattern = RegExp(RegExp.escape(word), caseSensitive: false);
    if (!pattern.hasMatch(sentence)) return null;
    return sentence.replaceFirst(pattern, '____');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.wrongWordsReviewTitle)),
      body: _queue.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.wrongWordsReviewEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          : _index >= _queue.length
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.wrongWordsReviewDone(_correct, _queue.length),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(l10n.confirm),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${_index + 1} / ${_queue.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPrompt(l10n, theme, _queue[_index]),
                        const SizedBox(height: 16),
                        GermanInputScope(
                          child: TextField(
                            controller: _controller,
                            enabled: !_answered,
                            keyboardType: germanKeyboardConfig.keyboardType,
                            autocorrect: false,
                            enableSuggestions:
                                germanKeyboardConfig.enableSuggestions,
                            hintLocales: kGermanHintLocales,
                            smartQuotesType: SmartQuotesType.disabled,
                            smartDashesType: SmartDashesType.disabled,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: l10n.wrongWordsReviewInputHint,
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                        if (_answered) ...[
                          const SizedBox(height: 12),
                          Text(
                            _lastCorrect == true
                                ? l10n.wrongWordsReviewCorrect
                                : l10n.wrongWordsReviewWrong(
                                    _queue[_index].word,
                                  ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _lastCorrect == true
                                  ? const Color(0xFF1B7F3B)
                                  : const Color(0xFFB3261E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _submit,
                            child: Text(
                              _answered
                                  ? l10n.wrongWordsReviewNext
                                  : l10n.wrongWordsReviewCheck,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPrompt(
    AppLocalizations l10n,
    ThemeData theme,
    WrongWordEntry entry,
  ) {
    final sentence = entry.sourceSentence;
    if (sentence != null) {
      final blanked = _blankOut(sentence, entry.word);
      if (blanked != null) {
        return Text(blanked, style: theme.textTheme.titleMedium);
      }
    }
    final wrong = entry.wrongText;
    if (wrong != null && wrong.trim().isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.wrongWordsWrote(wrong), style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            l10n.wrongWordsReviewNoContext,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }
    final word = entry.word;
    final hint = word.isEmpty
        ? word
        : '${word.substring(0, 1)}${'·' * (word.length - 1)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.wrongWordsReviewNoContext,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(hint, style: theme.textTheme.headlineSmall),
      ],
    );
  }
}
