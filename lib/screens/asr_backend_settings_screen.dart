/// 语音识别后端设置页（自建 Whisper / 系统识别）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/asr_backend_provider.dart';
import '../theme/app_theme.dart';

class AsrBackendSettingsScreen extends ConsumerWidget {
  const AsrBackendSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final backend = ref.watch(asrBackendProvider);

    Widget option({
      required AsrBackend value,
      required String title,
      required String subtitle,
    }) {
      return ListTile(
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
        trailing: backend == value
            ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
            : null,
        onTap: () => ref.read(asrBackendProvider.notifier).select(value),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('语音识别')),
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
              '跟读与复述的识别后端。云端 Whisper 德语更准；系统识别免联网、可离线。',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                option(
                  value: AsrBackend.server,
                  title: '云端 Whisper（推荐）',
                  subtitle: '自建独服 Large-v3-Turbo，德语打分最准，需联网',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                option(
                  value: AsrBackend.platform,
                  title: '系统识别',
                  subtitle: 'Apple / Android 原生识别，离线可用，准确率一般',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
