/// 德语版的功能权益入口。
///
/// 上游订阅控制器与支付链路已移除；这里提供恒定的本地免费态，且不发起
/// 任何权益查询请求。AI 额度分歧回调保留为空操作以兼容现有数据层调用。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'entitlement_state.dart';

/// 当前功能权益：恒为本地免费态。
final entitlementProvider = Provider<EntitlementState>(
  (ref) => const EntitlementState.free(),
);

/// 后端额度拒绝后的权益对账回调；德语版无订阅可对账。
final entitlementQuotaDivergenceHandlerProvider =
    Provider<void Function(String context)>((ref) => (_) {});
