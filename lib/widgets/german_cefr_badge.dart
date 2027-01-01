import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/german_difficulty_analyzer.dart';

/// 显示德语素材的 CEFR 难度等级徽章。
class GermanCefrBadge extends StatelessWidget {
  final GermanCefrLevel level;

  /// 紧凑尺寸用于和次要说明文字同行，避免角标比文字更抢眼。
  final bool isCompact;

  const GermanCefrBadge({
    super.key,
    required this.level,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = level.code;
    final colors = _colorsForLevel(level, theme.brightness);
    return Semantics(
      label: AppLocalizations.of(context)!.difficultyLabel(label),
      child: Container(
        key: const Key('german_cefr_badge'),
        padding: isCompact
            ? const EdgeInsets.symmetric(horizontal: 4)
            : const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(isCompact ? 4 : 6),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.foreground,
            fontSize: isCompact ? 10 : null,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// 为各 CEFR 等级使用不同色相，并在浅色和深色主题中保持文字对比度。
({Color background, Color foreground}) _colorsForLevel(
  GermanCefrLevel level,
  Brightness brightness,
) {
  final isDark = brightness == Brightness.dark;
  return switch (level) {
    GermanCefrLevel.a1 => (
      background: Color(isDark ? 0xFF2E3B1C : 0xFFF0F7D4),
      foreground: Color(isDark ? 0xFFDCEFB0 : 0xFF355500),
    ),
    GermanCefrLevel.a2 => (
      background: Color(isDark ? 0xFF123C32 : 0xFFD9F0E7),
      foreground: Color(isDark ? 0xFFA7E6CE : 0xFF005A45),
    ),
    GermanCefrLevel.b1 => (
      background: Color(isDark ? 0xFF143A5C : 0xFFDCEBFA),
      foreground: Color(isDark ? 0xFFAFD5FF : 0xFF0D47A1),
    ),
    GermanCefrLevel.b2 => (
      background: Color(isDark ? 0xFF272E5C : 0xFFE1E5FA),
      foreground: Color(isDark ? 0xFFC5CAFF : 0xFF303F9F),
    ),
    GermanCefrLevel.c1 => (
      background: Color(isDark ? 0xFF442456 : 0xFFEFE0F5),
      foreground: Color(isDark ? 0xFFEAD0F4 : 0xFF6A1B9A),
    ),
    GermanCefrLevel.c2 => (
      background: Color(isDark ? 0xFF4A3514 : 0xFFF8E9C8),
      foreground: Color(isDark ? 0xFFFFE0A3 : 0xFF6A4B00),
    ),
  };
}
