/// 分析系统 Provider 注册。
///
/// 德语版移除了外部分析 SDK；事件仅写入本地日志，不产生任何联网请求。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_channel.dart';
import 'analytics_service.dart';
import 'channels/log_only_channel.dart';
import 'consent_manager.dart';
import '../services/app_logger.dart';

/// 分析服务 Provider，由根 ProviderScope 覆盖为已初始化的实例。
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  throw StateError(
    'analyticsServiceProvider must be overridden at app startup',
  );
});

/// 初始化本地日志分析服务。
Future<AnalyticsService> initAnalyticsService(
  SharedPreferences prefs, {
  AnalyticsChannel Function()? channelFactory,
}) async {
  final consent = ConsentManager(prefs);
  final channel = (channelFactory ?? LogOnlyChannel.new)();
  await channel.initialize();
  return AnalyticsService(channel: channel, consent: consent);
}

/// 初始化最终 analytics service；失败时降级到日志通道。
Future<AnalyticsService> initializeAnalyticsWithFallback(
  SharedPreferences prefs, {
  AnalyticsChannel Function()? channelFactory,
}) async {
  try {
    return await initAnalyticsService(prefs, channelFactory: channelFactory);
  } catch (error, stackTrace) {
    AppLogger.log('Analytics', '初始化失败，使用 LogOnly: $error');
    AppLogger.log('Analytics', stackTrace.toString());
    final fallback = LogOnlyChannel();
    await fallback.initialize();
    return AnalyticsService(channel: fallback, consent: ConsentManager(prefs));
  }
}
