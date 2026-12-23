import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart';
import 'package:echo_loop/providers/dictionary/lookup_controller.dart';
import 'package:echo_loop/providers/dictionary/lookup_history_provider.dart';
import 'package:echo_loop/providers/pronunciation/pronunciation_providers.dart';
import 'package:echo_loop/providers/saved_sense_group_provider.dart';
import 'package:echo_loop/providers/saved_word_provider.dart';
import 'package:echo_loop/screens/dictionary_lookup_screen.dart';
import 'package:echo_loop/widgets/dictionary/lookup_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

class _SilentLookupController extends DictionaryLookupController {
  @override
  DictionaryLookupState build(String word, {String? preferredSourceId}) {
    return DictionaryLookupState(
      selectedSourceId: preferredSourceId ?? 'local',
      bySource: const {},
    );
  }
}

class _EmptySavedWordTexts extends SavedWordTexts {
  @override
  Stream<Set<String>> build() => Stream.value(const <String>{});
}

class _EmptySavedSenseGroupTexts extends SavedSenseGroupTexts {
  @override
  Stream<Set<String>> build() => Stream.value(const <String>{});
}

class _NoopPlayback extends TextPlaybackController {
  @override
  Future<void> prewarmWord(String word, {required Object owner}) async {}

  @override
  Future<void> prewarmText(String text, {required Object owner}) async {}

  @override
  Future<void> speak(String text, {String? key}) async {}

  @override
  Future<void> stop() async {}
}

Future<void> _pump(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget screen() => createTestScreen(
    const DictionaryLookupScreen(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      lookupHistoryProvider.overrideWith((ref) => Stream.value(const [])),
      dictionaryLookupControllerProvider.overrideWith2(
        (_) => _SilentLookupController(),
      ),
      savedWordTextsProvider.overrideWith(_EmptySavedWordTexts.new),
      savedSenseGroupTextsProvider.overrideWith(_EmptySavedSenseGroupTexts.new),
      activeSavedWordProvider.overrideWith((ref, word) => Stream.value(null)),
      textPlaybackProvider.overrideWith(_NoopPlayback.new),
    ],
  );

  testWidgets('聚焦时显示德语变音键，点击插入光标处且输入框保持聚焦', (tester) async {
    await tester.pumpWidget(screen());
    await _pump(tester);

    final bar = find.byKey(const Key('german-umlaut-bar'));
    expect(bar, findsOneWidget);

    final fieldFinder = find.byType(TextField);
    await tester.enterText(fieldFinder, 'schon');
    await _pump(tester);
    // 选中 scho|n 的 o，点击 ö 后应替换为 schön。
    tester.widget<TextField>(fieldFinder).controller!.selection =
        const TextSelection(baseOffset: 3, extentOffset: 4);
    await _pump(tester);

    await tester.tap(find.byKey(const Key('german-umlaut-ö')));
    await _pump(tester);

    final field = tester.widget<TextField>(fieldFinder);
    expect(field.controller!.text, 'schön');
    expect(field.controller!.selection.baseOffset, 4);
    expect(field.focusNode?.hasFocus, isTrue);
  });

  testWidgets('输入转写出现变音建议片，点击后按候选词查且不额外写历史原词', (tester) async {
    await tester.pumpWidget(screen());
    await _pump(tester);

    await tester.enterText(find.byType(TextField), 'schoen');
    await _pump(tester);

    final chip = find.byKey(const Key('german-variant-schön'));
    expect(chip, findsOneWidget);

    await tester.tap(chip);
    await _pump(tester);
    await _pump(tester);

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'schön',
    );
    final detail = tester.widget<LookupDetailView>(
      find.byType(LookupDetailView),
    );
    expect(detail.query, 'schön');
  });

  testWidgets('不含转写的德语原词不显示多余建议片', (tester) async {
    await tester.pumpWidget(screen());
    await _pump(tester);

    await tester.enterText(find.byType(TextField), 'Straße');
    await _pump(tester);

    expect(find.byKey(const Key('german-variant-Straße')), findsNothing);
    // 变音输入键仍在。
    expect(find.byKey(const Key('german-umlaut-bar')), findsOneWidget);
  });
}
