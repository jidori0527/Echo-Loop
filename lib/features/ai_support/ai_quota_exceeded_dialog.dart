/// 共享 AI 积分提醒弹窗（德语版本地版：无订阅升级入口）。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../analytics/analytics_providers.dart';
import '../../analytics/models/event_names.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import 'ai_quota_copy.dart';
import 'ai_quota_rejection.dart';
import 'ai_quota_reminder_provider.dart';
import 'premium_feature.dart';

/// 展示 AI 额度用尽说明；不提供订阅升级入口。
///
/// 当 [respectReminderCooldown] 为 true 且仍处于提醒冷却期时不显示弹窗。
/// 用户主动触发功能时传 false，确保每次操作都有明确反馈。
Future<void> showAiQuotaExceededDialog({
  required BuildContext context,
  required WidgetRef ref,
  PremiumFeature? feature,
  AiQuotaRejectionReason reason = AiQuotaRejectionReason.exhausted,
  AiQuotaRejection? rejection,
  bool respectReminderCooldown = false,
  bool isPreview = false,
}) async {
  final store = ref.read(aiQuotaReminderStoreProvider);
  const userId = 'local-user';
  final l10n = AppLocalizations.of(context)!;
  final quotaRejection = rejection ?? AiQuotaRejection(reason: reason);
  final quotaReason = quotaRejection.reason;
  final resetAt = quotaReason == AiQuotaRejectionReason.exhausted
      ? quotaRejection.resetAt
      : null;
  // 付费套餐用量过高时沿用暂停提醒的措辞与恢复时间展示，但不提供任何订阅入口。
  final paused =
      quotaRejection.isPaidPlan &&
      quotaReason == AiQuotaRejectionReason.exhausted;
  if (respectReminderCooldown && !isPreview) {
    if (!store.shouldShowReminder(userId, paidPause: paused)) {
      return;
    }
  }
  final message = paused
      ? l10n.aiQuotaPauseBody
      : resetAt == null
      ? aiQuotaMessageFor(l10n, quotaReason)
      : l10n.aiQuotaWaitForResetMessage;
  final dialog = showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: 420),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.m,
        ),
        title: Text(
          paused
              ? l10n.aiQuotaPauseTitle
              : aiQuotaTitleFor(l10n, feature, quotaReason),
          style: theme.textTheme.titleLarge,
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.m,
          children: [
            Text(message),
            if (resetAt != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSpacing.m),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        paused
                            ? l10n.aiQuotaResumeAt
                            : l10n.aiQuotaNextReset,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        formatAiQuotaReset(l10n, resetAt),
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.aiQuotaExceededDismiss),
          ),
        ],
      );
    },
  );
  if (paused) {
    final analytics = ref.read(analyticsServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(analytics.track(Events.aiPauseReminderShown));
    });
  }
  await dialog;
  if (context.mounted && !isPreview) {
    await store.markReminderShown(userId, paidPause: paused);
  }
}
