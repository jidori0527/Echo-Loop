import 'package:echo_loop/screens/pronunciation_drill_screen.dart';
import 'package:echo_loop/utils/german_pronunciation_drills.dart';
import 'package:echo_loop/widgets/tts/speak_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('全部答对后显示得分', (tester) async {
    await tester.pumpWidget(createTestApp(const PronunciationDrillScreen()));
    await tester.pumpAndSettle();

    for (var i = 0; i < pronunciationDrillItems.length; i++) {
      final speak = tester.widget<SpeakButton>(find.byType(SpeakButton));
      await tester.tap(find.text(speak.text).last);
      await tester.pump();
      await tester.tap(
        find.text(
          i == pronunciationDrillItems.length - 1 ? 'Show result' : 'Next',
        ),
      );
      await tester.pumpAndSettle();
    }

    expect(find.text('14/14 correct'), findsOneWidget);
    expect(find.text('Practice again'), findsOneWidget);
  });

  testWidgets('未作答时下一题按钮不可点', (tester) async {
    await tester.pumpWidget(createTestApp(const PronunciationDrillScreen()));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.text('Choose the word you hear first'), findsOneWidget);
  });
}
