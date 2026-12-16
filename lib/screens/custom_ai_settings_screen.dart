/// 自定义 AI 模型设置页（BYOK）。
///
/// 填自己的 OpenAI 兼容端点：Base URL / API Key / 模型名；模型列表可点
/// 「刷新模型列表」从 `{Base URL}/models` 拉取后选择。保存后 AI 请求会附带
/// `x-custom-ai-*` 头，网关按这套配置直连用户模型。
library;

import 'package:flutter/material.dart';

import '../services/custom_ai_config.dart';
import '../services/custom_ai_model_catalog.dart';
import '../theme/app_theme.dart';

class CustomAiSettingsScreen extends StatefulWidget {
  const CustomAiSettingsScreen({super.key});

  @override
  State<CustomAiSettingsScreen> createState() => _CustomAiSettingsScreenState();
}

class _CustomAiSettingsScreenState extends State<CustomAiSettingsScreen> {
  final TextEditingController _baseUrlController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  List<String> _models = const [];
  bool _loadingModels = false;
  bool _obscureApiKey = true;
  bool _saving = false;
  String? _notice;
  bool _noticeIsError = false;

  @override
  void initState() {
    super.initState();
    _fillFromStore();
    CustomAiConfigStore.load().then((_) {
      if (mounted) _fillFromStore();
    });
  }

  void _fillFromStore() {
    final current = CustomAiConfigStore.current;
    if (current == null) return;
    if (_baseUrlController.text.isNotEmpty ||
        _apiKeyController.text.isNotEmpty ||
        _modelController.text.isNotEmpty) {
      return;
    }
    _baseUrlController.text = current.baseUrl;
    _apiKeyController.text = current.apiKey;
    _modelController.text = current.model;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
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
            final saved = CustomAiConfigStore.current?.model;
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
      await CustomAiConfigStore.save(config);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _baseUrlController.text = config.baseUrl;
        _modelController.text = config.model;
        _notice = '已保存：AI 请求将使用 ${config.model}';
        _noticeIsError = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _notice = '保存失败：$error';
        _noticeIsError = true;
      });
    }
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('清除自定义 AI 模型？'),
        content: const Text('清除后 AI 功能回到默认模型。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('清除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await CustomAiConfigStore.clear();
    if (!mounted) return;
    setState(() {
      _baseUrlController.clear();
      _apiKeyController.clear();
      _modelController.clear();
      _models = const [];
      _notice = '已清除，AI 功能回到默认模型';
      _noticeIsError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSaved = CustomAiConfigStore.current?.isComplete ?? false;
    final selectedModel = _modelController.text.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('自定义 AI 模型')),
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
              '填入自己的 OpenAI 兼容端点（Base URL / API Key / 模型）后，'
              '翻译、解析、意群、查词、评测和 AI 助教都会直接用你的模型。'
              '填好 Base URL 与 API Key 后点「刷新模型列表」可从接口拉取可选模型。',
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
                          child: Text(_saving ? '保存中…' : '保存'),
                        ),
                      ),
                      if (hasSaved) ...[
                        const SizedBox(width: AppSpacing.s),
                        TextButton(
                          onPressed: _saving ? null : _clear,
                          child: const Text('清除'),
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
