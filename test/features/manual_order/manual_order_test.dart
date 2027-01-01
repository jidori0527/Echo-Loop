import 'package:echo_loop/features/manual_order/collection_list_preferences.dart';
import 'package:echo_loop/features/manual_order/collection_order_key.dart';
import 'package:echo_loop/features/manual_order/manual_order.dart';
import 'package:echo_loop/models/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mergeManualOrder', () {
    test('未参与排序的条目留在原位', () {
      expect(
        mergeManualOrder(
          previous: ['a', 'hidden', 'b', 'c'],
          reordered: ['c', 'a', 'b'],
        ),
        ['c', 'hidden', 'a', 'b'],
      );
    });

    test('新条目保持在新顺序中的相对位置', () {
      expect(
        mergeManualOrder(previous: ['a', 'b'], reordered: ['new', 'b', 'a']),
        ['new', 'b', 'a'],
      );
    });

    test('没有历史顺序时直接采用新顺序', () {
      expect(mergeManualOrder(previous: [], reordered: ['b', 'a']), ['b', 'a']);
    });
  });

  group('CollectionOrderKey', () {
    Collection podcast(String id) => Collection(
      id: id,
      name: 'P',
      createdDate: DateTime(2026),
      source: CollectionSource.podcast,
      podcastInputUrl: 'https://example.com/feed.xml',
    );

    test('同一订阅在不同设备上的标识一致，自建合集只在本机有效', () {
      final key = CollectionOrderKey.of(podcast('device-a'));
      expect(key, CollectionOrderKey.of(podcast('device-b')));
      expect(CollectionOrderKey.isSynced(key), isTrue);

      final local = CollectionOrderKey.of(
        Collection(id: 'c1', name: 'L', createdDate: DateTime(2026)),
      );
      expect(local, 'local:c1');
      expect(CollectionOrderKey.isSynced(local), isFalse);
    });
  });

}
