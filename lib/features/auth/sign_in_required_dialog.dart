import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';

/// 德语版免登录：保留空实现供旧的登录按钮调用，不再跳转任何登录页。
void openSignInPage(BuildContext context) {}

/// 在受保护操作前检查登录状态，并复用统一的登录引导交互。
///
/// 已登录时返回 `true`，调用方可以继续原操作；未登录时显示提示，用户确认后
/// 进入登录页，并返回 `false`，避免登录完成后隐式重放原操作。
Future<bool> ensureSignedInForAction({
  required BuildContext context,
  required WidgetRef ref,
  required String title,
  required String message,
}) async {
  // 自建模式下全面免登录放行
  return true;
}

/// 收藏会同步到账号，未登录时不写入本机，只引导登录。
///
/// 只拦截新增收藏；取消收藏不经过此门槛（未登录时本机不会产生同步数据）。
Future<bool> ensureSignedInForFavorite({
  required BuildContext context,
  required WidgetRef ref,
}) {
  final l10n = AppLocalizations.of(context);
  return ensureSignedInForAction(
    context: context,
    ref: ref,
    title: l10n?.favoriteSignInRequiredTitle ?? 'Sign in to save favorites',
    message:
        l10n?.favoriteSignInRequiredMessage ??
        'Favorites sync to your account. Sign in to save them.',
  );
}
