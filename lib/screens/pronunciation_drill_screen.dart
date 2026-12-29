import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/speech/speech_recording_controller.dart';
import '../utils/german_pronunciation_drills.dart';
import '../widgets/common/recording_button.dart';
import '../widgets/tts/speak_button.dart';

/// 发音专项训练：听最小对立词并选出词，接录音跟读评分。
class PronunciationDrillScreen extends ConsumerStatefulWidget {
  const PronunciationDrillScreen({super.key});

  @override
  ConsumerState<PronunciationDrillScreen> createState() =>
      _PronunciationDrillScreenState();
}

class _PronunciationDrillScreenState
    extends ConsumerState<PronunciationDrillScreen> {
  late List<PronunciationDrillItem> _session;
  int _index = 0;
  int? _selected;
  int _correct = 0;
  bool _showResult = false;

  PronunciationDrillItem get _item => _session[_index];

  String get _promptId => 'pron-drill-$_index';

  SpeechRecordingController? _recordingController;

  @override
  void initState() {
    super.initState();
    _session = buildPronunciationDrillSession();
  }

  void _choose(int side) {
    if (_selected != null) return;
    setState(() {
      _selected = side;
      if (side == _item.correctSide) _correct++;
    });
  }

  @override
  void dispose() {
    _recordingController?.cancelActiveRecording();
    super.dispose();
  }

  void _next() {
    if (_selected == null) return;
    ref.read(speechRecordingControllerProvider.notifier).clearRecording();
    if (_index == _session.length - 1) {
      setState(() => _showResult = true);
    } else {
      setState(() {
        _index++;
        _selected = null;
      });
    }
  }

  void _restart() {
    ref.read(speechRecordingControllerProvider.notifier).clearRecording();
    setState(() {
      _session = buildPronunciationDrillSession();
      _index = 0;
      _selected = null;
      _correct = 0;
      _showResult = false;
    });
  }

  Future<void> _toggleRecording() async {
    final controller = ref.read(speechRecordingControllerProvider.notifier);
    final state = ref.read(speechRecordingControllerProvider);
    if (state.isRecordingPrompt(_promptId)) {
      await controller.stopAndEvaluate(referenceText: _item.correctWord);
    } else {
      await controller.startRecording(
        promptId: _promptId,
        referenceText: _item.correctWord,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    _recordingController = ref.read(speechRecordingControllerProvider.notifier);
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
                  l10n.pronunciationDrillScore(_correct, _session.length),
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
    final recordingState = ref.watch(speechRecordingControllerProvider);
    final isRecording = recordingState.isRecordingPrompt(_promptId);
    final isProcessing =
        recordingState.promptId == _promptId &&
        recordingState.phase == SpeechRecordingPhase.processing;
    final attempt = recordingState.currentAttempt?.promptId == _promptId
        ? recordingState.currentAttempt
        : null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pronunciationDrillTitle)),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: (_index + 1) / _session.length),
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
                  Row(
                    children: [
                      RecordingButton(
                        mode: isProcessing
                            ? RecordingButtonMode.disabled
                            : isRecording
                            ? RecordingButtonMode.recording
                            : RecordingButtonMode.idle,
                        onTap: isProcessing ? () {} : _toggleRecording,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isProcessing
                              ? l10n.pronunciationDrillProcessing
                              : isRecording
                              ? l10n.pronunciationDrillRecordStop
                              : l10n.pronunciationDrillRecord,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                  if (attempt != null && !isRecording)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        attempt.errorMessage != null
                            ? l10n.pronunciationDrillRecordFailed
                            : l10n.pronunciationDrillRecordScore(
                                ((attempt.score ?? 0) * 100).round(),
                                attempt.finalTranscript ?? '',
                              ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: attempt.errorMessage != null
                              ? theme.colorScheme.error
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: selected == null ? null : _next,
                    child: Text(
                      _index == _session.length - 1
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
