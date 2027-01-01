/// 本地功能权益状态。
///
/// 德语版不接入上游账号与订阅，所有功能均本地开放。保留此状态仅为兼容
/// 德语版关闭实时 ASR 链路后的既有分支判断。
library;

/// 功能权益状态。
enum EntitlementStatus {
  /// 尚未确认。
  unknown,

  /// 免费（德语版默认状态）。
  free,

  /// 付费（德语版不会出现）。
  premium,
}

/// 权益快照。
class EntitlementState {
  const EntitlementState({
    required this.status,
    this.isStale = false,
  });

  /// 冷启动未知态。
  const EntitlementState.unknown()
    : status = EntitlementStatus.unknown,
      isStale = false;

  /// 已确认免费态。
  const EntitlementState.free()
    : status = EntitlementStatus.free,
      isStale = false;

  final EntitlementStatus status;
  final bool isStale;

  bool get isActive => status == EntitlementStatus.premium;
}
