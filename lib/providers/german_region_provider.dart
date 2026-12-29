import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/german_region.dart';

final germanRegionProvider =
    NotifierProvider<GermanRegionController, GermanRegion>(
      GermanRegionController.new,
    );

class GermanRegionController extends Notifier<GermanRegion> {
  static const storageKey = 'german_region_v1';

  @override
  GermanRegion build() {
    _loadFuture = _load();
    return GermanRegion.germany;
  }

  Future<void>? _loadFuture;

  /// 等待已保存的地区设置读取完成，再返回当前值。
  ///
  /// build() 不能 await SharedPreferences；冷启动首次读取会在异步加载完成前
  /// 返回默认德国。素材转录、跟读、复述启动前先 await 这里，避免冷启动
  /// 第一句德语用错地区。
  Future<GermanRegion> ensureLoaded() async {
    await (_loadFuture ??= _load());
    return state;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(storageKey);
      final region = GermanRegion.values
          .where((r) => r.code == code)
          .firstOrNull;
      if (region != null) state = region;
    } catch (_) {}
  }

  Future<void> select(GermanRegion region) async {
    state = region;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, region.code);
    } catch (_) {}
  }
}
