import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/screens/audio_detail_screen.dart';
import 'package:echo_loop/widgets/german_cefr_badge.dart';

void main() {
  final baseItem = AudioItem(
    id: 'audio-1',
    name: 'Im Café',
    addedDate: DateTime(2026, 1, 1),
    totalDuration: 129,
    sentenceCount: 10,
    wordCount: 198,
  );

  Future<void> pumpDetail(WidgetTester tester, AudioItem item) {
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AudioDetailScreen(audioItem: item),
      ),
    );
  }

  testWidgets('显示音频名称与元信息', (tester) async {
    await pumpDetail(tester, baseItem);
    await tester.pumpAndSettle();

    expect(find.text('Im Café'), findsOneWidget);
    expect(find.textContaining('10 sentences'), findsOneWidget);
  });

  testWidgets('完整展示长描述，不做截断', (tester) async {
    final longDescription = List.filled(
      20,
      'Zoologists confirmed the puma from tracks and fur.',
    ).join(' ');
    await pumpDetail(tester, baseItem.copyWith(description: longDescription));
    await tester.pumpAndSettle();

    final text = tester.widget<Text>(
      find.byKey(const Key('audio_detail_description')),
    );
    expect(text.data, longDescription);
    expect(text.maxLines, isNull);
  });

  testWidgets('描述为空白时显示暂无简介占位', (tester) async {
    await pumpDetail(tester, baseItem.copyWith(description: '   '));
    await tester.pumpAndSettle();

    expect(find.text('No description yet'), findsOneWidget);
  });

  testWidgets('有德语 CEFR 难度时显示难度徽章', (tester) async {
    await pumpDetail(tester, baseItem.copyWith(difficulty: 'B1'));
    await tester.pumpAndSettle();

    expect(find.byType(GermanCefrBadge), findsOneWidget);
    expect(find.text('B1'), findsOneWidget);
  });

  testWidgets('没有难度或难度值无效时不显示难度徽章', (tester) async {
    await pumpDetail(tester, baseItem);
    await tester.pumpAndSettle();

    expect(find.byType(GermanCefrBadge), findsNothing);

    await pumpDetail(tester, baseItem.copyWith(difficulty: 'legacy'));
    await tester.pumpAndSettle();

    expect(find.byType(GermanCefrBadge), findsNothing);
  });
}
