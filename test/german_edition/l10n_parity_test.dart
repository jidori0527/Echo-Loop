/// 三语言包一致性回归：en / zh / th 的 key 集合与占位符必须一致，
/// 否则 `flutter gen-l10n` 会给模板方法加参数、全站编译错，或让泰语用户看到英文回退。
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String locale) {
  final raw = File('lib/l10n/app_$locale.arb').readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> _placeholders(Object? value) {
  if (value is! String) return const {};
  return RegExp(r'\{(\w+)\}').allMatches(value).map((m) => m.group(1)!).toSet();
}

void main() {
  final en = _load('en');
  final locales = <String, Map<String, dynamic>>{
    'zh': _load('zh'),
    'th': _load('th'),
  };

  test('en 的每个 key 都出现在所有语言包，且没有多余 key', () {
    final enKeys = _keys(en);
    for (final entry in locales.entries) {
      expect(
        _keys(entry.value).difference(enKeys),
        isEmpty,
        reason: '${entry.key} 存在 en 中不存在的死键',
      );
      expect(
        enKeys.difference(_keys(entry.value)),
        isEmpty,
        reason: '${entry.key} 缺少以下 key',
      );
    }
  });

  test('各语言包的占位符与 en 完全一致', () {
    for (final entry in locales.entries) {
      final bad = <String>[];
      for (final key in _keys(en)) {
        final other = entry.value[key];
        if (other == null) continue;
        if ((_placeholders(en[key]).toList()..sort()).join(',') !=
            (_placeholders(other).toList()..sort()).join(',')) {
          bad.add(key);
        }
      }
      expect(bad, isEmpty, reason: '${entry.key} 占位符不一致: $bad');
    }
  });
}
