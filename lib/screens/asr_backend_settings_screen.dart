/// 语音识别后端设置页（自建 Whisper / 系统识别）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/german_region.dart';
import '../providers/asr_backend_provider.dart';
import '../providers/german_region_provider.dart';
import '../theme/app_theme.dart';

class AsrBackendSettingsScreen extends ConsumerWidget {
  const AsrBackendSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final backend = ref.watch(asrBackendProvider);
    final capabilities = ref.watch(asrBackendCapabilitiesProvider);
    final systemAvailable = capabilities.supports(AsrBackend.platform);
    final germanRegion = ref.watch(germanRegionProvider);

    Widget option({
      required AsrBackend value,
      required String title,
      required String subtitle,
      required bool available,
    }) {
      final isSelected = available && backend == value;
      return ListTile(
        enabled: available,
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
        trailing: !available
            ? Text(
                l10n.asrBackendUnavailable,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            : isSelected
            ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
            : null,
        onTap: available
            ? () => ref.read(asrBackendProvider.notifier).select(value)
            : null,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.speechRecognition)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s,
              0,
              AppSpacing.s,
              AppSpacing.m,
            ),
            child: Text(
              l10n.asrBackendIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (!systemAvailable && backend == AsrBackend.platform)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s,
                0,
                AppSpacing.s,
                AppSpacing.m,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.asrBackendSavedPlatformNotice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                option(
                  value: AsrBackend.server,
                  title: l10n.asrBackendCloudWhisperRecommended,
                  subtitle: l10n.asrBackendCloudWhisperSubtitle,
                  available: true,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                option(
                  value: AsrBackend.platform,
                  title: l10n.asrBackendSystem,
                  subtitle: systemAvailable
                      ? l10n.asrBackendSystemSubtitle
                      : l10n.asrBackendSystemUnavailableSubtitle,
                  available: systemAvailable,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s,
              0,
              AppSpacing.s,
              AppSpacing.s,
            ),
            child: Text(
              l10n.speechRegionTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s,
              0,
              AppSpacing.s,
              AppSpacing.m,
            ),
            child: Text(
              l10n.speechRegionSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final region in GermanRegion.values) ...[
                  ListTile(
                    title: Text(region.name),
                    subtitle: Text(region.code),
                    trailing: germanRegion == region
                        ? Icon(
                            Icons.radio_button_checked,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () => ref
                        .read(germanRegionProvider.notifier)
                        .select(region),
                  ),
                  if (region != GermanRegion.values.last)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
