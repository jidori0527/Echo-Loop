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
    _load();
    return GermanRegion.germany;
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
