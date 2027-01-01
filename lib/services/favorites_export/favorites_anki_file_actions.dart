/// Anki TSV 导出文件的落盘与分享
///
/// 与 PDF 导出共用同一套临时目录前缀（`pdf_export_`，已登记清理服务白名单）
/// 与文件名校验，只是扩展名换成 Anki 文本导入认的 `.txt`。
library;

import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_io/io.dart';

import '../audio_export_service.dart';
import '../pdf_export/common/pdf_file_actions.dart' show pdfTempDirPrefix;

/// 生成导出文件名：净化后的标题 + `.txt`
String ankiTsvFileNameFor(String title) =>
    '${AudioExportService().sanitizeFileName(title)}.txt';

/// 把 TSV 字节写入临时目录，返回文件完整路径（分享用）
///
/// 与 [writePdfTempFile] 相同的清理策略：分享返回后不立即删除，
/// 由 temp_cleanup_service 按目录前缀统一回收。
Future<String> writeAnkiTsvTempFile(Uint8List bytes, String title) async {
  final systemTemp = await getTemporaryDirectory();
  final dir = Directory(
    p.join(
      systemTemp.path,
      '$pdfTempDirPrefix${DateTime.now().millisecondsSinceEpoch}',
    ),
  );
  await dir.create(recursive: true);
  final path = p.join(dir.path, ankiTsvFileNameFor(title));
  await File(path).writeAsBytes(bytes);
  return path;
}

/// 另存为 `.txt`：移动端由系统存储面板写入 bytes，桌面端随后自行写文件
///
/// 返回 true 表示已写入，false 表示用户取消。
Future<bool> saveAnkiTsvBytes({
  required Uint8List bytes,
  required String title,
  required String dialogTitle,
}) async {
  final isMobile = Platform.isIOS || Platform.isAndroid;
  final home = Platform.environment['HOME'];
  final savePath = await FilePicker.platform.saveFile(
    dialogTitle: dialogTitle,
    fileName: ankiTsvFileNameFor(title),
    bytes: bytes,
    initialDirectory: !isMobile && home != null ? '$home/Downloads' : null,
    type: FileType.custom,
    allowedExtensions: const ['txt'],
  );
  if (savePath == null) return false;
  if (!isMobile) {
    await File(savePath).writeAsBytes(bytes);
  }
  return true;
}

/// 系统分享面板分享 `.txt` 文件（iPad / macOS 需要锚点）
Future<void> shareAnkiTsvBytes({
  required Uint8List bytes,
  required String title,
  required Rect sharePositionOrigin,
}) async {
  final path = await writeAnkiTsvTempFile(bytes, title);
  await Share.shareXFiles(
    [XFile(path, mimeType: 'text/plain')],
    subject: title,
    sharePositionOrigin: sharePositionOrigin,
  );
}

/// 生成附带原声音频的 Anki ZIP 文件名：净化后的标题 + `.zip`
String ankiZipFileNameFor(String title) =>
    '${AudioExportService().sanitizeFileName(title)}.zip';

/// 把 ZIP 字节写入临时目录，返回文件完整路径（分享用）
Future<String> writeAnkiZipTempFile(Uint8List bytes, String title) async {
  final systemTemp = await getTemporaryDirectory();
  final dir = Directory(
    p.join(
      systemTemp.path,
      '$pdfTempDirPrefix${DateTime.now().millisecondsSinceEpoch}',
    ),
  );
  await dir.create(recursive: true);
  final path = p.join(dir.path, ankiZipFileNameFor(title));
  await File(path).writeAsBytes(bytes);
  return path;
}

/// 另存为 `.zip`：移动端由系统存储面板写入 bytes，桌面端随后自行写文件
Future<bool> saveAnkiZipBytes({
  required Uint8List bytes,
  required String title,
  required String dialogTitle,
}) async {
  final isMobile = Platform.isIOS || Platform.isAndroid;
  final home = Platform.environment['HOME'];
  final savePath = await FilePicker.platform.saveFile(
    dialogTitle: dialogTitle,
    fileName: ankiZipFileNameFor(title),
    bytes: bytes,
    initialDirectory: !isMobile && home != null ? '$home/Downloads' : null,
    type: FileType.custom,
    allowedExtensions: const ['zip'],
  );
  if (savePath == null) return false;
  if (!isMobile) {
    await File(savePath).writeAsBytes(bytes);
  }
  return true;
}

/// 系统分享面板分享 `.zip` 文件（iPad / macOS 需要锚点）
Future<void> shareAnkiZipBytes({
  required Uint8List bytes,
  required String title,
  required Rect sharePositionOrigin,
}) async {
  final path = await writeAnkiZipTempFile(bytes, title);
  await Share.shareXFiles(
    [XFile(path, mimeType: 'application/zip')],
    subject: title,
    sharePositionOrigin: sharePositionOrigin,
  );
}
