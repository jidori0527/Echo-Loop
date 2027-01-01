/// 自定义 AI 模型设置页（多套配置，随时切换）。
///
/// 用户可保存多套 OpenAI 兼容端点（Base URL / API Key / 模型名），
/// 点一下列表中的配置即切换当前生效的一套；发往自建网关的 AI 请求附带
/// `x-custom-ai-*` 头，网关按这套配置直连用户模型。
library;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/custom_ai_config.dart';
import '../theme/app_theme.dart';
import 'custom_ai_profile_editor_screen.dart';

class CustomAiSettingsScreen extends StatelessWidget {
  const CustomAiSettingsScreen({super.key});

  Future<void> _openEditor(
    BuildContext context, [
    CustomAiProfile? profile,
  ]) async {
    final saved = await Navigator.of(context).push<CustomAiProfile>(
      MaterialPageRoute<CustomAiProfile>(
        builder: (_) => CustomAiProfileEditorScreen(profile: profile),
      ),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.customAiSavedSwitch(saved.label),
            ),
          ),
        );
    }
  }

  Future<void> _activate(BuildContext context, CustomAiProfile profile) async {
    if (CustomAiConfigStore.snapshot.activeId == profile.id) return;
    await CustomAiConfigStore.setActiveProfile(profile.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.customAiSwitched(profile.label),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.customAiTitle),
        actions: [
          IconButton(
            key: const ValueKey('custom-ai-add-button'),
            tooltip: AppLocalizations.of(context)!.customAiAdd,
            onPressed: () => _openEditor(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ValueListenableBuilder<CustomAiProfilesSnapshot>(
        valueListenable: CustomAiConfigStore.profilesNotifier,
        builder: (context, snapshot, _) {
          final profiles = snapshot.profiles;
          return ListView(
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
                  '${AppLocalizations.of(context)!.customAiIntro1}\n'
                  '${AppLocalizations.of(context)!.customAiIntro2}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (profiles.isEmpty)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.m),
                    child: Column(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.customAiEmpty,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.s),
                        Text(
                          AppLocalizations.of(context)!.customAiEmptyHint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.m),
                        FilledButton.icon(
                          key: const ValueKey('custom-ai-empty-add-button'),
                          onPressed: () => _openEditor(context),
                          icon: const Icon(Icons.add),
                          label: Text(AppLocalizations.of(context)!.customAiAdd),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                for (final profile in profiles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s),
                    child: _ProfileCard(
                      profile: profile,
                      active: profile.id == snapshot.activeId,
                      onTap: () => _activate(context, profile),
                      onEdit: () => _openEditor(context, profile),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s),
                OutlinedButton.icon(
                  onPressed: () => _openEditor(context),
                  icon: const Icon(Icons.add),
                  label: Text(AppLocalizations.of(context)!.customAiAdd),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.active,
    required this.onTap,
    required this.onEdit,
  });

  final CustomAiProfile profile;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: active
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: primary, width: 1.5),
            )
          : null,
      child: ListTile(
        key: ValueKey('custom-ai-profile-${profile.id}'),
        leading: Icon(
          active ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: active ? primary : theme.colorScheme.onSurfaceVariant,
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                profile.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (active) ...[
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  AppLocalizations.of(context)!.customAiCurrent,
                  style: theme.textTheme.labelSmall?.copyWith(color: primary),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          '${profile.config.model}\n${profile.config.baseUrl}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: IconButton(
          key: ValueKey('custom-ai-profile-edit-${profile.id}'),
          tooltip: AppLocalizations.of(context)!.customAiEdit,
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdit,
        ),
        onTap: onTap,
      ),
    );
  }
}
