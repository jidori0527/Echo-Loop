// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get about => '关于';

  @override
  String get account => '账户';

  @override
  String get activityCalendar => '学习日历';

  @override
  String get activityDayCheckedInSemantics => '，已完成每日目标';

  @override
  String get activityLegendCheckedIn => '已完成每日目标';

  @override
  String get add => '添加';

  @override
  String get addAudio => '添加音频';

  @override
  String get addAudioFailed => '添加音频失败';

  @override
  String get addAudioToCollection => '添加音频或视频';

  @override
  String get addBookmark => '添加收藏';

  @override
  String get addSubtitle => '添加字幕';

  @override
  String get addToMyCollections => '添加到我的合集';

  @override
  String get added => '添加于';

  @override
  String addedOn(String date) {
    return '添加于：$date';
  }

  @override
  String get aiAnalysis => '解析';

  @override
  String get aiAnalysisFailed => '解析失败，请重试';

  @override
  String get aiGrammar => '语法';

  @override
  String get aiListening => '听力提示';

  @override
  String get aiLoadFailed => '加载失败，点击重试';

  @override
  String get aiNoAnalysis => '暂无 AI 解析';

  @override
  String get aiQuotaExceededDismiss => '知道了';

  @override
  String get aiQuotaExceededGenericTitle => 'AI 积分不足';

  @override
  String get aiQuotaExceededMessage =>
      '免费 AI 额度已用完。额度重置后可继续使用，或在 AI 设置中填写自备 API Key。';

  @override
  String get aiQuotaFeatureAnalysis => 'AI 句子解析';

  @override
  String get aiQuotaFeatureChat => 'AI 助手';

  @override
  String get aiQuotaFeatureDisabledMessage => '此功能暂不可用。';

  @override
  String get aiQuotaFeatureDisabledTitle => '该 AI 功能当前已关闭';

  @override
  String get aiQuotaFeatureListenRepeat => '云端识别';

  @override
  String get aiQuotaFeatureRetellReview => 'AI 复述评估';

  @override
  String get aiQuotaFeatureSenseGroup => 'AI 句子意群拆分';

  @override
  String get aiQuotaFeatureTranscription => 'AI 转录';

  @override
  String get aiQuotaFeatureTranslation => 'AI 翻译';

  @override
  String get aiQuotaFeatureWordAnalysis => 'AI 词汇解析';

  @override
  String aiQuotaPaidResetMessage(String resetDate) {
    return 'AI 辅助已暂时停用，将于 $resetDate 自动恢复。';
  }

  @override
  String get aiQuotaUnsupportedGenericTitle => '此 AI 功能暂不可用';

  @override
  String get aiQuotaUnsupportedMessage => '当前版本暂不支持此 AI 功能。';

  @override
  String aiQuotaUnsupportedTitle(String feature) {
    return '$feature 暂不可用';
  }

  @override
  String get aiRetry => '重试';

  @override
  String get aiSignInRequired => '登录后可使用 AI 词典';

  @override
  String get aiTranscription => '云端转录';

  @override
  String get aiTranscriptionSubtitle => '精度高，速度快，需联网登录';

  @override
  String get aiTranslation => '翻译';

  @override
  String get aiTranslationFailed => '翻译失败，请重试';

  @override
  String get aiVocabulary => '重点词汇';

  @override
  String get allDoneHint => '做得不错，稍后回来复习吧。';

  @override
  String get allDoneTitle => '今日任务完成！';

  @override
  String get alreadyLatest => '已是最新版本';

  @override
  String get alreadyTranscribedWithOption => '已使用该选项转录';

  @override
  String get annotationBtnAnalysis => '解析';

  @override
  String get annotationBtnSenseGroup => '意群';

  @override
  String get annotationBtnSenseGroupFine => '小意群';

  @override
  String get annotationBtnSenseGroupMedium => '大意群';

  @override
  String get annotationBtnTranslation => '翻译';

  @override
  String get appearance => '外观与音效';

  @override
  String get audioClipboardNoValidLink => '剪切板中没有可用链接';

  @override
  String get audioContentDamagedWarning => '音频异常';

  @override
  String get audioContentSilentWarning => '疑似静音音频';

  @override
  String audioCount(int count) {
    return '$count 个素材';
  }

  @override
  String get audioDetailDescription => '简介';

  @override
  String get audioDetailNoDescription => '暂无简介';

  @override
  String get audioDetailTitle => '文件详情';

  @override
  String get audioDownloadFailed => '下载音频失败';

  @override
  String get audioDownloadInProgress => '正在下载';

  @override
  String get audioDownloading => '下载中';

  @override
  String audioDuration(String duration) {
    return '时长：$duration';
  }

  @override
  String get audioErrorFolderEmptyTitle => '文件夹中没有音频';

  @override
  String get audioErrorGenericTitle => '添加音频失败';

  @override
  String get audioErrorNoAudioTitle => '未选择音频文件';

  @override
  String get audioErrorUnsupportedTitle => '不支持的音频格式';

  @override
  String get audioFileNotFound => '音频文件未找到。文件可能已被删除。';

  @override
  String get audioFolderNoAudioFiles => '无法读取该文件夹，或其中没有可导入的音频文件。';

  @override
  String audioFolderTooManyFiles(int count, int limit) {
    return '文件夹内有 $count 个音频文件，超过单次 $limit 个的上限，请分批导入。';
  }

  @override
  String get audioImportCanceled => '已取消音频导入';

  @override
  String get audioImportComplete => '导入完成';

  @override
  String audioImportedCount(int count) {
    return '成功导入 $count 个素材';
  }

  @override
  String audioImportedWithSubtitleCount(int count) {
    return '其中 $count 个包含字幕';
  }

  @override
  String get audioMenuExport => '导出';

  @override
  String get audioMenuMoreActions => '更多';

  @override
  String get audioName => '音频名称';

  @override
  String get audioNoAudioSelected =>
      '字幕需要和音频一起导入，请把音频文件也选上：MP3、WAV、M4A、AAC、FLAC、OPUS、OGG。';

  @override
  String get audioNotDownloaded => '未下载';

  @override
  String get audioReviewReminderDescription => '到复习时间时通知你，帮你保持复习节奏';

  @override
  String get audioReviewReminderSection => '音频复习提醒';

  @override
  String get audioReviewReminderToggle => '音频到期提醒';

  @override
  String get audioTab => '音频';

  @override
  String audioUnsupportedFormat(String ext) {
    return '不支持的音频格式：$ext。仅支持 MP3、WAV、M4A、AAC、FLAC、OPUS、OGG。';
  }

  @override
  String get audioUrlDuplicate => '已存在同名音频';

  @override
  String get audioUrlHint => 'https://example.com/audio.mp3';

  @override
  String get audioUrlInvalid => '请输入有效的音频链接';

  @override
  String get audioUrlLabel => '音频链接';

  @override
  String get audioUrlNotDirectAudio => '该链接不是可直接下载的音频文件';

  @override
  String get audioUrlUnsupported => '链接不是支持的音频格式';

  @override
  String get authSignInButton => '登录';

  @override
  String get autoMergeShortSentences => '合并短句';

  @override
  String get autoMergeShortSentencesHint => '目标 3-7 秒';

  @override
  String get autoPlayRetellRecordingSubtitle => '复述结束后自动回听自己的录音，用于对照和纠音';

  @override
  String get autoPlayRetellRecordingToggle => '自动播放复述录音';

  @override
  String get autoSaveOnUnclearSubtitle => '精听时点击「听不太懂」，自动把该句加入收藏';

  @override
  String get autoSaveOnUnclearToggle => '听不懂时自动收藏';

  @override
  String get autoShowAiAnalysisToggle => 'AI 解析';

  @override
  String get autoShowAiExplanationSubtitle => '进入句子讲解时自动显示选中的 AI 辅助内容';

  @override
  String get autoShowAiExplanationToggle => '自动显示 AI 讲解';

  @override
  String get autoShowAiSenseGroupsToggle => 'AI 意群分割';

  @override
  String get autoShowAiTranslationToggle => 'AI 翻译';

  @override
  String get autoShowDailyShareSubtitle => '完成每日目标后，返回学习页时自动展示卡片';

  @override
  String get autoShowDailyShareToggle => '自动显示今日一刻';

  @override
  String get autoSkipRetellSubtitle => '学习计划遇到复述任务时自动跳过';

  @override
  String get autoSkipRetellToggle => '自动跳过复述';

  @override
  String availableInDays(int count) {
    return '$count 天后';
  }

  @override
  String availableInHours(int count) {
    return '$count 小时后';
  }

  @override
  String get back => '返回';

  @override
  String get backgroundDownloadCompleteTitle => '下载完成';

  @override
  String get backgroundDownloadFailedTitle => '下载失败';

  @override
  String get backgroundDownloadRunningTitle => '正在下载';

  @override
  String get blindListenAppBarTitle => '全文盲听';

  @override
  String blindListenBriefingReviewSubtitle(int round) {
    return '第$round轮复习 - 全文盲听';
  }

  @override
  String get blindListenBriefingSubtitle => '首次学习 - 全文盲听';

  @override
  String get blindListenBriefingTip => '挑战盲听全文，尝试抓住大意';

  @override
  String get blindListenBriefingTitle => '全文盲听';

  @override
  String get blindListenComplete => '盲听完成';

  @override
  String get blindListenControlModeAutoDesc => '自动重复、自动停顿、自动下一段';

  @override
  String get blindListenControlModeManualDesc => '手动重听、手动下一段';

  @override
  String get blindListenDisplayHideAll => '隐藏字幕';

  @override
  String get blindListenListeningHint => '认真听...';

  @override
  String get blindListenNoParagraph => '不分段';

  @override
  String blindListenParagraphCount(int count) {
    return '$count 个段落';
  }

  @override
  String blindListenPassInfo(int count) {
    return '已听 $count 遍';
  }

  @override
  String get blindListenPauseBetween => '段间停顿';

  @override
  String get blindListenPreListenHint => '先听再回忆';

  @override
  String get blindListenRecallHint => '回想刚才听到的内容';

  @override
  String get blindListenSettingsTitle => '盲听设置';

  @override
  String get blindListenTargetDuration => '段落时长';

  @override
  String get bookmarkReviewAudioSkipped => '音频不可用，跳过该句';

  @override
  String get bookmarkReviewComplete => '复习完成';

  @override
  String get bookmarkReviewCompleted => '全部完成！';

  @override
  String bookmarkReviewDueCount(int count) {
    return '待复习 $count 个';
  }

  @override
  String bookmarkReviewFromAudio(String name) {
    return '来自：$name';
  }

  @override
  String get bookmarkReviewListenPrompt => '点按可从头重播';

  @override
  String get bookmarkReviewLoadingAudio => '正在加载音频…';

  @override
  String get bookmarkReviewNothingToReview => '暂无待复习内容';

  @override
  String get bookmarkReviewOrder => '复习顺序';

  @override
  String get bookmarkReviewOrderDueAt => '最早到期优先';

  @override
  String get bookmarkReviewOrderRandom => '随机';

  @override
  String get bookmarkReviewOrderSmart => '自动';

  @override
  String get bookmarkReviewPlayOriginal => '再听一遍';

  @override
  String get bookmarkReviewPlaying => '正在播放';

  @override
  String get bookmarkReviewRatingAgain => '听不懂';

  @override
  String get bookmarkReviewRatingEasy => '轻松听懂';

  @override
  String get bookmarkReviewRatingGood => '听懂了';

  @override
  String get bookmarkReviewReadyTitle => '查看答案';

  @override
  String get bookmarkReviewSettingsTitle => '复习设置';

  @override
  String get bookmarkReviewShowNextReviewTime => '显示下次复习时间';

  @override
  String get bookmarkReviewShowVideo => '显示视频画面';

  @override
  String get bookmarkReviewStart => '开始复习';

  @override
  String get bookmarkReviewTapReplay => '听一遍，想一想';

  @override
  String get bookmarkReviewTapRetry => '点按重试';

  @override
  String get bookmarkReviewTitle => '收藏句复习';

  @override
  String get bookmarkReviewUnsave => '取消收藏';

  @override
  String get bookmarkReviewUnsaveFailed => '取消收藏失败，请重试。';

  @override
  String get bookmarked => '收藏';

  @override
  String get bookmarksEmptyReturned => '已无收藏句子，已切回全文';

  @override
  String get cancel => '取消';

  @override
  String get cancelDownload => '取消下载';

  @override
  String get cancelImport => '取消导入';

  @override
  String get cancelingImport => '正在取消导入…';

  @override
  String get chartLegendListening => '听';

  @override
  String get chartLegendOther => '其它';

  @override
  String get chartLegendOtherHint => '思考、停顿等';

  @override
  String get chartLegendSpeaking => '说';

  @override
  String get chatClear => '清空对话';

  @override
  String chatContextLabel(String summary) {
    return '正在讨论：$summary';
  }

  @override
  String get chatCopied => '已复制';

  @override
  String get chatCopy => '复制';

  @override
  String get chatEdit => '编辑';

  @override
  String get chatEditTitle => '编辑消息';

  @override
  String get chatErrorGenerate => '生成失败，点击重试。';

  @override
  String get chatFollowUp => '问 AI';

  @override
  String get chatFollowUpExample => '举个例子';

  @override
  String get chatFollowUpExplain => '详细解释';

  @override
  String get chatFollowUpInstruction => '请仅根据下方引用的内容回答问题。';

  @override
  String get chatFollowUpTranslate => '翻译';

  @override
  String get chatInputPlaceholder => '有问题尽管问…';

  @override
  String get chatNewChat => '新建会话';

  @override
  String get chatOpenTooltip => '问 AI';

  @override
  String get chatQuoteRemove => '移除引用';

  @override
  String get chatRegenerate => '重新生成';

  @override
  String get chatScrollToBottom => '回到底部';

  @override
  String get chatSend => '发送';

  @override
  String get chatSentenceTitle => 'AI 助教';

  @override
  String get chatSignInMessage => '登录后即可使用 AI 助手。';

  @override
  String get chatSignInTitle => '需要登录';

  @override
  String get chatStop => '停止';

  @override
  String get chatThinking => '思考中…';

  @override
  String get checkForUpdate => '检查更新';

  @override
  String get checkUpdateFailed => '检查失败，请检查网络';

  @override
  String get clearCache => '清除缓存';

  @override
  String get clearCacheConfirm => '将清理临时缓存以释放空间，不影响学习记录和收藏，需要时自动重新生成。是否继续？';

  @override
  String get clearCacheEmpty => '缓存已为空';

  @override
  String get clearCacheSuccess => '缓存已清除';

  @override
  String clearCacheSuccessWithSize(String size) {
    return '缓存已清除，释放了 $size';
  }

  @override
  String get collection => '合集';

  @override
  String get collectionCoverAdd => '添加封面';

  @override
  String get collectionCoverChange => '更换图片';

  @override
  String get collectionCoverCropTitle => '裁剪封面';

  @override
  String get collectionCoverRemove => '移除封面';

  @override
  String get collectionName => '合集名称';

  @override
  String get collectionNameEmpty => '合集名称不能为空';

  @override
  String get collectionNameExists => '已存在同名合集';

  @override
  String get collectionNotFound => '合集不存在';

  @override
  String get collectionSaveFailed => '保存失败，请重试';

  @override
  String get collectionSearchClearTooltip => '清除';

  @override
  String get collectionSearchEmpty => '未找到匹配的内容';

  @override
  String get collectionSearchHint => '搜索本合集';

  @override
  String get collectionSearchTooltip => '搜索';

  @override
  String get collections => '合集';

  @override
  String get collectionsTab => '合集';

  @override
  String get communityCollectionAdded => '已添加';

  @override
  String get communityCollectionShowLess => '收起';

  @override
  String get communityCollectionShowMore => '展开';

  @override
  String get communityCollectionSignInRequiredTitle => '登录后添加合集';

  @override
  String get completeFirstStudy => '完成首次学习';

  @override
  String get completeReview => '完成本轮复习';

  @override
  String completedSection(int count) {
    return '已学完的材料 ($count)';
  }

  @override
  String get confirm => '确认';

  @override
  String get confirmExit => '退出';

  @override
  String get continueButton => '继续';

  @override
  String get continueLearning => '继续学习';

  @override
  String get copied => '已复制到剪贴板';

  @override
  String get copy => '复制';

  @override
  String get copyDownloadLink => '复制下载链接';

  @override
  String get createCollection => '创建合集';

  @override
  String get createTag => '创建标签';

  @override
  String dailyGoalCompletedToast(int minutes) {
    return '今日 $minutes 分钟学习目标已完成！';
  }

  @override
  String dailyGoalMinutesValue(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get dailyGoalSetting => '每日学习目标';

  @override
  String get dailyGoalSettingSubtitle => '每天计划学习的时长';

  @override
  String dailyGoalStudiedLabel(int minutes) {
    return '已学 $minutes 分钟';
  }

  @override
  String dailyGoalTargetLabel(int minutes) {
    return '目标 $minutes 分钟';
  }

  @override
  String get dailyGoalTodayCheckedIn => '今日已打卡';

  @override
  String get dailyGoalTodayTitle => '今日目标';

  @override
  String get delete => '删除';

  @override
  String get deleteAudio => '删除音频';

  @override
  String get deleteCollection => '删除合集';

  @override
  String get deleteSentence => '删除句子';

  @override
  String get deleteSubtitle => '删除字幕';

  @override
  String get deleteSubtitleConfirm => '确定删除字幕？';

  @override
  String get deleteSubtitleWarning => '删除字幕只移除字幕内容，收藏句子和学习进度会保留，之后可在字幕历史中恢复。';

  @override
  String get deleteTag => '删除标签';

  @override
  String deleteTagConfirm(String name) {
    return '确定要删除「$name」吗？将从所有音频中移除。';
  }

  @override
  String get deleteWord => '删除单词';

  @override
  String get demoMode => '演示模式';

  @override
  String get deselectAll => '取消全选';

  @override
  String get developer => '开发者';

  @override
  String get developerOptionsDisable => '关闭开发者选项';

  @override
  String get developerOptionsEnabled => '开发者选项已开启';

  @override
  String get dictAiAntonyms => '反义词';

  @override
  String get dictAiEtymology => '词源';

  @override
  String get dictAiExpressions => '常见搭配';

  @override
  String get dictAiForms => '词形变化';

  @override
  String get dictAiMultiBackground => '背景知识';

  @override
  String get dictAiMultiKeyPoints => '学习要点';

  @override
  String get dictAiMultiMeanings => '含义与例句';

  @override
  String get dictAiMultiNaturalness => '纠错';

  @override
  String get dictAiMultiPronunciationTips => '发音提示';

  @override
  String get dictAiMultiSimilarExpressions => '相似表达';

  @override
  String get dictAiSynonyms => '近义词';

  @override
  String get dictAiTips => '学习提示';

  @override
  String get dictAiWordFamily => '词族';

  @override
  String get dictCambridgeOpenInBrowser => '在浏览器中打开';

  @override
  String get dictDefaultBadge => '默认';

  @override
  String get dictPhraseTooLong => '选中的内容过长，无法查询，请缩短后再试';

  @override
  String get dictSourceAi => 'AI 词典';

  @override
  String get dictSourceAlwaysOn => '始终启用';

  @override
  String dictSourceCannotDisable(String name) {
    return '$name为基础词源，无法关闭';
  }

  @override
  String get dictSourceLocal => '基础词典';

  @override
  String dictSwitcherSemantics(String name) {
    return '切换词典源，当前 $name';
  }

  @override
  String get dictionaryAdFilterTitle => '屏蔽网页词典广告';

  @override
  String get dictionaryAutoShowAiOnLookup => '自动展开 AI 查词';

  @override
  String get dictionaryAutoSpeakOnLookup => '查词时自动播放发音';

  @override
  String dictionaryBaseFormHint(String lemma) {
    return '以下为原形「$lemma」的查词结果';
  }

  @override
  String get dictionaryAiHint => '释义可能由 AI 生成，生僻词建议换源核对。';

  @override
  String get dictionaryDefault => '默认词典';

  @override
  String get dictionaryDefaultDescription => '选择查词时默认展示的词典';

  @override
  String get dictionaryLookupFailed => '查词失败，请检查网络后重试';

  @override
  String get dictionarySettings => '词典设置';

  @override
  String get dictionarySources => '词典源';

  @override
  String get dictionarySourcesDescription => '关闭的词典不会出现在查词切换器中';

  @override
  String get difficultPracticeBlindListenRepeat => '盲听循环次数';

  @override
  String get difficultPracticeSettings => '练习设置';

  @override
  String get difficultPracticeSettingsHint => '设置仅对本次练习有效';

  @override
  String get difficultPracticeShadowReadingRepeat => '跟读循环次数';

  @override
  String difficultSentenceCount(int count) {
    return '$count 个难句';
  }

  @override
  String difficultyLabel(String difficulty) {
    return '难度: $difficulty';
  }

  @override
  String get discard => '放弃';

  @override
  String get discardSubtitleEditsMessage => '当前字幕修改尚未保存。';

  @override
  String get discardSubtitleEditsTitle => '放弃修改？';

  @override
  String get discoverEntrySubtitleA => '播客、新闻、慢速德语、儿童节目...';

  @override
  String get discoverEntryTitleA => '发现资源';

  @override
  String get discoverPodcastEmpty => '暂无精选播客';

  @override
  String get discoverRetry => '重试';

  @override
  String get displaySettings => '显示设置';

  @override
  String get done => '完成';

  @override
  String get download => '下载';

  @override
  String get downloadAndImportAudio => '下载并导入';

  @override
  String get downloadErrorNetwork => '网络异常，请检查网络后重试。';

  @override
  String get downloadErrorStorage => '存储空间不足，请清理后重试。';

  @override
  String downloadFailed(String name) {
    return '《$name》下载失败，请重试';
  }

  @override
  String get downloadLoading => '加载中';

  @override
  String get downloadPodcastSubtitle => '下载播客字幕';

  @override
  String get downloadPodcastSubtitleSubtitle => '播客已提供字幕，无需转录';

  @override
  String get downloadSubtitle => '下载字幕';

  @override
  String get downloadSubtitleFailed => '下载字幕失败';

  @override
  String duplicateExistingFileName(String name) {
    return '重复文件名: $name';
  }

  @override
  String duplicateOfExisting(String name) {
    return '与「$name」内容相同';
  }

  @override
  String duplicatesSkipped(int count) {
    return '跳过 $count 个重复项';
  }

  @override
  String get duplicatesSkippedDetail => '以下素材与本合集中已有素材内容完全相同，已跳过：';

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes分$seconds秒';
  }

  @override
  String get editCollection => '编辑';

  @override
  String get editCollectionTitle => '编辑合集';

  @override
  String get editSubtitles => '编辑字幕';

  @override
  String get editWord => '编辑单词';

  @override
  String embeddedSubtitleExtractFailed(String error) {
    return '字幕提取失败：$error';
  }

  @override
  String get embeddedSubtitleNoTextTrack => '没有可转换的文字字幕（强制字幕与图片字幕已跳过）';

  @override
  String get emptyCollection => '合集暂无内容';

  @override
  String get enableAutoScroll => '启用自动滚动';

  @override
  String get enrollSucceeded => '已添加到我的合集';

  @override
  String get enterCollectionName => '请输入合集名称';

  @override
  String get enterTagName => '输入标签名称';

  @override
  String get estimatedLessThanOneMinute => '预计不到 1 分钟';

  @override
  String estimatedMinutes(int minutes) {
    return '预计 $minutes 分钟';
  }

  @override
  String get exitBlindListenMessage => '音频正在播放中，确定要退出吗？';

  @override
  String get exitBlindListenTitle => '退出盲听？';

  @override
  String get exitIntensiveListenMessage => '进度已保存，下次可从断点继续。';

  @override
  String get exitIntensiveListenTitle => '退出精听？';

  @override
  String get exitListenAndRepeatMessage => '进度已保存，下次可从断点继续。';

  @override
  String get exitListenAndRepeatTitle => '退出跟读？';

  @override
  String get exitReviewDifficultPracticeConfirmMessage => '进度会保存，下次可继续。';

  @override
  String get exitReviewDifficultPracticeTitle => '退出补练？';

  @override
  String get exportAudio => '导出音频';

  @override
  String get exportAudioFile => '音频';

  @override
  String get exportPdf => '导出 PDF';

  @override
  String get exportSelectFiles => '选择要导出的文件';

  @override
  String get exportSubtitleFile => '字幕';

  @override
  String get exportSuccess => '导出完成';

  @override
  String get exportVideo => '导出视频';

  @override
  String get exportVideoFile => '视频';

  @override
  String get extractEmbeddedSubtitle => '从视频字幕提取';

  @override
  String get extractEmbeddedSubtitleButton => '提取字幕';

  @override
  String get extractEmbeddedSubtitleSubtitle => '读取视频内嵌字幕轨，转换为学习字幕';

  @override
  String get favoriteReviewAutoPlayBack => '自动播放背面';

  @override
  String get favoriteReviewAutoPlayFront => '自动播放正面';

  @override
  String get favoriteReviewNothingToReview => '暂无待复习内容';

  @override
  String get favoriteReviewSentenceSettings => '收藏句子复习';

  @override
  String get favoriteReviewShowVocabularyOnFront => '正面显示词汇';

  @override
  String get favoriteReviewShowWordDefinitionOnFront => '正面显示释义';

  @override
  String get favoriteReviewShowWordDefinitionOnFrontHint => '仅对单词有效';

  @override
  String get favoriteReviewVocabularySettings => '收藏词汇复习';

  @override
  String get favoriteSourceMaterialNotFound => '来源材料未找到';

  @override
  String get favoriteVocabularyReviewAudioSkipped => '音频不可用，点按重试';

  @override
  String get favoriteVocabularyReviewCompleted => '全部完成！';

  @override
  String favoriteVocabularyReviewDueCount(int count) {
    return '待复习 $count 个';
  }

  @override
  String get favoriteVocabularyReviewLoadingAudio => '正在加载音频…';

  @override
  String get favoriteVocabularyReviewPlaying => '正在播放';

  @override
  String get favoriteVocabularyReviewReadyTitle => '查看答案';

  @override
  String get favoriteVocabularyReviewTapReplay => '点按重播';

  @override
  String get favoriteVocabularyReviewTapRetry => '点按重试';

  @override
  String get favoriteVocabularyReviewTitle => '收藏词汇复习';

  @override
  String get favorites => '收藏';

  @override
  String favoritesBookmarkCount(int count) {
    return '$count 句';
  }

  @override
  String get favoritesExportAnkiImportHint =>
      'UTF-8 制表符分隔文本。Anki 导入时选「文本文件」，按提示对应三列。';

  @override
  String get favoritesExportAnkiPreviewTitle => 'Anki 卡片';

  @override
  String get favoritesExportAnkiSave => '保存 .txt';

  @override
  String get favoritesExportAnkiShare => '分享 .txt';

  @override
  String favoritesExportAnkiSummary(int sentences, int words) {
    return '$sentences 张句子卡 · $words 张词汇卡';
  }

  @override
  String get favoritesExportConfirm => '导出';

  @override
  String get favoritesExportDialogTitle => '导出收藏';

  @override
  String get favoritesExportFormatAnki => 'Anki 卡片';

  @override
  String get favoritesExportFormatLabel => '导出格式';

  @override
  String get favoritesExportFormatPdf => 'PDF 文档';

  @override
  String get favoritesExportMenu => '导出 PDF';

  @override
  String favoritesExportSentencesOption(int count) {
    return '收藏句子（$count）';
  }

  @override
  String get favoritesExportSentencesSection => '句子';

  @override
  String get favoritesExportTitle => '收藏清单';

  @override
  String get favoritesExportUnknownSource => '未知来源';

  @override
  String favoritesExportWordsOption(int count) {
    return '收藏词汇（$count）';
  }

  @override
  String get favoritesExportWordsSection => '词汇';

  @override
  String get favoritesNoSentences => '暂无收藏句子';

  @override
  String get favoritesNoSentencesHint => '在精听或跟读中标记难句';

  @override
  String get favoritesNoVocabulary => '暂无收藏词汇';

  @override
  String get favoritesNoVocabularyHint => '在学习中点击单词查词并收藏';

  @override
  String get favoritesSearchEmpty => '未找到匹配的收藏';

  @override
  String get favoritesSearchHint => '搜索收藏句子和词汇';

  @override
  String get favoritesSearchTooltip => '搜索收藏';

  @override
  String get favoritesSaveVocabulary => '收藏';

  @override
  String get favoritesSentences => '句子';

  @override
  String get favoritesUnsaveVocabulary => '取消收藏';

  @override
  String get favoritesVocabulary => '词汇';

  @override
  String get fileExists => '文件已存在';

  @override
  String filesSelected(int count) {
    return '已选择 $count 个文件';
  }

  @override
  String get firstStudy => '首次学习';

  @override
  String get fixedPauseSeconds => '固定间隔';

  @override
  String get flashcardComplete => '复习完成';

  @override
  String get flashcardSortAlphaAsc => 'A → Z';

  @override
  String get flashcardSortAlphaDesc => 'Z → A';

  @override
  String get forceUpdateMessage => '当前版本已不再受支持，请更新以继续使用。';

  @override
  String get forceUpdateTitle => '需要更新';

  @override
  String get freePlay => '随心听';

  @override
  String get fullText => '全文';

  @override
  String get goLearn => '去学习';

  @override
  String get goToLibrary => '去导入音频';

  @override
  String get guideCollectionAudioMenuDescription =>
      '点击这里，可以管理该音频的字幕、所属合集、标签等信息。';

  @override
  String get guideCollectionUploadDescription => '点击这里，可以上传你自己的音频。';

  @override
  String get guideDone => '知道了';

  @override
  String get guideFavoritesSentencesListDescription => '这里是你收藏的句子，并按来源分组展示。';

  @override
  String get guideFavoritesVocabularyListDescription => '这里是你收藏的单词、词组、意群。';

  @override
  String get guideLibraryCreateCollectionDescription => '点击这里，可以创建新的合集。';

  @override
  String get guideNext => '下一步';

  @override
  String get guidePlanAddSubtitleDescription =>
      '可以用 AI 一键生成字幕，或上传本地字幕文件。完成后即可开始学习这段音频。';

  @override
  String get guidePlanAddSubtitleTitle => '添加字幕';

  @override
  String get guidePlanFreePlayDescription =>
      '这是一个全能、灵活的音频播放器，你可以按照自己的节奏随心听、随心练。';

  @override
  String get guidePlanFreePlayTitle => '随心听';

  @override
  String get guidePlanPauseLearningDescription =>
      '如果你不想继续学这段音频，可以随时在这里暂停。该音频将停止复习提醒，之后可一键恢复。';

  @override
  String get guidePlanPauseLearningTitle => '暂停学习';

  @override
  String get guidePlanStartLearningDescription =>
      '点击这里即可按照学习计划逐步学习。Echo Loop 会自动引导你学习，并及时提醒你复习。';

  @override
  String get guidePlanStartLearningTitle => '按计划学习';

  @override
  String get guideRetellSkipDescription => '复述能快速提升口语；如果当前更想专注练听力，可以点这里跳过本次复述。';

  @override
  String get guideRetellSkipTitle => '跳过本次复述';

  @override
  String get guideSentenceAnnotationAnalysisDescription =>
      '查看这句话的语法、重点短语、听力要点。';

  @override
  String get guideSentenceAnnotationSenseGroupDescription => '按意群切分，帮你轻松听懂长难句。';

  @override
  String get guideSentenceAnnotationSentenceDescription =>
      '点击或长按选中文本，即可查看词典释义。';

  @override
  String get guideSentenceTileBodyDescription => '点击句子从这里开始播放。';

  @override
  String get guideSentenceTileExplanationDescription => '点击左侧讲解图标查看这句话的讲解。';

  @override
  String get guideSkip => '跳过';

  @override
  String get guideStudyStatsHeaderDescription =>
      '今天的听力时长、口语练习时长和新学词汇量都汇总在这里。点击卡片或柱状图，可查看更详细的数据分布。';

  @override
  String get guideStudyStatsHeaderTitle => '今日学习统计';

  @override
  String get guideStudyStreakDescription => '点击这里查看学习日历';

  @override
  String get guideSubtitleEditorBoundaryHandleDescription =>
      '拖动波形图上的红绿手柄，可以调整当前句子的起止时间。';

  @override
  String get guideSubtitleEditorSentenceMenuDescription => '点击右侧菜单，可以合并或删除这一句。';

  @override
  String get guideSubtitleEditorSentencePlayDescription => '点击左侧播放按钮，可以播放这一句。';

  @override
  String get hideRecommendationMessage =>
      '隐藏后学习页将不再显示推荐。如需恢复，可在「我的 › 显示设置」中重新开启。';

  @override
  String get hideRecommendationTitle => '隐藏推荐卡片？';

  @override
  String get hideRecommendationTooltip => '关闭推荐';

  @override
  String get hideWeeklyChartMessage =>
      '隐藏后学习页将不再显示周学习时长图。如需恢复，可在「我的 › 显示设置」中重新开启。';

  @override
  String get hideWeeklyChartTitle => '隐藏周学习时长图？';

  @override
  String get hideWeeklyChartTooltip => '关闭周学习时长';

  @override
  String hourMinuteUnit(int minutes) {
    return '小时$minutes分';
  }

  @override
  String get importAudio => '导入音视频';

  @override
  String importAudioAndSubtitleCount(int audioCount, int subtitleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      audioCount,
      locale: localeName,
      other: '$audioCount 个素材',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      subtitleCount,
      locale: localeName,
      other: '，$subtitleCount 个字幕',
      zero: '',
    );
    return '导入（$_temp0$_temp1）';
  }

  @override
  String get importAudioFromFile => '从文件导入';

  @override
  String get importAudioFromUrl => '从链接导入';

  @override
  String get importAudioFromUrlDescription => '粘贴音频直链，下载后加入资源库';

  @override
  String get importAudioShort => '导入';

  @override
  String importFailedCount(int count) {
    return '失败 $count 个';
  }

  @override
  String get importing => '正在导入...';

  @override
  String importingFileProgress(int current, int total, String name) {
    return '正在导入 $current/$total：$name';
  }

  @override
  String get infiniteRepeat => '无限 ∞';

  @override
  String get insertWordAfter => '在后面插入词';

  @override
  String get insertWordBefore => '在前面插入词';

  @override
  String get intensiveListenAnnotationReplayUsesRepeatCount => '讲解页按循环次数播放';

  @override
  String get intensiveListenAppBarTitle => '逐句精听';

  @override
  String get intensiveListenAutoMarkedDifficult => '已自动收藏';

  @override
  String intensiveListenBriefingSentenceCount(int count) {
    return '共 $count 个句子';
  }

  @override
  String get intensiveListenBriefingTip => '逐句盲听，听不懂时点击「听不懂」查看文本和讲解。';

  @override
  String get intensiveListenBriefingTitle => '逐句精听';

  @override
  String get intensiveListenCompleteHint => '坚持间隔复习，就能彻底掌握这些难句。';

  @override
  String get intensiveListenCompleteTitle => '精听完成';

  @override
  String get intensiveListenControlModeAutoDesc => '自动循环、自动停顿、自动下一句';

  @override
  String get intensiveListenControlModeManualDesc => '按设置循环，手动下一句';

  @override
  String get intensiveListenHideSubtitle => '隐藏字幕';

  @override
  String get intensiveListenMarkedDifficult => '取消收藏';

  @override
  String get intensiveListenNoSubtitle => '无字幕';

  @override
  String get intensiveListenNoSubtitleMessage => '该音频没有字幕，请先上传字幕文件。';

  @override
  String get intensiveListenNotDifficult => '收藏';

  @override
  String intensiveListenPassInfo(int count) {
    return '已练习 $count 遍';
  }

  @override
  String get intensiveListenPauseFixed => '固定间隔';

  @override
  String get intensiveListenPauseLabel => '句间停顿';

  @override
  String get intensiveListenPauseMultiplierLabel => '倍数';

  @override
  String get intensiveListenPauseMultiplierMode => '句长倍数';

  @override
  String intensiveListenPauseMultiplierValue(String value) {
    return '${value}x';
  }

  @override
  String get intensiveListenPauseSmart => '自动';

  @override
  String get intensiveListenPauseSmartDesc => '根据难度、句子长度和学习阶段自动调整';

  @override
  String get intensiveListenPeek => '偷看字幕';

  @override
  String intensiveListenProgress(int current, int total) {
    return '第 $current/$total 句';
  }

  @override
  String get intensiveListenRepeatCount => '每句循环次数';

  @override
  String intensiveListenRepeatCountValue(int count) {
    return '$count 次';
  }

  @override
  String get intensiveListenSettings => '精听设置';

  @override
  String get intensiveListenSettingsTemporaryHint => '设置会被记住，下次自动沿用';

  @override
  String get intensiveListenUnclear => '听不太懂';

  @override
  String get intensiveListenWordDictNotFound => '未收录该单词';

  @override
  String get intervalTime => '间隔时长';

  @override
  String get language => '应用语言';

  @override
  String get languageAutoDetect => '自动检测';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageDescription => '应用界面使用的语言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageThai => 'ไทย';

  @override
  String get later => '稍后';

  @override
  String get learnedWordFormsShort => '词汇量';

  @override
  String get learnedWordFormsSubtitle => '累计掌握的词元与累计接触的词形';

  @override
  String vocabCountSummary(int lemmas, int forms) {
    return '$lemmas 词元 · $forms 词形';
  }

  @override
  String get learnedWordsEmptyHint => '还没有记录到已学词汇，先完成一些学习内容吧。';

  @override
  String get learnedWordsSortTimeAsc => '最早学习';

  @override
  String get learnedWordsSortTimeDesc => '最近学习';

  @override
  String get learningCompleted => '已完成';

  @override
  String get learningInProgress => '学习中';

  @override
  String get learningNotStarted => '未学习';

  @override
  String learningPlanFromCollection(String collections) {
    return '来自：$collections';
  }

  @override
  String get learningProgressLoadFailed => '学习进度加载失败，请稍后重试';

  @override
  String get learningSection => '学习';

  @override
  String get learningSettings => '学习设置';

  @override
  String get library => '资源库';

  @override
  String get librarySearchEmpty => '未找到匹配的合集或音频';

  @override
  String get librarySearchHint => '搜索合集和音频';

  @override
  String get librarySearchTooltip => '搜索';

  @override
  String get linkCopied => '已复制';

  @override
  String get listMode => '列表模式';

  @override
  String get listView => '列表视图';

  @override
  String get listenAgain => '再听一遍';

  @override
  String get listenAndRepeatAnalyzing => '分析中...';

  @override
  String get listenAndRepeatAppBarTitle => '全文跟读';

  @override
  String listenAndRepeatBriefingDifficultCount(int count) {
    return '$count 个难句';
  }

  @override
  String listenAndRepeatBriefingPlayCount(int count) {
    return '每句 $count 遍';
  }

  @override
  String listenAndRepeatBriefingSentenceCount(int count) {
    return '$count 句';
  }

  @override
  String get listenAndRepeatBriefingTip => '先听原句，在停顿期间跟读。';

  @override
  String get listenAndRepeatBriefingTitle => '全文跟读';

  @override
  String get listenAndRepeatCompleteTitle => '跟读完成';

  @override
  String get listenAndRepeatControlModeAuto => '自动';

  @override
  String get listenAndRepeatControlModeAutoDesc => '自动录音、自动停止、自动下一句';

  @override
  String get listenAndRepeatControlModeLabel => '控制模式';

  @override
  String get listenAndRepeatControlModeManual => '手动';

  @override
  String get listenAndRepeatControlModeManualDesc => '手动录音、手动停止、手动下一句';

  @override
  String get listenAndRepeatListenHint => '先听再跟读';

  @override
  String get listenAndRepeatNoSavedSentencesNoNeed => '没有收藏句';

  @override
  String get listenAndRepeatPauseSmartDesc => '根据难度、句子长度和学习阶段自动调整';

  @override
  String listenAndRepeatProgress(int current, int total) {
    return '第 $current/$total 句';
  }

  @override
  String get listenAndRepeatRatingExcellent => '非常棒';

  @override
  String get listenAndRepeatRatingFair => '还行';

  @override
  String get listenAndRepeatRatingGood => '不错';

  @override
  String get listenAndRepeatRatingKeepGoing => '继续加油';

  @override
  String get listenAndRepeatRatingPerfect => '完美!';

  @override
  String get listenAndRepeatRecognitionAuthRequired => '登录后可使用云端识别，录音已保存';

  @override
  String get listenAndRepeatRecognitionError => '识别错误';

  @override
  String get recordingRatingFailed => '评分失败，录音已保存';

  @override
  String get recordingFailedRetry => '录音失败，请重试';

  @override
  String get listenAndRepeatRecognitionNoEnglish => '未检测到德语';

  @override
  String get listenAndRepeatRecognitionPermissionDenied => '需要麦克风和语音识别权限。';

  @override
  String get listenAndRepeatRecognitionQuotaExceeded => 'AI 积分不足，录音已保存';

  @override
  String get listenAndRepeatRecognitionUnavailable => '当前设备暂不支持语音识别。';

  @override
  String get listenAndRepeatRecordingInProgress => '录音中...';

  @override
  String get listenAndRepeatRecordingOnly => '录音';

  @override
  String get listenAndRepeatScopeDifficultOnly => '仅收藏';

  @override
  String get listenAndRepeatNoDifficultYetHint =>
      '还没有难句。建议先完成「逐句精听」标记难句，或把跟读范围改为「全文」。';

  @override
  String get listenAndRepeatScopeFullText => '全文';

  @override
  String get listenAndRepeatScopeLabel => '跟读范围';

  @override
  String get listenAndRepeatSettings => '跟读设置';

  @override
  String get listenAndRepeatSettingsTemporaryHint => '设置仅对本次跟读有效';

  @override
  String get listenAndRepeatSignInRequiredMessage => '跟读和复述评分使用云端识别，登录后即可获得评分。';

  @override
  String get listenAndRepeatSignInRequiredTitle => '登录后使用云端识别';

  @override
  String get localUpload => '本地上传';

  @override
  String get lookupAutoSpeak => '自动发音';

  @override
  String get lookupClearHistory => '清空';

  @override
  String get lookupClearHistoryConfirm => '清空全部查询历史？';

  @override
  String get lookupHistoryEmpty => '查过的单词会显示在这里';

  @override
  String get lookupRecentTitle => '最近查询';

  @override
  String get lookupSearchHint => '输入德语单词或短语';

  @override
  String get lookupSettingsTitle => '查词设置';

  @override
  String get lookupSettingsTooltip => '查词设置';

  @override
  String get lookupSignInRequiredMessage => '查词需要使用账号服务，请先登录。';

  @override
  String get lookupSignInRequiredTitle => '登录后查词';

  @override
  String get loopCount => '循环次数';

  @override
  String loopCountValue(int count) {
    return '$count 次';
  }

  @override
  String loopIntervalValue(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get manageCollections => '管理合集';

  @override
  String get manageSubtitles => '管理字幕';

  @override
  String get manageTags => '管理标签';

  @override
  String get mediaEnterFullscreen => '全屏';

  @override
  String get mediaExitFullscreen => '退出全屏';

  @override
  String get mediaHideSubtitleMask => '取消字幕遮挡';

  @override
  String get mediaHideVideoSubtitles => '隐藏视频内字幕';

  @override
  String get mediaPreparingHint => '正在下载音频和字幕…';

  @override
  String get mediaQueued => '排队中...';

  @override
  String get mediaShowSubtitleMask => '遮挡画面字幕';

  @override
  String get mediaShowVideoSubtitles => '显示视频内字幕';

  @override
  String get mediaShowVisualTrack => '显示画面';

  @override
  String get mediaSubtitleMaskLabel => '字幕遮挡块，拖动可移动，双指捏合或拖动边缘手柄可调整大小';

  @override
  String get mediaTrimAddClip => '新片段';

  @override
  String get mediaTrimAddClipTooltip => '在播放位置新建片段（N）';

  @override
  String get mediaTrimApply => '应用';

  @override
  String get mediaTrimAutoSplit => '自动分段';

  @override
  String get mediaTrimAutoSplitBySentence => '只在句子之间切分，不会切断句子。';

  @override
  String get mediaTrimAutoSplitEqual => '按相同时长等分。';

  @override
  String mediaTrimAutoSplitPreview(int count) {
    return '将生成 $count 个片段';
  }

  @override
  String mediaTrimAutoSplitReplace(int count) {
    return '会替换当前的 $count 个片段。';
  }

  @override
  String get mediaTrimAutoSplitTarget => '每段时长约';

  @override
  String get mediaTrimAutoSplitTitle => '自动分段';

  @override
  String mediaTrimAutoSplitTooShort(int minutes) {
    return '材料不超过 $minutes 分钟，无需自动分段。可以直接点「新片段」手动切分。';
  }

  @override
  String get mediaTrimCancelling => '正在取消…';

  @override
  String get mediaTrimClipName => '片段名称';

  @override
  String get mediaTrimClips => '片段';

  @override
  String get mediaTrimCollectionName => '合集名称';

  @override
  String mediaTrimDefaultCollectionName(String name) {
    return '$name · 片段';
  }

  @override
  String get mediaTrimDelete => '删除';

  @override
  String get mediaTrimDiscard => '放弃';

  @override
  String get mediaTrimDiscardBody => '未保存的片段会丢失。';

  @override
  String get mediaTrimDiscardTitle => '放弃这次剪辑？';

  @override
  String get mediaTrimEarlier => '提前';

  @override
  String get mediaTrimEditTime => '输入时间';

  @override
  String get mediaTrimEmptyBodyFree => '点按波形定位，然后点「新片段」。「自动分段」可以按时长一次切好整段。';

  @override
  String get mediaTrimEmptyBodySentences =>
      '点句子试听并定位，再点「新片段」从这句开始；拖动波形上的两端调整范围。「自动分段」可以一次切好整段。';

  @override
  String get mediaTrimEmptyTitle => '还没有片段';

  @override
  String get mediaTrimEnd => '结束';

  @override
  String get mediaTrimEndTime => '结束时间';

  @override
  String get mediaTrimFailureCancelled => '已取消保存';

  @override
  String get mediaTrimFailureClipOutOfRange => '时间超出媒体范围';

  @override
  String get mediaTrimFailureClipTooShort => '片段太短';

  @override
  String get mediaTrimFailureCollectionName => '请输入合集名称';

  @override
  String get mediaTrimFailureDuration => '无法读取媒体时长';

  @override
  String get mediaTrimFailureEncode => '媒体编码失败，可能是设备不支持该格式';

  @override
  String get mediaTrimFailureInvalidCollection => '目标合集不可用，请重新选择';

  @override
  String get mediaTrimFailureNoClips => '请先添加片段';

  @override
  String get mediaTrimFailureOutput => '生成的片段校验失败，请重试';

  @override
  String get mediaTrimFailurePlayback => '播放失败';

  @override
  String get mediaTrimFailureSourceMissing => '找不到媒体文件，请先下载';

  @override
  String get mediaTrimFailureSplitsSentence => '不能在句子中间切分';

  @override
  String get mediaTrimFailureTranscriptInvalid => '原字幕内容无效，请先在字幕编辑中检查';

  @override
  String get mediaTrimFailureTranscriptNotReady => '字幕内容尚未就绪，请稍后再试';

  @override
  String get mediaTrimFailureTranscriptOutOfRange => '字幕时间超出媒体时长，请先检查原字幕';

  @override
  String get mediaTrimFailureUnexpected => '出现未知错误，请重试';

  @override
  String get mediaTrimHideVideo => '隐藏画面';

  @override
  String get mediaTrimKeepEditing => '继续编辑';

  @override
  String get mediaTrimLater => '推后';

  @override
  String get mediaTrimLoadFailed => '无法打开剪辑';

  @override
  String get mediaTrimMenu => '剪辑';

  @override
  String mediaTrimMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get mediaTrimNewCollection => '新建合集';

  @override
  String get mediaTrimNoGapForClip => '没有足够长的空白放新片段，可先缩短或删除已有片段';

  @override
  String get mediaTrimPause => '暂停（空格）';

  @override
  String get mediaTrimPlay => '播放（空格）';

  @override
  String get mediaTrimPreviewClip => '试听片段';

  @override
  String get mediaTrimRename => '重命名';

  @override
  String mediaTrimSaveCount(int count) {
    return '保存 ($count)';
  }

  @override
  String get mediaTrimSaveLocalOnly =>
      '这条材料来自播客或共享合集。这类合集由来源统一维护，剪出的片段只能保存到你自己的本地合集。';

  @override
  String get mediaTrimSaveNote => '原材料不会改变。所有片段处理成功后才会一起保存。';

  @override
  String mediaTrimSaveTitle(int count) {
    return '保存 $count 个片段';
  }

  @override
  String get mediaTrimSaveTo => '保存到';

  @override
  String mediaTrimSaved(int count) {
    return '已保存 $count 个片段';
  }

  @override
  String mediaTrimSavedWithReused(int created, int reused) {
    return '已保存 $created 个片段，$reused 个与已有材料相同，已直接加入合集';
  }

  @override
  String mediaTrimSaving(int current, int total) {
    return '正在生成第 $current/$total 段';
  }

  @override
  String mediaTrimSentenceCount(int count) {
    return '$count 句';
  }

  @override
  String get mediaTrimShowVideo => '显示画面';

  @override
  String get mediaTrimStart => '开始';

  @override
  String get mediaTrimStartTime => '开始时间';

  @override
  String get mediaTrimStopPreview => '停止';

  @override
  String get mediaTrimTimeHint => '分:秒.毫秒，例如 1:05.250';

  @override
  String get mediaTrimTimeInvalid => '时间格式无效';

  @override
  String get mediaTrimTimeSnapNote => '时间会吸附到最近的句间位置。';

  @override
  String get mediaTrimTitle => '剪辑';

  @override
  String get mediaTrimTranscript => '字幕';

  @override
  String get mediaTrimTranscriptHint => '点句子试听并定位到这句';

  @override
  String get mediaTrimWaveformFailed => '波形生成失败';

  @override
  String mediaTrimWaveformLoading(int percent) {
    return '正在生成波形 $percent%';
  }

  @override
  String get mediaTrimZoomFit => '显示全部';

  @override
  String get mediaTrimZoomIn => '放大';

  @override
  String get mediaTrimZoomOut => '缩小';

  @override
  String get mergeWithNextSentence => '合并下一句';

  @override
  String get mergeWithPreviousSentence => '合并上一句';

  @override
  String get monthlyActiveDays => '学习天数';

  @override
  String get monthlyAvgPerDay => '日均';

  @override
  String get monthlyBestStreak => '最长连续';

  @override
  String get monthlyCheckInDays => '打卡天数';

  @override
  String monthlySummaryTitle(String month) {
    return '$month月统计';
  }

  @override
  String get monthlyTotal => '总计';

  @override
  String get myLibrary => '我的资源库';

  @override
  String get nativeLanguage => '母语';

  @override
  String get nativeLanguageDescription => '翻译和解析使用的语言';

  @override
  String get newCollectionOptionTitle => '新建本地合集';

  @override
  String get nextSentence => '下一句';

  @override
  String get nextStage => '下一步';

  @override
  String get noAudioItems => '还没有添加音频';

  @override
  String get noAudioItemsHint => '导入音频文件开始学习吧';

  @override
  String get noBookmarkedSentences => '没有收藏的句子';

  @override
  String get noBookmarksHint => '还没有收藏句子，可点击句子右侧书签添加';

  @override
  String get noCollection => '无';

  @override
  String get noCollectionsYet => '还没有合集';

  @override
  String get noStudyTasks => '暂无学习任务';

  @override
  String get noStudyTasksHint => '导入音频后即可开始学习。';

  @override
  String get noTagsYet => '还没有创建标签';

  @override
  String get noTranscript => '无字幕';

  @override
  String get noTranscriptWarning => '这个音频还没有字幕';

  @override
  String get notificationDisabledBanner => '通知已关闭，将无法接收复习提醒。';

  @override
  String get notificationDisabledBannerCta => '前往设置';

  @override
  String get notificationNotGrantedBanner => '允许通知，按时收到每日复习提醒。';

  @override
  String get notificationNotGrantedBannerCta => '开启';

  @override
  String get notificationPromptBody => '记得牢的关键是适时回顾。我们只在关键节点轻轻提醒。';

  @override
  String get notificationPromptBodyBookmark => '开启提醒，帮你定时回顾收藏内容。';

  @override
  String get notificationPromptBodyLearning => '开启提醒，我们会在合适的时间提醒你巩固刚学过的内容。';

  @override
  String get notificationPromptCtaDismiss => '稍后再说';

  @override
  String get notificationPromptCtaGrant => '开启提醒';

  @override
  String get notificationPromptTitle => '开启提醒，让记忆更牢';

  @override
  String get notificationPromptTitleBookmark => '收藏后别忘复习';

  @override
  String get notificationPromptTitleLearning => '记得及时复习';

  @override
  String get ok => '确定';

  @override
  String get onboardingBack => '上一步';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingExamCet => 'TestDaF';

  @override
  String get onboardingExamGaokao => 'Goethe-Zertifikat';

  @override
  String get onboardingExamIelts => 'DSD I/II';

  @override
  String get onboardingExamOther => '其他';

  @override
  String get onboardingExamPrompt => '你在准备哪一类德语考试？';

  @override
  String get onboardingExamTem => 'telc / ÖSD';

  @override
  String get onboardingExamToefl => 'DTZ（融合考试）';

  @override
  String get onboardingPermissionsHint => '为了保证体验我们将请求以下权限';

  @override
  String get onboardingPermissionsLater => '关闭后不会立即请求，可稍后在设置中开启';

  @override
  String get onboardingPermissionsMicrophone => '录音';

  @override
  String get onboardingPermissionsNotification => '系统通知';

  @override
  String get onboardingQ1OptionContent => '听懂影视播客';

  @override
  String get onboardingQ1OptionDaily => '日常交流';

  @override
  String get onboardingQ1OptionExam => '应对考试';

  @override
  String get onboardingQ1OptionOther => '其他';

  @override
  String get onboardingQ1OptionTravel => '出国旅行';

  @override
  String get onboardingQ1OptionWork => '工作沟通';

  @override
  String get onboardingQ1Prompt => '你练习德语听说的主要目标是什么？';

  @override
  String get onboardingQ2Option10 => '约 10 分钟';

  @override
  String get onboardingQ2Option20 => '约 20 分钟';

  @override
  String get onboardingQ2Option30 => '30 分钟以上';

  @override
  String get onboardingQ2Option5 => '约 5 分钟';

  @override
  String get onboardingQ2Prompt => '你计划每天练习多久？';

  @override
  String get onboardingQ3OptionAiAssistant => 'AI 助手';

  @override
  String get onboardingQ3OptionAppStore => '应用商店';

  @override
  String get onboardingQ3OptionBilibili => 'B 站';

  @override
  String get onboardingQ3OptionFriend => '朋友推荐';

  @override
  String get onboardingQ3OptionGithub => 'GitHub';

  @override
  String get onboardingQ3OptionOther => '其他';

  @override
  String get onboardingQ3OptionReddit => 'Reddit';

  @override
  String get onboardingQ3OptionSearchEngine => '搜索引擎';

  @override
  String get onboardingQ3OptionShortVideo => '短视频';

  @override
  String get onboardingQ3OptionTeacherSchool => '老师 / 学校';

  @override
  String get onboardingQ3OptionWechat => '微信';

  @override
  String get onboardingQ3OptionXTwitter => 'X';

  @override
  String get onboardingQ3OptionXiaohongshu => '小红书';

  @override
  String get onboardingQ3OptionYoutube => 'YouTube';

  @override
  String get onboardingQ3OtherHint => '选填，告诉我们具体是从哪里知道的（最多 50 字）';

  @override
  String get onboardingQ3Prompt => '你是从哪里知道我们的？';

  @override
  String get onboardingStart => '开始学习';

  @override
  String get onboardingSummaryAnswersTitle => '你的选择';

  @override
  String get onboardingSummaryDailyLabel => '每日练习';

  @override
  String get onboardingSummaryEdit => '修改';

  @override
  String get onboardingSummaryExamLabel => '考试类型';

  @override
  String get onboardingSummaryEyebrow => '你知道么？';

  @override
  String get onboardingSummaryGoalLabel => '学习目标';

  @override
  String get onboardingSummaryHeadline => '提升德语听说，\n关键不在听得更多，\n而在练得更透';

  @override
  String get onboardingSummaryPoint1 => '选择适合你水平的音频反复练习';

  @override
  String get onboardingSummaryPoint2 => '按意群理解内容，在语境中掌握词汇';

  @override
  String get onboardingSummaryPoint3 => '通过大量精听和跟读积累输入与语感';

  @override
  String get onboardingSummaryPoint4 => '通过复述练习口语，把听懂变成会说';

  @override
  String get onboardingSummarySourceLabel => '来源';

  @override
  String overdueDays(int count) {
    return '$count天前到期';
  }

  @override
  String overdueHours(int count) {
    return '$count小时前到期';
  }

  @override
  String get overwrite => '覆盖';

  @override
  String get overwriteExistingSubtitle => '覆盖现有字幕？';

  @override
  String get overwriteExistingSubtitleMessage => '这将替换当前字幕，确定继续吗？';

  @override
  String get pasteAudioLink => '粘贴链接';

  @override
  String get pause => '暂停';

  @override
  String get pauseInterval => '暂停间隔';

  @override
  String get pauseLearning => '暂停学习';

  @override
  String get pauseLearningConfirmMessage => '该音频将停止复习调度，可随时恢复学习。';

  @override
  String get pauseLearningConfirmTitle => '暂停学习？';

  @override
  String get pauseModeFixed => '固定';

  @override
  String get pauseModeMultiplier => '倍数';

  @override
  String get pauseModeSmart => '自动';

  @override
  String get pauseMultiplier => '倍数';

  @override
  String get pausedChipLabel => '已暂停';

  @override
  String get pdfAppendixTitle => '附录 · 句子解析';

  @override
  String pdfExportFailed(String error) {
    return '导出 PDF 失败：$error';
  }

  @override
  String get pdfExportReminderConfirm => '知道了';

  @override
  String get pdfExportReminderMessage =>
      '建议完成首次学习后再导出 PDF。\n\n精听、跟读、盲听帮助你掌握内容，PDF 会整理你的翻译、解析和收藏词汇，方便之后复习。';

  @override
  String get pdfExportReminderTitle => 'PDF 是你的复习笔记';

  @override
  String pdfMetaDuration(String duration) {
    return '时长 $duration';
  }

  @override
  String pdfMetaSentences(int count) {
    return '$count 句';
  }

  @override
  String pdfMetaWords(int count) {
    return '$count 词';
  }

  @override
  String get pdfOptionAnalysis => '难句讲解';

  @override
  String get pdfOptionTranslation => '难句译文';

  @override
  String get pdfOptionVocab => '收藏词汇释义';

  @override
  String get pdfPreviewTitle => '导出预览';

  @override
  String get pdfShare => '分享';

  @override
  String get pickAudioFileFailed => '选择音频文件失败';

  @override
  String get pickTranscriptFileFailed => '选择字幕文件失败';

  @override
  String get pinAudio => '置顶';

  @override
  String get pinCollection => '置顶';

  @override
  String get play => '播放';

  @override
  String get playSentence => '播放句子';

  @override
  String get playbackFailedMessage => '请稍后重试。';

  @override
  String get playbackFailedTitle => '播放失败';

  @override
  String get playbackMode => '播放模式';

  @override
  String get playbackSettings => '播放设置';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get playbackSpeedDragHint => '上下滑动 · 松手应用';

  @override
  String get player => '播放器';

  @override
  String get playing => '上次';

  @override
  String podcastAlreadySubscribed(String name) {
    return '已订阅该播客，合集名为「$name」';
  }

  @override
  String get podcastAppleLink => 'Apple 播客';

  @override
  String get podcastDetails => '详情';

  @override
  String get podcastEnclosureUrl => '音频链接';

  @override
  String get podcastEpisodeGuid => 'GUID';

  @override
  String get podcastEpisodeMeta => '单集信息';

  @override
  String get podcastFeedBlocked => '该播客源在当前网络下拦截了自动访问。请稍后重试，或切换到其他网络。';

  @override
  String get podcastFeedUrl => 'RSS 链接';

  @override
  String get podcastOpenLinkFailed => '无法打开链接';

  @override
  String get podcastOriginalLink => '链接';

  @override
  String get podcastPreviewAppleFailed =>
      '无法解析 Apple Podcasts 链接。当前网络可能无法访问 Apple 播客查询服务，请稍后重试或切换网络。';

  @override
  String get podcastPreviewEmpty => '暂未获取到单集。';

  @override
  String get podcastPreviewNetworkFailed =>
      '无法获取播客内容。Apple Podcasts 或部分 RSS 源在当前网络下可能不可访问，请稍后重试或切换网络。';

  @override
  String get podcastPreviewParseFailed => '播客源格式暂不支持，无法读取单集列表。';

  @override
  String get podcastPreviewSubscribeFailed =>
      '添加失败。部分 RSS 或 Apple Podcasts 在当前网络环境下可能不可访问，请稍后重试或切换网络。';

  @override
  String podcastRefreshFailed(String error) {
    return '刷新失败：$error';
  }

  @override
  String get podcastSearchEmpty => '没有找到相关播客';

  @override
  String get podcastSearchFailed => '搜索失败，请重试';

  @override
  String get podcastSearchHint => '搜索播客或粘贴链接';

  @override
  String get podcastShowMore => '更多';

  @override
  String get podcastSignInRequiredMessage => '登录后可以将精选播客添加到我的合集，并继续学习后续单集。';

  @override
  String podcastSubscribeFailed(String error) {
    return '订阅失败：$error';
  }

  @override
  String get podcastSubscribing => '正在获取 Podcast Feed…';

  @override
  String get podcastTranscriptReminderConfirm => '知道了';

  @override
  String get podcastTranscriptReminderMessage =>
      '播客提供的字幕质量参差不齐，可能与音频对不上。如果不准确，可以改用云端转录重新生成字幕。';

  @override
  String get podcastTranscriptReminderTitle => '播客字幕可能不准确';

  @override
  String get podcastUnsubscribe => '退订';

  @override
  String get practiceAddMark => '重新收藏';

  @override
  String get practiceControlModeAuto => '自动';

  @override
  String get practiceControlModeManual => '手动';

  @override
  String get practiceRemoveMark => '取消收藏';

  @override
  String get previousSentence => '上一句';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyPolicyLocalNote =>
      'Echo Loop 德语版是本地优先的学习客户端：收藏句子、错词、学习进度与字幕历史都保存在本机数据库。\n\n使用云端转录、AI 讲解等功能时，相关音频或文本会发送到你在设置中配置的服务地址处理。\n\n本分支的改动代码公开在本仓库；上游隐私政策适用于原版功能，德语版新增处理以代码为准。';

  @override
  String get privacyPolicyUpstreamAction => '查看上游隐私政策';

  @override
  String get profile => '我的';

  @override
  String get profileImageUnsupported => '无法使用这张图片，请换一张 JPEG、PNG 或 WebP 格式的照片';

  @override
  String get pronunciationPlay => '播放发音';

  @override
  String get pronunciationSignInRequiredMessage => '请登录后播放单词或句子发音。';

  @override
  String get pronunciationSignInRequiredTitle => '登录后播放发音';

  @override
  String publishedOn(String date) {
    return '发布于 $date';
  }

  @override
  String readyToReview(int count) {
    return '待复习 ($count)';
  }

  @override
  String recentCompletions(int count) {
    return '最近完成任务 ($count)';
  }

  @override
  String get recommendedForYou => '为你推荐';

  @override
  String get recycleBinClearAll => '清空';

  @override
  String recycleBinClearAllConfirm(int count) {
    return '永久删除全部 $count 条内容？此操作不可撤销。';
  }

  @override
  String get recycleBinEmpty => '没有已移除的内容';

  @override
  String recycleBinItemCount(int count) {
    return '$count 条';
  }

  @override
  String get recycleBinSortTimeAsc => '最早移除';

  @override
  String get recycleBinSortTimeDesc => '最近移除';

  @override
  String get recycleBinTitle => '回收站';

  @override
  String get redo => '重做';

  @override
  String get releaseNotesTitle => '更新内容';

  @override
  String get reminderSettings => '复习提醒';

  @override
  String get removeBookmark => '取消收藏';

  @override
  String get removeFile => '移除';

  @override
  String get removeFromCollection => '删除';

  @override
  String get renameAudio => '重命名';

  @override
  String get renameCollection => '重命名';

  @override
  String get repeatCount => '重复次数';

  @override
  String get replace => '替换';

  @override
  String get replaceTranscriptMessage => '字幕已存在，是否替换？';

  @override
  String get replaceTranscriptTitle => '替换字幕';

  @override
  String get resetLearningProgress => '重置学习进度';

  @override
  String resetLearningProgressConfirmMessage(String name) {
    return '将清除「$name」的所有学习进度，此操作不可撤销。';
  }

  @override
  String get resetLearningProgressConfirmTitle => '重置学习进度？';

  @override
  String get resetLearningProgressDone => '学习进度已重置';

  @override
  String get resetNewUserGuide => '重置新手引导';

  @override
  String get resetNewUserGuideDone => '新手引导已重置';

  @override
  String get resetOnboarding => '重置 Onboarding 问卷';

  @override
  String get resetOnboardingDone => 'Onboarding 已重置，请重启 App 以重新进入问卷';

  @override
  String get resumeFromSentenceStartDisabledDescription => '重播当前句子时将从暂停位置继续播放。';

  @override
  String get resumeFromSentenceStartEnabledDescription => '重播当前句子时将从句首开始播放';

  @override
  String get resumeFromSentenceStartTitle => '重播时从句首开始';

  @override
  String get resumeLearning => '恢复学习';

  @override
  String get retellAiReviewAudioPreparationError => '无法准备评估所需的录音文件。';

  @override
  String get retellAiReviewAudioTooLarge => '转换后的录音超过 2 MB 限制。';

  @override
  String get retellAiReviewCorrectionTypeCase => '格';

  @override
  String get retellAiReviewCorrectionTypeCohesion => '衔接';

  @override
  String get retellAiReviewCorrectionTypeGender => '冠词性别';

  @override
  String get retellAiReviewCorrectionTypeGrammar => '语法';

  @override
  String get retellAiReviewCorrectionTypePhrasing => '说法';

  @override
  String get retellAiReviewCorrectionTypePreposition => '介词';

  @override
  String get retellAiReviewCorrectionTypeRedundancy => '冗余';

  @override
  String get retellAiReviewCorrectionTypeWordChoice => '用词';

  @override
  String get retellAiReviewCorrectionTypeWordOrder => '语序';

  @override
  String get retellAiReviewCorrections => '表达纠错';

  @override
  String get retellAiReviewError => 'AI 评估未能完成，请重试。';

  @override
  String get retellAiReviewEvaluating => '正在评估…';

  @override
  String get retellAiReviewGenerating => '正在生成…';

  @override
  String get retellAiReviewKeyPoints => '要点覆盖';

  @override
  String get retellAiReviewLabelOriginal => '原文';

  @override
  String get retellAiReviewLabelTip => '提示';

  @override
  String get retellAiReviewLabelYouSaid => '你说';

  @override
  String get retellAiReviewPlayRecording => '播放录音';

  @override
  String get retellAiReviewRetry => '重试';

  @override
  String get retellAiReviewSignInRequiredMessage =>
      'AI 复述评估使用云端 AI 服务，登录后即可获得复述反馈。';

  @override
  String get retellAiReviewSignInRequiredTitle => '登录后使用 AI 复述评估';

  @override
  String get retellAiReviewStatusAdded => '多说';

  @override
  String get retellAiReviewStatusCovered => '一致';

  @override
  String get retellAiReviewStatusDistorted => '误解';

  @override
  String get retellAiReviewStatusMissed => '遗漏';

  @override
  String get retellAiReviewStatusPartial => '片面';

  @override
  String get retellAiReviewStopRecording => '停止录音';

  @override
  String get retellAiReviewSuggestion => '建议';

  @override
  String get retellAiReviewTitle => 'AI 复述评估';

  @override
  String get retellAiReviewTooltip => 'AI 评估';

  @override
  String get retellAutoPlaybackEnable => '开启';

  @override
  String get retellAutoPlaybackKeepOff => '暂不开启';

  @override
  String get retellAutoPlaybackPromptMessage =>
      '开启后，复述后会自动播放录音，方便你及时纠正发音。你也可以随时在设置中修改。';

  @override
  String get retellAutoPlaybackPromptTitle => '复述后自动回听？';

  @override
  String get retellBriefingSentenceLevel => '逐句';

  @override
  String get retellBriefingSubtitle => '直接开始复述；想听原文点播放。';

  @override
  String get retellBriefingTitle => '段落复述';

  @override
  String get retellCompleteTitle => '复述完成';

  @override
  String get retellDisplayHide => '隐藏';

  @override
  String get retellDisplayHideAll => '全部隐藏';

  @override
  String get retellDisplayKeywordsOnly => '仅可见词';

  @override
  String get retellDisplayOriginal => '原文';

  @override
  String get retellDisplayShow => '显示';

  @override
  String get retellDisplayShowAll => '全部显示';

  @override
  String get retellDisplayTranslation => '译文';

  @override
  String get retellExitConfirmMessage => '当前段落进度将被保存。';

  @override
  String get retellExitConfirmTitle => '退出复述？';

  @override
  String get retellKeywordMethod => '可见词生成方式';

  @override
  String get retellKeywordMethodAi => 'AI';

  @override
  String get retellKeywordMethodOff => '关闭';

  @override
  String get retellKeywordMethodRandom => '随机';

  @override
  String get retellKeywordRatio => '可见词比例';

  @override
  String get retellListeningPhase => '认真听...';

  @override
  String retellParagraphDuration(String duration) {
    return '$duration秒';
  }

  @override
  String retellParagraphProgress(int current, int total) {
    return '第 $current/$total 段';
  }

  @override
  String retellPassInfo(int count) {
    return '已练习 $count 遍';
  }

  @override
  String get retellPauseMode => '段间停顿';

  @override
  String get retellPracticeAgain => '再来一遍';

  @override
  String get retellPreListenHint => '想听原文就点播放，直接开始复述';

  @override
  String get retellPromptLanguage => '复述模式';

  @override
  String get retellPromptLanguageOriginal => '看德语';

  @override
  String get retellPromptLanguageTranslation => '看译文';

  @override
  String get retellPromptLanguageTranslationDesc => '字幕显示 AI 译文而非德语，对照译文用德语复述。';

  @override
  String get retellRepeatCount => '每段重复次数';

  @override
  String get retellSettingsTitle => '复述设置';

  @override
  String get retellSkip => '跳过';

  @override
  String get retellSkippedSuffix => '已跳过';

  @override
  String get retellTitle => '段落复述';

  @override
  String get retry => '重试';

  @override
  String get exportCancelled => '已取消导出';

  @override
  String get retryDownload => '重试';

  @override
  String get retryTranscription => '重试';

  @override
  String get review => '复习';

  @override
  String get reviewBlindListenDesc => '再次盲听，感受理解力的变化';

  @override
  String get reviewBriefingTipDifficultPractice => '先盲听全文，听不懂再跟读加练。';

  @override
  String get reviewBriefingTipRetellSummary => '用 3-5 句话总结全文大意。';

  @override
  String get reviewCompletionReviewed => '复习条数';

  @override
  String get reviewDifficultPracticeCompleteTitle => '难句补练完成';

  @override
  String get reviewDifficultPracticeDesc => '重听全文，听不懂就跟读补练';

  @override
  String get reviewDifficultPracticeNone => '无需补练的难句，已自动完成';

  @override
  String reviewDifficultPracticeProgress(int current, int total) {
    return '第 $current/$total 句';
  }

  @override
  String get reviewDifficultPracticeTitle => '全文补练';

  @override
  String get reviewDue => '待复习';

  @override
  String get reviewReady => '可以复习了';

  @override
  String reviewReminderBody(String audioName, int round) {
    return '$audioName · 第$round轮复习时间到了';
  }

  @override
  String get reviewReminderSavedBody1 => '复习一下收藏的句子和单词吧';

  @override
  String get reviewReminderSavedBody10 => '听力靠积累，来复习收藏的句子';

  @override
  String get reviewReminderSavedBody2 => '听一遍收藏的句子，巩固记忆';

  @override
  String get reviewReminderSavedBody3 => '碎片时间听几句，积少成多';

  @override
  String get reviewReminderSavedBody4 => '收藏的句子在等你，来复习一下';

  @override
  String get reviewReminderSavedBody5 => '反复听才能记住，来复习吧';

  @override
  String get reviewReminderSavedBody6 => '收藏的好句子，多听几遍才是你的';

  @override
  String get reviewReminderSavedBody7 => '间隔重复是记忆的关键，来听一轮';

  @override
  String get reviewReminderSavedBody8 => '熟悉的句子再听一遍，会有新感觉';

  @override
  String get reviewReminderSavedBody9 => '收藏了就要复习，不然会忘';

  @override
  String get reviewRetellParagraphDesc => '再次复述，提升理解和表达能力';

  @override
  String get reviewRetellSummaryDesc => '概述全文，梳理整体脉络，检验学习效果';

  @override
  String get reviewRound0 => '首轮复习';

  @override
  String get reviewRound1 => '第二轮复习';

  @override
  String get reviewRound14 => '第六轮复习';

  @override
  String get reviewRound2 => '第三轮复习';

  @override
  String get reviewRound28 => '第七轮复习';

  @override
  String get reviewRound4 => '第四轮复习';

  @override
  String get reviewRound7 => '第五轮复习';

  @override
  String get reviewStatisticsAll => '全部';

  @override
  String get reviewStatisticsContent => '累计复习内容';

  @override
  String get reviewStatisticsContentExplanation => '至少完成过一次复习';

  @override
  String reviewStatisticsCurrentDue(String count) {
    return '现在可复习 $count';
  }

  @override
  String reviewStatisticsCurrentDueBreakdown(Object overdue, Object today) {
    return '其中 $overdue 项逾期，$today 项今天已到期';
  }

  @override
  String get reviewStatisticsDuration => '复习时长';

  @override
  String get reviewStatisticsEmptyRatings => '暂无评分记录';

  @override
  String get reviewStatisticsHistory => '历史足迹';

  @override
  String reviewStatisticsItemCount(int count) {
    return '$count 项';
  }

  @override
  String get reviewStatisticsLearningRhythm => '学习节奏';

  @override
  String get reviewStatisticsLoadError => '统计加载失败';

  @override
  String get reviewStatisticsRatings => '近 30 天记忆保持率';

  @override
  String get reviewStatisticsRecentPerformance => '近期表现';

  @override
  String get reviewStatisticsRetentionExplanation =>
      '每项内容仅统计首次复习结果。\n保持率 = (听懂了 + 轻松听懂) / 总数';

  @override
  String get reviewStatisticsRetentionRate => '保持率';

  @override
  String get reviewStatisticsReviewPlan => '复习安排';

  @override
  String get reviewStatisticsSentences => '收藏句子';

  @override
  String get reviewStatisticsStreak => '连续复习';

  @override
  String reviewStatisticsStreakExplanation(int count) {
    return '连续 $count 天都有复习记录';
  }

  @override
  String get reviewStatisticsTitle => '复习统计';

  @override
  String get reviewStatisticsTodayCompleted => '今日已复习';

  @override
  String get reviewStatisticsTodayOverview => '今日概览';

  @override
  String get reviewStatisticsTodayShort => '今天';

  @override
  String get reviewStatisticsTrend => '近 30 天复习趋势';

  @override
  String get reviewStatisticsTrendExplanation => '每天完成的不同收藏内容';

  @override
  String get reviewStatisticsUpcoming => '未来 7 天复习安排（含今天）';

  @override
  String get reviewStatisticsUpcomingExplanation => '每天到期的收藏内容';

  @override
  String get reviewStatisticsVocabulary => '收藏词汇';

  @override
  String get reviewStatusRemaining => '剩余';

  @override
  String reviewUnlockIn(int days) {
    return '$days天后解锁';
  }

  @override
  String reviewUnlockInHours(int hours) {
    return '$hours小时后解锁';
  }

  @override
  String get save => '保存';

  @override
  String get savedReviewReminderDescription => '通勤或睡前复习收藏内容，效果更好';

  @override
  String get savedReviewReminderSection => '收藏复习提醒';

  @override
  String get savedReviewReminderTime => '每日提醒时间';

  @override
  String get savedReviewReminderToggle => '收藏内容提醒';

  @override
  String get seconds => '秒';

  @override
  String get selectAll => '全选';

  @override
  String get selectAudioFile => '选择音频文件';

  @override
  String get selectAudioFolder => '选择文件夹';

  @override
  String get selectCollection => '合集（可选）';

  @override
  String get selectColor => '选择颜色';

  @override
  String get selectDifficulty => '感觉如何？';

  @override
  String get selectLanguage => '选择语言';

  @override
  String selectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get senseGroupLoadFailed => '意群拆分失败，请重试';

  @override
  String get senseGroupSignInRequiredMessage => '使用 AI 功能前，请先登录。';

  @override
  String get senseGroupSignInRequiredTitle => '登录后使用 AI 功能';

  @override
  String get sentenceAudioUnavailable => '音频文件不可用，无法播放。';

  @override
  String sentenceCountLabel(int count) {
    return '$count 句';
  }

  @override
  String get sentenceDetailLoadFailed => '字幕加载失败，请重试。';

  @override
  String get sentenceDetailRetry => '重试';

  @override
  String sentenceDuration(String duration) {
    return '$duration秒';
  }

  @override
  String get sentenceMenuActionFailed => '操作失败，请重试。';

  @override
  String get sentenceMenuExplain => 'AI 讲解';

  @override
  String get sentenceMenuSave => '收藏句子';

  @override
  String get sentenceMenuSaved => '已收藏';

  @override
  String get sentenceMenuUnsave => '取消收藏';

  @override
  String get sentenceMenuUnsaved => '已取消收藏';

  @override
  String get sentenceTranslationLoadFailed => '翻译失败，点击重试';

  @override
  String get settings => '设置';

  @override
  String get settingsSessionOnly => '设置仅对本次会话生效';

  @override
  String shadowingPassInfo(int count) {
    return '已练习 $count 遍';
  }

  @override
  String get showPlaybackSpeedButtonSubtitle => '在学习任务中显示倍速调节按钮。';

  @override
  String get showPlaybackSpeedButtonToggle => '显示倍速调节按钮';

  @override
  String get showRecommendationSubtitle => '在学习页显示「为你推荐」卡片';

  @override
  String get showRecommendationToggle => '显示推荐卡片';

  @override
  String get showTranscript => '显示字幕';

  @override
  String get showWeeklyChartSubtitle => '在学习页显示本周学习时长图';

  @override
  String get showWeeklyChartToggle => '显示周学习时长';

  @override
  String silenceSkipped(int seconds) {
    return '已跳过 $seconds 秒静音部分';
  }

  @override
  String get silenceThreshold => '静音阈值';

  @override
  String silenceThresholdValue(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get singleSentence => '单句播放';

  @override
  String get singleSentenceLoop => '单句循环';

  @override
  String get singleSentenceMode => '精听模式';

  @override
  String get skipSilenceDescription => '跳过句子之间较长的静音部分';

  @override
  String get skipSilenceTitle => '自动跳过静音';

  @override
  String get sleepTimer => '定时停止';

  @override
  String sleepTimerA11yActive(String time) {
    return '定时停止，剩余 $time，点击调整';
  }

  @override
  String sleepTimerMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get sleepTimerOff => '关闭定时';

  @override
  String get sortByDateAsc => '最早创建';

  @override
  String get sortByDateDesc => '最近创建';

  @override
  String get sortByNameAsc => '名称 (A-Z)';

  @override
  String get sortByNameDesc => '名称 (Z-A)';

  @override
  String get sortByOriginalDateAsc => '最早发布';

  @override
  String get sortByOriginalDateDesc => '最新发布';

  @override
  String get sortDefault => '默认';

  @override
  String get soundEffects => '音效';

  @override
  String get soundSettings => '声效';

  @override
  String get speechPermActionGrant => '授权';

  @override
  String get speechPermActionOpenSettings => '前往设置';

  @override
  String get speechPermDeniedHint => '你曾拒绝过权限，需要在系统设置中手动开启';

  @override
  String get speechPermDialogTitleDenied => '权限已被拒绝';

  @override
  String get speechPermDialogTitleRequest => '需要授权';

  @override
  String get speechPermDialogTitleRestricted => '设备已限制';

  @override
  String get speechPermItemMic => '麦克风';

  @override
  String get speechPermItemMicDesc => '录制你的朗读用于发音评估';

  @override
  String get speechPermRestrictedHint => '当前设备被家长控制或 MDM 限制，无法使用录音';

  @override
  String get speechPermStatusDenied => '已拒绝';

  @override
  String get speechPermStatusPending => '待授权';

  @override
  String get speechPermUnsupportedToast => '当前平台不支持录音';

  @override
  String get speechRecognition => '语音识别';

  @override
  String get splitSentenceHere => '从此处分句';

  @override
  String get stageBookmarkReview => '句子复习';

  @override
  String get stageBreakdownLessThanOneMin => '<1分';

  @override
  String get stageBreakdownListenShort => '听';

  @override
  String get stageBreakdownNoRecord => '当天没有学习记录';

  @override
  String get stageBreakdownNoStageData => '详细分布数据从此版本开始记录';

  @override
  String get stageBreakdownSpeakShort => '说';

  @override
  String get stageBreakdownTotal => '合计';

  @override
  String get stageFlashcard => '词汇复习';

  @override
  String get startButton => '开始';

  @override
  String get startLearning => '开始学习';

  @override
  String get startPractice => '开始练习';

  @override
  String get startTranscription => '开始转录';

  @override
  String get startupLocalDataErrorMessage => '数据暂时无法正常加载。请重试；如果问题持续，请联系我们。';

  @override
  String get startupLocalDataErrorTitle => '抱歉，出错了';

  @override
  String get startupLocalDataViewLogs => '查看日志';

  @override
  String get statDifficultSentences => '难句';

  @override
  String get statParagraphs => '段落';

  @override
  String get statSentences => '句子';

  @override
  String get stepBlindListening => '全文盲听';

  @override
  String get stepBlindListeningDesc => '挑战一下：盲听全文，抓住大意';

  @override
  String get stepFullTextRetelling => '全文复述';

  @override
  String get stepIntensiveListening => '逐句精听';

  @override
  String get stepIntensiveListeningDesc => '逐句听，理解并标记难句';

  @override
  String stepProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String stepProgressLabel(int current, int total, String stage) {
    return '步骤进度：$current/$total（$stage）';
  }

  @override
  String get stepRetelling => '段落复述';

  @override
  String get stepRetellingDesc => '挑战一下：用自己的话复述每段大意';

  @override
  String get stepShadowing => '全文跟读';

  @override
  String get stepShadowingDesc => '整篇逐句跟读，把每一句都练熟';

  @override
  String get stop => '停止';

  @override
  String get stopPlayback => '停止播放';

  @override
  String get storage => '数据';

  @override
  String streakDays(int count) {
    return '连续 $count 天';
  }

  @override
  String get study => '学习';

  @override
  String get studyDurationNoRecords => '暂无学习记录';

  @override
  String get studyLookupEntry => '查词';

  @override
  String get studyTasks => '学习任务';

  @override
  String studyTimeHoursMinutes(int hours, int minutes) {
    return '$hours小时$minutes分钟';
  }

  @override
  String studyTimeMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String subStageLabelFirstLearn(String subStage) {
    return '首次学习 - $subStage';
  }

  @override
  String subStageLabelReview(String reviewName, String subStage) {
    return '$reviewName - $subStage';
  }

  @override
  String get subscribePodcast => '订阅 Podcast';

  @override
  String get subtitleAddSentenceHere => '添加句子';

  @override
  String get subtitleEditSentenceText => '编辑文字';

  @override
  String get subtitleEditorVideoLoadFailed => '画面加载失败，仍可正常编辑字幕。';

  @override
  String get subtitleEditsSaved => '字幕修改已保存。';

  @override
  String get subtitleStripDialogueDashes => '去掉行首破折号';

  @override
  String get subtitleStripDialogueDashesDone => '已去掉行首破折号';

  @override
  String get subtitleStripDialogueDashesNone => '没有需要去掉的行首破折号';

  @override
  String get subtitleErrorEmptyTitle => '未发现字幕内容';

  @override
  String get subtitleErrorGenericTitle => '上传失败';

  @override
  String get subtitleErrorInvalidTitle => '字幕格式无效';

  @override
  String get subtitleErrorUnsupportedTitle => '不支持的字幕格式';

  @override
  String get subtitleFileEmpty => '字幕文件为空或已损坏，未发现任何字幕条目。';

  @override
  String get subtitleFontSize => '字号';

  @override
  String get subtitleFontSizeDecrease => '缩小字号';

  @override
  String get subtitleFontSizeIncrease => '放大字号';

  @override
  String get subtitleFontWeight => '粗细';

  @override
  String get subtitleFontWeightDecrease => '变细';

  @override
  String get subtitleFontWeightIncrease => '加粗';

  @override
  String get subtitleFormatInvalid => '字幕格式无效，仅支持标准的 SRT 或 VTT 文件。';

  @override
  String get subtitleInsertSentenceAbove => '在上方插入句子';

  @override
  String get subtitleInsertSentenceBelow => '在下方插入句子';

  @override
  String get subtitleInsertSentenceNoGap => '这里没有空隙，可先拖动边界留出位置';

  @override
  String get subtitleNewSentenceHint => '输入新句子';

  @override
  String get subtitleNewWordHint => '新词';

  @override
  String get subtitlePairedBadge => '已匹配字幕，将一并导入';

  @override
  String get subtitleTextEditHint => '回车保存 · Esc 取消';

  @override
  String get subtitleTextPreview => '预览';

  @override
  String get subtitleTextSettings => '字幕文字';

  @override
  String subtitleUnsupportedFormat(String ext) {
    return '不支持 .$ext 格式的字幕，仅支持 SRT 和 VTT 文件。';
  }

  @override
  String get tagName => '标签名称';

  @override
  String get tapBookmarkIcon => '点击句子旁的书签图标收藏';

  @override
  String get tapToCreateCollection => '点击 + 创建第一个合集';

  @override
  String get termsOfService => '服务条款';

  @override
  String get themeMode => '主题';

  @override
  String get themeModeDark => '深色模式';

  @override
  String get themeModeLight => '浅色模式';

  @override
  String get themeModeSystem => '跟随系统';

  @override
  String timeAgoHours(int hours) {
    return '$hours小时前';
  }

  @override
  String get timeAgoJustNow => '刚刚';

  @override
  String timeAgoMinutes(int minutes) {
    return '$minutes分钟前';
  }

  @override
  String timeFromNowSeconds(int seconds) {
    return '$seconds秒后';
  }

  @override
  String get timeMachine => '时光机';

  @override
  String get timeMachineCurrentTime => '当前调试时间';

  @override
  String get timeMachineReset => '恢复系统时间';

  @override
  String get timeMachineSelectDate => '选择日期';

  @override
  String get timeMachineSelectTime => '选择时间';

  @override
  String get timeMachineUseSystemTime => '使用系统时间';

  @override
  String get times => '次';

  @override
  String get todayNewWordsShort => '新词';

  @override
  String get todayStudyTimeShort => '今日';

  @override
  String get transcript => '字幕';

  @override
  String transcriptionAudioDuration(Object duration) {
    return '时长：$duration';
  }

  @override
  String transcriptionAudioFileSize(Object size) {
    return '文件大小：$size';
  }

  @override
  String get transcriptionAudioUnknown => '未检测到';

  @override
  String get transcriptionComplete => '完成！';

  @override
  String get transcriptionCompressing => '音频压缩中…';

  @override
  String get transcriptionDamagedConfirmMessage => '该音频可能已损坏或格式不兼容，仍要转录吗？';

  @override
  String get transcriptionDamagedConfirmTitle => '音频可能损坏';

  @override
  String get transcriptionEmptyResult => '未检测到语音';

  @override
  String get transcriptionEmptyResultHint => '音频可能包含过多背景噪音。';

  @override
  String get transcriptionErrorApiDeprecated => '当前应用版本已不再受支持，请更新应用。';

  @override
  String get transcriptionErrorAudioExpired => '已上传的音频已过期，请重试。';

  @override
  String get transcriptionErrorAudioNotFound => '未找到已上传的音频，请重试。';

  @override
  String transcriptionErrorCompressedFileTooLarge(int maxMb) {
    return '压缩后文件仍超过 ${maxMb}MB';
  }

  @override
  String get transcriptionErrorAudioExtractionFailed => '无法从视频中提取音轨，请重试';

  @override
  String get transcriptionErrorCompression => '音频压缩失败，请检查音频后重试';

  @override
  String get transcriptionErrorConnection => '无法连接服务器';

  @override
  String transcriptionErrorFileTooLarge(int maxMb) {
    return '文件过大（最大 ${maxMb}MB）';
  }

  @override
  String get transcriptionErrorRequestInvalid => '转录请求无效，请更新应用后重试。';

  @override
  String get transcriptionErrorServer => '请检查音频是否正常，稍后再试';

  @override
  String get transcriptionErrorTimeout => '请求超时，请重试';

  @override
  String get transcriptionErrorUnknown => '请检查音频是否正常，稍后再试';

  @override
  String get transcriptionFailed => '转录失败';

  @override
  String get transcriptionProcessing => '转录中…';

  @override
  String transcriptionSegmentProgress(int current, int total) {
    return '第 $current/$total 段';
  }

  @override
  String get transcriptionSignInRequiredMessage =>
      'AI 转录需要使用云端转录服务。登录后可以继续用 AI 生成字幕。';

  @override
  String get transcriptionSignInRequiredTitle => '登录后使用 AI 转录';

  @override
  String get transcriptionSilentConfirmMessage => '该音频疑似全程静音、无人声，仍要转录吗？';

  @override
  String get transcriptionSilentConfirmProceed => '仍要转录';

  @override
  String get transcriptionSilentConfirmTitle => '音频疑似为空';

  @override
  String get transcriptionUploading => '上传中…';

  @override
  String get unclearAutoSaveDialogConfirm => '知道了';

  @override
  String get unclearAutoSaveDialogHint => '随时可在「我的 → 学习设置」中修改。';

  @override
  String get unclearAutoSaveDialogMessage => '点「听不太懂」时，会自动收藏本句，方便你之后集中复习。';

  @override
  String get unclearAutoSaveDialogTitle => '自动收藏听不懂的句子';

  @override
  String get unclearAutoSaveSwitchOff => '关闭';

  @override
  String get unclearAutoSaveSwitchOn => '开启';

  @override
  String get undo => '撤销';

  @override
  String get unitDay => '天';

  @override
  String get unitHour => '小时';

  @override
  String get unitItem => '项';

  @override
  String get unitMinute => '分钟';

  @override
  String get unitSecond => '秒';

  @override
  String get unlockReviewNow => '立即解锁';

  @override
  String get unpinAudio => '取消置顶';

  @override
  String get unpinCollection => '取消置顶';

  @override
  String upcomingReviews(int count) {
    return '待解锁 ($count)';
  }

  @override
  String updateAvailable(String version) {
    return '发现新版本 v$version';
  }

  @override
  String get updateLater => '稍后提醒';

  @override
  String get updateNow => '立即更新';

  @override
  String updatedOn(String date) {
    return '更新于 $date';
  }

  @override
  String get uploadTranscript => '上传字幕';

  @override
  String get version => '版本';

  @override
  String get videoHideTrack => '隐藏画面';

  @override
  String get videoLoadFailed => '视频加载失败';

  @override
  String get videoLoading => '正在加载视频…';

  @override
  String get videoRetry => '重试';

  @override
  String get viewSentenceExplanation => '查看句子讲解';

  @override
  String get viewSourceCode => '开源项目';

  @override
  String get warmUpCardBadge => '推荐先做';

  @override
  String get warmUpCardSubtitle => '先听一遍，抓住大意，不必听懂每句';

  @override
  String get warmUpCardTitle => '听前预热';

  @override
  String get waveformAudioMissing => '没有找到音频，仍可在下方编辑字幕。';

  @override
  String get waveformLoadFailed => '波形生成失败，仍可在下方编辑字幕。';

  @override
  String waveformLoading(int progress) {
    return '正在加载波形 $progress%';
  }

  @override
  String get waveformRetry => '重试';

  @override
  String get waveformZoom => '缩放';

  @override
  String get waveformZoomIn => '放大波形';

  @override
  String get waveformZoomOut => '缩小波形';

  @override
  String get weekStudyTimeShort => '本周';

  @override
  String get wholeTextLoop => '整篇循环';

  @override
  String wordCountLabel(int count) {
    return '$count 词';
  }

  @override
  String get wordEditAction => '编辑';

  @override
  String get wordHighlightDescription => '播放原音时高亮当前读到的单词';

  @override
  String get wordHighlightTitle => '逐词高亮';

  @override
  String get germanVoiceSpeaker => '德语发音人';

  @override
  String get asrBackendCloudWhisper => '云端 Whisper';

  @override
  String get asrBackendSystem => '系统识别';

  @override
  String get asrBackendIntro =>
      '跟读与复述的识别后端。云端 Whisper 需联网并上传录音，德语识别更准；系统识别仅在 iOS 可用，是否离线取决于系统，不保证绝对准确。';

  @override
  String get asrBackendCloudWhisperRecommended => '云端 Whisper（推荐）';

  @override
  String get asrBackendCloudWhisperSubtitle =>
      '自建独服 Large-v3-Turbo，需联网并上传录音，德语识别更准';

  @override
  String get asrBackendSystemSubtitle =>
      'Apple 系统语音识别，可能需联网，是否离线取决于系统，准确率因设备而异';

  @override
  String get asrBackendSystemUnavailableSubtitle =>
      '系统识别仅支持 iOS；当前设备不支持设备端识别，已保存此项时仍会录音并上传云端识别';

  @override
  String get asrBackendUnavailable => '不可用';

  @override
  String get asrBackendSystemUnavailableLabel => '系统识别（不可用）';

  @override
  String get asrBackendSavedPlatformNotice =>
      '当前保存的是「系统识别」，但此设备不支持设备端识别；实际仍会录音并上传云端识别。';

  @override
  String get other => '其它';

  @override
  String get aboutEchoLoop => '关于 Echo Loop';

  @override
  String get helpAndSupport => '帮助与支持';

  @override
  String get appInformation => '应用信息';

  @override
  String get favoriteReviewLearnAhead => '提前学习';

  @override
  String get favoriteReviewLearnAheadHint => '复习完其他卡片后，提前复习此时间内到期的卡片';

  @override
  String get favoriteReviewLearnAheadOff => '不提前';

  @override
  String favoriteReviewLearnAheadMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get aiQuotaNextReset => '下次重置';

  @override
  String get aiQuotaWaitForResetMessage => '积分重置后可继续使用 AI 功能。';

  @override
  String get importVideoFromGallery => '从相册导入';

  @override
  String get selectVideo => '选择视频';

  @override
  String get pickVideoFailed => '无法读取视频，请检查相册权限后重试';

  @override
  String get aiQuotaPauseTitle => 'AI 辅助暂时休息一下';

  @override
  String get aiQuotaPauseBody => '近期使用较频繁，AI 辅助已暂时停用，稍后将自动恢复。';

  @override
  String get aiQuotaResumeAt => '恢复时间';

  @override
  String get aiQuotaPauseMessage => 'AI 辅助已暂时停用，稍后将自动恢复。';

  @override
  String get aiQuotaPausedRecording => '云端识别暂时停用，录音已保存';

  @override
  String get collectionContentLoading => '正在加载资料…';

  @override
  String get collectionContentLoadFailed => '资料加载失败，下拉重试';

  @override
  String get collectionContentLoadFailedBadge => '加载失败';

  @override
  String get podcastRefreshFailedBadge => '刷新失败';

  @override
  String removeFromCollectionBatchConfirm(int count) {
    return '删除 $count 项？';
  }

  @override
  String get favoriteReviewAdvanceMode => '复习模式';

  @override
  String get favoriteReviewAdvanceModeManual => '手动';

  @override
  String get favoriteReviewAdvanceModeAuto => '自动';

  @override
  String get favoriteReviewAutoAdvanceDelay => '等待时长';

  @override
  String get favoriteReviewAutoAdvanceDelayHint => '播放结束后自动执行下一步前的等待时间';

  @override
  String favoriteReviewAutoAdvanceDelaySeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get favoriteReviewAutoAdvanceCountdown => '倒计时结束后自动执行';

  @override
  String get feedback => '反馈与建议';

  @override
  String get favoriteSignInRequiredTitle => '登录后收藏';

  @override
  String get favoriteSignInRequiredMessage => '收藏会同步到你的账号，登录后即可保存。';

  @override
  String get playGapTitle => '播放句间间隔';

  @override
  String get playGapDescription => '播放句子之间的画面和声音，避免句子切换时画面跳动';

  @override
  String get playGapVideoTitle => '视频素材';

  @override
  String get playGapAudioTitle => '音频素材';

  @override
  String get skipSilenceTakenOverByPlayGap => '已由播放句间间隔接管视频与音频素材，不再跳过静音';

  @override
  String get authWelcomeBackSubtitle => '登录账号，继续你的德语学习';

  @override
  String get sortManual => '手动排序';

  @override
  String get dragToReorder => '拖动排序';

  @override
  String get manualOrderSaveFailed => '排序保存失败，请重试';

  @override
  String get listenAndRepeatAutoPlaybackPromptTitle => '跟读后自动回听？';

  @override
  String get listenAndRepeatAutoPlaybackPromptMessage =>
      '开启后，跟读后会自动播放录音，方便你及时纠正发音。你也可以随时在设置中修改。';

  @override
  String get favoriteReviewAutoAdvancePromptTitle => '收藏复习自动推进？';

  @override
  String get favoriteReviewAutoAdvancePromptMessage =>
      '开启后，卡片将自动翻面并进入下一张。可随时在复习设置中调整。';

  @override
  String get studyFavoriteSentences => '收藏句子';

  @override
  String get studyFavoriteVocabulary => '收藏词汇';

  @override
  String get favoriteReviewStudyPageMinDueCount => '学习页显示条件';

  @override
  String get favoriteReviewStudyPageMinDueCountHint =>
      '收藏句子或收藏词汇到期达到此数量时，在学习页显示对应的复习入口';

  @override
  String favoriteReviewStudyPageMinDueCountValue(int count) {
    return '$count 个';
  }

  @override
  String get autoPlayListenAndRepeatRecordingToggle => '自动播放跟读录音';

  @override
  String get autoPlayListenAndRepeatRecordingSubtitle =>
      '跟读结束后自动回听自己的录音，用于对照和纠音';

  @override
  String get languageGerman => '德语';

  @override
  String get subtitleHistory => '字幕历史';

  @override
  String get subtitleHistoryEmpty => '还没有历史版本。';

  @override
  String get subtitleHistoryRestore => '恢复';

  @override
  String get subtitleHistoryRestored => '已恢复到该版本。';

  @override
  String get subtitleHistoryFailed => '恢复失败。';

  @override
  String get subtitleHistoryHint => '字幕被覆盖或清空前会保留在这里。';

  @override
  String subtitleHistoryMeta(int sentences, int words) {
    return '$sentences 句 · $words 词';
  }

  @override
  String get chooseSubtitleTrack => '选择字幕轨';

  @override
  String get chooseSubtitleTrackHint => '选择要提取的文本字幕轨，德语轨排在最前；图片和强制字幕已跳过';

  @override
  String get subtitleTrackUnknownLanguage => '未标注语言';

  @override
  String get subtitleTrackUntitled => '未命名';

  @override
  String customAiSavedSwitch(String label) {
    return '已保存并切换到「$label」';
  }

  @override
  String customAiSwitched(String label) {
    return '已切换到「$label」';
  }

  @override
  String get customAiTitle => '自定义 AI 模型';

  @override
  String get customAiAdd => '新增配置';

  @override
  String get customAiIntro1 => '可以保存多套 OpenAI 兼容端点（Base URL / API Key / 模型）。';

  @override
  String get customAiIntro2 => '点一下列表中的配置即可切换，翻译、解析、意群、查词、评测和 AI 助教马上改用当前选中这套。';

  @override
  String get customAiEmpty => '还没有保存的配置';

  @override
  String get customAiEmptyHint => '新增一套后，AI 功能会直接使用你的模型。';

  @override
  String get customAiCurrent => '当前';

  @override
  String get customAiEdit => '编辑';

  @override
  String get customAiUrlRequired => '请先填写 Base URL';

  @override
  String get customAiEmptyModels => '接口返回了空的模型列表';

  @override
  String customAiModelsFetched(int count) {
    return '已获取 $count 个模型，在下方选择';
  }

  @override
  String get customAiUrlModelRequired => '请填写 Base URL 和模型';

  @override
  String customAiSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get customAiDeleteTitle => '删除这套配置？';

  @override
  String customAiDeleteBody(String label) {
    return '「$label」会从列表移除；如果它是当前配置，AI 功能会切换到另一套或回到默认模型。';
  }

  @override
  String get customAiCancel => '取消';

  @override
  String get customAiDelete => '删除';

  @override
  String get customAiEditTitle => '编辑 AI 配置';

  @override
  String get customAiNewTitle => '新增 AI 配置';

  @override
  String get customAiEditorIntro =>
      '填入自己的 OpenAI 兼容端点。保存后会立即切换为当前配置，翻译、解析、意群、查词、评测和 AI 助教都会用这套模型。';

  @override
  String get customAiNameOptional => '名称（可选）';

  @override
  String get customAiNameExample => '例如 DeepSeek 官方';

  @override
  String get customAiShow => '显示';

  @override
  String get customAiHide => '隐藏';

  @override
  String get customAiModel => '模型';

  @override
  String get customAiRefreshing => '刷新中…';

  @override
  String get customAiRefreshModels => '刷新模型列表';

  @override
  String get customAiPickFromList => '从列表选择模型';

  @override
  String get customAiSelectModel => '选择模型';

  @override
  String get customAiSaving => '保存中…';

  @override
  String get customAiSaveAndSwitch => '保存并切换';

  @override
  String get customAiDefaultProfile => '内置默认模型';

  @override
  String get customAiDefaultProfileHint => '使用自建默认模型，不发送自定义 API Key';

  @override
  String get customAiSwitchedDefault => '已切回内置默认模型';

  @override
  String get customAiTestConnection => '测试连通';

  @override
  String get customAiTesting => '测试中…';

  @override
  String customAiTestSuccess(int ms) {
    return '连接成功（$ms ms）';
  }

  @override
  String get customAiConfiguredModel => '配置模型';

  @override
  String get customAiActualModel => '实际返回模型';

  @override
  String get customAiActualModelUnknown => '端点未返回模型名';

  @override
  String get customAiActualModelDifferent => '与配置不同';

  @override
  String customAiLastActualModel(String model) {
    return '最近实际返回：$model';
  }

  @override
  String get customAiNoActualModelYet => '尚未收到实际模型回报';

  @override
  String customAiConnectivityFailed(String message) {
    return '连通测试失败：$message';
  }

  @override
  String get settingsDefaultModel => '默认模型';

  @override
  String dictAiArticleCases(String nom, String akk, String dat, String gen) {
    return '定冠词变格：Nom. $nom · Akk. $akk · Dat. $dat · Gen. $gen';
  }

  @override
  String dictAiPluralCases(String nom, String akk, String dat, String gen) {
    return '复数定冠词变格：Nom. $nom · Akk. $akk · Dat. $dat · Gen. $gen';
  }

  @override
  String get favoritesExportAnkiAudioOption => '附带原声音频（ZIP）';

  @override
  String get favoritesExportAnkiAudioOptionHint => '按句子时间裁出素材原声，Anki 卡片可听原话';

  @override
  String get favoritesExportAnkiAudioHint =>
      'ZIP 内 notes.txt 用于导入；把 media 目录里的音频复制到 Anki 的 collection.media 后再导入。';

  @override
  String get dictationPracticeTitle => '听写训练';

  @override
  String get dictationPracticePrompt => '听原句，写出你听到的德语句子。';

  @override
  String get dictationPracticePlay => '播放原句';

  @override
  String get dictationPracticeInputHint => '在这里输入德语句子';

  @override
  String get dictationPracticeCheck => '检查';

  @override
  String get dictationPracticeRetry => '再听一次';

  @override
  String dictationPracticeScore(int correct, int total, int percent) {
    return '正确 $correct/$total · 正确率 $percent%';
  }

  @override
  String dictationPracticeUmlautHint(String words) {
    return '变音符号：$words 请写 ä/ö/ü/ß（ae/oe/ue/ss 不算正确）';
  }

  @override
  String get dictationPracticeWrongTitle => '需要改的词';

  @override
  String get dictationPracticeAllCorrect => '全对！';

  @override
  String get dictationModeLabel => '判定标准';

  @override
  String get dictationModeLenient => '宽松（只听懂）';

  @override
  String get dictationModeStandard => '德语正字法';

  @override
  String get dictationModeExam => '考试（含标点）';

  @override
  String get dictationPracticeBlank => '请先输入内容';

  @override
  String dictationPracticeExtraHint(String words) {
    return '多写的词：$words';
  }

  @override
  String get subtitleShowTranslation => '双语字幕（德语 + 母语译文）';

  @override
  String get subtitleShowTranslationHint => '在所有字幕列表中自动显示母语译文；会消耗 AI 翻译额度';

  @override
  String get wrongWordsTitle => '错词本';

  @override
  String get wrongWordsEmpty => '还没有错词。听写中写错的词会自动收进来。';

  @override
  String get wrongWordsClear => '清空错词本';

  @override
  String get wrongWordsClearConfirm => '确定清空全部错词吗？';

  @override
  String get wrongWordsSourceDictation => '听写';

  @override
  String get wrongWordsSettingsSubtitle => '听写错词自动收集，支持逐个删除';

  @override
  String get cefrListeningTitle => 'CEFR 听力测评';

  @override
  String get cefrListeningIntro => '听音频，选出正确答案。共 12 题，约 3 分钟，结果仅作自评参考。';

  @override
  String get cefrListeningPlay => '播放听力';

  @override
  String cefrListeningQuestion(int current, int total) {
    return '第 $current/$total 题';
  }

  @override
  String get cefrListeningNext => '下一题';

  @override
  String get cefrListeningFinish => '查看结果';

  @override
  String cefrListeningResult(int correct, int total) {
    return '答对 $correct/$total';
  }

  @override
  String cefrListeningLevelLabel(String level) {
    return '估算等级：$level';
  }

  @override
  String get cefrListeningBelowA1 => 'A1 以下';

  @override
  String get cefrListeningRetry => '重新测评';

  @override
  String get cefrListeningSettingsSubtitle => '12 题听力理解，估算 CEFR 等级（自评参考）';

  @override
  String get cefrListeningNoAnswer => '请先选择一个答案';

  @override
  String get pronunciationDrillTitle => '发音专项训练';

  @override
  String get pronunciationDrillIntro => '听最小对立词，选出你听到的词；答完可录音跟读评分。';

  @override
  String get pronunciationDrillPlay => '播放发音';

  @override
  String get pronunciationDrillNext => '下一题';

  @override
  String get pronunciationDrillFinish => '查看结果';

  @override
  String pronunciationDrillScore(int correct, int total) {
    return '答对 $correct/$total';
  }

  @override
  String get pronunciationDrillRetry => '再练一次';

  @override
  String get pronunciationDrillSettingsSubtitle =>
      '元音长短、变音、ich-Laut、词尾清浊听辨与录音跟读评分';

  @override
  String get speechRegionTitle => '德语地区变体';

  @override
  String get speechRegionSubtitle =>
      '评分时把奥地利/瑞士常用词归一为标准德语（如 Jänner/Januar、Velo/Fahrrad）；德语转写会附带地区提示词，基础语言仍为 de。';

  @override
  String get pronunciationDrillRecord => '录音跟读';

  @override
  String get pronunciationDrillRecordStop => '结束录音';

  @override
  String get pronunciationDrillProcessing => '正在评分…';

  @override
  String pronunciationDrillRecordScore(int score, String text) {
    return '跟读评分 $score% · 识别：$text';
  }

  @override
  String get pronunciationDrillRecordFailed => '录音评分失败，请重试';

  @override
  String deleteConfirmTitle(String name) {
    return '删除「$name」？';
  }

  @override
  String get deleteLearningDataKeepFileHint =>
      '学习记录和收藏的句子、词汇将一并删除，不可恢复。媒体文件会保留。';

  @override
  String get favoritesEditVocabulary => '编辑';

  @override
  String get favoritesEditVocabularyLabel => '显示文本';

  @override
  String get favoritesEditVocabularyEmpty => '内容不能为空';

  @override
  String favoritesEditVocabularyTooLong(int max) {
    return '最多 $max 个字符';
  }

  @override
  String get senseGroupWordTimestampsMissing => '导入的字幕没有词级时间戳，无法播放意群，可尝试云端转录';

  @override
  String get discoverCategoryAll => '全部';

  @override
  String get removeCollection => '移除';

  @override
  String removeCollectionConfirmTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String get deleteLearningDataHint => '学习记录和收藏的句子、词汇将一并删除，不可恢复。';

  @override
  String get subtitleSplitAtCursor => '在光标处分句';

  @override
  String get mediaNotDownloadedTapToDownload => '素材未下载，点击此处下载';

  @override
  String get mediaFailedTapToRetry => '素材下载失败，点击此处重试';

  @override
  String get favoriteSentenceTextPending => '打开并下载素材和字幕后显示句子';

  @override
  String get deleteKeepFavorites => '删除并保留收藏';

  @override
  String get deleteKeepFavoritesHint => '学习进度和字幕将删除；收藏的句子和词汇会保留，但不再关联这段音频。';

  @override
  String get favoritesExportAnkiExample => '例句';

  @override
  String get favoritesExportAnkiSourceMaterial => '来源素材';

  @override
  String get favoritesExportAnkiSourceSentence => '来源句';

  @override
  String get favoritesExportAnkiSentenceTag => 'echoloop 句子';

  @override
  String get favoritesExportAnkiVocabularyTag => 'echoloop 德语 词汇';

  @override
  String get germanVoiceSettingsTitle => '德语发音人';

  @override
  String get germanVoiceSettingsIntro =>
      '单词与例句发音由自建 Fish Audio 网关合成，切换后新发音立即生效。';

  @override
  String get germanVoiceDe1Name => '男声 · 清晰朗读 (Vorlesen)';

  @override
  String get germanVoiceDe1Desc => '推荐：字正腔圆，最接近教材标准录音';

  @override
  String get germanVoiceDe2Name => '女声 · 清亮播读 (Christa)';

  @override
  String get germanVoiceDe2Desc => '年轻清亮女声，自然流畅';

  @override
  String get germanVoiceDe3Name => '男声 · 专业平稳 (German)';

  @override
  String get germanVoiceDe3Desc => '成熟稳重男中音，纪录片风格';

  @override
  String get germanVoiceDe4Name => '女声 · 播报清晰 (Ansagestimme)';

  @override
  String get germanVoiceDe4Desc => '德国电台新闻播报腔';

  @override
  String get germanVoiceDe5Name => '中性 · Catrinja';

  @override
  String get germanVoiceDe5Desc => '现代德语口语声线';

  @override
  String get germanVoiceDe6Name => '女声 · C13';

  @override
  String get germanVoiceDe6Desc => '自然德语女声';

  @override
  String pronunciationDrillRecordSummary(int average, int count) {
    return '录音跟读平均 $average 分（$count 题）';
  }

  @override
  String get pronunciationDrillRetryWrong => '重练错题';

  @override
  String get pronunciationDrillAnswerFirst => '先选出听到的词';

  @override
  String get wrongWordsReview => '复习';

  @override
  String get wrongWordsReviewTitle => '错词复习';

  @override
  String get wrongWordsReviewEmpty => '现在没有到期的错词。答对后复习间隔按 1、3、7、14、30 天逐步拉长。';

  @override
  String get wrongWordsReviewInputHint => '输入正确的单词';

  @override
  String get wrongWordsReviewCheck => '检查';

  @override
  String get wrongWordsReviewNext => '下一个';

  @override
  String get wrongWordsReviewCorrect => '答对了';

  @override
  String wrongWordsReviewWrong(String word) {
    return '写错了，正确答案：$word';
  }

  @override
  String get wrongWordsReviewNoContext => '写出正确拼写';

  @override
  String wrongWordsReviewDone(int correct, int total) {
    return '本轮复习完成——答对 $correct / $total';
  }

  @override
  String wrongWordsWrote(String text) {
    return '写成了：$text';
  }

  @override
  String get hideTranscript => '隐藏字幕';

  @override
  String get savedOnly => '仅收藏';

  @override
  String get intensiveListenScopeLabel => '精听范围';

  @override
  String get exitWithoutResumePointMessage => '本次练习范围不记录断点，下次从头开始。';

  @override
  String get practiceModeTitle => '练习模式';

  @override
  String get practiceModeDragHint => '上下滑动 · 松手应用';

  @override
  String get practiceModeBlindListening => '盲听';

  @override
  String get practiceModeFullDictation => '整句听写';

  @override
  String get practiceModeTypedCloze => '填空听写';

  @override
  String get practiceModeWordBankCloze => '选词听写';

  @override
  String get practiceModeBlindListeningDesc => '不看字幕逐句听，需要时可以偷看';

  @override
  String get practiceModeFullDictationDesc => '写出整句，播完停在当前句';

  @override
  String get practiceModeTypedClozeDesc => '写出空缺的单词，播完停在当前句';

  @override
  String get practiceModeWordBankClozeDesc => '从候选词中选出空缺的单词，播完停在当前句';

  @override
  String get practiceModeWordBankClozeCaution => '选词听写易产生听懂的错觉，建议优先使用填空或整句听写。';

  @override
  String get dictationBlankRatio => '挖空比例';

  @override
  String dictationBlankRatioHint(int count) {
    return '每句最多 $count 个空';
  }

  @override
  String get dictationInputHint => '写下你听到的句子';

  @override
  String dictationBlankLabel(int index) {
    return '第 $index 空';
  }

  @override
  String get dictationCheck => '检查';

  @override
  String get dictationShowAnswer => '显示答案';

  @override
  String get dictationRestart => '重做';

  @override
  String dictationScore(int correct, int total) {
    return '$correct/$total 个词正确';
  }

  @override
  String get dictationAllCorrect => '全部正确';

  @override
  String get dictationYourAnswer => '你的答案';

  @override
  String get dictationCorrectAnswer => '正确答案';

  @override
  String get dictationNoWords => '这句话没有可听写的单词';

  @override
  String get miniPlayerOpen => '小窗播放';

  @override
  String get miniPlayerOpenFailed => '无法切换到小窗，请重试';

  @override
  String get miniPlayerRestore => '还原窗口';

  @override
  String get miniPlayerSettings => '小窗设置';

  @override
  String get miniPlayerShowControls => '显示播放控制';

  @override
  String get miniPlayerCloseSettings => '关闭小窗设置';

  @override
  String get miniPlayerShowSubtitle => '字幕';

  @override
  String get miniPlayerShowVideo => '画面';

  @override
  String get miniPlayerOpacity => '不透明度';

  @override
  String get miniPlayerSubtitleSize => '字号';

  @override
  String get miniPlayerAutoSize => '自动';

  @override
  String get miniPlayerLoopSettings => '循环设置';

  @override
  String get miniPlayerRewind => '后退 10 秒';

  @override
  String get miniPlayerFastForward => '前进 10 秒';

  @override
  String get miniPlayerSubtitleColor => '颜色';

  @override
  String get miniPlayerStyle => '样式';

  @override
  String get miniPlayerStyleLight => '白色';

  @override
  String get miniPlayerStyleDark => '深色';

  @override
  String get miniPlayerStyleAuto => '自动';

  @override
  String get miniPlayerColorDefault => '默认';

  @override
  String get miniPlayerColorYellow => '黄色';

  @override
  String get miniPlayerColorGreen => '绿色';

  @override
  String get miniPlayerColorBlue => '蓝色';

  @override
  String get miniPlayerColorOrange => '橙色';

  @override
  String get miniPlayerColorPink => '粉色';

  @override
  String get favoritesItemReview => '复习';
}
