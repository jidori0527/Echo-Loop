import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/widgets/practice/dictation_practice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('zh')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('输入错误后显示得分、错词与变音提示', (tester) async {
    var played = 0;
    await tester.pumpWidget(
      _wrap(
        DictationPracticeSheet(
          expectedText: 'Ich wohne in München.',
          onPlay: () async => played++,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Ich wohne in Muenchen');
    await tester.ensureVisible(find.text('检查'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('检查'));
    await tester.pumpAndSettle();

    expect(find.textContaining('正确 3/4'), findsOneWidget);
    expect(find.textContaining('正确率 75%'), findsOneWidget);
    expect(find.textContaining('München'), findsWidgets);
    expect(find.textContaining('变音符号：München'), findsOneWidget);

    await tester.tap(find.text('播放原句').first);
    await tester.pump();
    expect(played, 1);
  });

  testWidgets('全对时提示全对', (tester) async {
    await tester.pumpWidget(
      _wrap(
        DictationPracticeSheet(
          expectedText: 'Guten Morgen.',
          onPlay: () async {},
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Guten Morgen.');
    await tester.ensureVisible(find.text('检查'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('检查'));
    await tester.pumpAndSettle();
    expect(find.text('全对！'), findsOneWidget);
    expect(find.textContaining('正确 2/2'), findsOneWidget);
  });

  testWidgets('泰语界面使用 l10n 不回落中文', (tester) async {
    await tester.pumpWidget(
      _wrap(
        DictationPracticeSheet(
          expectedText: 'Guten Morgen.',
          onPlay: () async {},
        ),
        locale: const Locale('th'),
      ),
    );
    expect(find.text('ฝึกเขียนตามคำบอก'), findsOneWidget);
    expect(find.text('ตรวจสอบ'), findsOneWidget);
    expect(find.text('检查'), findsNothing);
  });

  testWidgets('修改答案或切换判定模式后清除旧成绩', (tester) async {
    await tester.pumpWidget(
      _wrap(
        DictationPracticeSheet(
          expectedText: 'Guten Morgen.',
          onPlay: () async {},
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Guten Morgen.');
    await tester.ensureVisible(find.text('检查'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('检查'));
    await tester.pumpAndSettle();
    expect(find.text('全对！'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nichten');
    await tester.pumpAndSettle();
    expect(find.text('全对！'), findsNothing);
    expect(find.text('检查'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Guten Morgen.');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('检查'));
    await tester.tap(find.text('检查'));
    await tester.pumpAndSettle();
    expect(find.text('全对！'), findsOneWidget);

    await tester.ensureVisible(find.byType(ChoiceChip).first);
    await tester.tap(find.byType(ChoiceChip).first);
    await tester.pumpAndSettle();
    expect(find.text('全对！'), findsNothing);
    expect(find.text('检查'), findsOneWidget);
  });
}
