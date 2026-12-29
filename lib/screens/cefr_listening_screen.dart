import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/cefr_listening_test.dart';
import '../utils/german_difficulty_analyzer.dart';
import '../widgets/tts/speak_button.dart';

/// CEFR 听力测评：12 题听力理解，TTS 播放题干，逐题作答后估算等级（自评）。
class CefrListeningScreen extends StatefulWidget {
  const CefrListeningScreen({super.key});

  @override
  State<CefrListeningScreen> createState() => _CefrListeningScreenState();
}

class _CefrListeningScreenState extends State<CefrListeningScreen> {
  final Map<int, int> _answers = {};
  late List<CefrListeningQuestionView> _session;
  int _index = 0;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _session = buildCefrListeningSession();
  }

  void _next() {
    final l10n = AppLocalizations.of(context)!;
    if (!_answers.containsKey(_session[_index].questionIndex)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cefrListeningNoAnswer)));
      return;
    }
    if (_index == cefrListeningQuestions.length - 1) {
      setState(() => _showResult = true);
    } else {
      setState(() => _index++);
    }
  }

  void _restart() {
    setState(() {
      _answers.clear();
      _session = buildCefrListeningSession();
      _index = 0;
      _showResult = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (_showResult) {
      return _buildResult(context, l10n, theme);
    }
    final view = _session[_index];
    final q = view.question;
    final selected = _answers[view.questionIndex];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cefrListeningTitle)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_index + 1) / cefrListeningQuestions.length,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    l10n.cefrListeningIntro,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.cefrListeningQuestion(
                            _index + 1,
                            cefrListeningQuestions.length,
                          ),
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      SpeakButton(
                        text: q.passage,
                        speakKey:
                            'cefr-${q.level.code}-${view.questionIndex}-$_index',
                        tooltip: l10n.cefrListeningPlay,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.cefrListeningPlay,
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(q.question, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (var i = 0; i < q.options.length; i++)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: Icon(
                          selected == view.originalOptionIndex(i)
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: selected == view.originalOptionIndex(i)
                              ? theme.colorScheme.primary
                              : null,
                        ),
                        selected: selected == view.originalOptionIndex(i),
                        title: Text(q.options[view.originalOptionIndex(i)]),
                        onTap: () => setState(
                          () => _answers[view.questionIndex] = view
                              .originalOptionIndex(i),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index == cefrListeningQuestions.length - 1
                          ? l10n.cefrListeningFinish
                          : l10n.cefrListeningNext,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final outcome = scoreCefrListening(_answers);
    final levelText = outcome.passedLevel?.code ?? l10n.cefrListeningBelowA1;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cefrListeningTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cefrListeningResult(
                      outcome.correctCount,
                      outcome.total,
                    ),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.cefrListeningLevelLabel(levelText),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final level in GermanCefrLevel.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(level.code, style: theme.textTheme.labelLarge),
                  ),
                  Expanded(
                    child: Text(
                      '${outcome.correctByLevel[level] ?? 0} / 2',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Icon(
                    outcome.passedLevel != null &&
                            level.index <= outcome.passedLevel!.index
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: outcome.passedLevel != null &&
                            level.index <= outcome.passedLevel!.index
                        ? const Color(0xFF2E9B51)
                        : theme.colorScheme.outline,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: _restart,
            child: Text(l10n.cefrListeningRetry),
          ),
        ],
      ),
    );
  }
}
