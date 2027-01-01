/// 收藏导出选项弹窗：选择格式并勾选要导出的句子 / 词汇
///
/// 数量为 0 的类别禁用且默认不勾选；两类都未勾选时不能确认。
/// 格式默认选中 PDF，确认后返回 [FavoritesExportRequest]（选项 + 格式）。
library;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/favorites_export/favorites_export_options.dart';

/// 打开导出选项弹窗，确认返回选项 + 格式，取消返回 null
Future<FavoritesExportRequest?> showFavoritesExportDialog(
  BuildContext context, {
  required int sentenceCount,
  required int wordCount,
}) {
  return showDialog<FavoritesExportRequest>(
    context: context,
    builder: (_) => _FavoritesExportDialog(
      sentenceCount: sentenceCount,
      wordCount: wordCount,
    ),
  );
}

class _FavoritesExportDialog extends StatefulWidget {
  final int sentenceCount;
  final int wordCount;

  const _FavoritesExportDialog({
    required this.sentenceCount,
    required this.wordCount,
  });

  @override
  State<_FavoritesExportDialog> createState() => _FavoritesExportDialogState();
}

class _FavoritesExportDialogState extends State<_FavoritesExportDialog> {
  late FavoritesExportOptions _options = FavoritesExportOptions(
    includeSentences: widget.sentenceCount > 0,
    includeWords: widget.wordCount > 0,
  );

  /// 默认 PDF，与旧行为保持一致
  FavoritesExportFormat _format = FavoritesExportFormat.pdf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.favoritesExportDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.favoritesExportFormatLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<FavoritesExportFormat>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: FavoritesExportFormat.pdf,
                label: Text(l10n.favoritesExportFormatPdf),
              ),
              ButtonSegment(
                value: FavoritesExportFormat.ankiTsv,
                label: Text(l10n.favoritesExportFormatAnki),
              ),
            ],
            selected: {_format},
            onSelectionChanged: (selection) =>
                setState(() => _format = selection.first),
          ),
          const SizedBox(height: 4),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              l10n.favoritesExportSentencesOption(widget.sentenceCount),
            ),
            value: _options.includeSentences,
            onChanged: widget.sentenceCount > 0
                ? (value) => setState(() {
                    _options = _options.copyWith(includeSentences: value);
                  })
                : null,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.favoritesExportWordsOption(widget.wordCount)),
            value: _options.includeWords,
            onChanged: widget.wordCount > 0
                ? (value) => setState(() {
                    _options = _options.copyWith(includeWords: value);
                  })
                : null,
          ),
          if (_format == FavoritesExportFormat.ankiTsv)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.favoritesExportAnkiAudioOption),
              subtitle: Text(l10n.favoritesExportAnkiAudioOptionHint),
              value: _options.includeSourceAudio,
              onChanged: (value) => setState(() {
                _options = _options.copyWith(includeSourceAudio: value);
              }),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _options.hasContent
              ? () => Navigator.pop(
                  context,
                  FavoritesExportRequest(options: _options, format: _format),
                )
              : null,
          child: Text(l10n.favoritesExportConfirm),
        ),
      ],
    );
  }
}
