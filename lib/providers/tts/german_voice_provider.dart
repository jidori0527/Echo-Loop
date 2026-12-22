/// 德语发音人设置（自建 Fish Audio 网关音色）。
///
/// 上游只留 Edge TTS 且音色写死英文；德语版把音色收成一个 SP 键
/// `fish_tts_voice`，默认 `de1`（教材标准男声），供网关 TTS 与发音按钮共用。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/onboarding_survey/providers/onboarding_survey_provider.dart'
    show sharedPreferencesProvider;
import '../../services/app_logger.dart';

/// 网关可用的德语发音人。
class GermanTtsVoice {
  final String id;
  final String name;
  final String description;

  const GermanTtsVoice({
    required this.id,
    required this.name,
    required this.description,
  });
}

const List<GermanTtsVoice> kGermanVoices = [
  GermanTtsVoice(
    id: 'de1',
    name: '男声 · 清晰朗读 (Vorlesen)',
    description: '推荐：字正腔圆，最接近教材标准录音',
  ),
  GermanTtsVoice(
    id: 'de2',
    name: '女声 · 清亮播读 (Christa)',
    description: '年轻清亮女声，自然流畅',
  ),
  GermanTtsVoice(
    id: 'de3',
    name: '男声 · 专业平稳 (German)',
    description: '成熟稳重男中音，纪录片风格',
  ),
  GermanTtsVoice(
    id: 'de4',
    name: '女声 · 播报清晰 (Ansagestimme)',
    description: '德国电台新闻播报腔',
  ),
  GermanTtsVoice(id: 'de5', name: '中性 · Catrinja', description: '现代德语口语声线'),
  GermanTtsVoice(id: 'de6', name: '女声 · C13', description: '自然德语女声'),
];

const String kFishVoicePrefsKey = 'fish_tts_voice';

/// 当前选中的德语音色（默认 de1）。
final germanTtsVoiceProvider =
    NotifierProvider<GermanTtsVoiceNotifier, String>(
      GermanTtsVoiceNotifier.new,
    );

class GermanTtsVoiceNotifier extends Notifier<String> {
  @override
  String build() {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final stored = prefs.getString(kFishVoicePrefsKey);
      if (stored != null && stored.isNotEmpty) return stored;
    } catch (_) {}
    return 'de1';
  }

  Future<void> select(String voiceId) async {
    if (state == voiceId) return;
    state = voiceId;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kFishVoicePrefsKey, voiceId);
    } catch (e) {
      AppLogger.log('GermanTtsVoice', '写 SP 失败: $e');
    }
  }
}
