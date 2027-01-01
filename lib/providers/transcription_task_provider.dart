// 转录任务状态管理 Provider
//
// keepAlive: 弹窗关闭后任务继续在后台运行。
// 管理各音频的 AI 转录任务生命周期：
// 上传 → 转录 → 完成（或失败）。
import 'dart:async';
import 'dart:convert';
import 'dart:math' show min;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider, Ref;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../analytics/models/event_names.dart';
import '../features/usage/usage_event.dart';
import '../features/usage/usage_providers.dart';
import '../utils/app_data_dir.dart';

import 'package:universal_io/io.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../database/providers.dart';
import '../features/auth/providers/auth_providers.dart'
    show supabaseSessionProvider;
import '../features/audio_import/audio_finalization_service.dart';
import '../features/audio_import/audio_transcode_service.dart';
import '../features/audio_import/transcription_audio_extractor.dart';
import '../features/audio_import/transcription_audio_segmenter.dart';
import '../features/remote_config/remote_config_providers.dart';
import '../features/subscription/providers/subscription_controller.dart'
    show entitlementQuotaDivergenceHandlerProvider;
import '../features/subscription/models/ai_quota_rejection.dart';
import '../models/audio_item.dart';
import '../models/german_region.dart';
import '../models/sentence.dart';
import '../models/word_timestamp.dart';
import '../providers/audio_library_provider.dart';
import '../providers/german_region_provider.dart';
import '../services/app_logger.dart';
import '../services/subtitle_auto_align_service.dart';
import '../services/subtitle_parser.dart';
import '../services/transcription_api_client.dart';
import 'transcript_change_sync_provider.dart';
import '../utils/audio_fingerprint.dart';
import '../utils/german_difficulty_analyzer.dart';
import '../utils/media_duration.dart';
import '../utils/srt_generator.dart';
import '../utils/transcript_stats.dart';
import '../utils/transcription_boundary_sync.dart';
import '../utils/transcription_segment_merger.dart';
import '../utils/transcription_segment_planner.dart';

part 'transcription_task_provider.g.dart';

// ─── 文件操作抽象（便于测试注入） ────────────────────────────

/// 封装转录流程中的文件系统操作，便于测试时 mock
class TranscriptionFileOps {
  const TranscriptionFileOps();

  /// 计算文件 SHA256
  Future<String> computeSha256(String filePath) => computeAudioSha256(filePath);

  /// 获取文件大小
  Future<int> getFileSize(String filePath) => File(filePath).length();

  /// 获取应用数据目录
  Future<Directory> getDataDir() => getAppDataDirectory();
}

/// 文件操作 Provider（测试时可覆盖）
@Riverpod(keepAlive: true)
TranscriptionFileOps transcriptionFileOps(Ref ref) =>
    const TranscriptionFileOps();

/// 转录成功后把原始音频转码为 m4a 的服务 Provider（测试时可覆盖）
@Riverpod(keepAlive: true)
AudioFinalizationService transcriptionFinalizationService(Ref ref) =>
    AudioFinalizationService();

/// 视频转录前抽取音轨的服务 Provider（测试时可覆盖）
@Riverpod(keepAlive: true)
TranscriptionAudioExtractor transcriptionAudioExtractor(Ref ref) =>
    TranscriptionAudioExtractor();

/// 云端转录上传前的临时音频压缩服务（测试时可覆盖）。
final transcriptionUploadTranscodeServiceProvider =
    Provider<AudioTranscodeService>((ref) => AudioTranscodeService());

/// 长音频/视频自动分段转录的分段器（测试时可覆盖）。
final transcriptionAudioSegmenterProvider =
    Provider<TranscriptionAudioSegmenter>(
      (ref) => TranscriptionAudioSegmenter(),
    );

// ─── 转录任务状态 ──────────────────────────────────────────

/// 转录任务状态基类
sealed class TranscriptionTaskState {
  const TranscriptionTaskState();
}

/// 空闲（未开始或已清除）
class TranscriptionIdle extends TranscriptionTaskState {
  const TranscriptionIdle();
}

/// 计算 SHA256 中
class TranscriptionHashing extends TranscriptionTaskState {
  const TranscriptionHashing();
}

/// 上传音频到 R2 中
class TranscriptionUploading extends TranscriptionTaskState {
  /// 整体上传进度 0.0 ~ 1.0（分片时按「已完成分片 + 当前分片进度」折算）
  final double progress;

  /// 当前处于第几个分片（从 0 开始）；0 且 segmentCount=0 表示未分片。
  final int segmentIndex;

  /// 总分片数；0/1 表示单文件流程。
  final int segmentCount;

  const TranscriptionUploading({
    this.progress = 0,
    this.segmentIndex = 0,
    this.segmentCount = 0,
  });
}

/// 正在将过大的上传文件压缩为临时音频，或正在准备长音频分片。
class TranscriptionCompressing extends TranscriptionTaskState {
  /// 已准备好的分片数（分段压缩阶段）。
  final int completedSegments;

  /// 当前计划的分片总数（细分时会增加）；0 表示单文件压缩。
  final int segmentCount;

  const TranscriptionCompressing({
    this.completedSegments = 0,
    this.segmentCount = 0,
  });
}

/// 转录处理中（已提交到 Deepgram）
class TranscriptionProcessing extends TranscriptionTaskState {
  /// 后端任务 ID
  final String jobId;

  /// 已完成并取回字幕的分片数（分段任务）。
  final int completedSegments;

  /// 总分片数；0/1 表示单文件流程。
  final int segmentCount;

  const TranscriptionProcessing({
    required this.jobId,
    this.completedSegments = 0,
    this.segmentCount = 0,
  });
}

/// 转录完成
class TranscriptionCompleted extends TranscriptionTaskState {
  const TranscriptionCompleted();
}

/// 转录失败
class TranscriptionFailed extends TranscriptionTaskState {
  /// 错误信息
  final String message;
  const TranscriptionFailed({required this.message});
}

/// 转录成功但无语音内容（音乐/背景音）
class TranscriptionEmptyResult extends TranscriptionTaskState {
  const TranscriptionEmptyResult();
}

/// 后端额度拒绝，由 UI 根据套餐展示升级或重置提示。
class TranscriptionQuotaExceeded extends TranscriptionTaskState {
  const TranscriptionQuotaExceeded({
    this.reason = AiQuotaRejectionReason.exhausted,
    this.rejection,
  });

  final AiQuotaRejectionReason reason;
  final AiQuotaRejection? rejection;
}

// ─── Provider ──────────────────────────────────────────────

/// 转录任务管理器
///
/// keepAlive: 弹窗关闭后任务仍在后台运行。
/// state: `Map<String, TranscriptionTaskState>`（audioId -> state）
@Riverpod(keepAlive: true)
class TranscriptionTaskManager extends _$TranscriptionTaskManager {
  static const _appMaxUploadBytes = 25 * 1024 * 1024;
  static const _persistedJobsKey = 'transcription_jobs_v1';

  /// 各任务的 CancelToken
  final Map<String, CancelToken> _cancelTokens = {};
  final _uuid = const Uuid();

  @override
  Map<String, TranscriptionTaskState> build() {
    // 应用重启后把仍在后台排队的任务接回来继续轮询（jobId 持久化在本地）。
    Future<void>.microtask(_restorePersistedJobs);
    return {};
  }

  /// 持久化进行中的云端任务，应用被系统杀掉后可在下次启动继续查询。
  Future<void> _persistJob({
    required String audioId,
    required String jobId,
    required String language,
    required String apiLanguage,
    required String transcriptionSha256,
    required String finalAudioSha256,
    required bool autoMergeShortSentences,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_persistedJobsKey);
      final map = <String, dynamic>{};
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) map.addAll(Map<String, dynamic>.from(decoded));
      }
      map[audioId] = {
        'jobId': jobId,
        'language': language,
        'apiLanguage': apiLanguage,
        'transcriptionSha256': transcriptionSha256,
        'finalAudioSha256': finalAudioSha256,
        'autoMergeShortSentences': autoMergeShortSentences,
        'savedAtMs': DateTime.now().millisecondsSinceEpoch,
      };
      await prefs.setString(_persistedJobsKey, jsonEncode(map));
    } catch (e) {
      AppLogger.log('Transcription', '持久化任务失败(忽略) id=$audioId err=$e');
    }
  }

  Future<void> _clearPersistedJob(String audioId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_persistedJobsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final map = Map<String, dynamic>.from(decoded);
      if (map.remove(audioId) == null) return;
      if (map.isEmpty) {
        await prefs.remove(_persistedJobsKey);
      } else {
        await prefs.setString(_persistedJobsKey, jsonEncode(map));
      }
    } catch (_) {}
  }

  /// 启动时恢复持久化的转录任务；有登录 token 时直接继续轮询。
  Future<void> _restorePersistedJobs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_persistedJobsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final map = Map<String, dynamic>.from(decoded);
      if (map.isEmpty) return;

      String? accessToken;
      try {
        accessToken =
            (await ref
                    .read(supabaseSessionProvider.future)
                    .timeout(const Duration(seconds: 3)))
                ?.accessToken;
      } catch (_) {
        accessToken = null;
      }
      if (accessToken == null || accessToken.isEmpty) return;
      if (!ref.mounted) return;

      final library = ref.read(audioLibraryProvider.notifier);
      for (final entry in map.entries) {
        // 单条坏记录不能拖垮其余任务的恢复。
        try {
          final audioId = entry.key;
          final data = entry.value;
          if (data is! Map) continue;
          final job = Map<String, dynamic>.from(data);
          final jobId = job['jobId'] as String?;
          final audioItem = library.getItemById(audioId);
          if (jobId == null || jobId.isEmpty || audioItem == null) {
            await _clearPersistedJob(audioId);
            continue;
          }
          final current = state[audioId];
          if (current is TranscriptionHashing ||
              current is TranscriptionCompressing ||
              current is TranscriptionUploading ||
              current is TranscriptionProcessing) {
            continue;
          }
          final language = job['language'] as String? ?? 'de';
          final apiLanguage = job['apiLanguage'] as String? ?? language;
          final transcriptionSha256 =
              job['transcriptionSha256'] as String? ??
              audioItem.originalAudioSha256 ??
              audioItem.audioSha256 ??
              '';
          final finalAudioSha256 =
              job['finalAudioSha256'] as String? ??
              audioItem.audioSha256 ??
              transcriptionSha256;
          final autoMerge = job['autoMergeShortSentences'] == true;
          final token = CancelToken();
          _cancelTokens[audioId] = token;
          _updateState(audioId, TranscriptionProcessing(jobId: jobId));
          unawaited(
            _pollRestoredJob(
              audioItem: audioItem,
              jobId: jobId,
              transcriptionSha256: transcriptionSha256,
              finalAudioSha256: finalAudioSha256,
              language: language,
              apiLanguage: apiLanguage,
              accessToken: accessToken,
              cancelToken: token,
              autoMergeShortSentences: autoMerge,
            ),
          );
        } catch (e) {
          AppLogger.log('Transcription', '恢复单个任务失败(跳过) id=${entry.key} err=$e');
        }
      }
    } catch (e) {
      AppLogger.log('Transcription', '恢复持久化任务失败(忽略) err=$e');
    }
  }

  /// 获取指定音频的任务状态
  TranscriptionTaskState getTaskState(String audioId) {
    return state[audioId] ?? const TranscriptionIdle();
  }

  /// 启动转录任务
  ///
  /// [audioItem] 要转录的音频项。
  /// [language] 转录语言 ('en' 或 'multi')。
  /// [accessToken] Supabase 登录态 token，用于访问受保护的 v2 转录 API。
  /// [autoMergeShortSentences] 是否自动合并短句（默认关闭）。关闭时后端返回
  /// provider 原生未合并分句（句子更短）。
  /// [force] 强制重新转录：跳过服务端已有字幕预取并通知后端忽略缓存。
  Future<void> startTranscription(
    AudioItem audioItem,
    String language, {
    required String accessToken,
    bool autoMergeShortSentences = false,
    bool force = false,
  }) async {
    final audioId = audioItem.id;
    // 奥地利/瑞士选项：转写请求用 de-AT / de-CH（网关附地区提示并单独缓存），
    // 本地字幕语言仍记录为原始 language。先等地区设置加载完，避免冷启动
    // 第一次转录读到默认德国。
    final region = await ref.read(germanRegionProvider.notifier).ensureLoaded();
    final apiLanguage = germanApiLanguageForRegion(language, region);

    // 防止重复发起
    final current = state[audioId];
    if (current is TranscriptionHashing ||
        current is TranscriptionCompressing ||
        current is TranscriptionUploading ||
        current is TranscriptionProcessing) {
      return;
    }

    final cancelToken = CancelToken();
    _cancelTokens[audioId] = cancelToken;

    // 上传压缩和视频抽音轨均可能产生临时文件，结束后统一清理。
    File? temporaryUploadFile;
    String? tempAudioPath;

    try {
      final api = ref.read(transcriptionApiClientProvider);
      final fileOps = ref.read(transcriptionFileOpsProvider);

      // ── 步骤 1: 计算 SHA256 ──
      _updateState(audioId, const TranscriptionHashing());
      final docDir = await fileOps.getDataDir();
      final audioPath = audioItem.audioPath;
      if (audioPath == null || audioPath.isEmpty) {
        _updateState(audioId, const TranscriptionFailed(message: 'unknown'));
        return;
      }
      final fullPath = p.join(docDir.path, audioPath);
      final finalAudioSha256 =
          audioItem.audioSha256 ?? await fileOps.computeSha256(fullPath);
      // 转录缓存 key（服务端）。始终用视频/原始文件指纹：同一视频在各平台 sha
      // 一致，跨设备/重导入才能命中缓存。视频抽出的音轨只是上传内容，其 ffmpeg
      // 产物 sha 因设备而异，绝不能用作缓存 key。
      var transcriptionSha256 =
          audioItem.originalAudioSha256 ?? finalAudioSha256;

      if (cancelToken.isCancelled) return;

      // 缓存最终文件 SHA256 到 AudioItem；转录缓存 key 不覆盖本地文件指纹。
      // 写回前重读最新素材，避免任务期间的重命名、置顶等编辑被旧对象覆盖。
      if (audioItem.audioSha256 == null) {
        final library = ref.read(audioLibraryProvider.notifier);
        final latest = library.getItemById(audioId);
        if (latest != null) {
          await library.updateAudioItem(
            latest.copyWith(audioSha256: finalAudioSha256),
          );
        }
      }

      // ── 步骤 1.5: 上传前先拉取服务端已有字幕（字幕记录或原始响应缓存） ──
      // 命中即直接保存，跳过抽音轨、压缩、上传与提交；未命中再走完整流程。
      // 强制重转跳过预取：否则旧字幕会被原样取回，等于没有重转。
      if (!force) {
        final cachedTranscript = await _fetchExistingTranscript(
          api: api,
          sha256: transcriptionSha256,
          language: apiLanguage,
          accessToken: accessToken,
          mergeSentences: autoMergeShortSentences,
        );
        if (cancelToken.isCancelled) return;
        if (cachedTranscript != null) {
          // 与提交命中缓存一致：短暂延迟让进度动画有展示机会
          await Future<void>.delayed(const Duration(milliseconds: 500));
          if (cancelToken.isCancelled) return;
          await _saveTranscriptAndFinish(
            audioItem,
            cachedTranscript,
            language,
            finalAudioSha256,
            autoMergeShortSentences: autoMergeShortSentences,
          );
          return;
        }
      }

      // ── 步骤 2: 视频先抽音轨；超限时再压缩实际上传文件。 ──

      // 视频条目：转录前抽出音轨，只上传音频（省带宽、免服务端解码视频）。
      // uploadPath 指向实际上传的文件：视频为临时 m4a，音频为原文件。
      // 抽取失败直接 TranscriptionFailed('audioExtractionFailed') 并返回，
      // 不再静默回退上传整段视频。缓存 key (transcriptionSha256) 不受影响，
      // 仍是稳定的视频 sha——音轨仅作上传内容。
      var uploadPath = fullPath;
      if (audioItem.isVideo) {
        final extracted = await ref
            .read(transcriptionAudioExtractorProvider)
            .extractAudioTrack(dataDir: docDir, videoAbsolutePath: fullPath);
        if (cancelToken.isCancelled) return;
        if (extracted == null) {
          // 抽音轨失败不再静默回退上传整段视频（带宽翻几倍、服务端还要解码）。
          // 明确失败让用户重试，而不是在用户不知情下上传几百 MB 视频。
          _updateState(
            audioId,
            const TranscriptionFailed(message: 'audioExtractionFailed'),
          );
          return;
        }
        tempAudioPath = extracted;
        uploadPath = extracted;
      }

      final transcriptionLimits = ref.read(remoteTranscriptionLimitsProvider);
      final maxUploadBytes = min(
        transcriptionLimits.maxUploadBytes,
        _appMaxUploadBytes,
      );
      final maxDurationSeconds = transcriptionLimits.maxDurationSeconds;

      // 实际音频时长：视频取抽出的音轨、音频取原文件，由 ffprobe 读取。
      // 探测失败回退素材库时长（导入时已探测），再回退下方 media_kit 读数。
      final segmenter = ref.read(transcriptionAudioSegmenterProvider);
      final probedDuration = await segmenter.probeDuration(uploadPath);
      if (cancelToken.isCancelled) return;
      var actualDuration = probedDuration;
      if (actualDuration == null && audioItem.totalDuration > 0) {
        actualDuration = Duration(seconds: audioItem.totalDuration);
      }

      // 超过单片时长限制：客户端自动分段转录，每片再按远程字节上限约束。
      if (actualDuration != null &&
          actualDuration > Duration(seconds: maxDurationSeconds)) {
        await _runSegmentedTranscription(
          audioItem: audioItem,
          uploadPath: uploadPath,
          fullPath: fullPath,
          docDir: docDir,
          language: language,
          apiLanguage: apiLanguage,
          transcriptionSha256: transcriptionSha256,
          finalAudioSha256: finalAudioSha256,
          accessToken: accessToken,
          autoMergeShortSentences: autoMergeShortSentences,
          force: force,
          cancelToken: cancelToken,
          maxDurationSeconds: maxDurationSeconds,
          maxUploadBytes: maxUploadBytes,
          knownDuration: actualDuration,
          segmenter: segmenter,
        );
        return;
      }

      var mimeType = _getMimeType(uploadPath);
      var fileSize = await fileOps.getFileSize(uploadPath);
      if (fileSize > maxUploadBytes) {
        _updateState(audioId, const TranscriptionCompressing());
        final tempDir = Directory(
          p.join(docDir.path, 'tmp', 'transcription_upload'),
        );
        await tempDir.create(recursive: true);
        temporaryUploadFile = File(p.join(tempDir.path, '${_uuid.v4()}.m4a'));
        final compressed = await ref
            .read(transcriptionUploadTranscodeServiceProvider)
            .transcodeForTranscriptionUpload(
              source: File(uploadPath),
              output: temporaryUploadFile,
            );
        if (cancelToken.isCancelled) return;
        if (!compressed) {
          _updateState(
            audioId,
            const TranscriptionFailed(message: 'compression'),
          );
          return;
        }
        uploadPath = temporaryUploadFile.path;
        fileSize = await fileOps.getFileSize(uploadPath);
        if (fileSize > maxUploadBytes) {
          // 整段压缩后仍超过远程字节上限：按实际时长自动分段，逐片再压缩上线。
          // 分片源仍用整段压缩前的原文件，避免低码率二次编码叠加损失。
          AppLogger.log(
            'Transcription',
            '压缩后仍超字节上限，转分段转录 | size=$fileSize '
                'max=$maxUploadBytes durationMs=${actualDuration?.inMilliseconds}',
          );
          await _runSegmentedTranscription(
            audioItem: audioItem,
            uploadPath: tempAudioPath ?? fullPath,
            fullPath: fullPath,
            docDir: docDir,
            language: language,
            apiLanguage: apiLanguage,
            transcriptionSha256: transcriptionSha256,
            finalAudioSha256: finalAudioSha256,
            accessToken: accessToken,
            autoMergeShortSentences: autoMergeShortSentences,
            force: force,
            cancelToken: cancelToken,
            maxDurationSeconds: maxDurationSeconds,
            maxUploadBytes: maxUploadBytes,
            knownDuration: actualDuration,
            segmenter: segmenter,
          );
          return;
        }
        // 缓存标识始终是素材原始指纹（transcriptionSha256），不能被压缩产物
        // 的 sha 覆盖：ffmpeg 产物每次略有不同，覆盖会让同一素材永远命中不了
        // 上传去重与字幕缓存。压缩文件只作为上传内容，上传校验单独留在远端。
        mimeType = 'audio/mp4';
      }

      _updateState(audioId, const TranscriptionUploading());
      AppLogger.log(
        'Transcription',
        'Step 2 上传 | isVideo=${audioItem.isVideo} sha256=$transcriptionSha256 '
            'size=$fileSize mime=$mimeType',
      );

      final uploadResp = await api.getUploadUrl(
        sha256: transcriptionSha256,
        mimeType: mimeType,
        fileSize: fileSize,
        accessToken: accessToken,
      );

      if (cancelToken.isCancelled) return;

      // 音频未存在，需上传
      if (!uploadResp.audioExists && uploadResp.uploadUrl != null) {
        await api.uploadToR2(
          uploadUrl: uploadResp.uploadUrl!,
          filePath: uploadPath,
          contentType: mimeType,
          cancelToken: cancelToken,
          onProgress: (sent, total) {
            if (total > 0) {
              _updateState(
                audioId,
                TranscriptionUploading(progress: sent / total),
              );
            }
          },
        );
      }

      if (cancelToken.isCancelled) return;

      // ── 步骤 3: 提交转录 ──
      _updateState(audioId, const TranscriptionProcessing(jobId: ''));

      final durationSeconds = actualDuration != null
          ? (actualDuration.inMilliseconds / 1000).ceil()
          : audioItem.totalDuration > 0
          ? audioItem.totalDuration
          : await getMediaDurationSeconds(audioPath);
      if (cancelToken.isCancelled) return;
      final submitResp = await api.submitTranscription(
        sha256: transcriptionSha256,
        fileName: _displayFileNameForTranscription(audioItem, fullPath),
        objectName: uploadResp.objectName,
        publicUrl: uploadResp.publicUrl,
        mimeType: mimeType,
        fileSize: fileSize,
        language: apiLanguage,
        accessToken: accessToken,
        mergeSentences: autoMergeShortSentences,
        durationSeconds: durationSeconds > 0 ? durationSeconds : null,
        force: force,
      );

      if (cancelToken.isCancelled) return;

      if (submitResp.cached && submitResp.transcript != null) {
        // 字幕缓存命中 → 加短暂延迟让进度动画有展示机会
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (cancelToken.isCancelled) return;
        await _saveTranscriptAndFinish(
          audioItem,
          submitResp.transcript!,
          language,
          finalAudioSha256,
          autoMergeShortSentences: autoMergeShortSentences,
        );
        return;
      }

      if (submitResp.jobId == null) {
        _updateState(audioId, const TranscriptionFailed(message: 'server'));
        return;
      }

      // ── 步骤 4: 轮询任务状态 ──
      _updateState(audioId, TranscriptionProcessing(jobId: submitResp.jobId!));
      unawaited(
        _persistJob(
          audioId: audioId,
          jobId: submitResp.jobId!,
          language: language,
          apiLanguage: apiLanguage,
          transcriptionSha256: transcriptionSha256,
          finalAudioSha256: finalAudioSha256,
          autoMergeShortSentences: autoMergeShortSentences,
        ),
      );
      final transcript = await _pollJobTranscript(
        audioId: audioId,
        jobId: submitResp.jobId!,
        transcriptSha256: transcriptionSha256,
        apiLanguage: apiLanguage,
        accessToken: accessToken,
        cancelToken: cancelToken,
        autoMergeShortSentences: autoMergeShortSentences,
      );
      if (transcript != null && !cancelToken.isCancelled) {
        await _saveTranscriptAndFinish(
          audioItem,
          transcript,
          language,
          finalAudioSha256,
          autoMergeShortSentences: autoMergeShortSentences,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) return;
      AppLogger.log(
        'Transcription',
        '❌ 转录失败(Dio) | type=${e.type} status=${e.response?.statusCode} '
            'msg=${e.message ?? e.error} body=${e.response?.data}',
      );
      // 后端额度拒绝交由 UI 根据套餐提示升级或等待重置。
      if (AiQuotaRejection.isQuotaResponse(
        e.response?.statusCode,
        e.response?.data,
      )) {
        final responseData = e.response?.data;
        final responseCode = responseData is Map ? responseData['code'] : null;
        // 只有实际触顶才需要对账；套餐门禁和功能禁用不是权益分歧。
        if (e.response?.statusCode == 402 &&
            (responseCode == null || responseCode == 'quota_exceeded')) {
          ref.read(entitlementQuotaDivergenceHandlerProvider)('transcription');
        }
        final rejection = AiQuotaRejection.fromResponseData(responseData);
        _updateState(
          audioId,
          TranscriptionQuotaExceeded(
            reason: rejection.reason,
            rejection: rejection,
          ),
        );
        return;
      }
      _updateState(
        audioId,
        TranscriptionFailed(message: _userFriendlyError(e)),
      );
    } catch (e, st) {
      AppLogger.log('Transcription', '❌ 转录失败(非网络) | $e\n$st');
      _updateState(audioId, const TranscriptionFailed(message: 'unknown'));
    } finally {
      // 持久化的 jobId 只服务于中断恢复：正常结束/异常结束都清掉；
      // 应用被系统杀掉时 finally 不会执行，记录才会保留给下次启动。
      unawaited(_clearPersistedJob(audioId));
      // 清理视频抽出的临时音轨（上传后即无用；原视频文件不受影响）。
      if (tempAudioPath != null) {
        try {
          final tmp = File(tempAudioPath);
          if (await tmp.exists()) await tmp.delete();
        } catch (_) {}
      }
      if (temporaryUploadFile != null && await temporaryUploadFile.exists()) {
        try {
          await temporaryUploadFile.delete();
        } catch (e) {
          AppLogger.log('Transcription', '临时压缩文件清理失败: $e');
        }
      }
    }
  }

  /// 取消转录任务
  void cancelTranscription(String audioId) {
    _cancelTokens[audioId]?.cancel();
    _cancelTokens.remove(audioId);
    unawaited(_clearPersistedJob(audioId));
    _updateState(audioId, const TranscriptionIdle());
  }

  /// 清除已完成/失败的状态
  void clearState(String audioId) {
    unawaited(_clearPersistedJob(audioId));
    state = Map.of(state)..remove(audioId);
  }

  /// 将 DioException 转换为简短的错误码
  String _userFriendlyError(DioException e) {
    final responseData = e.response?.data;
    final backendCode = responseData is Map ? responseData['code'] : null;
    if (backendCode is String) {
      final localizedCode = switch (backendCode) {
        'file_too_large' => 'fileTooLarge',
        'audio_not_found' => 'audioNotFound',
        'audio_expired' => 'audioExpired',
        'missing_fields' => 'requestInvalid',
        'api_deprecated' => 'apiDeprecated',
        _ => null,
      };
      if (localizedCode != null) return localizedCode;
    }

    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout => 'connection',
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'timeout',
      DioExceptionType.badResponse => 'server',
      _ => 'unknown',
    };
  }

  // ─── 内部方法 ──────────────────────────────────────────

  /// 上传前向服务端拉取已有字幕。
  ///
  /// - 命中：返回字幕（服务端按缓存计费，同一份字幕对同一用户只扣一次）。
  /// - 404（音频或字幕不存在）：返回 null，继续上传 + 提交流程。
  /// - 额度拒绝、登录失效、取消：向上抛出，由 [startTranscription] 统一处理。
  /// - 其他错误（网络、5xx）：记录后返回 null，不影响正常转录。
  Future<TranscriptResult?> _fetchExistingTranscript({
    required TranscriptionApiClient api,
    required String sha256,
    required String language,
    required String accessToken,
    required bool mergeSentences,
  }) async {
    try {
      final transcript = await api.getTranscript(
        sha256,
        language,
        accessToken: accessToken,
        mergeSentences: mergeSentences,
      );
      AppLogger.log(
        'Transcription',
        'Step 1.5 已有字幕，跳过上传 | sha256=$sha256 language=$language '
            'sentences=${transcript.sentences.length}',
      );
      return transcript;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (e.type == DioExceptionType.cancel ||
          status == 401 ||
          AiQuotaRejection.isQuotaResponse(status, e.response?.data)) {
        rethrow;
      }
      if (status == 404) {
        AppLogger.log(
          'Transcription',
          'Step 1.5 无已有字幕，继续上传 | sha256=$sha256 language=$language',
        );
      } else {
        AppLogger.log(
          'Transcription',
          '⚠️ Step 1.5 拉取已有字幕失败，继续上传 | sha256=$sha256 '
              'type=${e.type} status=$status',
        );
      }
      return null;
    }
  }

  void _updateState(String audioId, TranscriptionTaskState taskState) {
    state = Map.of(state)..[audioId] = taskState;
  }

  /// 恢复启动前持久化的单文件任务：轮询成功后按原流程保存字幕。
  Future<void> _pollRestoredJob({
    required AudioItem audioItem,
    required String jobId,
    required String transcriptionSha256,
    required String finalAudioSha256,
    required String language,
    required String apiLanguage,
    required String accessToken,
    required CancelToken cancelToken,
    required bool autoMergeShortSentences,
  }) async {
    final transcript = await _pollJobTranscript(
      audioId: audioItem.id,
      jobId: jobId,
      transcriptSha256: transcriptionSha256,
      apiLanguage: apiLanguage,
      accessToken: accessToken,
      cancelToken: cancelToken,
      autoMergeShortSentences: autoMergeShortSentences,
    );
    if (transcript != null && !cancelToken.isCancelled) {
      await _saveTranscriptAndFinish(
        audioItem,
        transcript,
        language,
        finalAudioSha256,
        autoMergeShortSentences: autoMergeShortSentences,
      );
    }
  }

  /// 轮询单个转录任务并返回字幕结果（不落库）。
  ///
  /// 指数退避：2s 起步，×1.5 增长，封顶 15s，最多 10 分钟（与网关 Whisper
  /// 600 秒超时对齐）。失败/超时/响应异常会写入 Failed 状态并返回 null；
  /// 取消直接返回 null（状态由取消入口重置）；额度拒绝向调用方抛出。
  Future<TranscriptResult?> _pollJobTranscript({
    required String audioId,
    required String jobId,
    required String transcriptSha256,
    required String apiLanguage,
    required String accessToken,
    required CancelToken cancelToken,
    required bool autoMergeShortSentences,
  }) async {
    final api = ref.read(transcriptionApiClientProvider);
    const initialInterval = Duration(seconds: 2);
    const maxInterval = Duration(seconds: 15);
    // 与网关 _async_asr_worker 的 Whisper 超时（600 秒）对齐：长音频转完之前客户端不能先放弃
    const maxDuration = Duration(minutes: 10);
    final deadline = DateTime.now().add(maxDuration);
    var interval = initialInterval;

    while (DateTime.now().isBefore(deadline)) {
      if (cancelToken.isCancelled) return null;

      await Future<void>.delayed(interval);
      if (cancelToken.isCancelled) return null;

      // 下一轮间隔 ×1.5 增长，封顶 maxInterval
      final grown = (interval.inMilliseconds * 1.5).round();
      interval = grown >= maxInterval.inMilliseconds
          ? maxInterval
          : Duration(milliseconds: grown);

      try {
        final status = await api.getJobStatus(jobId, accessToken: accessToken);

        if (status.isCompleted) {
          final transcript = await api.getTranscript(
            transcriptSha256,
            apiLanguage,
            accessToken: accessToken,
            jobId: jobId,
            mergeSentences: autoMergeShortSentences,
          );
          if (cancelToken.isCancelled) return null;
          return transcript;
        }

        if (status.isFailed) {
          AppLogger.log(
            'Transcription',
            '❌ 后端任务失败 | jobId=$jobId errorMessage=${status.errorMessage}',
          );
          unawaited(_clearPersistedJob(audioId));
          _updateState(audioId, const TranscriptionFailed(message: 'server'));
          return null;
        }
      } on DioException catch (e) {
        if (cancelToken.isCancelled || e.type == DioExceptionType.cancel) {
          return null;
        }
        // 额度拒绝交给提交入口统一处理，避免轮询直到超时。
        if (AiQuotaRejection.isQuotaResponse(
          e.response?.statusCode,
          e.response?.data,
        )) {
          rethrow;
        }
        // 轮询中的网络错误不立即失败，继续重试（拦截器已记录详情）
        AppLogger.log(
          'Transcription',
          '轮询出错(将重试) | jobId=$jobId type=${e.type} status=${e.response?.statusCode}',
        );
      } catch (e) {
        // 响应结构异常（例如 status 字段缺失/类型变了）会让循环异常逃逸，
        // 任务永远停在 Processing 且重试被「防止重复发起」挡住。这里明确
        // 失败并清掉持久化 job，让用户可以重试。
        AppLogger.log('Transcription', '❌ 轮询响应异常，任务终止 | jobId=$jobId err=$e');
        unawaited(_clearPersistedJob(audioId));
        _updateState(audioId, const TranscriptionFailed(message: 'invalid'));
        return null;
      }
    }

    // 超时
    unawaited(_clearPersistedJob(audioId));
    _updateState(audioId, const TranscriptionFailed(message: 'timeout'));
    return null;
  }

  /// 长音频/视频分段转录：准备分片 → 逐片上传/提交/轮询 → 合并词句时间轴。
  ///
  /// 任一分片失败时整个任务失败且不调用 [_saveTranscriptAndFinish]，
  /// 原有字幕保持不变。临时分片目录在 finally 中无条件清理。
  Future<void> _runSegmentedTranscription({
    required AudioItem audioItem,
    required String uploadPath,
    required String fullPath,
    required Directory docDir,
    required String language,
    required String apiLanguage,
    required String transcriptionSha256,
    required String finalAudioSha256,
    required String accessToken,
    required bool autoMergeShortSentences,
    required bool force,
    required CancelToken cancelToken,
    required int maxDurationSeconds,
    required int maxUploadBytes,
    required Duration? knownDuration,
    required TranscriptionAudioSegmenter segmenter,
  }) async {
    final audioId = audioItem.id;
    final api = ref.read(transcriptionApiClientProvider);
    final segmentDir = Directory(
      p.join(docDir.path, 'tmp', 'transcription_segments', _uuid.v4()),
    );
    try {
      _updateState(audioId, const TranscriptionCompressing());
      PreparedTranscriptionAudio prepared;
      try {
        prepared = await segmenter.prepare(
          sourcePath: uploadPath,
          outputDir: segmentDir,
          maxDurationSeconds: maxDurationSeconds,
          maxUploadBytes: maxUploadBytes,
          knownDuration: knownDuration,
          isCancelled: () => cancelToken.isCancelled,
          onProgress: (completed, total) {
            if (cancelToken.isCancelled) return;
            _updateState(
              audioId,
              TranscriptionCompressing(
                completedSegments: completed,
                segmentCount: total,
              ),
            );
          },
        );
      } on TranscriptionSegmentException catch (e) {
        if (cancelToken.isCancelled ||
            e.failure == TranscriptionSegmentFailure.cancelled) {
          return;
        }
        final code = switch (e.failure) {
          TranscriptionSegmentFailure.compression => 'compression',
          TranscriptionSegmentFailure.compressedFileTooLarge =>
            'compressedFileTooLarge',
          _ => 'unknown',
        };
        _updateState(audioId, TranscriptionFailed(message: code));
        return;
      }
      if (cancelToken.isCancelled) return;

      final segments = prepared.segments;
      final total = segments.length;
      if (total == 0) {
        _updateState(audioId, const TranscriptionFailed(message: 'unknown'));
        return;
      }

      final displayName = _displayFileNameForTranscription(audioItem, fullPath);
      final transcripts = <TranscriptResult>[];
      for (var i = 0; i < total; i++) {
        if (cancelToken.isCancelled) return;
        final segment = segments[i];
        final segmentSha = TranscriptionSegmentPlanner.cacheSha256(
          parentSha256: transcriptionSha256,
          range: segment.range,
        );
        _updateState(
          audioId,
          TranscriptionUploading(
            progress: i / total,
            segmentIndex: i,
            segmentCount: total,
          ),
        );

        final uploadResp = await api.getUploadUrl(
          sha256: segmentSha,
          mimeType: 'audio/mp4',
          fileSize: segment.fileSize,
          accessToken: accessToken,
        );
        if (cancelToken.isCancelled) return;

        if (!uploadResp.audioExists && uploadResp.uploadUrl != null) {
          await api.uploadToR2(
            uploadUrl: uploadResp.uploadUrl!,
            filePath: segment.filePath,
            contentType: 'audio/mp4',
            cancelToken: cancelToken,
            onProgress: (sent, uploadedTotal) {
              if (cancelToken.isCancelled || uploadedTotal <= 0) return;
              final inSegment = (sent / uploadedTotal).clamp(0.0, 1.0);
              final overall = ((i + inSegment) / total).clamp(0.0, 1.0);
              _updateState(
                audioId,
                TranscriptionUploading(
                  progress: overall,
                  segmentIndex: i,
                  segmentCount: total,
                ),
              );
            },
          );
        }
        if (cancelToken.isCancelled) return;

        _updateState(
          audioId,
          TranscriptionProcessing(
            jobId: '',
            completedSegments: i,
            segmentCount: total,
          ),
        );
        final submitResp = await api.submitTranscription(
          sha256: segmentSha,
          fileName: '$displayName (${i + 1}/$total)',
          objectName: uploadResp.objectName,
          publicUrl: uploadResp.publicUrl,
          mimeType: 'audio/mp4',
          fileSize: segment.fileSize,
          language: apiLanguage,
          accessToken: accessToken,
          mergeSentences: autoMergeShortSentences,
          durationSeconds: segment.range.durationSeconds,
          force: force,
        );
        if (cancelToken.isCancelled) return;

        TranscriptResult? segmentTranscript;
        if (submitResp.cached && submitResp.transcript != null) {
          segmentTranscript = submitResp.transcript;
        } else if (submitResp.jobId == null) {
          _updateState(audioId, const TranscriptionFailed(message: 'server'));
          return;
        } else {
          _updateState(
            audioId,
            TranscriptionProcessing(
              jobId: submitResp.jobId!,
              completedSegments: i,
              segmentCount: total,
            ),
          );
          segmentTranscript = await _pollJobTranscript(
            audioId: audioId,
            jobId: submitResp.jobId!,
            transcriptSha256: segmentSha,
            apiLanguage: apiLanguage,
            accessToken: accessToken,
            cancelToken: cancelToken,
            autoMergeShortSentences: autoMergeShortSentences,
          );
        }
        if (segmentTranscript == null || cancelToken.isCancelled) return;
        transcripts.add(segmentTranscript);
        AppLogger.log(
          'Transcription',
          '分段完成 ${i + 1}/$total rangeMs='
              '${segment.range.startMs}-${segment.range.endMs} '
              'sentences=${segmentTranscript.sentences.length}',
        );
      }
      // 最后一片取回后用户可能已取消：不再合并落库，避免覆盖原字幕。
      if (cancelToken.isCancelled) return;

      final merged = mergeSegmentTranscripts(
        segments: [for (final segment in segments) segment.range],
        transcripts: transcripts,
      );
      await _saveTranscriptAndFinish(
        audioItem,
        merged,
        language,
        finalAudioSha256,
        autoMergeShortSentences: autoMergeShortSentences,
      );
    } finally {
      try {
        if (await segmentDir.exists()) {
          await segmentDir.delete(recursive: true);
        }
      } catch (e) {
        AppLogger.log('Transcription', '分段临时目录清理失败: $e');
      }
    }
  }

  /// 保存转录结果到 DB（transcript_srt 列）并更新 AudioItem
  Future<void> _saveTranscriptAndFinish(
    AudioItem audioItem,
    TranscriptResult transcript,
    String language,
    String sha256, {
    bool autoMergeShortSentences = false,
  }) async {
    unawaited(_clearPersistedJob(audioItem.id));
    // 转录结果为空（音频无人声），不保存 SRT，提示用户
    if (transcript.sentences.isEmpty) {
      _cancelTokens.remove(audioItem.id);
      _updateState(audioItem.id, const TranscriptionEmptyResult());
      return;
    }

    // 主动发起转录时，预取命中、提交命中与异步任务完成三条云端响应路径
    // 统一按语言与合并开关决定是否尝试德语长串句界恢复。
    final restoreGermanBoundaries =
        isGermanLanguageCode(language) && !autoMergeShortSentences;
    final alignedSentences = await _alignSentencesIfPossible(
      audioItem,
      transcript,
      language: language,
      autoMergeShortSentences: autoMergeShortSentences,
      restoreGermanBoundaries: restoreGermanBoundaries,
    );
    // 德语句界恢复由词区间得出，保留原始词时间不变，不做句界回写。
    final restoredGermanSplit =
        restoreGermanBoundaries &&
        transcript.sentences.length == 1 &&
        alignedSentences.length > 1;
    final alignedWords = transcript.words == null
        ? null
        : restoredGermanSplit
        ? transcript.words!
        : synchronizeWordTimestampsToSentenceBounds(
            alignedSentences,
            transcript.words!,
          );
    final srtContent = generateSrtContent(alignedSentences);
    final stats = await getTranscriptStatsFromSrt(srtContent);
    // 异步间隙后 manager 可能已被 invalidate（如切库），过期则丢弃，不再访问 ref。
    if (!ref.mounted) return;

    // 覆盖已有字幕前取出旧句：落库后要把收藏与学习断点换算到新句子。
    var oldSentences = const <Sentence>[];
    try {
      final oldSrt = await ref
          .read(audioItemDaoProvider)
          .getTranscriptSrt(audioItem.id);
      if (oldSrt != null && oldSrt.trim().isNotEmpty) {
        oldSentences = await SubtitleParser.parseSubtitleString(oldSrt);
      }
    } catch (e) {
      AppLogger.log('Transcription', '读取旧字幕失败(忽略) id=${audioItem.id} err=$e');
    }

    // ── 转码（best-effort）──
    // 新流程：导入保留原始音频，转录上传原始；拿到字幕后顺带把原始转码为 m4a。
    // 转码失败静默处理：仍保存字幕、保留原始音频，避免转码 bug 把音频挡在学习外。
    // 仅对「尚未转码的用户导入」执行：remoteAudioId==null（非社区）且
    // audioSha256==originalAudioSha256（存的还是原始文件）。老数据/已转码/社区跳过。
    //
    // 视频条目必须跳过：transcodeExisting 只保留音轨转 m4a，会把视频转成纯音频、
    // 丢掉画面并令 isVideo 派生失真。视频永远保留原始文件（后续要真实播放视频）。
    final needTranscode =
        audioItem.remoteAudioId == null &&
        !audioItem.isVideo &&
        audioItem.audioPath != null &&
        audioItem.originalAudioSha256 != null &&
        audioItem.audioSha256 == audioItem.originalAudioSha256;
    var finalAudioPath = audioItem.audioPath;
    var finalSha = sha256;
    var transcoded = false;
    if (needTranscode) {
      try {
        final dataDir = await ref
            .read(transcriptionFileOpsProvider)
            .getDataDir();
        final finalizationService = ref.read(
          transcriptionFinalizationServiceProvider,
        );
        final result = await finalizationService.transcodeExisting(
          dataDir: dataDir,
          relativePath: audioItem.audioPath!,
        );
        finalAudioPath = result.relativePath;
        finalSha = result.sha256;
        transcoded = true;
      } catch (e) {
        AppLogger.log(
          'Transcription',
          '转码失败(静默,保留原始) id=${audioItem.id} err=$e',
        );
      }
    }

    if (!ref.mounted) return;

    // 字幕内容 + 词级时间戳原子写入 DB（transcript_srt 列成为唯一真相源）
    final wordsJson = (alignedWords != null && alignedWords.isNotEmpty)
        ? encodeWordTimestamps(alignedWords)
        : null;
    try {
      final audioDao = ref.read(audioItemDaoProvider);
      await audioDao.saveTranscriptContent(
        audioItem.id,
        srt: srtContent,
        wordTimestampsJson: wordsJson,
      );
    } catch (e, st) {
      // 字幕没落库就不能报「转录完成」：用户退出再进会看到旧字幕或没有字幕。
      AppLogger.log(
        'Transcription',
        '❌ 保存字幕内容失败 id=${audioItem.id} err=$e\n$st',
      );
      _cancelTokens.remove(audioItem.id);
      _updateState(audioItem.id, const TranscriptionFailed(message: 'unknown'));
      return;
    }
    if (!ref.mounted) return;

    // 更新 AudioItem 模型列（transcriptPath 置 null，内容在 DB 列）。
    // 写回前重新读取最新素材：任务可能跑了数分钟，期间用户可能重命名、
    // 置顶或改标签；用启动时的旧对象整体 copyWith 会把那些修改覆盖掉。
    try {
      final library = ref.read(audioLibraryProvider.notifier);
      final latest = library.getItemById(audioItem.id);
      if (latest == null) {
        // 素材在转录期间被删除：丢弃结果，不能再把它写回列表/数据库。
        AppLogger.log('Transcription', '⚠️ 转录完成但素材已删除 id=${audioItem.id}');
        _cancelTokens.remove(audioItem.id);
        return;
      }
      await library.updateAudioItem(
        latest.copyWith(
          audioPath: finalAudioPath,
          transcriptPath: null,
          transcriptSource: TranscriptSource.ai,
          transcriptLanguage: language,
          audioSha256: finalSha,
          sentenceCount: stats.$1,
          wordCount: stats.$2,
          difficulty:
              estimateGermanDifficultyFromSrt(
                srtContent,
                durationSeconds: latest.totalDuration,
              )?.code ??
              latest.difficulty,
        ),
      );
    } catch (e, st) {
      AppLogger.log(
        'Transcription',
        '❌ 更新音频记录失败 id=${audioItem.id} err=$e\n$st',
      );
      _cancelTokens.remove(audioItem.id);
      _updateState(audioItem.id, const TranscriptionFailed(message: 'unknown'));
      return;
    }

    // 覆盖字幕后的学习数据对齐：收藏按时间锚点改写，学习断点按时间换算。
    // 同步失败只记录日志，不回滚已经落库的新字幕。
    if (oldSentences.isNotEmpty) {
      try {
        final newSentences = await SubtitleParser.parseSubtitleString(
          srtContent,
        );
        await ref
            .read(transcriptChangeSyncProvider)
            .apply(
              audioItem.id,
              oldSentences: oldSentences,
              newSentences: newSentences,
            );
      } catch (e, st) {
        AppLogger.log(
          'Transcription',
          '⚠️ 字幕替换后学习数据同步失败 id=${audioItem.id} err=$e\n$st',
        );
      }
    }

    // DB 更新后再删除旧原始文件，避免中途崩溃导致 audioPath 指向不存在文件。
    // 引用检查：同内容导入会复用同一文件（多个条目共享 audioPath）。当前条目已
    // 更新为转码后路径，若仍有其他条目引用旧文件则不能删，否则会删掉它们的音频。
    if (transcoded &&
        finalAudioPath != audioItem.audioPath &&
        audioItem.audioPath != null) {
      final stillReferenced = ref
          .read(audioLibraryProvider)
          .audioItems
          .any((it) => it.audioPath == audioItem.audioPath);
      if (!stillReferenced) {
        try {
          final dataDir = await ref
              .read(transcriptionFileOpsProvider)
              .getDataDir();
          final oldFile = File(p.join(dataDir.path, audioItem.audioPath!));
          if (await oldFile.exists()) await oldFile.delete();
        } catch (e) {
          AppLogger.log('Transcription', '删除原始音频失败(忽略) err=$e');
        }
      }
    }

    _updateState(audioItem.id, const TranscriptionCompleted());
    _cancelTokens.remove(audioItem.id);
    ref
        .read(usageTrackerProvider)
        .record(
          UsageEvent.aiTranscriptionCompleted,
          analyticsParams: {
            EventParams.audioId: audioItem.id,
            EventParams.audioName: audioItem.name,
          },
        );

    // 10 秒后自动清理 completed 状态，避免内存累积
    Future.delayed(const Duration(seconds: 10), () {
      if (!ref.mounted) return;
      if (state[audioItem.id] is TranscriptionCompleted) {
        clearState(audioItem.id);
      }
    });
  }

  /// 在 AI 转录完成后尝试用本地音频静音区间微调句边界。
  ///
  /// 仅对“用户自己的音频 + AI 词级时间戳齐全”生效。
  /// 德语且未合并短句时，三条云端响应路径都尝试恢复单条无标点超长串的句界。
  /// 任意失败都只记录日志并回退到原始句边界。
  Future<List<TranscriptSentence>> _alignSentencesIfPossible(
    AudioItem audioItem,
    TranscriptResult transcript, {
    required String language,
    bool autoMergeShortSentences = false,
    bool restoreGermanBoundaries = false,
  }) async {
    if (audioItem.remoteAudioId != null ||
        audioItem.audioPath == null ||
        audioItem.audioPath!.isEmpty ||
        transcript.words == null ||
        transcript.words!.isEmpty ||
        transcript.sentences.isEmpty) {
      return transcript.sentences;
    }

    final fileOps = ref.read(transcriptionFileOpsProvider);
    final fullAudioPath = await _resolveAudioPath(audioItem, fileOps);
    if (fullAudioPath == null) {
      AppLogger.log(
        'SubtitleAutoAlign',
        'skip auto-align: audio path unavailable for ${audioItem.id}',
      );
      return transcript.sentences;
    }

    try {
      final autoAlignService = ref.read(subtitleAutoAlignServiceProvider);
      if (restoreGermanBoundaries) {
        return await autoAlignService.alignIfPossible(
          audioPath: fullAudioPath,
          sentences: transcript.sentences,
          words: transcript.words!,
          language: language,
          autoMergeShortSentences: autoMergeShortSentences,
        );
      }
      return await autoAlignService.alignIfPossible(
        audioPath: fullAudioPath,
        sentences: transcript.sentences,
        words: transcript.words!,
      );
    } catch (error) {
      AppLogger.log(
        'SubtitleAutoAlign',
        'skip auto-align in transcription flow: $error',
      );
      return transcript.sentences;
    }
  }

  Future<String?> _resolveAudioPath(
    AudioItem audioItem,
    TranscriptionFileOps fileOps,
  ) async {
    final audioPath = audioItem.audioPath;
    if (audioPath == null || audioPath.isEmpty) return null;
    if (p.isAbsolute(audioPath)) return audioPath;

    final dataDir = await fileOps.getDataDir();
    return p.join(dataDir.path, audioPath);
  }

  /// AI 转录提交给后端的文件名优先使用用户可见的音频名称。
  ///
  /// 本地导入/下载后的沙盒文件名可能是 SHA256，不能代表用户原始音频名称；
  /// 异常空名称则回退到实际路径 basename，保证后端仍收到可用文件名。
  String _displayFileNameForTranscription(
    AudioItem audioItem,
    String fullPath,
  ) {
    final displayName = audioItem.name.trim();
    return displayName.isNotEmpty ? displayName : p.basename(fullPath);
  }

  /// 测试入口：根据文件扩展名推断 MIME 类型
  @visibleForTesting
  static String getMimeTypeForTest(String filePath) => _getMimeType(filePath);

  /// 根据文件扩展名推断 MIME 类型
  static String _getMimeType(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    const mimeMap = {
      '.mp3': 'audio/mpeg',
      '.m4a': 'audio/mp4',
      '.aac': 'audio/aac',
      '.wav': 'audio/wav',
      '.flac': 'audio/flac',
      '.ogg': 'audio/ogg',
      '.wma': 'audio/x-ms-wma',
      '.opus': 'audio/opus',
      '.mp4': 'video/mp4',
      '.m4v': 'video/mp4',
      '.mov': 'video/quicktime',
      '.webm': 'video/webm',
      '.avi': 'video/x-msvideo',
    };
    return mimeMap[ext] ?? 'audio/mpeg';
  }
}
