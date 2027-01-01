import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/audio_item.dart';
import '../services/subtitle_parser.dart';
import '../theme/app_theme.dart';
import '../theme/list_item_text_styles.dart';
import '../utils/german_difficulty_analyzer.dart';
import '../widgets/audio_info_chip.dart';
import '../widgets/dictionary/dictionary_panel_host.dart';
import '../widgets/german_cefr_badge.dart';

/// 音频详情页：展示单个音频的完整描述、难度、标签、关键词汇与基础元信息。
///
/// 从学习计划页的进度卡片进入（嵌套子路由 `audio-detail`）。
class AudioDetailScreen extends StatelessWidget {
  /// 要展示的音频条目。
  final AudioItem audioItem;

  const AudioDetailScreen({super.key, required this.audioItem});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final description = audioItem.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.audioDetailTitle)),
      body: DictionaryPanelHost(
        handleBackButton: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.s,
            AppSpacing.m,
            AppSpacing.l,
          ),
          children: [
            // 宽窗口下限制行宽，避免简介过长难读。
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCard(context),
                    const SizedBox(height: AppSpacing.l),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.m,
                      ),
                      child: Text(
                        l10n.audioDetailDescription,
                        style: AppTextStyles.sectionHeader(context),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    _DetailCard(
                      child: Text(
                        hasDescription
                            ? description
                            : l10n.audioDetailNoDescription,
                        key: const Key('audio_detail_description'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          height: 1.6,
                          letterSpacing: 0,
                          color: hasDescription
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 名称、元信息、难度与标签；没有数据的行不占位。
  Widget _buildSummaryCard(BuildContext context) {
    final theme = Theme.of(context);
    final difficulty = GermanCefrLevel.fromCode(audioItem.difficulty);
    final metaChips = _buildMetaChips(AppLocalizations.of(context)!);
    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            audioItem.name,
            style: audioTitleStyle(theme)
                ?.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          if (metaChips.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.m,
              runSpacing: AppSpacing.xs,
              children: metaChips,
            ),
          ],
          if (difficulty != null) ...[
            const SizedBox(height: 12),
            GermanCefrBadge(level: difficulty),
          ],
        ],
      ),
    );
  }

  /// 时长 / 句数 / 词数标签，与学习计划页卡片的图标样式一致；没有数据时返回空列表。
  List<Widget> _buildMetaChips(AppLocalizations l10n) {
    return [
      if (audioItem.totalDuration > 0)
        AudioInfoChip(
          icon: Icons.timer_outlined,
          label: SubtitleParser.formatDuration(
            Duration(seconds: audioItem.totalDuration),
          ),
        ),
      if (audioItem.sentenceCount > 0)
        AudioInfoChip(
          icon: Icons.format_list_numbered,
          label: l10n.sentenceCountLabel(audioItem.sentenceCount),
        ),
      if (audioItem.wordCount > 0)
        AudioInfoChip(
          icon: Icons.text_fields,
          label: l10n.wordCountLabel(audioItem.wordCount),
        ),
    ];
  }
}

/// 占满可用宽度的内容卡片。
class _DetailCard extends StatelessWidget {
  final Widget child;

  const _DetailCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: child,
      ),
    );
  }
}
