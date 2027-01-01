/// 德语版免登录会话。
///
/// 上游账号体系已移除；应用始终以本地固定会话运行，不初始化 Supabase、
/// 不发起登录或令牌刷新请求。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase_token_coordinator.dart';

/// 德语版本地会话快照；不依赖任何云端认证 SDK。
class SelfHostedSession {
  const SelfHostedSession({required this.accessToken});

  final String accessToken;
}

/// 德语版固定会话。
final selfHostedDefaultSession = SelfHostedSession(
  accessToken: 'self-hosted-token',
);

/// 当前会话：恒为本地固定会话。
final supabaseSessionProvider = StreamProvider<SelfHostedSession?>((ref) {
  return Stream<SelfHostedSession?>.value(selfHostedDefaultSession);
});

/// Supabase SDK 在本版本不会初始化。
final supabaseSdkReadyProvider = Provider<bool>((ref) => false);

/// 自建网关使用固定会话，不需要令牌刷新协调器。
final supabaseTokenCoordinatorProvider = Provider<SupabaseTokenCoordinator?>(
  (ref) => null,
);

/// 免登录模式：始终视为已登录。
final isAuthenticatedProvider = Provider<bool>((ref) => true);
