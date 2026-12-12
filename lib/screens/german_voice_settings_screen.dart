/// 德语发音人设置页（自建 Fish Audio 网关音色）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pronunciation/pronunciation_providers.dart';
import '../providers/tts/german_voice_provider.dart';
import '../theme/app_theme.dart';

class GermanVoiceSettingsScreen extends ConsumerWidget {
  const GermanVoiceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selected = ref.watch(germanTtsVoiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('德语发音人')),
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
              '单词与例句发音由自建 Fish Audio 网关合成，切换后新发音立即生效。',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < kGermanVoices.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    title: Text(kGermanVoices[i].name),
                    subtitle: Text(
                      kGermanVoices[i].description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                    trailing: selected == kGermanVoices[i].id
                        ? Icon(
                            Icons.check_circle,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      // 先停掉正在播的旧音色示例，再切音色。
                      ref.read(textPlaybackProvider.notifier).stop();
                      ref
                          .read(germanTtsVoiceProvider.notifier)
                          .select(kGermanVoices[i].id);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
