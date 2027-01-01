import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_logger.dart';

const _channel = MethodChannel('top.echo-loop/input_source');

/// 正在要求德语输入的输入区数量。
///
/// 切换输入区时，新输入区获得焦点的通知可能早于旧输入区失去焦点，按数量判断才不会误恢复。
int _germanRequestCount = 0;

/// 要求使用德语键盘布局（支持 ä/ö/ü/ß），并记住原来的输入法；
/// 须与 [releaseGermanInputSource] 成对调用。
///
/// 仅 macOS 有实现：移动端由键盘类型与 locale 提示决定输入语言。
Future<void> requestGermanInputSource() async {
  _germanRequestCount++;
  if (_germanRequestCount == 1) await _invoke('activateGerman');
}

/// 不再要求德语；没有其他输入区需要时恢复原来的输入法，期间用户自行切换过则不改动。
Future<void> releaseGermanInputSource() async {
  _germanRequestCount--;
  if (_germanRequestCount == 0) await _invoke('restore');
}

Future<void> _invoke(String method) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) return;
  try {
    final isSwitched = await _channel.invokeMethod<bool>(method);
    AppLogger.log('InputSource', 'event=$method switched=$isSwitched');
  } on PlatformException catch (error) {
    // 切换失败只影响便利性，用户仍可手动切换。
    AppLogger.log('InputSource', 'event=$method failed error=$error');
  } on MissingPluginException catch (error) {
    AppLogger.log('InputSource', 'event=$method failed error=$error');
  }
}
