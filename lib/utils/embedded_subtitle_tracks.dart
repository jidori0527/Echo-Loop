/// 内嵌字幕轨的共享识别规则：文本编码、德语语言标记与强制字幕判定。
///
/// 自动导入（音频导入）与手动提取（字幕管理）必须使用同一套规则，避免
/// 一边德语优先、一边英语优先。
library;

/// 可直接转成文本 SRT 的字幕编码；图片字幕（PGS/DVD/DVB）不在其中。
const Set<String> textSubtitleCodecs = {
  'subrip',
  'srt',
  'ass',
  'ssa',
  'webvtt',
  'mov_text',
  'text',
  'microdvd',
  'subviewer',
  'subviewer1',
  'sami',
  'realtext',
  'jacosub',
  'mpl2',
  'pjs',
  'vplayer',
  'stl',
};

/// 判断字幕编码是否属于文本字幕（可无损转 SRT）。
bool isTextSubtitleCodec(String codec) =>
    textSubtitleCodecs.contains(codec.trim().toLowerCase());

/// 德语语言标记（ISO 639-2/B `ger`、639-2/T `deu`、639-1 `de`）。
const Set<String> _germanLanguageCodes = {'de', 'deu', 'ger'};

/// 判断流标签里的语言代码是否为德语。
///
/// 大小写不敏感，兼容 `de-DE` / `de_AT` 等地区变体：`de`、`deu`、`ger`、
/// `de-AT`、`de-CH` 均识别为德语。
bool isGermanLanguageCode(String? language) {
  final normalized = language?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) return false;
  if (_germanLanguageCodes.contains(normalized)) return true;
  final primary = normalized.split(RegExp(r'[-_]')).first;
  return _germanLanguageCodes.contains(primary);
}

/// ffprobe 的 disposition 是否标记为强制字幕。
///
/// 强制字幕通常只覆盖外语对白或屏幕文字，不能当作整片字幕自动套用。
bool isForcedSubtitleDisposition(Object? disposition) {
  if (disposition is! Map) return false;
  final forced = disposition['forced'];
  return forced == 1 || forced == true || forced == '1';
}
