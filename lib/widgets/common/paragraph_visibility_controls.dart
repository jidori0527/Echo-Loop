/// 段落内容可见性菜单
///
/// 目前用于段落复述页面的文本可见性切换。
library;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/retell_settings.dart';

/// 段落内容可见性菜单
class ParagraphVisibilityControls extends StatelessWidget {
  final RetellDisplayMode selectedMode;
  final ValueChanged<RetellDisplayMode> onChanged;

  /// 看译文模式：三档为「隐藏 / 译文 / 原文」。
  ///
  /// 译文复用 [RetellDisplayMode.keywordsOnly]（提示档）：复述阶段系统自动切到
  /// 提示档时，看英文显示可见词，看译文显示译文。
  final bool isTranslationPrompt;

  /// 看英文时是否提供「仅可见词」档；可见词生成关闭时没有可见词，只保留
  /// 「全部隐藏 / 全部显示」两档。看译文时忽略。
  final bool showKeywordsOption;

  /// 看英文时在分段控件右侧补一个「译文」入口：点了切到看译文模式
  /// （登录校验由调用方负责）。
  ///
  /// 复习轮次的槽位默认是看英文，没有这个入口时，用户只能翻设置面板
  /// 改「复述模式」才能看到译文。传 null 表示不提供该入口。
  final VoidCallback? onTranslationSelected;

  const ParagraphVisibilityControls({
    super.key,
    required this.selectedMode,
    required this.onChanged,
    this.isTranslationPrompt = false,
    this.showKeywordsOption = true,
    this.onTranslationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 只有两档（看英文无可见词）或看译文时用短文案「隐藏 / 显示」，
    // 「全部」仅在与「仅可见词」并列时才有区分意义。
    final isTwoOptions = !isTranslationPrompt && !showKeywordsOption;
    final useShortLabels = isTranslationPrompt || isTwoOptions;
    final hideSegment = ButtonSegment(
      value: RetellDisplayMode.hideAll,
      label: _ParagraphVisibilitySegmentLabel(
        text: useShortLabels
            ? l10n.retellDisplayHide
            : l10n.retellDisplayHideAll,
      ),
    );
    final segmented = SegmentedButton<RetellDisplayMode>(
      showSelectedIcon: false,
      // 短文案仅两个字，默认内边距下按钮偏窄不好点，加宽横向内边距。
      style: useShortLabels
          ? SegmentedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24),
            )
          : null,
      segments: isTranslationPrompt
          ? [
              hideSegment,
              ButtonSegment(
                value: RetellDisplayMode.keywordsOnly,
                label: _ParagraphVisibilitySegmentLabel(
                  text: l10n.retellDisplayTranslation,
                ),
              ),
              ButtonSegment(
                value: RetellDisplayMode.showAll,
                label: _ParagraphVisibilitySegmentLabel(
                  text: l10n.retellDisplayOriginal,
                ),
              ),
            ]
          : [
              hideSegment,
              if (showKeywordsOption)
                ButtonSegment(
                  value: RetellDisplayMode.keywordsOnly,
                  label: _ParagraphVisibilitySegmentLabel(
                    text: l10n.retellDisplayKeywordsOnly,
                  ),
                ),
              ButtonSegment(
                value: RetellDisplayMode.showAll,
                label: _ParagraphVisibilitySegmentLabel(
                  text: isTwoOptions
                      ? l10n.retellDisplayShow
                      : l10n.retellDisplayShowAll,
                ),
              ),
            ],
      selected: {selectedMode},
      onSelectionChanged: (selected) => onChanged(selected.first),
    );

    // 看英文时补一个独立的「译文」入口：分段控件保持原三档不回退宽度，
    // 也不会和「仅可见词」抢同一个枚举值。
    if (isTranslationPrompt || onTranslationSelected == null) return segmented;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: segmented),
        const SizedBox(width: 4),
        TextButton(
          onPressed: onTranslationSelected,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.retellDisplayTranslation,
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ],
    );
  }
}

class _ParagraphVisibilitySegmentLabel extends StatelessWidget {
  final String text;

  const _ParagraphVisibilitySegmentLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
    );
  }
}
