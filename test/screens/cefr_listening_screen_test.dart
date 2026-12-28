import 'package:echo_loop/screens/cefr_listening_screen.dart';
import 'package:echo_loop/utils/cefr_listening_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('全部答对 12 题后显示 C2 估算', (tester) async {
    await tester.pumpWidget(createTestApp(const CefrListeningScreen()));
    await tester.pumpAndSettle();

    for (var i = 0; i < cefrListeningQuestions.length; i++) {
      final q = cefrListeningQuestions[i];
      await tester.tap(find.text(q.options[q.correctIndex]).last);
      await tester.pump();
      await tester.tap(
        find.text(i == cefrListeningQuestions.length - 1 ? 'Show result' : 'Next'),
      );
      await tester.pumpAndSettle();
    }

    expect(find.text('12/12 correct'), findsOneWidget);
    expect(find.text('Estimated level: C2'), findsOneWidget);
    expect(find.text('Retake'), findsOneWidget);
  });

  testWidgets('未选择答案时提示并停在本页', (tester) async {
    await tester.pumpWidget(createTestApp(const CefrListeningScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Please choose an answer first'), findsOneWidget);
    expect(find.text('Question 1/12'), findsOneWidget);
  });
}
