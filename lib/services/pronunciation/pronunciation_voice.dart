/// 发音音频的音色键与 CDN 资格判定。
///
/// 存量 CDN 音频（`/words/<locale>/`、`/sentences/<locale>/`）都是默认音色
/// （de1）合成的，文件名只由文本哈希决定、不含音色。用户切到 de2 等音色后
/// 若继续命中旧缓存/共享 CDN，就会一直听到旧声音；非默认音色的音频必须按
/// 音色分目录缓存，并跳过共享 CDN。
const String kDefaultPronunciationVoice = 'de1';

/// 把用户所选音色规范成缓存键（空值 / null → 默认音色）。
String pronunciationVoiceKey(String? voice) {
  final normalized = (voice ?? '').trim().toLowerCase();
  return normalized.isEmpty ? kDefaultPronunciationVoice : normalized;
}

/// 音色选择只对德语生效（其他语言的旧行为不变）。
bool isGermanLocale(String locale) => locale.toLowerCase().startsWith('de');

/// 只有默认音色可以直接使用共享 CDN 存量音频；非德语沿用旧行为。
bool isDefaultPronunciationVoice(String? voice) =>
    pronunciationVoiceKey(voice) == kDefaultPronunciationVoice;

/// 该语言 + 音色能否命中共享 CDN（默认音色 de1 或非德语）。
bool usesSharedPronunciationCdn(String locale, String? voice) =>
    !isGermanLocale(locale) || isDefaultPronunciationVoice(voice);
