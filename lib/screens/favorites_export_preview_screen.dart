/// 收藏导出预览页
///
/// 从收藏页「导出」进入：按选项只读加载本地数据并按格式生成产物。
/// - PDF：用 [PdfBytesPreview] 预览，顶栏下载 / 分享复用 PDF 落盘实现；
/// - Anki TSV：不渲染 PDF，展示摘要卡与保存 / 分享按钮，产出 `.txt` 文件。
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_io/io.dart';
import 'package:echo_loop/widgets/common/svg_action_icon.dart';

import '../database/providers.dart';
import '../l10n/app_localizations.dart';
import '../models/favorites_export/favorites_export_data.dart';
import '../models/favorites_export/favorites_export_options.dart';
import '../providers/dictionary/dictionary_registry.dart';
import '../providers/settings_provider.dart';
import '../services/favorites_export/favorites_anki_file_actions.dart';
import '../services/favorites_export/favorites_anki_audio_packager.dart'
    show AnkiExportCancelled;
import '../services/favorites_export/favorites_export_loader.dart';
import '../services/favorites_export/favorites_export_service.dart';
import '../services/favorites_export/favorites_pdf_builder.dart';
import '../services/pdf_export/common/pdf_document_shell.dart';
import '../services/pdf_export/common/pdf_file_actions.dart';
import '../utils/route_entrance_transition.dart';
import '../widgets/app_toast.dart';
import '../widgets/pdf/pdf_bytes_preview.dart';

/// 预览区构造器（测试注入缝：`PdfPreview` 走 method channel，widget 测试中需替身）
typedef FavoritesPreviewBuilder = Widget Function(
  BuildContext context,
  Uint8List bytes,
);

/// 收藏导出预览页
class FavoritesExportPreviewScreen extends ConsumerStatefulWidget {
  /// 导出入参（内容选项 + 格式）
  final FavoritesExportRequest request;

  /// 导出服务（测试注入；为 null 时按 DAO / 词典 provider 组装）
  final FavoritesExportService? service;

  /// 预览区构造器（测试注入；为 null 时用 [PdfBytesPreview]）
  final FavoritesPreviewBuilder? previewBuilder;

  const FavoritesExportPreviewScreen({
    super.key,
    required this.request,
    this.service,
    this.previewBuilder,
  });

  @override
  ConsumerState<FavoritesExportPreviewScreen> createState() =>
      _FavoritesExportPreviewScreenState();
}

class _FavoritesExportPreviewScreenState
    extends ConsumerState<FavoritesExportPreviewScreen> {
  late final FavoritesExportService _service;

  /// 生成好的导出字节（下载 / 分享 / 预览共用）
  Uint8List? _bytes;

  /// 句子卡 / 词汇卡数量（TSV 摘要用；由 buildLabels 回调带回）
  int _sentenceCount = 0;
  int _wordCount = 0;

  /// 生成失败信息（非 null 时显示错误态 + 重试）
  Object? _error;

  /// Anki 附带原声导出进度（0..1）；非音频导出保持 null。
  double? _progress;

  /// 用户点了取消导出。
  bool _cancelRequested = false;

  /// 导出被用户取消（区别于错误）。
  bool _cancelled = false;

  /// 生成代际：重试时递增，过期结果不覆盖新状态
  int _generation = 0;

  /// 当前是否 Anki TSV 格式
  bool get _isAnkiTsv =>
      widget.request.format == FavoritesExportFormat.ankiTsv;

  /// Anki 导出是否附带原声音频（产物是 ZIP 而非纯 txt）
  bool get _isAnkiAudioZip =>
      _isAnkiTsv && widget.request.options.includeSourceAudio;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? _createService();
    // 等进场转场结束再开工，避免与路由动画抢主 isolate
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await awaitRouteEntranceTransition(context);
      if (!mounted) return;
      unawaited(_generate());
    });
  }

  /// 按 DAO 与只读缓存函数组装服务（缓存读取全部不发网络请求）
  FavoritesExportService _createService() {
    final aiSource = ref.read(aiDictionarySourceProvider);
    final dictionaryService = ref.read(dictionaryServiceProvider);
    return FavoritesExportService(
      loader: FavoritesExportLoader(
        audioItemDao: ref.read(audioItemDaoProvider),
        bookmarkDao: ref.read(bookmarkDaoProvider),
        savedWordDao: ref.read(savedWordDaoProvider),
        savedSenseGroupDao: ref.read(savedSenseGroupDaoProvider),
        aiCacheDao: ref.read(sentenceAiCacheDaoProvider),
        readAiEntry: (word, {required targetLanguage}) =>
            aiSource.readCachedEntry(word, targetLanguage: targetLanguage),
        readLocalDict: dictionaryService.readCachedAll,
      ),
    );
  }

  Future<void> _generate() async {
    final generation = ++_generation;
    final l10n = AppLocalizations.of(context)!;
    final targetLanguage = ref.read(
      appSettingsProvider.select((s) => s.nativeLanguage),
    );
    setState(() {
      _error = null;
      _bytes = null;
      _progress = null;
      _cancelRequested = false;
      _cancelled = false;
    });
    try {
      final bytes = await _service.export(
        options: widget.request.options,
        format: widget.request.format,
        targetLanguage: targetLanguage,
        buildLabels: (document) => _labelsFor(l10n, document),
        onProgress: _isAnkiAudioZip
            ? (completed, total) {
                if (!mounted || generation != _generation) return;
                if (total <= 0) return;
                setState(() => _progress = completed / total);
              }
            : null,
        isCancelled: _isAnkiAudioZip ? () => _cancelRequested : null,
      );
      if (!mounted || generation != _generation) return;
      setState(() => _bytes = bytes);
    } on AnkiExportCancelled {
      if (!mounted || generation != _generation) return;
      setState(() {
        _cancelled = true;
        _progress = null;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() => _error = e);
    }
  }

  /// PDF 内文案（isolate 内拿不到 l10n，在主 isolate 组装）
  ///
  /// 同时缓存句子 / 词汇数量，供 Anki TSV 摘要卡使用。
  FavoritesExportLabels _labelsFor(
    AppLocalizations l10n,
    FavoritesExportDocument document,
  ) {
    _sentenceCount = document.sentenceCount;
    _wordCount = document.vocabularyCount;
    return FavoritesExportLabels(
      title: l10n.favoritesExportTitle,
      sentencesSection: l10n.favoritesExportSentencesSection,
      wordsSection: l10n.favoritesExportWordsSection,
      unknownSource: l10n.favoritesExportUnknownSource,
      metaSentences: l10n.pdfMetaSentences(document.sentenceCount),
      metaWords: l10n.pdfMetaWords(document.vocabularyCount),
      ankiExampleLabel: l10n.favoritesExportAnkiExample,
      ankiSourceMaterialLabel: l10n.favoritesExportAnkiSourceMaterial,
      ankiSourceSentenceLabel: l10n.favoritesExportAnkiSourceSentence,
      ankiSentenceTag: l10n.favoritesExportAnkiSentenceTag,
      ankiVocabularyTag: l10n.favoritesExportAnkiVocabularyTag,
    );
  }

  /// 文件名与分享标题：「Echo Loop 收藏导出 yyyy-MM-dd」
  String _documentTitle(AppLocalizations l10n) =>
      'Echo Loop ${l10n.favoritesExportTitle} ${pdfDateText(DateTime.now())}';

  Future<void> _download(AppLocalizations l10n) async {
    final bytes = _bytes;
    if (bytes == null) return;
    try {
      final saved = _isAnkiAudioZip
          ? await saveAnkiZipBytes(
              bytes: bytes,
              title: _documentTitle(l10n),
              dialogTitle: l10n.favoritesExportAnkiSave,
            )
          : _isAnkiTsv
          ? await saveAnkiTsvBytes(
              bytes: bytes,
              title: _documentTitle(l10n),
              dialogTitle: l10n.favoritesExportAnkiSave,
            )
          : await savePdfBytes(
              bytes: bytes,
              title: _documentTitle(l10n),
              dialogTitle: l10n.exportPdf,
            );
      if (!saved || !mounted) return;
      showMessageToast(context, l10n.exportSuccess);
    } catch (e) {
      if (!mounted) return;
      showMessageToast(context, l10n.pdfExportFailed('$e'));
    }
  }

  Future<void> _share(AppLocalizations l10n) async {
    final bytes = _bytes;
    if (bytes == null) return;
    try {
      // iPad 弹出框 / macOS 分享 popover 需要锚点位置
      final box = context.findRenderObject() as RenderBox?;
      final origin = box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : Rect.zero;
      if (_isAnkiAudioZip) {
        await shareAnkiZipBytes(
          bytes: bytes,
          title: _documentTitle(l10n),
          sharePositionOrigin: origin,
        );
      } else if (_isAnkiTsv) {
        await shareAnkiTsvBytes(
          bytes: bytes,
          title: _documentTitle(l10n),
          sharePositionOrigin: origin,
        );
      } else {
        await sharePdfBytes(
          bytes: bytes,
          title: _documentTitle(l10n),
          sharePositionOrigin: origin,
        );
      }
    } catch (e) {
      if (!mounted) return;
      showMessageToast(context, l10n.pdfExportFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasBytes = _bytes != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isAnkiTsv
              ? l10n.favoritesExportAnkiPreviewTitle
              : l10n.pdfPreviewTitle,
        ),
        actions: [
          IconButton(
            icon: const SvgActionIcon(
              assetName: 'assets/icon/download.svg',
              size: 21,
            ),
            tooltip: l10n.download,
            onPressed: hasBytes ? () => unawaited(_download(l10n)) : null,
          ),
          IconButton(
            icon: Platform.isAndroid
                ? const Icon(Icons.share_outlined, size: 21)
                : const SvgActionIcon(
                    assetName: 'assets/icon/share.svg',
                    size: 21,
                  ),
            tooltip: l10n.pdfShare,
            onPressed: hasBytes ? () => unawaited(_share(l10n)) : null,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final error = _error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.pdfExportFailed('$error'),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => unawaited(_generate()),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final bytes = _bytes;
    if (bytes == null) {
      if (_cancelled) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.exportCancelled),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => unawaited(_generate()),
                child: Text(l10n.retry),
              ),
            ],
          ),
        );
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_progress != null) ...[
              SizedBox(
                width: 220,
                child: LinearProgressIndicator(value: _progress),
              ),
              const SizedBox(height: 12),
            ],
            const CircularProgressIndicator(),
            if (_isAnkiAudioZip) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: _cancelRequested
                    ? null
                    : () => setState(() => _cancelRequested = true),
                child: Text(l10n.cancel),
              ),
            ],
          ],
        ),
      );
    }
    if (_isAnkiTsv) {
      return _buildAnkiSummary(l10n);
    }
    final builder = widget.previewBuilder;
    return builder != null
        ? builder(context, bytes)
        : PdfBytesPreview(bytes: bytes);
  }

  /// Anki TSV 摘要卡：不渲染 PDF，只展示数量、导入提示与保存 / 分享
  Widget _buildAnkiSummary(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final hintStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.style_outlined,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.favoritesExportAnkiPreviewTitle,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.favoritesExportAnkiSummary(_sentenceCount, _wordCount),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.favoritesExportAnkiImportHint,
                  style: hintStyle,
                  textAlign: TextAlign.center,
                ),
                if (_isAnkiAudioZip) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.favoritesExportAnkiAudioHint,
                    style: hintStyle,
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => unawaited(_download(l10n)),
                      icon: const Icon(Icons.save_alt, size: 18),
                      label: Text(l10n.favoritesExportAnkiSave),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => unawaited(_share(l10n)),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: Text(l10n.favoritesExportAnkiShare),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
