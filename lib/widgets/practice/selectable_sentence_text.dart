/// 可点词 + 词组选区的句子文本组件（查词业务层）
///
/// 选区能力本身在 [AppSelectableText]（`lib/widgets/selection/`，与「查词」解耦，
/// 后续 AI 回答也复用）。本文件只负责查词业务：
/// - 注入**词典自己的**词边界（[tokenizeSentence]），不用平台 ICU 边界；
/// - 选区确认后打开词典面板（[DictionaryPanelHost]）并登记 owner；
/// - 操作条动作：复制 / 收藏·取消收藏 / 问 AI；
/// - 已收藏的单词/词组/意群渲染橙色点状下划线（收藏集合经 Riverpod 流式监听）；
/// - 跟读评分片段染色。
///
/// 交互模型：点单词即查并选中该词；长按建立选区、拖动扩选（字符级自由边界），
/// 松手后以最终选中文本查询；平台默认手柄与选中背景色。
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/sign_in_required_dialog.dart';
import '../../features/chatbot/chatbot_flags.dart';
import '../../features/chatbot/sentence_passage.dart';
import '../../features/chatbot/widgets/sentence_chat_button.dart';
import '../../features/remote_config/remote_config.dart';
import '../../features/remote_config/remote_config_providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/speech_practice_models.dart';
import '../../providers/subtitle_text_prefs_provider.dart';
import '../../providers/sentence_noun_articles_provider.dart';
import '../../providers/saved_word_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/saved_text_index.dart';
import '../../utils/text_normalize.dart';
import '../common/platform_text_selection_style.dart';
import '../dictionary/dictionary_panel_host.dart';
import '../selection/app_selectable_text.dart';
import '../selection/selection_toolbar.dart';
import 'sentence_word_selection.dart';

/// 查词来源上下文（收藏溯源用），聚合原先散落的 5 个参数
class DictionaryLookupOrigin {
  /// 来源音频 ID（可选）
  final String? audioItemId;

  /// 来源句子在当前字幕中的编号（可选），只用于 AI 对话取前后句；收藏不存编号
  final int? sentenceIndex;

  /// 来源句子文本
  final String? sentenceText;

  /// 来源句子起始时间（毫秒，可选）
  final int? sentenceStartMs;

  /// 来源句子结束时间（毫秒，可选）
  final int? sentenceEndMs;

  const DictionaryLookupOrigin({
    this.audioItemId,
    this.sentenceIndex,
    this.sentenceText,
    this.sentenceStartMs,
    this.sentenceEndMs,
  });

  /// 组装词典面板查询
  DictionaryPanelQuery queryFor(String word) => DictionaryPanelQuery(
    word: word,
    audioItemId: audioItemId,
    sentenceText: sentenceText,
    sentenceStartMs: sentenceStartMs,
    sentenceEndMs: sentenceEndMs,
  );
}

/// 句中一段文字的附加样式，[start]、[end] 为左闭右开的字符偏移。
typedef StyledTextRange = ({int start, int end, TextStyle style});

/// 可点词句子文本
class SelectableSentenceText extends ConsumerStatefulWidget {
  /// 句子文本（无 [highlightedSegments] 时的渲染与分词来源）
  final String text;

  /// 文本样式
  final TextStyle? style;

  /// 高亮片段（跟读评分染色）；非空时渲染文本 = 片段拼接
  final List<SpeechTranscriptSegment>? highlightedSegments;

  /// 叠加在默认样式之上的局部样式（如听写批改），按起点升序且互不重叠。
  final List<StyledTextRange> styledRanges;

  /// 当前播放词在句内的序号；null 时不显示播放高亮。
  final int? activeWordIndex;

  /// 查词来源上下文（收藏溯源）
  final DictionaryLookupOrigin origin;

  /// 查词前副作用钩子（盲听进入等待用户态、标注卡切手动模式等）。
  /// 点词与词组松手时、面板 show 之前触发。
  final VoidCallback? onBeforeLookup;

  /// 桌面端右键时请求句子菜单；触屏长按仍由文本选区处理。
  final ValueChanged<Offset>? onContextMenuRequested;

  const SelectableSentenceText({
    super.key,
    required this.text,
    this.style,
    this.highlightedSegments,
    this.styledRanges = const [],
    this.activeWordIndex,
    this.origin = const DictionaryLookupOrigin(),
    this.onBeforeLookup,
    this.onContextMenuRequested,
  });

  @override
  ConsumerState<SelectableSentenceText> createState() =>
      _SelectableSentenceTextState();
}

class _SelectableSentenceTextState
    extends ConsumerState<SelectableSentenceText> {
  final GlobalKey<AppSelectableTextState> _selectableKey =
      GlobalKey<AppSelectableTextState>();

  /// 分词结果（text/segments 变化时重建）
  late List<WordToken> _tokens = tokenizeSentence(_fullText);
  late String _tokenizedText = _fullText;

  /// 已注册豁免区域的宿主（组件卸载时按同一实例注销）
  DictionaryPanelHostState? _host;

  /// 收藏标记掩码缓存（(文本, 索引实例) 不变时复用，避免每帧重算；
  /// 索引是 keepAlive provider 缓存的同一对象，identical 判等即可）
  List<bool> _savedMask = const [];
  String? _savedMaskText;
  SavedTextIndex? _savedMaskIndex;

  /// 当前词汇收藏 key；操作条按它判断选区应显示“收藏”还是“取消收藏”。
  ///
  /// 唯一来源是 `savedWordTextsProvider`（与正文下划线、面板书签同一个流）。
  Set<String> _savedWordTexts = const {};

  /// 渲染文本：有高亮片段时为片段拼接，否则为原句
  String get _fullText {
    final segs = widget.highlightedSegments;
    if (segs == null || segs.isEmpty) return widget.text;
    return segs.map((s) => s.text).join();
  }

  void _ensureTokens() {
    if (_tokenizedText == _fullText) return;
    _tokens = tokenizeSentence(_fullText);
    _tokenizedText = _fullText;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 向宿主注册屏障豁免命中谓词：面板开着时点本组件（词/手柄/操作条）仍放行，
    // 点区域外则由宿主屏障关面板并吸收点击。
    final host = DictionaryPanelHost.maybeOf(context);
    if (!identical(host, _host)) {
      _host?.unregisterTapThroughHitTest(_hitsTapThrough);
      _host = host;
      _host?.registerTapThroughHitTest(_hitsTapThrough);
    }
    // 面板关闭或别的组件发起了查词：结束本组件的选区会话。
    final owner = DictionaryPanelHost.activeOwnerOf(context);
    if (!identical(owner, this)) {
      // didChangeDependencies 处于重建流程，推迟一帧再动 state。
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (identical(DictionaryPanelHost.activeOwnerOf(context), this)) return;
        _selectableKey.currentState?.endSession(notify: false);
      });
    }
  }

  @override
  void dispose() {
    _host?.unregisterTapThroughHitTest(_hitsTapThrough);
    super.dispose();
  }

  bool _hitsTapThrough(Offset globalPosition) =>
      _selectableKey.currentState?.hitTest(globalPosition) ?? false;

  // -- 查词 --

  /// 词边界：词典自己的分词规则。
  ///
  /// 不能用平台 ICU 边界——它会把 `co-op` 断成 `co`/`-`/`op`、`e.g.` 断成
  /// `e`/`.`/`g`，导致高亮的词、面板查询的词、两个收藏入口存的词互不一致。
  /// 命中后两端剥掉标点（`dog.` → `dog`，`dogs'` 的所有格撇号保留）。
  TextRange? _wordRangeAt(int charOffset) {
    _ensureTokens();
    final index = wordTokenAtChar(_tokens, charOffset);
    if (index < 0) return null;
    final token = _tokens[index];
    final trimmed = trimSavedRange(_fullText, token.start, token.end);
    if (trimmed == null) return null;
    final (start, end) = trimmed;
    return TextRange(start: start, end: end);
  }

  void _handleSelectionCommitted(String selectedText) {
    if (!hasDictionaryLookupContent(selectedText)) {
      _selectableKey.currentState?.endSession();
      return;
    }
    DictionaryPanelHost.of(context)
        .show(widget.origin.queryFor(selectedText), owner: this);
  }

  void _handleSessionEnded() {
    _host?.closeIfOwnedBy(this);
  }

  // -- 操作条动作 --

  List<SelectionToolbarAction> _buildActions(String selectedText) {
    if (selectedText.isEmpty) return const [];
    final l10n = AppLocalizations.of(context)!;
    final normalized = normalizeWord(selectedText);
    final isSaved = _savedWordTexts.contains(normalized);
    final aiEnabled = shouldShowAiChatAssistantEntry(
      chatbotEnabled: kChatbotEnabled,
      remoteEnabled: ref.read(
        remoteFeatureEnabledProvider(RemoteFeature.aiChatAssistant),
      ),
    );
    return [
      SelectionToolbarAction(
        label: l10n.chatCopy,
        onPressed: () => _handleCopy(selectedText),
      ),
      if (normalized.isNotEmpty)
        SelectionToolbarAction(
          label: isSaved
              ? l10n.favoritesUnsaveVocabulary
              : l10n.favoritesSaveVocabulary,
          onPressed: () => unawaited(
            _handleToggleSave(
              normalized,
              displayText: normalizeDictionaryQueryForPrompt(selectedText),
              currentlySaved: isSaved,
            ),
          ),
        ),
      if (aiEnabled)
        SelectionToolbarAction(
          label: l10n.chatFollowUp,
          onPressed: () => _handleAskAi(selectedText),
        ),
    ];
  }

  void _handleCopy(String selectedText) {
    if (selectedText.isNotEmpty) {
      unawaited(Clipboard.setData(ClipboardData(text: selectedText)));
    }
    // 复制是显式结束查词的动作：清选区并关面板。
    _selectableKey.currentState?.endSession();
  }

  /// 把选区按现有词汇规则收藏或取消收藏，并保留选区与查词面板。
  ///
  /// 收藏状态由 `saved_words` 的流式 Provider 同步到词典面板、正文收藏标记
  /// 和收藏页；来源信息与词典面板收藏入口保持完全一致。选区是本组件自有 state，
  /// 收藏流重建正文 span 不会影响它——不需要任何选区恢复逻辑。
  Future<void> _handleToggleSave(
    String word, {
    required String displayText,
    required bool currentlySaved,
  }) async {
    final notifier = ref.read(savedWordListProvider.notifier);
    try {
      if (currentlySaved) {
        await notifier.removeWord(word);
      } else {
        if (!await ensureSignedInForFavorite(context: context, ref: ref)) {
          return;
        }
        await notifier.saveWord(
          word: word,
          displayText: displayText,
          audioItemId: widget.origin.audioItemId,
          sentenceText: widget.origin.sentenceText,
          sentenceStartMs: widget.origin.sentenceStartMs,
          sentenceEndMs: widget.origin.sentenceEndMs,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('[SelectableSentenceText] 收藏选区失败: $error\n$stackTrace');
    }
  }

  /// 关闭选区与词典后打开同一句子的聊天会话，并把选中文字放入引用待发送区。
  void _handleAskAi(String selectedText) {
    final trimmed = selectedText.trim();
    if (trimmed.isEmpty) return;
    final sourceSentence = widget.origin.sentenceText;
    final sentenceText = sourceSentence == null || sourceSentence.trim().isEmpty
        ? _fullText
        : sourceSentence;
    _selectableKey.currentState?.endSession();
    unawaited(
      showSentenceChatbotSheet(
        context: context,
        ref: ref,
        target: SentenceChatTarget(
          text: sentenceText,
          audioItemId: widget.origin.audioItemId,
          sentenceIndex: widget.origin.sentenceIndex,
          sentenceStartMs: widget.origin.sentenceStartMs,
          sentenceEndMs: widget.origin.sentenceEndMs,
        ),
        initialQuote: trimmed,
      ),
    );
  }

  // -- 构建 --

  /// 收藏标记掩码：(文本, 索引) 不变时复用缓存，变化时重算命中区间
  List<bool> _ensureSavedMask(SavedTextIndex index) {
    final text = _fullText;
    if (_savedMaskText == text && identical(_savedMaskIndex, index)) {
      return _savedMask;
    }
    final ranges = savedCharRanges(text, _tokens, index);
    final mask = ranges.isEmpty
        ? const <bool>[]
        : charMaskFromRanges(text.length, ranges);
    _savedMask = mask;
    _savedMaskText = text;
    _savedMaskIndex = index;
    return mask;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    _ensureTokens();
    // 单词收藏集合同时供选区操作条判断“收藏 / 取消收藏”。
    _savedWordTexts =
        ref.watch(savedWordTextsProvider).value ?? const <String>{};
    // 收藏索引流式监听：加载中/降级（测试环境无 DB）时为空索引 = 无标记
    final savedMask = _ensureSavedMask(ref.watch(savedTextIndexProvider));
    // 学习内容字号偏好：在进入选区组件前缩放，几何与命中测试随样式一致
    final baseStyle = widget.style;
    final textStyle = baseStyle == null
        ? null
        : ref.watch(subtitleTextPrefsProvider).applyTo(baseStyle);
    return Listener(
      onPointerDown: widget.onContextMenuRequested == null
          ? null
          : (event) {
              if (!_supportsDesktopContextMenu ||
                  event.kind != PointerDeviceKind.mouse ||
                  event.buttons & kSecondaryMouseButton == 0) {
                return;
              }
              _selectableKey.currentState?.endSession();
              widget.onContextMenuRequested!(event.position);
            },
      child: PlatformTextSelectionStyle(
        child: AppSelectableText(
          key: _selectableKey,
          text: _fullText,
          style: textStyle,
          wordRange: _wordRangeAt,
          spanBuilder: (_) => _buildSpans(theme, savedMask),
          actionsBuilder: _buildActions,
          onBeforeSelectionCommitted: widget.onBeforeLookup,
          onSelectionCommitted: _handleSelectionCommitted,
          onSessionEnded: _handleSessionEnded,
          // 操作条由页面级宿主渲染（层序：正文 → 屏障 → 操作条 → 面板）。
          onShowToolbar: (request) => _host?.showSelectionToolbar(request),
          // owner 由内核给出：组件卸载后（切句、退页）也要能收掉自己的操作条，
          // 不能依赖 currentState。
          onHideToolbar: (owner) => _host?.hideSelectionToolbar(owner),
        ),
      ),
    );
  }

  bool get _supportsDesktopContextMenu => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    _ => false,
  };

  /// 逐 token 构建 span：评分片段染文字色，收藏命中加点状下划线。
  ///
  /// 收藏标记按 [savedMask] 的逐字符边界切分 token（如 "dog." 只给 "dog"
  /// 加下划线、句号不加），下划线颜色沿用「橙色 = 收藏」视觉语言（与意群
  /// 收藏色系一致），必须显式设 decorationColor（默认会跟随文字色）。
  List<InlineSpan> _buildSpans(ThemeData theme, List<bool> savedMask) {
    final savedColor = AppTheme.savedTextMarkColor(theme.brightness);
    final colorAt = _segmentColorLookup();
    final text = _fullText;
    final spans = <InlineSpan>[];
    final nounArticles =
        ref.watch(sentenceNounArticlesProvider(text)).value ??
        const <String, String>{};
    final grammarColors = _buildGrammarColors(text, nounArticles: nounArticles);
    var wordIndex = 0;
    for (var tokenIndex = 0; tokenIndex < _tokens.length; tokenIndex++) {
      final t = _tokens[tokenIndex];
      // token 颜色按其起点判定（与旧版整 token 染色一致），
      // 收藏掩码只切分下划线子段，不改变染色粒度
      final color = colorAt(t.start) ?? grammarColors[tokenIndex];
      final isActiveWord = t.isWord && wordIndex == widget.activeWordIndex;
      if (t.isWord) wordIndex++;
      for (final (subStart, subEnd, saved) in splitByMask(
        t.start,
        t.end,
        savedMask,
      )) {
        final style = TextStyle(
          color: color,
          backgroundColor: isActiveWord
              ? AppTheme.wordHighlightBackgroundColor(theme.colorScheme)
              : null,
          decoration: saved ? TextDecoration.underline : null,
          decorationStyle: saved ? TextDecorationStyle.dotted : null,
          decorationColor: saved ? savedColor : null,
          decorationThickness: saved ? 2 : null,
        );
        for (final (start, end, extra) in _splitByStyledRanges(
          subStart,
          subEnd,
        )) {
          spans.add(
            TextSpan(
              text: text.substring(start, end),
              style: extra == null ? style : style.merge(extra),
            ),
          );
        }
      }
    }
    return spans;
  }

  /// 按 [SelectableSentenceText.styledRanges] 的边界切分一段文字。
  Iterable<(int, int, TextStyle?)> _splitByStyledRanges(
    int start,
    int end,
  ) sync* {
    var cursor = start;
    for (final range in widget.styledRanges) {
      if (range.end <= cursor) continue;
      if (range.start >= end) break;
      if (range.start > cursor) yield (cursor, range.start, null);
      final from = math.max(cursor, range.start);
      final to = math.min(end, range.end);
      yield (from, to, range.style);
      cursor = to;
    }
    if (cursor < end) yield (cursor, end, null);
  }

  /// 定冠词形式表。**不能**直接按形式映射性别：
  /// der 还是 Dativ/Genitiv 阴性「der Frau」；den 还是 Dativ 复数「den Kindern」；
  /// dem/des 是阳/中同形；die 是阴/复数同形。必须结合格提示（见
  /// `_definiteArticleGenderColor`），判不出性别就不染色。
  static const Set<String> _definiteArticles = {
    'der', 'den', 'dem', 'des', 'die', 'das',
  };

  /// 固定支配格的介词 → 格；in/an/auf/über… 双格介词不给提示（拿不准按无提示）。
  static const Map<String, String> _prepositionCases = {
    'mit': 'dat', 'nach': 'dat', 'aus': 'dat', 'zu': 'dat', 'von': 'dat',
    'bei': 'dat', 'seit': 'dat', 'außer': 'dat', 'gegenüber': 'dat',
    'entgegen': 'dat', 'gemäß': 'dat', 'zufolge': 'dat',
    'durch': 'akk', 'für': 'akk', 'gegen': 'akk', 'ohne': 'akk', 'um': 'akk',
    'bis': 'akk', 'entlang': 'akk',
    'wegen': 'gen', 'während': 'gen', 'trotz': 'gen', 'statt': 'gen',
    'anstatt': 'gen', 'innerhalb': 'gen', 'außerhalb': 'gen',
    'aufgrund': 'gen', 'infolge': 'gen',
  };

  /// 定冠词 + 已知格 → 性别色；判不出性别返回 null（宁可不涂，也不涂错）。
  static Color? _definiteArticleGenderColor(String article, String? caseHint) {
    switch (article) {
      case 'das':
        return _genderNeuter; // Nom/Akk 中性（不作冠词时是关系代词，无性别）
      case 'die':
        return _genderFeminine; // Nom/Akk 阴性或复数，沿用「复数按阴性红」约定
      case 'der':
        // Nom 阳性；介词后 Dat/Gen 则是阴性（der Frau / der Frauen）。
        return caseHint == 'dat' || caseHint == 'gen'
            ? _genderFeminine
            : _genderMasculine;
      case 'den':
        // Akk 阳性；Dat 复数（den Kindern）判不出性别。
        return caseHint == 'dat' ? null : _genderMasculine;
      case 'dem':
      case 'des':
        // Dat 阳/中同形、Gen 阳/中同形：只看冠词判不出性别。
        return null;
    }
    return null;
  }

  /// 原始冠词（der/die/das）→ 性别色；无法确认返回 null。
  static Color? _genderColorForBaseArticle(String? artikel) {
    switch (artikel?.trim().toLowerCase()) {
      case 'der':
        return _genderMasculine;
      case 'die':
        return _genderFeminine;
      case 'das':
        return _genderNeuter;
      default:
        return null;
    }
  }

  /// 取词形（去掉标点/引号）后查词典冠词色。
  static Color? _dictionaryColorForWord(
    String raw,
    Map<String, String> nounArticles,
  ) {
    if (nounArticles.isEmpty) return null;
    final cleaned = raw.replaceAll(RegExp(r'[^A-Za-zÄÖÜäöüß-]'), '');
    if (cleaned.isEmpty) return null;
    return _genderColorForBaseArticle(nounArticles[cleaned]);
  }

  /// 定冠词后看下 1-3 个词（如「der großen Frau」跳过形容词），
  /// 若名词在词典缓存的原始冠词里，返回它的性别色。
  Color? _nextNounDictionaryColor(
    int tokenIndex,
    String text,
    Map<String, String> nounArticles,
  ) {
    if (nounArticles.isEmpty) return null;
    var seenWords = 0;
    for (var j = tokenIndex + 1; j < _tokens.length; j++) {
      final token = _tokens[j];
      final raw = text.substring(token.start, token.end);
      if (!token.isWord) {
        if (RegExp(r'^[,.;:!?。，；]$').hasMatch(raw)) break; // 断句
        continue;
      }
      if (++seenWords > 3) break;
      final color = _dictionaryColorForWord(raw, nounArticles);
      if (color != null) return color;
    }
    return null;
  }

  /// 不定冠词/否定冠词/物主冠词：性别有歧义（ein 可阳可中），统一灰色。
  static const Set<String> _indefiniteArticles = {
    'ein', 'eine', 'einen', 'einem', 'einer', 'eines',
    'kein', 'keine', 'keinen', 'keinem', 'keiner', 'keines',
    'mein', 'meine', 'meinen', 'meinem', 'meiner', 'meines',
    'dein', 'deine', 'deinen', 'deinem', 'deiner', 'deines',
    'sein', 'seine', 'seinen', 'seinem', 'seiner', 'seines',
    'ihr', 'ihre', 'ihren', 'ihrem', 'ihrer', 'ihres',
    'unser', 'unsere', 'unseren', 'unserem', 'unserer', 'unseres',
    'euer', 'eure', 'euren', 'eurem', 'eurer', 'eures',
  };

  static const Color _genderMasculine = Color(0xFF2F6FEB);
  static const Color _genderFeminine = Color(0xFFD14343);
  static const Color _genderNeuter = Color(0xFF2E9B51);
  static const Color _indefiniteColor = Color(0xFF8A8F98);
  static const Color _separableVerbColor = Color(0xFF8E44AD);

  /// 可分动词：前缀词 → 可搭配的动词变位形式（小写）。
  ///
  /// 只收高频词且必须「动词在前、前缀在句末/标点前」成对命中；
  /// 不靠裸前缀字符串上色，避免把 `auf dem Tisch` 里的介词 auf 涂错。
  static const Map<String, Set<String>> _separableVerbPrefixes = {
    'auf': {
      'stehe', 'stehst', 'steht', 'stehen', 'stand', 'standen',
      'mache', 'machst', 'macht', 'machen',
      'räume', 'räumst', 'räumt', 'räumen',
      'wache', 'wachst', 'wacht', 'wachen',
      'schreibe', 'schreibst', 'schreibt', 'schreiben',
      'passe', 'passt', 'passen',
      'höre', 'hörst', 'hört', 'hören',
      'esse', 'isst', 'essen',
      'gebe', 'gibst', 'gibt', 'geben',
      'suche', 'suchst', 'sucht', 'suchen',
    },
    'an': {
      'fange', 'fängst', 'fängt', 'fangen', 'fing', 'fingen',
      'rufe', 'rufst', 'ruft', 'rufen', 'rief', 'riefen',
      'ziehe', 'ziehst', 'zieht', 'ziehen', 'zog', 'zogen',
      'mache', 'machst', 'macht', 'machen',
      'schaue', 'schaust', 'schaut', 'schauen',
      'komme', 'kommst', 'kommt', 'kommen',
    },
    'aus': {
      'sehe', 'siehst', 'sieht', 'sehen', 'sah', 'sahen',
      'gehe', 'gehst', 'geht', 'gehen', 'ging', 'gingen',
      'mache', 'machst', 'macht', 'machen',
      'steige', 'steigst', 'steigt', 'steigen', 'stieg',
      'trinke', 'trinkst', 'trinkt', 'trinken',
      'ziehe', 'ziehst', 'zieht', 'ziehen', 'zog', 'zogen',
      'schalte', 'schaltest', 'schaltet', 'schalten',
      'spreche', 'sprichst', 'spricht', 'sprechen', 'sprach',
    },
    'ein': {
      'kaufe', 'kaufst', 'kauft', 'kaufen',
      'lade', 'lädst', 'lädt', 'laden', 'lud',
      'schlafe', 'schläfst', 'schläft', 'schlafen', 'schlief',
      'steige', 'steigst', 'steigt', 'steigen', 'stieg',
      'schalte', 'schaltest', 'schaltet', 'schalten',
      'packe', 'packst', 'packt', 'packen',
    },
    'mit': {
      'komme', 'kommst', 'kommt', 'kommen', 'kam', 'kamen',
      'nehme', 'nimmst', 'nimmt', 'nehmen', 'nahm', 'nahmen',
      'mache', 'machst', 'macht', 'machen',
      'bringe', 'bringst', 'bringt', 'bringen', 'brachte',
      'spiele', 'spielst', 'spielt', 'spielen',
      'fahre', 'fährst', 'fährt', 'fahren', 'fuhr',
      'gehe', 'gehst', 'geht', 'gehen', 'ging',
    },
    'zu': {
      'mache', 'machst', 'macht', 'machen',
      'höre', 'hörst', 'hört', 'hören',
      'rufe', 'rufst', 'ruft', 'rufen',
      'sehe', 'siehst', 'sieht', 'sehen',
      'stimme', 'stimmst', 'stimmt', 'stimmen', 'stimmte',
      'greife', 'greifst', 'greift', 'greifen',
    },
    'ab': {
      'fahre', 'fährst', 'fährt', 'fahren', 'fuhr',
      'hole', 'holst', 'holt', 'holen', 'holte',
      'nehme', 'nimmst', 'nimmt', 'nehmen', 'nahm',
      'lege', 'legst', 'legt', 'legen',
      'schließe', 'schließt', 'schließen', 'schloss',
      'gebe', 'gibst', 'gibt', 'geben', 'gab',
    },
    'bei': {
      'bringe', 'bringst', 'bringt', 'bringen',
      'trage', 'trägst', 'trägt', 'tragen',
      'trete', 'trittst', 'tritt', 'treten',
    },
    'vor': {
      'bereite', 'bereitest', 'bereitet', 'bereiten',
      'stelle', 'stellst', 'stellt', 'stellen',
      'lese', 'liest', 'lest', 'lesen', 'las',
      'schlage', 'schlägst', 'schlägt', 'schlagen', 'schlug',
    },
    'nach': {
      'denke', 'denkst', 'denkt', 'denken', 'dachte', 'dachten',
      'schaue', 'schaust', 'schaut', 'schauen',
      'gehe', 'gehst', 'geht', 'gehen',
    },
    'weg': {
      'gehe', 'gehst', 'geht', 'gehen',
      'lasse', 'lässt', 'lassen', 'ließ',
      'werfe', 'wirfst', 'wirft', 'werfen', 'warf',
      'nehme', 'nimmst', 'nimmt', 'nehmen',
    },
    'teil': {
      'nehme', 'nimmst', 'nimmt', 'nehmen', 'nahm', 'nahmen',
    },
    'zurück': {
      'komme', 'kommst', 'kommt', 'kommen', 'kam', 'kamen',
      'gehe', 'gehst', 'geht', 'gehen', 'ging',
      'kehre', 'kehrst', 'kehrt', 'kehren',
      'bringe', 'bringst', 'bringt', 'bringen',
      'rufe', 'rufst', 'ruft', 'rufen',
      'ziehe', 'ziehst', 'zieht', 'ziehen',
    },
    'zusammen': {
      'arbeite', 'arbeitest', 'arbeitet', 'arbeiten',
      'fasse', 'fasst', 'fassen',
      'setze', 'setzt', 'setzen',
      'lebe', 'lebst', 'lebt', 'leben',
      'komme', 'kommst', 'kommt', 'kommen',
    },
    'fern': {
      'sehe', 'siehst', 'sieht', 'sehen', 'sah', 'sahen',
    },
    'statt': {
      'finde', 'findest', 'findet', 'finden', 'fand', 'fanden',
    },
    'weiter': {
      'gehe', 'gehst', 'geht', 'gehen',
      'mache', 'machst', 'macht', 'machen',
      'arbeite', 'arbeitest', 'arbeitet', 'arbeiten',
      'komme', 'kommst', 'kommt', 'kommen',
    },
    'klar': {
      'mache', 'machst', 'macht', 'machen',
      'komme', 'kommst', 'kommt', 'kommen',
    },
    'fest': {
      'halte', 'hältst', 'hält', 'halten', 'hielt',
      'stelle', 'stellst', 'stellt', 'stellen',
      'lege', 'legst', 'legt', 'legen',
      'setze', 'setzt', 'setzen',
    },
    'los': {
      'gehe', 'gehst', 'geht', 'gehen',
      'lasse', 'lässt', 'lassen',
      'fahre', 'fährst', 'fährt', 'fahren',
      'komme', 'kommst', 'kommt', 'kommen',
    },
    'her': {
      'komme', 'kommst', 'kommt', 'kommen',
      'stelle', 'stellst', 'stellt', 'stellen',
      'hole', 'holst', 'holt', 'holen',
    },
    'vorbei': {
      'komme', 'kommst', 'kommt', 'kommen',
      'gehe', 'gehst', 'geht', 'gehen',
      'fahre', 'fährst', 'fährt', 'fahren',
    },
  };

  /// 前缀在句末或标点前才认定为可分动词被拆出的前缀；否则只是介词/副词。
  static const Set<String> _clauseBoundaryPunctuation = {
    ',', '.', ';', ':', '!', '?', '。', '，', '；', '！', '？', ')', '）', '»', '"', '”',
  };

  /// 词 token 可能带边缘标点（"auf."、"stehe,"），截出纯词核再匹配。
  static String _wordCore(String raw) {
    var start = 0;
    var end = raw.length;
    while (start < end &&
        _clauseBoundaryPunctuation.contains(raw[start])) {
      start++;
    }
    while (end > start &&
        _clauseBoundaryPunctuation.contains(raw[end - 1])) {
      end--;
    }
    return raw.substring(start, end);
  }

  /// 查可分动词配对，命中则把动词与句末前缀涂成同一色。
  /// 只处理「动词在词序上先出现、前缀在它后面且后面紧接标点/句末」的组合。
  void _applySeparableVerbColors(List<Color?> colors, String text) {
    final wordTokenIndexes = <int>[];
    final wordLowers = <String>[];
    for (var i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      if (!token.isWord) continue;
      final raw = text.substring(token.start, token.end);
      final core = _wordCore(raw).toLowerCase();
      if (core.isEmpty) continue;
      wordTokenIndexes.add(i);
      wordLowers.add(core);
    }
    for (var wi = 0; wi < wordLowers.length; wi++) {
      final verb = wordLowers[wi];
      for (var pi = wi + 1; pi < wordLowers.length; pi++) {
        final prefix = wordLowers[pi];
        final verbs = _separableVerbPrefixes[prefix];
        if (verbs == null || !verbs.contains(verb)) continue;
        final prefixTokenIndex = wordTokenIndexes[pi];
        final prefixRaw = text.substring(
          _tokens[prefixTokenIndex].start,
          _tokens[prefixTokenIndex].end,
        );
        final atClauseEnd = pi == wordLowers.length - 1 ||
            (prefixRaw.isNotEmpty &&
                _clauseBoundaryPunctuation.contains(
                  prefixRaw[prefixRaw.length - 1],
                ));
        if (!atClauseEnd) continue;
        final hit = _separableVerbColor.withValues(alpha: 0.9);
        colors[wordTokenIndexes[wi]] = hit;
        colors[prefixTokenIndex] = hit;
        break;
      }
    }
  }

  /// 逐 token 计算语法颜色。
  ///
  /// 规则：
  /// - 只看定冠词+格提示判性别上色（der/den/dem/des 会随格变义，见
  ///   [_definiteArticleGenderColor]），判不出性别就不上色；
  /// - 判出的性别传给紧随其后的名词（跳过形容词等小写词）；
  /// - 不定/否定/物主冠词灰色（性别有歧义），不传色；
  /// - 其余大写名词用最近一个定冠词的颜色；拿不到性别就不上色；
  /// - 句首词不上色（分不清是名词还是句首大写）；
  /// - 逗号、句号、分号等断句标点清空待继承颜色与格提示。
  List<Color?> _buildGrammarColors(
    String text, {
    Map<String, String> nounArticles = const {},
  }) {
    final colors = List<Color?>.filled(_tokens.length, null);
    Color? pendingNounColor;
    String? caseHint; // 固定介词支配的格：dat/akk/gen；拿不准为 null
    var wordIndex = 0;
    for (var i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      final raw = text.substring(token.start, token.end);
      if (!token.isWord) {
        if (RegExp(r'^[,.;:!?。，；]$').hasMatch(raw)) {
          pendingNounColor = null;
          caseHint = null;
        }
        continue;
      }
      final lower = raw.toLowerCase();
      final isSentenceStart = wordIndex == 0;
      wordIndex++;

      final prepositionCase = _prepositionCases[lower];
      if (prepositionCase != null) {
        caseHint = prepositionCase;
        pendingNounColor = null;
        continue;
      }
      if (_definiteArticles.contains(lower)) {
        final dictionaryColor = _nextNounDictionaryColor(
          i,
          text,
          nounArticles,
        );
        final genderColor =
            dictionaryColor ?? _definiteArticleGenderColor(lower, caseHint);
        caseHint = null;
        if (genderColor == null) {
          pendingNounColor = null;
          continue; // 判不出性别 → 保持默认字色
        }
        colors[i] = genderColor.withValues(alpha: 0.9);
        pendingNounColor = genderColor;
        continue;
      }
      if (_indefiniteArticles.contains(lower)) {
        colors[i] = _indefiniteColor.withValues(alpha: 0.9);
        pendingNounColor = null;
        caseHint = null;
        continue;
      }
      final first = raw.codeUnitAt(0);
      final isUpper =
          (first >= 0x41 && first <= 0x5A) || (first >= 0xC0 && first <= 0xDE);
      if (isUpper && !isSentenceStart) {
        final dictionaryColor = _dictionaryColorForWord(raw, nounArticles);
        // 词典确认过原始冠词时优先词典色（即使冠词判不出性别，如 dem/des/den 复数）；
        // 否则沿用冠词给的 pending 色；仍未知就保持默认字色。
        colors[i] = (dictionaryColor ?? pendingNounColor)?.withValues(
          alpha: 0.9,
        );
        pendingNounColor = null;
        caseHint = null;
      }
    }
    _applySeparableVerbColors(colors, text);
    return colors;
  }

  /// 评分片段颜色查询：字符偏移 → 文字色（无片段时恒 null）
  Color? Function(int) _segmentColorLookup() {
    final segs = widget.highlightedSegments;
    if (segs == null || segs.isEmpty) return (_) => null;
    // 预计算各片段的字符区间（拼接顺序即偏移顺序）
    final ranges = <(int, int, bool)>[];
    var offset = 0;
    for (final s in segs) {
      ranges.add((offset, offset + s.text.length, s.isMatched));
      offset += s.text.length;
    }
    return (charOffset) {
      for (final (start, end, matched) in ranges) {
        if (charOffset >= start && charOffset < end) {
          // 命中片段沿用既有跟读评分绿色
          return matched ? const Color(0xFF2E9B51) : null;
        }
      }
      return null;
    };
  }
}
