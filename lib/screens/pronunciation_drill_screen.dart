import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/german_pronunciation_drills.dart';
import '../widgets/tts/speak_button.dart';

/// 发音专项训练：先听最小对立词并选出听到的词，可跟读；不录音评分。
class PronunciationDrillScreen extends StatefulWidget {
  const PronunciationDrillScreen({super.key});

  @override
  State<PronunciationDrillScreen> createState() =>
      _PronunciationDrillScreenState();
}

class _PronunciationDrillScreenState extends State<PronunciationDrillScreen> {
  int _index = 0;
  int? _selected;
  int _correct = 0;
  bool _showResult = false;

  PronunciationDrillItem get _item => pronunciationDrillItems[_index];

  void _choose(int side) {
    if (_selected != null) return;
    setState(() {
      _selected = side;
      if (side == _item.correctSide) _correct++;
    });
  }

  void _next() {
    if (_selected == null) return;
    if (_index == pronunciationDrillItems.length - 1) {
      setState(() => _showResult = true);
    } else {
      setState(() {
        _index++;
        _selected = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selected = null;
      _correct = 0;
      _showResult = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (_showResult) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.pronunciationDrillTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.pronunciationDrillScore(
                    _correct,
                    pronunciationDrillItems.length,
                  ),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: _restart,
                  child: Text(l10n.pronunciationDrillRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final item = _item;
    final selected = _selected;
    final options = [item.first, item.second];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pronunciationDrillTitle)),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_index + 1) / pronunciationDrillItems.length,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    l10n.pronunciationDrillIntro,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.category,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SpeakButton(
                        text: item.correctWord,
                        speakKey: 'pron-drill-$_index',
                        tooltip: l10n.pronunciationDrillPlay,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.pronunciationDrillPlay,
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  for (var side = 0; side < 2; side++)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        selected: selected == side,
                        leading: Icon(
                          selected == null
                              ? Icons.radio_button_unchecked
                              : side == selected
                              ? (side == item.correctSide
                                    ? Icons.check_circle
                                    : Icons.cancel)
                              : (side == item.correctSide
                                    ? Icons.check_circle_outline
                                    : Icons.radio_button_unchecked),
                          color: selected == null
                              ? null
                              : side == item.correctSide
                              ? const Color(0xFF2E9B51)
                              : side == selected
                              ? theme.colorScheme.error
                              : null,
                        ),
                        title: Text(options[side]),
                        onTap: () => _choose(side),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: selected == null ? null : _next,
                    child: Text(
                      _index == pronunciationDrillItems.length - 1
                          ? l10n.pronunciationDrillFinish
                          : l10n.pronunciationDrillNext,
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
}
