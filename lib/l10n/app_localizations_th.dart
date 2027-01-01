// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get about => 'เกี่ยวกับ';

  @override
  String get aboutCommunity => 'เข้าร่วมชุมชน';

  @override
  String get account => 'บัญชี';

  @override
  String get activityCalendar => 'ปฏิทินกิจกรรม';

  @override
  String get activityDayCheckedInSemantics => ', บรรลุเป้าหมายประจำวันแล้ว';

  @override
  String get activityLegendCheckedIn => 'ทำเป้าหมายรายวันสำเร็จ';

  @override
  String get add => 'เพิ่ม';

  @override
  String get addAudio => 'เพิ่มเสียง';

  @override
  String get addAudioFailed => 'เพิ่มเสียงไม่สำเร็จ';

  @override
  String get addAudioToCollection => 'เพิ่มเสียงหรือวิดีโอ';

  @override
  String get addBookmark => 'เพิ่มบุ๊กมาร์ก';

  @override
  String get addSubtitle => 'เพิ่มคำบรรยาย';

  @override
  String get addToMyCollections => 'เพิ่มไปยังคอลเลกชันของฉัน';

  @override
  String get added => 'เพิ่มแล้ว';

  @override
  String addedOn(String date) {
    return 'เพิ่มเมื่อ: $date';
  }

  @override
  String get aiAnalysis => 'วิเคราะห์';

  @override
  String get aiAnalysisFailed => 'วิเคราะห์ไม่สำเร็จ โปรดลองใหม่';

  @override
  String get aiGrammar => 'ไวยากรณ์';

  @override
  String get aiListening => 'เคล็ดลับการฟัง';

  @override
  String get aiLoadFailed => 'โหลดไม่สำเร็จ แตะเพื่อลองใหม่';

  @override
  String get aiNoAnalysis => 'ไม่มีผลวิเคราะห์จาก AI';

  @override
  String get aiQuotaExceededCta => 'อัปเกรดเป็น Premium';

  @override
  String get aiQuotaExceededDismiss => 'เข้าใจแล้ว';

  @override
  String get aiQuotaExceededGenericTitle => 'เครดิต AI ไม่เพียงพอ';

  @override
  String get aiQuotaExceededMessage => 'อัปเกรดเพื่อใช้ฟีเจอร์ AI นี้ต่อ';

  @override
  String get aiQuotaExceededSubscribe => 'อัปเกรดเลย';

  @override
  String aiQuotaExceededTitle(String feature) {
    return 'โควตา $feature ฟรีเดือนนี้ใช้หมดแล้ว';
  }

  @override
  String get aiQuotaFeatureAnalysis => 'การวิเคราะห์ประโยคด้วย AI';

  @override
  String get aiQuotaFeatureChat => 'ผู้ช่วย AI';

  @override
  String get aiQuotaFeatureDisabledMessage =>
      'ฟีเจอร์นี้ไม่พร้อมใช้งานชั่วคราว';

  @override
  String get aiQuotaFeatureDisabledTitle =>
      'ฟีเจอร์ AI นี้ถูกปิดใช้งานอยู่ในขณะนี้';

  @override
  String get aiQuotaFeatureListenRepeat => 'การรู้จำบนคลาวด์';

  @override
  String get aiQuotaFeatureRetellReview => 'การตรวจการเล่าเรื่องใหม่ด้วย AI';

  @override
  String get aiQuotaFeatureSenseGroup => 'การแบ่งกลุ่มประโยคด้วย AI';

  @override
  String get aiQuotaFeatureTranscription => 'การถอดข้อความคำบรรยายด้วย AI';

  @override
  String get aiQuotaFeatureTranslation => 'การแปลด้วย AI';

  @override
  String get aiQuotaFeatureWordAnalysis => 'การวิเคราะห์คำด้วย AI';

  @override
  String get aiQuotaPaidGenericTitle => 'การใช้งาน AI สูงในช่วงนี้';

  @override
  String get aiQuotaPaidMessage => 'โปรดลองใหม่ภายหลัง';

  @override
  String aiQuotaPaidResetMessage(String resetDate) {
    return 'เครดิต AI ของแพ็กเกจคุณจะรีเซ็ตในวันที่ $resetDate';
  }

  @override
  String aiQuotaPaidTitle(String feature) {
    return 'การใช้ $feature สูงในช่วงนี้';
  }

  @override
  String get aiQuotaUnsupportedGenericTitle =>
      'แพ็กเกจฟรีไม่รองรับฟีเจอร์ AI นี้';

  @override
  String get aiQuotaUnsupportedMessage =>
      'อัปเกรดเพื่อปลดล็อกฟีเจอร์นี้และฟีเจอร์ AI อื่นๆ';

  @override
  String aiQuotaUnsupportedTitle(String feature) {
    return 'แพ็กเกจฟรีไม่รองรับ $feature';
  }

  @override
  String get aiRetry => 'ลองใหม่';

  @override
  String get aiSignInRequired => 'ลงชื่อเข้าใช้เพื่อใช้พจนานุกรม AI';

  @override
  String get aiTranscription => 'ถอดเสียงบนคลาวด์';

  @override
  String get aiTranscriptionSubtitle =>
      'แม่นยำกว่า ต้องมีเครือข่าย + ลงชื่อเข้าใช้';

  @override
  String get aiTranslation => 'คำแปล';

  @override
  String get aiTranslationFailed => 'แปลไม่สำเร็จ โปรดลองใหม่';

  @override
  String get aiVocabulary => 'คำศัพท์สำคัญ';

  @override
  String get allDoneHint => 'เยี่ยมมาก! กลับมาทบทวนภายหลัง';

  @override
  String get allDoneTitle => 'เสร็จหมดแล้วสำหรับตอนนี้!';

  @override
  String get alreadyLatest => 'เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get alreadyTranscribedWithOption => 'ถอดเสียงด้วยตัวเลือกนี้แล้ว';

  @override
  String get annotationBtnAnalysis => 'วิเคราะห์';

  @override
  String get annotationBtnSenseGroup => 'กลุ่มความหมาย';

  @override
  String get annotationBtnSenseGroupFine => 'กลุ่มที่เล็กลง';

  @override
  String get annotationBtnSenseGroupMedium => 'กลุ่มที่ใหญ่ขึ้น';

  @override
  String get annotationBtnTranslation => 'คำแปล';

  @override
  String get appearance => 'รูปแบบ';

  @override
  String get asrBackendOffline => 'Echo Loop AI';

  @override
  String get asrBackendOfflineDescription =>
      'ใช้โมเดล AI ของแอป ใช้งานออฟไลน์ได้หลังจากดาวน์โหลด';

  @override
  String get asrBackendPlatform => 'Apple AI';

  @override
  String get asrBackendPlatformDescription =>
      'ใช้การรู้จำเสียงพูดของระบบที่มีมาให้ ไม่ต้องดาวน์โหลด';

  @override
  String get asrDeleteAllModelsConfirm =>
      'ลบโมเดลรู้จำเสียง Echo Loop ที่ดาวน์โหลดไว้ทั้งหมดหรือไม่ คุณสามารถดาวน์โหลดใหม่ได้ทุกเมื่อ';

  @override
  String get asrDownloadModel => 'ดาวน์โหลดโมเดล';

  @override
  String asrDownloadedModelsDesc(String size) {
    return 'ไม่ได้ใช้งาน · $size';
  }

  @override
  String get asrDownloadedModelsTitle => 'โมเดลรู้จำเสียงที่ดาวน์โหลดแล้ว';

  @override
  String get asrEngine => 'ระบบรู้จำเสียง';

  @override
  String get asrModelAccurateDescription =>
      'แม่นยำกว่า แต่มีขนาดใหญ่และช้ากว่า';

  @override
  String get asrModelBalancedDescription => 'สมดุลระหว่างความแม่นยำและความเร็ว';

  @override
  String asrModelDownloadEstimate(String size) {
    return 'ขนาดดาวน์โหลดโดยประมาณ: ~$size';
  }

  @override
  String asrModelDownloadFailedMessage(String size) {
    return 'ดาวน์โหลดไม่เสร็จสมบูรณ์ ขนาดดาวน์โหลดโดยประมาณ: ~$size';
  }

  @override
  String get asrModelDownloadFailedTitle =>
      'ดาวน์โหลดโมเดลการรู้จำเสียงพูดไม่สำเร็จ';

  @override
  String asrModelDownloadProgress(String progress) {
    return 'เสร็จแล้ว $progress';
  }

  @override
  String get asrModelDownloadRequiredTitle =>
      'จำเป็นต้องมีโมเดลการรู้จำเสียงพูด';

  @override
  String get asrModelDownloadSettingsHint =>
      'คุณสามารถเลือกโมเดลการรู้จำเสียงพูดอื่นได้ในการตั้งค่า';

  @override
  String asrModelDownloadingMessage(String size) {
    return 'ขนาดดาวน์โหลดโดยประมาณ: ~$size';
  }

  @override
  String get asrModelDownloadingTitle => 'กำลังดาวน์โหลดโมเดลการรู้จำเสียงพูด';

  @override
  String get asrModelFastDescription => 'เร็วที่สุด เหมาะกับอุปกรณ์สเปกต่ำ';

  @override
  String audioBelongsToCollections(String names) {
    return 'อยู่ใน: $names ด้วย';
  }

  @override
  String get audioClipboardNoValidLink => 'คลิปบอร์ดไม่มีลิงก์ที่ถูกต้อง';

  @override
  String get audioContentDamagedWarning => 'เสียงมีปัญหา';

  @override
  String get audioContentEmptyWarning => 'อาจว่างเปล่า';

  @override
  String get audioContentSilentWarning => 'อาจไม่มีเสียง';

  @override
  String audioCount(int count) {
    return '$count รายการ';
  }

  @override
  String get audioDetailDescription => 'คำอธิบาย';

  @override
  String get audioDetailDifficulty => 'ระดับความยาก';

  @override
  String get audioDetailNoDescription => 'ยังไม่มีคำอธิบาย';

  @override
  String get audioDetailTitle => 'รายละเอียดไฟล์';

  @override
  String get audioDownloadFailed => 'ดาวน์โหลดเสียงไม่สำเร็จ';

  @override
  String get audioDownloadInProgress => 'กำลังดาวน์โหลด';

  @override
  String get audioDownloaded => 'ดาวน์โหลดแล้ว';

  @override
  String get audioDownloading => 'กำลังดาวน์โหลด';

  @override
  String audioDuration(String duration) {
    return 'ระยะเวลา: $duration';
  }

  @override
  String get audioErrorFolderEmptyTitle => 'ไม่พบไฟล์เสียงในโฟลเดอร์';

  @override
  String get audioErrorGenericTitle => 'เพิ่มเสียงไม่สำเร็จ';

  @override
  String get audioErrorNoAudioTitle => 'ยังไม่ได้เลือกไฟล์เสียง';

  @override
  String get audioErrorUnsupportedTitle => 'รูปแบบเสียงไม่รองรับ';

  @override
  String get audioFileNotFound => 'ไม่พบไฟล์เสียง ไฟล์อาจถูกลบไปแล้ว';

  @override
  String get audioFolderNoAudioFiles =>
      'ไม่สามารถอ่านโฟลเดอร์นี้ หรือไม่มีไฟล์เสียงที่นำเข้าได้';

  @override
  String audioFolderTooManyFiles(int count, int limit) {
    return 'โฟลเดอร์นี้มีไฟล์เสียง $count ไฟล์ เกินขีดจำกัด $limit ไฟล์ต่อครั้ง กรุณาแบ่งนำเข้า';
  }

  @override
  String get audioImportCanceled => 'ยกเลิกการนำเข้าเสียงแล้ว';

  @override
  String get audioImportComplete => 'นำเข้าเสร็จสิ้น';

  @override
  String audioImportedCount(int count) {
    return 'นำเข้า $count รายการ';
  }

  @override
  String audioImportedWithSubtitleCount(int count) {
    return '$count รายการมีซับไตเติล';
  }

  @override
  String get audioMenuExport => 'ส่งออก';

  @override
  String get audioMenuMoreActions => 'การดำเนินการเพิ่มเติม';

  @override
  String get audioName => 'ชื่อเสียง';

  @override
  String get audioNoAudioSelected =>
      'คำบรรยายจะถูกนำเข้าพร้อมกับไฟล์เสียง โปรดเลือกไฟล์เสียงด้วย — MP3, WAV, M4A, AAC, FLAC';

  @override
  String get audioNotDownloaded => 'ยังไม่ได้ดาวน์โหลด';

  @override
  String get audioNotInOtherCollections =>
      'ไม่ได้อยู่ในคอลเลกชันอื่น — ลบได้อย่างปลอดภัย';

  @override
  String get audioQueued => 'อยู่ในคิว';

  @override
  String get audioReviewReminderDescription =>
      'รับการแจ้งเตือนเมื่อถึงเวลาทบทวน ช่วยให้คุณไม่หลุดกำหนด';

  @override
  String get audioReviewReminderSection => 'การแจ้งเตือนทบทวนเสียง';

  @override
  String get audioReviewReminderToggle => 'แจ้งเตือนเสียงที่ถึงกำหนด';

  @override
  String get audioTab => 'เสียง';

  @override
  String audioUnsupportedFormat(String ext) {
    return 'รูปแบบเสียงไม่รองรับ: $ext รองรับเฉพาะ MP3, WAV, M4A, AAC, FLAC';
  }

  @override
  String get audioUrlDuplicate => 'มีไฟล์เสียงชื่อนี้อยู่แล้ว';

  @override
  String get audioUrlHint => 'https://example.com/audio.mp3';

  @override
  String get audioUrlInvalid => 'ป้อนลิงก์เสียงที่ถูกต้อง';

  @override
  String get audioUrlLabel => 'ลิงก์เสียง';

  @override
  String get audioUrlNotDirectAudio => 'ลิงก์นี้ไม่ใช่ไฟล์เสียงโดยตรง';

  @override
  String get audioUrlUnsupported => 'ลิงก์นี้ไม่ใช่รูปแบบไฟล์เสียงที่รองรับ';

  @override
  String get authAppleAccount => 'บัญชี Apple';

  @override
  String authCheckEmailMessage(String email) {
    return 'เราได้ส่งรหัส 6 หลักไปที่ $email';
  }

  @override
  String get authCheckEmailTitle => 'ตรวจสอบอีเมลของคุณ';

  @override
  String get authContinueWithApple => 'ดำเนินการต่อด้วย Apple';

  @override
  String get authContinueWithEmail => 'ดำเนินการต่อด้วยรหัสอีเมล';

  @override
  String get authContinueWithGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get authEmailInvalid => 'กรอกอีเมลที่ถูกต้อง';

  @override
  String get authEmailLabel => 'อีเมล';

  @override
  String get authEmailOtpAutoCreateHint =>
      'การใช้งานครั้งแรกจะสร้างบัญชีของคุณโดยอัตโนมัติ';

  @override
  String get authEmailOtpDescription =>
      'กรอกอีเมลของคุณ แล้วเราจะส่งรหัสใช้ครั้งเดียวให้';

  @override
  String get authEmailRequired => 'กรอกอีเมลของคุณ';

  @override
  String get authEmailUnavailable => 'ไม่สามารถใช้อีเมลได้';

  @override
  String get authGoogleAccount => 'บัญชี Google';

  @override
  String get authGoogleServicesOutdated =>
      'บริการ Google ล้าสมัย โปรดอัปเดตแล้วลองอีกครั้ง';

  @override
  String get authGoogleUnavailable =>
      'ลงชื่อเข้าใช้ด้วย Google ไม่พร้อมใช้งานบนอุปกรณ์นี้ โปรดใช้รหัสอีเมลแทน';

  @override
  String get authOtpHelpText => 'หากไม่พบอีเมล โปรดตรวจสอบในสแปม';

  @override
  String get authOtpIncorrectOrExpired => 'รหัสยืนยันไม่ถูกต้องหรือหมดอายุ';

  @override
  String get authOtpInvalid => 'กรอกรหัส 6 หลักที่ถูกต้อง';

  @override
  String get authOtpLabel => 'รหัส 6 หลัก';

  @override
  String get authOtpRequired => 'กรอกรหัส 6 หลัก';

  @override
  String get authOtpResent => 'ส่งรหัสใหม่แล้ว';

  @override
  String get authPasswordLabel => 'รหัสผ่าน';

  @override
  String get authPasswordRequired => 'กรอกรหัสผ่านของคุณ';

  @override
  String get authPasswordTooShort => 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';

  @override
  String get authPrivacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get authResendOtpButton => 'ส่งรหัสอีกครั้ง';

  @override
  String authResendOtpCountdown(int seconds) {
    return 'อีก $seconds วินาทีจึงส่งใหม่ได้';
  }

  @override
  String get authSendOtpButton => 'ส่งรหัส';

  @override
  String get authSendingOtp => 'กำลังส่งรหัส';

  @override
  String get authSignInButton => 'เข้าสู่ระบบ';

  @override
  String get authSignInTitle => 'ลงชื่อเข้าใช้ Echo Loop';

  @override
  String get authSignOut => 'ออกจากระบบ';

  @override
  String get authSignedInStatus => 'เข้าสู่ระบบแล้ว';

  @override
  String get authSignedInWithApple => 'เข้าสู่ระบบด้วย Apple';

  @override
  String get authSignedInWithGoogle => 'เข้าสู่ระบบด้วย Google';

  @override
  String get authSignedOutStatus => 'ออกจากระบบแล้ว';

  @override
  String get authSigningIn => 'กำลังเข้าสู่ระบบ';

  @override
  String get authTermsAgreementPrefix => 'ฉันได้อ่านและยอมรับ';

  @override
  String get authTermsContinuationPrefix => 'การดำเนินการต่อถือว่าคุณยอมรับ';

  @override
  String get authTermsJoiner => ' และ ';

  @override
  String get authTermsOfService => 'ข้อกำหนดการให้บริการ';

  @override
  String get authUnavailable => 'ยังไม่ได้ตั้งค่าการยืนยันตัวตน';

  @override
  String get authUnknownError => 'เกิดข้อผิดพลาด โปรดลองอีกครั้ง';

  @override
  String get authVerifyOtpButton => 'ดำเนินการต่อ';

  @override
  String get authVerifyingOtp => 'กำลังตรวจสอบ';

  @override
  String get autoCompletedNoDifficultReview => 'บันทึก 0 ประโยค, ข้ามแล้ว';

  @override
  String get autoMergeShortSentences => 'รวมประโยคสั้น';

  @override
  String get autoMergeShortSentencesHint => 'ตั้งเป้า 3-7 วินาที';

  @override
  String get autoPlayRetellRecordingSubtitle =>
      'หลังการเล่าเรื่องแต่ละครั้ง เล่นไฟล์บันทึกของคุณอัตโนมัติเพื่อตรวจการออกเสียง';

  @override
  String get autoPlayRetellRecordingToggle =>
      'เล่นไฟล์บันทึกการเล่าเรื่องอัตโนมัติ';

  @override
  String get autoSaveOnUnclearSubtitle =>
      'เมื่อเปิด การแตะ \"ไม่ชัดเจน\" ในการฟังแบบเข้มข้นจะบันทึกประโยค';

  @override
  String get autoSaveOnUnclearToggle =>
      'บันทึกอัตโนมัติเมื่อทำเครื่องหมายว่าไม่ชัดเจน';

  @override
  String get autoShowAiAnalysisToggle => 'การวิเคราะห์ AI';

  @override
  String get autoShowAiExplanationSubtitle =>
      'แสดงความช่วยเหลือ AI ที่เลือกไว้อัตโนมัติเมื่อเข้าสู่คำอธิบายประโยค';

  @override
  String get autoShowAiExplanationToggle => 'แสดงคำอธิบาย AI อัตโนมัติ';

  @override
  String get autoShowAiSenseGroupsToggle => 'กลุ่มความหมาย AI';

  @override
  String get autoShowAiTranslationToggle => 'คำแปล AI';

  @override
  String get autoShowDailyShareSubtitle =>
      'แสดงการ์ดของคุณอัตโนมัติเมื่อกลับสู่หน้าเรียนหลังถึงเป้าหมายรายวัน';

  @override
  String get autoShowDailyShareToggle => 'แสดงโมเมนต์วันนี้โดยอัตโนมัติ';

  @override
  String get autoSkipRetellSubtitle =>
      'ข้ามงานเล่าเรื่องในแผนการเรียนโดยอัตโนมัติ';

  @override
  String get autoSkipRetellToggle => 'ข้ามการฝึกเล่าเรื่องอัตโนมัติ';

  @override
  String availableInDays(int count) {
    return 'อีก $count วัน';
  }

  @override
  String availableInHours(int count) {
    return 'อีก $count ชม.';
  }

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get backgroundDownloadCompleteTitle => 'ดาวน์โหลดเสร็จแล้ว';

  @override
  String get backgroundDownloadFailedTitle => 'ดาวน์โหลดไม่สำเร็จ';

  @override
  String get backgroundDownloadRunningTitle => 'กำลังดาวน์โหลด';

  @override
  String get backupAndRestore => 'สำรองและกู้คืนข้อมูล';

  @override
  String get backupData => 'สำรองข้อมูล';

  @override
  String backupFailed(String error) {
    return 'การสำรองข้อมูลล้มเหลว: $error';
  }

  @override
  String get backupFileCount => 'ไฟล์มีเดีย';

  @override
  String get backupFileName => 'ชื่อไฟล์';

  @override
  String get backupReadyTitle => 'ไฟล์สำรองข้อมูลพร้อมแล้ว';

  @override
  String get backupSize => 'ขนาดรวม';

  @override
  String get backupTime => 'เวลาสำรองข้อมูล';

  @override
  String get backupVersion => 'เวอร์ชันแอป';

  @override
  String baiduDisconnectActiveMessage(int count) {
    return '$count ไฟล์กำลังดาวน์โหลดหรืออยู่ในคิว การตัดการเชื่อมต่อจะยกเลิกไฟล์เหล่านี้';
  }

  @override
  String get baiduDisconnectActiveTitle => 'กำลังนำเข้าอยู่';

  @override
  String get baiduImportDuplicate => 'มีอยู่แล้ว';

  @override
  String baiduImportedToCollections(String names) {
    return 'นำเข้าสู่: $names';
  }

  @override
  String get baiduImportedToLibrary => 'นำเข้าสู่คลังแล้ว';

  @override
  String get baiduNetdisk => 'Baidu Netdisk';

  @override
  String get baiduNetdiskAccountTitle => 'บัญชี Baidu Netdisk';

  @override
  String get baiduNetdiskAccountTooltip => 'บัญชี Baidu Netdisk';

  @override
  String get baiduNetdiskAllFiles => 'ไฟล์ทั้งหมด';

  @override
  String get baiduNetdiskClearSelectionAction => 'ล้าง';

  @override
  String get baiduNetdiskConnectAction => 'เชื่อมต่อ Baidu Netdisk';

  @override
  String get baiduNetdiskConnectDescription =>
      'อนุญาตให้ Echo Loop เรียกดู Baidu Netdisk ของคุณและนำเข้าไฟล์สื่อที่เลือก';

  @override
  String get baiduNetdiskConnectTitle => 'เชื่อมต่อ Baidu Netdisk';

  @override
  String get baiduNetdiskDisconnect => 'ยกเลิกการเชื่อมต่อ Baidu Netdisk';

  @override
  String get baiduNetdiskImportFailed => 'นำเข้าจาก Baidu Netdisk ไม่สำเร็จ';

  @override
  String get baiduNetdiskLoadingFiles => 'กำลังโหลดไฟล์จาก Baidu Netdisk...';

  @override
  String get baiduNetdiskMembership => 'สมาชิก';

  @override
  String get baiduNetdiskNetdiskName => 'ชื่อเล่น Baidu Netdisk';

  @override
  String get baiduNetdiskSelectAllAction => 'เลือก';

  @override
  String get baiduNetdiskUnavailable => 'ไม่ได้ระบุ';

  @override
  String get baiduNetdiskUsername => 'ชื่อผู้ใช้ Baidu';

  @override
  String get baiduNetdiskWaitingAuthorization => 'กำลังรอการอนุญาตจาก Baidu...';

  @override
  String get baiduSubtitleUnmatched => 'ไม่พบไฟล์เสียงที่ตรงกัน';

  @override
  String get blindListenAppBarTitle => 'ฟังโดยไม่มีคำบรรยาย';

  @override
  String blindListenBriefingReviewSubtitle(int round) {
    return 'ทบทวน $round - ฟังโดยไม่มีคำบรรยาย';
  }

  @override
  String get blindListenBriefingSubtitle => 'รอบแรก - ฟังโดยไม่มีคำบรรยาย';

  @override
  String get blindListenBriefingTip =>
      'ท้าทายตัวเอง: ฟังโดยไม่มีคำบรรยายและจับใจความ';

  @override
  String get blindListenBriefingTitle => 'ฟังโดยไม่มีคำบรรยาย';

  @override
  String get blindListenComplete => 'ฟังโดยไม่มีคำบรรยายเสร็จแล้ว';

  @override
  String get blindListenControlModeAutoDesc =>
      'เล่นซ้ำอัตโนมัติ หยุดอัตโนมัติ ไปต่ออัตโนมัติ';

  @override
  String get blindListenControlModeManualDesc =>
      'แตะเพื่อเล่นซ้ำ แตะเพื่อไปต่อ';

  @override
  String get blindListenDisplayHideAll => 'ซ่อนคำบรรยาย';

  @override
  String get blindListenListeningHint => 'ฟังให้ดี...';

  @override
  String get blindListenNoParagraph => 'ไม่ได้แบ่งช่วง';

  @override
  String blindListenParagraphCount(int count) {
    return '$count ช่วง';
  }

  @override
  String blindListenPassInfo(int count) {
    return 'ฟังแล้ว $count ครั้ง';
  }

  @override
  String get blindListenPauseBetween => 'หยุดพักระหว่างช่วง';

  @override
  String get blindListenPreListenHint => 'ฟังก่อน แล้วจึงนึกทบทวน';

  @override
  String get blindListenRecallHint => 'นึกทบทวนสิ่งที่เพิ่งฟัง';

  @override
  String get blindListenSettingsTitle => 'ตั้งค่าการฟัง';

  @override
  String get blindListenTargetDuration => 'ความยาวช่วง';

  @override
  String get bookmarkReviewAudioSkipped => 'ไม่มีเสียง ข้ามประโยคนี้';

  @override
  String get bookmarkReviewComplete => 'ทบทวนเสร็จแล้ว';

  @override
  String get bookmarkReviewCompleted => 'เสร็จหมดแล้ว!';

  @override
  String bookmarkReviewDueCount(int count) {
    return '$count รายการถึงกำหนดทบทวน';
  }

  @override
  String bookmarkReviewFromAudio(String name) {
    return 'จาก: $name';
  }

  @override
  String get bookmarkReviewListenPrompt => 'แตะเพื่อเล่นซ้ำตั้งแต่ต้น';

  @override
  String get bookmarkReviewLoadingAudio => 'กำลังโหลดเสียง…';

  @override
  String get bookmarkReviewNothingToReview => 'เสร็จหมดแล้ว!';

  @override
  String get bookmarkReviewOrder => 'ลำดับการทบทวน';

  @override
  String get bookmarkReviewOrderDueAt => 'ถึงกำหนดเร็วสุดก่อน';

  @override
  String get bookmarkReviewOrderRandom => 'สุ่ม';

  @override
  String get bookmarkReviewOrderSmart => 'อัตโนมัติ';

  @override
  String get bookmarkReviewPlayOriginal => 'ฟังอีกครั้ง';

  @override
  String get bookmarkReviewPlaying => 'กำลังเล่น';

  @override
  String get bookmarkReviewRatingAgain => 'จำไม่ได้';

  @override
  String get bookmarkReviewRatingEasy => 'ง่าย';

  @override
  String get bookmarkReviewRatingGood => 'จำได้';

  @override
  String get bookmarkReviewReadyTitle => 'พลิกเมื่อพร้อม';

  @override
  String get bookmarkReviewSettingsTitle => 'การตั้งค่าการทบทวน';

  @override
  String get bookmarkReviewShowNextReviewTime => 'แสดงเวลาทบทวนครั้งถัดไป';

  @override
  String get bookmarkReviewShowVideo => 'แสดงวิดีโอ';

  @override
  String get bookmarkReviewStart => 'เริ่มทบทวน';

  @override
  String get bookmarkReviewTapReplay => 'ฟังและระลึก';

  @override
  String get bookmarkReviewTapRetry => 'แตะเพื่อลองใหม่';

  @override
  String get bookmarkReviewTitle => 'ทบทวนประโยคที่บันทึกไว้';

  @override
  String get bookmarkReviewUnsave => 'เลิกบันทึก';

  @override
  String get bookmarkReviewUnsaveFailed =>
      'ไม่สามารถเลิกบันทึกประโยคนี้ได้ โปรดลองอีกครั้ง';

  @override
  String get bookmarked => 'บันทึกแล้ว';

  @override
  String get bookmarksEmptyReturned =>
      'ไม่มีประโยคที่บันทึกไว้เหลืออยู่ สลับเป็นโหมดเล่นทั้งหมดแล้ว';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get cancelDownload => 'ยกเลิกการดาวน์โหลด';

  @override
  String get cancelImport => 'ยกเลิกการนำเข้า';

  @override
  String get cancelingImport => 'กำลังยกเลิกการนำเข้า…';

  @override
  String get chartLegendListening => 'การฟัง';

  @override
  String get chartLegendOther => 'อื่น ๆ';

  @override
  String get chartLegendOtherHint => 'การคิด การหยุดพัก ฯลฯ';

  @override
  String get chartLegendSpeaking => 'การพูด';

  @override
  String get chatClear => 'ล้างแชท';

  @override
  String chatContextLabel(String summary) {
    return 'กำลังสนทนา: $summary';
  }

  @override
  String get chatCopied => 'คัดลอกแล้ว';

  @override
  String get chatCopy => 'คัดลอก';

  @override
  String get chatEdit => 'แก้ไข';

  @override
  String get chatEditTitle => 'แก้ไขข้อความ';

  @override
  String get chatEmptyGreeting => 'ถามอะไรก็ได้เกี่ยวกับประโยคนี้';

  @override
  String get chatErrorGenerate => 'การสร้างล้มเหลว แตะเพื่อลองใหม่';

  @override
  String get chatErrorNetwork => 'เครือข่ายไม่พร้อมใช้งาน แตะเพื่อลองใหม่';

  @override
  String get chatFollowUp => 'ถาม AI';

  @override
  String get chatFollowUpExample => 'ตัวอย่าง';

  @override
  String get chatFollowUpExplain => 'อธิบาย';

  @override
  String get chatFollowUpInstruction =>
      'ตอบคำถามโดยยึดตามข้อความที่อ้างอิงด้านล่างอย่างเคร่งครัด';

  @override
  String get chatFollowUpTranslate => 'แปล';

  @override
  String get chatInputPlaceholder => 'ถามอะไรก็ได้…';

  @override
  String get chatNewChat => 'แชทใหม่';

  @override
  String get chatOpenTooltip => 'ถาม AI';

  @override
  String get chatQuoteRemove => 'ลบข้อความอ้างอิง';

  @override
  String get chatRegenerate => 'สร้างใหม่';

  @override
  String get chatScrollToBottom => 'เลื่อนไปด้านล่าง';

  @override
  String get chatSend => 'ส่ง';

  @override
  String get chatSentenceTitle => 'ติวเตอร์ AI';

  @override
  String get chatSignInMessage => 'ลงชื่อเข้าใช้เพื่อใช้ผู้ช่วย AI';

  @override
  String get chatSignInTitle => 'ต้องลงชื่อเข้าใช้';

  @override
  String get chatStop => 'หยุด';

  @override
  String get chatThinking => 'กำลังคิด…';

  @override
  String get chatUpgrade => 'อัปเกรด';

  @override
  String get checkForUpdate => 'ตรวจสอบอัปเดต';

  @override
  String get checkUpdateFailed => 'ตรวจสอบไม่สำเร็จ โปรดตรวจสอบเครือข่าย';

  @override
  String get chinaRoutingIndicatorTooltip => 'ใช้เส้นทางบริการภูมิภาคจีน';

  @override
  String get clearCache => 'ล้างแคช';

  @override
  String get clearCacheConfirm =>
      'การล้างแคชชั่วคราวจะช่วยเพิ่มพื้นที่ว่าง บันทึกการเรียนรู้และรายการโปรดของคุณจะไม่ได้รับผลกระทบ และข้อมูลจะถูกสร้างใหม่เมื่อจำเป็น ดำเนินการต่อหรือไม่?';

  @override
  String get clearCacheEmpty => 'แคชว่างอยู่แล้ว';

  @override
  String get clearCacheSuccess => 'ล้างแคชแล้ว';

  @override
  String clearCacheSuccessWithSize(String size) {
    return 'ล้างแคชแล้ว คืนพื้นที่ $size';
  }

  @override
  String get collapseSidebar => 'ย่อแถบด้านข้าง';

  @override
  String get collection => 'คอลเลกชัน';

  @override
  String get collectionCoverAdd => 'เพิ่มภาพปก';

  @override
  String get collectionCoverChange => 'เปลี่ยนรูปภาพ';

  @override
  String get collectionCoverCropTitle => 'ครอปภาพปก';

  @override
  String get collectionCoverRemove => 'ลบภาพปก';

  @override
  String get collectionName => 'ชื่อคอลเลกชัน';

  @override
  String get collectionNameEmpty => 'ชื่อคอลเลกชันต้องไม่ว่าง';

  @override
  String get collectionNameExists => 'มีคอลเลกชันชื่อนี้อยู่แล้ว';

  @override
  String get collectionNotFound => 'ไม่พบคอลเลกชัน';

  @override
  String get collectionSaveFailed => 'บันทึกไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get collectionSearchClearTooltip => 'ล้าง';

  @override
  String get collectionSearchEmpty => 'ไม่พบเนื้อหาที่ตรงกัน';

  @override
  String get collectionSearchHint => 'ค้นหาในคอลเลกชันนี้';

  @override
  String get collectionSearchTooltip => 'ค้นหา';

  @override
  String get collections => 'คอลเลกชัน';

  @override
  String get collectionsTab => 'คอลเลกชัน';

  @override
  String get communityBadge => 'แชร์แล้ว';

  @override
  String get communityCollectionAdded => 'เพิ่มแล้ว';

  @override
  String communityCollectionAuthor(String nickname) {
    return 'โดย $nickname';
  }

  @override
  String get communityCollectionDeprecated =>
      'คอลเลกชันนี้ถูกลบแล้ว คุณยังสามารถใช้สำเนาในเครื่องได้';

  @override
  String get communityCollectionEmpty => 'คอลเลกชันนี้ยังไม่มีเสียง';

  @override
  String get communityCollectionRefreshFailed =>
      'ซิงก์ไม่สำเร็จ ดึงลงเพื่อลองอีกครั้ง';

  @override
  String get communityCollectionShowLess => 'ย่อ';

  @override
  String get communityCollectionShowMore => 'เพิ่มเติม';

  @override
  String get communityCollectionSignInRequiredMessage =>
      'เข้าสู่ระบบเพื่อเพิ่มคอลเลกชันที่แชร์ไปยังคอลเลกชันของฉัน และซิงก์ไฟล์ใหม่';

  @override
  String get communityCollectionSignInRequiredTitle =>
      'เข้าสู่ระบบเพื่อเพิ่มคอลเลกชัน';

  @override
  String get communityCollectionUnknownAuthor => 'ไม่ทราบผู้เขียน';

  @override
  String get communityCollectionUnknownUploader => 'ไม่ทราบผู้อัปโหลด';

  @override
  String communityCollectionUploader(String nickname) {
    return 'อัปโหลดโดย $nickname';
  }

  @override
  String get communityDeprecatedBadge => 'นำออกแล้ว';

  @override
  String get communityFileUnavailable =>
      'ไฟล์นี้ถูกลบออกจากคอลเลกชันที่แชร์แล้ว';

  @override
  String communityFilesRemoved(int count) {
    return '$count ไฟล์ถูกลบออกจากคอลเลกชันที่แชร์';
  }

  @override
  String get communitySubtitleUpdateFailed =>
      'อัปเดตคำบรรยายไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get communitySubtitleUpdated => 'อัปเดตคำบรรยายแล้ว';

  @override
  String get completeFirstStudy => 'รอบแรกเสร็จสิ้น';

  @override
  String get completeReview => 'ทบทวนเสร็จสิ้น';

  @override
  String completedSection(int count) {
    return 'เนื้อหาที่เสร็จแล้ว ($count)';
  }

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get confirmExit => 'ออก';

  @override
  String get continueButton => 'ดำเนินการต่อ';

  @override
  String get continueLearning => 'ฝึกต่อ';

  @override
  String get copied => 'คัดลอกไปยังคลิปบอร์ดแล้ว';

  @override
  String get copy => 'คัดลอก';

  @override
  String get copyDownloadLink => 'คัดลอกลิงก์ดาวน์โหลด';

  @override
  String get createCollection => 'สร้างคอลเลกชัน';

  @override
  String get createTag => 'สร้างแท็ก';

  @override
  String get dailyGoalAchievedTitle => 'บรรลุเป้าหมายรายวันแล้ว!';

  @override
  String dailyGoalCompletedToast(int minutes) {
    return 'เป้าหมายการเรียน $minutes นาทีวันนี้สำเร็จแล้ว!';
  }

  @override
  String dailyGoalMinutesValue(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get dailyGoalSetting => 'เป้าหมายการเรียนประจำวัน';

  @override
  String get dailyGoalSettingSubtitle =>
      'ระยะเวลาที่คุณวางแผนจะเรียนในแต่ละวัน';

  @override
  String dailyGoalStudiedLabel(int minutes) {
    return 'เรียนแล้ว $minutes นาที';
  }

  @override
  String dailyGoalTargetLabel(int minutes) {
    return 'เป้าหมาย $minutes นาที';
  }

  @override
  String get dailyGoalTodayCheckedIn => 'เช็กอินวันนี้แล้ว';

  @override
  String get dailyGoalTodayTitle => 'เป้าหมายของวันนี้';

  @override
  String get delete => 'ลบ';

  @override
  String get deleteAudio => 'ลบเสียง';

  @override
  String deleteAudioConfirm(String name) {
    return 'ลบ \"$name\" อย่างถาวร?';
  }

  @override
  String deleteAudioConfirmKeepFile(String name) {
    return 'แน่ใจหรือไม่ว่าต้องการลบ \"$name\"? ไฟล์เสียงนี้ถูกใช้ร่วมกับรายการอื่นและจะถูกเก็บไว้';
  }

  @override
  String get deleteCollection => 'ลบคอลเลกชัน';

  @override
  String deleteCollectionConfirm(String name) {
    return 'แน่ใจหรือไม่ว่าต้องการลบ \"$name\"?';
  }

  @override
  String get deleteCollectionDeleteAudioHint =>
      'สื่อการเรียนรู้ในคอลเลกชันนี้และบันทึกการเรียนรู้จะถูกลบไปด้วย สื่อที่อยู่ในคอลเลกชันอื่นจะไม่ได้รับผลกระทบ';

  @override
  String deleteModel(String size) {
    return 'ลบโมเดล ($size)';
  }

  @override
  String get deleteModelAction => 'ลบโมเดล';

  @override
  String deleteModelConfirmMessage(String size) {
    return 'การดำเนินการนี้จะเพิ่มพื้นที่ว่างในการจัดเก็บ $size';
  }

  @override
  String get deleteModelConfirmTitle => 'ลบโมเดล?';

  @override
  String get deleteSentence => 'ลบประโยค';

  @override
  String get deleteSubtitle => 'ลบคำบรรยาย';

  @override
  String get deleteSubtitleConfirm => 'คุณแน่ใจหรือไม่ว่าต้องการลบคำบรรยาย?';

  @override
  String get deleteSubtitleWarning =>
      'การลบคำบรรยายจะลบเฉพาะข้อความคำบรรยาย ประโยคที่บันทึกไว้และความคืบหน้าการเรียนจะยังคงอยู่ และสามารถกู้คืนคำบรรยายได้จากประวัติ';

  @override
  String get deleteTag => 'ลบแท็ก';

  @override
  String deleteTagConfirm(String name) {
    return 'คุณแน่ใจหรือไม่ว่าต้องการลบ \"$name\"? แท็กนี้จะถูกนำออกจากไฟล์เสียงทั้งหมด';
  }

  @override
  String get deleteWord => 'ลบคำ';

  @override
  String get demoMode => 'โหมดสาธิต';

  @override
  String get deselectAll => 'ยกเลิกเลือกทั้งหมด';

  @override
  String get developer => 'นักพัฒนา';

  @override
  String get developerOptionsDisable => 'ปิดใช้งานตัวเลือกนักพัฒนา';

  @override
  String get developerOptionsEnabled => 'เปิดใช้งานตัวเลือกนักพัฒนาแล้ว';

  @override
  String get dictAiAntonyms => 'คำตรงข้าม';

  @override
  String get dictAiEtymology => 'รากศัพท์';

  @override
  String get dictAiExpressions => 'คำที่ใช้ร่วมกัน';

  @override
  String get dictAiForms => 'รูปคำ';

  @override
  String get dictAiMultiBackground => 'ความรู้เบื้องหลัง';

  @override
  String get dictAiMultiKeyPoints => 'บันทึกการเรียน';

  @override
  String get dictAiMultiMeanings => 'ความหมายและตัวอย่าง';

  @override
  String get dictAiMultiNaturalness => 'การแก้ไข';

  @override
  String get dictAiMultiPronunciationTips => 'การออกเสียง';

  @override
  String get dictAiMultiSimilarExpressions => 'สำนวนที่คล้ายกัน';

  @override
  String get dictAiSynonyms => 'คำพ้องความหมาย';

  @override
  String get dictAiTips => 'เคล็ดลับการเรียนรู้';

  @override
  String get dictAiWordFamily => 'ตระกูลคำ';

  @override
  String get dictCambridgeOpenInBrowser => 'เปิดในเบราว์เซอร์';

  @override
  String get dictDefaultBadge => 'ค่าเริ่มต้น';

  @override
  String get dictPhraseTooLong => 'วลียาวเกินไป เลือกได้สูงสุด 8 คำ';

  @override
  String get dictSourceAi => 'พจนานุกรม AI';

  @override
  String get dictSourceAlwaysOn => 'เปิดเสมอ';

  @override
  String dictSourceCannotDisable(String name) {
    return '$name เป็นแหล่งพื้นฐานและไม่สามารถปิดใช้งานได้';
  }

  @override
  String get dictSourceLocal => 'พจนานุกรมพื้นฐาน';

  @override
  String dictSwitcherSemantics(String name) {
    return 'สลับพจนานุกรม ขณะนี้คือ $name';
  }

  @override
  String get dictionaryAdFilterTitle => 'บล็อกโฆษณาในพจนานุกรมเว็บ';

  @override
  String get dictionaryAutoShowAiOnLookup => 'แสดงการค้นคำด้วย AI อัตโนมัติ';

  @override
  String get dictionaryAutoSpeakOnLookup => 'เล่นการออกเสียงอัตโนมัติ';

  @override
  String dictionaryBaseFormHint(String lemma) {
    return 'กำลังแสดงผลสำหรับรูปพื้นฐาน “$lemma”';
  }

  @override
  String get dictionaryAiHint =>
      'คำอธิบายอาจสร้างโดย AI แนะนำตรวจสอบคำหายากกับแหล่งอื่น';

  @override
  String get dictionaryDefault => 'พจนานุกรมเริ่มต้น';

  @override
  String get dictionaryDefaultDescription =>
      'พจนานุกรมที่แสดงโดยค่าเริ่มต้นเมื่อค้นหาคำ';

  @override
  String get dictionaryLookupFailed =>
      'ค้นหาไม่สำเร็จ ตรวจสอบเครือข่ายแล้วลองอีกครั้ง';

  @override
  String get dictionarySettings => 'การตั้งค่าพจนานุกรม';

  @override
  String get dictionarySources => 'แหล่งพจนานุกรม';

  @override
  String get dictionarySourcesDescription =>
      'พจนานุกรมที่ปิดใช้งานจะไม่ปรากฏในตัวสลับการค้นหา';

  @override
  String get difficultPracticeBlindListenRepeat =>
      'จำนวนครั้งที่ฟังโดยไม่มีคำบรรยาย';

  @override
  String get difficultPracticeSettings => 'การตั้งค่าการฝึก';

  @override
  String get difficultPracticeSettingsHint =>
      'การตั้งค่ามีผลกับเซสชันนี้เท่านั้น';

  @override
  String get difficultPracticeShadowReadingRepeat =>
      'จำนวนครั้งที่ฟังและพูดตาม';

  @override
  String difficultSentenceCount(int count) {
    return '$count ประโยคที่ยาก';
  }

  @override
  String difficultyLabel(String difficulty) {
    return 'ระดับความยาก: $difficulty';
  }

  @override
  String get discard => 'ทิ้ง';

  @override
  String get discardSubtitleEditsMessage =>
      'การเปลี่ยนแปลงคำบรรยายของคุณยังไม่ได้ถูกบันทึก';

  @override
  String get discardSubtitleEditsTitle => 'ทิ้งการเปลี่ยนแปลง?';

  @override
  String get discoverCommunityCollections => 'ค้นพบแหล่งเรียนรู้';

  @override
  String get discoverEmpty => 'ยังไม่มีคอลเลกชันที่คัดสรร';

  @override
  String get discoverEntrySubtitleA =>
      'พอดแคสต์ ข่าว ภาษาเยอรมันช้า ๆ รายการสำหรับเด็ก...';

  @override
  String get discoverEntryTitleA => 'สำรวจแหล่งเรียนรู้';

  @override
  String get discoverLoadFailed => 'โหลดไม่สำเร็จ แตะเพื่อลองอีกครั้ง';

  @override
  String get discoverPodcastEmpty => 'ยังไม่มีพอดแคสต์ที่คัดสรร';

  @override
  String get discoverPodcastEntryTitle => 'Apple Podcasts';

  @override
  String get discoverRetry => 'ลองอีกครั้ง';

  @override
  String get displaySettings => 'การตั้งค่าการแสดงผล';

  @override
  String get done => 'เสร็จ';

  @override
  String get download => 'ดาวน์โหลด';

  @override
  String get downloadAndImportAudio => 'ดาวน์โหลดและนำเข้า';

  @override
  String get downloadCancel => 'ยกเลิกการดาวน์โหลด';

  @override
  String get downloadErrorCorrupted =>
      'ตรวจสอบไฟล์ที่ดาวน์โหลดไม่ผ่าน โปรดลองใหม่';

  @override
  String get downloadErrorNetwork =>
      'เครือข่ายผิดพลาด ตรวจสอบการเชื่อมต่อแล้วลองใหม่';

  @override
  String get downloadErrorStorage =>
      'พื้นที่เก็บข้อมูลไม่พอ โปรดเพิ่มพื้นที่แล้วลองใหม่';

  @override
  String downloadFailed(String name) {
    return 'ดาวน์โหลด $name ไม่สำเร็จ โปรดลองอีกครั้ง';
  }

  @override
  String get downloadLoading => 'กำลังโหลด';

  @override
  String get downloadPodcastSubtitle => 'ดาวน์โหลดคำบรรยายพอดแคสต์';

  @override
  String get downloadPodcastSubtitleSubtitle =>
      'มีให้โดยพอดแคสต์ ไม่ต้องถอดเสียง';

  @override
  String get downloadSubtitle => 'ดาวน์โหลดคำบรรยาย';

  @override
  String get downloadSubtitleFailed => 'ดาวน์โหลดคำบรรยายไม่สำเร็จ';

  @override
  String get downloadSuccess => 'ดาวน์โหลดเสร็จสิ้น';

  @override
  String duplicateExistingFileName(String name) {
    return 'ชื่อไฟล์ซ้ำ: $name';
  }

  @override
  String duplicateOfExisting(String name) {
    return 'เนื้อหาเดียวกับ \"$name\"';
  }

  @override
  String duplicatesSkipped(int count) {
    return 'ข้ามรายการซ้ำ $count รายการ';
  }

  @override
  String get duplicatesSkippedDetail =>
      'ไฟล์ต่อไปนี้มีเนื้อหาเหมือนกับรายการที่มีอยู่ในคอลเลกชันนี้แล้วและถูกข้าม:';

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes นาที $seconds วินาที';
  }

  @override
  String get edgeTtsUnavailableDismiss => 'ตกลง';

  @override
  String get edgeTtsUnavailableNetworkMessage =>
      'คุณออฟไลน์อยู่ Edge Online Voice ต้องเชื่อมต่ออินเทอร์เน็ต ตรวจสอบเครือข่ายแล้วลองอีกครั้ง หรือเลือกเครื่องยนต์เสียงอื่นในการตั้งค่า';

  @override
  String get edgeTtsUnavailableServiceMessage =>
      'Edge Online Voice ไม่พร้อมใช้งานชั่วคราว คุณสามารถเลือกเครื่องยนต์เสียงอื่นในการตั้งค่า';

  @override
  String get edgeTtsUnavailableTitle => 'Edge Online Voice ไม่พร้อมใช้งาน';

  @override
  String get editCollection => 'แก้ไข';

  @override
  String get editCollectionTitle => 'แก้ไขคอลเลกชัน';

  @override
  String get editSubtitles => 'แก้ไขคำบรรยาย';

  @override
  String get editWord => 'แก้ไขคำ';

  @override
  String embeddedSubtitleExtractFailed(String error) {
    return 'แยกคำบรรยายไม่สำเร็จ: $error';
  }

  @override
  String get embeddedSubtitleNoTextTrack =>
      'ไม่พบแทร็กคำบรรยายแบบข้อความที่แปลงได้ (ข้ามคำบรรยายแบบบังคับและแบบภาพแล้ว)';

  @override
  String get emptyCollection => 'คอลเลกชันนี้ยังไม่มีเนื้อหา';

  @override
  String get enableAutoScroll => 'เปิดใช้เลื่อนอัตโนมัติ';

  @override
  String get enrollFailed =>
      'เพิ่มไม่สำเร็จ โปรดตรวจสอบเครือข่ายแล้วลองอีกครั้ง';

  @override
  String get enrollSucceeded => 'เพิ่มไปยังคอลเลกชันของฉันแล้ว';

  @override
  String get enterCollectionName => 'กรอกชื่อคอลเลกชัน';

  @override
  String get enterTagName => 'ป้อนชื่อแท็ก';

  @override
  String get estimatedLessThanOneMinute => 'ประมาณ < 1 นาที';

  @override
  String estimatedMinutes(int minutes) {
    return 'ประมาณ $minutes นาที';
  }

  @override
  String get exitBlindListenMessage =>
      'เสียงยังเล่นอยู่ แน่ใจหรือไม่ว่าต้องการออก?';

  @override
  String get exitBlindListenTitle => 'ออกจากการฟัง?';

  @override
  String get exitIntensiveListenMessage =>
      'ความคืบหน้าจะถูกบันทึกไว้ ทำต่อจากจุดเดิมได้';

  @override
  String get exitIntensiveListenTitle => 'ออกจากการฟังทีละประโยค?';

  @override
  String get exitListenAndRepeatMessage =>
      'ความคืบหน้าของคุณจะถูกบันทึกไว้ คุณสามารถทำต่อจากจุดที่ค้างไว้ได้';

  @override
  String get exitListenAndRepeatTitle => 'ออกจากฟังและพูดตาม?';

  @override
  String get exitReviewDifficultPracticeConfirmMessage =>
      'ความคืบหน้าของคุณจะถูกบันทึก และคุณสามารถทำต่อในครั้งถัดไปได้';

  @override
  String get exitReviewDifficultPracticeTitle => 'ออกจากการฝึก?';

  @override
  String get expandSidebar => 'ขยายแถบด้านข้าง';

  @override
  String get exportAudio => 'ส่งออกเสียง';

  @override
  String get exportAudioFile => 'เสียง';

  @override
  String get exportData => 'ส่งออกข้อมูล';

  @override
  String get exportPdf => 'ส่งออก PDF';

  @override
  String get exportSelectFiles => 'เลือกไฟล์ที่จะส่งออก';

  @override
  String get exportSubtitleFile => 'คำบรรยาย';

  @override
  String get exportSuccess => 'ส่งออกเสร็จสิ้น';

  @override
  String get exportVideo => 'ส่งออกวิดีโอ';

  @override
  String get exportVideoFile => 'วิดีโอ';

  @override
  String get exportingDatabase => 'กำลังส่งออกฐานข้อมูล...';

  @override
  String get exportingMedia => 'กำลังส่งออกไฟล์มีเดีย...';

  @override
  String get exportingPacking => 'กำลังแพ็กไฟล์สำรองข้อมูล...';

  @override
  String get exportingPreferences => 'กำลังส่งออกการตั้งค่า...';

  @override
  String get exportingResources => 'กำลังสำรองพจนานุกรมออฟไลน์...';

  @override
  String get extractEmbeddedSubtitle => 'แยกคำบรรยายจากวิดีโอ';

  @override
  String get extractEmbeddedSubtitleButton => 'แยกคำบรรยาย';

  @override
  String get extractEmbeddedSubtitleSubtitle =>
      'อ่านแทร็กคำบรรยายที่ฝังในวิดีโอและใช้เพื่อการเรียน';

  @override
  String get favoriteReviewAutoPlayBack => 'เล่นด้านหลังอัตโนมัติ';

  @override
  String get favoriteReviewAutoPlayFront => 'เล่นด้านหน้าอัตโนมัติ';

  @override
  String get favoriteReviewNothingToReview => 'เสร็จหมดแล้ว!';

  @override
  String get favoriteReviewSentenceSettings => 'การทบทวนประโยคที่บันทึกไว้';

  @override
  String get favoriteReviewShowVocabularyOnFront => 'แสดงคำศัพท์ด้านหน้า';

  @override
  String get favoriteReviewShowWordDefinitionOnFront =>
      'แสดงคำจำกัดความที่ด้านหน้า';

  @override
  String get favoriteReviewShowWordDefinitionOnFrontHint => 'เฉพาะคำ';

  @override
  String get favoriteReviewVocabularySettings => 'การทบทวนคำศัพท์ที่บันทึกไว้';

  @override
  String get favoriteSourceMaterialNotFound => 'ไม่พบสื่อต้นทาง';

  @override
  String get favoriteVocabularyReviewAudioSkipped =>
      'ไม่มีเสียง แตะเพื่อลองใหม่';

  @override
  String get favoriteVocabularyReviewCompleted => 'เสร็จหมดแล้ว!';

  @override
  String favoriteVocabularyReviewDueCount(int count) {
    return '$count รายการถึงกำหนดทบทวน';
  }

  @override
  String get favoriteVocabularyReviewLoadingAudio => 'กำลังโหลดเสียง…';

  @override
  String get favoriteVocabularyReviewPlaying => 'กำลังเล่น';

  @override
  String get favoriteVocabularyReviewReadyTitle => 'พลิกเมื่อพร้อม';

  @override
  String get favoriteVocabularyReviewTapReplay => 'แตะเพื่อเล่นซ้ำ';

  @override
  String get favoriteVocabularyReviewTapRetry => 'แตะเพื่อลองใหม่';

  @override
  String get favoriteVocabularyReviewTitle => 'ทบทวนคำศัพท์ที่บันทึกไว้';

  @override
  String get favorites => 'บันทึกไว้';

  @override
  String get favoritesAiLookup => 'AI';

  @override
  String favoritesBookmarkCount(int count) {
    return '$count ประโยค';
  }

  @override
  String get favoritesExportAnkiImportHint =>
      'ไฟล์ข้อความ UTF-8 คั่นด้วยแท็บ ใน Anki เลือก Import → Text file แล้วจับคู่สามคอลัมน์';

  @override
  String get favoritesExportAnkiPreviewTitle => 'การ์ด Anki';

  @override
  String get favoritesExportAnkiSave => 'บันทึก .txt';

  @override
  String get favoritesExportAnkiShare => 'แชร์ .txt';

  @override
  String favoritesExportAnkiSummary(int sentences, int words) {
    return '$sentences การ์ดประโยค · $words การ์ดคำศัพท์';
  }

  @override
  String get favoritesExportConfirm => 'ส่งออก';

  @override
  String get favoritesExportDialogTitle => 'ส่งออกรายการที่บันทึกไว้';

  @override
  String get favoritesExportFormatAnki => 'การ์ด Anki';

  @override
  String get favoritesExportFormatLabel => 'รูปแบบการส่งออก';

  @override
  String get favoritesExportFormatPdf => 'เอกสาร PDF';

  @override
  String get favoritesExportMenu => 'ส่งออก PDF';

  @override
  String favoritesExportSentencesOption(int count) {
    return 'ประโยคที่บันทึกไว้ ($count)';
  }

  @override
  String get favoritesExportSentencesSection => 'ประโยค';

  @override
  String get favoritesExportTitle => 'รายการที่บันทึกไว้';

  @override
  String get favoritesExportUnknownSource => 'ไม่ทราบแหล่งที่มา';

  @override
  String favoritesExportWordsOption(int count) {
    return 'คำศัพท์ที่บันทึกไว้ ($count)';
  }

  @override
  String get favoritesExportWordsSection => 'คำศัพท์';

  @override
  String get favoritesNoSentences => 'ยังไม่มีประโยคที่บันทึกไว้';

  @override
  String get favoritesNoSentencesHint =>
      'บุ๊กมาร์กประโยคที่ท้าทายขณะฟังทีละประโยคหรือฟังซ้ำ';

  @override
  String get favoritesNoVocabulary => 'ยังไม่มีคำศัพท์ที่บันทึกไว้';

  @override
  String get favoritesNoVocabularyHint => 'แตะคำเพื่อค้นหาและบันทึก';

  @override
  String get favoritesSearchEmpty => 'ไม่พบรายการโปรดที่ตรงกัน';

  @override
  String get favoritesSearchHint => 'ค้นหาประโยคและคำศัพท์ที่บันทึกไว้';

  @override
  String get favoritesSearchTooltip => 'ค้นหารายการโปรด';

  @override
  String get favoritesSaveVocabulary => 'บันทึก';

  @override
  String get favoritesSentences => 'ประโยค';

  @override
  String get favoritesUnsaveVocabulary => 'เลิกบันทึก';

  @override
  String get favoritesVocabulary => 'คำศัพท์';

  @override
  String get fileExists => 'ไฟล์มีอยู่แล้ว';

  @override
  String filesSelected(int count) {
    return 'เลือก $count ไฟล์';
  }

  @override
  String get firstStudy => 'รอบแรก';

  @override
  String get fixedPauseSeconds => 'เวลาหยุดคงที่';

  @override
  String get flashcardComplete => 'ทบทวนเสร็จสิ้น';

  @override
  String get flashcardSortAlphaAsc => 'A → Z';

  @override
  String get flashcardSortAlphaDesc => 'Z → A';

  @override
  String get forceUpdateMessage =>
      'เวอร์ชันปัจจุบันไม่รองรับแล้ว โปรดอัปเดตเพื่อใช้งานต่อ';

  @override
  String get forceUpdateTitle => 'ต้องอัปเดต';

  @override
  String get freePlay => 'ฟังในแบบของคุณ';

  @override
  String get fullText => 'เล่นทั้งหมด';

  @override
  String get goLearn => 'เริ่มฝึก';

  @override
  String get goToLibrary => 'ไปที่คลัง';

  @override
  String get guideCollectionAudioMenuDescription =>
      'แตะที่นี่เพื่อจัดการคำบรรยายของเสียงนี้ คอลเลกชันที่เสียงนี้อยู่ แท็ก และอื่น ๆ';

  @override
  String get guideCollectionUploadDescription =>
      'แตะที่นี่เพื่ออัปโหลดเสียงของคุณเอง';

  @override
  String get guideDone => 'เสร็จสิ้น';

  @override
  String get guideFavoritesSentencesListDescription =>
      'ประโยคที่คุณบันทึกไว้ จัดกลุ่มตามแหล่งที่มา';

  @override
  String get guideFavoritesVocabularyListDescription =>
      'คำ วลี และกลุ่มความหมายที่คุณบันทึกไว้';

  @override
  String get guideLibraryCreateCollectionDescription =>
      'แตะที่นี่เพื่อสร้างคอลเลกชันใหม่';

  @override
  String get guideNext => 'ถัดไป';

  @override
  String get guidePlanAddSubtitleDescription =>
      'สร้างคำบรรยายด้วย AI ด้วยการแตะครั้งเดียว หรืออัปโหลดไฟล์คำบรรยายในเครื่อง คุณสามารถเริ่มฝึกเสียงนี้ได้ทันที';

  @override
  String get guidePlanAddSubtitleTitle => 'เพิ่มคำบรรยาย';

  @override
  String get guidePlanFreePlayDescription =>
      'เครื่องเล่นเสียงแบบครบวงจรที่ยืดหยุ่น สำหรับฟังในแบบและจังหวะของคุณเอง';

  @override
  String get guidePlanFreePlayTitle => 'ฟังในแบบของคุณ';

  @override
  String get guidePlanPauseLearningDescription =>
      'หากคุณไม่ต้องการฝึกเสียงนี้อีกต่อไป แตะที่นี่เพื่อหยุดชั่วคราวได้ทุกเมื่อ การเตือนทบทวนจะหยุดลง และคุณสามารถกลับมาฝึกต่อได้ด้วยการแตะครั้งเดียวภายหลัง';

  @override
  String get guidePlanPauseLearningTitle => 'หยุดชั่วคราว';

  @override
  String get guidePlanStartLearningDescription =>
      'แตะที่นี่เพื่อทำตามแผนฝึกค่าเริ่มต้นทีละขั้น Echo Loop จะแนะนำคุณและเตือนให้ทบทวนในเวลาที่เหมาะสม';

  @override
  String get guidePlanStartLearningTitle => 'ทำตามแผนฝึกค่าเริ่มต้น';

  @override
  String get guideRetellSkipDescription =>
      'การเล่าเรื่องช่วยสร้างทักษะการพูดภาษาเยอรมันได้เร็ว หากตอนนี้คุณอยากเน้นการฟัง แตะที่นี่เพื่อข้ามขั้นตอนนี้';

  @override
  String get guideRetellSkipTitle => 'ข้ามการเล่าเรื่องครั้งนี้';

  @override
  String get guideSentenceAnnotationAnalysisDescription =>
      'ตรวจสอบไวยากรณ์ วลีสำคัญ และเคล็ดลับการฟังสำหรับประโยคนี้';

  @override
  String get guideSentenceAnnotationSenseGroupDescription =>
      'แบ่งประโยคออกเป็นกลุ่มความหมาย เพื่อให้บรรทัดยาวและซับซ้อนติดตามได้ง่ายขึ้น';

  @override
  String get guideSentenceAnnotationSentenceDescription =>
      'แตะหรือกดค้างเพื่อเลือกข้อความและค้นหาคำ';

  @override
  String get guideSentenceTileBodyDescription => 'แตะประโยคเพื่อเล่นจากจุดนี้';

  @override
  String get guideSentenceTileExplanationDescription =>
      'แตะไอคอนคำอธิบายทางซ้ายเพื่อดูคำอธิบายของประโยคนี้';

  @override
  String get guideSkip => 'ข้าม';

  @override
  String get guideStudyStatsHeaderDescription =>
      'เวลาฟัง เวลาฝึกพูด และคำศัพท์ใหม่ของคุณในวันนี้ สรุปไว้ที่นี่ทั้งหมด แตะการ์ดหรือแถบเพื่อดูรายละเอียดเพิ่มเติม';

  @override
  String get guideStudyStatsHeaderTitle => 'ภาพรวมวันนี้';

  @override
  String get guideStudyStreakDescription =>
      'แตะที่นี่เพื่อดูปฏิทินการเรียนรู้ของคุณ';

  @override
  String get guideSubtitleEditorBoundaryHandleDescription =>
      'ลากจุดจับสีแดงหรือสีเขียวบนรูปคลื่นเพื่อปรับเวลาเริ่มและสิ้นสุดของประโยคปัจจุบัน';

  @override
  String get guideSubtitleEditorSentenceMenuDescription =>
      'แตะเมนูทางขวาเพื่อรวมหรือลบประโยคนี้';

  @override
  String get guideSubtitleEditorSentencePlayDescription =>
      'แตะปุ่มเล่นทางซ้ายเพื่อเล่นประโยคนี้';

  @override
  String get hideRecommendationMessage =>
      'หน้าเรียนจะหยุดแสดงคำแนะนำ หากต้องการให้กลับมา ให้เปิดอีกครั้งในโปรไฟล์ › การตั้งค่าการแสดงผล';

  @override
  String get hideRecommendationTitle => 'ซ่อนการ์ดแนะนำ?';

  @override
  String get hideRecommendationTooltip => 'ซ่อนคำแนะนำ';

  @override
  String get hideWeeklyChartMessage =>
      'หน้าเรียนจะหยุดแสดงกราฟการเรียนรายสัปดาห์ หากต้องการให้กลับมา ให้เปิดอีกครั้งในโปรไฟล์ › การตั้งค่าการแสดงผล';

  @override
  String get hideWeeklyChartTitle => 'ซ่อนกราฟการเรียนรายสัปดาห์?';

  @override
  String get hideWeeklyChartTooltip => 'ซ่อนกราฟรายสัปดาห์';

  @override
  String hourMinuteUnit(int minutes) {
    return 'ชม. $minutes น.';
  }

  @override
  String get importAudio => 'นำเข้าเสียง';

  @override
  String importAudioAndSubtitleCount(int audioCount, int subtitleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      audioCount,
      locale: localeName,
      other: '$audioCount รายการ',
      one: '1 รายการ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      subtitleCount,
      locale: localeName,
      other: ', คำบรรยาย $subtitleCount รายการ',
      one: ', คำบรรยาย 1 รายการ',
      zero: '',
    );
    return 'นำเข้า ($_temp0$_temp1)';
  }

  @override
  String get importAudioFromCloudDrive => 'นำเข้าจากพื้นที่จัดเก็บคลาวด์';

  @override
  String get importAudioFromFile => 'นำเข้าจากไฟล์';

  @override
  String get importAudioFromUrl => 'นำเข้าจากลิงก์';

  @override
  String get importAudioFromUrlDescription =>
      'วางลิงก์เสียงโดยตรงแล้วดาวน์โหลด';

  @override
  String get importAudioShort => 'นำเข้า';

  @override
  String importFailedCount(int count) {
    return 'ล้มเหลว $count รายการ';
  }

  @override
  String get importIncompatible =>
      'ข้อมูลสำรองนี้สร้างจากแอปเวอร์ชันใหม่กว่า กรุณาอัปเดตแอปก่อน';

  @override
  String get importInvalidFile => 'ไฟล์สำรองข้อมูลไม่ถูกต้อง';

  @override
  String get importSuccess => 'นำเข้าเสร็จสิ้น';

  @override
  String get importing => 'กำลังนำเข้า...';

  @override
  String get importingDatabase => 'กำลังกู้คืนฐานข้อมูล...';

  @override
  String get importingExtracting => 'กำลังแตกไฟล์สำรองข้อมูล...';

  @override
  String importingFileProgress(int current, int total, String name) {
    return 'กำลังนำเข้า $current/$total: $name';
  }

  @override
  String get importingMedia => 'กำลังกู้คืนไฟล์มีเดีย...';

  @override
  String get importingPreferences => 'กำลังกู้คืนการตั้งค่า...';

  @override
  String get importingResources => 'กำลังกู้คืนพจนานุกรมออฟไลน์...';

  @override
  String get infiniteRepeat => 'ไม่สิ้นสุด ∞';

  @override
  String get inputWordsShort => 'อินพุต';

  @override
  String get insertWordAfter => 'แทรกคำถัดไป';

  @override
  String get insertWordBefore => 'แทรกคำก่อนหน้า';

  @override
  String get intensiveListenAnnotationReplayUsesRepeatCount =>
      'จำนวนซ้ำในหน้าคำอธิบาย';

  @override
  String get intensiveListenAppBarTitle => 'ฟังทีละประโยค';

  @override
  String get intensiveListenAutoMarkedDifficult =>
      'บันทึกอัตโนมัติ แตะเพื่อเลิกทำ';

  @override
  String intensiveListenBriefingSentenceCount(int count) {
    return '$count ประโยค';
  }

  @override
  String get intensiveListenBriefingTip =>
      'ฟังทีละประโยค แตะ \'ไม่ชัดเจน\' เพื่อดูข้อความและบทวิเคราะห์';

  @override
  String get intensiveListenBriefingTitle => 'ฟังทีละประโยค';

  @override
  String get intensiveListenCompleteHint =>
      'ทบทวนต่อด้วยการทบทวนแบบเว้นช่วงเพื่อให้เชี่ยวชาญเต็มที่';

  @override
  String get intensiveListenCompleteTitle => 'ฟังทีละประโยคเสร็จสิ้น';

  @override
  String get intensiveListenControlModeAutoDesc =>
      'วนซ้ำอัตโนมัติ หยุดอัตโนมัติ ไปต่ออัตโนมัติ';

  @override
  String get intensiveListenControlModeManualDesc =>
      'ทำซ้ำตามที่ตั้งค่าไว้ แตะเพื่อไปต่อ';

  @override
  String get intensiveListenHideSubtitle => 'ซ่อนคำบรรยาย';

  @override
  String get intensiveListenMarkedDifficult => 'เลิกบันทึก';

  @override
  String get intensiveListenNoSubtitle => 'ไม่มีคำบรรยาย';

  @override
  String get intensiveListenNoSubtitleMessage =>
      'ไฟล์เสียงนี้ไม่มีคำบรรยาย โปรดอัปโหลดไฟล์คำบรรยายก่อน';

  @override
  String get intensiveListenNotDifficult => 'บันทึก';

  @override
  String intensiveListenPassInfo(int count) {
    return 'ฝึกแล้ว $count ครั้ง';
  }

  @override
  String get intensiveListenPauseFixed => 'คงที่';

  @override
  String get intensiveListenPauseLabel => 'หยุดระหว่างประโยค';

  @override
  String get intensiveListenPauseMultiplierLabel => 'ตัวคูณ';

  @override
  String get intensiveListenPauseMultiplierMode => 'ตัวคูณ';

  @override
  String intensiveListenPauseMultiplierValue(String value) {
    return '$value เท่า';
  }

  @override
  String get intensiveListenPauseSmart => 'อัตโนมัติ';

  @override
  String get intensiveListenPauseSmartDesc =>
      'ปรับอัตโนมัติตามความยาก ความยาวประโยค และขั้นการเรียนรู้';

  @override
  String get intensiveListenPeek => 'แอบดูคำบรรยาย';

  @override
  String intensiveListenProgress(int current, int total) {
    return 'ประโยค $current/$total';
  }

  @override
  String get intensiveListenRepeatCount => 'จำนวนซ้ำต่อประโยค';

  @override
  String intensiveListenRepeatCountValue(int count) {
    return '$count ครั้ง';
  }

  @override
  String get intensiveListenSettings => 'การตั้งค่า';

  @override
  String get intensiveListenSettingsTemporaryHint =>
      'การตั้งค่าจะถูกจำไว้สำหรับครั้งถัดไป';

  @override
  String get intensiveListenUnclear => 'ไม่ชัดเจน';

  @override
  String get intensiveListenWordDictNotFound => 'ไม่พบคำในพจนานุกรม';

  @override
  String get intervalTime => 'ระยะเวลาพัก';

  @override
  String get joinCommunity => 'เข้าร่วมชุมชน';

  @override
  String get joinCommunityInviteSubtitle => 'เรียนรู้ ถาม และแบ่งปัน';

  @override
  String get language => 'ภาษาของแอป';

  @override
  String get languageAutoDetect => 'ตรวจจับอัตโนมัติ';

  @override
  String get languageChinese => 'จีนตัวย่อ';

  @override
  String get languageDescription => 'ภาษาที่ใช้ในอินเทอร์เฟซแอป';

  @override
  String get languageEnglish => 'ภาษาอังกฤษ';

  @override
  String get languageSystem => 'ตามระบบ';

  @override
  String get languageThai => 'ภาษาไทย';

  @override
  String get later => 'ภายหลัง';

  @override
  String get learnedWordFormsShort => 'คำศัพท์';

  @override
  String get learnedWordFormsSubtitle =>
      'คำหลักที่เรียนสะสมและรูปคำที่เคยได้ยิน';

  @override
  String vocabCountSummary(int lemmas, int forms) {
    return '$lemmas คำหลัก · $forms รูปคำ';
  }

  @override
  String get learnedWordsEmptyHint =>
      'ยังไม่มีคำที่เรียนรู้ กรุณาฟังให้จบหนึ่งรอบก่อน';

  @override
  String get learnedWordsSortTimeAsc => 'เก่าสุดที่เรียนรู้';

  @override
  String get learnedWordsSortTimeDesc => 'เรียนรู้ล่าสุด';

  @override
  String get learningCompleted => 'เสร็จแล้ว';

  @override
  String get learningInProgress => 'กำลังฝึก';

  @override
  String get learningNotStarted => 'ยังไม่เริ่ม';

  @override
  String learningPlanFromCollection(String collections) {
    return 'จาก $collections';
  }

  @override
  String get learningProgressLoadFailed =>
      'โหลดความคืบหน้าการเรียนรู้ไม่สำเร็จ โปรดลองอีกครั้งภายหลัง';

  @override
  String get learningSection => 'การเรียนรู้';

  @override
  String get learningSettings => 'การตั้งค่าการเรียนรู้';

  @override
  String get library => 'คลัง';

  @override
  String get librarySearchEmpty => 'ไม่พบคอลเลกชันหรือไฟล์เสียงที่ตรงกัน';

  @override
  String get librarySearchHint => 'ค้นหาคอลเลกชันและไฟล์เสียง';

  @override
  String get librarySearchTooltip => 'ค้นหา';

  @override
  String get linkCopied => 'คัดลอกลิงก์แล้ว';

  @override
  String get listMode => 'โหมดรายการ';

  @override
  String get listView => 'มุมมองรายการ';

  @override
  String get listenAgain => 'ฟังอีกครั้ง';

  @override
  String get listenAndRepeatAnalyzing => 'กำลังวิเคราะห์...';

  @override
  String get listenAndRepeatAppBarTitle => 'อ่านตามทั้งบท';

  @override
  String listenAndRepeatBriefingDifficultCount(int count) {
    return '$count ประโยคที่บันทึกไว้';
  }

  @override
  String listenAndRepeatBriefingPlayCount(int count) {
    return 'เล่น $count ครั้งต่อประโยค';
  }

  @override
  String listenAndRepeatBriefingSentenceCount(int count) {
    return '$count ประโยค';
  }

  @override
  String get listenAndRepeatBriefingTip =>
      'ฟังก่อน แล้วพูดตามในช่วงหยุดพัก โดยค่าเริ่มต้น ประโยคที่บันทึกไว้แต่ละประโยคจะเล่นสามครั้ง';

  @override
  String get listenAndRepeatBriefingTitle => 'อ่านตามทั้งบท';

  @override
  String get listenAndRepeatCompleteTitle => 'ฟังและพูดตามเสร็จสิ้น';

  @override
  String get listenAndRepeatControlModeAuto => 'อัตโนมัติ';

  @override
  String get listenAndRepeatControlModeAutoDesc =>
      'บันทึกอัตโนมัติ หยุดอัตโนมัติ เล่นถัดไปอัตโนมัติ';

  @override
  String get listenAndRepeatControlModeLabel => 'โหมดควบคุม';

  @override
  String get listenAndRepeatControlModeManual => 'กำหนดเอง';

  @override
  String get listenAndRepeatControlModeManualDesc =>
      'แตะเพื่อบันทึก แตะเพื่อหยุด แตะเพื่อเล่นประโยคถัดไป';

  @override
  String get listenAndRepeatListenHint => 'ฟังแล้วพูดตาม';

  @override
  String get listenAndRepeatNoSavedSentencesNoNeed => 'ไม่มีประโยคที่บันทึกไว้';

  @override
  String get listenAndRepeatPauseSmartDesc =>
      'ปรับอัตโนมัติตามความยาก ความยาวประโยค และขั้นการเรียนรู้';

  @override
  String listenAndRepeatProgress(int current, int total) {
    return 'ประโยค $current/$total';
  }

  @override
  String get listenAndRepeatRatingExcellent => 'ยอดเยี่ยม';

  @override
  String get listenAndRepeatRatingFair => 'พอใช้';

  @override
  String get listenAndRepeatRatingGood => 'ดี';

  @override
  String get listenAndRepeatRatingKeepGoing => 'ทำต่อไป';

  @override
  String get listenAndRepeatRatingPerfect => 'สมบูรณ์แบบ!';

  @override
  String get listenAndRepeatRatingSubtitle =>
      'เมื่อปิด ไฟล์บันทึกจะยังถูกเก็บไว้ แต่จะข้ามการรู้จำและการให้คะแนน';

  @override
  String get listenAndRepeatRatingToggle => 'แสดงคะแนนหลังพูดตามแต่ละครั้ง';

  @override
  String get listenAndRepeatRecognitionAuthRequired =>
      'เข้าสู่ระบบเพื่อใช้การรู้จำบนคลาวด์ บันทึกเสียงแล้ว';

  @override
  String get listenAndRepeatRecognitionError => 'ข้อผิดพลาดในการรู้จำ';

  @override
  String get recordingRatingFailed =>
      'ให้คะแนนไม่สำเร็จ ไฟล์บันทึกเสียงถูกบันทึกไว้แล้ว';

  @override
  String get recordingFailedRetry => 'บันทึกเสียงไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get listenAndRepeatRecognitionNoEnglish => 'ไม่พบเสียงพูดภาษาเยอรมัน';

  @override
  String get listenAndRepeatRecognitionPermissionDenied =>
      'ต้องอนุญาตให้ใช้ไมโครโฟนหรือการรู้จำเสียงพูด';

  @override
  String get listenAndRepeatRecognitionQuotaExceeded =>
      'เครดิต AI ไม่เพียงพอ บันทึกเสียงแล้ว';

  @override
  String get listenAndRepeatRecognitionUnavailable =>
      'การรู้จำเสียงพูดไม่พร้อมใช้งานบนอุปกรณ์นี้';

  @override
  String get listenAndRepeatRecordingInProgress => 'กำลังบันทึก...';

  @override
  String get listenAndRepeatRecordingOnly => 'กำลังบันทึก';

  @override
  String get listenAndRepeatScopeDifficultOnly => 'เฉพาะที่บันทึกไว้';

  @override
  String get listenAndRepeatNoDifficultYetHint =>
      'ยังไม่มีประโยคยาก แนะนำให้ทำ \"ฟังทีละประโยค\" ให้เสร็จเพื่อบันทึกประโยคยากก่อน หรือเปลี่ยนขอบเขตการพูดตามเป็น \"ข้อความเต็ม\"';

  @override
  String get listenAndRepeatScopeFullText => 'ข้อความเต็ม';

  @override
  String get listenAndRepeatScopeLabel => 'ขอบเขตการพูดตาม';

  @override
  String get listenAndRepeatSettings => 'ตั้งค่าการพูดตาม';

  @override
  String get listenAndRepeatSettingsTemporaryHint =>
      'การตั้งค่ามีผลเฉพาะเซสชันนี้';

  @override
  String get listenAndRepeatSignInRequiredMessage =>
      'คะแนนการพูดตามและการเล่าใหม่ใช้การรู้จำบนคลาวด์ เข้าสู่ระบบเพื่อรับคะแนน';

  @override
  String get listenAndRepeatSignInRequiredTitle =>
      'เข้าสู่ระบบเพื่อใช้การรู้จำบนคลาวด์';

  @override
  String listenTimeWords(String time, String words) {
    return 'ฟัง: $time · $words';
  }

  @override
  String get localCollectionBadge => 'ในเครื่อง';

  @override
  String get localSpeechRecognition => 'การรู้จำเสียงในเครื่อง';

  @override
  String get localTranscriptionDecoding => 'กำลังถอดรหัสเสียง...';

  @override
  String get localTranscriptionForegroundHint =>
      'โปรดเปิดแอปค้างไว้บนหน้าจอจนกว่าจะเสร็จ — การถอดเสียงจะหยุดชั่วคราวหากคุณสลับแอปหรือล็อกหน้าจอ';

  @override
  String localTranscriptionModelRequiredMessage(String modelName) {
    return 'การถอดเสียงบนอุปกรณ์ต้องดาวน์โหลดโมเดลเสียงพูด $modelName หนึ่งครั้ง (หลังจากนั้นใช้แบบออฟไลน์ได้)';
  }

  @override
  String localTranscriptionProgressPercent(int percent) {
    return 'เสร็จแล้ว $percent%';
  }

  @override
  String get localUpload => 'อัปโหลดจากเครื่อง';

  @override
  String get lookupAutoSpeak => 'เล่นเสียงอ่านอัตโนมัติ';

  @override
  String get lookupClearHistory => 'ล้าง';

  @override
  String get lookupClearHistoryConfirm => 'ล้างประวัติการค้นคำทั้งหมด?';

  @override
  String get lookupHistoryEmpty => 'คำที่คุณค้นหาจะแสดงที่นี่';

  @override
  String get lookupRecentTitle => 'ล่าสุด';

  @override
  String get lookupSearchHint => 'พิมพ์คำหรือวลีภาษาเยอรมัน';

  @override
  String get lookupSettingsTitle => 'ตั้งค่าการค้นคำ';

  @override
  String get lookupSettingsTooltip => 'ตั้งค่าการค้นคำ';

  @override
  String get lookupSignInRequiredMessage =>
      'การค้นคำในพจนานุกรมต้องใช้บัญชี โปรดเข้าสู่ระบบก่อน';

  @override
  String get lookupSignInRequiredTitle => 'เข้าสู่ระบบเพื่อค้นคำ';

  @override
  String get lookupWordlistUnavailable =>
      'รายการคำไม่พร้อมใช้งาน แต่ยังค้นคำได้โดยตรง';

  @override
  String get loopCount => 'จำนวนรอบวน';

  @override
  String loopCountValue(int count) {
    return '$count ครั้ง';
  }

  @override
  String loopIntervalValue(int seconds) {
    return '$seconds วินาที';
  }

  @override
  String get loopSettings => 'การตั้งค่าลูป';

  @override
  String get manageCollections => 'จัดการคอลเลกชัน';

  @override
  String get manageSubtitles => 'จัดการคำบรรยาย';

  @override
  String get manageTags => 'จัดการแท็ก';

  @override
  String get mediaEnterFullscreen => 'เต็มหน้าจอ';

  @override
  String get mediaExitFullscreen => 'ออกจากเต็มหน้าจอ';

  @override
  String get mediaHideSubtitleMask => 'นำที่ปิดคำบรรยายออก';

  @override
  String get mediaHideVideoSubtitles => 'ซ่อนคำบรรยายวิดีโอ';

  @override
  String get mediaPreparingHint => 'กำลังดาวน์โหลดเสียงและคำบรรยาย…';

  @override
  String get mediaQueued => 'อยู่ในคิว...';

  @override
  String get mediaShowSubtitleMask => 'ปิดคำบรรยายบนจอ';

  @override
  String get mediaShowVideoSubtitles => 'แสดงคำบรรยายวิดีโอ';

  @override
  String get mediaShowVisualTrack => 'แสดงวิดีโอ';

  @override
  String get mediaSubtitleMaskLabel =>
      'ที่ปิดคำบรรยาย ลากเพื่อย้าย บีบหรือลากขอบเพื่อปรับขนาด';

  @override
  String get mediaTrimAddClip => 'คลิปใหม่';

  @override
  String get mediaTrimAddClipTooltip => 'คลิปใหม่ที่ตำแหน่งเล่น (N)';

  @override
  String get mediaTrimApply => 'ใช้';

  @override
  String get mediaTrimAutoSplit => 'แบ่งอัตโนมัติ';

  @override
  String get mediaTrimAutoSplitBySentence => 'ตัดเฉพาะระหว่างประโยค';

  @override
  String get mediaTrimAutoSplitEqual => 'แบ่งเป็นส่วนที่มีความยาวเท่ากัน';

  @override
  String mediaTrimAutoSplitPreview(int count) {
    return 'สร้าง $count คลิป';
  }

  @override
  String mediaTrimAutoSplitReplace(int count) {
    return 'แทนที่ $count คลิปปัจจุบัน';
  }

  @override
  String get mediaTrimAutoSplitTarget => 'ความยาวของแต่ละคลิป';

  @override
  String get mediaTrimAutoSplitTitle => 'แบ่งอัตโนมัติ';

  @override
  String mediaTrimAutoSplitTooShort(int minutes) {
    return 'รายการนี้ยาว $minutes นาทีหรือสั้นกว่า จึงไม่มีอะไรให้แบ่งอัตโนมัติ แตะ “คลิปใหม่” เพื่อตัดเอง';
  }

  @override
  String get mediaTrimCancelling => 'กำลังยกเลิก…';

  @override
  String get mediaTrimClipName => 'ชื่อคลิป';

  @override
  String get mediaTrimClips => 'คลิป';

  @override
  String get mediaTrimCollectionName => 'ชื่อคอลเลกชัน';

  @override
  String mediaTrimDefaultCollectionName(String name) {
    return '$name · คลิป';
  }

  @override
  String get mediaTrimDelete => 'ลบ';

  @override
  String get mediaTrimDiscard => 'ทิ้ง';

  @override
  String get mediaTrimDiscardBody => 'คลิปที่ยังไม่ได้บันทึกจะหายไป';

  @override
  String get mediaTrimDiscardTitle => 'ทิ้งคลิปเหล่านี้?';

  @override
  String get mediaTrimEarlier => 'ก่อนหน้า';

  @override
  String get mediaTrimEditTime => 'ระบุเวลา';

  @override
  String get mediaTrimEmptyBodyFree =>
      'แตะที่รูปคลื่นเพื่อเลื่อนตำแหน่งเล่น แล้วแตะ “คลิปใหม่” “แบ่งอัตโนมัติ” จะตัดทั้งหมดเป็นส่วนเท่า ๆ กัน';

  @override
  String get mediaTrimEmptyBodySentences =>
      'แตะประโยคเพื่อเล่นและเลื่อนตำแหน่งเล่นไปที่นั่น แล้วแตะ “คลิปใหม่” ลากปลายบนรูปคลื่นเพื่อปรับ “แบ่งอัตโนมัติ” จะตัดทั้งหมดในครั้งเดียว';

  @override
  String get mediaTrimEmptyTitle => 'ยังไม่มีคลิป';

  @override
  String get mediaTrimEnd => 'สิ้นสุด';

  @override
  String get mediaTrimEndTime => 'เวลาสิ้นสุด';

  @override
  String get mediaTrimFailureCancelled => 'ยกเลิกการบันทึกแล้ว';

  @override
  String get mediaTrimFailureClipOutOfRange => 'เวลาอยู่นอกขอบเขตสื่อ';

  @override
  String get mediaTrimFailureClipTooShort => 'คลิปสั้นเกินไป';

  @override
  String get mediaTrimFailureCollectionName => 'กรุณากรอกชื่อคอลเลกชัน';

  @override
  String get mediaTrimFailureDuration => 'อ่านความยาวสื่อไม่สำเร็จ';

  @override
  String get mediaTrimFailureEncode =>
      'เข้ารหัสไม่สำเร็จ อุปกรณ์นี้อาจไม่รองรับรูปแบบนี้';

  @override
  String get mediaTrimFailureInvalidCollection =>
      'คอลเลกชันนั้นไม่พร้อมใช้งานแล้ว โปรดเลือกใหม่';

  @override
  String get mediaTrimFailureNoClips => 'เพิ่มคลิปก่อน';

  @override
  String get mediaTrimFailureOutput =>
      'คลิปหนึ่งตรวจสอบไม่ผ่าน โปรดลองอีกครั้ง';

  @override
  String get mediaTrimFailurePlayback => 'เล่นไม่สำเร็จ';

  @override
  String get mediaTrimFailureSourceMissing => 'ไม่พบไฟล์สื่อ ดาวน์โหลดก่อน';

  @override
  String get mediaTrimFailureSplitsSentence => 'คลิปไม่สามารถตัดผ่านประโยคได้';

  @override
  String get mediaTrimFailureTranscriptInvalid =>
      'บทถอดเสียงไม่ถูกต้อง ตรวจสอบในตัวแก้ไขคำบรรยายก่อน';

  @override
  String get mediaTrimFailureTranscriptNotReady =>
      'บทถอดเสียงยังไม่พร้อม ลองใหม่ภายหลัง';

  @override
  String get mediaTrimFailureTranscriptOutOfRange =>
      'เวลาของบทถอดเสียงเกินความยาวสื่อ ตรวจสอบบทถอดเสียงก่อน';

  @override
  String get mediaTrimFailureUnexpected => 'เกิดข้อผิดพลาด โปรดลองอีกครั้ง';

  @override
  String get mediaTrimHideVideo => 'ซ่อนวิดีโอ';

  @override
  String get mediaTrimKeepEditing => 'แก้ไขต่อ';

  @override
  String get mediaTrimLater => 'ภายหลัง';

  @override
  String get mediaTrimLoadFailed => 'เปิดตัวตัดต่อไม่สำเร็จ';

  @override
  String get mediaTrimMenu => 'ตัดต่อ';

  @override
  String mediaTrimMinutes(int count) {
    return '$count นาที';
  }

  @override
  String get mediaTrimNewCollection => 'คอลเลกชันใหม่';

  @override
  String get mediaTrimNoGapForClip =>
      'ไม่มีพื้นที่ว่างพอสำหรับคลิปใหม่ ย่อหรือลบคลิปก่อน';

  @override
  String get mediaTrimPause => 'หยุด (Space)';

  @override
  String get mediaTrimPlay => 'เล่น (Space)';

  @override
  String get mediaTrimPreviewClip => 'เล่นคลิป';

  @override
  String get mediaTrimRename => 'เปลี่ยนชื่อ';

  @override
  String mediaTrimSaveCount(int count) {
    return 'บันทึก ($count)';
  }

  @override
  String get mediaTrimSaveLocalOnly =>
      'รายการนี้มาจากพอดแคสต์หรือคอลเลกชันที่แชร์ ซึ่งต้นทางเป็นผู้ดูแล จึงบันทึกคลิปได้เฉพาะคอลเลกชันในเครื่องของคุณ';

  @override
  String get mediaTrimSaveNote =>
      'ต้นฉบับไม่เปลี่ยน คลิปจะถูกบันทึกรวมกันเมื่อทุกคลิปพร้อม';

  @override
  String mediaTrimSaveTitle(int count) {
    return 'บันทึก $count คลิป';
  }

  @override
  String get mediaTrimSaveTo => 'บันทึกไปที่';

  @override
  String mediaTrimSaved(int count) {
    return 'บันทึก $count คลิปแล้ว';
  }

  @override
  String mediaTrimSavedWithReused(int created, int reused) {
    return 'บันทึก $created คลิป มี $reused รายการตรงกับที่มีอยู่แล้วและถูกเพิ่มเข้าคอลเลกชัน';
  }

  @override
  String mediaTrimSaving(int current, int total) {
    return 'กำลังสร้างคลิป $current จาก $total';
  }

  @override
  String mediaTrimSentenceCount(int count) {
    return '$count ประโยค';
  }

  @override
  String get mediaTrimShowVideo => 'แสดงวิดีโอ';

  @override
  String get mediaTrimStart => 'เริ่ม';

  @override
  String get mediaTrimStartTime => 'เวลาเริ่ม';

  @override
  String get mediaTrimStopPreview => 'หยุด';

  @override
  String get mediaTrimTimeHint => 'นาที:วินาที.มิลลิวินาที เช่น 1:05.250';

  @override
  String get mediaTrimTimeInvalid => 'เวลาไม่ถูกต้อง';

  @override
  String get mediaTrimTimeSnapNote =>
      'เวลาจะดูดเข้าช่องว่างที่ใกล้ที่สุดระหว่างประโยค';

  @override
  String get mediaTrimTitle => 'ตัดต่อ';

  @override
  String get mediaTrimTranscript => 'บทถอดเสียง';

  @override
  String get mediaTrimTranscriptHint =>
      'แตะประโยคเพื่อเล่นและเลื่อนตำแหน่งเล่นไปที่นั่น';

  @override
  String get mediaTrimWaveformFailed => 'สร้างรูปคลื่นไม่สำเร็จ';

  @override
  String mediaTrimWaveformLoading(int percent) {
    return 'กำลังสร้างรูปคลื่น $percent%';
  }

  @override
  String get mediaTrimZoomFit => 'แสดงทั้งหมด';

  @override
  String get mediaTrimZoomIn => 'ขยาย';

  @override
  String get mediaTrimZoomOut => 'ย่อ';

  @override
  String get mediaTrimZoomToClip => 'ขยายไปที่คลิป';

  @override
  String get mergeWithNextSentence => 'รวมกับประโยคถัดไป';

  @override
  String get mergeWithPreviousSentence => 'รวมกับประโยคก่อนหน้า';

  @override
  String get mixedLanguageNotSupported => 'ยังไม่รองรับเสียงที่มีหลายภาษา';

  @override
  String get monthlyActiveDays => 'วันที่ใช้งาน';

  @override
  String get monthlyAvgPerDay => 'เฉลี่ย/วัน';

  @override
  String get monthlyBestStreak => 'สถิติต่อเนื่องสูงสุด';

  @override
  String get monthlyCheckInDays => 'วันเช็กอิน';

  @override
  String monthlySummaryTitle(String month) {
    return 'สถิติ$month';
  }

  @override
  String get monthlyTotal => 'รวม';

  @override
  String multipleAudioAdded(int count) {
    return 'เพิ่ม $count รายการ';
  }

  @override
  String get myLibrary => 'คลังของฉัน';

  @override
  String get nativeLanguage => 'ภาษาแม่';

  @override
  String get nativeLanguageDescription => 'ภาษาสำหรับคำแปลและการวิเคราะห์';

  @override
  String get newCollectionOptionTitle => 'คอลเลกชันใหม่';

  @override
  String get nextSentence => 'ประโยคถัดไป';

  @override
  String get nextStage => 'ถัดไป';

  @override
  String get noAudioItems => 'ยังไม่มีไฟล์เสียง';

  @override
  String get noAudioItemsHint => 'นำเข้าไฟล์เสียงเพื่อเริ่มฝึก';

  @override
  String get noBookmarkedSentences => 'ไม่มีประโยคที่บันทึกไว้';

  @override
  String get noBookmarksHint =>
      'ยังไม่มีประโยคที่บันทึกไว้ แตะไอคอนบุ๊กมาร์กข้างประโยคเพื่อเพิ่ม';

  @override
  String get noCollection => 'ไม่มี';

  @override
  String get noCollectionsYet => 'ยังไม่มีคอลเลกชัน';

  @override
  String get noStudyTasks => 'ยังไม่มีงานฝึก';

  @override
  String get noStudyTasksHint => 'นำเข้าไฟล์เสียงเพื่อเริ่มฝึก';

  @override
  String get noTagsYet => 'ยังไม่มีแท็ก';

  @override
  String get noTranscript => 'ไม่มีคำบรรยาย';

  @override
  String get noTranscriptWarning => 'เสียงนี้ยังไม่มีคำบรรยาย';

  @override
  String get notificationDisabledBanner =>
      'การแจ้งเตือนปิดอยู่ คุณจะไม่ได้รับการแจ้งเตือนให้ทบทวน';

  @override
  String get notificationDisabledBannerCta => 'เปิดการตั้งค่า';

  @override
  String get notificationNotGrantedBanner =>
      'อนุญาตการแจ้งเตือนเพื่อรับการแจ้งเตือนทบทวนรายวัน';

  @override
  String get notificationNotGrantedBannerCta => 'เปิดใช้งาน';

  @override
  String get notificationPromptBody =>
      'ความจำจะติดแน่นเมื่อทบทวนในจังหวะที่เหมาะสม เราจะเตือนเฉพาะเมื่อจำเป็น';

  @override
  String get notificationPromptBodyBookmark =>
      'เปิดการแจ้งเตือนเพื่อทบทวนเนื้อหาที่บันทึกไว้ตามตารางเวลาปกติ';

  @override
  String get notificationPromptBodyLearning =>
      'เปิดการแจ้งเตือน เราจะเตือนในเวลาที่เหมาะสมเพื่อเสริมสิ่งที่เพิ่งเรียน';

  @override
  String get notificationPromptCtaDismiss => 'ไว้ทีหลัง';

  @override
  String get notificationPromptCtaGrant => 'เปิดการแจ้งเตือน';

  @override
  String get notificationPromptTitle => 'จดจำสิ่งที่เรียนไว้ให้แม่น';

  @override
  String get notificationPromptTitleBookmark => 'อย่าลืมรายการที่บันทึกไว้';

  @override
  String get notificationPromptTitleLearning => 'ทบทวนขณะยังสดใหม่';

  @override
  String get offlineTranscription => 'ถอดเสียงบนอุปกรณ์';

  @override
  String get offlineTranscriptionSubtitle =>
      'ออฟไลน์ เป็นส่วนตัว ไม่ต้องลงชื่อเข้าใช้';

  @override
  String get ok => 'ตกลง';

  @override
  String get onboardingBack => 'ย้อนกลับ';

  @override
  String get onboardingContinue => 'ดำเนินการต่อ';

  @override
  String get onboardingExamCet => 'TestDaF';

  @override
  String get onboardingExamGaokao => 'Goethe-Zertifikat';

  @override
  String get onboardingExamIelts => 'DSD I/II';

  @override
  String get onboardingExamOther => 'อื่น ๆ';

  @override
  String get onboardingExamPrompt => 'คุณกำลังเตรียมสอบภาษาเยอรมันแบบใดอยู่?';

  @override
  String get onboardingExamTem => 'telc / ÖSD';

  @override
  String get onboardingExamToefl => 'DTZ (หลักสูตรบูรณาการ)';

  @override
  String get onboardingPermissionsHint =>
      'เพื่อประสบการณ์ที่ดีที่สุด เราจะขอสิทธิ์การเข้าถึงเหล่านี้';

  @override
  String get onboardingPermissionsLater =>
      'สิทธิ์ที่ปิดจะไม่ถูกขอในตอนนี้ คุณสามารถเปิดได้ภายหลังในการตั้งค่า';

  @override
  String get onboardingPermissionsMicrophone => 'ไมโครโฟน';

  @override
  String get onboardingPermissionsNotification => 'การแจ้งเตือน';

  @override
  String get onboardingPermissionsSpeech => 'การรู้จำเสียงพูด';

  @override
  String get onboardingQ1OptionContent => 'วิดีโอและพอดแคสต์';

  @override
  String get onboardingQ1OptionDaily => 'บทสนทนาในชีวิตประจำวัน';

  @override
  String get onboardingQ1OptionExam => 'เพื่อการสอบ';

  @override
  String get onboardingQ1OptionOther => 'อื่น ๆ';

  @override
  String get onboardingQ1OptionTravel => 'ท่องเที่ยวต่างประเทศ';

  @override
  String get onboardingQ1OptionWork => 'การทำงาน';

  @override
  String get onboardingQ1Prompt =>
      'เป้าหมายหลักของคุณในการพัฒนาการฟังและการพูดภาษาเยอรมันคืออะไร?';

  @override
  String get onboardingQ2Option10 => 'ประมาณ 10 นาที';

  @override
  String get onboardingQ2Option20 => 'ประมาณ 20 นาที';

  @override
  String get onboardingQ2Option30 => '30+ นาที';

  @override
  String get onboardingQ2Option5 => 'ประมาณ 5 นาที';

  @override
  String get onboardingQ2Prompt => 'คุณวางแผนจะฝึกวันละนานเท่าไร?';

  @override
  String get onboardingQ3OptionAiAssistant => 'ผู้ช่วย AI';

  @override
  String get onboardingQ3OptionAppStore => 'App Store';

  @override
  String get onboardingQ3OptionBilibili => 'Bilibili';

  @override
  String get onboardingQ3OptionFriend => 'เพื่อน';

  @override
  String get onboardingQ3OptionGithub => 'GitHub';

  @override
  String get onboardingQ3OptionOther => 'อื่น ๆ';

  @override
  String get onboardingQ3OptionReddit => 'Reddit';

  @override
  String get onboardingQ3OptionSearchEngine => 'เครื่องมือค้นหา';

  @override
  String get onboardingQ3OptionShortVideo => 'วิดีโอสั้น';

  @override
  String get onboardingQ3OptionTeacherSchool => 'ครูหรือโรงเรียน';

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
      'ไม่บังคับ (สูงสุด 50 ตัวอักษร): คุณรู้จักเราจากไหน?';

  @override
  String get onboardingQ3Prompt => 'คุณรู้จักเราจากไหน?';

  @override
  String get onboardingStart => 'เริ่มฝึก';

  @override
  String get onboardingSummaryAnswersTitle => 'ตัวเลือกของคุณ';

  @override
  String get onboardingSummaryDailyLabel => 'การฝึกทุกวัน';

  @override
  String get onboardingSummaryEdit => 'แก้ไข';

  @override
  String get onboardingSummaryExamLabel => 'การสอบ';

  @override
  String get onboardingSummaryEyebrow => 'รู้หรือไม่?';

  @override
  String get onboardingSummaryGoalLabel => 'เป้าหมาย';

  @override
  String get onboardingSummaryHeadline =>
      'การพัฒนาการฟังและการพูดภาษาเยอรมัน\nไม่ใช่การฝึกด้วยสื่อมากขึ้น\nแต่คือการฝึกให้ลึกซึ้งยิ่งขึ้น';

  @override
  String get onboardingSummaryPoint1 => 'ฝึกด้วยเสียงที่เหมาะกับระดับของคุณ';

  @override
  String get onboardingSummaryPoint2 =>
      'เข้าใจสิ่งที่ได้ยินเป็นกลุ่มคำ และเชี่ยวชาญคำศัพท์ในบริบท';

  @override
  String get onboardingSummaryPoint3 =>
      'พัฒนาความคุ้นเคยกับภาษาเยอรมันอย่างเป็นธรรมชาติผ่านการฟังอย่างใกล้ชิดและฝึกซ้ำอย่างต่อเนื่อง';

  @override
  String get onboardingSummaryPoint4 =>
      'ฝึกพูดผ่านการเล่าเรื่องซ้ำ และเปลี่ยนสิ่งที่ได้ยินให้เป็นสิ่งที่คุณพูดได้';

  @override
  String get onboardingSummarySourceLabel => 'แหล่งที่มา';

  @override
  String get outputWordsShort => 'เอาต์พุต';

  @override
  String overdueDays(int count) {
    return 'เลยกำหนด $count วัน';
  }

  @override
  String overdueHours(int count) {
    return 'เลยกำหนด $count ชม.';
  }

  @override
  String get overwrite => 'เขียนทับ';

  @override
  String get overwriteExistingSubtitle => 'เขียนทับคำบรรยายที่มีอยู่หรือไม่?';

  @override
  String get overwriteExistingSubtitleMessage =>
      'การดำเนินการนี้จะแทนที่คำบรรยายปัจจุบัน ดำเนินการต่อหรือไม่?';

  @override
  String get pasteAudioLink => 'วางลิงก์';

  @override
  String get pause => 'หยุดชั่วคราว';

  @override
  String get pauseInterval => 'ช่วงพัก';

  @override
  String get pauseLearning => 'หยุดชั่วคราว';

  @override
  String get pauseLearningConfirmMessage =>
      'ระบบจะหยุดกำหนดการทบทวนสำหรับเสียงนี้ คุณสามารถเรียนต่อได้ทุกเมื่อ';

  @override
  String get pauseLearningConfirmTitle => 'หยุดการเรียนชั่วคราวหรือไม่?';

  @override
  String get pauseModeFixed => 'คงที่';

  @override
  String get pauseModeMultiplier => 'ตัวคูณ';

  @override
  String get pauseModeSmart => 'อัตโนมัติ';

  @override
  String get pauseMultiplier => 'ตัวคูณ';

  @override
  String get pausedChipLabel => 'หยุดชั่วคราว';

  @override
  String get pdfAppendixTitle => 'ภาคผนวก · การวิเคราะห์ประโยค';

  @override
  String pdfExportFailed(String error) {
    return 'ส่งออก PDF ไม่สำเร็จ: $error';
  }

  @override
  String get pdfExportReminderConfirm => 'เข้าใจแล้ว';

  @override
  String get pdfExportReminderMessage =>
      'เราแนะนำให้ส่งออก PDF หลังจากเรียนจบรอบแรก\n\nการฟังทีละประโยค การฟังซ้ำ และการฟังโดยไม่มีคำบรรยายช่วยให้คุณเชี่ยวชาญสิ่งที่ได้ยิน และ PDF จะรวบรวมคำแปลและการวิเคราะห์ของประโยคที่บันทึกไว้ รวมถึงคำที่บันทึกไว้สำหรับการทบทวนในภายหลัง';

  @override
  String get pdfExportReminderTitle => 'PDF คือบันทึกทบทวนของคุณ';

  @override
  String get pdfExporting => 'กำลังสร้าง PDF…';

  @override
  String pdfMetaDuration(String duration) {
    return 'ระยะเวลา $duration';
  }

  @override
  String pdfMetaSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ประโยค',
      one: '1 ประโยค',
    );
    return '$_temp0';
  }

  @override
  String pdfMetaWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คำ',
      one: '1 คำ',
    );
    return '$_temp0';
  }

  @override
  String get pdfOptionAnalysis => 'การวิเคราะห์ประโยคสำคัญ';

  @override
  String get pdfOptionTranslation => 'คำแปลของประโยคที่บันทึกไว้';

  @override
  String get pdfOptionVocab => 'ความหมายของคำที่บันทึกไว้';

  @override
  String get pdfPreviewTitle => 'ตัวอย่างก่อนส่งออก';

  @override
  String get pdfShare => 'แชร์';

  @override
  String get permanentlyDeleteAudio => 'ลบเสียงอย่างถาวร';

  @override
  String get permanentlyDeleteAudioHint => 'นำเสียงออกจากทุกคอลเลกชัน';

  @override
  String permanentlyDeleteBatch(int count) {
    return 'ลบเสียง $count รายการอย่างถาวร';
  }

  @override
  String get permanentlyDeleteBatchHint => 'นำเสียงออกจากทุกคอลเลกชัน';

  @override
  String get pickAudioFileFailed => 'เลือกไฟล์เสียงไม่สำเร็จ';

  @override
  String get pickTranscriptFileFailed => 'เลือกไฟล์คำบรรยายไม่สำเร็จ';

  @override
  String get pinAudio => 'ปักหมุดไว้ด้านบน';

  @override
  String get pinCollection => 'ปักหมุดไว้ด้านบน';

  @override
  String get play => 'เล่น';

  @override
  String get playSentence => 'เล่นประโยค';

  @override
  String get playbackFailedMessage => 'โปรดลองอีกครั้งในภายหลัง';

  @override
  String get playbackFailedTitle => 'เล่นไม่สำเร็จ';

  @override
  String get playbackMode => 'โหมดเล่น';

  @override
  String get playbackSection => 'การเล่น';

  @override
  String get playbackSettings => 'การตั้งค่าการเล่น';

  @override
  String get playbackSpeed => 'ความเร็วการเล่น';

  @override
  String get playbackSpeedDragHint => 'เลื่อนซ้ายหรือขวา · ปล่อยเพื่อใช้งาน';

  @override
  String get player => 'เครื่องเล่น';

  @override
  String get playing => 'ล่าสุด';

  @override
  String podcastAlreadySubscribed(String name) {
    return 'สมัครรับแล้ว — ดูคอลเลกชัน \"$name\"';
  }

  @override
  String get podcastAppleLink => 'Apple Podcasts';

  @override
  String get podcastAudioType => 'ประเภทเสียง';

  @override
  String get podcastAuthor => 'ผู้จัดรายการ';

  @override
  String get podcastCollectionBadge => 'พอดแคสต์';

  @override
  String get podcastDetails => 'รายละเอียด';

  @override
  String get podcastEnclosureUrl => 'URL เสียง';

  @override
  String get podcastEnrollNeededMessage =>
      'เพิ่มพอดแคสต์นี้ไปยังคอลเลกชันของฉัน แล้วคุณจะสามารถดาวน์โหลดและเรียนตอนนี้ได้';

  @override
  String get podcastEnrollNeededTitle => 'เพิ่มพอดแคสต์ก่อน';

  @override
  String get podcastEpisodeGuid => 'GUID';

  @override
  String get podcastEpisodeMeta => 'ข้อมูลตอน';

  @override
  String get podcastFeedBlocked =>
      'แหล่งพอดแคสต์นี้กำลังบล็อกการเข้าถึงอัตโนมัติบนเครือข่ายปัจจุบัน ลองอีกครั้งภายหลังหรือสลับไปใช้เครือข่ายอื่น';

  @override
  String get podcastFeedInfo => 'ข้อมูลฟีด';

  @override
  String get podcastFeedUrl => 'URL ของ RSS';

  @override
  String podcastLastRefreshed(String time) {
    return 'รีเฟรชล่าสุด: $time';
  }

  @override
  String get podcastOpenLinkFailed => 'ไม่สามารถเปิดลิงก์ได้';

  @override
  String get podcastOriginalLink => 'ลิงก์';

  @override
  String get podcastPreviewAppleFailed =>
      'ไม่สามารถจดจำลิงก์ Apple Podcast ได้ เครือข่ายปัจจุบันอาจเข้าถึงบริการค้นหาพอดแคสต์ของ Apple ไม่ได้ ลองอีกครั้งภายหลังหรือสลับเครือข่าย';

  @override
  String get podcastPreviewEmpty => 'ยังไม่พบตอน';

  @override
  String get podcastPreviewNetworkFailed =>
      'ไม่สามารถดึงเนื้อหาพอดแคสต์ได้ Apple Podcasts หรือฟีด RSS บางรายการอาจใช้งานไม่ได้บนเครือข่ายปัจจุบัน ลองอีกครั้งภายหลังหรือสลับเครือข่าย';

  @override
  String get podcastPreviewParseFailed =>
      'ไม่รองรับรูปแบบฟีดพอดแคสต์นี้ จึงไม่สามารถอ่านรายการตอนได้';

  @override
  String get podcastPreviewSubscribeFailed =>
      'เพิ่มไม่สำเร็จ ฟีด RSS บางรายการหรือ Apple Podcasts อาจใช้งานไม่ได้บนเครือข่ายปัจจุบัน ลองอีกครั้งภายหลังหรือสลับเครือข่าย';

  @override
  String podcastRefreshFailed(String error) {
    return 'รีเฟรชไม่สำเร็จ: $error';
  }

  @override
  String get podcastRefreshFeed => 'รีเฟรชฟีด';

  @override
  String get podcastSearchEmpty => 'ไม่พบพอดแคสต์';

  @override
  String get podcastSearchFailed => 'ค้นหาล้มเหลว โปรดลองอีกครั้ง';

  @override
  String get podcastSearchHint => 'ค้นหาพอดแคสต์หรือวางลิงก์';

  @override
  String get podcastShowLess => 'น้อยลง';

  @override
  String get podcastShowMore => 'เพิ่มเติม';

  @override
  String get podcastSignInRequiredMessage =>
      'เข้าสู่ระบบเพื่อเพิ่มพอดแคสต์ที่คัดสรรไปยังคอลเลกชันของฉัน และเรียนตอนใหม่ ๆ ต่อไป';

  @override
  String podcastSubscribeFailed(String error) {
    return 'สมัครรับไม่สำเร็จ: $error';
  }

  @override
  String get podcastSubscribeThisLink => 'สมัครรับลิงก์นี้';

  @override
  String get podcastSubscribing => 'กำลังดึงฟีดพอดแคสต์…';

  @override
  String get podcastTitle => 'ชื่อเรื่อง';

  @override
  String get podcastTranscriptReminderConfirm => 'เข้าใจแล้ว';

  @override
  String get podcastTranscriptReminderMessage =>
      'คำบรรยายที่พอดแคสต์จัดให้มีคุณภาพแตกต่างกันและอาจไม่ตรงกับเสียง หากไม่ถูกต้อง คุณสามารถใช้การถอดเสียงบนคลาวด์เพื่อสร้างคำบรรยายแทนได้.';

  @override
  String get podcastTranscriptReminderTitle => 'คำบรรยายพอดแคสต์อาจไม่ถูกต้อง';

  @override
  String get podcastUnsubscribe => 'ยกเลิกการสมัครรับ';

  @override
  String get podcastUnsubscribeConfirmMessage =>
      'ตอนทั้งหมดและไฟล์เสียงที่ดาวน์โหลดในคอลเลกชันนี้จะถูกลบ';

  @override
  String podcastUnsubscribeConfirmTitle(String name) {
    return 'ยกเลิกการสมัครรับจาก $name?';
  }

  @override
  String get podcastUrlHint =>
      'https://podcasts.apple.com/... หรือ https://…/feed.xml';

  @override
  String get podcastUrlLabel => 'URL ของ Apple Podcasts หรือ RSS';

  @override
  String get practiceAddMark => 'ทำเครื่องหมายอีกครั้ง';

  @override
  String get practiceAgain => 'ฝึกอีกครั้ง';

  @override
  String get practiceControlModeAuto => 'อัตโนมัติ';

  @override
  String get practiceControlModeManual => 'กำหนดเอง';

  @override
  String get practiceRemoveMark => 'ยกเลิกการทำเครื่องหมาย';

  @override
  String get premiumActive => 'คุณอยู่ในแพ็กเกจ Premium แล้ว';

  @override
  String get premiumAlreadyEntitledSyncFailed =>
      'พบการสมัครสมาชิกที่ใช้งานอยู่ แต่การซิงก์ล้มเหลว แตะกู้คืนการซื้อที่มุมขวาบน';

  @override
  String get premiumBenefitAiAssistant => 'ผู้ช่วย AI สนทนา';

  @override
  String get premiumBenefitAnalysis => 'การวิเคราะห์ประโยคด้วย AI';

  @override
  String get premiumBenefitPrioritySupport => 'บริการช่วยเหลือแบบเร่งด่วน';

  @override
  String get premiumBenefitRetellReview => 'การประเมินการเล่าใหม่ด้วย AI';

  @override
  String get premiumBenefitSenseGroups => 'การแบ่งกลุ่มประโยคด้วย AI';

  @override
  String get premiumBenefitTranscription => 'การสร้างคำบรรยายด้วย AI';

  @override
  String get premiumBenefitTranslation => 'การแปลด้วย AI';

  @override
  String get premiumBenefitWordAnalysis => 'การอธิบายคำศัพท์ด้วย AI';

  @override
  String get premiumBuyOneYear => 'ซื้อหนึ่งปี';

  @override
  String get premiumCheckingEntitlement =>
      'กำลังตรวจสอบสถานะการเป็นสมาชิกของคุณ…';

  @override
  String get premiumCurrentPlan => 'แพ็กเกจปัจจุบัน';

  @override
  String get premiumEntitlementCheckFailed =>
      'เราไม่สามารถยืนยันสถานะการเป็นสมาชิกของคุณได้ โปรดลองอีกครั้งก่อนซื้อ';

  @override
  String get premiumEntitlementUpdated => 'อัปเดตสถานะการเป็นสมาชิกของคุณแล้ว';

  @override
  String get premiumEntryBadgeActive => 'พรีเมียม';

  @override
  String get premiumEntryBadgeUpgrade => 'อัปเกรด';

  @override
  String get premiumEntryTitle => 'การสมัครสมาชิก';

  @override
  String premiumExpiresOn(String date) {
    return 'หมดอายุวันที่ $date';
  }

  @override
  String premiumIntroFirstMonth(String price) {
    return 'เดือนแรก $price';
  }

  @override
  String premiumIntroFirstYear(String price) {
    return 'ปีแรก $price';
  }

  @override
  String get premiumLifetimeAccessNote => 'เข้าถึงได้ตลอดชีพ ไม่ต้องต่ออายุ';

  @override
  String get premiumLoginRequired => 'โปรดลงชื่อเข้าใช้ก่อนสมัครสมาชิก';

  @override
  String get premiumManage => 'จัดการการสมัครสมาชิก';

  @override
  String get premiumNoPlans =>
      'ขณะนี้ไม่มีแพ็กเกจให้เลือก โปรดลองอีกครั้งในภายหลัง';

  @override
  String get premiumOfferPeriodMonth => 'เดือน';

  @override
  String get premiumOfferPeriodYear => 'ปี';

  @override
  String premiumOfferThen(String intro, String renewal) {
    return '$intro, จากนั้น $renewal';
  }

  @override
  String get premiumOneTimeYearAccess =>
      'จ่ายครั้งเดียว ใช้ได้ 1 ปี ไม่ต่ออายุอัตโนมัติ';

  @override
  String premiumPerMonthEquivalent(String price) {
    return '≈ $price/เดือน';
  }

  @override
  String get premiumPeriodLifetime => 'ตลอดชีพ';

  @override
  String get premiumPeriodMonthly => 'รายเดือน';

  @override
  String get premiumPeriodYearly => 'รายปี';

  @override
  String get premiumPeriodYearlyOneTime => '1 ปี · ซื้อครั้งเดียว';

  @override
  String get premiumPlanGeneric => 'สมาชิก';

  @override
  String get premiumPlanLifetime => 'สมาชิกตลอดชีพ';

  @override
  String get premiumPlanMonthly => 'สมาชิกรายเดือน';

  @override
  String get premiumPlanYearly => 'สมาชิกรายปี';

  @override
  String get premiumPlanYearlyOneTime => 'สมาชิกหนึ่งปี';

  @override
  String get premiumPriceSuffixFirstMonth => '/เดือนแรก';

  @override
  String get premiumPriceSuffixFirstYear => '/ปีแรก';

  @override
  String get premiumPriceSuffixLifetime => 'ครั้งเดียว';

  @override
  String get premiumPriceSuffixMonth => '/เดือน';

  @override
  String get premiumPriceSuffixYear => '/ปี';

  @override
  String get premiumPrivacyShort => 'ความเป็นส่วนตัว';

  @override
  String get premiumPurchaseFailed => 'การซื้อไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get premiumPurchaseLoginRequired => 'โปรดลงชื่อเข้าใช้ก่อนซื้อ';

  @override
  String get premiumPurchasePendingSync =>
      'ซื้อสำเร็จ กำลังซิงก์การเป็นสมาชิกของคุณและจะเปิดใช้งานในไม่ช้า';

  @override
  String get premiumRefresh => 'รีเฟรช';

  @override
  String get premiumRefreshStatus => 'รีเฟรชสถานะ Premium';

  @override
  String premiumRenewalPricePerMonth(String price) {
    return '$price/เดือน';
  }

  @override
  String premiumRenewalPricePerPeriod(String price) {
    return '$price';
  }

  @override
  String premiumRenewalPricePerYear(String price) {
    return '$price/ปี';
  }

  @override
  String premiumRenewsOn(String date) {
    return 'ต่ออายุวันที่ $date';
  }

  @override
  String get premiumRestore => 'กู้คืนการซื้อ';

  @override
  String get premiumRestoreAccountMismatch =>
      'การสมัครสมาชิกนี้เชื่อมโยงกับบัญชี Echo Loop อื่น โปรดลงชื่อเข้าใช้บัญชีเดิมแล้วลองอีกครั้ง';

  @override
  String get premiumRestoreLoginRequired =>
      'โปรดลงชื่อเข้าใช้ก่อนกู้คืนการซื้อ';

  @override
  String get premiumRestoreNone => 'ไม่พบรายการซื้อที่ต้องการกู้คืน';

  @override
  String get premiumRestored => 'กู้คืนการซื้อแล้ว';

  @override
  String premiumSavePercent(int percent) {
    return 'ประหยัด $percent%';
  }

  @override
  String premiumSpecialOfferIntro(String intro, String renewal) {
    return 'ข้อเสนอพิเศษช่วงแรก: $intro, จากนั้น $renewal';
  }

  @override
  String premiumSpecialOfferPercent(int percent, String period) {
    return 'ข้อเสนอพิเศษช่วงแรก: ลด $percent% สำหรับ$periodแรก';
  }

  @override
  String premiumStartTrial(int days) {
    return 'เริ่มทดลองใช้ฟรี $days วัน';
  }

  @override
  String get premiumStatusActive => 'ใช้งานอยู่';

  @override
  String get premiumStatusExpiring => 'ใกล้หมดอายุ';

  @override
  String get premiumStatusFixedTerm => 'ซื้อครั้งเดียว';

  @override
  String get premiumStatusLifetime => 'ตลอดชีพ';

  @override
  String get premiumSubscribe => 'สมัครสมาชิก';

  @override
  String get premiumTagline => 'เครื่องมือ AI ช่วยเสริมการเรียนของคุณ';

  @override
  String get premiumTermsShort => 'ข้อกำหนด';

  @override
  String get premiumTitle => 'Echo Loop Premium';

  @override
  String premiumTryFreeThen(int days, String renewal) {
    return 'ทดลองใช้ฟรี $days วัน จากนั้น $renewal';
  }

  @override
  String get premiumUnavailableOnPlatform =>
      'การสมัครสมาชิกยังไม่พร้อมใช้งานบนแพลตฟอร์มนี้';

  @override
  String get premiumUseStoreCheckout => 'ดำเนินการต่อด้วยการชำระเงินผ่านสโตร์';

  @override
  String get premiumUseWebCheckoutFallback =>
      'ชำระเงินผ่านสโตร์ไม่ได้? ใช้ชำระเงินผ่านเว็บ';

  @override
  String premiumValidUntil(String date) {
    return 'ใช้ได้ถึง $date';
  }

  @override
  String get premiumWebCheckoutCta => 'ดำเนินการต่อเพื่อชำระเงินอย่างปลอดภัย';

  @override
  String get premiumWebOpenFailed =>
      'ไม่สามารถเปิดหน้าชำระเงินได้ โปรดลองอีกครั้ง';

  @override
  String get premiumWebVerifying => 'กำลังรอการยืนยันการชำระเงิน…';

  @override
  String get previousSentence => 'ประโยคก่อนหน้า';

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get privacyPolicyLocalNote =>
      'Echo Loop ฉบับภาษาเยอรมันเป็นไคลเอนต์การเรียนที่เก็บข้อมูลในเครื่องก่อน: ประโยคที่บันทึกไว้ คำที่เขียนผิด ความคืบหน้าการเรียน และประวัติคำบรรยาย เก็บอยู่ในฐานข้อมูลบนเครื่อง\n\nเมื่อใช้การถอดเสียงบนคลาวด์ คำอธิบาย AI และฟีเจอร์อื่น ๆ ไฟล์เสียงหรือข้อความที่เกี่ยวข้องจะถูกส่งไปยังที่อยู่บริการที่คุณตั้งค่าไว้ใน Settings เพื่อประมวลผล\n\nโค้ดที่ fork นี้แก้ไขเปิดเผยในรีโปนี้ นโยบายความเป็นส่วนตัวของ upstream ครอบคลุมฟีเจอร์เดิม ส่วนการประมวลผลที่เพิ่มโดย fork ให้ยึดตามโค้ด';

  @override
  String get privacyPolicyUpstreamAction =>
      'ดูนโยบายความเป็นส่วนตัวของ upstream';

  @override
  String processingFileOf(int current, int total) {
    return 'กำลังประมวลผล $current จาก $total...';
  }

  @override
  String get profile => 'โปรไฟล์';

  @override
  String get profileAvatar => 'รูปโปรไฟล์';

  @override
  String get profileChangeAvatar => 'เปลี่ยนรูปโปรไฟล์';

  @override
  String get profileCropTitle => 'ครอปรูปโปรไฟล์';

  @override
  String get profileImageUnsupported =>
      'ไม่สามารถใช้รูปนี้ได้ ลองใช้รูป JPEG, PNG หรือ WebP';

  @override
  String get profileLoadFailed => 'โหลดโปรไฟล์ไม่สำเร็จ แตะเพื่อลองอีกครั้ง';

  @override
  String get profileNickname => 'ชื่อเล่น';

  @override
  String get profileNicknameEmpty => 'ชื่อเล่นห้ามว่าง';

  @override
  String get profileNicknameHint => '1–30 ตัวอักษร';

  @override
  String get profileNicknameInvalid =>
      'ชื่อเล่นต้องไม่มีอักขระขึ้นบรรทัดใหม่หรืออักขระควบคุม';

  @override
  String get profileNicknameTooLong => 'ชื่อเล่นต้องไม่เกิน 30 ตัวอักษร';

  @override
  String get profileRemoveAvatar => 'ลบรูปโปรไฟล์';

  @override
  String get profileSaveFailed => 'บันทึกโปรไฟล์ไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get profileSection => 'โปรไฟล์';

  @override
  String get pronunciationPlay => 'ฟังการออกเสียง';

  @override
  String get pronunciationSignInRequiredMessage =>
      'โปรดเข้าสู่ระบบเพื่อเล่นเสียงคำหรือประโยค';

  @override
  String get pronunciationSignInRequiredTitle => 'เข้าสู่ระบบเพื่อเล่นเสียง';

  @override
  String publishedOn(String date) {
    return 'เผยแพร่ $date';
  }

  @override
  String get rateUs => 'ให้คะแนนเรา';

  @override
  String readyToReview(int count) {
    return 'พร้อมทบทวน ($count)';
  }

  @override
  String recentCompletions(int count) {
    return 'งานที่เพิ่งเสร็จสิ้น ($count)';
  }

  @override
  String get recommendedForYou => 'แนะนำสำหรับคุณ';

  @override
  String get recycleBinClearAll => 'ล้างทั้งหมด';

  @override
  String recycleBinClearAllConfirm(int count) {
    return 'ลบทั้ง $count รายการอย่างถาวรหรือไม่? การดำเนินการนี้ไม่สามารถเลิกทำได้';
  }

  @override
  String get recycleBinEmpty => 'ไม่มีรายการที่ลบ';

  @override
  String recycleBinItemCount(int count) {
    return '$count รายการ';
  }

  @override
  String get recycleBinSortTimeAsc => 'ลบเก่าสุด';

  @override
  String get recycleBinSortTimeDesc => 'ลบล่าสุด';

  @override
  String get recycleBinTitle => 'ถังขยะ';

  @override
  String get redo => 'ทำซ้ำ';

  @override
  String get releaseNotesTitle => 'มีอะไรใหม่';

  @override
  String get reminderSettings => 'แจ้งเตือนการทบทวน';

  @override
  String get removeBookmark => 'ลบบุ๊กมาร์ก';

  @override
  String get removeCommunityConfirmConfirm => 'นำออก';

  @override
  String get removeCommunityConfirmMessage =>
      'ไฟล์สื่อ คำบรรยายของไฟล์เหล่านั้น และบันทึกการเรียนรู้ทั้งหมดในคอลเลกชันนี้จะถูกลบ ไม่สามารถย้อนกลับได้';

  @override
  String removeCommunityConfirmTitle(String name) {
    return 'นำออก \"$name\"?';
  }

  @override
  String get removeFile => 'นำออก';

  @override
  String get removeFromCollection => 'นำออกจากคอลเลกชัน';

  @override
  String removeFromCollectionBatch(int count) {
    return 'นำ $count ออกจากคอลเลกชัน';
  }

  @override
  String get removeFromCollectionBatchHint =>
      'นำออกจากคอลเลกชันนี้เท่านั้น; ไฟล์เสียงจะยังคงอยู่';

  @override
  String removeFromCollectionConfirm(String name) {
    return 'นำ \"$name\" ออกจากคอลเลกชันนี้หรือไม่?';
  }

  @override
  String get removeFromMyCollections => 'นำออกจากคอลเลกชันของฉัน';

  @override
  String get renameAudio => 'เปลี่ยนชื่อ';

  @override
  String get renameCollection => 'เปลี่ยนชื่อ';

  @override
  String get repeatCount => 'จำนวนครั้งที่ทำซ้ำ';

  @override
  String get replace => 'แทนที่';

  @override
  String get replaceTranscriptMessage =>
      'มีไฟล์คำบรรยายอยู่แล้ว ต้องการแทนที่หรือไม่?';

  @override
  String get replaceTranscriptTitle => 'แทนที่คำบรรยาย';

  @override
  String get resetLearningProgress => 'รีเซ็ตความคืบหน้า';

  @override
  String resetLearningProgressConfirmMessage(String name) {
    return 'การดำเนินการนี้จะล้างความคืบหน้าการเรียนทั้งหมดสำหรับ \"$name\" และไม่สามารถย้อนกลับได้';
  }

  @override
  String get resetLearningProgressConfirmTitle =>
      'รีเซ็ตความคืบหน้าการเรียนหรือไม่?';

  @override
  String get resetLearningProgressDone => 'รีเซ็ตความคืบหน้าการเรียนแล้ว';

  @override
  String get resetNewUserGuide => 'รีเซ็ตคำแนะนำผู้ใช้ใหม่';

  @override
  String get resetNewUserGuideDone => 'รีเซ็ตคำแนะนำผู้ใช้ใหม่แล้ว';

  @override
  String get resetOnboarding => 'รีเซ็ตแบบสำรวจเริ่มต้นใช้งาน';

  @override
  String get resetOnboardingDone =>
      'รีเซ็ตการเริ่มต้นใช้งานแล้ว โปรดรีสตาร์ทแอปเพื่อทำแบบสำรวจอีกครั้ง';

  @override
  String get restoreData => 'กู้คืน';

  @override
  String restoreFailed(String error) {
    return 'การกู้คืนล้มเหลว: $error';
  }

  @override
  String get restoreOverwriteAction => 'เขียนทับและกู้คืน';

  @override
  String get restoreOverwriteMessage =>
      'การดำเนินการนี้จะเขียนทับข้อมูลการเรียนรู้ การตั้งค่า ไฟล์เสียง คำบรรยาย และพจนานุกรมบนอุปกรณ์นี้ ไม่สามารถยกเลิกได้';

  @override
  String get restoreOverwriteTitle => 'เขียนทับและกู้คืนข้อมูลทั้งหมด?';

  @override
  String get resumeFromSentenceStartDisabledDescription =>
      'เมื่อเล่นประโยคปัจจุบันซ้ำ จะเล่นต่อจากจุดที่คุณหยุด';

  @override
  String get resumeFromSentenceStartEnabledDescription =>
      'เมื่อเล่นประโยคปัจจุบันซ้ำ จะเริ่มเล่นตั้งแต่ต้นประโยค';

  @override
  String get resumeFromSentenceStartTitle => 'เล่นซ้ำตั้งแต่ต้นประโยค';

  @override
  String get resumeLearning => 'เรียนต่อ';

  @override
  String get retellAiReviewAudioPreparationError =>
      'ไม่สามารถเตรียมการบันทึกเสียงสำหรับการตรวจสอบโดย AI ได้';

  @override
  String get retellAiReviewAudioTooLarge =>
      'การบันทึกเสียงที่เตรียมไว้มีขนาดเกินขีดจำกัด 2 MB';

  @override
  String get retellAiReviewCorrectionTypeCase => 'การก';

  @override
  String get retellAiReviewCorrectionTypeCohesion => 'ความเชื่อมโยง';

  @override
  String get retellAiReviewCorrectionTypeGender => 'เพศของคำนาม';

  @override
  String get retellAiReviewCorrectionTypeGrammar => 'ไวยากรณ์';

  @override
  String get retellAiReviewCorrectionTypePhrasing => 'การเรียบเรียงคำ';

  @override
  String get retellAiReviewCorrectionTypePreposition => 'คำบุพบท';

  @override
  String get retellAiReviewCorrectionTypeRedundancy => 'คำฟุ่มเฟือย';

  @override
  String get retellAiReviewCorrectionTypeWordChoice => 'การเลือกใช้คำ';

  @override
  String get retellAiReviewCorrectionTypeWordOrder => 'ลำดับคำ';

  @override
  String get retellAiReviewCorrections => 'การแก้ไขสำนวน';

  @override
  String get retellAiReviewError =>
      'การตรวจสอบโดย AI ไม่เสร็จสมบูรณ์ โปรดลองอีกครั้ง';

  @override
  String get retellAiReviewEvaluating => 'กำลังประเมิน…';

  @override
  String get retellAiReviewGenerating => 'กำลังสร้าง…';

  @override
  String get retellAiReviewKeyPoints => 'การครอบคลุมประเด็นสำคัญ';

  @override
  String get retellAiReviewLabelOriginal => 'ต้นฉบับ';

  @override
  String get retellAiReviewLabelTip => 'เคล็ดลับ';

  @override
  String get retellAiReviewLabelYouSaid => 'คุณพูดว่า';

  @override
  String get retellAiReviewPlayRecording => 'เล่นการบันทึกเสียง';

  @override
  String get retellAiReviewRetry => 'ลองใหม่';

  @override
  String get retellAiReviewSignInRequiredMessage =>
      'การตรวจสอบการเล่าใหม่โดย AI ใช้บริการ AI บนคลาวด์ ลงชื่อเข้าใช้เพื่อรับข้อเสนอแนะเกี่ยวกับการเล่าใหม่ของคุณ';

  @override
  String get retellAiReviewSignInRequiredTitle =>
      'ลงชื่อเข้าใช้เพื่อใช้การตรวจสอบการเล่าใหม่โดย AI';

  @override
  String get retellAiReviewStatusAdded => 'เพิ่มเติม';

  @override
  String get retellAiReviewStatusCovered => 'ครอบคลุมแล้ว';

  @override
  String get retellAiReviewStatusDistorted => 'บิดเบือน';

  @override
  String get retellAiReviewStatusMissed => 'พลาด';

  @override
  String get retellAiReviewStatusPartial => 'บางส่วน';

  @override
  String get retellAiReviewStopRecording => 'หยุดการบันทึกเสียง';

  @override
  String get retellAiReviewSuggestion => 'ข้อเสนอแนะ';

  @override
  String get retellAiReviewTitle => 'การตรวจสอบการเล่าใหม่โดย AI';

  @override
  String get retellAiReviewTooltip => 'การตรวจสอบโดย AI';

  @override
  String get retellAutoPlaybackEnable => 'เปิดใช้งาน';

  @override
  String get retellAutoPlaybackKeepOff => 'ไม่ใช่ตอนนี้';

  @override
  String get retellAutoPlaybackPromptMessage =>
      'เมื่อเปิดใช้งาน เสียงบันทึกของคุณจะเล่นอัตโนมัติหลังการเล่าใหม่แต่ละครั้ง เพื่อให้คุณตรวจสอบการออกเสียงได้ทันที คุณสามารถเปลี่ยนได้ทุกเมื่อในการตั้งค่า';

  @override
  String get retellAutoPlaybackPromptTitle =>
      'เล่นเสียงบันทึกของคุณอัตโนมัติหลังเล่าใหม่หรือไม่?';

  @override
  String get retellBriefingSentenceLevel => 'ทีละประโยค';

  @override
  String get retellBriefingSubtitle =>
      'เริ่มเล่าได้เลย หรือแตะเล่นเพื่อฟังก่อน';

  @override
  String get retellBriefingTitle => 'ฟังแล้วเล่าใหม่';

  @override
  String get retellCompleteFreePlay => 'ฝึกเสร็จสิ้น';

  @override
  String get retellCompleteTitle => 'ฟังแล้วเล่าใหม่เสร็จสิ้น';

  @override
  String get retellDisplayHide => 'ซ่อน';

  @override
  String get retellDisplayHideAll => 'ซ่อน';

  @override
  String get retellDisplayKeywordsOnly => 'บางส่วน';

  @override
  String get retellDisplayOriginal => 'ต้นฉบับ';

  @override
  String get retellDisplayShow => 'แสดง';

  @override
  String get retellDisplayShowAll => 'แสดง';

  @override
  String get retellDisplayTranslation => 'คำแปล';

  @override
  String get retellExitConfirmMessage =>
      'ความคืบหน้าของช่วงปัจจุบันจะถูกบันทึกไว้';

  @override
  String get retellExitConfirmTitle => 'ออกจากฟังแล้วเล่าใหม่?';

  @override
  String get retellKeywordMethod => 'คำที่แสดง';

  @override
  String get retellKeywordMethodAi => 'AI';

  @override
  String get retellKeywordMethodAiComingSoon => 'เร็ว ๆ นี้';

  @override
  String get retellKeywordMethodOff => 'ปิด';

  @override
  String get retellKeywordMethodRandom => 'สุ่ม';

  @override
  String get retellKeywordRatio => 'คำที่แสดง';

  @override
  String get retellListeningPhase => 'ฟังอย่างตั้งใจ...';

  @override
  String retellParagraphDuration(String duration) {
    return '$duration วินาที';
  }

  @override
  String retellParagraphProgress(int current, int total) {
    return 'ช่วง $current/$total';
  }

  @override
  String retellPassInfo(int count) {
    return 'ฝึกแล้ว $count ครั้ง';
  }

  @override
  String get retellPauseMode => 'หยุดพักระหว่างช่วง';

  @override
  String get retellPracticeAgain => 'ฝึกอีกครั้ง';

  @override
  String get retellPreListenHint => 'แตะเล่นเพื่อฟัง หรือเริ่มเล่าทันที';

  @override
  String get retellPromptLanguage => 'เล่าใหม่ด้วย';

  @override
  String get retellPromptLanguageOriginal => 'ภาษาเยอรมัน';

  @override
  String get retellPromptLanguageTranslation => 'คำแปล';

  @override
  String get retellPromptLanguageTranslationDesc =>
      'แสดงคำแปล AI แทนข้อความภาษาเยอรมัน เพื่อให้คุณเล่าเป็นภาษาเยอรมันจากคำแปล';

  @override
  String get retellRatingSubtitle =>
      'เมื่อปิด คุณยังเล่นไฟล์บันทึกได้ แต่จะไม่แสดงคะแนน';

  @override
  String get retellRatingToggle => 'แสดงคะแนนหลังเล่าเรื่องแต่ละครั้ง';

  @override
  String get retellRepeatCount => 'ทำซ้ำต่อช่วง';

  @override
  String get retellSettingsTitle => 'ตั้งค่าการเล่าใหม่';

  @override
  String get retellSkip => 'ข้าม';

  @override
  String get retellSkippedSuffix => 'ข้ามแล้ว';

  @override
  String get retellTitle => 'ฟังแล้วเล่าใหม่';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get exportCancelled => 'ยกเลิกการส่งออกแล้ว';

  @override
  String get retryDownload => 'ลองใหม่';

  @override
  String get retryTranscription => 'ลองอีกครั้ง';

  @override
  String get review => 'ทบทวน';

  @override
  String get reviewBlindListenDesc => 'ฟังซ้ำเพื่อดูว่าความเข้าใจดีขึ้นแค่ไหน';

  @override
  String get reviewBriefingTipDifficultPractice =>
      'ฟังทั้งบทโดยไม่เปิดคำบรรยายก่อน แล้วฝึกอ่านตามประโยคที่ยังติดขัด';

  @override
  String get reviewBriefingTipRetellSummary => 'สรุปเสียงทั้งหมดใน 3-5 ประโยค';

  @override
  String get reviewCompletionReviewed => 'ทบทวนแล้ว';

  @override
  String get reviewDifficultPracticeCompleteTitle =>
      'ฝึกประโยคที่บันทึกไว้เสร็จแล้ว';

  @override
  String get reviewDifficultPracticeDesc =>
      'ฟังทั้งบทอีกครั้ง แล้วอ่านตามประโยคที่ยังติดขัด';

  @override
  String get reviewDifficultPracticeNone =>
      'ไม่มีประโยคที่บันทึกไว้ให้ฝึก เสร็จสิ้นอัตโนมัติ';

  @override
  String reviewDifficultPracticeProgress(int current, int total) {
    return 'ประโยค $current/$total';
  }

  @override
  String get reviewDifficultPracticeTitle => 'ฝึกอ่านตามทั้งบท';

  @override
  String get reviewDue => 'ถึงกำหนดทบทวน';

  @override
  String get reviewReady => 'พร้อมทบทวน';

  @override
  String reviewReminderBody(String audioName, int round) {
    return '$audioName · รอบทบทวนที่ $round พร้อมแล้ว';
  }

  @override
  String get reviewReminderSavedBody1 => 'ถึงเวลาทบทวนประโยคและคำที่บันทึกไว้';

  @override
  String get reviewReminderSavedBody10 =>
      'การฟังสร้างผลลัพธ์เมื่อเวลาผ่านไป ทบทวนประโยคที่บันทึกไว้';

  @override
  String get reviewReminderSavedBody2 =>
      'ฟังประโยคที่บันทึกไว้อีกครั้งเพื่อจดจำให้แม่น';

  @override
  String get reviewReminderSavedBody3 =>
      'ใช้เวลาว่างฟังสักสองสามประโยคก็ช่วยได้';

  @override
  String get reviewReminderSavedBody4 => 'ประโยคที่บันทึกไว้กำลังรอคุณอยู่';

  @override
  String get reviewReminderSavedBody5 =>
      'การทำซ้ำคือสิ่งที่ทำให้จำได้ มาเริ่มทบทวนกัน';

  @override
  String get reviewReminderSavedBody6 =>
      'ฟังอีกสักสองสามครั้ง ประโยคที่บันทึกไว้จะเป็นของคุณ';

  @override
  String get reviewReminderSavedBody7 =>
      'การทบทวนแบบเว้นช่วงคือกุญแจของการจำ มาเริ่มสักรอบ';

  @override
  String get reviewReminderSavedBody8 =>
      'ฟังประโยคที่คุ้นเคยอีกครั้งแล้วคุณจะสังเกตเห็นสิ่งใหม่';

  @override
  String get reviewReminderSavedBody9 =>
      'รายการที่บันทึกไว้ต้องได้รับการทบทวน ไม่อย่างนั้นจะเลือนหาย';

  @override
  String get reviewRetellParagraphDesc =>
      'เล่าอีกครั้งเพื่อฝึกความเข้าใจและการถ่ายทอด';

  @override
  String get reviewRetellSummaryDesc =>
      'สรุปเนื้อหาทั้งหมด จับใจความภาพรวม และตรวจสอบว่าคุณเรียนได้ดีแค่ไหน';

  @override
  String get reviewRound0 => 'ทบทวน 1';

  @override
  String get reviewRound1 => 'ทบทวน 2';

  @override
  String get reviewRound14 => 'ทบทวน 6';

  @override
  String get reviewRound2 => 'ทบทวน 3';

  @override
  String get reviewRound28 => 'ทบทวน 7';

  @override
  String get reviewRound4 => 'ทบทวน 4';

  @override
  String get reviewRound7 => 'ทบทวน 5';

  @override
  String get reviewStatisticsAll => 'ทั้งหมด';

  @override
  String get reviewStatisticsContent => 'เนื้อหาที่ทบทวน';

  @override
  String get reviewStatisticsContentExplanation =>
      'ทบทวนเสร็จอย่างน้อยหนึ่งครั้ง';

  @override
  String reviewStatisticsCurrentDue(String count) {
    return '$count รายการพร้อมทบทวน';
  }

  @override
  String reviewStatisticsCurrentDueBreakdown(Object overdue, Object today) {
    return 'เลยกำหนด $overdue, ครบกำหนดวันนี้ $today';
  }

  @override
  String get reviewStatisticsDuration => 'เวลาทบทวน';

  @override
  String get reviewStatisticsEmptyRatings => 'ยังไม่มีการให้คะแนน';

  @override
  String get reviewStatisticsHistory => 'ประวัติ';

  @override
  String reviewStatisticsItemCount(int count) {
    return '$count รายการ';
  }

  @override
  String get reviewStatisticsLearningRhythm => 'จังหวะการเรียนรู้';

  @override
  String get reviewStatisticsLoadError => 'โหลดสถิติไม่สำเร็จ';

  @override
  String get reviewStatisticsRatings => 'อัตราการจดจำ 30 วัน';

  @override
  String get reviewStatisticsRecentPerformance => 'ผลลัพธ์ล่าสุด';

  @override
  String get reviewStatisticsRetentionExplanation =>
      'อิงจากการทบทวนครั้งแรกของแต่ละรายการใน 30 วันที่ผ่านมา\nอัตราการจดจำ = (จำได้ + ง่าย) / ทั้งหมด';

  @override
  String get reviewStatisticsRetentionRate => 'การจดจำ';

  @override
  String get reviewStatisticsReviewPlan => 'แผนทบทวน';

  @override
  String get reviewStatisticsSentences => 'ประโยค';

  @override
  String get reviewStatisticsStreak => 'ทบทวนต่อเนื่อง';

  @override
  String reviewStatisticsStreakExplanation(int count) {
    return 'ทบทวนต่อเนื่อง $count วัน';
  }

  @override
  String get reviewStatisticsTitle => 'สถิติการทบทวน';

  @override
  String get reviewStatisticsTodayCompleted => 'เสร็จสิ้นวันนี้';

  @override
  String get reviewStatisticsTodayOverview => 'ภาพรวมวันนี้';

  @override
  String get reviewStatisticsTodayShort => 'วันนี้';

  @override
  String get reviewStatisticsTrend => '30 วันที่ผ่านมา';

  @override
  String get reviewStatisticsTrendExplanation =>
      'รายการที่บันทึกไว้และทบทวนเสร็จในแต่ละวัน (ไม่ซ้ำ)';

  @override
  String get reviewStatisticsUpcoming => '7 วันข้างหน้า รวมวันนี้';

  @override
  String get reviewStatisticsUpcomingExplanation =>
      'รายการที่บันทึกไว้ซึ่งครบกำหนดในแต่ละวัน';

  @override
  String get reviewStatisticsVocabulary => 'คำศัพท์';

  @override
  String get reviewStatusRemaining => 'คงเหลือ';

  @override
  String reviewUnlockIn(int days) {
    return 'ปลดล็อกใน $days วัน';
  }

  @override
  String reviewUnlockInHours(int hours) {
    return 'ปลดล็อกใน $hours ชั่วโมง';
  }

  @override
  String get save => 'บันทึก';

  @override
  String get savedReviewReminderDescription =>
      'ทบทวนเนื้อหาที่บันทึกไว้ระหว่างเดินทางหรือก่อนนอนเพื่อผลลัพธ์ที่ดีที่สุด';

  @override
  String get savedReviewReminderSection =>
      'การแจ้งเตือนทบทวน ‘รายการที่บันทึกไว้’';

  @override
  String get savedReviewReminderTime => 'เวลาการแจ้งเตือนรายวัน';

  @override
  String get savedReviewReminderToggle => 'แจ้งเตือนเนื้อหาที่บันทึกไว้';

  @override
  String get seconds => 'วินาที';

  @override
  String get selectAll => 'เลือกทั้งหมด';

  @override
  String get selectAudioFile => 'เลือกไฟล์เสียง';

  @override
  String get selectAudioFolder => 'เลือกโฟลเดอร์';

  @override
  String get selectCollection => 'คอลเลกชัน (ไม่บังคับ)';

  @override
  String get selectColor => 'เลือกสี';

  @override
  String get selectDifficulty => 'ยากแค่ไหน?';

  @override
  String get selectDifficultyRequired => 'เลือกระดับความยากเพื่อดำเนินการต่อ';

  @override
  String get selectLanguage => 'เลือกภาษา';

  @override
  String get selectTranscript => 'เลือกคำบรรยาย (ไม่บังคับ)';

  @override
  String selectedCount(int count) {
    return 'เลือกแล้ว $count';
  }

  @override
  String get senseGroupLoadFailed =>
      'แบ่งกลุ่มความหมายไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get senseGroupLoading => 'กำลังแบ่ง...';

  @override
  String get senseGroupNotAvailable => 'ยังเล่นกลุ่มความหมายของเสียงนี้ไม่ได้';

  @override
  String get senseGroupSave => 'บันทึก';

  @override
  String get senseGroupSaved => 'บันทึกแล้ว';

  @override
  String get senseGroupSignInRequiredMessage =>
      'โปรดลงชื่อเข้าใช้ก่อนใช้ฟีเจอร์ AI';

  @override
  String get senseGroupSignInRequiredTitle => 'ลงชื่อเข้าใช้เพื่อใช้ฟีเจอร์ AI';

  @override
  String get senseGroupSingleGroup => 'ประโยคนี้เป็นกลุ่มความหมายเดียว';

  @override
  String get senseGroupSplit => 'แบ่งเป็นกลุ่มความหมาย';

  @override
  String get senseGroupSyntheticTimingNoticeMessage =>
      'เวลาการเล่นกลุ่มความหมายนี้อ้างอิงจากซับไตเติลที่คุณอัปโหลดและอาจไม่แม่นยำ';

  @override
  String get senseGroupSyntheticTimingNoticeTitle => 'เวลาอาจไม่แม่นยำ';

  @override
  String get sentenceAudioUnavailable =>
      'ไฟล์เสียงไม่พร้อมใช้งาน จึงไม่สามารถเล่นได้';

  @override
  String sentenceCountLabel(int count) {
    return '$count ประโยค';
  }

  @override
  String get sentenceDetailLoadFailed =>
      'ไม่สามารถโหลดคำบรรยายได้ โปรดลองอีกครั้ง';

  @override
  String get sentenceDetailRetry => 'ลองอีกครั้ง';

  @override
  String sentenceDuration(String duration) {
    return '$duration วินาที';
  }

  @override
  String get sentenceMenuActionFailed =>
      'ไม่สามารถดำเนินการนี้ได้ โปรดลองอีกครั้ง';

  @override
  String get sentenceMenuExplain => 'คำอธิบายจาก AI';

  @override
  String get sentenceMenuSave => 'บันทึกประโยค';

  @override
  String get sentenceMenuSaved => 'บันทึกประโยคแล้ว';

  @override
  String get sentenceMenuUnsave => 'เลิกบันทึกประโยค';

  @override
  String get sentenceMenuUnsaved => 'เลิกบันทึกประโยคแล้ว';

  @override
  String get sentenceTranslationLoadFailed => 'แปลไม่สำเร็จ แตะเพื่อลองใหม่';

  @override
  String get sentenceTranslationQuotaExceeded =>
      'เครดิต AI ไม่เพียงพอ แตะเพื่ออัปเกรด';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get settingsSessionOnly => 'การตั้งค่ามีผลเฉพาะเซสชันปัจจุบัน';

  @override
  String shadowingPassInfo(int count) {
    return 'ฝึกแล้ว $count ครั้ง';
  }

  @override
  String get shareCardActionFailed => 'ดำเนินการไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get shareCardChange => 'ลองการ์ดอื่น';

  @override
  String get shareCardNoAlternative => 'ไม่มีการ์ดอื่นให้ใช้';

  @override
  String get shareCardNoCards =>
      'ยังไม่มีการ์ดสำหรับแชร์ในขณะนี้ โปรดลองอีกครั้งภายหลัง';

  @override
  String get shareCardNotSignedIn => 'เข้าสู่ระบบเพื่อแชร์การ์ดของคุณ';

  @override
  String get shareCardPermissionDenied =>
      'อนุญาตการเข้าถึงรูปภาพในการตั้งค่าระบบเพื่อบันทึกการ์ดของคุณ';

  @override
  String get shareCardPreparationFailed =>
      'เตรียมการ์ดไม่สำเร็จ กำลังลองใหม่ โปรดลองอีกครั้งในอีกสักครู่';

  @override
  String get shareCardPreparing =>
      'กำลังเตรียมการ์ดของคุณ โปรดลองอีกครั้งในอีกสักครู่';

  @override
  String get shareCardSave => 'บันทึก';

  @override
  String get shareCardSaveDesktop => 'บันทึกรูปภาพ';

  @override
  String get shareCardSaved => 'บันทึกรูปภาพแล้ว';

  @override
  String get shareCardShare => 'แชร์';

  @override
  String get shareCardTitle => 'โมเมนต์วันนี้';

  @override
  String get shortcutKey => 'ปุ่มลัด';

  @override
  String get showPlaybackSpeedButtonSubtitle =>
      'แสดงปุ่มความเร็วการเล่นในตัวควบคุมการเล่นของงานเรียน';

  @override
  String get showPlaybackSpeedButtonToggle => 'แสดงปุ่มความเร็วการเล่น';

  @override
  String get showRecommendationSubtitle =>
      'แสดงการ์ด \"แนะนำสำหรับคุณ\" ในหน้าเรียน';

  @override
  String get showRecommendationToggle => 'แสดงการ์ดแนะนำ';

  @override
  String get showTranscript => 'แสดงคำบรรยาย';

  @override
  String get showWeeklyChartSubtitle =>
      'แสดงกราฟเวลาเรียนรายสัปดาห์ในหน้าเรียน';

  @override
  String get showWeeklyChartToggle => 'แสดงกราฟการเรียนรายสัปดาห์';

  @override
  String get signInSection => 'การเข้าสู่ระบบ';

  @override
  String silenceSkipped(int seconds) {
    return 'ข้ามช่วงเงียบ $seconds วินาที';
  }

  @override
  String get silenceThreshold => 'เกณฑ์ความเงียบ';

  @override
  String silenceThresholdValue(int seconds) {
    return '$seconds วินาที';
  }

  @override
  String get singleSentence => 'ประโยคเดียว';

  @override
  String get singleSentenceLoop => 'วนประโยคเดียว';

  @override
  String get singleSentenceMode => 'การฟังแบบเข้มข้น';

  @override
  String get singleSentenceModeDesc => 'แสดงเฉพาะประโยคปัจจุบัน';

  @override
  String get skipCountdown => 'ข้าม';

  @override
  String get skipSilenceDescription => 'ข้ามช่วงเงียบยาวระหว่างประโยค';

  @override
  String get skipSilenceTitle => 'ข้ามช่วงเงียบอัตโนมัติ';

  @override
  String get sleepTimer => 'ตั้งเวลาหลับ';

  @override
  String sleepTimerA11yActive(String time) {
    return 'ตั้งเวลาหลับ เหลือ $time แตะเพื่อปรับ';
  }

  @override
  String sleepTimerMinutes(int count) {
    return '$count นาที';
  }

  @override
  String get sleepTimerOff => 'ปิดตัวจับเวลา';

  @override
  String get sleepTimerRemaining => 'เวลาที่เหลือ';

  @override
  String get sortAudio => 'เรียงลำดับ';

  @override
  String get sortByDateAsc => 'เก่าสุดก่อน';

  @override
  String get sortByDateDesc => 'ใหม่สุดก่อน';

  @override
  String get sortByNameAsc => 'ชื่อ (A-Z)';

  @override
  String get sortByNameDesc => 'ชื่อ (Z-A)';

  @override
  String get sortByOriginalDateAsc => 'เผยแพร่เก่าสุด';

  @override
  String get sortByOriginalDateDesc => 'เผยแพร่ล่าสุด';

  @override
  String get sortCollections => 'เรียงลำดับ';

  @override
  String get sortDefault => 'ค่าเริ่มต้น';

  @override
  String get soundEffects => 'เอฟเฟกต์เสียง';

  @override
  String get soundSettings => 'เสียง';

  @override
  String speakTimeWords(String time, String words) {
    return 'พูด: $time · $words';
  }

  @override
  String get speakingPracticeSection => 'ฝึกพูด';

  @override
  String speechModelApproxSize(String size) {
    return '~$size';
  }

  @override
  String get speechModelDownloadFailed => 'ดาวน์โหลดไม่สำเร็จ แตะเพื่อลองใหม่';

  @override
  String speechModelDownloading(String progress) {
    return 'กำลังดาวน์โหลด... $progress';
  }

  @override
  String speechModelReady(String size) {
    return 'พร้อม · $size';
  }

  @override
  String speechModelSize(String size) {
    return 'ขนาดโมเดล: ~$size';
  }

  @override
  String get speechModelStatusNeedsDownload => 'ดาวน์โหลด';

  @override
  String get speechModelStatusReady => 'พร้อม';

  @override
  String get speechPermActionGrant => 'อนุญาต';

  @override
  String get speechPermActionOpenSettings => 'เปิดการตั้งค่า';

  @override
  String get speechPermDeniedHint =>
      'คุณเคยปฏิเสธการเข้าถึง โปรดเปิดใช้งานในการตั้งค่าระบบ';

  @override
  String get speechPermDialogTitleDenied => 'สิทธิ์ถูกปฏิเสธ';

  @override
  String get speechPermDialogTitleRequest => 'ต้องอนุญาตสิทธิ์';

  @override
  String get speechPermDialogTitleRestricted => 'อุปกรณ์ถูกจำกัด';

  @override
  String get speechPermItemMic => 'ไมโครโฟน';

  @override
  String get speechPermItemMicDesc =>
      'บันทึกเสียงพูดของคุณเพื่อประเมินการออกเสียง';

  @override
  String get speechPermItemSpeech => 'การรู้จำเสียงพูด';

  @override
  String get speechPermItemSpeechDesc => 'ตรวจจับคำที่ออกเสียงไม่ถูกต้อง';

  @override
  String get speechPermRestrictedHint =>
      'การบันทึกเสียงถูกจำกัดบนอุปกรณ์นี้โดยการควบคุมของผู้ปกครองหรือ MDM';

  @override
  String get speechPermStatusDenied => 'ถูกปฏิเสธ';

  @override
  String get speechPermStatusPending => 'ยังไม่ได้รับอนุญาต';

  @override
  String get speechPermUnsupportedToast =>
      'แพลตฟอร์มนี้ไม่รองรับการบันทึกเสียง';

  @override
  String get speechRecognition => 'การรู้จำเสียงพูด';

  @override
  String get speechRecognitionDescription =>
      'การรู้จำเสียงช่วยให้คะแนนการฝึกและรองรับการถอดเสียงในเครื่องในอนาคต เลือกโมเดลที่เหมาะกับอุปกรณ์ของคุณ';

  @override
  String get speechRecognitionDisabled => 'ปิดใช้งาน';

  @override
  String get speechRecognitionEnabled => 'เปิดใช้งาน';

  @override
  String get speechRecognitionNotConfigured => 'ยังไม่ได้ตั้งค่า';

  @override
  String get speechRecognitionNotEnabled =>
      'ยังไม่ได้เปิดใช้งานการรู้จำเสียง เปิดได้ในการตั้งค่า';

  @override
  String get speechRecognitionRequiredMessage =>
      'การรู้จำเสียงใช้เพื่อประเมินการออกเสียงและการเล่าของคุณโดยอัตโนมัติ ต้องดาวน์โหลดโมเดลก่อนเริ่ม';

  @override
  String get splitSentenceHere => 'แยกประโยคตรงนี้';

  @override
  String get stageBlindListen => 'ฟังโดยไม่ดูคำบรรยาย';

  @override
  String get stageBookmarkReview => 'ทบทวนประโยค';

  @override
  String get stageBreakdownLessThanOneMin => '<1 นาที';

  @override
  String get stageBreakdownListenShort => 'ฟัง';

  @override
  String get stageBreakdownNoRecord => 'ไม่มีบันทึกการเรียนในวันนี้';

  @override
  String get stageBreakdownNoStageData =>
      'ข้อมูลรายละเอียดจะเริ่มบันทึกตั้งแต่เวอร์ชันนี้';

  @override
  String get stageBreakdownSpeakShort => 'พูด';

  @override
  String stageBreakdownTitle(String date) {
    return '$date';
  }

  @override
  String get stageBreakdownToday => ' (วันนี้)';

  @override
  String get stageBreakdownTotal => 'รวม';

  @override
  String get stageFlashcard => 'ทบทวนคำศัพท์';

  @override
  String get stageIntensiveListen => 'ฟังทีละประโยค';

  @override
  String get stageListenAndRepeat => 'ฟังและพูดตาม';

  @override
  String get stageRetell => 'ฟังและเล่าใหม่';

  @override
  String get stageReviewDifficultPractice => 'ฝึกอ่านตามทั้งบท';

  @override
  String get startButton => 'เริ่ม';

  @override
  String get startLearning => 'เริ่มฝึก';

  @override
  String get startPractice => 'เริ่มฝึก';

  @override
  String get startTranscription => 'เริ่มถอดเสียง';

  @override
  String get startupLocalDataContactUs => 'ติดต่อเรา';

  @override
  String get startupLocalDataErrorMessage =>
      'ไม่สามารถโหลดข้อมูลของคุณได้ตามปกติ โปรดลองอีกครั้ง หากยังพบปัญหา โปรดติดต่อเรา';

  @override
  String get startupLocalDataErrorTitle => 'ขออภัย เกิดข้อผิดพลาด';

  @override
  String get startupLocalDataViewLogs => 'ดูบันทึก';

  @override
  String get statDifficultSentences => 'ท้าทาย';

  @override
  String get statParagraphs => 'ส่วน';

  @override
  String get statSentences => 'ประโยค';

  @override
  String get stepBlindListening => 'ฟังโดยไม่มีคำบรรยาย';

  @override
  String get stepBlindListeningDesc =>
      'ฟังเสียง/วิดีโอทั้งหมดโดยไม่มีคำบรรยาย จับใจความสำคัญ.';

  @override
  String get stepFullTextRetelling => 'เล่าใหม่ทั้งบท';

  @override
  String get stepIntensiveListening => 'ฟังทีละประโยค';

  @override
  String get stepIntensiveListeningDesc =>
      'ฟังทีละประโยคพร้อมหยุดอัตโนมัติ สำหรับประโยคที่ยาก ให้แตะ “Unclear” เพื่อบันทึกและดูการวิเคราะห์จาก AI';

  @override
  String stepProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String stepProgressLabel(int current, int total, String stage) {
    return 'ขั้นที่ $current/$total ($stage)';
  }

  @override
  String get stepRetelling => 'ฟังและเล่าใหม่';

  @override
  String get stepRetellingDesc =>
      'ฟังและเล่าใหม่ทีละช่วง ใช้บทถอดเสียงต้นฉบับหรือเล่าใหม่ด้วยคำพูดของคุณเอง';

  @override
  String get stepShadowing => 'อ่านตามทั้งบท';

  @override
  String get stepShadowingDesc => 'อ่านตามทุกประโยคจนคล่อง';

  @override
  String get stop => 'หยุด';

  @override
  String get stopPlayback => 'หยุดเล่น';

  @override
  String get storage => 'ข้อมูลและการจัดเก็บ';

  @override
  String streakDays(int count) {
    return 'ต่อเนื่อง $count วัน';
  }

  @override
  String get study => 'เรียน';

  @override
  String get studyComingSoon => 'ฟีเจอร์การเรียนเร็วๆ นี้';

  @override
  String get studyDurationNoRecords => 'ไม่มีบันทึกการเรียน';

  @override
  String get studyLookupEntry => 'ค้นคำ';

  @override
  String get studyTasks => 'งานเรียน';

  @override
  String studyTimeHoursMinutes(int hours, int minutes) {
    return '$hours ชม. $minutes น.';
  }

  @override
  String studyTimeMinutes(int minutes) {
    return '$minutes นาที';
  }

  @override
  String subStageLabelFirstLearn(String subStage) {
    return 'รอบแรก - $subStage';
  }

  @override
  String subStageLabelReview(String reviewName, String subStage) {
    return '$reviewName - $subStage';
  }

  @override
  String get subscribePodcast => 'สมัครรับพอดแคสต์';

  @override
  String get subtitleAddSentenceHere => 'เพิ่มประโยค';

  @override
  String get subtitleEditSentenceText => 'แก้ไขข้อความ';

  @override
  String get subtitleEditorVideoLoadFailed =>
      'โหลดวิดีโอไม่สำเร็จ แต่ยังแก้ไขคำบรรยายได้';

  @override
  String get subtitleEditsSaved => 'บันทึกการเปลี่ยนแปลงคำบรรยายแล้ว';

  @override
  String get subtitleStripDialogueDashes => 'ลบขีดนำหน้า';

  @override
  String get subtitleStripDialogueDashesDone => 'ลบขีดนำหน้าแล้ว';

  @override
  String get subtitleStripDialogueDashesNone => 'ไม่มีขีดนำหน้าให้ลบ';

  @override
  String get subtitleErrorEmptyTitle => 'ไม่พบรายการคำบรรยาย';

  @override
  String get subtitleErrorGenericTitle => 'อัปโหลดไม่สำเร็จ';

  @override
  String get subtitleErrorInvalidTitle => 'รูปแบบคำบรรยายไม่ถูกต้อง';

  @override
  String get subtitleErrorUnsupportedTitle => 'รูปแบบคำบรรยายไม่รองรับ';

  @override
  String get subtitleFileEmpty =>
      'ไฟล์คำบรรยายว่างเปล่าหรือเสียหาย — ไม่พบรายการคำบรรยาย';

  @override
  String get subtitleFontSize => 'ขนาดตัวอักษร';

  @override
  String get subtitleFontSizeDecrease => 'ตัวอักษรเล็กลง';

  @override
  String get subtitleFontSizeIncrease => 'ตัวอักษรใหญ่ขึ้น';

  @override
  String get subtitleFontWeight => 'น้ำหนักตัวอักษร';

  @override
  String get subtitleFontWeightDecrease => 'บางลง';

  @override
  String get subtitleFontWeightIncrease => 'หนาขึ้น';

  @override
  String get subtitleFormatInvalid =>
      'รูปแบบคำบรรยายไม่ถูกต้อง รองรับเฉพาะไฟล์ SRT และ VTT มาตรฐาน';

  @override
  String get subtitleInsertSentenceAbove => 'แทรกประโยคด้านบน';

  @override
  String get subtitleInsertSentenceBelow => 'แทรกประโยคด้านล่าง';

  @override
  String get subtitleInsertSentenceNoGap =>
      'ไม่มีช่องว่างตรงนี้ ลากขอบเพื่อเว้นที่ก่อน';

  @override
  String get subtitleNewSentenceHint => 'พิมพ์ประโยคใหม่';

  @override
  String get subtitleNewWordHint => 'คำใหม่';

  @override
  String get subtitlePairedBadge => 'คำบรรยายตรงกัน นำเข้าพร้อมกัน';

  @override
  String get subtitleTextEditHint => 'Enter เพื่อบันทึก · Esc เพื่อยกเลิก';

  @override
  String get subtitleTextPreview => 'ตัวอย่าง';

  @override
  String get subtitleTextSettings => 'ข้อความคำบรรยาย';

  @override
  String subtitleUnsupportedFormat(String ext) {
    return 'รูปแบบคำบรรยายไม่รองรับ: .$ext รองรับเฉพาะไฟล์ SRT และ VTT';
  }

  @override
  String get tagName => 'ชื่อแท็ก';

  @override
  String get tapBookmarkIcon => 'แตะไอคอนบุ๊กมาร์กเพื่อบันทึก';

  @override
  String get tapToCreateCollection => 'แตะ + เพื่อสร้างคอลเลกชันแรก';

  @override
  String get termsOfService => 'ข้อกำหนดการให้บริการ';

  @override
  String get themeMode => 'ธีม';

  @override
  String get themeModeDark => 'โหมดมืด';

  @override
  String get themeModeLight => 'โหมดสว่าง';

  @override
  String get themeModeSystem => 'ตามระบบ';

  @override
  String timeAgoHours(int hours) {
    return '$hours ชั่วโมงที่แล้ว';
  }

  @override
  String get timeAgoJustNow => 'เมื่อสักครู่';

  @override
  String timeAgoMinutes(int minutes) {
    return '$minutes นาทีที่แล้ว';
  }

  @override
  String timeFromNowSeconds(int seconds) {
    return 'ในอีก $seconds วินาที';
  }

  @override
  String get timeMachine => 'ไทม์แมชชีน';

  @override
  String get timeMachineCurrentTime => 'เวลาดีบั๊ก';

  @override
  String get timeMachineReset => 'ใช้เวลาระบบ';

  @override
  String get timeMachineSelectDate => 'เลือกวันที่';

  @override
  String get timeMachineSelectTime => 'เลือกเวลา';

  @override
  String get timeMachineUseSystemTime => 'ใช้เวลาระบบ';

  @override
  String get times => 'ครั้ง';

  @override
  String get todayNewWordsShort => 'คำใหม่';

  @override
  String get todayStudyTimeShort => 'วันนี้';

  @override
  String get transcript => 'คำบรรยาย';

  @override
  String transcriptionAudioDuration(Object duration) {
    return 'ความยาว: $duration';
  }

  @override
  String transcriptionAudioFileSize(Object size) {
    return 'ขนาดไฟล์: $size';
  }

  @override
  String get transcriptionAudioUnknown => 'ตรวจไม่พบ';

  @override
  String get transcriptionComplete => 'เสร็จสิ้น!';

  @override
  String get transcriptionCompressing => 'กำลังบีบอัดเสียง...';

  @override
  String get transcriptionDamagedConfirmMessage =>
      'ไฟล์เสียงนี้อาจเสียหายหรืออยู่ในรูปแบบที่ไม่รองรับ ต้องการถอดเสียงต่อไปหรือไม่?';

  @override
  String get transcriptionDamagedConfirmTitle => 'ไฟล์เสียงอาจเสียหาย';

  @override
  String get transcriptionEmptyResult => 'ไม่พบเสียงพูด';

  @override
  String get transcriptionEmptyResultHint =>
      'ไฟล์เสียงอาจมีเสียงรบกวนพื้นหลังมากเกินไป.';

  @override
  String get transcriptionErrorApiDeprecated =>
      'ไม่รองรับแอปเวอร์ชันนี้อีกแล้ว โปรดอัปเดตแอป';

  @override
  String get transcriptionErrorAudioExpired =>
      'ไฟล์เสียงที่อัปโหลดหมดอายุแล้ว โปรดลองอีกครั้ง.';

  @override
  String get transcriptionErrorAudioNotFound =>
      'ไม่พบไฟล์เสียงที่อัปโหลด โปรดลองอีกครั้ง.';

  @override
  String transcriptionErrorCompressedFileTooLarge(int maxMb) {
    return 'ไฟล์ที่บีบอัดแล้วยังมีขนาดเกิน ${maxMb}MB';
  }

  @override
  String get transcriptionErrorAudioExtractionFailed =>
      'ไม่สามารถแยกเสียงออกจากวิดีโอนี้ได้ โปรดลองอีกครั้ง';

  @override
  String get transcriptionErrorCompression =>
      'บีบอัดเสียงไม่สำเร็จ โปรดตรวจสอบไฟล์เสียงแล้วลองอีกครั้ง.';

  @override
  String get transcriptionErrorConnection => 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้';

  @override
  String transcriptionErrorFileTooLarge(int maxMb) {
    return 'ไฟล์ใหญ่เกินไป (สูงสุด ${maxMb}MB)';
  }

  @override
  String get transcriptionErrorRequestInvalid =>
      'คำขอถอดเสียงไม่ถูกต้อง โปรดอัปเดตแอปแล้วลองอีกครั้ง.';

  @override
  String get transcriptionErrorServer =>
      'โปรดตรวจสอบไฟล์เสียงแล้วลองอีกครั้งภายหลัง';

  @override
  String get transcriptionErrorTimeout => 'คำขอหมดเวลา โปรดลองอีกครั้ง';

  @override
  String get transcriptionErrorUnknown =>
      'โปรดตรวจสอบไฟล์เสียงแล้วลองอีกครั้งภายหลัง';

  @override
  String get transcriptionFailed => 'ถอดเสียงไม่สำเร็จ';

  @override
  String get transcriptionModelTier => 'โมเดลการรู้จำ';

  @override
  String get transcriptionProcessing => 'กำลังถอดเสียง...';

  @override
  String transcriptionSegmentProgress(int current, int total) {
    return 'ส่วนที่ $current/$total';
  }

  @override
  String get transcriptionSignInRequiredMessage =>
      'การถอดเสียงด้วย AI ใช้บริการถอดเสียงบนคลาวด์ ลงชื่อเข้าใช้เพื่อถอดเสียงด้วย AI';

  @override
  String get transcriptionSignInRequiredTitle =>
      'ลงชื่อเข้าใช้เพื่อใช้การถอดเสียงด้วย AI';

  @override
  String get transcriptionSilentConfirmMessage =>
      'ไฟล์เสียงนี้ดูเหมือนจะไม่มีเสียงพูด ต้องการถอดเสียงต่อไปหรือไม่?';

  @override
  String get transcriptionSilentConfirmProceed => 'ถอดเสียงต่อไป';

  @override
  String get transcriptionSilentConfirmTitle => 'ไฟล์เสียงอาจว่างเปล่า';

  @override
  String get transcriptionUploading => 'กำลังอัปโหลด...';

  @override
  String get ttsAccent => 'สำเนียง';

  @override
  String get ttsAccentHint => '(ฉบับภาษาเยอรมัน: จัดกลุ่มตามเสียงหญิง / ชาย)';

  @override
  String get ttsAccentUk => 'เยอรมัน (ชาย)';

  @override
  String get ttsAccentUs => 'เยอรมัน (หญิง)';

  @override
  String get ttsCancelDownload => 'ยกเลิก';

  @override
  String get ttsDeleteModel => 'ลบโมเดล';

  @override
  String get ttsDeleteModelConfirm =>
      'ลบโมเดลเสียง Echo Loop หรือไม่ คุณสามารถดาวน์โหลดใหม่ได้ทุกเมื่อ';

  @override
  String get ttsDownloadModel => 'ดาวน์โหลดโมเดล';

  @override
  String ttsDownloadedModelsDesc(String size) {
    return 'ไม่ได้ใช้งาน · $size';
  }

  @override
  String get ttsDownloadedModelsTitle => 'โมเดล Echo Loop ที่ดาวน์โหลดแล้ว';

  @override
  String get ttsEngine => 'เครื่องยนต์เสียง';

  @override
  String get ttsEngineEchoLoop => 'Echo Loop AI (ขั้นสูง)';

  @override
  String get ttsEngineEchoLoopDescription =>
      'คุณภาพเสียงดีที่สุด ต้องดาวน์โหลดโมเดล แนะนำสำหรับอุปกรณ์ประสิทธิภาพสูง';

  @override
  String get ttsEngineEdge => 'Edge TTS';

  @override
  String get ttsEngineEdgeDescription =>
      'ใช้เสียงประสาทของ Microsoft เพื่อการออกเสียงที่เป็นธรรมชาติ ต้องเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get ttsEnginePiper => 'Echo Loop AI (สมดุล)';

  @override
  String get ttsEnginePiperDescription =>
      'เสียงเป็นธรรมชาติและลื่นไหล ต้องดาวน์โหลดโมเดล แนะนำสำหรับอุปกรณ์ระดับกลาง';

  @override
  String get ttsEnginePlatform => 'เสียงของระบบ';

  @override
  String get ttsEnginePlatformApple => 'Apple AI';

  @override
  String get ttsEnginePlatformDescription =>
      'มีอยู่ในอุปกรณ์ของคุณ เร็ว ไม่ต้องดาวน์โหลด คุณภาพปานกลาง';

  @override
  String get ttsModel => 'โมเดล';

  @override
  String ttsModelDownloadEstimate(Object size) {
    return 'ขนาดดาวน์โหลดโดยประมาณ: ~$size';
  }

  @override
  String ttsModelDownloadFailedMessage(Object size) {
    return 'การดาวน์โหลดไม่เสร็จสมบูรณ์ ขนาดดาวน์โหลดโดยประมาณ: ~$size';
  }

  @override
  String get ttsModelDownloadFailedTitle =>
      'ดาวน์โหลดโมเดลสังเคราะห์เสียงไม่สำเร็จ';

  @override
  String get ttsModelDownloadIntro => 'เสียงนี้ต้องดาวน์โหลดโมเดลหนึ่งครั้ง';

  @override
  String ttsModelDownloadProgress(Object progress) {
    return 'เสร็จสิ้น $progress';
  }

  @override
  String get ttsModelDownloadRequiredTitle =>
      'จำเป็นต้องมีโมเดลสังเคราะห์เสียง';

  @override
  String get ttsModelDownloadSettingsHint =>
      'คุณยังสามารถเลือกโมเดลเสียงอื่นในการตั้งค่าได้';

  @override
  String ttsModelDownloadingMessage(Object size) {
    return 'ขนาดดาวน์โหลดโดยประมาณ: ~$size';
  }

  @override
  String get ttsModelDownloadingTitle => 'กำลังดาวน์โหลดโมเดลสังเคราะห์เสียง';

  @override
  String get ttsModelHighQuality => 'คุณภาพสูง';

  @override
  String get ttsModelHighQualityDescription =>
      'เสียงดีที่สุดด้วยความเร็วที่ยอมรับได้ ประมาณ 300 MB';

  @override
  String get ttsModelLite => 'น้ำหนักเบา';

  @override
  String get ttsModelLiteDescription =>
      'ขนาดเล็กและประหยัดหน่วยความจำสำหรับอุปกรณ์ระดับล่าง แต่ช้ากว่า ประมาณ 100 MB';

  @override
  String get ttsModelNotDownloaded => 'ยังไม่ได้ดาวน์โหลด';

  @override
  String get ttsModelRecommended => 'แนะนำ';

  @override
  String get ttsSettings => 'แปลงข้อความเป็นเสียง';

  @override
  String get ttsSettingsDescription =>
      'เลือกเครื่องยนต์เสียงและสำเนียงที่ใช้เมื่ออ่านคำและประโยคตัวอย่างออกเสียง';

  @override
  String get ttsVoice => 'เสียง';

  @override
  String get ttsVoiceFemale => 'หญิง';

  @override
  String get ttsVoiceMale => 'ชาย';

  @override
  String get unclearAutoSaveDialogConfirm => 'เข้าใจแล้ว';

  @override
  String get unclearAutoSaveDialogHint =>
      'คุณเปลี่ยนได้ทุกเมื่อใน ฉัน → การตั้งค่าการเรียน';

  @override
  String get unclearAutoSaveDialogMessage =>
      'เมื่อคุณแตะ \"ไม่ชัดเจน\" ประโยคจะถูกบันทึกอัตโนมัติเพื่อให้คุณกลับมาทบทวนภายหลัง';

  @override
  String get unclearAutoSaveDialogTitle => 'บันทึกประโยคที่ไม่ชัดเจนอัตโนมัติ';

  @override
  String get unclearAutoSaveSwitchOff => 'ปิด';

  @override
  String get unclearAutoSaveSwitchOn => 'เปิด';

  @override
  String get undo => 'เลิกทำ';

  @override
  String get unitDay => 'วัน';

  @override
  String get unitHour => 'ชม.';

  @override
  String get unitItem => 'รายการ';

  @override
  String get unitMinute => 'นาที';

  @override
  String get unitSecond => 'วิ';

  @override
  String get unlockReviewNow => 'ปลดล็อกเลย';

  @override
  String get unpinAudio => 'เลิกปักหมุด';

  @override
  String get unpinCollection => 'เลิกปักหมุด';

  @override
  String upcomingReviews(int count) {
    return 'การทบทวนที่กำลังจะมาถึง ($count)';
  }

  @override
  String updateAvailable(String version) {
    return 'มีเวอร์ชันใหม่ v$version';
  }

  @override
  String get updateCommunitySubtitle => 'อัปเดตคำบรรยาย';

  @override
  String get updateCommunitySubtitleConfirm => 'อัปเดตคำบรรยายหรือไม่?';

  @override
  String get updateCommunitySubtitleWarning =>
      'การอัปเดตคำบรรยายจะแทนที่คำบรรยายในเครื่อง และล้างประโยคที่บันทึกไว้ทั้งหมดรวมถึงความคืบหน้าการเรียนรู้ของสื่อนี้';

  @override
  String get updateLater => 'ภายหลัง';

  @override
  String get updateNow => 'อัปเดตตอนนี้';

  @override
  String updatedOn(String date) {
    return 'อัปเดต $date';
  }

  @override
  String get uploadTranscript => 'อัปโหลดคำบรรยาย';

  @override
  String get usageEntrySubtitle => 'ดูความคืบหน้าของแต่ละฟีเจอร์';

  @override
  String get usageEntryTitle => 'การใช้งาน AI';

  @override
  String get usageFeatureAnalyze => 'การวิเคราะห์ด้วย AI';

  @override
  String get usageFeatureChat => 'แชท AI';

  @override
  String get usageFeatureDictionary => 'การค้นคำด้วย AI';

  @override
  String get usageFeatureListenRepeat => 'การรู้จำบนคลาวด์';

  @override
  String get usageFeatureRetellReview => 'การตรวจการเล่าใหม่ด้วย AI';

  @override
  String get usageFeatureSenseGroups => 'การแบ่งกลุ่มด้วย AI';

  @override
  String get usageFeatureTranscription => 'การถอดเสียงด้วย AI';

  @override
  String get usageFeatureTranslate => 'การแปลด้วย AI';

  @override
  String get usageFeatureTts => 'การสังเคราะห์เสียงด้วย AI';

  @override
  String get usageLoadFailed => 'โหลดการใช้งานไม่สำเร็จ แตะเพื่อลองใหม่';

  @override
  String usageMonthlyQuota(String month) {
    return 'โควตา $month';
  }

  @override
  String usagePercentLabel(String percent) {
    return '$percent%';
  }

  @override
  String get usagePlanFree => 'แพ็กเกจฟรี';

  @override
  String usageResetsOn(String date) {
    return 'รีเซ็ต $date';
  }

  @override
  String get usageTitle => 'การใช้งานและขีดจำกัด';

  @override
  String get usageUnlimited => 'ไม่จำกัด';

  @override
  String get version => 'เวอร์ชัน';

  @override
  String get videoHideTrack => 'ซ่อนวิดีโอ';

  @override
  String get videoLoadFailed => 'โหลดวิดีโอไม่สำเร็จ';

  @override
  String get videoLoading => 'กำลังโหลดวิดีโอ…';

  @override
  String get videoLoopSentence => 'เล่นซ้ำประโยค';

  @override
  String get videoLoopWhole => 'เล่นซ้ำทั้งหมด';

  @override
  String get videoNoTranscript => 'ไม่มีข้อความถอดเสียง';

  @override
  String get videoRetry => 'ลองอีกครั้ง';

  @override
  String get viewSentenceExplanation => 'ดูคำอธิบายประโยค';

  @override
  String get viewSourceCode => 'โปรเจกต์โอเพนซอร์ส';

  @override
  String get warmUpCardBadge => 'แนะนำให้เริ่มก่อน';

  @override
  String get warmUpCardSubtitle =>
      'ฟังหนึ่งครั้งเพื่อจับใจความสำคัญ ไม่จำเป็นต้องฟังทุกคำ';

  @override
  String get warmUpCardTitle => 'ฟังอุ่นเครื่อง';

  @override
  String get waveformAudioMissing =>
      'ไม่พบเสียง คุณยังแก้ไขคำบรรยายด้านล่างได้';

  @override
  String get waveformLoadFailed =>
      'ไม่สามารถแสดงรูปคลื่นได้ คุณยังแก้ไขคำบรรยายด้านล่างได้';

  @override
  String waveformLoading(int progress) {
    return 'กำลังโหลดรูปคลื่น $progress%';
  }

  @override
  String get waveformRetry => 'ลองอีกครั้ง';

  @override
  String get waveformZoom => 'ซูม';

  @override
  String get waveformZoomIn => 'ขยาย';

  @override
  String get waveformZoomOut => 'ย่อ';

  @override
  String get weekStudyTimeShort => 'สัปดาห์นี้';

  @override
  String get wholeTextLoop => 'เล่นวนทั้งไฟล์สื่อ';

  @override
  String get wordAiAnalysis => 'วิเคราะห์ด้วย AI';

  @override
  String get wordAiCollocations => 'คำที่มักใช้คู่กัน';

  @override
  String get wordAiContextMeaning => 'ความหมายตามบริบท';

  @override
  String get wordAiUsage => 'หมายเหตุการใช้งาน';

  @override
  String get wordAiWordFamily => 'ตระกูลคำ';

  @override
  String wordCountLabel(int count) {
    return '$count คำ';
  }

  @override
  String get wordEditAction => 'แก้ไข';

  @override
  String get wordHighlightDescription => 'ไฮไลต์แต่ละคำขณะถูกพูดในเสียงต้นฉบับ';

  @override
  String get wordHighlightTitle => 'ไฮไลต์คำระหว่างเล่น';

  @override
  String get wordSplitBeforeAction => 'แยก';

  @override
  String get wordTimestampsNotFound =>
      'ไม่พบเวลาของแต่ละคำ โปรดรีสตาร์ตแอปเพื่อลองอีกครั้ง';

  @override
  String get writeFeedback => 'เขียนข้อเสนอแนะ';

  @override
  String get germanVoiceSpeaker => 'เสียงภาษาเยอรมัน';

  @override
  String get asrBackendCloudWhisper => 'Whisper บนคลาวด์';

  @override
  String get asrBackendSystem => 'การรู้จำของระบบ';

  @override
  String get asrBackendIntro =>
      'แบ็กเอนด์การรู้จำสำหรับการพูดตามและการเล่าใหม่ Whisper บนคลาวด์ต้องใช้อินเทอร์เน็ตและอัปโหลดเสียงที่บันทึก ความแม่นยำภาษาเยอรมันดีกว่า การรู้จำของระบบใช้ได้เฉพาะบน iOS การออฟไลน์ขึ้นอยู่กับระบบ และไม่รับประกันความแม่นยำ';

  @override
  String get asrBackendCloudWhisperRecommended => 'Whisper บนคลาวด์ (แนะนำ)';

  @override
  String get asrBackendCloudWhisperSubtitle =>
      'เซิร์ฟเวอร์เฉพาะ Large-v3-Turbo ต้องใช้อินเทอร์เน็ตและอัปโหลดเสียง ความแม่นยำภาษาเยอรมันดีกว่า';

  @override
  String get asrBackendSystemSubtitle =>
      'การรู้จำเสียงพูดของระบบ Apple อาจต้องใช้อินเทอร์เน็ต การออฟไลน์ขึ้นอยู่กับระบบ ความแม่นยำแตกต่างตามอุปกรณ์';

  @override
  String get asrBackendSystemUnavailableSubtitle =>
      'การรู้จำของระบบใช้ได้เฉพาะ iOS อุปกรณ์นี้ไม่รองรับการรู้จำในอุปกรณ์ หากบันทึกตัวเลือกนี้ไว้ เสียงจะยังถูกอัปโหลดขึ้นคลาวด์เพื่อรู้จำ';

  @override
  String get asrBackendUnavailable => 'ไม่พร้อมใช้งาน';

  @override
  String get asrBackendSystemUnavailableLabel =>
      'การรู้จำของระบบ (ไม่พร้อมใช้งาน)';

  @override
  String get asrBackendSavedPlatformNotice =>
      'ขณะนี้บันทึกเป็นการรู้จำของระบบ แต่อุปกรณ์นี้ไม่รองรับการรู้จำในอุปกรณ์ เสียงจะยังถูกอัปโหลดขึ้นคลาวด์เพื่อรู้จำ';

  @override
  String get other => 'อื่น ๆ';

  @override
  String get aboutEchoLoop => 'เกี่ยวกับ Echo Loop';

  @override
  String get helpAndSupport => 'ความช่วยเหลือและสนับสนุน';

  @override
  String get appInformation => 'ข้อมูลแอป';

  @override
  String get favoriteReviewLearnAhead => 'เรียนล่วงหน้า';

  @override
  String get favoriteReviewLearnAheadHint =>
      'หลังการ์ดอื่น การ์ดที่พลาดและครบกำหนดภายในช่วงนี้จะแสดงก่อน';

  @override
  String get favoriteReviewLearnAheadOff => 'ปิด';

  @override
  String favoriteReviewLearnAheadMinutes(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get aiQuotaCurrentPlan => 'แพ็กเกจปัจจุบัน';

  @override
  String get aiQuotaPlusPlan => 'แพ็กเกจ Plus';

  @override
  String get aiQuotaPlanUnknown => 'ยังไม่ยืนยันแพ็กเกจ';

  @override
  String get aiQuotaNextReset => 'รีเซ็ตครั้งถัดไป';

  @override
  String get aiQuotaViewUsage => 'ดูการใช้งาน';

  @override
  String get aiQuotaFreePlanLimitMessage =>
      'อัปเกรดเป็น Plus เพื่อรับเครดิต AI เพิ่มเติม';

  @override
  String get aiQuotaWaitForResetMessage =>
      'สามารถใช้ AI ได้อีกครั้งหลังเครดิตรีเซ็ต';

  @override
  String get premiumBenefitPronunciationEvaluation =>
      'การประเมินการพูดตามด้วย AI';

  @override
  String get usageCurrentDay => 'วันนี้';

  @override
  String get usageCurrentWeek => 'สัปดาห์นี้';

  @override
  String get usageCurrentMonth => 'เดือนนี้';

  @override
  String get importCloudSubtitle => 'นำเข้าจากคลาวด์ไดรฟ์';

  @override
  String get importVideoFromGallery => 'นำเข้าจากแกลเลอรี';

  @override
  String get selectVideo => 'เลือกวิดีโอ';

  @override
  String get pickVideoFailed =>
      'ไม่สามารถอ่านวิดีโอได้ โปรดตรวจสอบสิทธิ์เข้าถึงคลังภาพแล้วลองอีกครั้ง';

  @override
  String get cloudBadge => 'คลาวด์';

  @override
  String get cloudConnectHint =>
      'เลือกโฟลเดอร์เพื่อสร้างคอลเลกชัน เสียงและวิดีโอใหม่จะปรากฏขึ้นอัตโนมัติ ไฟล์จะดาวน์โหลดเมื่อคุณแตะเท่านั้น';

  @override
  String get cloudCreate => 'สร้างจาก Cloud Drive';

  @override
  String get cloudSubscribe => 'สมัครสมาชิกโฟลเดอร์นี้';

  @override
  String get cloudRefreshHint => 'แตะชื่อเรื่องสองครั้งเพื่อรีเฟรช';

  @override
  String get cloudEmpty => 'ยังไม่มีเสียงหรือวิดีโอในโฟลเดอร์นี้';

  @override
  String get cloudError =>
      'ไม่สามารถอ่านโฟลเดอร์คลาวด์ได้ โปรดลองอีกครั้งภายหลัง';

  @override
  String get cloudConnected => 'เชื่อมต่อแล้ว';

  @override
  String get cloudDisconnected => 'ยกเลิกการเชื่อมต่อแล้ว';

  @override
  String get cloudBoundAccount => 'บัญชีที่เชื่อมอยู่';

  @override
  String get cloudLoginHint =>
      'ลงชื่อเข้าใช้ Baidu Netdisk ด้วยบัญชีด้านล่าง บัญชีอื่นไม่สามารถใช้แทนได้';

  @override
  String get cloudDisconnectHint =>
      'คอลเลกชัน Baidu Netdisk ทั้งหมดบนอุปกรณ์นี้จะหยุดซิงก์ ไฟล์ที่ดาวน์โหลดไว้จะยังคงอยู่ในอุปกรณ์นี้';

  @override
  String get cloudDisconnectFailed =>
      'ยกเลิกการเชื่อมต่อไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get cloudWrongLogin =>
      'บัญชีไม่ถูกต้อง ลงชื่อเข้าใช้ด้วยบัญชีด้านล่าง';

  @override
  String get cloudReconnect =>
      'เชื่อมต่อบัญชี Baidu Netdisk ที่ใช้สร้างคอลเลกชันนี้';

  @override
  String get cloudNetwork =>
      'ไม่สามารถเชื่อมต่อไดรฟ์ได้ โปรดตรวจสอบเครือข่ายแล้วลองใหม่';

  @override
  String get cloudMissingFolder =>
      'ไม่พบโฟลเดอร์ ตรวจสอบว่าโฟลเดอร์ถูกย้ายหรือลบหรือไม่';

  @override
  String get cloudRateLimited => 'คำขอมากเกินไป โปรดลองอีกครั้งภายหลัง';

  @override
  String get cloudAccountChanged => 'กลับไปใช้บัญชีที่สร้างคอลเลกชันนี้';

  @override
  String get cloudAuthFailed =>
      'การอนุญาตไม่สมบูรณ์ โปรดเชื่อมต่อ Baidu Netdisk อีกครั้ง';

  @override
  String get cloudRemove =>
      'ลบข้อมูลในเครื่องและการดาวน์โหลดหรือไม่? ไฟล์บนคลาวด์จะยังอยู่';

  @override
  String get premiumFairUseNote =>
      'ข้อจำกัดการใช้งานตามสมควรมีไว้เพื่อป้องกันการใช้ในทางที่ผิดและรักษาประสบการณ์ที่เชื่อถือได้สำหรับทุกคน การเรียนรู้ตามปกติไม่ได้รับผลกระทบ';

  @override
  String get aiQuotaFreePlan => 'แพ็กเกจฟรี';

  @override
  String get aiQuotaPaceTitle => 'ใช้คำอธิบาย AI ตามต้องการ';

  @override
  String get aiQuotaPaceBody =>
      'ช่วงนี้มีการใช้ AI บ่อยครั้ง ปิดการแสดงอัตโนมัติสำหรับรายการที่คุณใช้ไม่บ่อยเพื่อลดคำขอ AI คุณยังเปิดเองได้';

  @override
  String get aiQuotaPaceHint =>
      'ปิดการแสดงอัตโนมัติในการตั้งค่าการเรียนรู้แล้ว คุณยังเปิดคำอธิบาย AI เองได้';

  @override
  String get aiQuotaPauseTitle => 'AI กำลังพักสักครู่';

  @override
  String get aiQuotaPauseBody =>
      'AI ถูกพักชั่วคราวเนื่องจากใช้งานบ่อย จะกลับมาทำงานอัตโนมัติ';

  @override
  String get aiQuotaResumeAt => 'กลับมาใช้งานได้เมื่อ';

  @override
  String get aiQuotaPauseMessage => 'AI ถูกพักชั่วคราวและจะกลับมาอัตโนมัติ';

  @override
  String get aiQuotaPausedRecording =>
      'การรู้จำบนคลาวด์ถูกพัก บันทึกเสียงของคุณแล้ว';

  @override
  String get premiumBenefitMultiDeviceSync => 'ซิงก์หลายอุปกรณ์';

  @override
  String get collectionContentLoading => 'กำลังโหลดเนื้อหา…';

  @override
  String get collectionContentLoadFailed =>
      'โหลดเนื้อหาไม่สำเร็จ ดึงลงเพื่อลองใหม่';

  @override
  String get collectionContentLoadFailedBadge => 'โหลดไม่สำเร็จ';

  @override
  String get podcastRefreshFailedBadge => 'รีเฟรชไม่สำเร็จ';

  @override
  String removeFromCollectionBatchConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลบ $count รายการ?',
      one: 'ลบ 1 รายการ?',
    );
    return '$_temp0';
  }

  @override
  String get favoriteReviewAdvanceMode => 'โหมดทบทวน';

  @override
  String get favoriteReviewAdvanceModeManual => 'กำหนดเอง';

  @override
  String get favoriteReviewAdvanceModeAuto => 'อัตโนมัติ';

  @override
  String get favoriteReviewAutoAdvanceDelay => 'เวลารอ';

  @override
  String get favoriteReviewAutoAdvanceDelayHint =>
      'หน่วงก่อนดำเนินการอัตโนมัติครั้งถัดไป';

  @override
  String favoriteReviewAutoAdvanceDelaySeconds(int seconds) {
    return '$seconds วิ';
  }

  @override
  String get favoriteReviewAutoAdvanceCountdown =>
      'ทำงานอัตโนมัติเมื่อนับถอยหลังครบ';

  @override
  String get feedback => 'ข้อเสนอแนะและคำแนะนำ';

  @override
  String get feedbackHint => 'แบ่งปันข้อเสนอแนะหรืออธิบายปัญหาที่คุณพบ';

  @override
  String get feedbackAdd => 'เพิ่มไฟล์แนบ';

  @override
  String get feedbackPrivacy => 'สูงสุด 10 ไฟล์แนบ รวมไม่เกิน 100 MB';

  @override
  String get feedbackLogin => 'ลงชื่อเข้าใช้เพื่อส่งข้อเสนอแนะ';

  @override
  String get feedbackSubmit => 'ส่งข้อเสนอแนะ';

  @override
  String get feedbackSubmitting => 'กำลังส่ง…';

  @override
  String get feedbackSuccess => 'ขอบคุณสำหรับข้อเสนอแนะ!';

  @override
  String get feedbackFailed => 'ส่งไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get feedbackInvalid => 'ตรวจสอบการเข้าถึงไฟล์ จำนวน และขนาด';

  @override
  String get rateOnAppStore => 'ให้คะแนนบน App Store';

  @override
  String get rateOnGooglePlay => 'ให้คะแนนบน Google Play';

  @override
  String get favoriteSignInRequiredTitle =>
      'ลงชื่อเข้าใช้เพื่อบันทึกรายการโปรด';

  @override
  String get favoriteSignInRequiredMessage =>
      'รายการโปรดซิงก์กับบัญชีของคุณ ลงชื่อเข้าใช้เพื่อบันทึก';

  @override
  String get playGapTitle => 'เล่นช่องว่างระหว่างประโยค';

  @override
  String get playGapDescription =>
      'เล่นภาพและเสียงระหว่างประโยคเพื่อไม่ให้วิดีโอกระโดด';

  @override
  String get playGapVideoTitle => 'สื่อวิดีโอ';

  @override
  String get playGapAudioTitle => 'สื่อเสียง';

  @override
  String get skipSilenceTakenOverByPlayGap =>
      'แทนที่ด้วยการเล่นช่องว่างสำหรับวิดีโอและเสียง จึงไม่ข้ามความเงียบ';

  @override
  String get userSyncTitle => 'เปิดใช้การซิงก์';

  @override
  String get userSyncDeferredSetupHint => 'สามารถตั้งค่าภายหลังได้ในการตั้งค่า';

  @override
  String get userSyncStartFromSettings => 'เริ่มซิงก์';

  @override
  String get userSyncResetStateTitle => 'รีเซ็ตสถานะการซิงก์';

  @override
  String get userSyncResetStateMessage =>
      'การดำเนินการนี้จะล้างความคืบหน้าการซิงก์และรายการอัปโหลดที่รอดำเนินการบนอุปกรณ์นี้ เก็บข้อมูลในเครื่องไว้ และเริ่มตั้งค่าการซิงก์ใหม่ การเปลี่ยนแปลงที่ยังไม่ถึงคลาวด์จะสูญหาย';

  @override
  String get userSyncResetStateConfirm => 'รีเซ็ต';

  @override
  String get userSyncResetStateDone =>
      'รีเซ็ตสถานะการซิงก์แล้ว กำลังเริ่มการซิงก์ใหม่';

  @override
  String get userSyncResetStateFailed =>
      'รีเซ็ตสถานะการซิงก์ไม่ได้ ตรวจสอบบันทึก';

  @override
  String get userSyncScope =>
      'การสมัครสมาชิกและข้อมูลการเรียนรู้ของคอลเลกชันที่แชร์และพอดแคสต์จะซิงก์ ส่วนคอลเลกชันในเครื่องจะไม่ซิงก์';

  @override
  String get userSyncCloud => 'ใช้การสมัครสมาชิกคลาวด์';

  @override
  String get userSyncMerge => 'รวมทั้งสองฝั่ง';

  @override
  String get userSyncLocal => 'ใช้อุปกรณ์นี้';

  @override
  String get userSyncStart => 'เริ่มซิงก์';

  @override
  String get userSyncLater => 'ภายหลัง';

  @override
  String get userSyncFailed =>
      'ซิงก์ไม่สำเร็จ ลองใหม่ หรืออัปเดตแอปหากโปรโตคอลไม่รองรับ';

  @override
  String get userSyncCollectionPending =>
      'คอลเลกชันที่แชร์ (กำลังรอรายละเอียด)';

  @override
  String get userSyncSettingsTitle => 'ซิงก์หลายอุปกรณ์';

  @override
  String get userSyncSettingsOn => 'เปิด';

  @override
  String get userSyncSettingsOff => 'ปิด';

  @override
  String get userSyncMasterSwitchTitle => 'ซิงก์ข้ามอุปกรณ์';

  @override
  String get userSyncMasterSwitchSubtitle =>
      'ซิงก์ข้อมูลระหว่างอุปกรณ์ที่ลงชื่อเข้าใช้บัญชีเดียวกัน';

  @override
  String get userSyncMembersOnlySubtitle =>
      'ฟีเจอร์ Plus อัปเกรดเพื่อซิงก์ข้ามอุปกรณ์';

  @override
  String get userSyncMembersOnlyTitle => 'การซิงก์หลายอุปกรณ์เป็นฟีเจอร์ Plus';

  @override
  String get userSyncMembersOnlyMessage =>
      'อัปเกรดเป็น Plus เพื่อซิงก์การสมัครสมาชิก รายการโปรด ความคืบหน้าการเรียนรู้ และเวลาเรียนข้ามอุปกรณ์';

  @override
  String get userSyncViewMembership => 'ดู Plus';

  @override
  String get userSyncSignInRequiredTitle => 'ลงชื่อเข้าใช้เพื่อซิงก์';

  @override
  String get userSyncSignInRequiredMessage => 'การซิงก์หลายอุปกรณ์ต้องใช้บัญชี';

  @override
  String get userSyncMembershipPaused =>
      'สมาชิก Plus ของคุณสิ้นสุดแล้ว การซิงก์จึงหยุดชั่วคราว จะกลับมาเมื่อต่ออายุ';

  @override
  String get userSyncContentSection => 'สิ่งที่ซิงก์';

  @override
  String get userSyncCategoryCollections => 'คอลเลกชันที่สมัครสมาชิก';

  @override
  String get userSyncCategoryCollectionsSubtitle =>
      'คอลเลกชันที่แชร์ พอดแคสต์ และคอลเลกชันคลาวด์ไดรฟ์';

  @override
  String get userSyncCategoryFavorites => 'รายการโปรด';

  @override
  String get userSyncCategoryFavoritesSubtitle =>
      'ประโยค คำ วลี และความคืบหน้าการทบทวน';

  @override
  String get userSyncCategoryLearningProgress => 'ความคืบหน้าการเรียนรู้';

  @override
  String get userSyncCategoryStudyTime => 'เวลาเรียน';

  @override
  String get userSyncContentFooter =>
      'เสียงและประโยคที่บันทึกในคอลเลกชันในเครื่องจะไม่ซิงก์';

  @override
  String get userSyncStatusSection => 'สถานะ';

  @override
  String get userSyncNeverSynced => 'ยังไม่ได้ซิงก์';

  @override
  String get userSyncNow => 'ซิงก์เลย';

  @override
  String get userSyncSyncingNow => 'กำลังซิงก์…';

  @override
  String get userSyncRetrying => 'ซิงก์ไม่สำเร็จ กำลังลองใหม่โดยอัตโนมัติ';

  @override
  String get userSyncSignInExpired =>
      'เซสชันลงชื่อเข้าใช้ของคุณหมดอายุ โปรดลงชื่อเข้าใช้อีกครั้ง';

  @override
  String get userSyncSignOutPendingMessage =>
      'ข้อมูลการเรียนรู้บางส่วนยังไม่ได้ซิงก์ขึ้นคลาวด์ แนะนำให้ซิงก์ก่อนออกจากระบบ';

  @override
  String get userSyncSyncAndSignOut => 'ซิงก์แล้วออกจากระบบ';

  @override
  String get userSyncSignOutDirectly => 'ออกจากระบบเลย';

  @override
  String get userSyncSignOutSyncFailed =>
      'ซิงก์ไม่เสร็จ ตรวจสอบการเชื่อมต่อแล้วลองใหม่';

  @override
  String get authWelcomeBackTitle => 'ยินดีต้อนรับกลับ';

  @override
  String get authWelcomeBackSubtitle => 'ลงชื่อเข้าใช้เพื่อเรียนภาษาเยอรมันต่อ';

  @override
  String get authLastSignedInAccount => 'บัญชีที่ลงชื่อล่าสุด';

  @override
  String get authContinueSignIn => 'ดำเนินการต่อ';

  @override
  String get authUseAnotherAccount => 'ใช้บัญชีอื่น';

  @override
  String get authSwitchAccountTitle => 'ลงชื่อเข้าใช้ด้วยบัญชีอื่น';

  @override
  String get authSwitchAccountMessage =>
      'การลงชื่อเข้าใช้ด้วยบัญชีอื่นจะล้างข้อมูลการเรียนรู้ทั้งหมดบนอุปกรณ์นี้ (คอลเลกชัน เสียง รายการโปรด และบันทึกการเรียน) และคืนค่าเป็นแอปที่เพิ่งติดตั้ง การดำเนินการนี้ย้อนกลับไม่ได้ และข้อมูลที่ยังไม่ซิงก์ขึ้นคลาวด์จะสูญหาย';

  @override
  String get authSwitchAccountConfirm => 'ดำเนินการต่อ';

  @override
  String get authAccountMismatchTitle => 'เปลี่ยนบัญชี';

  @override
  String authAccountMismatchMessage(String account) {
    return 'บัญชีนี้ต่างจากบัญชีที่คุณลงชื่อเข้าใช้ล่าสุด ($account) หากดำเนินการต่อจะล้างข้อมูลการเรียนรู้ทั้งหมดบนอุปกรณ์นี้และคืนค่าเป็นแอปที่เพิ่งติดตั้ง การดำเนินการนี้ย้อนกลับไม่ได้';
  }

  @override
  String get authAccountMismatchConfirm => 'ล้างข้อมูลและดำเนินการต่อ';

  @override
  String get authAccountMismatchCancel => 'ยกเลิกการลงชื่อเข้าใช้';

  @override
  String get authResettingLocalData => 'กำลังล้างข้อมูลบนอุปกรณ์นี้…';

  @override
  String get authResetLocalDataDone =>
      'เปลี่ยนบัญชีแล้ว ข้อมูลบนอุปกรณ์นี้ถูกล้าง';

  @override
  String get authResetLocalDataFailed =>
      'ล้างข้อมูลบนอุปกรณ์นี้ไม่สำเร็จ ออกจากระบบบัญชีใหม่แล้ว โปรดลองอีกครั้ง';

  @override
  String userSyncLastSynced(String time) {
    return 'ซิงก์ล่าสุด: $time';
  }

  @override
  String get pushSection => 'การแจ้งเตือนแบบพุชบนอุปกรณ์นี้';

  @override
  String get pushToggle => 'รับการแจ้งเตือนแบบพุช';

  @override
  String get pushDescription =>
      'อนุญาตให้แจ้งเตือนการเรียนและข้อเสนอพิเศษบนอุปกรณ์นี้';

  @override
  String get pushPending => 'การเปลี่ยนแปลงรอดำเนินการ แตะเพื่อลองอีกครั้ง';

  @override
  String get sortManual => 'ลำดับเอง';

  @override
  String get dragToReorder => 'ลากเพื่อจัดลำดับใหม่';

  @override
  String get manualOrderSaveFailed =>
      'บันทึกลำดับใหม่ไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String userSyncResetStatePending(int count) {
    return 'การเปลี่ยนแปลงที่ยังไม่ได้ส่ง $count รายการจะถูกละทิ้ง';
  }

  @override
  String get userSyncIdentityHalted =>
      'การซิงก์หยุดชั่วคราวเพราะบันทึกการซิงก์ของอุปกรณ์นี้ไม่ตรงกับคลาวด์ ข้อมูลในเครื่องและการเปลี่ยนแปลงที่ยังไม่ได้ส่งถูกเก็บไว้';

  @override
  String get listenAndRepeatAutoPlaybackPromptTitle =>
      'เล่นเสียงบันทึกซ้ำอัตโนมัติหลังพูดตามหรือไม่?';

  @override
  String get listenAndRepeatAutoPlaybackPromptMessage =>
      'เมื่อเปิดใช้งาน ระบบจะเล่นเสียงบันทึกของคุณอัตโนมัติหลังพูดตามแต่ละประโยค เพื่อให้ตรวจสอบการออกเสียงได้ทันที เปลี่ยนได้ทุกเมื่อในการตั้งค่า';

  @override
  String get favoriteReviewAutoAdvancePromptTitle =>
      'เลื่อนการ์ดทบทวนรายการโปรดอัตโนมัติหรือไม่?';

  @override
  String get favoriteReviewAutoAdvancePromptMessage =>
      'เมื่อเปิดใช้งาน การ์ดจะพลิกและเลื่อนไปอัตโนมัติ ปรับได้ทุกเมื่อในการตั้งค่าการทบทวน';

  @override
  String get studyFavoriteSentences => 'ประโยคที่บันทึก';

  @override
  String get studyFavoriteVocabulary => 'คำศัพท์ที่บันทึก';

  @override
  String get favoriteReviewStudyPageMinDueCount => 'แสดงในหน้าศึกษา';

  @override
  String get favoriteReviewStudyPageMinDueCountHint =>
      'ประโยคและคำศัพท์ที่บันทึกจะแสดงทีละรายการเมื่อถึงกำหนดครบจำนวนนี้';

  @override
  String favoriteReviewStudyPageMinDueCountValue(int count) {
    return '$count รายการครบกำหนด';
  }

  @override
  String get autoPlayListenAndRepeatRecordingToggle =>
      'เล่นเสียงพูดตามซ้ำอัตโนมัติ';

  @override
  String get autoPlayListenAndRepeatRecordingSubtitle =>
      'หลังพูดตามประโยค ระบบจะเล่นเสียงบันทึกของคุณอัตโนมัติเพื่อตรวจการออกเสียง';

  @override
  String get languageGerman => 'ภาษาเยอรมัน';

  @override
  String get subtitleHistory => 'ประวัติคำบรรยาย';

  @override
  String get subtitleHistoryEmpty => 'ยังไม่มีเวอร์ชันคำบรรยายก่อนหน้า';

  @override
  String get subtitleHistoryRestore => 'กู้คืน';

  @override
  String get subtitleHistoryRestored => 'กู้คืนเวอร์ชันนี้แล้ว';

  @override
  String get subtitleHistoryFailed => 'กู้คืนไม่สำเร็จ';

  @override
  String get subtitleHistoryHint =>
      'คำบรรยายเดิมจะถูกเก็บไว้ที่นี่ก่อนถูกแทนที่';

  @override
  String subtitleHistoryMeta(int sentences, int words) {
    return '$sentences ประโยค · $words คำ';
  }

  @override
  String get chooseSubtitleTrack => 'เลือกแทร็กคำบรรยาย';

  @override
  String get chooseSubtitleTrackHint =>
      'เลือกแทร็กคำบรรยายแบบข้อความที่จะแยก แทร็กภาษาเยอรมันจะอยู่ก่อน และข้ามคำบรรยายแบบภาพและแบบบังคับแล้ว';

  @override
  String get subtitleTrackUnknownLanguage => 'ไม่ระบุภาษา';

  @override
  String get subtitleTrackUntitled => 'ไม่มีชื่อ';

  @override
  String customAiSavedSwitch(String label) {
    return 'บันทึกและสลับไปที่ \"$label\"';
  }

  @override
  String customAiSwitched(String label) {
    return 'สลับไปที่ \"$label\"';
  }

  @override
  String get customAiTitle => 'โมเดล AI ที่กำหนดเอง';

  @override
  String get customAiAdd => 'เพิ่มโปรไฟล์';

  @override
  String get customAiIntro1 =>
      'บันทึกปลายทางที่เข้ากันได้กับ OpenAI หลายชุดได้ (Base URL / API Key / โมเดล)';

  @override
  String get customAiIntro2 =>
      'แตะโปรไฟล์ในรายการเพื่อสลับ การแปล การวิเคราะห์ การจัดกลุ่มความหมาย การค้นหา การประเมิน และผู้ช่วย AI จะเปลี่ยนไปใช้ทันที';

  @override
  String get customAiEmpty => 'ยังไม่มีโปรไฟล์ที่บันทึก';

  @override
  String get customAiEmptyHint =>
      'เพิ่มโปรไฟล์แล้วฟีเจอร์ AI จะใช้โมเดลของคุณทันที';

  @override
  String get customAiCurrent => 'ปัจจุบัน';

  @override
  String get customAiEdit => 'แก้ไข';

  @override
  String get customAiUrlRequired => 'กรุณากรอก Base URL ก่อน';

  @override
  String get customAiEmptyModels => 'ปลายทางส่งรายการโมเดลว่างกลับมา';

  @override
  String customAiModelsFetched(int count) {
    return 'ดึงโมเดลได้ $count รายการ เลือกด้านล่าง';
  }

  @override
  String get customAiUrlModelRequired => 'กรุณากรอก Base URL และโมเดล';

  @override
  String customAiSaveFailed(String error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get customAiDeleteTitle => 'ลบโปรไฟล์นี้?';

  @override
  String customAiDeleteBody(String label) {
    return '\"$label\" จะถูกลบออกจากรายการ หากเป็นโปรไฟล์ปัจจุบัน ฟีเจอร์ AI จะสลับไปใช้โปรไฟล์อื่นหรือกลับไปใช้โมเดลเริ่มต้น';
  }

  @override
  String get customAiCancel => 'ยกเลิก';

  @override
  String get customAiDelete => 'ลบ';

  @override
  String get customAiEditTitle => 'แก้ไขโปรไฟล์ AI';

  @override
  String get customAiNewTitle => 'เพิ่มโปรไฟล์ AI';

  @override
  String get customAiEditorIntro =>
      'ใส่ปลายทางที่เข้ากันได้กับ OpenAI ของคุณ เมื่อบันทึกจะสลับเป็นโปรไฟล์ปัจจุบันทันที การแปล การวิเคราะห์ การจัดกลุ่มความหมาย การค้นหา การประเมิน และผู้ช่วย AI จะใช้โมเดลนี้';

  @override
  String get customAiNameOptional => 'ชื่อ (ไม่บังคับ)';

  @override
  String get customAiNameExample => 'เช่น DeepSeek official';

  @override
  String get customAiShow => 'แสดง';

  @override
  String get customAiHide => 'ซ่อน';

  @override
  String get customAiModel => 'โมเดล';

  @override
  String get customAiRefreshing => 'กำลังรีเฟรช…';

  @override
  String get customAiRefreshModels => 'รีเฟรชรายการโมเดล';

  @override
  String get customAiPickFromList => 'เลือกจากรายการ';

  @override
  String get customAiSelectModel => 'เลือกโมเดล';

  @override
  String get customAiSaving => 'กำลังบันทึก…';

  @override
  String get customAiSaveAndSwitch => 'บันทึกและสลับ';

  @override
  String get customAiDefaultProfile => 'โมเดลเริ่มต้นในแอป';

  @override
  String get customAiDefaultProfileHint =>
      'ใช้โมเดลเริ่มต้นของระบบ ไม่ส่งคีย์ API ภายนอก';

  @override
  String get customAiUsingDefault => 'กำลังใช้โมเดลเริ่มต้นในแอป';

  @override
  String get customAiSwitchedDefault => 'สลับกลับไปใช้โมเดลเริ่มต้นในแอปแล้ว';

  @override
  String get customAiTestConnection => 'ทดสอบการเชื่อมต่อ';

  @override
  String get customAiTesting => 'กำลังทดสอบ…';

  @override
  String customAiTestSuccess(int ms) {
    return 'เชื่อมต่อสำเร็จ ($ms ms)';
  }

  @override
  String get customAiConfiguredModel => 'โมเดลที่ตั้งค่า';

  @override
  String get customAiActualModel => 'โมเดลที่ส่งกลับจริง';

  @override
  String get customAiActualModelUnknown => 'ปลายทางไม่ได้ส่งชื่อโมเดลกลับ';

  @override
  String get customAiActualModelDifferent => 'ต่างจากที่ตั้งค่า';

  @override
  String customAiLastActualModel(String model) {
    return 'โมเดลที่ส่งกลับล่าสุด: $model';
  }

  @override
  String get customAiNoActualModelYet => 'ยังไม่มีการรายงานโมเดลจริง';

  @override
  String customAiConnectivityFailed(String message) {
    return 'ทดสอบการเชื่อมต่อล้มเหลว: $message';
  }

  @override
  String customAiRequestFailed(String message) {
    return 'คำขอ AI ที่ตั้งค่าเองล้มเหลว: $message';
  }

  @override
  String get settingsDefaultModel => 'โมเดลเริ่มต้น';

  @override
  String dictAiArticleCases(String nom, String akk, String dat, String gen) {
    return 'คำนำหน้านามตามกรณี: Nom. $nom · Akk. $akk · Dat. $dat · Gen. $gen';
  }

  @override
  String dictAiPluralCases(String nom, String akk, String dat, String gen) {
    return 'คำนำหน้านามพหูพจน์ตามกรณี: Nom. $nom · Akk. $akk · Dat. $dat · Gen. $gen';
  }

  @override
  String get favoritesExportAnkiAudioOption => 'แนบเสียงต้นฉบับ (ZIP)';

  @override
  String get favoritesExportAnkiAudioOptionHint =>
      'ตัดเสียงตามเวลาของประโยคให้การ์ด Anki เล่นเสียงต้นฉบับได้';

  @override
  String get favoritesExportAnkiAudioHint =>
      'ใช้ notes.txt ในการนำเข้า และคัดลอกไฟล์ใน media/ ไปที่ collection.media ของ Anki ก่อน';

  @override
  String get dictationPracticeTitle => 'ฝึกเขียนตามคำบอก';

  @override
  String get dictationPracticePrompt =>
      'ฟังแล้วพิมพ์ประโยคภาษาเยอรมันที่ได้ยิน';

  @override
  String get dictationPracticePlay => 'เล่นประโยค';

  @override
  String get dictationPracticeInputHint => 'พิมพ์ประโยคภาษาเยอรมันที่นี่';

  @override
  String get dictationPracticeCheck => 'ตรวจสอบ';

  @override
  String get dictationPracticeRetry => 'ฟังอีกครั้ง';

  @override
  String dictationPracticeScore(int correct, int total, int percent) {
    return 'ถูก $correct/$total · $percent%';
  }

  @override
  String dictationPracticeUmlautHint(String words) {
    return 'ตัวอักษรพิเศษ: $words — เขียน ä/ö/ü/ß';
  }

  @override
  String get dictationPracticeWrongTitle => 'คำที่ต้องแก้';

  @override
  String get dictationPracticeAllCorrect => 'ถูกทั้งหมด!';

  @override
  String get dictationModeLabel => 'เกณฑ์ตรวจ';

  @override
  String get dictationModeLenient => 'ผ่อนปรน (ฟังเข้าใจ)';

  @override
  String get dictationModeStandard => 'อักษรเยอรมัน';

  @override
  String get dictationModeExam => 'สอบ (รวมเครื่องหมาย)';

  @override
  String get dictationPracticeBlank => 'กรุณาพิมพ์ก่อน';

  @override
  String dictationPracticeExtraHint(String words) {
    return 'คำที่พิมพ์เกิน: $words';
  }

  @override
  String get subtitleShowTranslation =>
      'คำบรรยายสองภาษา (เยอรมัน + คำแปลภาษาแม่)';

  @override
  String get subtitleShowTranslationHint =>
      'แสดงคำแปลภาษาแม่ในรายการคำบรรยายทั้งหมด ใช้โควตาการแปล AI';

  @override
  String get wrongWordsTitle => 'สมุดคำผิด';

  @override
  String get wrongWordsEmpty =>
      'ยังไม่มีคำผิด คำที่เขียนผิดในการเขียนตามคำบอกจะถูกรวบรวมที่นี่';

  @override
  String get wrongWordsClear => 'ล้างสมุดคำผิด';

  @override
  String get wrongWordsClearConfirm => 'ล้างคำผิดทั้งหมดหรือไม่';

  @override
  String get wrongWordsSourceDictation => 'เขียนตามคำบอก';

  @override
  String get wrongWordsSettingsSubtitle =>
      'คำที่ผิดในการเขียนตามคำบอกจะถูกรวบรวมอัตโนมัติ';

  @override
  String get cefrListeningTitle => 'แบบทดสอบการฟัง CEFR';

  @override
  String get cefrListeningIntro =>
      'ฟังเสียงแล้วเลือกคำตอบที่ถูกต้อง 12 ข้อ ประมาณ 3 นาที ผลใช้เพื่อประเมินตนเองเท่านั้น';

  @override
  String get cefrListeningPlay => 'เล่นเสียง';

  @override
  String cefrListeningQuestion(int current, int total) {
    return 'ข้อ $current/$total';
  }

  @override
  String get cefrListeningNext => 'ถัดไป';

  @override
  String get cefrListeningFinish => 'ดูผลลัพธ์';

  @override
  String cefrListeningResult(int correct, int total) {
    return 'ตอบถูก $correct/$total';
  }

  @override
  String cefrListeningLevelLabel(String level) {
    return 'ระดับโดยประมาณ: $level';
  }

  @override
  String get cefrListeningBelowA1 => 'ต่ำกว่า A1';

  @override
  String get cefrListeningRetry => 'ทำใหม่';

  @override
  String get cefrListeningSettingsSubtitle =>
      'แบบทดสอบการฟัง 12 ข้อเพื่อประเมินระดับ CEFR';

  @override
  String get cefrListeningNoAnswer => 'กรุณาเลือกคำตอบก่อน';

  @override
  String get pronunciationDrillTitle => 'ฝึกการออกเสียง';

  @override
  String get pronunciationDrillIntro =>
      'ฟังคำที่ต่างกันเล็กน้อยแล้วเลือกคำที่ได้ยิน หลังตอบแล้วสามารถอัดเสียงเพื่อให้คะแนนการออกเสียงตาม';

  @override
  String get pronunciationDrillPlay => 'เล่นเสียง';

  @override
  String get pronunciationDrillNext => 'ถัดไป';

  @override
  String get pronunciationDrillFinish => 'ดูผลลัพธ์';

  @override
  String pronunciationDrillScore(int correct, int total) {
    return 'ตอบถูก $correct/$total';
  }

  @override
  String get pronunciationDrillRetry => 'ฝึกอีกครั้ง';

  @override
  String get pronunciationDrillSettingsSubtitle =>
      'แบบฝึกเสียงสระ สระผสม ich-Laut และเสียงท้ายคำ พร้อมให้คะแนนการออกเสียงตาม';

  @override
  String get speechRegionTitle => 'ภาษาถิ่นเยอรมัน';

  @override
  String get speechRegionSubtitle =>
      'ปรับคำออสเตรีย/สวิสให้เป็นมาตรฐานตอนให้คะแนน (เช่น Jänner/Januar, Velo/Fahrrad) และการถอดเสียงภาษาเยอรมันจะเพิ่มพรอมป์ตามภูมิภาค โดยใช้ภาษา de เป็น พื้นฐาน';

  @override
  String get pronunciationDrillRecord => 'อัดเสียงและออกเสียงตาม';

  @override
  String get pronunciationDrillRecordStop => 'หยุดอัดเสียง';

  @override
  String get pronunciationDrillProcessing => 'กำลังให้คะแนน…';

  @override
  String pronunciationDrillRecordScore(int score, String text) {
    return 'คะแนนออกเสียงตาม $score% · ได้ยิน: $text';
  }

  @override
  String get pronunciationDrillRecordFailed =>
      'ให้คะแนนเสียงไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get cancellationSurveyTitle => 'ทำไมคุณจึงปิดการต่ออายุอัตโนมัติ?';

  @override
  String cancellationSurveyBody(String date) {
    return 'สมาชิกยังใช้งานได้จนถึง $date';
  }

  @override
  String get cancellationSurveyAvoidAutoRenew =>
      'ฉันแค่ไม่ต้องการต่ออายุอัตโนมัติ';

  @override
  String get cancellationSurveyTooExpensive => 'ราคาแพงเกินไป';

  @override
  String get cancellationSurveyLowUsage => 'ฉันใช้งานไม่ค่อยบ่อย';

  @override
  String get cancellationSurveyMissingFeature =>
      'ขาดฟีเจอร์หรือเนื้อหาที่ฉันต้องการ';

  @override
  String get cancellationSurveyBadExperience => 'ฉันพบปัญหา หรือใช้งานยาก';

  @override
  String get cancellationSurveyOther => 'อื่นๆ';

  @override
  String get cancellationSurveyCommentHint => 'มีอะไรจะเสริมไหม? (ไม่บังคับ)';

  @override
  String get cancellationSurveySkip => 'ข้าม';

  @override
  String get cancellationSurveySubmit => 'ส่ง';

  @override
  String get premiumWebConfirmTimeout =>
      'ยังไม่ยืนยันการชำระเงิน หากคุณชำระแล้ว สมาชิกจะเปิดใช้งานในไม่ช้า กรุณาอย่าชำระซ้ำ';

  @override
  String deleteConfirmTitle(String name) {
    return 'ลบ \"$name\"?';
  }

  @override
  String get deleteLearningDataKeepFileHint =>
      'บันทึกการเรียนรู้ ประโยคและคำศัพท์ที่บันทึกไว้จะถูกลบด้วย ดำเนินการนี้ย้อนกลับไม่ได้ ไฟล์สื่อจะยังคงอยู่';

  @override
  String get favoritesEditVocabulary => 'แก้ไข';

  @override
  String get favoritesEditVocabularyLabel => 'ข้อความที่แสดง';

  @override
  String get favoritesEditVocabularyEmpty => 'ข้อความต้องไม่ว่าง';

  @override
  String favoritesEditVocabularyTooLong(int max) {
    return 'ไม่เกิน $max ตัวอักษร';
  }

  @override
  String get feedbackEmailHint => 'คุณสามารถส่งอีเมลถึงเราได้เช่นกัน';

  @override
  String get senseGroupWordTimestampsMissing =>
      'ซับไตเติลที่นำเข้ามาไม่มี timestamp ระดับคำ จึงไม่สามารถเล่นเป็นท่อนได้ ลองใช้การถอดเสียงบนคลาวด์';

  @override
  String get discoverCategoryAll => 'ทั้งหมด';

  @override
  String get removeCollection => 'นำออก';

  @override
  String removeCollectionConfirmTitle(String name) {
    return 'นำออก \"$name\"?';
  }

  @override
  String get deleteLearningDataHint =>
      'บันทึกการเรียนรู้ ประโยคและคำศัพท์ที่บันทึกไว้จะถูกลบด้วย ดำเนินการนี้ย้อนกลับไม่ได้';

  @override
  String get authBrowserSignInPending => 'ลงชื่อเข้าใช้ให้เสร็จในเบราว์เซอร์';

  @override
  String get subtitleSplitAtCursor => 'แยกที่เคอร์เซอร์';

  @override
  String get removeCloudCollectionHint =>
      'บันทึกการเรียนรู้ ประโยคและคำศัพท์ที่บันทึกไว้จะถูกลบด้วย ดำเนินการนี้ย้อนกลับไม่ได้ ไฟล์ในคลาวด์ไดรฟ์ของคุณจะไม่ได้รับผลกระทบ';

  @override
  String get mediaNotDownloadedTapToDownload =>
      'ยังไม่ได้ดาวน์โหลด แตะที่นี่เพื่อดาวน์โหลด';

  @override
  String get mediaFailedTapToRetry =>
      'ดาวน์โหลดล้มเหลว แตะที่นี่เพื่อลองอีกครั้ง';

  @override
  String get favoriteSentenceTextPending =>
      'เปิดและดาวน์โหลดสื่อและซับไตเติลเพื่อแสดงประโยคนี้';

  @override
  String get authEraseLocalDataFailed =>
      'ไม่สามารถลบข้อมูลในอุปกรณ์นี้ได้ กรุณาลองอีกครั้ง';

  @override
  String get englishLevelTitle => 'ระดับภาษาอังกฤษ';

  @override
  String englishLevelRange(String low, String high) {
    return '$low–$high';
  }

  @override
  String get englishLevelCurrent => 'ระดับปัจจุบัน';

  @override
  String get englishLevelNotSet => 'ยังไม่ได้ตั้ง';

  @override
  String get englishLevelNotSetTitle => 'ยังไม่มีระดับภาษาอังกฤษ';

  @override
  String get englishLevelNotSetHint =>
      'ทำแบบทดสอบการฟัง (ประมาณ 3–5 นาที) หรือตั้งระดับด้วยตัวเอง';

  @override
  String get englishLevelSourceAssessment => 'จากแบบทดสอบการฟังของคุณ';

  @override
  String get englishLevelSourceManual => 'คุณตั้งเอง';

  @override
  String get englishLevelSourceSelfAssessment => 'อิงจากการประเมินด้วยตัวเอง';

  @override
  String englishLevelLastAssessed(String date) {
    return 'ทดสอบล่าสุด: $date';
  }

  @override
  String get englishLevelSetManually => 'ตั้งระดับเอง';

  @override
  String get englishLevelManualTitle => 'เลือกระดับของคุณ';

  @override
  String get englishLevelManualHint =>
      'เลือกระดับที่อธิบายสิ่งที่คุณฟังเข้าใจได้ใกล้เคียงที่สุด';

  @override
  String englishLevelUpdated(String level) {
    return 'ตั้งระดับภาษาอังกฤษเป็น $level แล้ว';
  }

  @override
  String get englishLevelTakeTest => 'ทำแบบทดสอบ';

  @override
  String get englishLevelPreA1Description => 'แทบไม่เข้าใจภาษาอังกฤษที่พูด';

  @override
  String get englishLevelA1Description =>
      'เข้าใจได้เฉพาะคำง่ายๆ และประโยคสั้นๆ';

  @override
  String get englishLevelA2Description =>
      'เข้าใจบทสนทนาประจำวันที่ช้าและง่ายได้';

  @override
  String get englishLevelB1Description =>
      'เข้าใจประเด็นหลักของหัวข้อที่คุ้นเคยได้';

  @override
  String get englishLevelB2Description =>
      'เข้าใจบทสนทนาที่ค่อนข้างซับซ้อนและคำพูดต่อเนื่องได้';

  @override
  String get englishLevelC1PlusDescription =>
      'เข้าใจหัวข้อซับซ้อนและไม่คุ้นเคย รวมถึงรายละเอียดและความหมายแฝงได้';

  @override
  String get levelAssessmentTitle => 'แบบทดสอบการฟัง';

  @override
  String get levelAssessmentStart => 'เริ่มแบบทดสอบ';

  @override
  String get levelAssessmentRestart => 'ทำแบบทดสอบอีกครั้ง';

  @override
  String get levelAssessmentSelfRatingTitle =>
      'ก่อนอื่น ประเมินการฟังของตัวเอง';

  @override
  String get levelAssessmentSelfRatingHint =>
      'ปกติคุณเข้าใจภาษาอังกฤษที่พูดมากแค่ไหน? เลือกตัวเลือกที่ใกล้ที่สุด';

  @override
  String get levelAssessmentSelfRatingNext => 'ดำเนินการต่อ';

  @override
  String get levelAssessmentIntroTitle => 'วิธีทำแบบทดสอบ';

  @override
  String get levelAssessmentIntroListen => 'ฟังโดยไม่มีซับไตเติล';

  @override
  String get levelAssessmentIntroListenDetail =>
      'คลิปยาวประมาณ 5–20 วินาที คุณเล่นแต่ละคลิปได้สองครั้ง';

  @override
  String get levelAssessmentIntroAnswer => 'ตอบคำถามหนึ่งข้อ';

  @override
  String get levelAssessmentIntroAnswerDetail =>
      'ไม่เข้าใจ? เลือก “ฉันฟังไม่ทัน” แทนการเดา';

  @override
  String get levelAssessmentIntroTime => 'ประมาณ 3–5 นาที';

  @override
  String get levelAssessmentExampleLabel => 'ตัวอย่างคำถาม';

  @override
  String get levelAssessmentExampleQuestion =>
      'วันนี้ผู้พูดเดินทางไปทำงานอย่างไร?';

  @override
  String get levelAssessmentExampleOptionWalk => 'เดิน';

  @override
  String get levelAssessmentExampleOptionBus => 'โดยรถประจำทาง';

  @override
  String get levelAssessmentExampleOptionCar => 'โดยรถยนต์';

  @override
  String get levelAssessmentRatingUnsure => 'ฉันไม่แน่ใจระดับของฉัน';

  @override
  String get levelAssessmentUsePreA1 => 'ใช้ระดับนี้';

  @override
  String get levelAssessmentTestAnyway => 'ทำแบบทดสอบต่อไป';

  @override
  String get levelAssessmentPlay => 'เล่นเสียง';

  @override
  String get levelAssessmentPlaying => 'กำลังเล่น…';

  @override
  String levelAssessmentPlaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลือเล่น $count ครั้ง',
      one: 'เหลือเล่น 1 ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get levelAssessmentPlaysUsed => 'เล่นครบแล้ว';

  @override
  String get levelAssessmentPlaybackFailed =>
      'ไม่สามารถเล่นเสียงได้ แตะเพื่อลองอีกครั้ง การเล่นครั้งนี้ไม่ถูกนับ';

  @override
  String get levelAssessmentListenFirst =>
      'คำถามจะปรากฏหลังจากคุณฟังหนึ่งครั้ง';

  @override
  String get levelAssessmentUnsure => 'ฉันฟังไม่ทัน';

  @override
  String get levelAssessmentNext => 'ถัดไป';

  @override
  String get levelAssessmentLoading => 'กำลังโหลดคำถาม';

  @override
  String get levelAssessmentLoadFailed =>
      'ไม่สามารถโหลดคำถามได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get levelAssessmentViewResult => 'ดูผลลัพธ์';

  @override
  String get levelAssessmentKeepGoing => 'ทำต่อ';

  @override
  String get levelAssessmentOfferTitle => 'ผลลัพธ์ของคุณพร้อมแล้ว';

  @override
  String get levelAssessmentOfferMessage =>
      'ตอบคำถามเพิ่มอีกสองสามข้อเพื่อผลลัพธ์ที่แม่นยำขึ้น';

  @override
  String get levelAssessmentExitTitle => 'ออกจากแบบทดสอบ?';

  @override
  String get levelAssessmentExitMessage =>
      'แบบทดสอบยังไม่เสร็จ คุณจึงยังไม่ได้รับผลลัพธ์';

  @override
  String get levelAssessmentExitWithResultMessage =>
      'ผลลัพธ์ที่ได้จนถึงตอนนี้จะถูกบันทึก';

  @override
  String get levelAssessmentExitResultSaved => 'บันทึกผลการทดสอบแล้ว';

  @override
  String get levelAssessmentExitSelfRatingSaved =>
      'แบบทดสอบยังไม่เสร็จ ใช้การประเมินของคุณไปก่อน';

  @override
  String get levelAssessmentExitLevelKept =>
      'แบบทดสอบยังไม่เสร็จ ระดับของคุณไม่เปลี่ยนแปลง';

  @override
  String get levelAssessmentExitNotFinished =>
      'แบบทดสอบยังไม่เสร็จ ยังไม่ได้ตั้งระดับของคุณ';

  @override
  String get levelAssessmentResultTitle => 'ระดับการฟังของคุณ';

  @override
  String get levelAssessmentMoreAccurate =>
      'ตอบคำถามเพิ่มอีกสองสามข้อเพื่อผลลัพธ์ที่แม่นยำขึ้น';

  @override
  String get levelAssessmentSavedNote =>
      'บันทึกเป็นระดับภาษาอังกฤษของคุณ เปลี่ยนได้ทุกเมื่อในหน้าฉัน';

  @override
  String get levelAssessmentContinue => 'ตอบเพิ่มอีกสองสามข้อ';

  @override
  String get levelAssessmentReminderTitle => 'ค้นหาระดับการฟังภาษาอังกฤษของคุณ';

  @override
  String get levelAssessmentReminderMessage =>
      'ฟังคลิปสั้นๆ สองสามคลิปแล้วตอบคำถามปรนัย ใช้เวลาประมาณ 3–5 นาที';

  @override
  String get deleteKeepFavorites => 'ลบแต่เก็บรายการที่บันทึกไว้';

  @override
  String get deleteKeepFavoritesHint =>
      'ความคืบหน้าการเรียนและซับไตเติลจะถูกลบ ประโยคและคำศัพท์ที่บันทึกไว้จะเก็บไว้ แต่จะไม่เชื่อมโยงกับเสียงนี้แล้ว';

  @override
  String get favoritesExportAnkiExample => 'ตัวอย่าง';

  @override
  String get favoritesExportAnkiSourceMaterial => 'แหล่งที่มา';

  @override
  String get favoritesExportAnkiSourceSentence => 'ประโยคต้นทาง';

  @override
  String get favoritesExportAnkiSentenceTag => 'echoloop ประโยค';

  @override
  String get favoritesExportAnkiVocabularyTag => 'echoloop คำศัพท์เยอรมัน';

  @override
  String get germanVoiceSettingsTitle => 'เสียงภาษาเยอรมัน';

  @override
  String get germanVoiceSettingsIntro =>
      'เสียงคำและประโยคตัวอย่างสังเคราะห์ผ่านเกตเวย์ Fish Audio ที่เราตั้งเอง เปลี่ยนเสียงแล้วมีผลทันที';

  @override
  String get germanVoiceDe1Name => 'เสียงชาย · อ่านชัดเจน (Vorlesen)';

  @override
  String get germanVoiceDe1Desc =>
      'แนะนำ: ออกเสียงชัดเจน ใกล้เคียงเสียงมาตรฐานในหนังสือเรียนมากที่สุด';

  @override
  String get germanVoiceDe2Name => 'เสียงหญิง · อ่านสดใส (Christa)';

  @override
  String get germanVoiceDe2Desc => 'เสียงหญิงสาวสดใส เป็นธรรมชาติและลื่นไหล';

  @override
  String get germanVoiceDe3Name => 'เสียงชาย · มั่นคงและมืออาชีพ (German)';

  @override
  String get germanVoiceDe3Desc => 'เสียงบาริโทนผู้ใหญ่ สไตล์สารคดี';

  @override
  String get germanVoiceDe4Name => 'เสียงหญิง · อ่านข่าวชัดเจน (Ansagestimme)';

  @override
  String get germanVoiceDe4Desc => 'สไตล์ผู้ประกาศข่าววิทยุเยอรมัน';

  @override
  String get germanVoiceDe5Name => 'เสียงกลาง · Catrinja';

  @override
  String get germanVoiceDe5Desc => 'เสียงสนทนาภาษาเยอรมันสมัยใหม่';

  @override
  String get germanVoiceDe6Name => 'เสียงหญิง · C13';

  @override
  String get germanVoiceDe6Desc => 'เสียงหญิงภาษาเยอรมันที่เป็นธรรมชาติ';

  @override
  String pronunciationDrillRecordSummary(int average, int count) {
    return 'คะแนนเฉลี่ยการพูดตาม $average คะแนน ($count ข้อ)';
  }

  @override
  String get pronunciationDrillRetryWrong => 'ฝึกข้อที่ผิดอีกครั้ง';

  @override
  String get pronunciationDrillAnswerFirst => 'เลือกคำที่คุณได้ยินก่อน';

  @override
  String get wrongWordsReview => 'ทบทวน';

  @override
  String get wrongWordsReviewTitle => 'ทบทวนคำที่เขียนผิด';

  @override
  String get wrongWordsReviewEmpty =>
      'ตอนนี้ยังไม่มีคำที่ครบกำหนดทบทวน เมื่อตอบถูกจะกลับมาอีกครั้งใน 1, 3, 7, 14 และ 30 วัน';

  @override
  String get wrongWordsReviewInputHint => 'พิมพ์คำที่ถูกต้อง';

  @override
  String get wrongWordsReviewCheck => 'ตรวจสอบ';

  @override
  String get wrongWordsReviewNext => 'ถัดไป';

  @override
  String get wrongWordsReviewCorrect => 'ถูกต้อง';

  @override
  String wrongWordsReviewWrong(String word) {
    return 'ผิด — คำตอบที่ถูก: $word';
  }

  @override
  String get wrongWordsReviewNoContext => 'เขียนคำที่ถูกต้อง';

  @override
  String wrongWordsReviewDone(int correct, int total) {
    return 'ทบทวนเสร็จ — ถูก $correct จาก $total';
  }

  @override
  String wrongWordsWrote(String text) {
    return 'คุณเขียนว่า: $text';
  }

  @override
  String get hideTranscript => 'ซ่อนคำบรรยาย';

  @override
  String get savedOnly => 'เฉพาะที่บันทึกไว้';

  @override
  String get intensiveListenScopeLabel => 'ขอบเขตการฟัง';

  @override
  String get exitWithoutResumePointMessage =>
      'ขอบเขตการฝึกนี้ไม่บันทึกจุดหยุดไว้ ครั้งหน้าจะเริ่มจากต้นใหม่';

  @override
  String get practiceModeTitle => 'โหมดฝึก';

  @override
  String get practiceModeDragHint => 'เลื่อนเพื่อเลือก · ปล่อยเพื่อใช้';

  @override
  String get practiceModeBlindListening => 'ฟังอย่างเดียว';

  @override
  String get practiceModeFullDictation => 'จดทั้งประโยค';

  @override
  String get practiceModeTypedCloze => 'จดเติมคำในช่องว่าง';

  @override
  String get practiceModeWordBankCloze => 'จดเลือกคำจากคลัง';

  @override
  String get practiceModeBlindListeningDesc =>
      'ฟังโดยไม่ดูข้อความ แอบดูได้เมื่อจำเป็น';

  @override
  String get practiceModeFullDictationDesc =>
      'พิมพ์ทั้งประโยค เสียงจะเล่นเฉพาะประโยคปัจจุบัน';

  @override
  String get practiceModeTypedClozeDesc =>
      'พิมพ์คำที่หายไป เสียงจะเล่นเฉพาะประโยคปัจจุบัน';

  @override
  String get practiceModeWordBankClozeDesc =>
      'เลือกคำที่หายไป เสียงจะเล่นเฉพาะประโยคปัจจุบัน';

  @override
  String get practiceModeWordBankClozeCaution =>
      'การจดแบบเลือกจากคลังคำอาจทำให้รู้สึกเข้าใจได้ง่ายเกินจริง ลองใช้แบบเติมช่องว่างหรือจดทั้งประโยคแทน';

  @override
  String get dictationBlankRatio => 'สัดส่วนช่องว่าง';

  @override
  String dictationBlankRatioHint(int count) {
    return 'เว้นช่องว่างได้สูงสุด $count ช่องต่อประโยค';
  }

  @override
  String get dictationInputHint => 'พิมพ์สิ่งที่ได้ยิน';

  @override
  String dictationBlankLabel(int index) {
    return 'ช่องที่ $index';
  }

  @override
  String get dictationCheck => 'ตรวจคำตอบ';

  @override
  String get dictationShowAnswer => 'แสดงคำตอบ';

  @override
  String get dictationRestart => 'ทำใหม่';

  @override
  String dictationScore(int correct, int total) {
    return 'ถูก $correct/$total คำ';
  }

  @override
  String get dictationAllCorrect => 'ถูกทั้งหมด';

  @override
  String get dictationYourAnswer => 'คำตอบของคุณ';

  @override
  String get dictationCorrectAnswer => 'คำตอบที่ถูกต้อง';

  @override
  String get dictationNoWords => 'ประโยคนี้ไม่มีคำให้เขียน';

  @override
  String difficultyRangeLabel(String min, String max) {
    return 'ระดับความยาก: $min ถึง $max';
  }

  @override
  String communityCollectionVocabulary(String count) {
    return '$count คำ';
  }

  @override
  String get communityTagFilterTitle => 'กรองตามแท็ก';

  @override
  String get audioDetailKeyVocabulary => 'คำศัพท์สำคัญ';

  @override
  String get levelAssessmentDurationShort => '3–5 นาที';

  @override
  String get guidedLessonTitle => 'ฟังให้ละเอียด';

  @override
  String get guidedLessonPreparing => 'กำลังหาประโยคที่น่าฟังซ้ำ…';

  @override
  String get guidedLessonOfferTitle => 'ฟังซ้ำประโยคที่คุณฟังไม่ทัน';

  @override
  String get guidedLessonOfferMessage =>
      'ใช้เวลา 1 นาทีเพื่อทำความเข้าใจให้ครบ';

  @override
  String get guidedLessonListenTitle => 'ฟังโดยไม่ดูข้อความ';

  @override
  String get guidedLessonListenHint => 'พยายามเข้าใจประโยคโดยไม่ต้องอ่าน';

  @override
  String get guidedLessonShowGroupsTitle => 'แบ่งเป็นช่วงสั้น ๆ';

  @override
  String get guidedLessonShowGroupsHint =>
      'แตะ “ช่วงคำ” เพื่อแยกประโยคเป็นท่อนสั้น ๆ';

  @override
  String get guidedLessonGroupTitle => 'ฟังทีละช่วง';

  @override
  String get guidedLessonGroupHint => 'แตะช่วงนี้เพื่อฟังเฉพาะส่วนนั้น';

  @override
  String get guidedLessonPlayGroup => 'เล่นช่วงนี้';

  @override
  String get guidedLessonGroupNoteUnderstood => 'เข้าใจแล้ว ดำเนินการต่อ';

  @override
  String get guidedLessonAnalysisTitle => 'ดูการวิเคราะห์';

  @override
  String get guidedLessonAnalysisHint =>
      'สำรวจคำศัพท์สำคัญ จุดที่ฟังยาก และไวยากรณ์';

  @override
  String get guidedLessonUnderstood => 'เข้าใจแล้ว';

  @override
  String get guidedLessonPlaybackFailed => 'เล่นเสียงไม่สำเร็จ';

  @override
  String get guidedLessonContinueWithoutAudio => 'ดำเนินการต่อโดยไม่เล่นเสียง';

  @override
  String get guidedLessonCannotSkip => 'เหลืออีกไม่กี่ขั้น ต้องจบประโยคนี้ก่อน';

  @override
  String get guidedLessonDoneTitle => 'คุณผ่านประโยคนี้แล้ว!';

  @override
  String get guidedLessonDoneMessage =>
      'คุณใช้วิธีนี้กับประโยคยาว ๆ ได้ทุกประโยค';

  @override
  String get guidedLessonMethodsTitle => 'จากประโยคเดียวสู่การสนทนาคล่องแคล่ว';

  @override
  String get guidedLessonMethodListenTitle => 'ฟังให้ละเอียด';

  @override
  String get guidedLessonMethodListenBody =>
      'แตกประโยคยาว ๆ และฟังทุกส่วนให้ชัด';

  @override
  String get guidedLessonMethodSpeakTitle => 'พูดตามและเล่าใหม่';

  @override
  String get guidedLessonMethodSpeakBody =>
      'เปลี่ยนสิ่งที่คุณเข้าใจให้เป็นสิ่งที่คุณพูดได้';

  @override
  String get guidedLessonMethodReviewTitle => 'ทบทวนแบบเว้นระยะ';

  @override
  String get guidedLessonMethodReviewBody => 'ทบทวนก่อนลืม เพื่อให้จำได้นาน';

  @override
  String get guidedLessonStartJourney => 'เริ่มเส้นทางการเรียนของคุณ';

  @override
  String get guidedLessonDoneEncouragement =>
      'ฝึกนิดหน่อยทุกวันจะค่อย ๆ สร้างการฟังและการพูดให้แข็งแรง';

  @override
  String get miniPlayerOpen => 'เครื่องเล่นขนาดย่อ';

  @override
  String get miniPlayerOpenFailed =>
      'ไม่สามารถสลับไปเครื่องเล่นขนาดย่อได้ โปรดลองอีกครั้ง';

  @override
  String get miniPlayerRestore => 'คืนหน้าต่าง';

  @override
  String get miniPlayerSettings => 'ตั้งค่าเครื่องเล่นขนาดย่อ';

  @override
  String get miniPlayerShowControls => 'แสดงปุ่มควบคุมการเล่น';

  @override
  String get miniPlayerCloseSettings => 'ปิดการตั้งค่าเครื่องเล่นขนาดย่อ';

  @override
  String get miniPlayerShowSubtitle => 'คำบรรยาย';

  @override
  String get miniPlayerShowVideo => 'วิดีโอ';

  @override
  String get miniPlayerOpacity => 'ความทึบแสง';

  @override
  String get miniPlayerSubtitleSize => 'ขนาดตัวอักษร';

  @override
  String get miniPlayerAutoSize => 'อัตโนมัติ';

  @override
  String get miniPlayerLoopSettings => 'ตั้งค่าการวนซ้ำ';

  @override
  String get miniPlayerRewind => 'ถอยหลัง 10 วินาที';

  @override
  String get miniPlayerFastForward => 'ไปข้างหน้า 10 วินาที';

  @override
  String get miniPlayerSubtitleColor => 'สี';

  @override
  String get miniPlayerStyle => 'สไตล์';

  @override
  String get miniPlayerStyleLight => 'สว่าง';

  @override
  String get miniPlayerStyleDark => 'มืด';

  @override
  String get miniPlayerStyleAuto => 'อัตโนมัติ';

  @override
  String get miniPlayerColorDefault => 'ค่าเริ่มต้น';

  @override
  String get miniPlayerColorYellow => 'เหลือง';

  @override
  String get miniPlayerColorGreen => 'เขียว';

  @override
  String get miniPlayerColorBlue => 'น้ำเงิน';

  @override
  String get miniPlayerColorOrange => 'ส้ม';

  @override
  String get miniPlayerColorPink => 'ชมพู';

  @override
  String get favoritesItemReview => 'ทบทวน';
}
