import 'package:echo_loop/screens/wrong_words_screen.dart';
import 'package:echo_loop/services/wrong_words_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    WrongWordStore.instance.resetForTest();
    await WrongWordStore.instance.ensureLoaded();
  });

  testWidgets('空错词本显示提示', (tester) async {
    await tester.pumpWidget(createTestApp(const WrongWordsScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('No wrong words yet'), findsOneWidget);
  });

  testWidgets('列出错词与次数，可删除单词', (tester) async {
    await WrongWordStore.instance.recordErrors(const ['Brot', 'München']);
    await WrongWordStore.instance.recordErrors(const ['München']);
    await tester.pumpWidget(createTestApp(const WrongWordsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('München'), findsOneWidget);
    expect(find.text('Brot'), findsOneWidget);
    expect(find.textContaining('×2'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.widgetWithText(ListTile, 'Brot'), matching: find.byIcon(Icons.close)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Brot'), findsNothing);
    expect(find.text('München'), findsOneWidget);
  });
}
