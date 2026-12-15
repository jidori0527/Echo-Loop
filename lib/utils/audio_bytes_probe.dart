/// 音频缓存合法性探测。
///
/// 背景：网关曾经对未知路径兜底返回 200 JSON，客户端把这段 JSON 当成
/// `.m4a`/`.mp3` 写进缓存，之后每次都命中「非空但不可解码」的文件，
/// 表现为反复「播放失败 / 请稍后重试」。这里按容器魔数判断真实音频，
/// 同时用于下载后校验与旧缓存自愈（不合格就删掉重新拉取）。
library;

import 'dart:io';

/// 常见音频容器头：ID3 / MP3 帧 / Ogg / MP4(f4a·m4a) / RIFF(wav) / FLAC。
bool looksLikeAudioBytes(List<int> bytes) {
  if (bytes.length < 12) return false;
  if (bytes[0] == 0x49 && bytes[1] == 0x44 && bytes[2] == 0x33) return true; // ID3
  if (bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0) return true; // MPEG 帧
  if (bytes[0] == 0x4F &&
      bytes[1] == 0x67 &&
      bytes[2] == 0x67 &&
      bytes[3] == 0x53) {
    return true; // OggS
  }
  if (bytes[4] == 0x66 &&
      bytes[5] == 0x74 &&
      bytes[6] == 0x79 &&
      bytes[7] == 0x70) {
    return true; // ftyp
  }
  if (bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46) {
    return true; // RIFF
  }
  if (bytes[0] == 0x66 &&
      bytes[1] == 0x4C &&
      bytes[2] == 0x61 &&
      bytes[3] == 0x43) {
    return true; // fLaC
  }
  return false;
}

/// 文件存在且内容确实是音频；失败或损坏返回 false（调用方负责删除）。
Future<bool> isValidAudioFile(File file) async {
  try {
    if (!await file.exists() || await file.length() < 12) return false;
    return looksLikeAudioBytes(await file.readAsBytes());
  } on FileSystemException {
    return false;
  }
}
