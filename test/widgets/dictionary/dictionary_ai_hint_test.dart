/// 词典释义 AI 提示：仅单词释义成功时在末尾展示本地化低干扰提示。
library;

import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/models/dict_entry.dart';
import 'package:echo_loop/models/dictionary/dictionary_entry.dart';
import 'package:echo_loop/models/dictionary/dictionary_lookup_result.dart';
import 'package:echo_loop/providers/dictionary/lookup_controller.dart';
import 'package:echo_loop/widgets/dictionary/ai_dict_result_view.dart';
import 'package:echo_loop/widgets/dictionary/local_dict_result_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const Map<String, String> _hintByLocale = {
  'zh': '释义可能由 AI 生成，生僻词建议换源核对。',
  'en':
      'Definitions may be AI-generated. Verify rare words with another source.',
  'th': 'คำอธิบายอาจสร้างโดย AI แนะนำตรวจสอบคำหายากกับแหล่งอื่น',
};

Widget _wrap(Widget child, Locale locale) => ProviderScope(
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

Widget _localView(SourceLookupState state, {String word = 'Haus'}) =>
    LocalDictResultView(word: word, state: state);

DictionaryEntry _aiEntry({List<WordMeaning>? meanings}) => DictionaryEntry(
  headword: 'Haus',
  pronunciation: const Pronunciation(uk: 'haʊs', us: 'haʊs'),
  meanings:
      meanings ??
      const [
        WordMeaning(
          partOfSpeech: 'n.',
          translation: ['房子'],
          definition: 'a building for living in',
          usageNote: '',
          examples: [],
          synonyms: [],
          antonyms: [],
        ),
      ],
  commonExpressions: const [],
  wordFamily: const [],
  forms: const [],
  etymology: '',
  learnerTips: const [],
);

MultiWordDictionaryEntry _multiEntry() => MultiWordDictionaryEntry(
  originalExpression: 'machine learning',
  naturalness: '这是自然表达。',
  category: '术语',
  pronunciationTips: const [],
  keyPoints: const [KeyPoint(point: '固定术语。', sentence: '', translation: '')],
  meanings: const [
    MultiWordMeaning(
      translation: ['机器学习'],
      examples: [ExampleSentence(sentence: '', translation: '')],
    ),
  ],
  similarExpressions: const [],
  background: '',
);

Widget _aiView(SourceLookupState state) => AiDictResultView(
  state: state,
  onRetry: () {},
  onSignIn: () {},
  onUpgrade: () {},
);

void main() {
  for (final entry in _hintByLocale.entries) {
    final locale = Locale(entry.key);
    final hint = entry.value;

    testWidgets('本地词典成功释义显示本地化提示（${entry.key}）', (tester) async {
      await tester.pumpWidget(
        _wrap(
          _localView(
            const LookupLoaded(
              LocalDictResult(
                DictEntry(word: 'Haus', phonetic: 'haʊs', translation: 'n. 房子'),
              ),
            ),
          ),
          locale,
        ),
      );
      expect(find.text('房子'), findsOneWidget);
      expect(find.text(hint), findsOneWidget);
      expect(
        tester.getCenter(find.text(hint)).dy,
        greaterThan(tester.getCenter(find.text('房子')).dy),
        reason: '提示应位于片断内容末尾',
      );
    });

    testWidgets('AI 单词释义成功显示本地化提示（${entry.key}）', (tester) async {
      await tester.pumpWidget(
        _wrap(_aiView(LookupLoaded(AiDictResult(_aiEntry()))), locale),
      );
      expect(find.text('房子'), findsOneWidget);
      expect(find.text(hint), findsOneWidget);
      expect(
        tester.getCenter(find.text(hint)).dy,
        greaterThan(tester.getCenter(find.text('房子')).dy),
        reason: '提示应位于片断内容末尾',
      );
    });
  }

  testWidgets('本地词典未收录/失败/加载/无释义不显示提示', (tester) async {
    final states = <SourceLookupState>[
      const LookupNotFound(),
      const LookupError('network'),
      const LookupLoading(),
      const LookupAuthRequired(),
      const LookupLoaded(
        LocalDictResult(DictEntry(word: 'Haus', phonetic: 'haʊs')),
      ),
    ];
    for (final state in states) {
      await tester.pumpWidget(_wrap(_localView(state), const Locale('zh')));
      expect(
        find.text(_hintByLocale['zh']!),
        findsNothing,
        reason: '状态 $state 不应显示提示',
      );
    }
  });

  testWidgets('AI 未收录/失败/加载/空结果/流式/多词不显示提示', (tester) async {
    final states = <SourceLookupState>[
      const LookupNotFound(),
      const LookupError('network'),
      const LookupLoading(),
      const LookupAuthRequired(),
      const LookupPhraseTooLong(),
      const LookupQuotaExceeded(),
      const LookupStreaming(AiDictResult(emptyAiEntry)),
      LookupLoaded(AiDictResult(emptyAiEntry)),
      LookupLoaded(AiDictResult(_aiEntry(meanings: const []))),
      LookupLoaded(AiDictResult(_multiEntry())),
    ];
    for (final state in states) {
      await tester.pumpWidget(_wrap(_aiView(state), const Locale('zh')));
      expect(
        find.text(_hintByLocale['zh']!),
        findsNothing,
        reason: '状态 $state 不应显示提示',
      );
    }
  });
}

const DictionaryEntry emptyAiEntry = DictionaryEntry(
  headword: 'Haus',
  pronunciation: Pronunciation(uk: '', us: ''),
  meanings: [],
  commonExpressions: [],
  wordFamily: [],
  forms: [],
  etymology: '',
  learnerTips: [],
);
