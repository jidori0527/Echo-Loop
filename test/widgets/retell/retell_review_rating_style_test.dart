import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/models/retell_review_evaluation.dart';
import 'package:echo_loop/theme/app_theme.dart';
import 'package:echo_loop/widgets/retell/retell_review_rating_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<(BuildContext, AppLocalizations)> _context(WidgetTester tester) async {
    late BuildContext ctx;
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('en'), Locale('zh'), Locale('th')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) {
            ctx = context;
            l10n = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return (ctx, l10n);
  }

  testWidgets('九类纠错都有非空标签', (tester) async {
    final (ctx, l10n) = await _context(tester);
    for (final type in RetellReviewCorrectionType.values) {
      final visual = retellCorrectionTypeVisual(ctx, l10n, type);
      expect(visual.label, isNotEmpty, reason: '类别 $type 缺少标签');
    }
  });

  testWidgets('德语四类按「说错了」处理，软色三类不划线', (tester) async {
    final (ctx, l10n) = await _context(tester);
    const hard = {
      RetellReviewCorrectionType.grammar,
      RetellReviewCorrectionType.wordChoice,
      RetellReviewCorrectionType.gender,
      RetellReviewCorrectionType.nounCase,
      RetellReviewCorrectionType.wordOrder,
      RetellReviewCorrectionType.preposition,
    };
    for (final type in RetellReviewCorrectionType.values) {
      final visual = retellCorrectionTypeVisual(ctx, l10n, type);
      expect(
        visual.strikeThrough,
        hard.contains(type),
        reason: '类别 $type 的划线语义不对',
      );
    }
  });

  testWidgets('类别未到达时返回空标签且不划线', (tester) async {
    final (ctx, l10n) = await _context(tester);
    final visual = retellCorrectionTypeVisual(ctx, l10n, null);
    expect(visual.label, isEmpty);
    expect(visual.strikeThrough, isFalse);
  });
}
