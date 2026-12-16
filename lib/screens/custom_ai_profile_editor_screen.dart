/// 自定义 AI 配置编辑页：Base URL / API Key / 模型名 / 显示名称。
///
/// 保存后会立即切换为当前生效配置；编辑已有配置时也可在这里删除。
library;

import 'package:flutter/material.dart';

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
      _showNotice('请先填写 Base URL', error: true);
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
          _notice = '接口返回了空的模型列表';
          _noticeIsError = true;
        } else {
          _notice = '已获取 ${models.length} 个模型，在下方选择';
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
      _showNotice('请填写 Base URL 和模型', error: true);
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
        _notice = '保存失败：$error';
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
        title: const Text('删除这套配置？'),
        content: Text(
          '「${profile.label}」会从列表移除；如果它是当前配置，'
          'AI 功能会切换到另一套或回到默认模型。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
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
    final isEditing = widget.profile != null;
    final selectedModel = _modelController.text.trim();

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? '编辑 AI 配置' : '新增 AI 配置')),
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
              '填入自己的 OpenAI 兼容端点。保存后会立即切换为当前配置，'
              '翻译、解析、意群、查词、评测和 AI 助教都会用这套模型。',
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
                    decoration: const InputDecoration(
                      labelText: '名称（可选）',
                      hintText: '例如 DeepSeek 官方',
                      border: OutlineInputBorder(),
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
                        tooltip: _obscureApiKey ? '显示' : '隐藏',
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
                    decoration: const InputDecoration(
                      labelText: '模型',
                      hintText: 'deepseek-chat',
                      border: OutlineInputBorder(),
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
                    label: Text(_loadingModels ? '刷新中…' : '刷新模型列表'),
                  ),
                  if (_models.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '从列表选择模型',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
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
                          hint: const Text('选择模型'),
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
                          child: Text(_saving ? '保存中…' : '保存并切换'),
                        ),
                      ),
                      if (isEditing) ...[
                        const SizedBox(width: AppSpacing.s),
                        TextButton(
                          onPressed: _saving ? null : _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          child: const Text('删除'),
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
