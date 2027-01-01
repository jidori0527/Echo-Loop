import 'package:echo_loop/l10n/app_localizations.dart';
import 'package:echo_loop/features/subscription/models/ai_quota_rejection.dart';
import 'package:echo_loop/models/dictionary/dictionary_entry.dart';
import 'package:echo_loop/models/dictionary/dictionary_lookup_result.dart';
import 'package:echo_loop/providers/dictionary/lookup_controller.dart';
import 'package:echo_loop/services/custom_ai_error.dart';
import 'package:echo_loop/widgets/common/shimmer_placeholder.dart';
import 'package:echo_loop/widgets/dictionary/ai_dict_result_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// 例句行内含发音按钮，需 ProviderScope 包裹。
Widget _wrap(Widget child, {Locale locale = const Locale('en')}) =>
    ProviderScope(
      child: MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

DictionaryEntry _entry({
  Pronunciation? pronunciation,
  List<WordMeaning>? meanings,
  List<CommonExpression>? commonExpressions,
  List<WordFamilyItem>? wordFamily,
  List<WordForm>? forms,
  List<String>? learnerTips,
}) => DictionaryEntry(
  headword: 'run',
  pronunciation: pronunciation ?? const Pronunciation(uk: 'rʌn', us: 'rʌn'),
  meanings:
      meanings ??
      const [
        WordMeaning(
          partOfSpeech: 'v.',
          translation: ['奔跑'],
          definition: 'to move fast on foot',
          usageNote: '',
          examples: [
            ExampleSentence(sentence: 'I run fast.', translation: '我跑得快。'),
          ],
          synonyms: ['sprint'],
          antonyms: [],
        ),
      ],
  commonExpressions: commonExpressions ?? const [],
  wordFamily: wordFamily ?? const [],
  forms: forms ?? const [],
  etymology: '',
  learnerTips: learnerTips ?? const [],
);

MultiWordDictionaryEntry _multiEntry() => MultiWordDictionaryEntry(
  originalExpression: 'machine learning',
  naturalness: '这是自然表达。',
  category: '术语',
  pronunciationTips: const ['重音通常落在 learning。'],
  keyPoints: const [
    KeyPoint(
      point: 'machine learning 是固定术语，不可拆开理解。',
      sentence: 'Machine learning powers modern search.',
      translation: '机器学习驱动了现代搜索。',
    ),
  ],
  meanings: const [
    MultiWordMeaning(
      translation: ['机器学习'],
      examples: [
        ExampleSentence(
          sentence: 'Machine learning improves recommendations.',
          translation: '机器学习改善推荐。',
        ),
      ],
    ),
  ],
  similarExpressions: const [
    SimilarExpression(
      expression: 'deep learning',
      difference: '深度学习是机器学习子领域。',
      sentence: 'Deep learning powers image recognition.',
      translation: '深度学习支持图像识别。',
    ),
  ],
  background: '人工智能核心术语。',
);

void main() {
  AiDictResultView view(SourceLookupState state, {VoidCallback? onUpgrade}) =>
      AiDictResultView(
        state: state,
        onRetry: () {},
        onSignIn: () {},
        onUpgrade: onUpgrade ?? () {},
      );

  testWidgets('额度用尽态渲染升级引导卡并回调 onUpgrade', (tester) async {
    var upgraded = false;
    await tester.pumpWidget(
      _wrap(
        view(const LookupQuotaExceeded(), onUpgrade: () => upgraded = true),
      ),
    );
    // 高亮升级按钮 + premium 图标（locale 无关）
    expect(find.text("Not enough AI credits"), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byIcon(Icons.workspace_premium), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    expect(upgraded, isTrue);
  });

  testWidgets('免费版禁用态渲染专属文案', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          const LookupQuotaExceeded(
            reason: AiQuotaRejectionReason.unsupportedForFreePlan,
          ),
        ),
      ),
    );

    expect(
      find.text("The free plan doesn't support AI word analysis"),
      findsOneWidget,
    );
    expect(
      find.text('Upgrade to unlock this feature and more AI features.'),
      findsOneWidget,
    );
  });

  testWidgets('Loaded 渲染词性/对应词/英文释义/例句/近义词 chip', (tester) async {
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(_entry())))));
    // 对应词作主标题，英文单语释义作辅助行
    expect(find.text('奔跑'), findsOneWidget);
    expect(find.text('to move fast on foot'), findsOneWidget);
    expect(find.text('v.'), findsOneWidget);
    expect(find.text('I run fast.'), findsOneWidget);
    // 近义词改为 chip，按词文本查找
    expect(find.text('sprint'), findsOneWidget);
  });

  testWidgets('对应词缺失时回退英文释义作主标题', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                meanings: const [
                  WordMeaning(
                    partOfSpeech: 'v.',
                    translation: [],
                    definition: 'to move fast on foot',
                    usageNote: '',
                    examples: [],
                    synonyms: [],
                    antonyms: [],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // 仅出现一次（作主标题），不重复成辅助行
    expect(find.text('to move fast on foot'), findsOneWidget);
  });

  testWidgets('多个对应词以「；」连接', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                meanings: const [
                  WordMeaning(
                    partOfSpeech: 'v.',
                    translation: ['奔跑', '运行'],
                    definition: '',
                    usageNote: '',
                    examples: [],
                    synonyms: [],
                    antonyms: [],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('奔跑；运行'), findsOneWidget);
  });

  testWidgets('单义项不显示序号，多义项显示序号', (tester) async {
    // 单义项：无序号
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(_entry())))));
    expect(find.text('1'), findsNothing);

    // 多义项：显示 1 / 2
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                meanings: const [
                  WordMeaning(
                    partOfSpeech: 'v.',
                    translation: ['奔跑'],
                    definition: 'to move fast on foot',
                    usageNote: '',
                    examples: [],
                    synonyms: [],
                    antonyms: [],
                  ),
                  WordMeaning(
                    partOfSpeech: 'n.',
                    translation: ['一段路程'],
                    definition: 'an act of running',
                    usageNote: '',
                    examples: [],
                    synonyms: [],
                    antonyms: [],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('常见搭配显示 type tag', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                commonExpressions: const [
                  CommonExpression(
                    expression: 'run out',
                    type: '短语动词',
                    meaning: '用完',
                    example: ExampleSentence(sentence: '', translation: ''),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('run out'), findsOneWidget);
    expect(find.text('短语动词'), findsOneWidget);
  });

  testWidgets('词族显示 meaning', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                wordFamily: const [
                  WordFamilyItem(
                    word: 'runner',
                    partOfSpeech: 'n.',
                    meaning: '跑步者',
                    example: ExampleSentence(sentence: '', translation: ''),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('runner'), findsOneWidget);
    expect(find.text('跑步者'), findsOneWidget);
  });

  testWidgets('词形变化显示形式与标签', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                forms: const [
                  WordForm(form: 'ran', label: '过去式'),
                  WordForm(form: 'running', label: '现在分词'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('ran'), findsOneWidget);
    expect(find.text('过去式'), findsOneWidget);
    expect(find.text('running'), findsOneWidget);
    expect(find.text('现在分词'), findsOneWidget);
  });

  testWidgets('网关词形 Haus 显示冠词、第二格与复数', (tester) async {
    final entry = DictionaryEntry.fromJson({
      'headword': 'Haus',
      'forms': [
        {'label': 'Artikel', 'value': 'das'},
        {'label': 'Genitiv', 'value': 'des Hauses'},
        {'label': 'Plural', 'value': 'die Häuser'},
      ],
    });
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(entry)))));

    expect(find.text('Word Forms'), findsOneWidget);
    expect(find.text('Artikel'), findsOneWidget);
    expect(find.text('das'), findsOneWidget);
    expect(find.text('Genitiv'), findsOneWidget);
    expect(find.text('des Hauses'), findsOneWidget);
    expect(find.text('Plural'), findsOneWidget);
    expect(find.text('die Häuser'), findsOneWidget);
  });

  testWidgets('网关词形 warten 显示动词变位与介词', (tester) async {
    final entry = DictionaryEntry.fromJson({
      'headword': 'warten',
      'forms': [
        {'label': 'Präsens (er/sie/es)', 'value': 'wartet'},
        {'label': 'Präteritum', 'value': 'wartete'},
        {'label': 'Partizip II', 'value': 'gewartet'},
        {'label': 'Präposition', 'value': 'auf'},
      ],
    });
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(entry)))));

    expect(find.text('Präsens (er/sie/es)'), findsOneWidget);
    expect(find.text('wartet'), findsOneWidget);
    expect(find.text('Präteritum'), findsOneWidget);
    expect(find.text('wartete'), findsOneWidget);
    expect(find.text('Partizip II'), findsOneWidget);
    expect(find.text('gewartet'), findsOneWidget);
    expect(find.text('Präposition'), findsOneWidget);
    expect(find.text('auf'), findsOneWidget);
  });

  testWidgets('网关词形 schön 显示比较级与最高级', (tester) async {
    final entry = DictionaryEntry.fromJson({
      'headword': 'schön',
      'forms': [
        {'label': 'Komparativ', 'value': 'schöner'},
        {'label': 'Superlativ', 'value': 'am schönsten'},
      ],
    });
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(entry)))));

    expect(find.text('Komparativ'), findsOneWidget);
    expect(find.text('schöner'), findsOneWidget);
    expect(find.text('Superlativ'), findsOneWidget);
    expect(find.text('am schönsten'), findsOneWidget);
  });

  testWidgets('空白与类型无效词形不在 UI 显示，也不会被强转成字符串', (tester) async {
    final entry = DictionaryEntry.fromJson({
      'headword': 'Haus',
      'forms': [
        {'label': 'Artikel', 'value': 'das'},
        {'label': 'Genitiv', 'value': '   '},
        {'label': 'Plural', 'value': 123},
        {'label': 'Komparativ', 'value': 'schöner'},
      ],
    });
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(entry)))));

    expect(find.text('Artikel'), findsOneWidget);
    expect(find.text('das'), findsOneWidget);
    expect(find.text('Komparativ'), findsOneWidget);
    expect(find.text('schöner'), findsOneWidget);
    expect(find.text('Genitiv'), findsNothing);
    expect(find.text('Plural'), findsNothing);
    expect(find.text('123'), findsNothing);
  });

  testWidgets('仅含无效词形时隐藏词形区并显示空结果', (tester) async {
    final entry = DictionaryEntry.fromJson({
      'headword': 'Haus',
      'forms': [
        {'label': 'Artikel', 'value': 456},
      ],
    });
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(entry)))));

    expect(find.text('Word Forms'), findsNothing);
    expect(find.text('456'), findsNothing);
    expect(find.text('No AI analysis available'), findsOneWidget);
  });

  testWidgets('学习提示逐条渲染', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(AiDictResult(_entry(learnerTips: const ['提示一', '提示二']))),
        ),
      ),
    );
    expect(find.text('提示一'), findsOneWidget);
    expect(find.text('提示二'), findsOneWidget);
  });

  testWidgets('多词表达渲染含义/学习要点/纠错/发音/相似表达/背景', (tester) async {
    await tester.pumpWidget(
      _wrap(view(LookupLoaded(AiDictResult(_multiEntry())))),
    );

    expect(find.text('机器学习'), findsWidgets);
    expect(find.text('术语'), findsOneWidget);
    expect(find.text('machine learning 是固定术语，不可拆开理解。'), findsOneWidget);
    expect(find.text('这是自然表达。'), findsOneWidget);
    expect(find.text('重音通常落在 learning。'), findsOneWidget);
    expect(
      find.text('Machine learning improves recommendations.'),
      findsOneWidget,
    );
    expect(find.text('deep learning'), findsOneWidget);
    expect(
      find.text('Deep learning powers image recognition.'),
      findsOneWidget,
    );
    expect(find.text('人工智能核心术语。'), findsOneWidget);
  });

  testWidgets('多词表达区块顺序与规范展示序一致：纠错→含义→要点→相似→发音→背景', (tester) async {
    await tester.pumpWidget(
      _wrap(view(LookupLoaded(AiDictResult(_multiEntry())))),
    );

    double topOf(String text) => tester.getTopLeft(find.text(text)).dy;

    final naturalnessTop = topOf('这是自然表达。');
    final meaningsTop = topOf('机器学习');
    final keyPointsTop = topOf('machine learning 是固定术语，不可拆开理解。');
    final similarTop = topOf('deep learning');
    final pronunciationTop = topOf('重音通常落在 learning。');
    final backgroundTop = topOf('人工智能核心术语。');

    // 纠错(naturalness) 提到含义之前；相似表达在发音提示之前，与后端 reveal 字段顺序一致
    expect(naturalnessTop, lessThan(meaningsTop));
    expect(meaningsTop, lessThan(keyPointsTop));
    expect(keyPointsTop, lessThan(similarTop));
    expect(similarTop, lessThan(pronunciationTop));
    expect(pronunciationTop, lessThan(backgroundTop));
  });

  testWidgets('多词表达中文分节标题显示为学习要点/含义与例句/背景知识', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(LookupLoaded(AiDictResult(_multiEntry()))),
        locale: const Locale('zh'),
      ),
    );

    expect(find.text('学习要点'), findsOneWidget);
    expect(find.text('含义与例句'), findsOneWidget);
    expect(find.text('背景知识'), findsOneWidget);
  });

  testWidgets('空结果显示 aiNoAnalysis', (tester) async {
    const empty = DictionaryEntry(
      headword: 'run',
      pronunciation: Pronunciation(uk: '', us: ''),
      meanings: [],
      commonExpressions: [],
      wordFamily: [],
      forms: [],
      etymology: '',
      learnerTips: [],
    );
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(empty)))));
    expect(find.text('No AI analysis available'), findsOneWidget);
  });

  testWidgets('加载中显示 Shimmer', (tester) async {
    await tester.pumpWidget(_wrap(view(const LookupLoading())));
    expect(find.byType(ShimmerPlaceholder), findsOneWidget);
  });

  testWidgets('流式首帧（空 entry）显示 Shimmer', (tester) async {
    const empty = DictionaryEntry(
      headword: '',
      pronunciation: Pronunciation(uk: '', us: ''),
      meanings: [],
      commonExpressions: [],
      wordFamily: [],
      forms: [],
      etymology: '',
      learnerTips: [],
    );
    await tester.pumpWidget(_wrap(view(LookupStreaming(AiDictResult(empty)))));
    expect(find.byType(ShimmerPlaceholder), findsOneWidget);
  });

  testWidgets('流式部分帧（仅音标、无词义）：渲染已到达字段，不显示 Shimmer', (tester) async {
    // 只有 headword+音标，meanings 尚未到达
    await tester.pumpWidget(
      _wrap(view(LookupStreaming(AiDictResult(_entry(meanings: const []))))),
    );
    expect(find.byType(ShimmerPlaceholder), findsNothing);
    // 音标已渲染
    expect(find.textContaining('rʌn'), findsWidgets);
    // 词义区尚未出现（例句文本不存在）
    expect(find.text('I run fast.'), findsNothing);
  });

  testWidgets('流式更完整帧：词义逐块渐显', (tester) async {
    await tester.pumpWidget(
      _wrap(view(LookupStreaming(AiDictResult(_entry())))),
    );
    expect(find.byType(ShimmerPlaceholder), findsNothing);
    // 词义与例句已渲染
    expect(find.text('I run fast.'), findsOneWidget);
  });

  testWidgets('流式多词表达帧渲染 AiMultiWordResultView 内容', (tester) async {
    await tester.pumpWidget(
      _wrap(view(LookupStreaming(AiDictResult(_multiEntry())))),
    );
    expect(find.byType(ShimmerPlaceholder), findsNothing);
    expect(find.textContaining('机器学习'), findsWidgets);
  });

  testWidgets('需登录显示提示与登录按钮', (tester) async {
    await tester.pumpWidget(_wrap(view(const LookupAuthRequired())));
    expect(find.text('Sign in to use the AI dictionary'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('失败显示重试', (tester) async {
    await tester.pumpWidget(_wrap(view(LookupError(Exception('x')))));
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('自定义 AI 失败时直接展示网关返回的具体原因', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          const LookupError(
            CustomAiRequestException(
              code: 'custom_ai_upstream_auth',
              message: '自定义 AI 鉴权失败：HTTP 401',
              statusCode: 502,
            ),
          ),
        ),
      ),
    );
    expect(find.text('自定义 AI 鉴权失败：HTTP 401'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('词组过长显示提示且无重试按钮', (tester) async {
    await tester.pumpWidget(_wrap(view(const LookupPhraseTooLong())));
    expect(
      find.text(
        'The selected text is too long to look up. Try a shorter selection.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('AI 音标带成对斜杠或方括号时只展示一层', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                pronunciation: const Pronunciation(
                  uk: '//haʊs//',
                  us: '/haʊs/',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('/haʊs/'), findsOneWidget);
    expect(find.text('//haʊs//'), findsNothing);

    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                pronunciation: const Pronunciation(
                  uk: '[ˈhaʊs]',
                  us: '[ˈhaʊs]',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('[ˈhaʊs]'), findsOneWidget);
    expect(find.text('/[ˈhaʊs]/'), findsNothing);
  });

  testWidgets('AI 词性不重复补句号', (tester) async {
    await tester.pumpWidget(
      _wrap(
        view(
          LookupLoaded(
            AiDictResult(
              _entry(
                meanings: const [
                  WordMeaning(
                    partOfSpeech: 'v..',
                    translation: ['奔跑'],
                    definition: '',
                    usageNote: '',
                    examples: [],
                    synonyms: [],
                    antonyms: [],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('v.'), findsOneWidget);
    expect(find.text('v..'), findsNothing);
  });

  testWidgets('名词词形区追加定冠词四格变格行（原始冠词 die）', (tester) async {
    final entry = DictionaryEntry(
      headword: 'Frau',
      pronunciation: const Pronunciation(uk: '', us: ''),
      meanings: const [],
      commonExpressions: const [],
      wordFamily: const [],
      forms: const [
        WordForm(label: 'Artikel', form: 'die'),
        WordForm(label: 'Plural', form: 'die Frauen'),
      ],
      etymology: '',
      learnerTips: const [],
    );
    await tester.pumpWidget(_wrap(view(LookupLoaded(AiDictResult(entry)))));
    expect(
      find.text(
        'Definite article by case: Nom. die · Akk. die · Dat. der · Gen. der',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Plural definite article by case: Nom. die · Akk. die · Dat. den · Gen. der',
      ),
      findsOneWidget,
    );
  });
}
