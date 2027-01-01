/// 德语发音人设置页（自建 Fish Audio 网关音色）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/pronunciation/pronunciation_providers.dart';
import '../providers/tts/german_voice_provider.dart';
import '../theme/app_theme.dart';

String _voiceName(AppLocalizations l10n, String id) => switch (id) {
  'de1' => l10n.germanVoiceDe1Name,
  'de2' => l10n.germanVoiceDe2Name,
  'de3' => l10n.germanVoiceDe3Name,
  'de4' => l10n.germanVoiceDe4Name,
  'de5' => l10n.germanVoiceDe5Name,
  'de6' => l10n.germanVoiceDe6Name,
  _ => id,
};

String _voiceDescription(AppLocalizations l10n, String id) => switch (id) {
  'de1' => l10n.germanVoiceDe1Desc,
  'de2' => l10n.germanVoiceDe2Desc,
  'de3' => l10n.germanVoiceDe3Desc,
  'de4' => l10n.germanVoiceDe4Desc,
  'de5' => l10n.germanVoiceDe5Desc,
  'de6' => l10n.germanVoiceDe6Desc,
  _ => '',
};

class GermanVoiceSettingsScreen extends ConsumerWidget {
  const GermanVoiceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final selected = ref.watch(germanTtsVoiceProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.germanVoiceSettingsTitle)),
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
              l10n.germanVoiceSettingsIntro,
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
                    title: Text(_voiceName(l10n, kGermanVoices[i].id)),
                    subtitle: Text(
                      _voiceDescription(l10n, kGermanVoices[i].id),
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
