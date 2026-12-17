#!/usr/bin/env python3
"""补齐 app_th.arb：翻译缺失键 + 删除已被上游移除的死键。

放在 tool/ 下而非一次性脚本，是因为 l10n 会随上游不断新增键；
下次同步后用 `python3 tool/th_arb_sync.py --report` 先看缺口，再补翻译。
"""
from __future__ import annotations

import argparse
import collections
import json
import sys
from pathlib import Path

L10N = Path(__file__).resolve().parent.parent / "lib" / "l10n"

# 缺失键 -> 泰语。占位符必须与英文原文一致。
TH_TRANSLATIONS = {
    "aboutEchoLoop": "เกี่ยวกับ Echo Loop",
    "aiQuotaCurrentPlan": "แพ็กเกจปัจจุบัน",
    "aiQuotaFeatureDisabledMessage": "ฟีเจอร์นี้ไม่พร้อมใช้งานชั่วคราว",
    "aiQuotaFeatureDisabledTitle": "ฟีเจอร์ AI นี้ถูกปิดใช้งานอยู่ในขณะนี้",
    "aiQuotaFeatureListenRepeat": "การรู้จำบนคลาวด์",
    "aiQuotaFreePlanLimitMessage": "อัปเกรดเป็น Plus เพื่อรับเครดิต AI เพิ่มเติม",
    "aiQuotaNextReset": "รีเซ็ตครั้งถัดไป",
    "aiQuotaPaidGenericTitle": "การใช้งาน AI สูงในช่วงนี้",
    "aiQuotaPaidMessage": "การใช้งาน AI ของแพ็กเกจคุณเกินขีดจำกัดของช่วงนี้แล้ว โปรดลองใหม่ภายหลัง",
    "aiQuotaPaidResetMessage": "การใช้งาน AI ของแพ็กเกจคุณเกินขีดจำกัดของช่วงนี้แล้ว จะรีเซ็ตในวันที่ {resetDate}",
    "aiQuotaPaidTitle": "การใช้ {feature} สูงในช่วงนี้",
    "aiQuotaPlanUnknown": "ยังไม่ยืนยันแพ็กเกจ",
    "aiQuotaPlusPlan": "แพ็กเกจ Plus",
    "aiQuotaViewUsage": "ดูการใช้งาน",
    "aiQuotaWaitForResetMessage": "สามารถใช้ AI ได้อีกครั้งหลังเครดิตรีเซ็ต",
    "appInformation": "ข้อมูลแอป",
    "audioDownloaded": "ดาวน์โหลดแล้ว",
    "audioDownloading": "กำลังดาวน์โหลด",
    "audioMenuExport": "ส่งออก",
    "audioMenuMoreActions": "การดำเนินการเพิ่มเติม",
    "audioNotDownloaded": "ยังไม่ได้ดาวน์โหลด",
    "bookmarkReviewShowVideo": "แสดงวิดีโอ",
    "cloudAccountChanged": "กลับไปใช้บัญชีที่สร้างคอลเลกชันนี้",
    "cloudAuthFailed": "การอนุญาตไม่สมบูรณ์ โปรดเชื่อมต่อ Baidu Netdisk อีกครั้ง",
    "cloudBadge": "คลาวด์",
    "cloudBoundAccount": "บัญชีที่เชื่อมอยู่",
    "cloudConnectHint": "เลือกโฟลเดอร์เพื่อสร้างคอลเลกชัน เสียงและวิดีโอใหม่จะปรากฏขึ้นอัตโนมัติ ไฟล์จะดาวน์โหลดเมื่อคุณแตะเท่านั้น",
    "cloudConnected": "เชื่อมต่อแล้ว",
    "cloudCreate": "สร้างจาก Cloud Drive",
    "cloudDisconnectFailed": "ยกเลิกการเชื่อมต่อไม่สำเร็จ โปรดลองอีกครั้ง",
    "cloudDisconnectHint": "คอลเลกชัน Baidu Netdisk ทั้งหมดบนอุปกรณ์นี้จะหยุดซิงก์ ไฟล์ที่ดาวน์โหลดไว้จะยังคงอยู่ในอุปกรณ์นี้",
    "cloudDisconnected": "ยกเลิกการเชื่อมต่อแล้ว",
    "cloudEmpty": "ยังไม่มีเสียงหรือวิดีโอในโฟลเดอร์นี้",
    "cloudError": "ไม่สามารถอ่านโฟลเดอร์คลาวด์ได้ โปรดลองอีกครั้งภายหลัง",
    "cloudLoginHint": "ลงชื่อเข้าใช้ Baidu Netdisk ด้วยบัญชีด้านล่าง บัญชีอื่นไม่สามารถใช้แทนได้",
    "cloudMissingFolder": "ไม่พบโฟลเดอร์ ตรวจสอบว่าโฟลเดอร์ถูกย้ายหรือลบหรือไม่",
    "cloudNetwork": "ไม่สามารถเชื่อมต่อไดรฟ์ได้ โปรดตรวจสอบเครือข่ายแล้วลองใหม่",
    "cloudRateLimited": "คำขอมากเกินไป โปรดลองอีกครั้งภายหลัง",
    "cloudReconnect": "เชื่อมต่อบัญชี Baidu Netdisk ที่ใช้สร้างคอลเลกชันนี้",
    "cloudRefreshHint": "แตะชื่อเรื่องสองครั้งเพื่อรีเฟรช",
    "cloudRemove": "ลบข้อมูลในเครื่องและการดาวน์โหลดหรือไม่? ไฟล์บนคลาวด์จะยังอยู่",
    "cloudSubscribe": "สมัครสมาชิกโฟลเดอร์นี้",
    "cloudWrongLogin": "บัญชีไม่ถูกต้อง ลงชื่อเข้าใช้ด้วยบัญชีด้านล่าง",
    "collectionCoverAdd": "เพิ่มภาพปก",
    "collectionCoverChange": "เปลี่ยนรูปภาพ",
    "collectionCoverCropTitle": "ครอปภาพปก",
    "collectionCoverRemove": "ลบภาพปก",
    "collectionNotFound": "ไม่พบคอลเลกชัน",
    "collectionSaveFailed": "บันทึกไม่สำเร็จ โปรดลองอีกครั้ง",
    "collectionSearchClearTooltip": "ล้าง",
    "collectionSearchEmpty": "ไม่พบเนื้อหาที่ตรงกัน",
    "collectionSearchHint": "ค้นหาในคอลเลกชันนี้",
    "collectionSearchTooltip": "ค้นหา",
    "dailyGoalAchievedTitle": "บรรลุเป้าหมายรายวันแล้ว!",
    "deleteWord": "ลบคำ",
    "dictionaryAutoShowAiOnLookup": "แสดงการค้นคำด้วย AI อัตโนมัติ",
    "editCollection": "แก้ไข",
    "editCollectionTitle": "แก้ไขคอลเลกชัน",
    "favoriteReviewLearnAhead": "เรียนล่วงหน้า",
    "favoriteReviewLearnAheadHint": "หลังการ์ดอื่น การ์ดที่พลาดและครบกำหนดภายในช่วงนี้จะแสดงก่อน",
    "favoriteReviewLearnAheadMinutes": "{minutes} นาที",
    "favoriteReviewLearnAheadOff": "ปิด",
    "favoriteReviewShowWordDefinitionOnFront": "แสดงคำจำกัดความที่ด้านหน้า",
    "favoriteReviewShowWordDefinitionOnFrontHint": "เฉพาะคำ",
    "favoritesAiLookup": "AI",
    "favoritesExportConfirm": "ส่งออก",
    "favoritesExportDialogTitle": "ส่งออกรายการที่บันทึกไว้",
    "favoritesExportMenu": "ส่งออก",
    "favoritesExportSentencesOption": "ประโยคที่บันทึกไว้ ({count})",
    "favoritesExportSentencesSection": "ประโยค",
    "favoritesExportTitle": "รายการที่บันทึกไว้",
    "favoritesExportUnknownSource": "ไม่ทราบแหล่งที่มา",
    "favoritesExportWordsOption": "คำศัพท์ที่บันทึกไว้ ({count})",
    "favoritesExportWordsSection": "คำศัพท์",
    "helpAndSupport": "ความช่วยเหลือและสนับสนุน",
    "importCloudSubtitle": "นำเข้าจากคลาวด์ไดรฟ์",
    "importVideoFromGallery": "นำเข้าจากแกลเลอรี",
    "insertWordAfter": "แทรกคำถัดไป",
    "insertWordBefore": "แทรกคำก่อนหน้า",
    "learningNotStarted": "ยังไม่เริ่ม",
    "librarySearchEmpty": "ไม่พบคอลเลกชันหรือไฟล์เสียงที่ตรงกัน",
    "librarySearchHint": "ค้นหาคอลเลกชันและไฟล์เสียง",
    "librarySearchTooltip": "ค้นหา",
    "listenAndRepeatNoDifficultYetHint": "ยังไม่มีประโยคยาก แนะนำให้ทำ \"ฟังทีละประโยค\" ให้เสร็จเพื่อบันทึกประโยคยากก่อน หรือเปลี่ยนขอบเขตการพูดตามเป็น \"ข้อความเต็ม\"",
    "listenAndRepeatRecognitionAuthRequired": "เข้าสู่ระบบเพื่อใช้การรู้จำบนคลาวด์ บันทึกเสียงแล้ว",
    "listenAndRepeatRecognitionQuotaExceeded": "โควตาการรู้จำบนคลาวด์หมดแล้ว บันทึกเสียงแล้ว",
    "listenAndRepeatSignInRequiredMessage": "คะแนนการพูดตามและการเล่าใหม่ใช้การรู้จำบนคลาวด์ เข้าสู่ระบบเพื่อรับคะแนน",
    "listenAndRepeatSignInRequiredTitle": "เข้าสู่ระบบเพื่อใช้การรู้จำบนคลาวด์",
    "lookupAutoSpeak": "เล่นเสียงอ่านอัตโนมัติ",
    "lookupClearHistory": "ล้าง",
    "lookupClearHistoryConfirm": "ล้างประวัติการค้นคำทั้งหมด?",
    "lookupHistoryEmpty": "คำที่คุณค้นหาจะแสดงที่นี่",
    "lookupRecentTitle": "ล่าสุด",
    "lookupSearchHint": "พิมพ์คำหรือวลีภาษาเยอรมัน",
    "lookupSettingsTitle": "ตั้งค่าการค้นคำ",
    "lookupSettingsTooltip": "ตั้งค่าการค้นคำ",
    "lookupSignInRequiredMessage": "การค้นคำในพจนานุกรมต้องใช้บัญชี โปรดเข้าสู่ระบบก่อน",
    "lookupSignInRequiredTitle": "เข้าสู่ระบบเพื่อค้นคำ",
    "lookupWordlistUnavailable": "รายการคำไม่พร้อมใช้งาน แต่ยังค้นคำได้โดยตรง",
    "mediaHideSubtitleMask": "นำที่ปิดคำบรรยายออก",
    "mediaShowSubtitleMask": "ปิดคำบรรยายบนจอ",
    "mediaSubtitleMaskLabel": "ที่ปิดคำบรรยาย ลากเพื่อย้าย บีบหรือลากขอบเพื่อปรับขนาด",
    "mediaTrimAddClip": "คลิปใหม่",
    "mediaTrimAddClipTooltip": "คลิปใหม่ที่ตำแหน่งเล่น (N)",
    "mediaTrimApply": "ใช้",
    "mediaTrimAutoSplit": "แบ่งอัตโนมัติ",
    "mediaTrimAutoSplitBySentence": "ตัดเฉพาะระหว่างประโยค",
    "mediaTrimAutoSplitEqual": "แบ่งเป็นส่วนที่มีความยาวเท่ากัน",
    "mediaTrimAutoSplitPreview": "สร้าง {count} คลิป",
    "mediaTrimAutoSplitReplace": "แทนที่ {count} คลิปปัจจุบัน",
    "mediaTrimAutoSplitTarget": "ความยาวของแต่ละคลิป",
    "mediaTrimAutoSplitTitle": "แบ่งอัตโนมัติ",
    "mediaTrimAutoSplitTooShort": "รายการนี้ยาว {minutes} นาทีหรือสั้นกว่า จึงไม่มีอะไรให้แบ่งอัตโนมัติ แตะ “คลิปใหม่” เพื่อตัดเอง",
    "mediaTrimCancelling": "กำลังยกเลิก…",
    "mediaTrimClipName": "ชื่อคลิป",
    "mediaTrimClips": "คลิป",
    "mediaTrimCollectionName": "ชื่อคอลเลกชัน",
    "mediaTrimDefaultCollectionName": "{name} · คลิป",
    "mediaTrimDelete": "ลบ",
    "mediaTrimDiscard": "ทิ้ง",
    "mediaTrimDiscardBody": "คลิปที่ยังไม่ได้บันทึกจะหายไป",
    "mediaTrimDiscardTitle": "ทิ้งคลิปเหล่านี้?",
    "mediaTrimEarlier": "ก่อนหน้า",
    "mediaTrimEditTime": "ระบุเวลา",
    "mediaTrimEmptyBodyFree": "แตะที่รูปคลื่นเพื่อเลื่อนตำแหน่งเล่น แล้วแตะ “คลิปใหม่” “แบ่งอัตโนมัติ” จะตัดทั้งหมดเป็นส่วนเท่า ๆ กัน",
    "mediaTrimEmptyBodySentences": "แตะประโยคเพื่อเล่นและเลื่อนตำแหน่งเล่นไปที่นั่น แล้วแตะ “คลิปใหม่” ลากปลายบนรูปคลื่นเพื่อปรับ “แบ่งอัตโนมัติ” จะตัดทั้งหมดในครั้งเดียว",
    "mediaTrimEmptyTitle": "ยังไม่มีคลิป",
    "mediaTrimEnd": "สิ้นสุด",
    "mediaTrimEndTime": "เวลาสิ้นสุด",
    "mediaTrimFailureCancelled": "ยกเลิกการบันทึกแล้ว",
    "mediaTrimFailureClipOutOfRange": "เวลาอยู่นอกขอบเขตสื่อ",
    "mediaTrimFailureClipTooShort": "คลิปสั้นเกินไป",
    "mediaTrimFailureCollectionName": "กรุณากรอกชื่อคอลเลกชัน",
    "mediaTrimFailureDuration": "อ่านความยาวสื่อไม่สำเร็จ",
    "mediaTrimFailureEncode": "เข้ารหัสไม่สำเร็จ อุปกรณ์นี้อาจไม่รองรับรูปแบบนี้",
    "mediaTrimFailureInvalidCollection": "คอลเลกชันนั้นไม่พร้อมใช้งานแล้ว โปรดเลือกใหม่",
    "mediaTrimFailureNoClips": "เพิ่มคลิปก่อน",
    "mediaTrimFailureOutput": "คลิปหนึ่งตรวจสอบไม่ผ่าน โปรดลองอีกครั้ง",
    "mediaTrimFailurePlayback": "เล่นไม่สำเร็จ",
    "mediaTrimFailureSourceMissing": "ไม่พบไฟล์สื่อ ดาวน์โหลดก่อน",
    "mediaTrimFailureSplitsSentence": "คลิปไม่สามารถตัดผ่านประโยคได้",
    "mediaTrimFailureTranscriptInvalid": "บทถอดเสียงไม่ถูกต้อง ตรวจสอบในตัวแก้ไขคำบรรยายก่อน",
    "mediaTrimFailureTranscriptNotReady": "บทถอดเสียงยังไม่พร้อม ลองใหม่ภายหลัง",
    "mediaTrimFailureTranscriptOutOfRange": "เวลาของบทถอดเสียงเกินความยาวสื่อ ตรวจสอบบทถอดเสียงก่อน",
    "mediaTrimFailureUnexpected": "เกิดข้อผิดพลาด โปรดลองอีกครั้ง",
    "mediaTrimHideVideo": "ซ่อนวิดีโอ",
    "mediaTrimKeepEditing": "แก้ไขต่อ",
    "mediaTrimLater": "ภายหลัง",
    "mediaTrimLoadFailed": "เปิดตัวตัดต่อไม่สำเร็จ",
    "mediaTrimMenu": "ตัดต่อ",
    "mediaTrimMinutes": "{count} นาที",
    "mediaTrimNewCollection": "คอลเลกชันใหม่",
    "mediaTrimNoGapForClip": "ไม่มีพื้นที่ว่างพอสำหรับคลิปใหม่ ย่อหรือลบคลิปก่อน",
    "mediaTrimPause": "หยุด (Space)",
    "mediaTrimPlay": "เล่น (Space)",
    "mediaTrimPreviewClip": "เล่นคลิป",
    "mediaTrimRename": "เปลี่ยนชื่อ",
    "mediaTrimSaveCount": "บันทึก ({count})",
    "mediaTrimSaveLocalOnly": "รายการนี้มาจากพอดแคสต์หรือคอลเลกชันที่แชร์ ซึ่งต้นทางเป็นผู้ดูแล จึงบันทึกคลิปได้เฉพาะคอลเลกชันในเครื่องของคุณ",
    "mediaTrimSaveNote": "ต้นฉบับไม่เปลี่ยน คลิปจะถูกบันทึกรวมกันเมื่อทุกคลิปพร้อม",
    "mediaTrimSaveTitle": "บันทึก {count} คลิป",
    "mediaTrimSaveTo": "บันทึกไปที่",
    "mediaTrimSaved": "บันทึก {count} คลิปแล้ว",
    "mediaTrimSavedWithReused": "บันทึก {created} คลิป มี {reused} รายการตรงกับที่มีอยู่แล้วและถูกเพิ่มเข้าคอลเลกชัน",
    "mediaTrimSaving": "กำลังสร้างคลิป {current} จาก {total}",
    "mediaTrimSentenceCount": "{count} ประโยค",
    "mediaTrimShowVideo": "แสดงวิดีโอ",
    "mediaTrimStart": "เริ่ม",
    "mediaTrimStartTime": "เวลาเริ่ม",
    "mediaTrimStopPreview": "หยุด",
    "mediaTrimTimeHint": "นาที:วินาที.มิลลิวินาที เช่น 1:05.250",
    "mediaTrimTimeInvalid": "เวลาไม่ถูกต้อง",
    "mediaTrimTimeSnapNote": "เวลาจะดูดเข้าช่องว่างที่ใกล้ที่สุดระหว่างประโยค",
    "mediaTrimTitle": "ตัดต่อ",
    "mediaTrimTranscript": "บทถอดเสียง",
    "mediaTrimTranscriptHint": "แตะประโยคเพื่อเล่นและเลื่อนตำแหน่งเล่นไปที่นั่น",
    "mediaTrimWaveformFailed": "สร้างรูปคลื่นไม่สำเร็จ",
    "mediaTrimWaveformLoading": "กำลังสร้างรูปคลื่น {percent}%",
    "mediaTrimZoomFit": "แสดงทั้งหมด",
    "mediaTrimZoomIn": "ขยาย",
    "mediaTrimZoomOut": "ย่อ",
    "mediaTrimZoomToClip": "ขยายไปที่คลิป",
    "mergeWithPreviousSentence": "รวมกับประโยคก่อนหน้า",
    "other": "อื่น ๆ",
    "pickVideoFailed": "ไม่สามารถอ่านวิดีโอได้ โปรดตรวจสอบสิทธิ์เข้าถึงคลังภาพแล้วลองอีกครั้ง",
    "premiumBenefitPronunciationEvaluation": "การประเมินการพูดตามด้วย AI",
    "premiumBenefitRealtimeSpeechRecognition": "การรู้จำเสียงแบบเรียลไทม์",
    "pronunciationSignInRequiredMessage": "โปรดเข้าสู่ระบบเพื่อเล่นเสียงคำหรือประโยค",
    "pronunciationSignInRequiredTitle": "เข้าสู่ระบบเพื่อเล่นเสียง",
    "realtimeAsrUnavailable": "การถอดเสียงแบบเรียลไทม์เชื่อมต่อไม่ได้ โปรดลองอีกครั้ง",
    "redo": "ทำซ้ำ",
    "retellDisplayHide": "ซ่อน",
    "retellDisplayOriginal": "ต้นฉบับ",
    "retellDisplayShow": "แสดง",
    "retellDisplayTranslation": "คำแปล",
    "retellPromptLanguage": "เล่าใหม่ด้วย",
    "retellPromptLanguageOriginal": "ภาษาเยอรมัน",
    "retellPromptLanguageTranslation": "คำแปล",
    "retellPromptLanguageTranslationDesc": "แสดงคำแปล AI แทนข้อความภาษาเยอรมัน เพื่อให้คุณเล่าเป็นภาษาเยอรมันจากคำแปล",
    "selectVideo": "เลือกวิดีโอ",
    "sentenceTranslationLoadFailed": "แปลไม่สำเร็จ แตะเพื่อลองใหม่",
    "sentenceTranslationQuotaExceeded": "โควตาการแปล AI หมดแล้ว แตะเพื่อสมัคร",
    "soundEffects": "เอฟเฟกต์เสียง",
    "soundSettings": "เสียง",
    "studyLookupEntry": "ค้นคำ",
    "subtitleAddSentenceHere": "เพิ่มประโยค",
    "subtitleEditSentenceText": "แก้ไขข้อความ",
    "subtitleEditorVideoLoadFailed": "โหลดวิดีโอไม่สำเร็จ แต่ยังแก้ไขคำบรรยายได้",
    "subtitleFontSize": "ขนาดตัวอักษร",
    "subtitleFontSizeDecrease": "ตัวอักษรเล็กลง",
    "subtitleFontSizeIncrease": "ตัวอักษรใหญ่ขึ้น",
    "subtitleFontWeight": "น้ำหนักตัวอักษร",
    "subtitleFontWeightDecrease": "บางลง",
    "subtitleFontWeightIncrease": "หนาขึ้น",
    "subtitleInsertSentenceAbove": "แทรกประโยคด้านบน",
    "subtitleInsertSentenceBelow": "แทรกประโยคด้านล่าง",
    "subtitleInsertSentenceNoGap": "ไม่มีช่องว่างตรงนี้ ลากขอบเพื่อเว้นที่ก่อน",
    "subtitleNewSentenceHint": "พิมพ์ประโยคใหม่",
    "subtitleNewWordHint": "คำใหม่",
    "subtitleTextEditHint": "Enter เพื่อบันทึก · Esc เพื่อยกเลิก",
    "subtitleTextPreview": "ตัวอย่าง",
    "subtitleTextSettings": "ข้อความคำบรรยาย",
    "usageCurrentDay": "วันนี้",
    "usageCurrentMonth": "เดือนนี้",
    "usageCurrentWeek": "สัปดาห์นี้",
    "usageEntrySubtitle": "ดูความคืบหน้าของแต่ละฟีเจอร์",
    "usageEntryTitle": "การใช้งานเดือนนี้",
    "usageFeatureAnalyze": "การวิเคราะห์ด้วย AI",
    "usageFeatureChat": "แชท AI",
    "usageFeatureDictionary": "การค้นคำด้วย AI",
    "usageFeatureListenRepeat": "การรู้จำบนคลาวด์",
    "usageFeatureRetellReview": "การตรวจการเล่าใหม่ด้วย AI",
    "usageFeatureSenseGroups": "การแบ่งกลุ่มด้วย AI",
    "usageFeatureTranscription": "การถอดเสียงด้วย AI",
    "usageFeatureTranslate": "การแปลด้วย AI",
    "usageFeatureTts": "การสังเคราะห์เสียงด้วย AI",
    "usageLoadFailed": "โหลดการใช้งานไม่สำเร็จ แตะเพื่อลองใหม่",
    "usageMonthlyQuota": "โควตา {month}",
    "usagePercentLabel": "{percent}%",
    "usagePlanFree": "แพ็กเกจฟรี",
    "usageResetsOn": "รีเซ็ต {date}",
    "usageTitle": "การใช้งานและขีดจำกัด",
    "usageUnlimited": "ไม่จำกัด",
    "waveformZoomIn": "ขยาย",
    "waveformZoomOut": "ย่อ",
}


def load(path: Path) -> collections.OrderedDict:
    with path.open(encoding="utf-8") as fh:
        return json.load(fh, object_pairs_hook=collections.OrderedDict)


def dump(path: Path, data: collections.OrderedDict) -> None:
    with path.open("w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2)
        fh.write("\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true", help="只报告缺口，不写文件")
    args = ap.parse_args()

    en = load(L10N / "app_en.arb")
    th = load(L10N / "app_th.arb")

    en_keys = {k for k in en if not k.startswith("@")}
    th_keys = {k for k in th if not k.startswith("@")}

    missing = sorted(en_keys - th_keys)
    dead = sorted(th_keys - en_keys)

    print(f"缺失 {len(missing)} 条，死键 {len(dead)} 条")
    if args.report:
        for k in missing:
            print("  missing:", k)
        return 0

    untranslated = [k for k in missing if k not in TH_TRANSLATIONS]
    if untranslated:
        print(f"⚠️ {len(untranslated)} 条缺失键尚无泰语翻译，未写入：", file=sys.stderr)
        for k in untranslated:
            print("   ", k, file=sys.stderr)
        return 1

    for k in dead:
        del th[k]
        th.pop(f"@{k}", None)

    for k in missing:
        th[k] = TH_TRANSLATIONS[k]

    dump(L10N / "app_th.arb", th)
    print(f"已删除死键 {len(dead)} 条，补入翻译 {len(missing)} 条")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
