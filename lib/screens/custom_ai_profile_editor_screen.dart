/// 自定义 AI 配置编辑页：Base URL / API Key / 模型名 / 显示名称。
///
/// 保存后会立即切换为当前生效配置；编辑已有配置时也可在这里删除。
library;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/custom_ai_config.dart';
import '../services/custom_ai_model_catalog.dart';
import '../theme/app_theme.dart';

class CustomAiProfileEditorScreen extends StatefulWidget {
  const CustomAiProfileEditorScreen({super.key, this.profile});

  /// 为空表示新增配置；否则编辑已保存的配置。
  final CustomAiProfile? profile;

  @override
  State<CustomAiProfileEditorScreen> createState() =>
      _CustomAiProfileEditorScreenState();
}

class _CustomAiProfileEditorScreenState
    extends State<CustomAiProfileEditorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _baseUrlController;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _modelController;

  List<String> _models = const [];
  bool _loadingModels = false;
  bool _obscureApiKey = true;
  bool _saving = false;
  String? _notice;
  bool _noticeIsError = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _baseUrlController = TextEditingController(
      text: profile?.config.baseUrl ?? '',
    );
    _apiKeyController = TextEditingController(
      text: profile?.config.apiKey ?? '',
    );
    _modelController = TextEditingController(
      text: profile?.config.model ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  void _showNotice(String message, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _notice = message;
      _noticeIsError = error;
    });
  }

  Future<void> _refreshModels() async {
    final baseUrl = normalizeCustomAiBaseUrl(_baseUrlController.text);
    if (baseUrl.isEmpty) {
      _showNotice(AppLocalizations.of(context)!.customAiUrlRequired, error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loadingModels = true;
      _notice = null;
    });
    try {
      final models = await CustomAiModelCatalog.fetch(
        baseUrl: baseUrl,
        apiKey: _apiKeyController.text,
      );
      if (!mounted) return;
      final currentModel = _modelController.text.trim();
      setState(() {
        _models = models;
        _loadingModels = false;
        if (models.isEmpty) {
          _notice = AppLocalizations.of(context)!.customAiEmptyModels;
          _noticeIsError = true;
        } else {
          _notice = AppLocalizations.of(context)!.customAiModelsFetched(models.length);
          _noticeIsError = false;
          if (!models.contains(currentModel)) {
            final saved = widget.profile?.config.model;
            _modelController.text = (saved != null && models.contains(saved))
                ? saved
                : models.first;
          }
        }
      });
    } on CustomAiModelFetchException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingModels = false;
        _notice = error.message;
        _noticeIsError = true;
      });
    }
  }

  Future<void> _save() async {
    final config = CustomAiConfig(
      baseUrl: _baseUrlController.text,
      apiKey: _apiKeyController.text,
      model: _modelController.text,
    ).normalizedConfig;
    if (config.baseUrl.isEmpty || config.model.isEmpty) {
      _showNotice(AppLocalizations.of(context)!.customAiUrlModelRequired, error: true);
      return;
    }
    setState(() {
      _saving = true;
      _notice = null;
    });
    try {
      final saved = await CustomAiConfigStore.saveProfile(
        id: widget.profile?.id,
        name: _nameController.text,
        config: config,
      );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _notice = AppLocalizations.of(context)!.customAiSaveFailed('$error');
        _noticeIsError = true;
      });
    }
  }

  Future<void> _delete() async {
    final profile = widget.profile;
    if (profile == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.customAiDeleteTitle),
        content: Text(
          AppLocalizations.of(context)!.customAiDeleteBody(profile.label),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppLocalizations.of(context)!.customAiCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppLocalizations.of(context)!.customAiDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await CustomAiConfigStore.deleteProfile(profile.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.profile != null;
    final selectedModel = _modelController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.customAiEditTitle : l10n.customAiNewTitle),
      ),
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
              l10n.customAiEditorIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: l10n.customAiNameOptional,
                      hintText: l10n.customAiNameExample,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextField(
                    controller: _baseUrlController,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Base URL',
                      hintText: 'https://api.deepseek.com',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: _obscureApiKey,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: 'sk-...',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscureApiKey ? l10n.customAiShow : l10n.customAiHide,
                        icon: Icon(
                          _obscureApiKey
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () => setState(
                          () => _obscureApiKey = !_obscureApiKey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextField(
                    controller: _modelController,
                    autocorrect: false,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.customAiModel,
                      hintText: 'deepseek-chat',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  OutlinedButton.icon(
                    onPressed: _loadingModels ? null : _refreshModels,
                    icon: _loadingModels
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(
                      _loadingModels
                          ? l10n.customAiRefreshing
                          : l10n.customAiRefreshModels,
                    ),
                  ),
                  if (_models.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.customAiPickFromList,
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 2,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _models.contains(selectedModel)
                              ? selectedModel
                              : null,
                          isExpanded: true,
                          hint: Text(l10n.customAiSelectModel),
                          items: [
                            for (final model in _models)
                              DropdownMenuItem<String>(
                                value: model,
                                child: Text(
                                  model,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _modelController.text = value);
                          },
                        ),
                      ),
                    ),
                  ],
                  if (_notice != null) ...[
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      _notice!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _noticeIsError
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.m),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: Text(
                            _saving
                                ? l10n.customAiSaving
                                : l10n.customAiSaveAndSwitch,
                          ),
                        ),
                      ),
                      if (isEditing) ...[
                        const SizedBox(width: AppSpacing.s),
                        TextButton(
                          onPressed: _saving ? null : _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          child: Text(AppLocalizations.of(context)!.customAiDelete),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
