import 'package:echo_loop/models/media_tag.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const json = {
    'id': 'science',
    'translations': {
      'en': {'name': 'Science'},
      'zh-CN': {'name': '科学探索'},
    },
  };

  test('标签按界面语言显示名称，本地存储往返一致', () {
    final stored = MediaTag.encodeForStorage([MediaTag.fromJson(json)]);
    final tag = MediaTag.decodeFromStorage(stored).single;
    expect(tag.id, 'science');
    expect(tag.nameFor('zh'), '科学探索');
    expect(tag.nameFor('en'), 'Science');
    expect(tag.nameFor('ja'), 'Science');
  });

  test('没有标签时不写入，缺失或损坏的本地内容按没有标签处理', () {
    expect(MediaTag.encodeForStorage(const []), isNull);
    expect(MediaTag.listFromJson(null), isEmpty);
    expect(MediaTag.decodeFromStorage('{broken'), isEmpty);
  });

  test('服务端返回的标签缺少名称时报错', () {
    expect(
      () => MediaTag.listFromJson([
        {'id': 'science', 'translations': <String, Object?>{}},
      ]),
      throwsFormatException,
    );
  });

}
