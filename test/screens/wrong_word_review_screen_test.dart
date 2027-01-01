import 'package:echo_loop/models/german_region.dart';
import 'package:echo_loop/providers/german_region_provider.dart';
import 'package:echo_loop/screens/wrong_word_review_screen.dart';
import 'package:echo_loop/services/wrong_words_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

class _SwissRegionController extends GermanRegionController {
  @override
  GermanRegion build() => GermanRegion.switzerland;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    WrongWordStore.instance.resetForTest();
    await WrongWordStore.instance.ensureLoaded();
  });

  testWidgets('到期错词按原句挖空复习，答对后推进复习计划', (tester) async {
    final now = DateTime(2026, 12, 31, 12);
    await WrongWordStore.instance.recordErrors(
      const ['Tasche'],
      wrongTexts: const {'Tasche': 'Tasche'},
      sourceSentence: 'Die Tasche ist neu.',
    );

    await tester.pumpWidget(createTestApp(WrongWordReviewScreen(now: now)));
    await tester.pumpAndSettle();

    expect(find.text('Die ____ ist neu.'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Tasche');
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    expect(find.text('Correct'), findsOneWidget);
    final entry = WrongWordStore.instance.entries.value.single;
    expect(entry.reviewCount, 1);
    expect(entry.streak, 1);
    expect(
      entry.nextReviewAtMs,
      now.add(const Duration(days: 1)).millisecondsSinceEpoch,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Review complete'), findsOneWidget);
  });

  testWidgets('错词复习严格区分大小写，并保留德语键盘设置', (tester) async {
    final now = DateTime(2026, 12, 31, 12);
    await WrongWordStore.instance.recordErrors(
      const ['Tasche'],
      wrongTexts: const {'Tasche': 'Tasche'},
      sourceSentence: 'Die Tasche ist neu.',
    );

    await tester.pumpWidget(createTestApp(WrongWordReviewScreen(now: now)));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.text);
    expect(field.enableSuggestions, isFalse);
    expect(field.autocorrect, isFalse);

    await tester.enterText(find.byType(TextField), 'tasche');
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Incorrect'), findsOneWidget);
  });

  testWidgets('瑞士地区错词复习允许 ss 替代 ß', (tester) async {
    final now = DateTime(2026, 12, 31, 12);
    await WrongWordStore.instance.recordErrors(
      const ['Straße'],
      wrongTexts: const {'Straße': 'Strasse'},
      sourceSentence: 'Die Straße ist lang.',
    );

    await tester.pumpWidget(
      createTestApp(
        WrongWordReviewScreen(now: now),
        overrides: [
          germanRegionProvider.overrideWith(_SwissRegionController.new),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Strasse');
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);
  });

  testWidgets('答错显示正确答案且连对清零、间隔回到 1 天', (tester) async {
    final now = DateTime(2026, 12, 31, 12);
    await WrongWordStore.instance.recordErrors(
      const ['Tasche'],
      wrongTexts: const {'Tasche': 'Tasche'},
      sourceSentence: 'Die Tasche ist neu.',
    );

    await tester.pumpWidget(
      createTestApp(
        WrongWordReviewScreen(store: WrongWordStore.instance, now: now),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Tache');
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Incorrect'), findsOneWidget);
    expect(find.textContaining('Tasche'), findsWidgets);
    final entry = WrongWordStore.instance.entries.value.single;
    expect(entry.streak, 0);
    expect(entry.reviewCount, 1);
    expect(
      entry.nextReviewAtMs,
      now.add(const Duration(days: 1)).millisecondsSinceEpoch,
    );
  });
}
