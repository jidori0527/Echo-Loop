// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get about => 'About';

  @override
  String get account => 'Account';

  @override
  String get activityCalendar => 'Activity Calendar';

  @override
  String get activityDayCheckedInSemantics => ', daily goal completed';

  @override
  String get activityLegendCheckedIn => 'Daily goal completed';

  @override
  String get add => 'Add';

  @override
  String get addAudio => 'Add Audio';

  @override
  String get addAudioFailed => 'Failed to add audio';

  @override
  String get addAudioToCollection => 'Add Audio or Video';

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get addSubtitle => 'Add Subtitle';

  @override
  String get addToMyCollections => 'Add to My Collections';

  @override
  String get added => 'Added';

  @override
  String addedOn(String date) {
    return 'Added: $date';
  }

  @override
  String get aiAnalysis => 'Analysis';

  @override
  String get aiAnalysisFailed => 'Analysis failed, please retry';

  @override
  String get aiGrammar => 'Grammar';

  @override
  String get aiListening => 'Listening tips';

  @override
  String get aiLoadFailed => 'Failed to load, tap to retry';

  @override
  String get aiNoAnalysis => 'No AI analysis available';

  @override
  String get aiQuotaExceededDismiss => 'Got it';

  @override
  String get aiQuotaExceededGenericTitle => 'Not enough AI credits';

  @override
  String get aiQuotaExceededMessage =>
      'You\'ve used up the free AI quota. Try again after it resets, or configure your own API key in AI settings.';

  @override
  String get aiQuotaFeatureAnalysis => 'AI sentence analysis';

  @override
  String get aiQuotaFeatureChat => 'AI assistant';

  @override
  String get aiQuotaFeatureDisabledMessage =>
      'This feature is temporarily unavailable.';

  @override
  String get aiQuotaFeatureDisabledTitle =>
      'This AI feature is currently disabled';

  @override
  String get aiQuotaFeatureListenRepeat => 'Cloud recognition';

  @override
  String get aiQuotaFeatureRetellReview => 'AI retell review';

  @override
  String get aiQuotaFeatureSenseGroup => 'AI sentence chunking';

  @override
  String get aiQuotaFeatureTranscription => 'AI subtitle transcription';

  @override
  String get aiQuotaFeatureTranslation => 'AI translation';

  @override
  String get aiQuotaFeatureWordAnalysis => 'AI word analysis';

  @override
  String aiQuotaPaidResetMessage(String resetDate) {
    return 'AI assistance is paused until $resetDate.';
  }

  @override
  String get aiQuotaUnsupportedGenericTitle => 'This AI feature is unavailable';

  @override
  String get aiQuotaUnsupportedMessage =>
      'This AI feature isn\'t available right now.';

  @override
  String aiQuotaUnsupportedTitle(String feature) {
    return '$feature is unavailable';
  }

  @override
  String get aiRetry => 'Retry';

  @override
  String get aiSignInRequired => 'Sign in to use the AI dictionary';

  @override
  String get aiTranscription => 'Cloud Transcription';

  @override
  String get aiTranscriptionSubtitle =>
      'Higher accuracy, needs network + sign-in';

  @override
  String get aiTranslation => 'Translation';

  @override
  String get aiTranslationFailed => 'Translation failed, please retry';

  @override
  String get aiVocabulary => 'Key Vocabulary';

  @override
  String get allDoneHint => 'Well Done! Come back later for reviews.';

  @override
  String get allDoneTitle => 'All done for now!';

  @override
  String get alreadyLatest => 'Already up to date';

  @override
  String get alreadyTranscribedWithOption =>
      'Already transcribed with this option';

  @override
  String get annotationBtnAnalysis => 'Analysis';

  @override
  String get annotationBtnSenseGroup => 'Chunks';

  @override
  String get annotationBtnSenseGroupFine => 'Minor Chunks';

  @override
  String get annotationBtnSenseGroupMedium => 'Major Chunks';

  @override
  String get annotationBtnTranslation => 'Translation';

  @override
  String get appearance => 'Appearance & Sound';

  @override
  String get audioClipboardNoValidLink =>
      'Clipboard does not have a valid link';

  @override
  String get audioContentDamagedWarning => 'Audio issue';

  @override
  String get audioContentSilentWarning => 'Possibly silent';

  @override
  String audioCount(int count) {
    return '$count items';
  }

  @override
  String get audioDetailDescription => 'Description';

  @override
  String get audioDetailNoDescription => 'No description yet';

  @override
  String get audioDetailTitle => 'File details';

  @override
  String get audioDownloadFailed => 'Failed to download audio';

  @override
  String get audioDownloadInProgress => 'Downloading';

  @override
  String get audioDownloading => 'Downloading';

  @override
  String audioDuration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String get audioErrorFolderEmptyTitle => 'No audio in folder';

  @override
  String get audioErrorGenericTitle => 'Failed to add audio';

  @override
  String get audioErrorNoAudioTitle => 'No audio file selected';

  @override
  String get audioErrorUnsupportedTitle => 'Unsupported audio format';

  @override
  String get audioFileNotFound =>
      'Audio file not found. The file may have been deleted.';

  @override
  String get audioFolderNoAudioFiles =>
      'This folder can\'t be read or contains no importable audio files.';

  @override
  String audioFolderTooManyFiles(int count, int limit) {
    return 'This folder has $count audio files, over the $limit-file limit per import. Import them in smaller batches.';
  }

  @override
  String get audioImportCanceled => 'Audio import canceled';

  @override
  String get audioImportComplete => 'Import complete';

  @override
  String audioImportedCount(int count) {
    return '$count items imported';
  }

  @override
  String audioImportedWithSubtitleCount(int count) {
    return '$count with subtitles';
  }

  @override
  String get audioMenuExport => 'Export';

  @override
  String get audioMenuMoreActions => 'More';

  @override
  String get audioName => 'Audio Name';

  @override
  String get audioNoAudioSelected =>
      'Subtitles are imported together with their audio. Select the audio file too — MP3, WAV, M4A, AAC, FLAC, OPUS, OGG.';

  @override
  String get audioNotDownloaded => 'Not downloaded';

  @override
  String get audioReviewReminderDescription =>
      'Get notified when it\'s time to review, helping you stay on track';

  @override
  String get audioReviewReminderSection => 'Audio Review Reminder';

  @override
  String get audioReviewReminderToggle => 'Audio Due Reminder';

  @override
  String get audioTab => 'Audio';

  @override
  String audioUnsupportedFormat(String ext) {
    return 'Unsupported audio format: $ext. Only MP3, WAV, M4A, AAC, FLAC, OPUS, OGG are supported.';
  }

  @override
  String get audioUrlDuplicate => 'An audio file with this name already exists';

  @override
  String get audioUrlHint => 'https://example.com/audio.mp3';

  @override
  String get audioUrlInvalid => 'Enter a valid audio link';

  @override
  String get audioUrlLabel => 'Audio link';

  @override
  String get audioUrlNotDirectAudio => 'This link is not a direct audio file';

  @override
  String get audioUrlUnsupported => 'This link is not a supported audio format';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get autoMergeShortSentences => 'Merge short sentences';

  @override
  String get autoMergeShortSentencesHint => 'Targets 3-7s';

  @override
  String get autoPlayRetellRecordingSubtitle =>
      'After each retelling, automatically play your recording for pronunciation review';

  @override
  String get autoPlayRetellRecordingToggle => 'Auto-play retelling recording';

  @override
  String get autoSaveOnUnclearSubtitle =>
      'When on, tapping \"Unclear\" in intensive listening saves the sentence';

  @override
  String get autoSaveOnUnclearToggle => 'Auto-save when marked Unclear';

  @override
  String get autoShowAiAnalysisToggle => 'AI Analysis';

  @override
  String get autoShowAiExplanationSubtitle =>
      'Automatically show selected AI help when you enter sentence explanations';

  @override
  String get autoShowAiExplanationToggle => 'Auto-show AI explanation';

  @override
  String get autoShowAiSenseGroupsToggle => 'AI Chunking';

  @override
  String get autoShowAiTranslationToggle => 'AI Translation';

  @override
  String get autoShowDailyShareSubtitle =>
      'Automatically show your card when returning to Study after reaching your daily goal';

  @override
  String get autoShowDailyShareToggle => 'Auto-show Today’s Moment';

  @override
  String get autoSkipRetellSubtitle =>
      'Auto-skip retelling tasks in your learning plan';

  @override
  String get autoSkipRetellToggle => 'Auto-skip retelling practice';

  @override
  String availableInDays(int count) {
    return 'in ${count}d';
  }

  @override
  String availableInHours(int count) {
    return 'in ${count}h';
  }

  @override
  String get back => 'Back';

  @override
  String get backgroundDownloadCompleteTitle => 'Download complete';

  @override
  String get backgroundDownloadFailedTitle => 'Download failed';

  @override
  String get backgroundDownloadRunningTitle => 'Downloading';

  @override
  String get blindListenAppBarTitle => 'Listen without subtitles';

  @override
  String blindListenBriefingReviewSubtitle(int round) {
    return 'Review $round - Listen without subtitles';
  }

  @override
  String get blindListenBriefingSubtitle =>
      'First Round - Listen without subtitles';

  @override
  String get blindListenBriefingTip =>
      'Challenge yourself: listen without subtitles and get the gist';

  @override
  String get blindListenBriefingTitle => 'Listen without subtitles';

  @override
  String get blindListenComplete => 'Listening without subtitles Complete';

  @override
  String get blindListenControlModeAutoDesc =>
      'Auto-repeat, auto-pause, auto-next';

  @override
  String get blindListenControlModeManualDesc => 'Tap to replay, tap next';

  @override
  String get blindListenDisplayHideAll => 'Hide Subtitles';

  @override
  String get blindListenListeningHint => 'Listen closely...';

  @override
  String get blindListenNoParagraph => 'Unsegmented';

  @override
  String blindListenParagraphCount(int count) {
    return '$count segment';
  }

  @override
  String blindListenPassInfo(int count) {
    return 'Listened $count time(s)';
  }

  @override
  String get blindListenPauseBetween => 'Pause between segments';

  @override
  String get blindListenPreListenHint => 'Listen first, then recall';

  @override
  String get blindListenRecallHint => 'Recall what you just heard';

  @override
  String get blindListenSettingsTitle => 'Listening Settings';

  @override
  String get blindListenTargetDuration => 'Segment length';

  @override
  String get bookmarkReviewAudioSkipped =>
      'Audio unavailable, skip this sentence';

  @override
  String get bookmarkReviewComplete => 'Review Complete';

  @override
  String get bookmarkReviewCompleted => 'All Done!';

  @override
  String bookmarkReviewDueCount(int count) {
    return '$count due for review';
  }

  @override
  String bookmarkReviewFromAudio(String name) {
    return 'From: $name';
  }

  @override
  String get bookmarkReviewListenPrompt => 'Tap to replay from the beginning';

  @override
  String get bookmarkReviewLoadingAudio => 'Loading audio…';

  @override
  String get bookmarkReviewNothingToReview => 'All Done!';

  @override
  String get bookmarkReviewOrder => 'Review order';

  @override
  String get bookmarkReviewOrderDueAt => 'Earliest due first';

  @override
  String get bookmarkReviewOrderRandom => 'Random';

  @override
  String get bookmarkReviewOrderSmart => 'Auto';

  @override
  String get bookmarkReviewPlayOriginal => 'Listen again';

  @override
  String get bookmarkReviewPlaying => 'Playing';

  @override
  String get bookmarkReviewRatingAgain => 'Missed';

  @override
  String get bookmarkReviewRatingEasy => 'Easy';

  @override
  String get bookmarkReviewRatingGood => 'Got it';

  @override
  String get bookmarkReviewReadyTitle => 'Show answer';

  @override
  String get bookmarkReviewSettingsTitle => 'Review settings';

  @override
  String get bookmarkReviewShowNextReviewTime => 'Show next review time';

  @override
  String get bookmarkReviewShowVideo => 'Show video';

  @override
  String get bookmarkReviewStart => 'Start Review';

  @override
  String get bookmarkReviewTapReplay => 'Listen and recall';

  @override
  String get bookmarkReviewTapRetry => 'Tap to retry';

  @override
  String get bookmarkReviewTitle => 'Review Saved Sentences';

  @override
  String get bookmarkReviewUnsave => 'Unsave';

  @override
  String get bookmarkReviewUnsaveFailed =>
      'Couldn\'t unsave this sentence. Please try again.';

  @override
  String get bookmarked => 'saved';

  @override
  String get bookmarksEmptyReturned =>
      'No bookmarked sentences remain. Switched to Full Text.';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelDownload => 'Cancel Download';

  @override
  String get cancelImport => 'Cancel Import';

  @override
  String get cancelingImport => 'Canceling Import…';

  @override
  String get chartLegendListening => 'Listening';

  @override
  String get chartLegendOther => 'Other';

  @override
  String get chartLegendOtherHint => 'Thinking, pauses, etc.';

  @override
  String get chartLegendSpeaking => 'Speaking';

  @override
  String get chatClear => 'Clear chat';

  @override
  String chatContextLabel(String summary) {
    return 'Discussing: $summary';
  }

  @override
  String get chatCopied => 'Copied';

  @override
  String get chatCopy => 'Copy';

  @override
  String get chatEdit => 'Edit';

  @override
  String get chatEditTitle => 'Edit message';

  @override
  String get chatErrorGenerate => 'Generation failed. Tap to retry.';

  @override
  String get chatFollowUp => 'Ask AI';

  @override
  String get chatFollowUpExample => 'Example';

  @override
  String get chatFollowUpExplain => 'Explain';

  @override
  String get chatFollowUpInstruction =>
      'Answer the question based strictly on the quoted text below.';

  @override
  String get chatFollowUpTranslate => 'Translate';

  @override
  String get chatInputPlaceholder => 'Ask anything…';

  @override
  String get chatNewChat => 'New chat';

  @override
  String get chatOpenTooltip => 'Ask AI';

  @override
  String get chatQuoteRemove => 'Remove quote';

  @override
  String get chatRegenerate => 'Regenerate';

  @override
  String get chatScrollToBottom => 'Scroll to bottom';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSentenceTitle => 'AI Tutor';

  @override
  String get chatSignInMessage => 'Sign in to use the AI Assistant.';

  @override
  String get chatSignInTitle => 'Sign in required';

  @override
  String get chatStop => 'Stop';

  @override
  String get chatThinking => 'Thinking…';

  @override
  String get checkForUpdate => 'Check for Updates';

  @override
  String get checkUpdateFailed => 'Check failed, please check your network';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get clearCacheConfirm =>
      'This clears temporary cache to free up space. Your learning records and favorites are not affected, and data is regenerated when needed. Continue?';

  @override
  String get clearCacheEmpty => 'Cache is already empty';

  @override
  String get clearCacheSuccess => 'Cache cleared';

  @override
  String clearCacheSuccessWithSize(String size) {
    return 'Cache cleared, freed $size';
  }

  @override
  String get collection => 'Collection';

  @override
  String get collectionCoverAdd => 'Add cover';

  @override
  String get collectionCoverChange => 'Change image';

  @override
  String get collectionCoverCropTitle => 'Crop Cover';

  @override
  String get collectionCoverRemove => 'Remove cover';

  @override
  String get collectionName => 'Collection Name';

  @override
  String get collectionNameEmpty => 'Collection name cannot be empty';

  @override
  String get collectionNameExists =>
      'A collection with this name already exists';

  @override
  String get collectionNotFound => 'Collection not found';

  @override
  String get collectionSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get collectionSearchClearTooltip => 'Clear';

  @override
  String get collectionSearchEmpty => 'No matching content';

  @override
  String get collectionSearchHint => 'Search this collection';

  @override
  String get collectionSearchTooltip => 'Search';

  @override
  String get collections => 'Collections';

  @override
  String get collectionsTab => 'Collections';

  @override
  String get communityCollectionAdded => 'Added';

  @override
  String get communityCollectionShowLess => 'Less';

  @override
  String get communityCollectionShowMore => 'More';

  @override
  String get communityCollectionSignInRequiredTitle =>
      'Sign in to add collections';

  @override
  String get completeFirstStudy => 'First Round Complete';

  @override
  String get completeReview => 'Review Complete';

  @override
  String completedSection(int count) {
    return 'Completed Materials ($count)';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmExit => 'Exit';

  @override
  String get continueButton => 'Continue';

  @override
  String get continueLearning => 'Continue practicing';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get copy => 'Copy';

  @override
  String get copyDownloadLink => 'Copy Download Link';

  @override
  String get createCollection => 'Create Collection';

  @override
  String get createTag => 'Create Tag';

  @override
  String dailyGoalCompletedToast(int minutes) {
    return 'Today\'s $minutes-minute study goal is complete!';
  }

  @override
  String dailyGoalMinutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get dailyGoalSetting => 'Daily study goal';

  @override
  String get dailyGoalSettingSubtitle => 'How long you plan to study each day';

  @override
  String dailyGoalStudiedLabel(int minutes) {
    return '$minutes min studied';
  }

  @override
  String dailyGoalTargetLabel(int minutes) {
    return 'Goal $minutes min';
  }

  @override
  String get dailyGoalTodayCheckedIn => 'Checked in today';

  @override
  String get dailyGoalTodayTitle => 'Today\'s goal';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAudio => 'Delete Audio';

  @override
  String get deleteCollection => 'Delete Collection';

  @override
  String get deleteSentence => 'Delete sentence';

  @override
  String get deleteSubtitle => 'Delete Subtitles';

  @override
  String get deleteSubtitleConfirm =>
      'Are you sure you want to delete the subtitles?';

  @override
  String get deleteSubtitleWarning =>
      'Deleting subtitles only removes the subtitle text. Saved sentences and learning progress are kept, and the subtitles can be restored from history.';

  @override
  String get deleteTag => 'Delete Tag';

  @override
  String deleteTagConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"? It will be removed from all audio files.';
  }

  @override
  String get deleteWord => 'Delete word';

  @override
  String get demoMode => 'Demo Mode';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get developer => 'Developer';

  @override
  String get developerOptionsDisable => 'Disable developer options';

  @override
  String get developerOptionsEnabled => 'Developer options enabled';

  @override
  String get dictAiAntonyms => 'Antonyms';

  @override
  String get dictAiEtymology => 'Etymology';

  @override
  String get dictAiExpressions => 'collocation ';

  @override
  String get dictAiForms => 'Word Forms';

  @override
  String get dictAiMultiBackground => 'Background Knowledge';

  @override
  String get dictAiMultiKeyPoints => 'Study Notes';

  @override
  String get dictAiMultiMeanings => 'Meanings & Examples';

  @override
  String get dictAiMultiNaturalness => 'Correction';

  @override
  String get dictAiMultiPronunciationTips => 'Pronunciation';

  @override
  String get dictAiMultiSimilarExpressions => 'Similar Expressions';

  @override
  String get dictAiSynonyms => 'Synonyms';

  @override
  String get dictAiTips => 'Learning Tips';

  @override
  String get dictAiWordFamily => 'Word Family';

  @override
  String get dictCambridgeOpenInBrowser => 'Open in browser';

  @override
  String get dictDefaultBadge => 'Default';

  @override
  String get dictPhraseTooLong =>
      'The selected text is too long to look up. Try a shorter selection.';

  @override
  String get dictSourceAi => 'AI Dictionary';

  @override
  String get dictSourceAlwaysOn => 'Always on';

  @override
  String dictSourceCannotDisable(String name) {
    return '$name is a base source and can\'t be disabled';
  }

  @override
  String get dictSourceLocal => 'Basic Dictionary';

  @override
  String dictSwitcherSemantics(String name) {
    return 'Switch dictionary, currently $name';
  }

  @override
  String get dictionaryAdFilterTitle => 'Block ads in web dictionaries';

  @override
  String get dictionaryAutoShowAiOnLookup => 'Auto-show AI Lookup';

  @override
  String get dictionaryAutoSpeakOnLookup => 'Auto-play Pronunciation';

  @override
  String dictionaryBaseFormHint(String lemma) {
    return 'Showing results for base form “$lemma”';
  }

  @override
  String get dictionaryAiHint =>
      'Definitions may be AI-generated. Verify rare words with another source.';

  @override
  String get dictionaryDefault => 'Default Dictionary';

  @override
  String get dictionaryDefaultDescription =>
      'Dictionary shown by default when looking up a word';

  @override
  String get dictionaryLookupFailed =>
      'Lookup failed. Check your network and try again';

  @override
  String get dictionarySettings => 'Dictionary Settings';

  @override
  String get dictionarySources => 'Dictionary Sources';

  @override
  String get dictionarySourcesDescription =>
      'Disabled dictionaries won\'t appear in the lookup switcher';

  @override
  String get difficultPracticeBlindListenRepeat =>
      'Times to Listen without subtitles';

  @override
  String get difficultPracticeSettings => 'Practice Settings';

  @override
  String get difficultPracticeSettingsHint =>
      'Settings apply to this session only';

  @override
  String get difficultPracticeShadowReadingRepeat =>
      'Times to Listen and Repeat';

  @override
  String difficultSentenceCount(int count) {
    return '$count challenging sentences';
  }

  @override
  String difficultyLabel(String difficulty) {
    return 'Difficulty level: $difficulty';
  }

  @override
  String get discard => 'Discard';

  @override
  String get discardSubtitleEditsMessage =>
      'Your subtitle changes have not been saved.';

  @override
  String get discardSubtitleEditsTitle => 'Discard changes?';

  @override
  String get discoverEntrySubtitleA =>
      'Podcasts, news, slow German, kids\' shows...';

  @override
  String get discoverEntryTitleA => 'Discover Resources';

  @override
  String get discoverPodcastEmpty => 'No curated podcasts yet';

  @override
  String get discoverRetry => 'Retry';

  @override
  String get displaySettings => 'Display Settings';

  @override
  String get done => 'Done';

  @override
  String get download => 'Download';

  @override
  String get downloadAndImportAudio => 'Download and Import';

  @override
  String get downloadErrorNetwork =>
      'Network error. Check your connection and retry.';

  @override
  String get downloadErrorStorage =>
      'Not enough storage. Free up space and retry.';

  @override
  String downloadFailed(String name) {
    return '$name download failed, please retry';
  }

  @override
  String get downloadLoading => 'Loading';

  @override
  String get downloadPodcastSubtitle => 'Download Podcast Subtitles';

  @override
  String get downloadPodcastSubtitleSubtitle =>
      'Provided by the podcast, no transcription needed';

  @override
  String get downloadSubtitle => 'Download Subtitles';

  @override
  String get downloadSubtitleFailed => 'Failed to download subtitles';

  @override
  String duplicateExistingFileName(String name) {
    return 'Duplicate file name: $name';
  }

  @override
  String duplicateOfExisting(String name) {
    return 'Same content as \"$name\"';
  }

  @override
  String duplicatesSkipped(int count) {
    return 'Skipped $count duplicates';
  }

  @override
  String get duplicatesSkippedDetail =>
      'The following files have identical content to items already in this collection and were skipped:';

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get editCollection => 'Edit';

  @override
  String get editCollectionTitle => 'Edit Collection';

  @override
  String get editSubtitles => 'Edit subtitles';

  @override
  String get editWord => 'Edit word';

  @override
  String embeddedSubtitleExtractFailed(String error) {
    return 'Subtitle extraction failed: $error';
  }

  @override
  String get embeddedSubtitleNoTextTrack =>
      'No convertible text subtitle track found (forced and image-based subtitles are skipped)';

  @override
  String get emptyCollection => 'This collection has no content yet';

  @override
  String get enableAutoScroll => 'Enable auto-scroll';

  @override
  String get enrollSucceeded => 'Added to My Collections';

  @override
  String get enterCollectionName => 'Enter collection name';

  @override
  String get enterTagName => 'Enter tag name';

  @override
  String get estimatedLessThanOneMinute => 'Est. < 1 min';

  @override
  String estimatedMinutes(int minutes) {
    return 'Est. $minutes min';
  }

  @override
  String get exitBlindListenMessage =>
      'Audio is still playing. Are you sure you want to exit?';

  @override
  String get exitBlindListenTitle => 'Exit Listening?';

  @override
  String get exitIntensiveListenMessage =>
      'Your progress will be saved. You can continue where you left off.';

  @override
  String get exitIntensiveListenTitle => 'Exit Listening sentence by sentence?';

  @override
  String get exitListenAndRepeatMessage =>
      'Your progress will be saved. You can continue where you left off.';

  @override
  String get exitListenAndRepeatTitle => 'Exit Listen & Repeat?';

  @override
  String get exitReviewDifficultPracticeConfirmMessage =>
      'Your progress will be saved and you can continue next time.';

  @override
  String get exitReviewDifficultPracticeTitle => 'Exit Practice?';

  @override
  String get exportAudio => 'Export Audio';

  @override
  String get exportAudioFile => 'Audio';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportSelectFiles => 'Select files to export';

  @override
  String get exportSubtitleFile => 'Subtitles';

  @override
  String get exportSuccess => 'Export complete';

  @override
  String get exportVideo => 'Export Video';

  @override
  String get exportVideoFile => 'Video';

  @override
  String get extractEmbeddedSubtitle => 'Extract embedded subtitles';

  @override
  String get extractEmbeddedSubtitleButton => 'Extract subtitles';

  @override
  String get extractEmbeddedSubtitleSubtitle =>
      'Read a subtitle track inside the video and use it for learning';

  @override
  String get favoriteReviewAutoPlayBack => 'Auto-play back';

  @override
  String get favoriteReviewAutoPlayFront => 'Auto-play front';

  @override
  String get favoriteReviewNothingToReview => 'All Done!';

  @override
  String get favoriteReviewSentenceSettings => 'Saved sentence review';

  @override
  String get favoriteReviewShowVocabularyOnFront => 'Show vocabulary on front';

  @override
  String get favoriteReviewShowWordDefinitionOnFront =>
      'Show definition on front';

  @override
  String get favoriteReviewShowWordDefinitionOnFrontHint => 'Words only';

  @override
  String get favoriteReviewVocabularySettings => 'Saved vocabulary review';

  @override
  String get favoriteSourceMaterialNotFound => 'Source material not found';

  @override
  String get favoriteVocabularyReviewAudioSkipped =>
      'Audio unavailable, tap to retry';

  @override
  String get favoriteVocabularyReviewCompleted => 'All Done!';

  @override
  String favoriteVocabularyReviewDueCount(int count) {
    return '$count due for review';
  }

  @override
  String get favoriteVocabularyReviewLoadingAudio => 'Loading audio…';

  @override
  String get favoriteVocabularyReviewPlaying => 'Playing';

  @override
  String get favoriteVocabularyReviewReadyTitle => 'Show answer';

  @override
  String get favoriteVocabularyReviewTapReplay => 'Tap to replay';

  @override
  String get favoriteVocabularyReviewTapRetry => 'Tap to retry';

  @override
  String get favoriteVocabularyReviewTitle => 'Review Saved Vocabulary';

  @override
  String get favorites => 'Saved';

  @override
  String favoritesBookmarkCount(int count) {
    return '$count sentences';
  }

  @override
  String get favoritesExportAnkiImportHint =>
      'UTF-8, tab-separated text file. In Anki choose Import → Text file and map the three columns.';

  @override
  String get favoritesExportAnkiPreviewTitle => 'Anki cards';

  @override
  String get favoritesExportAnkiSave => 'Save .txt';

  @override
  String get favoritesExportAnkiShare => 'Share .txt';

  @override
  String favoritesExportAnkiSummary(int sentences, int words) {
    return '$sentences sentence cards · $words vocabulary cards';
  }

  @override
  String get favoritesExportConfirm => 'Export';

  @override
  String get favoritesExportDialogTitle => 'Export saved items';

  @override
  String get favoritesExportFormatAnki => 'Anki cards';

  @override
  String get favoritesExportFormatLabel => 'Export format';

  @override
  String get favoritesExportFormatPdf => 'PDF document';

  @override
  String get favoritesExportMenu => 'Export PDF';

  @override
  String favoritesExportSentencesOption(int count) {
    return 'Saved sentences ($count)';
  }

  @override
  String get favoritesExportSentencesSection => 'Sentences';

  @override
  String get favoritesExportTitle => 'Saved Items';

  @override
  String get favoritesExportUnknownSource => 'Unknown source';

  @override
  String favoritesExportWordsOption(int count) {
    return 'Saved vocabulary ($count)';
  }

  @override
  String get favoritesExportWordsSection => 'Vocabulary';

  @override
  String get favoritesNoSentences => 'No saved sentences yet';

  @override
  String get favoritesNoSentencesHint =>
      'Bookmark challenging sentences during listening sentence by sentence or repeating';

  @override
  String get favoritesNoVocabulary => 'No saved vocabulary yet';

  @override
  String get favoritesNoVocabularyHint =>
      'Tap a word to look it up and save it';

  @override
  String get favoritesSearchEmpty => 'No matching saved items';

  @override
  String get favoritesSearchHint => 'Search saved sentences and words';

  @override
  String get favoritesSearchTooltip => 'Search favorites';

  @override
  String get favoritesSaveVocabulary => 'Save';

  @override
  String get favoritesSentences => 'Sentences';

  @override
  String get favoritesUnsaveVocabulary => 'Unsave';

  @override
  String get favoritesVocabulary => 'Vocabulary';

  @override
  String get fileExists => 'File Already Exists';

  @override
  String filesSelected(int count) {
    return '$count files selected';
  }

  @override
  String get firstStudy => 'First Round';

  @override
  String get fixedPauseSeconds => 'Fixed pause';

  @override
  String get flashcardComplete => 'Review Complete';

  @override
  String get flashcardSortAlphaAsc => 'A → Z';

  @override
  String get flashcardSortAlphaDesc => 'Z → A';

  @override
  String get forceUpdateMessage =>
      'Your current version is no longer supported. Please update to continue.';

  @override
  String get forceUpdateTitle => 'Update Required';

  @override
  String get freePlay => 'Listen Your Way';

  @override
  String get fullText => 'full playback';

  @override
  String get goLearn => 'Start Practicing';

  @override
  String get goToLibrary => 'Go to Library';

  @override
  String get guideCollectionAudioMenuDescription =>
      'Tap here to manage this audio\'s subtitles, the collection it belongs to, tags, and more.';

  @override
  String get guideCollectionUploadDescription =>
      'Tap here to upload your own audio.';

  @override
  String get guideDone => 'Done';

  @override
  String get guideFavoritesSentencesListDescription =>
      'Your saved sentences, grouped by source.';

  @override
  String get guideFavoritesVocabularyListDescription =>
      'Your saved words, phrases, and chunks.';

  @override
  String get guideLibraryCreateCollectionDescription =>
      'Tap here to create a new collection.';

  @override
  String get guideNext => 'Next';

  @override
  String get guidePlanAddSubtitleDescription =>
      'Generate subtitles with AI in one tap, or upload a local subtitle file. You can start practicing this audio right after.';

  @override
  String get guidePlanAddSubtitleTitle => 'Add subtitles';

  @override
  String get guidePlanFreePlayDescription =>
      'A flexible, all-in-one audio player for listening in your own way and at your own pace.';

  @override
  String get guidePlanFreePlayTitle => 'Listen Your Way';

  @override
  String get guidePlanPauseLearningDescription =>
      'If you no longer want to practice this audio, tap here to pause anytime. Review reminders will stop, and you can resume with one tap later.';

  @override
  String get guidePlanPauseLearningTitle => 'Pause';

  @override
  String get guidePlanStartLearningDescription =>
      'Tap here to follow the default practice plan step by step. Echo Loop will guide you and remind you to review at the right time.';

  @override
  String get guidePlanStartLearningTitle => 'Follow the default practice plan';

  @override
  String get guideRetellSkipDescription =>
      'Retelling builds spoken German fast. If you want to focus on listening for now, tap here to skip this step.';

  @override
  String get guideRetellSkipTitle => 'Skip retelling this time';

  @override
  String get guideSentenceAnnotationAnalysisDescription =>
      'Check the grammar, key phrases and listening tips for this sentence.';

  @override
  String get guideSentenceAnnotationSenseGroupDescription =>
      'Break the sentence into chunks to make long, complex lines easier to follow.';

  @override
  String get guideSentenceAnnotationSentenceDescription =>
      'Tap or press and hold to select text and look up words.';

  @override
  String get guideSentenceTileBodyDescription =>
      'Tap the sentence to play from here.';

  @override
  String get guideSentenceTileExplanationDescription =>
      'Tap the explanation icon on the left to view this sentence\'s explanation.';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideStudyStatsHeaderDescription =>
      'Your listening time, speaking practice time, and new vocabulary for today are all summarized here. Tap a card or bar for a more detailed breakdown.';

  @override
  String get guideStudyStatsHeaderTitle => 'Today at a glance';

  @override
  String get guideStudyStreakDescription =>
      'Tap here to view your learning calendar.';

  @override
  String get guideSubtitleEditorBoundaryHandleDescription =>
      'Drag the red or green handles on the waveform to adjust the current sentence\'s start and end time.';

  @override
  String get guideSubtitleEditorSentenceMenuDescription =>
      'Tap the menu on the right to merge or delete this sentence.';

  @override
  String get guideSubtitleEditorSentencePlayDescription =>
      'Tap the play button on the left to play this sentence.';

  @override
  String get hideRecommendationMessage =>
      'The Study page will stop showing recommendations. To bring it back, turn it on again in Profile › Display Settings.';

  @override
  String get hideRecommendationTitle => 'Hide recommendation card?';

  @override
  String get hideRecommendationTooltip => 'Hide recommendation';

  @override
  String get hideWeeklyChartMessage =>
      'The Study page will stop showing the weekly study chart. To bring it back, turn it on again in Profile › Display Settings.';

  @override
  String get hideWeeklyChartTitle => 'Hide weekly study chart?';

  @override
  String get hideWeeklyChartTooltip => 'Hide weekly chart';

  @override
  String hourMinuteUnit(int minutes) {
    return 'h ${minutes}m';
  }

  @override
  String get importAudio => 'Import Media';

  @override
  String importAudioAndSubtitleCount(int audioCount, int subtitleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      audioCount,
      locale: localeName,
      other: '$audioCount items',
      one: '1 item',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      subtitleCount,
      locale: localeName,
      other: ', $subtitleCount subtitles',
      one: ', 1 subtitle',
      zero: '',
    );
    return 'Import ($_temp0$_temp1)';
  }

  @override
  String get importAudioFromFile => 'Import from Files';

  @override
  String get importAudioFromUrl => 'Import from Link';

  @override
  String get importAudioFromUrlDescription =>
      'Paste a direct audio link and download it';

  @override
  String get importAudioShort => 'Import';

  @override
  String importFailedCount(int count) {
    return '$count failed';
  }

  @override
  String get importing => 'Importing...';

  @override
  String importingFileProgress(int current, int total, String name) {
    return 'Importing $current/$total: $name';
  }

  @override
  String get infiniteRepeat => 'Infinite ∞';

  @override
  String get insertWordAfter => 'Insert word after';

  @override
  String get insertWordBefore => 'Insert word before';

  @override
  String get intensiveListenAnnotationReplayUsesRepeatCount =>
      'Repeat on explanation page';

  @override
  String get intensiveListenAppBarTitle => 'Listen sentence by sentence';

  @override
  String get intensiveListenAutoMarkedDifficult => 'Auto-save, tap to undo';

  @override
  String intensiveListenBriefingSentenceCount(int count) {
    return '$count sentences';
  }

  @override
  String get intensiveListenBriefingTip =>
      'Listen sentence by sentence. Tap \'Unclear\' to view transcript and analysis.';

  @override
  String get intensiveListenBriefingTitle => 'Listen sentence by sentence';

  @override
  String get intensiveListenCompleteHint =>
      'Keep reviewing with spaced repetition to fully master it.';

  @override
  String get intensiveListenCompleteTitle =>
      'Listening sentence by sentence Complete';

  @override
  String get intensiveListenControlModeAutoDesc =>
      'Auto-loop, auto-pause, auto-next';

  @override
  String get intensiveListenControlModeManualDesc =>
      'Repeat as configured, tap next';

  @override
  String get intensiveListenHideSubtitle => 'Hide subtitles';

  @override
  String get intensiveListenMarkedDifficult => 'Unsave';

  @override
  String get intensiveListenNoSubtitle => 'No Subtitles Available';

  @override
  String get intensiveListenNoSubtitleMessage =>
      'This audio has no subtitles. Please upload a subtitle file first.';

  @override
  String get intensiveListenNotDifficult => 'Save';

  @override
  String intensiveListenPassInfo(int count) {
    return 'Practiced ${count}x';
  }

  @override
  String get intensiveListenPauseFixed => 'Fixed';

  @override
  String get intensiveListenPauseLabel => 'Pause between sentences';

  @override
  String get intensiveListenPauseMultiplierLabel => 'Multiplier';

  @override
  String get intensiveListenPauseMultiplierMode => 'Multiplier';

  @override
  String intensiveListenPauseMultiplierValue(String value) {
    return '${value}x';
  }

  @override
  String get intensiveListenPauseSmart => 'Auto';

  @override
  String get intensiveListenPauseSmartDesc =>
      'Auto-adjusted based on difficulty, sentence length, and learning stage';

  @override
  String get intensiveListenPeek => 'Peek at subtitles';

  @override
  String intensiveListenProgress(int current, int total) {
    return 'Sentence $current/$total';
  }

  @override
  String get intensiveListenRepeatCount => 'Repeat per sentence';

  @override
  String intensiveListenRepeatCountValue(int count) {
    return '$count time(s)';
  }

  @override
  String get intensiveListenSettings => 'Settings';

  @override
  String get intensiveListenSettingsTemporaryHint =>
      'Settings are remembered for next time';

  @override
  String get intensiveListenUnclear => 'Unclear';

  @override
  String get intensiveListenWordDictNotFound => 'Word not found in dictionary';

  @override
  String get intervalTime => 'Interval Duration';

  @override
  String get language => 'App Language';

  @override
  String get languageAutoDetect => 'Auto Detect';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageDescription => 'Language used for the app interface';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'Follow System';

  @override
  String get languageThai => 'ไทย';

  @override
  String get later => 'Later';

  @override
  String get learnedWordFormsShort => 'Vocab';

  @override
  String get learnedWordFormsSubtitle =>
      'Unique lemmas learned and word forms heard';

  @override
  String vocabCountSummary(int lemmas, int forms) {
    return '$lemmas lemmas · $forms word forms';
  }

  @override
  String get learnedWordsEmptyHint =>
      'No words learned yet. Complete a listening session first.';

  @override
  String get learnedWordsSortTimeAsc => 'Oldest Learned';

  @override
  String get learnedWordsSortTimeDesc => 'Recently Learned';

  @override
  String get learningCompleted => 'Completed';

  @override
  String get learningInProgress => 'In Progress';

  @override
  String get learningNotStarted => 'Not started';

  @override
  String learningPlanFromCollection(String collections) {
    return 'From $collections';
  }

  @override
  String get learningProgressLoadFailed =>
      'Failed to load learning progress. Please try again later.';

  @override
  String get learningSection => 'Learning';

  @override
  String get learningSettings => 'Learning Settings';

  @override
  String get library => 'Library';

  @override
  String get librarySearchEmpty => 'No matching collections or audio';

  @override
  String get librarySearchHint => 'Search collections and audio';

  @override
  String get librarySearchTooltip => 'Search';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get listMode => 'List Mode';

  @override
  String get listView => 'List View';

  @override
  String get listenAgain => 'Listen Again';

  @override
  String get listenAndRepeatAnalyzing => 'Analyzing...';

  @override
  String get listenAndRepeatAppBarTitle => 'Full-text shadowing';

  @override
  String listenAndRepeatBriefingDifficultCount(int count) {
    return '$count saved sentences';
  }

  @override
  String listenAndRepeatBriefingPlayCount(int count) {
    return '$count plays per sentence';
  }

  @override
  String listenAndRepeatBriefingSentenceCount(int count) {
    return '$count sentences';
  }

  @override
  String get listenAndRepeatBriefingTip =>
      'Listen first, then repeat during the pause. By default, each saved sentence will be played three times.';

  @override
  String get listenAndRepeatBriefingTitle => 'Full-text shadowing';

  @override
  String get listenAndRepeatCompleteTitle => 'Listen & Repeat Complete';

  @override
  String get listenAndRepeatControlModeAuto => 'Auto';

  @override
  String get listenAndRepeatControlModeAutoDesc =>
      'Auto-record, auto-pause, auto-play next';

  @override
  String get listenAndRepeatControlModeLabel => 'Control Mode';

  @override
  String get listenAndRepeatControlModeManual => 'Manual';

  @override
  String get listenAndRepeatControlModeManualDesc =>
      'Tap to record, tap to pause, tap to play the next sentence';

  @override
  String get listenAndRepeatListenHint => 'Listen, then repeat';

  @override
  String get listenAndRepeatNoSavedSentencesNoNeed => 'No saved sentences';

  @override
  String get listenAndRepeatPauseSmartDesc =>
      'Automatically adjusted based on difficulty, sentence length, and learning stage';

  @override
  String listenAndRepeatProgress(int current, int total) {
    return 'Sentence $current/$total';
  }

  @override
  String get listenAndRepeatRatingExcellent => 'Excellent';

  @override
  String get listenAndRepeatRatingFair => 'Fair';

  @override
  String get listenAndRepeatRatingGood => 'Good';

  @override
  String get listenAndRepeatRatingKeepGoing => 'Keep going';

  @override
  String get listenAndRepeatRatingPerfect => 'Perfect!';

  @override
  String get listenAndRepeatRecognitionAuthRequired =>
      'Sign in to use cloud recognition. Recording saved.';

  @override
  String get listenAndRepeatRecognitionError => 'Recognition error';

  @override
  String get recordingRatingFailed =>
      'Couldn\'t score this. Your recording is saved.';

  @override
  String get recordingFailedRetry => 'Recording failed. Please try again.';

  @override
  String get listenAndRepeatRecognitionNoEnglish => 'No spoken German detected';

  @override
  String get listenAndRepeatRecognitionPermissionDenied =>
      'Microphone or speech recognition permission is required.';

  @override
  String get listenAndRepeatRecognitionQuotaExceeded =>
      'Not enough AI credits. Recording saved.';

  @override
  String get listenAndRepeatRecognitionUnavailable =>
      'Speech recognition is unavailable on this device.';

  @override
  String get listenAndRepeatRecordingInProgress => 'Recording...';

  @override
  String get listenAndRepeatRecordingOnly => 'Recording';

  @override
  String get listenAndRepeatScopeDifficultOnly => 'Saved Only';

  @override
  String get listenAndRepeatNoDifficultYetHint =>
      'No difficult sentences yet. Finish \"Listen sentence by sentence\" to mark some first, or set the repeat scope to \"Full Text\".';

  @override
  String get listenAndRepeatScopeFullText => 'Full Text';

  @override
  String get listenAndRepeatScopeLabel => 'Repeat Scope';

  @override
  String get listenAndRepeatSettings => 'Repeat Settings';

  @override
  String get listenAndRepeatSettingsTemporaryHint =>
      'Settings apply to this session only';

  @override
  String get listenAndRepeatSignInRequiredMessage =>
      'Shadowing and retelling scores use cloud recognition. Sign in to get your score.';

  @override
  String get listenAndRepeatSignInRequiredTitle =>
      'Sign in to use cloud recognition';

  @override
  String get localUpload => 'Local Upload';

  @override
  String get lookupAutoSpeak => 'Auto-play pronunciation';

  @override
  String get lookupClearHistory => 'Clear';

  @override
  String get lookupClearHistoryConfirm => 'Clear all lookup history?';

  @override
  String get lookupHistoryEmpty => 'Words you look up will appear here';

  @override
  String get lookupRecentTitle => 'Recent';

  @override
  String get lookupSearchHint => 'Enter a German word or phrase';

  @override
  String get lookupSettingsTitle => 'Lookup Settings';

  @override
  String get lookupSettingsTooltip => 'Lookup settings';

  @override
  String get lookupSignInRequiredMessage =>
      'Dictionary lookup requires an account. Please sign in first.';

  @override
  String get lookupSignInRequiredTitle => 'Sign in to look up words';

  @override
  String get loopCount => 'Loop Count';

  @override
  String loopCountValue(int count) {
    return '${count}x';
  }

  @override
  String loopIntervalValue(int seconds) {
    return '${seconds}s';
  }

  @override
  String get manageCollections => 'Manage Collections';

  @override
  String get manageSubtitles => 'Manage Subtitles';

  @override
  String get manageTags => 'Manage Tags';

  @override
  String get mediaEnterFullscreen => 'Fullscreen';

  @override
  String get mediaExitFullscreen => 'Exit fullscreen';

  @override
  String get mediaHideSubtitleMask => 'Remove subtitle cover';

  @override
  String get mediaHideVideoSubtitles => 'Hide video subtitles';

  @override
  String get mediaPreparingHint => 'Downloading audio and subtitles…';

  @override
  String get mediaQueued => 'Queued...';

  @override
  String get mediaShowSubtitleMask => 'Cover on-screen subtitles';

  @override
  String get mediaShowVideoSubtitles => 'Show video subtitles';

  @override
  String get mediaShowVisualTrack => 'Show video';

  @override
  String get mediaSubtitleMaskLabel =>
      'Subtitle cover. Drag to move, pinch or drag an edge handle to resize';

  @override
  String get mediaTrimAddClip => 'New clip';

  @override
  String get mediaTrimAddClipTooltip => 'New clip at playhead (N)';

  @override
  String get mediaTrimApply => 'Apply';

  @override
  String get mediaTrimAutoSplit => 'Auto split';

  @override
  String get mediaTrimAutoSplitBySentence => 'Cuts only between sentences.';

  @override
  String get mediaTrimAutoSplitEqual => 'Splits into parts of equal length.';

  @override
  String mediaTrimAutoSplitPreview(int count) {
    return 'Creates $count clips';
  }

  @override
  String mediaTrimAutoSplitReplace(int count) {
    return 'Replaces the current $count clips.';
  }

  @override
  String get mediaTrimAutoSplitTarget => 'Length of each clip';

  @override
  String get mediaTrimAutoSplitTitle => 'Auto split';

  @override
  String mediaTrimAutoSplitTooShort(int minutes) {
    return 'This item is $minutes min or shorter, so there is nothing to auto split. Tap “New clip” to cut it manually.';
  }

  @override
  String get mediaTrimCancelling => 'Cancelling…';

  @override
  String get mediaTrimClipName => 'Clip name';

  @override
  String get mediaTrimClips => 'Clips';

  @override
  String get mediaTrimCollectionName => 'Collection name';

  @override
  String mediaTrimDefaultCollectionName(String name) {
    return '$name · Clips';
  }

  @override
  String get mediaTrimDelete => 'Delete';

  @override
  String get mediaTrimDiscard => 'Discard';

  @override
  String get mediaTrimDiscardBody =>
      'Clips that haven\'t been saved will be lost.';

  @override
  String get mediaTrimDiscardTitle => 'Discard these clips?';

  @override
  String get mediaTrimEarlier => 'Earlier';

  @override
  String get mediaTrimEditTime => 'Enter time';

  @override
  String get mediaTrimEmptyBodyFree =>
      'Tap the waveform to move the playhead, then tap “New clip”. “Auto split” cuts everything into equal parts.';

  @override
  String get mediaTrimEmptyBodySentences =>
      'Tap a sentence to play it and move the playhead there, then tap “New clip”. Drag the ends on the waveform to adjust. “Auto split” cuts everything at once.';

  @override
  String get mediaTrimEmptyTitle => 'No clips yet';

  @override
  String get mediaTrimEnd => 'End';

  @override
  String get mediaTrimEndTime => 'End time';

  @override
  String get mediaTrimFailureCancelled => 'Saving cancelled';

  @override
  String get mediaTrimFailureClipOutOfRange => 'The time is outside the media';

  @override
  String get mediaTrimFailureClipTooShort => 'The clip is too short';

  @override
  String get mediaTrimFailureCollectionName => 'Enter a collection name';

  @override
  String get mediaTrimFailureDuration => 'Couldn\'t read the media length';

  @override
  String get mediaTrimFailureEncode =>
      'Encoding failed. This device may not support the format.';

  @override
  String get mediaTrimFailureInvalidCollection =>
      'That collection is no longer available. Choose another one.';

  @override
  String get mediaTrimFailureNoClips => 'Add a clip first';

  @override
  String get mediaTrimFailureOutput =>
      'A clip failed verification. Please try again.';

  @override
  String get mediaTrimFailurePlayback => 'Playback failed';

  @override
  String get mediaTrimFailureSourceMissing =>
      'The media file is missing. Download it first.';

  @override
  String get mediaTrimFailureSplitsSentence =>
      'Clips can\'t cut through a sentence';

  @override
  String get mediaTrimFailureTranscriptInvalid =>
      'The transcript is invalid. Check it in the subtitle editor first.';

  @override
  String get mediaTrimFailureTranscriptNotReady =>
      'The transcript isn\'t ready yet. Try again later.';

  @override
  String get mediaTrimFailureTranscriptOutOfRange =>
      'Transcript times exceed the media length. Check the transcript first.';

  @override
  String get mediaTrimFailureUnexpected =>
      'Something went wrong. Please try again.';

  @override
  String get mediaTrimHideVideo => 'Hide video';

  @override
  String get mediaTrimKeepEditing => 'Keep editing';

  @override
  String get mediaTrimLater => 'Later';

  @override
  String get mediaTrimLoadFailed => 'Couldn\'t open the trim editor';

  @override
  String get mediaTrimMenu => 'Trim';

  @override
  String mediaTrimMinutes(int count) {
    return '$count min';
  }

  @override
  String get mediaTrimNewCollection => 'New collection';

  @override
  String get mediaTrimNoGapForClip =>
      'Not enough free space for a new clip. Shorten or delete a clip first.';

  @override
  String get mediaTrimPause => 'Pause (Space)';

  @override
  String get mediaTrimPlay => 'Play (Space)';

  @override
  String get mediaTrimPreviewClip => 'Play clip';

  @override
  String get mediaTrimRename => 'Rename';

  @override
  String mediaTrimSaveCount(int count) {
    return 'Save ($count)';
  }

  @override
  String get mediaTrimSaveLocalOnly =>
      'This item comes from a podcast or shared collection, which is maintained by its source. Clips can only be saved to your own local collections.';

  @override
  String get mediaTrimSaveNote =>
      'The original stays unchanged. Clips are saved together once all of them are ready.';

  @override
  String mediaTrimSaveTitle(int count) {
    return 'Save $count clips';
  }

  @override
  String get mediaTrimSaveTo => 'Save to';

  @override
  String mediaTrimSaved(int count) {
    return 'Saved $count clips';
  }

  @override
  String mediaTrimSavedWithReused(int created, int reused) {
    return 'Saved $created clips. $reused matched existing items and were added to the collection.';
  }

  @override
  String mediaTrimSaving(int current, int total) {
    return 'Creating clip $current of $total';
  }

  @override
  String mediaTrimSentenceCount(int count) {
    return '$count sentences';
  }

  @override
  String get mediaTrimShowVideo => 'Show video';

  @override
  String get mediaTrimStart => 'Start';

  @override
  String get mediaTrimStartTime => 'Start time';

  @override
  String get mediaTrimStopPreview => 'Stop';

  @override
  String get mediaTrimTimeHint => 'm:ss.mmm, e.g. 1:05.250';

  @override
  String get mediaTrimTimeInvalid => 'Invalid time';

  @override
  String get mediaTrimTimeSnapNote =>
      'The time snaps to the nearest gap between sentences.';

  @override
  String get mediaTrimTitle => 'Trim';

  @override
  String get mediaTrimTranscript => 'Transcript';

  @override
  String get mediaTrimTranscriptHint =>
      'Tap a sentence to play it and move the playhead there';

  @override
  String get mediaTrimWaveformFailed => 'Couldn\'t generate the waveform';

  @override
  String mediaTrimWaveformLoading(int percent) {
    return 'Generating waveform $percent%';
  }

  @override
  String get mediaTrimZoomFit => 'Show all';

  @override
  String get mediaTrimZoomIn => 'Zoom in';

  @override
  String get mediaTrimZoomOut => 'Zoom out';

  @override
  String get mergeWithNextSentence => 'Merge with next';

  @override
  String get mergeWithPreviousSentence => 'Merge with previous';

  @override
  String get monthlyActiveDays => 'Active days';

  @override
  String get monthlyAvgPerDay => 'Avg/day';

  @override
  String get monthlyBestStreak => 'Best streak';

  @override
  String get monthlyCheckInDays => 'Check-in days';

  @override
  String monthlySummaryTitle(String month) {
    return '$month Statistics';
  }

  @override
  String get monthlyTotal => 'Total';

  @override
  String get myLibrary => 'My Library';

  @override
  String get nativeLanguage => 'Native Language';

  @override
  String get nativeLanguageDescription => 'translations & analysis language';

  @override
  String get newCollectionOptionTitle => 'New Local Collection';

  @override
  String get nextSentence => 'Next Sentence';

  @override
  String get nextStage => 'Next';

  @override
  String get noAudioItems => 'No audio files yet';

  @override
  String get noAudioItemsHint => 'Import audio files to start practicing';

  @override
  String get noBookmarkedSentences => 'No saved sentences';

  @override
  String get noBookmarksHint =>
      'No bookmarked sentences yet. Tap the bookmark icon beside a sentence to add one.';

  @override
  String get noCollection => 'None';

  @override
  String get noCollectionsYet => 'No collections yet';

  @override
  String get noStudyTasks => 'No study tasks yet';

  @override
  String get noStudyTasksHint => 'Import audio files to start practicing.';

  @override
  String get noTagsYet => 'No tags yet';

  @override
  String get noTranscript => 'No subtitles available';

  @override
  String get noTranscriptWarning => 'This audio has no subtitles yet';

  @override
  String get notificationDisabledBanner =>
      'Notifications are off. You won\'t receive review reminders.';

  @override
  String get notificationDisabledBannerCta => 'Open Settings';

  @override
  String get notificationNotGrantedBanner =>
      'Allow notifications to receive daily review reminders.';

  @override
  String get notificationNotGrantedBannerCta => 'Turn on';

  @override
  String get notificationPromptBody =>
      'Memory sticks when you review at the right moments. We\'ll nudge you only when it matters.';

  @override
  String get notificationPromptBodyBookmark =>
      'Turn on reminders to review your saved content on a regular schedule.';

  @override
  String get notificationPromptBodyLearning =>
      'Turn on reminders — we\'ll nudge you at the right time to reinforce what you just learned.';

  @override
  String get notificationPromptCtaDismiss => 'Maybe later';

  @override
  String get notificationPromptCtaGrant => 'Turn on reminders';

  @override
  String get notificationPromptTitle => 'Lock in what you\'ve learned';

  @override
  String get notificationPromptTitleBookmark =>
      'Don\'t forget your saved items';

  @override
  String get notificationPromptTitleLearning => 'Review while it\'s fresh';

  @override
  String get ok => 'OK';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingExamCet => 'TestDaF';

  @override
  String get onboardingExamGaokao => 'Goethe-Zertifikat';

  @override
  String get onboardingExamIelts => 'DSD I/II';

  @override
  String get onboardingExamOther => 'Other';

  @override
  String get onboardingExamPrompt => 'Which German exam are you preparing for?';

  @override
  String get onboardingExamTem => 'telc / ÖSD';

  @override
  String get onboardingExamToefl => 'DTZ (integration course)';

  @override
  String get onboardingPermissionsHint =>
      'To ensure the best experience, we\'ll request these permissions';

  @override
  String get onboardingPermissionsLater =>
      'Turned-off permissions aren\'t requested now; you can enable them later in Settings.';

  @override
  String get onboardingPermissionsMicrophone => 'Microphone';

  @override
  String get onboardingPermissionsNotification => 'Notifications';

  @override
  String get onboardingQ1OptionContent => 'Videos and podcasts';

  @override
  String get onboardingQ1OptionDaily => 'Daily conversation';

  @override
  String get onboardingQ1OptionExam => 'For an exam';

  @override
  String get onboardingQ1OptionOther => 'Other';

  @override
  String get onboardingQ1OptionTravel => 'Travel abroad';

  @override
  String get onboardingQ1OptionWork => 'Work';

  @override
  String get onboardingQ1Prompt =>
      'What\'s your main goal for improving your German listening and speaking?';

  @override
  String get onboardingQ2Option10 => 'About 10 minutes';

  @override
  String get onboardingQ2Option20 => 'About 20 minutes';

  @override
  String get onboardingQ2Option30 => '30+ minutes';

  @override
  String get onboardingQ2Option5 => 'About 5 minutes';

  @override
  String get onboardingQ2Prompt => 'How long do you plan to practice each day?';

  @override
  String get onboardingQ3OptionAiAssistant => 'AI Assistant';

  @override
  String get onboardingQ3OptionAppStore => 'App Store';

  @override
  String get onboardingQ3OptionBilibili => 'Bilibili';

  @override
  String get onboardingQ3OptionFriend => 'Friends';

  @override
  String get onboardingQ3OptionGithub => 'GitHub';

  @override
  String get onboardingQ3OptionOther => 'Other';

  @override
  String get onboardingQ3OptionReddit => 'Reddit';

  @override
  String get onboardingQ3OptionSearchEngine => 'Search engine';

  @override
  String get onboardingQ3OptionShortVideo => 'Short videos';

  @override
  String get onboardingQ3OptionTeacherSchool => 'Teacher or school';

  @override
  String get onboardingQ3OptionWechat => 'WeChat';

  @override
  String get onboardingQ3OptionXTwitter => 'X / Twitter';

  @override
  String get onboardingQ3OptionXiaohongshu => 'Xiaohongshu';

  @override
  String get onboardingQ3OptionYoutube => 'YouTube';

  @override
  String get onboardingQ3OtherHint =>
      'Optional (up to 50 characters): where did you hear about us?';

  @override
  String get onboardingQ3Prompt => 'How did you hear about us?';

  @override
  String get onboardingStart => 'Start Practicing';

  @override
  String get onboardingSummaryAnswersTitle => 'Your answers';

  @override
  String get onboardingSummaryDailyLabel => 'Daily practice';

  @override
  String get onboardingSummaryEdit => 'Edit';

  @override
  String get onboardingSummaryExamLabel => 'Exam';

  @override
  String get onboardingSummaryEyebrow => 'Did you know?';

  @override
  String get onboardingSummaryGoalLabel => 'Goal';

  @override
  String get onboardingSummaryHeadline =>
      'Improving German listening & speaking\nisn\'t about practicing with more materials,\nit\'s about practicing more thoroughly.';

  @override
  String get onboardingSummaryPoint1 =>
      'Practice with audio that matches your level';

  @override
  String get onboardingSummaryPoint2 =>
      'Understand what you hear in chunks and master vocabulary in context.';

  @override
  String get onboardingSummaryPoint3 =>
      'Develop a natural feel for German through extensive close listening and repetition.';

  @override
  String get onboardingSummaryPoint4 =>
      'Practice speaking through retelling, and turn what you hear into what you can say.';

  @override
  String get onboardingSummarySourceLabel => 'Source';

  @override
  String overdueDays(int count) {
    return 'Due ${count}d ago';
  }

  @override
  String overdueHours(int count) {
    return 'Due ${count}h ago';
  }

  @override
  String get overwrite => 'Overwrite';

  @override
  String get overwriteExistingSubtitle => 'Overwrite existing subtitles?';

  @override
  String get overwriteExistingSubtitleMessage =>
      'This will replace the current subtitles. Continue?';

  @override
  String get pasteAudioLink => 'Paste Link';

  @override
  String get pause => 'Pause';

  @override
  String get pauseInterval => 'Pause Interval';

  @override
  String get pauseLearning => 'Pause';

  @override
  String get pauseLearningConfirmMessage =>
      'Review scheduling for this audio will stop. You can resume anytime.';

  @override
  String get pauseLearningConfirmTitle => 'Pause Learning?';

  @override
  String get pauseModeFixed => 'Fixed';

  @override
  String get pauseModeMultiplier => 'Multiplier';

  @override
  String get pauseModeSmart => 'Auto';

  @override
  String get pauseMultiplier => 'Multiplier';

  @override
  String get pausedChipLabel => 'Paused';

  @override
  String get pdfAppendixTitle => 'Appendix · Sentence Analysis';

  @override
  String pdfExportFailed(String error) {
    return 'Failed to export PDF: $error';
  }

  @override
  String get pdfExportReminderConfirm => 'Got it';

  @override
  String get pdfExportReminderMessage =>
      'We recommend exporting the PDF after completing your First Round.\n\n listening sentence by sentence, repeating, and listening without subtitles help you master what you heard, and the PDF collects the translations and analysis of saved sentences, and saved words for later review.';

  @override
  String get pdfExportReminderTitle => 'The PDF is your review notes';

  @override
  String pdfMetaDuration(String duration) {
    return 'Duration $duration';
  }

  @override
  String pdfMetaSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences',
      one: '1 sentence',
    );
    return '$_temp0';
  }

  @override
  String pdfMetaWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get pdfOptionAnalysis => 'Key Sentence Analysis';

  @override
  String get pdfOptionTranslation => 'Translations of saved sentences';

  @override
  String get pdfOptionVocab => 'meanings of saved words';

  @override
  String get pdfPreviewTitle => 'Export Preview';

  @override
  String get pdfShare => 'Share';

  @override
  String get pickAudioFileFailed => 'Failed to select audio file';

  @override
  String get pickTranscriptFileFailed => 'Failed to select subtitle file';

  @override
  String get pinAudio => 'Pin to Top';

  @override
  String get pinCollection => 'Pin to Top';

  @override
  String get play => 'Play';

  @override
  String get playSentence => 'Play sentence';

  @override
  String get playbackFailedMessage => 'Please try again later.';

  @override
  String get playbackFailedTitle => 'Playback failed';

  @override
  String get playbackMode => 'Playback Mode';

  @override
  String get playbackSettings => 'Playback Settings';

  @override
  String get playbackSpeed => 'Playback Speed';

  @override
  String get playbackSpeedDragHint => 'Slide up or down · release to apply';

  @override
  String get player => 'Player';

  @override
  String get playing => 'Last';

  @override
  String podcastAlreadySubscribed(String name) {
    return 'Already subscribed — see Collection \"$name\"';
  }

  @override
  String get podcastAppleLink => 'Apple Podcasts';

  @override
  String get podcastDetails => 'Details';

  @override
  String get podcastEnclosureUrl => 'Audio URL';

  @override
  String get podcastEpisodeGuid => 'GUID';

  @override
  String get podcastEpisodeMeta => 'Episode Info';

  @override
  String get podcastFeedBlocked =>
      'This podcast source is blocking automated access on the current network. Try again later or switch to a different network.';

  @override
  String get podcastFeedUrl => 'RSS URL';

  @override
  String get podcastOpenLinkFailed => 'Could not open link';

  @override
  String get podcastOriginalLink => 'Link';

  @override
  String get podcastPreviewAppleFailed =>
      'Could not recognize the Apple Podcast link. The current network may not reach Apple\'s podcast lookup service. Try again later or switch networks.';

  @override
  String get podcastPreviewEmpty => 'No episodes were found yet.';

  @override
  String get podcastPreviewNetworkFailed =>
      'Could not fetch podcast content. Apple Podcasts or some RSS feeds may be unavailable on the current network. Try again later or switch networks.';

  @override
  String get podcastPreviewParseFailed =>
      'This podcast feed format is not supported, so the episode list could not be read.';

  @override
  String get podcastPreviewSubscribeFailed =>
      'Failed to add. Some RSS feeds or Apple Podcasts may be unavailable on the current network. Try again later or switch networks.';

  @override
  String podcastRefreshFailed(String error) {
    return 'Failed to refresh: $error';
  }

  @override
  String get podcastSearchEmpty => 'No podcasts found';

  @override
  String get podcastSearchFailed => 'Search failed, please try again';

  @override
  String get podcastSearchHint => 'Search podcasts or paste a link';

  @override
  String get podcastShowMore => 'More';

  @override
  String get podcastSignInRequiredMessage =>
      'Sign in to add curated podcasts to My Collections and keep learning future episodes.';

  @override
  String podcastSubscribeFailed(String error) {
    return 'Failed to subscribe: $error';
  }

  @override
  String get podcastSubscribing => 'Fetching podcast feed…';

  @override
  String get podcastTranscriptReminderConfirm => 'Got it';

  @override
  String get podcastTranscriptReminderMessage =>
      'Subtitles provided by podcasts vary in quality and may not match the audio. If they are inaccurate, you can use cloud transcription to generate subtitles instead.';

  @override
  String get podcastTranscriptReminderTitle =>
      'Podcast subtitles may be inaccurate';

  @override
  String get podcastUnsubscribe => 'Unsubscribe';

  @override
  String get practiceAddMark => 'Re-mark';

  @override
  String get practiceControlModeAuto => 'Auto';

  @override
  String get practiceControlModeManual => 'Manual';

  @override
  String get practiceRemoveMark => 'Unmark';

  @override
  String get previousSentence => 'Previous Sentence';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicyLocalNote =>
      'Echo Loop German edition is a local-first learning client: saved sentences, wrong words, study progress and subtitle history stay in the on-device database.\n\nWhen you use cloud transcription, AI explanations and similar features, the related audio or text is sent to the service address you configure in Settings for processing.\n\nCode changed by this fork is public in this repository. The upstream privacy policy covers original features; for fork-specific processing, the code is authoritative.';

  @override
  String get privacyPolicyUpstreamAction => 'View upstream privacy policy';

  @override
  String get profile => 'Profile';

  @override
  String get profileImageUnsupported =>
      'This image can\'t be used. Try a JPEG, PNG or WebP photo.';

  @override
  String get pronunciationPlay => 'Play pronunciation';

  @override
  String get pronunciationSignInRequiredMessage =>
      'Please sign in to play word or sentence audio.';

  @override
  String get pronunciationSignInRequiredTitle => 'Sign in to play audio';

  @override
  String publishedOn(String date) {
    return 'Released $date';
  }

  @override
  String readyToReview(int count) {
    return 'Ready to Review ($count)';
  }

  @override
  String recentCompletions(int count) {
    return 'Recently Completed Tasks ($count)';
  }

  @override
  String get recommendedForYou => 'Recommended for you';

  @override
  String get recycleBinClearAll => 'Clear All';

  @override
  String recycleBinClearAllConfirm(int count) {
    return 'Permanently delete all $count items? This cannot be undone.';
  }

  @override
  String get recycleBinEmpty => 'No removed items';

  @override
  String recycleBinItemCount(int count) {
    return '$count items';
  }

  @override
  String get recycleBinSortTimeAsc => 'Oldest Removed';

  @override
  String get recycleBinSortTimeDesc => 'Recently Removed';

  @override
  String get recycleBinTitle => 'Recycle Bin';

  @override
  String get redo => 'Redo';

  @override
  String get releaseNotesTitle => 'What\'s New';

  @override
  String get reminderSettings => 'Review Reminder';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get removeFile => 'Remove';

  @override
  String get removeFromCollection => 'Delete';

  @override
  String get renameAudio => 'Rename';

  @override
  String get renameCollection => 'Rename';

  @override
  String get repeatCount => 'Repeat Count';

  @override
  String get replace => 'Replace';

  @override
  String get replaceTranscriptMessage =>
      'A subtitle file already exists. Do you want to replace it?';

  @override
  String get replaceTranscriptTitle => 'Replace Subtitles';

  @override
  String get resetLearningProgress => 'Reset Progress';

  @override
  String resetLearningProgressConfirmMessage(String name) {
    return 'This will clear all learning progress for \"$name\". This action cannot be undone.';
  }

  @override
  String get resetLearningProgressConfirmTitle => 'Reset Learning Progress?';

  @override
  String get resetLearningProgressDone => 'Learning progress has been reset';

  @override
  String get resetNewUserGuide => 'Reset New User Guide';

  @override
  String get resetNewUserGuideDone => 'New user guide has been reset';

  @override
  String get resetOnboarding => 'Reset Onboarding Survey';

  @override
  String get resetOnboardingDone =>
      'Onboarding reset; please restart the app to retake the survey';

  @override
  String get resumeFromSentenceStartDisabledDescription =>
      'When replaying the current sentence, playback will resume from where you paused';

  @override
  String get resumeFromSentenceStartEnabledDescription =>
      'When replaying the current sentence, playback will start from its beginning';

  @override
  String get resumeFromSentenceStartTitle => 'Replay from Sentence Start';

  @override
  String get resumeLearning => 'Resume Learning';

  @override
  String get retellAiReviewAudioPreparationError =>
      'Couldn\'t prepare the recording for AI review.';

  @override
  String get retellAiReviewAudioTooLarge =>
      'The prepared recording exceeds the 2 MB limit.';

  @override
  String get retellAiReviewCorrectionTypeCase => 'Case';

  @override
  String get retellAiReviewCorrectionTypeCohesion => 'Cohesion';

  @override
  String get retellAiReviewCorrectionTypeGender => 'Gender';

  @override
  String get retellAiReviewCorrectionTypeGrammar => 'Grammar';

  @override
  String get retellAiReviewCorrectionTypePhrasing => 'Phrasing';

  @override
  String get retellAiReviewCorrectionTypePreposition => 'Preposition';

  @override
  String get retellAiReviewCorrectionTypeRedundancy => 'Wordy';

  @override
  String get retellAiReviewCorrectionTypeWordChoice => 'Word choice';

  @override
  String get retellAiReviewCorrectionTypeWordOrder => 'Word order';

  @override
  String get retellAiReviewCorrections => 'Expression corrections';

  @override
  String get retellAiReviewError =>
      'The AI review could not be completed. Please try again.';

  @override
  String get retellAiReviewEvaluating => 'Evaluating…';

  @override
  String get retellAiReviewGenerating => 'Generating…';

  @override
  String get retellAiReviewKeyPoints => 'Key point coverage';

  @override
  String get retellAiReviewLabelOriginal => 'Original';

  @override
  String get retellAiReviewLabelTip => 'Tip';

  @override
  String get retellAiReviewLabelYouSaid => 'You said';

  @override
  String get retellAiReviewPlayRecording => 'Play recording';

  @override
  String get retellAiReviewRetry => 'Retry';

  @override
  String get retellAiReviewSignInRequiredMessage =>
      'AI retell review uses the cloud AI service. Sign in to get feedback on your retelling.';

  @override
  String get retellAiReviewSignInRequiredTitle =>
      'Sign in to use AI retell review';

  @override
  String get retellAiReviewStatusAdded => 'Added';

  @override
  String get retellAiReviewStatusCovered => 'Covered';

  @override
  String get retellAiReviewStatusDistorted => 'Distorted';

  @override
  String get retellAiReviewStatusMissed => 'Missed';

  @override
  String get retellAiReviewStatusPartial => 'Partial';

  @override
  String get retellAiReviewStopRecording => 'Stop recording';

  @override
  String get retellAiReviewSuggestion => 'Suggestion';

  @override
  String get retellAiReviewTitle => 'AI Retell Review';

  @override
  String get retellAiReviewTooltip => 'AI review';

  @override
  String get retellAutoPlaybackEnable => 'Enable';

  @override
  String get retellAutoPlaybackKeepOff => 'Not Now';

  @override
  String get retellAutoPlaybackPromptMessage =>
      'When enabled, your recording plays automatically after each retelling so you can review your pronunciation right away. You can change this anytime in Settings.';

  @override
  String get retellAutoPlaybackPromptTitle =>
      'Auto-play your recording after retelling?';

  @override
  String get retellBriefingSentenceLevel => 'Per Sentence';

  @override
  String get retellBriefingSubtitle =>
      'Retell right away, or tap play to listen first.';

  @override
  String get retellBriefingTitle => 'Listen & Retell';

  @override
  String get retellCompleteTitle => 'Listen & Retell Complete';

  @override
  String get retellDisplayHide => 'Hidden';

  @override
  String get retellDisplayHideAll => 'Hidden';

  @override
  String get retellDisplayKeywordsOnly => 'Partial';

  @override
  String get retellDisplayOriginal => 'Original';

  @override
  String get retellDisplayShow => 'Visible';

  @override
  String get retellDisplayShowAll => 'Visible';

  @override
  String get retellDisplayTranslation => 'Translation';

  @override
  String get retellExitConfirmMessage =>
      'Current segment progress will be saved.';

  @override
  String get retellExitConfirmTitle => 'Exit Listen & Retell?';

  @override
  String get retellKeywordMethod => 'Visible words';

  @override
  String get retellKeywordMethodAi => 'AI';

  @override
  String get retellKeywordMethodOff => 'Off';

  @override
  String get retellKeywordMethodRandom => 'Random';

  @override
  String get retellKeywordRatio => 'Visible Words';

  @override
  String get retellListeningPhase => 'Listen closely...';

  @override
  String retellParagraphDuration(String duration) {
    return '${duration}s';
  }

  @override
  String retellParagraphProgress(int current, int total) {
    return 'Segment $current/$total';
  }

  @override
  String retellPassInfo(int count) {
    return 'Practiced ${count}x';
  }

  @override
  String get retellPauseMode => 'Pause between segments';

  @override
  String get retellPracticeAgain => 'Practice Again';

  @override
  String get retellPreListenHint => 'Tap play to listen, or retell right away';

  @override
  String get retellPromptLanguage => 'Retell with';

  @override
  String get retellPromptLanguageOriginal => 'German';

  @override
  String get retellPromptLanguageTranslation => 'Translation';

  @override
  String get retellPromptLanguageTranslationDesc =>
      'Shows the AI translation instead of the German text, so you can retell in German from the translation.';

  @override
  String get retellRepeatCount => 'Repeat per segment';

  @override
  String get retellSettingsTitle => 'Retell Settings';

  @override
  String get retellSkip => 'Skip';

  @override
  String get retellSkippedSuffix => 'Skipped';

  @override
  String get retellTitle => 'Listen & Retell';

  @override
  String get retry => 'Retry';

  @override
  String get exportCancelled => 'Export cancelled';

  @override
  String get retryDownload => 'Retry';

  @override
  String get retryTranscription => 'Retry';

  @override
  String get review => 'Review';

  @override
  String get reviewBlindListenDesc =>
      'Listen again to feel how your comprehension has improved';

  @override
  String get reviewBriefingTipDifficultPractice =>
      'Listen to the full text without subtitles first, then shadow the sentences you still struggle with.';

  @override
  String get reviewBriefingTipRetellSummary =>
      'Summarize the full audio in 3-5 sentences.';

  @override
  String get reviewCompletionReviewed => 'Reviewed';

  @override
  String get reviewDifficultPracticeCompleteTitle =>
      'Saved Sentences Practice Complete';

  @override
  String get reviewDifficultPracticeDesc =>
      'Relisten to the full text and shadow the parts you still struggle with';

  @override
  String get reviewDifficultPracticeNone =>
      'No saved sentences to practice. Auto-completed.';

  @override
  String reviewDifficultPracticeProgress(int current, int total) {
    return 'Sentence $current/$total';
  }

  @override
  String get reviewDifficultPracticeTitle => 'Full-text practice';

  @override
  String get reviewDue => 'Review due';

  @override
  String get reviewReady => 'Ready to review';

  @override
  String reviewReminderBody(String audioName, int round) {
    return '$audioName · Review round $round is ready';
  }

  @override
  String get reviewReminderSavedBody1 =>
      'Time to review your saved sentences and words';

  @override
  String get reviewReminderSavedBody10 =>
      'Listening builds over time. Review your saved sentences';

  @override
  String get reviewReminderSavedBody2 =>
      'Listen to your saved sentences once more to lock them in';

  @override
  String get reviewReminderSavedBody3 => 'A few sentences in spare time add up';

  @override
  String get reviewReminderSavedBody4 =>
      'Your saved sentences are waiting for you';

  @override
  String get reviewReminderSavedBody5 =>
      'Repetition is how it sticks. Let\'s review';

  @override
  String get reviewReminderSavedBody6 =>
      'Listen a few more times and your saved sentences become yours';

  @override
  String get reviewReminderSavedBody7 =>
      'Spaced repetition is the key to memory. Let\'s do a round';

  @override
  String get reviewReminderSavedBody8 =>
      'Hear a familiar sentence again and you\'ll notice something new';

  @override
  String get reviewReminderSavedBody9 =>
      'Saved items need review, or they\'ll fade';

  @override
  String get reviewRetellParagraphDesc =>
      'Retell again to improve comprehension and expression';

  @override
  String get reviewRetellSummaryDesc =>
      'Summarize the full text, grasp its overall flow, and check how well you have learned it.';

  @override
  String get reviewRound0 => 'Review 1';

  @override
  String get reviewRound1 => 'Review 2';

  @override
  String get reviewRound14 => 'Review 6';

  @override
  String get reviewRound2 => 'Review 3';

  @override
  String get reviewRound28 => 'Review 7';

  @override
  String get reviewRound4 => 'Review 4';

  @override
  String get reviewRound7 => 'Review 5';

  @override
  String get reviewStatisticsAll => 'All';

  @override
  String get reviewStatisticsContent => 'Reviewed content';

  @override
  String get reviewStatisticsContentExplanation =>
      'Completed at least one review';

  @override
  String reviewStatisticsCurrentDue(String count) {
    return '$count ready to review';
  }

  @override
  String reviewStatisticsCurrentDueBreakdown(Object overdue, Object today) {
    return '$overdue overdue, $today due today';
  }

  @override
  String get reviewStatisticsDuration => 'Review time';

  @override
  String get reviewStatisticsEmptyRatings => 'No ratings yet';

  @override
  String get reviewStatisticsHistory => 'History';

  @override
  String reviewStatisticsItemCount(int count) {
    return '$count items';
  }

  @override
  String get reviewStatisticsLearningRhythm => 'Learning rhythm';

  @override
  String get reviewStatisticsLoadError => 'Could not load statistics';

  @override
  String get reviewStatisticsRatings => '30-day retention rate';

  @override
  String get reviewStatisticsRecentPerformance => 'Recent performance';

  @override
  String get reviewStatisticsRetentionExplanation =>
      'Based on each item\'s first review in the last 30 days.\nRetention rate = (Got it + Easy) / Total';

  @override
  String get reviewStatisticsRetentionRate => 'Retention';

  @override
  String get reviewStatisticsReviewPlan => 'Review plan';

  @override
  String get reviewStatisticsSentences => 'Sentences';

  @override
  String get reviewStatisticsStreak => 'Review streak';

  @override
  String reviewStatisticsStreakExplanation(int count) {
    return 'Reviewed on $count consecutive days';
  }

  @override
  String get reviewStatisticsTitle => 'Review statistics';

  @override
  String get reviewStatisticsTodayCompleted => 'Completed today';

  @override
  String get reviewStatisticsTodayOverview => 'Today at a glance';

  @override
  String get reviewStatisticsTodayShort => 'Today';

  @override
  String get reviewStatisticsTrend => 'Last 30 days';

  @override
  String get reviewStatisticsTrendExplanation =>
      'Distinct saved items completed each day';

  @override
  String get reviewStatisticsUpcoming => 'Next 7 days, including today';

  @override
  String get reviewStatisticsUpcomingExplanation =>
      'Saved items due on each day';

  @override
  String get reviewStatisticsVocabulary => 'Vocabulary';

  @override
  String get reviewStatusRemaining => 'Remaining';

  @override
  String reviewUnlockIn(int days) {
    return 'Unlocks in $days days';
  }

  @override
  String reviewUnlockInHours(int hours) {
    return 'Unlocks in $hours hours';
  }

  @override
  String get save => 'Save';

  @override
  String get savedReviewReminderDescription =>
      'Review saved content during commute or before bed for best results';

  @override
  String get savedReviewReminderSection => '‘Saved’ Review Reminder';

  @override
  String get savedReviewReminderTime => 'Daily Reminder Time';

  @override
  String get savedReviewReminderToggle => 'Saved Content Reminder';

  @override
  String get seconds => 'seconds';

  @override
  String get selectAll => 'Select All';

  @override
  String get selectAudioFile => 'Select Audio File';

  @override
  String get selectAudioFolder => 'Select folder';

  @override
  String get selectCollection => 'Collection (Optional)';

  @override
  String get selectColor => 'Select Color';

  @override
  String get selectDifficulty => 'How difficult was this?';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get senseGroupLoadFailed => 'Chunking failed, please retry';

  @override
  String get senseGroupSignInRequiredMessage =>
      'Please sign in before using AI features.';

  @override
  String get senseGroupSignInRequiredTitle => 'Sign in to use AI features';

  @override
  String get sentenceAudioUnavailable =>
      'The audio file is unavailable, so it can\'t be played.';

  @override
  String sentenceCountLabel(int count) {
    return '$count sentences';
  }

  @override
  String get sentenceDetailLoadFailed =>
      'Couldn\'t load the transcript. Please try again.';

  @override
  String get sentenceDetailRetry => 'Retry';

  @override
  String sentenceDuration(String duration) {
    return '${duration}s';
  }

  @override
  String get sentenceMenuActionFailed =>
      'Couldn\'t complete this action. Please try again.';

  @override
  String get sentenceMenuExplain => 'AI explanation';

  @override
  String get sentenceMenuSave => 'Save sentence';

  @override
  String get sentenceMenuSaved => 'Sentence saved';

  @override
  String get sentenceMenuUnsave => 'Unsave sentence';

  @override
  String get sentenceMenuUnsaved => 'Sentence unsaved';

  @override
  String get sentenceTranslationLoadFailed =>
      'Translation failed. Tap to retry.';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSessionOnly => 'Settings apply to current session only';

  @override
  String shadowingPassInfo(int count) {
    return 'Practiced ${count}x';
  }

  @override
  String get showPlaybackSpeedButtonSubtitle =>
      'Show the playback speed button in the playback controls of learning tasks.';

  @override
  String get showPlaybackSpeedButtonToggle => 'Show playback speed button';

  @override
  String get showRecommendationSubtitle =>
      'Show the \"Recommended for you\" card on the Study page';

  @override
  String get showRecommendationToggle => 'Show recommendation card';

  @override
  String get showTranscript => 'Show subtitles';

  @override
  String get showWeeklyChartSubtitle =>
      'Show the weekly study time chart on the Study page';

  @override
  String get showWeeklyChartToggle => 'Show weekly study chart';

  @override
  String silenceSkipped(int seconds) {
    return 'Skipped ${seconds}s of silence';
  }

  @override
  String get silenceThreshold => 'Silence Threshold';

  @override
  String silenceThresholdValue(int seconds) {
    return '${seconds}s';
  }

  @override
  String get singleSentence => 'Single Sentence';

  @override
  String get singleSentenceLoop => 'Single-sentence loop';

  @override
  String get singleSentenceMode => 'Intensive Listening';

  @override
  String get skipSilenceDescription => 'Skip long silences between sentences';

  @override
  String get skipSilenceTitle => 'Auto-skip Silence';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String sleepTimerA11yActive(String time) {
    return 'Sleep timer, $time remaining, tap to adjust';
  }

  @override
  String sleepTimerMinutes(int count) {
    return '$count min';
  }

  @override
  String get sleepTimerOff => 'Turn off timer';

  @override
  String get sortByDateAsc => 'oldest First';

  @override
  String get sortByDateDesc => 'Newest First';

  @override
  String get sortByNameAsc => 'Name (A-Z)';

  @override
  String get sortByNameDesc => 'Name (Z-A)';

  @override
  String get sortByOriginalDateAsc => 'Oldest Released';

  @override
  String get sortByOriginalDateDesc => 'Latest Released';

  @override
  String get sortDefault => 'Default';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get soundSettings => 'Sound';

  @override
  String get speechPermActionGrant => 'Grant';

  @override
  String get speechPermActionOpenSettings => 'Open Settings';

  @override
  String get speechPermDeniedHint =>
      'You once denied access. Please enable it in System Settings.';

  @override
  String get speechPermDialogTitleDenied => 'Permissions Denied';

  @override
  String get speechPermDialogTitleRequest => 'Permissions Required';

  @override
  String get speechPermDialogTitleRestricted => 'Device Restricted';

  @override
  String get speechPermItemMic => 'Microphone';

  @override
  String get speechPermItemMicDesc =>
      'Record your speech for pronunciation evaluation';

  @override
  String get speechPermRestrictedHint =>
      'Recording is restricted on this device by parental controls or MDM.';

  @override
  String get speechPermStatusDenied => 'Denied';

  @override
  String get speechPermStatusPending => 'Not granted';

  @override
  String get speechPermUnsupportedToast =>
      'Recording is not supported on this platform';

  @override
  String get speechRecognition => 'Speech Recognition';

  @override
  String get splitSentenceHere => 'Split sentence here';

  @override
  String get stageBookmarkReview => 'Sentence Review';

  @override
  String get stageBreakdownLessThanOneMin => '<1m';

  @override
  String get stageBreakdownListenShort => 'Listen';

  @override
  String get stageBreakdownNoRecord => 'No study record for this day';

  @override
  String get stageBreakdownNoStageData =>
      'Detailed breakdown data starts recording from this version';

  @override
  String get stageBreakdownSpeakShort => 'Speak';

  @override
  String get stageBreakdownTotal => 'Total';

  @override
  String get stageFlashcard => 'Vocabulary Review';

  @override
  String get startButton => 'Start';

  @override
  String get startLearning => 'Start practicing';

  @override
  String get startPractice => 'Start Practicing';

  @override
  String get startTranscription => 'Start Transcription';

  @override
  String get startupLocalDataErrorMessage =>
      'Your data couldn\'t load normally. Please retry. If the problem persists, contact us.';

  @override
  String get startupLocalDataErrorTitle => 'Sorry, something went wrong';

  @override
  String get startupLocalDataViewLogs => 'View logs';

  @override
  String get statDifficultSentences => 'challenging';

  @override
  String get statParagraphs => 'Segments';

  @override
  String get statSentences => 'Sentences';

  @override
  String get stepBlindListening => 'Listen without subtitles';

  @override
  String get stepBlindListeningDesc =>
      'Listen to the entire audio/video without subtitles.Get the gist.';

  @override
  String get stepFullTextRetelling => 'Full Text Retelling';

  @override
  String get stepIntensiveListening => 'Listen sentence by sentence';

  @override
  String get stepIntensiveListeningDesc =>
      'Listen sentence by sentence with automatic pauses.For challenging sentences, tap “Unclear” to save them and view AI analysis.';

  @override
  String stepProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String stepProgressLabel(int current, int total, String stage) {
    return 'Stage $current/$total ($stage)';
  }

  @override
  String get stepRetelling => 'Listen & Retell';

  @override
  String get stepRetellingDesc =>
      'Listen and Retell segment by segment. Follow the original transcript or retell it in your own words';

  @override
  String get stepShadowing => 'Full-text shadowing';

  @override
  String get stepShadowingDesc => 'Shadow the whole text sentence by sentence.';

  @override
  String get stop => 'Stop';

  @override
  String get stopPlayback => 'Stop playback';

  @override
  String get storage => 'Data & Storage';

  @override
  String streakDays(int count) {
    return '${count}d streak';
  }

  @override
  String get study => 'Study';

  @override
  String get studyDurationNoRecords => 'No study records';

  @override
  String get studyLookupEntry => 'Lookup';

  @override
  String get studyTasks => 'Study Tasks';

  @override
  String studyTimeHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String studyTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String subStageLabelFirstLearn(String subStage) {
    return 'First Round - $subStage';
  }

  @override
  String subStageLabelReview(String reviewName, String subStage) {
    return '$reviewName - $subStage';
  }

  @override
  String get subscribePodcast => 'Subscribe Podcast';

  @override
  String get subtitleAddSentenceHere => 'Add sentence';

  @override
  String get subtitleEditSentenceText => 'Edit text';

  @override
  String get subtitleEditorVideoLoadFailed =>
      'Couldn\'t load the video. You can still edit subtitles.';

  @override
  String get subtitleEditsSaved => 'Subtitle changes saved.';

  @override
  String get subtitleStripDialogueDashes => 'Remove leading dashes';

  @override
  String get subtitleStripDialogueDashesDone => 'Leading dashes removed';

  @override
  String get subtitleStripDialogueDashesNone => 'No leading dashes to remove';

  @override
  String get subtitleErrorEmptyTitle => 'No subtitle entries found';

  @override
  String get subtitleErrorGenericTitle => 'Upload failed';

  @override
  String get subtitleErrorInvalidTitle => 'Invalid subtitle format';

  @override
  String get subtitleErrorUnsupportedTitle => 'Unsupported subtitle format';

  @override
  String get subtitleFileEmpty =>
      'Subtitle file is empty or corrupted — no subtitle entries found.';

  @override
  String get subtitleFontSize => 'Text size';

  @override
  String get subtitleFontSizeDecrease => 'Smaller text';

  @override
  String get subtitleFontSizeIncrease => 'Larger text';

  @override
  String get subtitleFontWeight => 'Weight';

  @override
  String get subtitleFontWeightDecrease => 'Lighter';

  @override
  String get subtitleFontWeightIncrease => 'Bolder';

  @override
  String get subtitleFormatInvalid =>
      'Invalid subtitle format. Only standard SRT and VTT files are supported.';

  @override
  String get subtitleInsertSentenceAbove => 'Insert sentence above';

  @override
  String get subtitleInsertSentenceBelow => 'Insert sentence below';

  @override
  String get subtitleInsertSentenceNoGap =>
      'No gap here. Drag boundaries to make room first.';

  @override
  String get subtitleNewSentenceHint => 'Type the new sentence';

  @override
  String get subtitleNewWordHint => 'New word';

  @override
  String get subtitlePairedBadge => 'Subtitle matched, imported together';

  @override
  String get subtitleTextEditHint => 'Enter to save · Esc to cancel';

  @override
  String get subtitleTextPreview => 'Preview';

  @override
  String get subtitleTextSettings => 'Subtitle Text';

  @override
  String subtitleUnsupportedFormat(String ext) {
    return 'Unsupported subtitle format: .$ext. Only SRT and VTT files are supported.';
  }

  @override
  String get tagName => 'Tag Name';

  @override
  String get tapBookmarkIcon => 'Tap bookmark icon to save';

  @override
  String get tapToCreateCollection => 'Tap + to create your first collection';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeModeDark => 'Dark Mode';

  @override
  String get themeModeLight => 'Light Mode';

  @override
  String get themeModeSystem => 'Follow System';

  @override
  String timeAgoHours(int hours) {
    return '${hours}h ago';
  }

  @override
  String get timeAgoJustNow => 'Just now';

  @override
  String timeAgoMinutes(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String timeFromNowSeconds(int seconds) {
    return 'in $seconds seconds';
  }

  @override
  String get timeMachine => 'Time Machine';

  @override
  String get timeMachineCurrentTime => 'Debug time';

  @override
  String get timeMachineReset => 'Use system time';

  @override
  String get timeMachineSelectDate => 'Select date';

  @override
  String get timeMachineSelectTime => 'Select time';

  @override
  String get timeMachineUseSystemTime => 'Use system time';

  @override
  String get times => 'times';

  @override
  String get todayNewWordsShort => 'New words';

  @override
  String get todayStudyTimeShort => 'Today';

  @override
  String get transcript => 'subtitles';

  @override
  String transcriptionAudioDuration(Object duration) {
    return 'Duration: $duration';
  }

  @override
  String transcriptionAudioFileSize(Object size) {
    return 'File size: $size';
  }

  @override
  String get transcriptionAudioUnknown => 'Not detected';

  @override
  String get transcriptionComplete => 'Complete!';

  @override
  String get transcriptionCompressing => 'Compressing audio...';

  @override
  String get transcriptionDamagedConfirmMessage =>
      'This audio may be damaged or in an incompatible format. Transcribe anyway?';

  @override
  String get transcriptionDamagedConfirmTitle => 'Audio may be damaged';

  @override
  String get transcriptionEmptyResult => 'No speech detected';

  @override
  String get transcriptionEmptyResultHint =>
      'The audio may contain too much background noise.';

  @override
  String get transcriptionErrorApiDeprecated =>
      'This app version is no longer supported. Please update the app.';

  @override
  String get transcriptionErrorAudioExpired =>
      'Uploaded audio has expired. Please retry.';

  @override
  String get transcriptionErrorAudioNotFound =>
      'Uploaded audio was not found. Please retry.';

  @override
  String transcriptionErrorCompressedFileTooLarge(int maxMb) {
    return 'Compressed file still exceeds ${maxMb}MB';
  }

  @override
  String get transcriptionErrorAudioExtractionFailed =>
      'Could not extract audio from this video. Please try again.';

  @override
  String get transcriptionErrorCompression =>
      'Audio compression failed. Please check the audio and try again.';

  @override
  String get transcriptionErrorConnection => 'Unable to connect to server';

  @override
  String transcriptionErrorFileTooLarge(int maxMb) {
    return 'File too large (max ${maxMb}MB)';
  }

  @override
  String get transcriptionErrorRequestInvalid =>
      'The transcription request was invalid. Please update the app and retry.';

  @override
  String get transcriptionErrorServer =>
      'Please check the audio and try again later';

  @override
  String get transcriptionErrorTimeout => 'Request timed out, please retry';

  @override
  String get transcriptionErrorUnknown =>
      'Please check the audio and try again later';

  @override
  String get transcriptionFailed => 'Transcription failed';

  @override
  String get transcriptionProcessing => 'Transcribing...';

  @override
  String transcriptionSegmentProgress(int current, int total) {
    return 'Segment $current of $total';
  }

  @override
  String get transcriptionSignInRequiredMessage =>
      'AI transcription uses the cloud transcription service. Sign in to transcribe audio with AI.';

  @override
  String get transcriptionSignInRequiredTitle =>
      'Sign in to use AI transcription';

  @override
  String get transcriptionSilentConfirmMessage =>
      'This audio appears to be silent with no speech. Transcribe anyway?';

  @override
  String get transcriptionSilentConfirmProceed => 'Transcribe anyway';

  @override
  String get transcriptionSilentConfirmTitle => 'Audio may be empty';

  @override
  String get transcriptionUploading => 'Uploading...';

  @override
  String get unclearAutoSaveDialogConfirm => 'Got it';

  @override
  String get unclearAutoSaveDialogHint =>
      'You can change this anytime in Me → Learning Settings.';

  @override
  String get unclearAutoSaveDialogMessage =>
      'When you tap \"Unclear\", the sentence is saved automatically so you can review it later.';

  @override
  String get unclearAutoSaveDialogTitle => 'Auto-save unclear sentences';

  @override
  String get unclearAutoSaveSwitchOff => 'Off';

  @override
  String get unclearAutoSaveSwitchOn => 'On';

  @override
  String get undo => 'Undo';

  @override
  String get unitDay => 'd';

  @override
  String get unitHour => 'h';

  @override
  String get unitItem => 'items';

  @override
  String get unitMinute => 'min';

  @override
  String get unitSecond => 's';

  @override
  String get unlockReviewNow => 'Unlock now';

  @override
  String get unpinAudio => 'Unpin';

  @override
  String get unpinCollection => 'Unpin';

  @override
  String upcomingReviews(int count) {
    return 'Upcoming Reviews ($count)';
  }

  @override
  String updateAvailable(String version) {
    return 'New Version v$version';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateNow => 'Update Now';

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String get uploadTranscript => 'Upload Subtitles';

  @override
  String get version => 'Version';

  @override
  String get videoHideTrack => 'Hide video';

  @override
  String get videoLoadFailed => 'Failed to load video';

  @override
  String get videoLoading => 'Loading video…';

  @override
  String get videoRetry => 'Retry';

  @override
  String get viewSentenceExplanation => 'View sentence explanation';

  @override
  String get viewSourceCode => 'Open Source Project';

  @override
  String get warmUpCardBadge => 'Recommended First';

  @override
  String get warmUpCardSubtitle =>
      'Listen once to get the main idea. You don\'t need to catch every word.';

  @override
  String get warmUpCardTitle => 'Warm-up Listening';

  @override
  String get waveformAudioMissing =>
      'No audio found. You can still edit subtitles below.';

  @override
  String get waveformLoadFailed =>
      'Waveform unavailable. You can still edit subtitles below.';

  @override
  String waveformLoading(int progress) {
    return 'Loading waveform $progress%';
  }

  @override
  String get waveformRetry => 'Retry';

  @override
  String get waveformZoom => 'Zoom';

  @override
  String get waveformZoomIn => 'Zoom in';

  @override
  String get waveformZoomOut => 'Zoom out';

  @override
  String get weekStudyTimeShort => 'This Week';

  @override
  String get wholeTextLoop => 'loop entire media';

  @override
  String wordCountLabel(int count) {
    return '$count words';
  }

  @override
  String get wordEditAction => 'Edit';

  @override
  String get wordHighlightDescription =>
      'Highlight each word as it is spoken in the original audio';

  @override
  String get wordHighlightTitle => 'Highlight Words During Playback';

  @override
  String get germanVoiceSpeaker => 'German Voice';

  @override
  String get asrBackendCloudWhisper => 'Cloud Whisper';

  @override
  String get asrBackendSystem => 'System Recognition';

  @override
  String get asrBackendIntro =>
      'Recognition backend for shadowing and retelling. Cloud Whisper requires internet access and uploads your recording, with better German accuracy; system recognition is available only on iOS, offline use depends on the system, and accuracy is not guaranteed.';

  @override
  String get asrBackendCloudWhisperRecommended => 'Cloud Whisper (Recommended)';

  @override
  String get asrBackendCloudWhisperSubtitle =>
      'Self-hosted Large-v3-Turbo. Requires internet and uploads your recording; better German accuracy.';

  @override
  String get asrBackendSystemSubtitle =>
      'Apple system speech recognition. May require internet; offline use depends on the system, and accuracy varies by device.';

  @override
  String get asrBackendSystemUnavailableSubtitle =>
      'System recognition is available only on iOS. This device has no on-device recognition; if this option is saved, recordings are still uploaded to the cloud for recognition.';

  @override
  String get asrBackendUnavailable => 'Unavailable';

  @override
  String get asrBackendSystemUnavailableLabel =>
      'System Recognition (Unavailable)';

  @override
  String get asrBackendSavedPlatformNotice =>
      'System Recognition is currently saved, but this device has no on-device recognition. Recordings are still uploaded to the cloud for recognition.';

  @override
  String get other => 'Other';

  @override
  String get aboutEchoLoop => 'About Echo Loop';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get appInformation => 'App Information';

  @override
  String get favoriteReviewLearnAhead => 'Learn ahead';

  @override
  String get favoriteReviewLearnAheadHint =>
      'Review upcoming cards early after finishing other cards';

  @override
  String get favoriteReviewLearnAheadOff => 'Off';

  @override
  String favoriteReviewLearnAheadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get aiQuotaNextReset => 'Next reset';

  @override
  String get aiQuotaWaitForResetMessage =>
      'You can use AI again after your credits reset.';

  @override
  String get importVideoFromGallery => 'Import from Gallery';

  @override
  String get selectVideo => 'Select Video';

  @override
  String get pickVideoFailed =>
      'Could not read the video. Check photo library access and try again.';

  @override
  String get aiQuotaPauseTitle => 'AI assistance is taking a short break';

  @override
  String get aiQuotaPauseBody =>
      'AI assistance has been paused due to frequent use. It will resume automatically.';

  @override
  String get aiQuotaResumeAt => 'Resumes at';

  @override
  String get aiQuotaPauseMessage =>
      'AI assistance is temporarily paused and will resume automatically.';

  @override
  String get aiQuotaPausedRecording =>
      'Cloud recognition is paused. Your recording has been saved.';

  @override
  String get collectionContentLoading => 'Loading content…';

  @override
  String get collectionContentLoadFailed =>
      'Failed to load content. Pull down to retry.';

  @override
  String get collectionContentLoadFailedBadge => 'Load failed';

  @override
  String get podcastRefreshFailedBadge => 'Refresh failed';

  @override
  String removeFromCollectionBatchConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items?',
      one: 'Delete 1 item?',
    );
    return '$_temp0';
  }

  @override
  String get favoriteReviewAdvanceMode => 'Review mode';

  @override
  String get favoriteReviewAdvanceModeManual => 'Manual';

  @override
  String get favoriteReviewAdvanceModeAuto => 'Auto';

  @override
  String get favoriteReviewAutoAdvanceDelay => 'Wait Time';

  @override
  String get favoriteReviewAutoAdvanceDelayHint =>
      'Delay before the next automatic action';

  @override
  String favoriteReviewAutoAdvanceDelaySeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get favoriteReviewAutoAdvanceCountdown =>
      'Runs automatically when the countdown ends';

  @override
  String get feedback => 'Feedback & Suggestions';

  @override
  String get favoriteSignInRequiredTitle => 'Sign in to save favorites';

  @override
  String get favoriteSignInRequiredMessage =>
      'Favorites sync to your account. Sign in to save them.';

  @override
  String get playGapTitle => 'Play Gaps Between Sentences';

  @override
  String get playGapDescription =>
      'Play the picture and sound between sentences so the video does not jump';

  @override
  String get playGapVideoTitle => 'Video materials';

  @override
  String get playGapAudioTitle => 'Audio materials';

  @override
  String get skipSilenceTakenOverByPlayGap =>
      'Replaced by gap playback for video and audio, so silence is not skipped';

  @override
  String get authWelcomeBackSubtitle => 'Sign in to continue learning German';

  @override
  String get sortManual => 'Manual Order';

  @override
  String get dragToReorder => 'Drag to reorder';

  @override
  String get manualOrderSaveFailed =>
      'Couldn\'t save the new order. Please try again.';

  @override
  String get listenAndRepeatAutoPlaybackPromptTitle =>
      'Auto-play your recording after shadowing?';

  @override
  String get listenAndRepeatAutoPlaybackPromptMessage =>
      'When enabled, your recording plays automatically after you repeat each sentence so you can review your pronunciation right away. You can change this anytime in Settings.';

  @override
  String get favoriteReviewAutoAdvancePromptTitle =>
      'Auto-advance favorite reviews?';

  @override
  String get favoriteReviewAutoAdvancePromptMessage =>
      'When enabled, cards automatically flip and advance. You can adjust this anytime in Review Settings.';

  @override
  String get studyFavoriteSentences => 'Saved Sentences';

  @override
  String get studyFavoriteVocabulary => 'Saved Words';

  @override
  String get favoriteReviewStudyPageMinDueCount => 'Show on Study page';

  @override
  String get favoriteReviewStudyPageMinDueCountHint =>
      'Saved sentences and vocabulary each appear once this many are due';

  @override
  String favoriteReviewStudyPageMinDueCountValue(int count) {
    return '$count due';
  }

  @override
  String get autoPlayListenAndRepeatRecordingToggle =>
      'Auto-play shadowing recording';

  @override
  String get autoPlayListenAndRepeatRecordingSubtitle =>
      'After you repeat a sentence, automatically play your recording for pronunciation review';

  @override
  String get languageGerman => 'German';

  @override
  String get subtitleHistory => 'Subtitle history';

  @override
  String get subtitleHistoryEmpty => 'No previous subtitle versions yet.';

  @override
  String get subtitleHistoryRestore => 'Restore';

  @override
  String get subtitleHistoryRestored => 'Restored to this version.';

  @override
  String get subtitleHistoryFailed => 'Could not restore this version.';

  @override
  String get subtitleHistoryHint =>
      'Earlier subtitles are kept here before they are replaced.';

  @override
  String subtitleHistoryMeta(int sentences, int words) {
    return '$sentences sentences · $words words';
  }

  @override
  String get chooseSubtitleTrack => 'Choose subtitle track';

  @override
  String get chooseSubtitleTrackHint =>
      'Pick the text subtitle track to extract. German tracks are listed first; image-based and forced subtitles are skipped.';

  @override
  String get subtitleTrackUnknownLanguage => 'Unknown language';

  @override
  String get subtitleTrackUntitled => 'Untitled';

  @override
  String customAiSavedSwitch(String label) {
    return 'Saved and switched to \"$label\"';
  }

  @override
  String customAiSwitched(String label) {
    return 'Switched to \"$label\"';
  }

  @override
  String get customAiTitle => 'Custom AI model';

  @override
  String get customAiAdd => 'Add profile';

  @override
  String get customAiIntro1 =>
      'Save multiple OpenAI-compatible endpoints (Base URL / API Key / model).';

  @override
  String get customAiIntro2 =>
      'Tap a profile in the list to switch — translation, analysis, sense grouping, lookup, evaluation and the AI tutor switch immediately.';

  @override
  String get customAiEmpty => 'No saved profiles yet';

  @override
  String get customAiEmptyHint =>
      'Add one and AI features will use your model directly.';

  @override
  String get customAiCurrent => 'Current';

  @override
  String get customAiEdit => 'Edit';

  @override
  String get customAiUrlRequired => 'Enter the Base URL first';

  @override
  String get customAiEmptyModels => 'The endpoint returned an empty model list';

  @override
  String customAiModelsFetched(int count) {
    return 'Fetched $count models — choose below';
  }

  @override
  String get customAiUrlModelRequired => 'Enter the Base URL and model';

  @override
  String customAiSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get customAiDeleteTitle => 'Delete this profile?';

  @override
  String customAiDeleteBody(String label) {
    return '\"$label\" will be removed from the list; if it is active, AI features switch to another profile or back to the default model.';
  }

  @override
  String get customAiCancel => 'Cancel';

  @override
  String get customAiDelete => 'Delete';

  @override
  String get customAiEditTitle => 'Edit AI profile';

  @override
  String get customAiNewTitle => 'New AI profile';

  @override
  String get customAiEditorIntro =>
      'Use your own OpenAI-compatible endpoint. Saving switches it active immediately; translation, analysis, sense grouping, lookup, evaluation and the AI tutor use this model.';

  @override
  String get customAiNameOptional => 'Name (optional)';

  @override
  String get customAiNameExample => 'e.g. DeepSeek official';

  @override
  String get customAiShow => 'Show';

  @override
  String get customAiHide => 'Hide';

  @override
  String get customAiModel => 'Model';

  @override
  String get customAiRefreshing => 'Refreshing…';

  @override
  String get customAiRefreshModels => 'Refresh model list';

  @override
  String get customAiPickFromList => 'Choose from list';

  @override
  String get customAiSelectModel => 'Select model';

  @override
  String get customAiSaving => 'Saving…';

  @override
  String get customAiSaveAndSwitch => 'Save & switch';

  @override
  String get customAiDefaultProfile => 'Built-in default model';

  @override
  String get customAiDefaultProfileHint =>
      'Use the built-in default model; no custom API key is sent';

  @override
  String get customAiSwitchedDefault =>
      'Switched back to the built-in default model';

  @override
  String get customAiTestConnection => 'Test connection';

  @override
  String get customAiTesting => 'Testing…';

  @override
  String customAiTestSuccess(int ms) {
    return 'Connected ($ms ms)';
  }

  @override
  String get customAiConfiguredModel => 'Configured model';

  @override
  String get customAiActualModel => 'Actual returned model';

  @override
  String get customAiActualModelUnknown =>
      'Endpoint did not return a model name';

  @override
  String get customAiActualModelDifferent => 'differs from configured';

  @override
  String customAiLastActualModel(String model) {
    return 'Last actual model: $model';
  }

  @override
  String get customAiNoActualModelYet => 'No actual model reported yet';

  @override
  String customAiConnectivityFailed(String message) {
    return 'Connection test failed: $message';
  }

  @override
  String get settingsDefaultModel => 'Default model';

  @override
  String dictAiArticleCases(String nom, String akk, String dat, String gen) {
    return 'Definite article by case: Nom. $nom · Akk. $akk · Dat. $dat · Gen. $gen';
  }

  @override
  String dictAiPluralCases(String nom, String akk, String dat, String gen) {
    return 'Plural definite article by case: Nom. $nom · Akk. $akk · Dat. $dat · Gen. $gen';
  }

  @override
  String get favoritesExportAnkiAudioOption => 'Include source audio (ZIP)';

  @override
  String get favoritesExportAnkiAudioOptionHint =>
      'Cuts clips from the source recording by sentence timing so cards can play the original audio';

  @override
  String get favoritesExportAnkiAudioHint =>
      'Import notes.txt; copy audio files from media/ into Anki\'s collection.media folder first.';

  @override
  String get dictationPracticeTitle => 'Dictation practice';

  @override
  String get dictationPracticePrompt =>
      'Listen and type the German sentence you hear.';

  @override
  String get dictationPracticePlay => 'Play sentence';

  @override
  String get dictationPracticeInputHint => 'Type the German sentence here';

  @override
  String get dictationPracticeCheck => 'Check';

  @override
  String get dictationPracticeRetry => 'Listen again';

  @override
  String dictationPracticeScore(int correct, int total, int percent) {
    return '$correct/$total correct · $percent%';
  }

  @override
  String dictationPracticeUmlautHint(String words) {
    return 'Umlauts: $words — write ä/ö/ü/ß (ae/oe/ue/ss is not correct)';
  }

  @override
  String get dictationPracticeWrongTitle => 'Words to fix';

  @override
  String get dictationPracticeAllCorrect => 'All correct!';

  @override
  String get dictationModeLabel => 'Spelling check';

  @override
  String get dictationModeLenient => 'Listening only';

  @override
  String get dictationModeStandard => 'Standard spelling';

  @override
  String get dictationModeExam => 'Exam (+ punctuation)';

  @override
  String get dictationPracticeBlank => 'Type something first';

  @override
  String dictationPracticeExtraHint(String words) {
    return 'Extra words: $words';
  }

  @override
  String get subtitleShowTranslation =>
      'Bilingual subtitles (German + native translation)';

  @override
  String get subtitleShowTranslationHint =>
      'Show native-language translations in all subtitle lists; uses AI translation quota';

  @override
  String get wrongWordsTitle => 'Wrong words';

  @override
  String get wrongWordsEmpty =>
      'No wrong words yet. Words you miss in dictation are collected here.';

  @override
  String get wrongWordsClear => 'Clear wrong words';

  @override
  String get wrongWordsClearConfirm => 'Clear all wrong words?';

  @override
  String get wrongWordsSourceDictation => 'Dictation';

  @override
  String get wrongWordsSettingsSubtitle =>
      'Words missed in dictation are collected automatically';

  @override
  String get cefrListeningTitle => 'CEFR listening test';

  @override
  String get cefrListeningIntro =>
      'Listen and choose the correct answer. 12 questions, about 3 minutes; result is for self-assessment only.';

  @override
  String get cefrListeningPlay => 'Play audio';

  @override
  String cefrListeningQuestion(int current, int total) {
    return 'Question $current/$total';
  }

  @override
  String get cefrListeningNext => 'Next';

  @override
  String get cefrListeningFinish => 'Show result';

  @override
  String cefrListeningResult(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String cefrListeningLevelLabel(String level) {
    return 'Estimated level: $level';
  }

  @override
  String get cefrListeningBelowA1 => 'Below A1';

  @override
  String get cefrListeningRetry => 'Retake';

  @override
  String get cefrListeningSettingsSubtitle =>
      '12 listening questions to estimate your CEFR level (self-assessment)';

  @override
  String get cefrListeningNoAnswer => 'Please choose an answer first';

  @override
  String get pronunciationDrillTitle => 'Pronunciation drills';

  @override
  String get pronunciationDrillIntro =>
      'Listen to minimal pairs and pick the word you hear; after answering, record yourself for a repeat score.';

  @override
  String get pronunciationDrillPlay => 'Play audio';

  @override
  String get pronunciationDrillNext => 'Next';

  @override
  String get pronunciationDrillFinish => 'Show result';

  @override
  String pronunciationDrillScore(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String get pronunciationDrillRetry => 'Practice again';

  @override
  String get pronunciationDrillSettingsSubtitle =>
      'Minimal pairs for vowels, umlauts, ich-Laut and final devoicing, with repeat scoring';

  @override
  String get speechRegionTitle => 'German regional variant';

  @override
  String get speechRegionSubtitle =>
      'Normalizes Austrian/Swiss words for scoring (e.g. Jänner/Januar, Velo/Fahrrad); German transcription adds a regional prompt while keeping base language de.';

  @override
  String get pronunciationDrillRecord => 'Record and repeat';

  @override
  String get pronunciationDrillRecordStop => 'Stop recording';

  @override
  String get pronunciationDrillProcessing => 'Scoring…';

  @override
  String pronunciationDrillRecordScore(int score, String text) {
    return 'Repeat score $score% · heard: $text';
  }

  @override
  String get pronunciationDrillRecordFailed =>
      'Recording evaluation failed, please retry';

  @override
  String deleteConfirmTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteLearningDataKeepFileHint =>
      'Learning records and saved sentences and vocabulary will also be deleted. This cannot be undone. The media file will be kept.';

  @override
  String get favoritesEditVocabulary => 'Edit';

  @override
  String get favoritesEditVocabularyLabel => 'Display text';

  @override
  String get favoritesEditVocabularyEmpty => 'Text cannot be empty';

  @override
  String favoritesEditVocabularyTooLong(int max) {
    return 'Up to $max characters';
  }

  @override
  String get senseGroupWordTimestampsMissing =>
      'The imported subtitles have no word-level timestamps, so chunks can\'t be played. Try cloud transcription.';

  @override
  String get discoverCategoryAll => 'All';

  @override
  String get removeCollection => 'Remove';

  @override
  String removeCollectionConfirmTitle(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String get deleteLearningDataHint =>
      'Learning records and saved sentences and vocabulary will also be deleted. This cannot be undone.';

  @override
  String get subtitleSplitAtCursor => 'Split at cursor';

  @override
  String get mediaNotDownloadedTapToDownload =>
      'Not downloaded yet. Tap here to download.';

  @override
  String get mediaFailedTapToRetry => 'Download failed. Tap here to retry.';

  @override
  String get favoriteSentenceTextPending =>
      'Open and download the material and its subtitles to show this sentence';

  @override
  String get deleteKeepFavorites => 'Delete, keep saved items';

  @override
  String get deleteKeepFavoritesHint =>
      'Learning progress and subtitles will be deleted. Saved sentences and vocabulary will be kept, but no longer linked to this audio.';

  @override
  String get favoritesExportAnkiExample => 'Example';

  @override
  String get favoritesExportAnkiSourceMaterial => 'Source';

  @override
  String get favoritesExportAnkiSourceSentence => 'Source sentence';

  @override
  String get favoritesExportAnkiSentenceTag => 'echoloop sentences';

  @override
  String get favoritesExportAnkiVocabularyTag => 'echoloop German vocabulary';

  @override
  String get germanVoiceSettingsTitle => 'German voices';

  @override
  String get germanVoiceSettingsIntro =>
      'Word and example-sentence audio is synthesized by the self-hosted Fish Audio gateway. A new voice takes effect immediately after switching.';

  @override
  String get germanVoiceDe1Name => 'Male · Clear reading (Vorlesen)';

  @override
  String get germanVoiceDe1Desc =>
      'Recommended: clear articulation, closest to textbook audio';

  @override
  String get germanVoiceDe2Name => 'Female · Bright broadcast (Christa)';

  @override
  String get germanVoiceDe2Desc =>
      'Young, bright female voice, natural and fluent';

  @override
  String get germanVoiceDe3Name => 'Male · Calm and professional (German)';

  @override
  String get germanVoiceDe3Desc => 'Mature baritone, documentary style';

  @override
  String get germanVoiceDe4Name => 'Female · Clear news reading (Ansagestimme)';

  @override
  String get germanVoiceDe4Desc => 'German radio news broadcast style';

  @override
  String get germanVoiceDe5Name => 'Neutral · Catrinja';

  @override
  String get germanVoiceDe5Desc => 'Modern German conversational voice';

  @override
  String get germanVoiceDe6Name => 'Female · C13';

  @override
  String get germanVoiceDe6Desc => 'Natural German female voice';

  @override
  String pronunciationDrillRecordSummary(int average, int count) {
    return 'Recorded repetition average: $average% ($count items)';
  }

  @override
  String get pronunciationDrillRetryWrong => 'Retry wrong items';

  @override
  String get pronunciationDrillAnswerFirst => 'Choose the word you hear first';

  @override
  String get wrongWordsReview => 'Review';

  @override
  String get wrongWordsReviewTitle => 'Review wrong words';

  @override
  String get wrongWordsReviewEmpty =>
      'No wrong words are due right now. Correct reviews come back after 1, 3, 7, 14 and 30 days.';

  @override
  String get wrongWordsReviewInputHint => 'Type the correct word';

  @override
  String get wrongWordsReviewCheck => 'Check';

  @override
  String get wrongWordsReviewNext => 'Next';

  @override
  String get wrongWordsReviewCorrect => 'Correct';

  @override
  String wrongWordsReviewWrong(String word) {
    return 'Incorrect — correct answer: $word';
  }

  @override
  String get wrongWordsReviewNoContext => 'Write the correct spelling';

  @override
  String wrongWordsReviewDone(int correct, int total) {
    return 'Review complete — $correct of $total correct';
  }

  @override
  String wrongWordsWrote(String text) {
    return 'You wrote: $text';
  }

  @override
  String get hideTranscript => 'Hide subtitles';

  @override
  String get savedOnly => 'Saved Only';

  @override
  String get intensiveListenScopeLabel => 'Listening Scope';

  @override
  String get exitWithoutResumePointMessage =>
      'This practice scope keeps no resume point. Next time starts from the beginning.';

  @override
  String get practiceModeTitle => 'Practice mode';

  @override
  String get practiceModeDragHint => 'Slide to choose · Release to apply';

  @override
  String get practiceModeBlindListening => 'Listen Only';

  @override
  String get practiceModeFullDictation => 'Full Dictation';

  @override
  String get practiceModeTypedCloze => 'Gap-fill Dictation';

  @override
  String get practiceModeWordBankCloze => 'Word Bank Dictation';

  @override
  String get practiceModeBlindListeningDesc =>
      'Listen without the text. Peek whenever you need to.';

  @override
  String get practiceModeFullDictationDesc =>
      'Type the whole sentence. Playback stays on the current sentence.';

  @override
  String get practiceModeTypedClozeDesc =>
      'Type the missing words. Playback stays on the current sentence.';

  @override
  String get practiceModeWordBankClozeDesc =>
      'Pick the missing words. Playback stays on the current sentence.';

  @override
  String get practiceModeWordBankClozeCaution =>
      'Word bank dictation can give you a false sense of comprehension. Try gap-fill or full dictation instead.';

  @override
  String get dictationBlankRatio => 'Blank ratio';

  @override
  String dictationBlankRatioHint(int count) {
    return 'Up to $count blanks per sentence';
  }

  @override
  String get dictationInputHint => 'Type what you hear';

  @override
  String dictationBlankLabel(int index) {
    return 'Blank $index';
  }

  @override
  String get dictationCheck => 'Check';

  @override
  String get dictationShowAnswer => 'Show answer';

  @override
  String get dictationRestart => 'Redo';

  @override
  String dictationScore(int correct, int total) {
    return '$correct/$total words correct';
  }

  @override
  String get dictationAllCorrect => 'All correct';

  @override
  String get dictationYourAnswer => 'Your answer';

  @override
  String get dictationCorrectAnswer => 'Correct answer';

  @override
  String get dictationNoWords => 'No words to write in this sentence';

  @override
  String get miniPlayerOpen => 'Mini Player';

  @override
  String get miniPlayerOpenFailed =>
      'Couldn’t switch to the mini player. Try again.';

  @override
  String get miniPlayerRestore => 'Restore Window';

  @override
  String get miniPlayerSettings => 'Mini player settings';

  @override
  String get miniPlayerShowControls => 'Show playback controls';

  @override
  String get miniPlayerCloseSettings => 'Close mini player settings';

  @override
  String get miniPlayerShowSubtitle => 'Subtitles';

  @override
  String get miniPlayerShowVideo => 'Video';

  @override
  String get miniPlayerOpacity => 'Opacity';

  @override
  String get miniPlayerSubtitleSize => 'Text size';

  @override
  String get miniPlayerAutoSize => 'Auto';

  @override
  String get miniPlayerLoopSettings => 'Loop settings';

  @override
  String get miniPlayerRewind => 'Back 10 seconds';

  @override
  String get miniPlayerFastForward => 'Forward 10 seconds';

  @override
  String get miniPlayerSubtitleColor => 'Color';

  @override
  String get miniPlayerStyle => 'Style';

  @override
  String get miniPlayerStyleLight => 'Light';

  @override
  String get miniPlayerStyleDark => 'Dark';

  @override
  String get miniPlayerStyleAuto => 'Auto';

  @override
  String get miniPlayerColorDefault => 'Default';

  @override
  String get miniPlayerColorYellow => 'Yellow';

  @override
  String get miniPlayerColorGreen => 'Green';

  @override
  String get miniPlayerColorBlue => 'Blue';

  @override
  String get miniPlayerColorOrange => 'Orange';

  @override
  String get miniPlayerColorPink => 'Pink';

  @override
  String get favoritesItemReview => 'Review';
}
