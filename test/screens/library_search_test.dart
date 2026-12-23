// 资源库首页全局搜索测试：覆盖合集与音频的分区结果、空状态，以及退出搜索的路径。
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/collection.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/collection_provider.dart';
import 'package:echo_loop/screens/library_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_providers.dart';
import '../helpers/test_app.dart';

void main() {
  AudioItem audio(
    String id, {
    required String name,
    String? description,
    DateTime? addedDate,
  }) => AudioItem(
    id: id,
    name: name,
    description: description,
    audioPath: 'audios/$id.m4a',
    addedDate: addedDate ?? DateTime(2026, 1, 1),
  );

  Collection collection(String id, String name) =>
      createTestCollection(id: id, name: name);

  final audioItems = [
    audio('a1', name: 'Coffee Talk', description: 'Ordering at a cafe'),
    audio('a2', name: 'Airport', description: 'Check-in and coffee break'),
  ];

  const collectionDescription = 'Brewing tips for every coffee lover';
  final collections = [
    collection(
      'c1',
      'Coffee Corner',
    ).copyWith(description: collectionDescription),
    collection('c2', 'Music'),
  ];

  Future<void> pumpLibrary(
    WidgetTester tester, {
    List<AudioItem>? audioItemsOverride,
    List<Collection>? collectionsOverride,
  }) async {
    final targetAudios = audioItemsOverride ?? audioItems;
    final targetCollections = collectionsOverride ?? collections;
    await tester.pumpWidget(
      createTestScreen(
        const LibraryScreen(),
        overrides: dedupeOverrides([
          audioLibraryProvider.overrideWith(
            () => TestAudioLibrary(AudioLibraryState(audioItems: targetAudios)),
          ),
          collectionListProvider.overrideWith(
            () => TestCollectionList(
              CollectionState(
                rawCollections: targetCollections,
                audioIdsMap: collectionsOverride == null
                    ? {
                        'c1': ['a1'],
                        'c2': ['a2'],
                      }
                    : const {},
              ),
            ),
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enterSearch(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('library_search_button')));
    await tester.pumpAndSettle();
  }

  Future<void> typeQuery(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pumpAndSettle();
  }

  testWidgets('搜索后合集与音频分区展示命中结果', (tester) async {
    await pumpLibrary(tester);
    await enterSearch(tester);

    await typeQuery(tester, 'coffee');

    // 合集名命中、音频标题或描述命中，均展示；未命中的合集隐藏。
    expect(find.text('Collections'), findsOneWidget);
    // 搜索结果不再展示音频行内的所属合集标签，「Coffee Corner」只出现在合集卡片上。
    expect(find.text('Coffee Corner'), findsOneWidget);
    // 「Music」未命中，合集卡片隐藏。
    expect(find.text('Music'), findsNothing);
    expect(find.text('Audio'), findsOneWidget);
    expect(find.text('Coffee Talk'), findsOneWidget);
    expect(find.text('Airport'), findsOneWidget);
  });

  testWidgets('搜索结果中合集展示命中的描述，资源库首页不展示描述', (tester) async {
    await pumpLibrary(tester);
    expect(find.text(collectionDescription), findsNothing);

    await enterSearch(tester);
    await typeQuery(tester, 'lover');

    // 命中的是合集描述，名称未命中，描述行需要让用户看出匹配位置。
    expect(find.text(collectionDescription), findsOneWidget);
  });

  testWidgets('只命中合集时不展示音频分区', (tester) async {
    await pumpLibrary(tester);
    await enterSearch(tester);

    await typeQuery(tester, 'music');

    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Audio'), findsNothing);
    expect(find.text('Coffee Talk'), findsNothing);
  });

  testWidgets('无任何命中时显示空状态', (tester) async {
    await pumpLibrary(tester);
    await enterSearch(tester);

    await typeQuery(tester, 'zzz');

    expect(find.text('No matching collections or audio'), findsOneWidget);
    expect(find.text('Coffee Corner'), findsNothing);
  });

  testWidgets('取消搜索恢复合集列表', (tester) async {
    await pumpLibrary(tester);
    await enterSearch(tester);
    await typeQuery(tester, 'zzz');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Coffee Corner'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
  });

  testWidgets('系统返回键优先退出搜索而不是离开资源库', (tester) async {
    await pumpLibrary(tester);
    await enterSearch(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Music'), findsOneWidget);
  });

  testWidgets('德语转写查询命中变音标题并按精确优先排列', (tester) async {
    final germanAudios = [
      // 精确写法更旧、变音写法更新：默认按添加时间倒序会把变音项排在前面，
      // 搜索时必须保持精确命中优先。
      audio(
        'g1',
        name: 'Übung für den Alltag',
        addedDate: DateTime(2026, 2, 1),
      ),
      audio('g2', name: 'Uebung am Morgen', addedDate: DateTime(2026, 1, 1)),
      audio('g3', name: 'Straße nach Hause', addedDate: DateTime(2026, 2, 1)),
      audio('g4', name: 'Strasse im Regen', addedDate: DateTime(2026, 1, 1)),
      audio('g5', name: '德语 Ärger 例句', addedDate: DateTime(2026, 1, 1)),
    ];
    await pumpLibrary(
      tester,
      audioItemsOverride: germanAudios,
      collectionsOverride: const [],
    );
    await enterSearch(tester);

    await typeQuery(tester, 'uebung');
    expect(find.text('Übung für den Alltag'), findsOneWidget);
    expect(find.text('Uebung am Morgen'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Uebung am Morgen')).dy,
      lessThan(tester.getTopLeft(find.text('Übung für den Alltag')).dy),
    );

    await typeQuery(tester, 'strasse');
    expect(find.text('Straße nach Hause'), findsOneWidget);
    expect(find.text('Strasse im Regen'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Strasse im Regen')).dy,
      lessThan(tester.getTopLeft(find.text('Straße nach Hause')).dy),
    );

    await typeQuery(tester, 'aerger');
    expect(find.text('德语 Ärger 例句'), findsOneWidget);
    expect(find.text('Uebung am Morgen'), findsNothing);

    await typeQuery(tester, '德语');
    expect(find.text('德语 Ärger 例句'), findsOneWidget);
    expect(find.text('Strasse im Regen'), findsNothing);
  });
}
