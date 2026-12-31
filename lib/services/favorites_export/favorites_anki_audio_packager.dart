/// Anki 导出「附带原声音频」打包器
///
/// 读取 [FavoritesExportDocument] 里带 [FavoriteAudioClip] 的卡片，用 ffmpeg
/// 把素材原声按时间区间裁成 AAC/m4a 片段，和 TSV 一起打成 ZIP：
/// `notes.txt` + `media/el_xxx.m4a` + `README.txt`。
///
/// 单个片段裁剪失败时跳过该片段（对应卡片不写 `[sound:...]`），不阻断整次导出。
library;

import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:path/path.dart' as p;
import 'package:universal_io/io.dart';

import '../../features/audio_import/audio_transcode_service.dart';
import '../../models/favorites_export/favorites_export_data.dart';
import '../../utils/app_data_dir.dart';
import 'favorites_anki_tsv_builder.dart';
import 'favorites_pdf_builder.dart' show FavoritesExportLabels;

/// 裁剪单个音频片段；由测试注入替身，默认真实走 FFmpeg。
typedef AnkiClipRenderer =
    Future<void> Function({
      required String sourcePath,
      required int startMs,
      required int endMs,
      required String outputPath,
    });

/// 把 audio_items.audioPath（相对路径）解析成磁盘绝对路径。
typedef AnkiSourcePathResolver = Future<String> Function(String relativePath);

/// 导出进度回调：completed 为已处理片段数，total 为总片段数。
typedef AnkiExportProgress = void Function(int completed, int total);

/// 用户取消导出时抛出；已裁好的临时片段随后由 finally 清理。
class AnkiExportCancelled implements Exception {
  const AnkiExportCancelled();
}

/// ZIP 内附带音频的说明文件（中英双语）
const String ankiAudioReadme =
    'Echo Loop Anki export (with source audio)\n'
    'Echo Loop Anki 导出（含原声音频）\n\n'
    '1. Unzip this archive. 解压本文件。\n'
    '2. Copy every file in media/ into Anki\'s collection.media folder.\n'
    '   把 media/ 内所有文件复制到 Anki 的 collection.media 目录。\n'
    '3. In Anki choose File > Import, pick notes.txt (tab separated, HTML on).\n'
    '   在 Anki 选择「文件 > 导入」，选 notes.txt（制表符分隔、开启 HTML）。\n';

class FavoritesAnkiAudioPackager {
  final AnkiClipRenderer _renderClip;
  final AnkiSourcePathResolver _resolveSourcePath;

  FavoritesAnkiAudioPackager({
    AnkiClipRenderer? renderClip,
    AnkiSourcePathResolver? resolveSourcePath,
  }) : _renderClip = renderClip ?? _ffmpegRenderClip,
       _resolveSourcePath = resolveSourcePath ?? _defaultResolveSourcePath;

  /// 生成 ZIP 字节；没有可裁剪片段时仍返回合法 ZIP（notes.txt 无 `[sound:]`）。
  Future<Uint8List> buildZip(
    FavoritesExportDocument document, {
    FavoritesExportLabels? labels,
    AnkiExportProgress? onProgress,
    bool Function()? isCancelled,
  }) async {
    final clips = _collectClips(document);
    final clipList = clips.values.toList(growable: false);
    final total = clipList.length;
    final generated = <String, Uint8List>{};
    onProgress?.call(0, total);
    final tempDir = await Directory.systemTemp.createTemp('anki_audio_');
    try {
      for (var i = 0; i < clipList.length; i++) {
        if (isCancelled?.call() ?? false) throw const AnkiExportCancelled();
        final clip = clipList[i];
        final outputPath = p.join(tempDir.path, clip.fileName);
        try {
          final sourcePath = await _resolveSourcePath(clip.sourcePath);
          await _renderClip(
            sourcePath: sourcePath,
            startMs: clip.startMs,
            endMs: clip.endMs,
            outputPath: outputPath,
          );
          final file = File(outputPath);
          if (!await file.exists()) continue;
          final bytes = await file.readAsBytes();
          if (bytes.isEmpty) continue;
          generated[clip.fileName] = bytes;
        } catch (_) {
          // 单个片段失败不影响其它卡片；TSV 构建时按实际成功集合过滤。
        }
        onProgress?.call(i + 1, total);
      }
      if (isCancelled?.call() ?? false) throw const AnkiExportCancelled();

      final tsv = buildFavoritesAnkiTsvBytes(
        document,
        hasAudio: generated.containsKey,
        labels: labels,
      );
      final archive = Archive()
        ..addFile(ArchiveFile('notes.txt', tsv.length, tsv))
        ..addFile(
          ArchiveFile.string('README.txt', ankiAudioReadme),
        );
      for (final entry in generated.entries) {
        archive.addFile(
          ArchiveFile(
            'media/${entry.key}',
            entry.value.length,
            entry.value,
          ),
        );
      }
      final encoded = ZipEncoder().encode(archive);
      return Uint8List.fromList(encoded);
    } finally {
      await tempDir.delete(recursive: true);
    }
  }

  Map<String, FavoriteAudioClip> _collectClips(FavoritesExportDocument doc) {
    final clips = <String, FavoriteAudioClip>{};
    for (final group in doc.sentenceGroups) {
      for (final sentence in group.sentences) {
        final clip = sentence.audio;
        if (clip != null) clips[clip.fileName] = clip;
      }
    }
    for (final entry in doc.vocabulary) {
      final clip = entry.audio;
      if (clip != null) clips[clip.fileName] = clip;
    }
    return clips;
  }

  static Future<String> _defaultResolveSourcePath(String relativePath) async {
    final dataDir = await getAppDataDirectory();
    return p.join(dataDir.path, relativePath);
  }

  static Future<void> _ffmpegRenderClip({
    required String sourcePath,
    required int startMs,
    required int endMs,
    required String outputPath,
  }) async {
    final durationMs = endMs - startMs;
    final audioMap = await preferredAudioMapForPath(sourcePath);
    final args = <String>[
      '-nostdin',
      '-y',
      '-loglevel',
      'error',
      '-ss',
      (startMs / 1000).toStringAsFixed(3),
      '-i',
      sourcePath,
      '-t',
      (durationMs / 1000).toStringAsFixed(3),
      '-vn',
      '-map',
      audioMap,
      '-c:a',
      'aac',
      '-ac',
      '2',
      '-b:a',
      '96k',
      '-movflags',
      '+faststart',
      outputPath,
    ];
    final session = await FFmpegKit.executeWithArguments(args);
    if (!ReturnCode.isSuccess(await session.getReturnCode())) {
      throw Exception('ffmpeg clip failed');
    }
  }
}
