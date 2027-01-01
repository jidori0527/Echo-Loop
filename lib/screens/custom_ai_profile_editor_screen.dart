/// 自定义 AI 配置编辑页：Base URL / API Key / 模型名 / 显示名称。
///
/// 保存后会立即切换为当前生效配置；编辑已有配置时也可在这里删除。
library;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/custom_ai_config.dart';
import '../services/custom_ai_connectivity_tester.dart';
import '../services/custom_ai_model_catalog.dart';
import '../theme/app_theme.dart';

/// 连通测试回调（测试可注入假实现，生产默认走 [CustomAiConnectivityTester.test]）。
typedef CustomAiConnectivityTest = Future<CustomAiConnectivityResult> Function(
  String baseUrl,
  String apiKey,
  String model,
);

class CustomAiProfileEditorScreen extends StatefulWidget {
  const CustomAiProfileEditorScreen({
    super.key,
    this.profile,
    this.connectivityTest,
  });

  /// 为空表示新增配置；否则编辑已保存的配置。
  final CustomAiProfile? profile;

  /// 可选：替换真实连通测试（仅测试使用）。
  final CustomAiConnectivityTest? connectivityTest;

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
  bool _testing = false;
  String? _notice;
  bool _noticeIsError = false;
  CustomAiConnectivityResult? _testResult;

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
    _modelController = TextEditingController(text: profile?.config.model ?? '');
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
      _showNotice(
        AppLocalizations.of(context)!.customAiUrlRequired,
        error: true,
      );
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
          _notice = AppLocalizations.of(context)!
              .customAiModelsFetched(models.length);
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

  Future<void> _testConnection() async {
    final baseUrl = normalizeCustomAiBaseUrl(_baseUrlController.text);
    final model = _modelController.text.trim();
    final apiKey = _apiKeyController.text.trim();
    final l10n = AppLocalizations.of(context)!;
    if (baseUrl.isEmpty) {
      _showNotice(l10n.customAiUrlRequired, error: true);
      return;
    }
    if (model.isEmpty) {
      _showNotice(l10n.customAiUrlModelRequired, error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _testing = true;
      _notice = null;
      _noticeIsError = false;
      _testResult = null;
    });
    try {
      final tester = widget.connectivityTest;
      final result = tester != null
          ? await tester(baseUrl, apiKey, model)
          : await CustomAiConnectivityTester.test(
              baseUrl: baseUrl,
              apiKey: apiKey,
              model: model,
            );
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testResult = result;
        _notice = l10n.customAiTestSuccess(result.latencyMs);
        _noticeIsError = false;
      });
    } on CustomAiConnectivityException catch (error) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _notice = l10n.customAiConnectivityFailed(error.message);
        _noticeIsError = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _notice = l10n.customAiConnectivityFailed('$error');
        _noticeIsError = true;
      });
    }
  }

  void _invalidateTestResult() {
    if (_testResult == null && (_notice == null || _noticeIsError)) return;
    setState(() {
      _testResult = null;
      if (!_noticeIsError) _notice = null;
    });
  }

  Future<void> _save() async {
    final config = CustomAiConfig(
      baseUrl: _baseUrlController.text,
      apiKey: _apiKeyController.text,
      model: _modelController.text,
    ).normalizedConfig;
    if (config.baseUrl.isEmpty || config.model.isEmpty) {
      _showNotice(
        AppLocalizations.of(context)!.customAiUrlModelRequired,
        error: true,
      );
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
                    onChanged: (_) => _invalidateTestResult(),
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
                    onChanged: (_) => _invalidateTestResult(),
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: 'sk-...',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscureApiKey
                            ? l10n.customAiShow
                            : l10n.customAiHide,
                        icon: Icon(
                          _obscureApiKey
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _obscureApiKey = !_obscureApiKey),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextField(
                    controller: _modelController,
                    autocorrect: false,
                    onChanged: (_) {
                      _invalidateTestResult();
                      setState(() {});
                    },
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
                  const SizedBox(height: AppSpacing.s),
                  OutlinedButton.icon(
                    key: const ValueKey('custom-ai-test-button'),
                    onPressed: _testing || _saving ? null : _testConnection,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                    label: Text(
                      _testing
                          ? l10n.customAiTesting
                          : l10n.customAiTestConnection,
                    ),
                  ),
                  if (_testResult != null) ...[
                    const SizedBox(height: AppSpacing.s),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.customAiConfiguredModel}: ',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            _testResult!.configuredModel,
                            key: const ValueKey(
                              'custom-ai-configured-model-value',
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${l10n.customAiActualModel}: ',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            _testResult!.actualModel ??
                                l10n.customAiActualModelUnknown,
                            key: const ValueKey('custom-ai-actual-model-value'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _testResult!.actualDiffers
                                  ? theme.colorScheme.error
                                  : null,
                            ),
                          ),
                          if (_testResult!.actualDiffers) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.customAiActualModelDifferent,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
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
                          child: Text(
                            AppLocalizations.of(context)!.customAiDelete,
                          ),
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
