import 'dart:math';

import 'german_difficulty_analyzer.dart';

/// CEFR 听力测评题目：题干只用于内部，界面不显示 passage，仅通过 TTS 播放。
class CefrListeningQuestion {
  final GermanCefrLevel level;
  final String passage;
  final String question;
  final List<String> options;
  final int correctIndex;

  const CefrListeningQuestion({
    required this.level,
    required this.passage,
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

/// 每级 2 题，共 12 题。全为标准德语听力理解题。
const List<CefrListeningQuestion> cefrListeningQuestions = [
  // A1
  CefrListeningQuestion(
    level: GermanCefrLevel.a1,
    passage: 'Guten Morgen! Ich heiße Lena. Ich wohne in Berlin und arbeite in einem Café. Ich trinke gern Kaffee.',
    question: 'Wo arbeitet Lena?',
    options: ['In einem Café', 'In einer Schule', 'Im Supermarkt'],
    correctIndex: 0,
  ),
  CefrListeningQuestion(
    level: GermanCefrLevel.a1,
    passage: 'Am Samstag fahre ich mit dem Bus zu meiner Mutter. Wir kochen zusammen und essen um sechs Uhr.',
    question: 'Was macht die Person am Samstag?',
    options: [
      'Sie besucht ihre Mutter.',
      'Sie arbeitet im Büro.',
      'Sie fährt ins Kino.',
    ],
    correctIndex: 0,
  ),
  // A2
  CefrListeningQuestion(
    level: GermanCefrLevel.a2,
    passage: 'Letzte Woche habe ich einen neuen Fahrradladen entdeckt. Mein altes Fahrrad war kaputt, deshalb habe ich dort ein gebrauchtes Rad gekauft. Es war nicht teuer und der Verkäufer war sehr freundlich.',
    question: 'Warum hat die Person ein Fahrrad gekauft?',
    options: [
      'Ihr altes Fahrrad war kaputt.',
      'Sie wollte ein Geschenk kaufen.',
      'Ihr Fahrrad wurde gestohlen.',
    ],
    correctIndex: 0,
  ),
  CefrListeningQuestion(
    level: GermanCefrLevel.a2,
    passage: 'Wir planen für den Sommer eine Reise nach Österreich. Zuerst wollen wir zwei Tage in Wien bleiben, dann mit dem Zug in die Berge fahren. Die Zimmer müssen wir noch buchen.',
    question: 'Was müssen sie noch tun?',
    options: [
      'Die Zimmer buchen.',
      'Die Zugtickets bezahlen.',
      'Die Reise absagen.',
    ],
    correctIndex: 0,
  ),
  // B1
  CefrListeningQuestion(
    level: GermanCefrLevel.b1,
    passage: 'In vielen Städten gibt es zu wenig bezahlbaren Wohnraum. Junge Familien ziehen deshalb oft in kleinere Orte, obwohl sie dort länger zur Arbeit fahren müssen. Die Stadt will nun mehr günstige Wohnungen bauen.',
    question: 'Warum ziehen viele junge Familien in kleinere Orte?',
    options: [
      'Weil sie in der Stadt keine bezahlbare Wohnung finden.',
      'Weil sie die Arbeit in der Stadt nicht mögen.',
      'Weil die Schulen in der Stadt geschlossen sind.',
    ],
    correctIndex: 0,
  ),
  CefrListeningQuestion(
    level: GermanCefrLevel.b1,
    passage: 'Ich habe lange überlegt, ob ich meinen Job wechseln soll. Schließlich habe ich mich entschieden, weil ich mehr Zeit für meine Familie haben möchte. Mein neuer Arbeitsplatz ist zwar etwas weiter entfernt, aber meine Arbeitszeiten sind flexibler.',
    question: 'Warum hat die Person den Job gewechselt?',
    options: [
      'Sie möchte mehr Zeit mit ihrer Familie verbringen.',
      'Sie verdient beim neuen Arbeitgeber deutlich mehr Geld.',
      'Sie hatte Probleme mit ihren Kollegen.',
    ],
    correctIndex: 0,
  ),
  // B2
  CefrListeningQuestion(
    level: GermanCefrLevel.b2,
    passage: 'Der Ausbau der erneuerbaren Energien gerät nicht nur wegen der Genehmigungsverfahren ins Stocken. Auch die Netzinfrastruktur kann die zusätzlich erzeugte Elektrizität vielerorts nicht aufnehmen, sodass Windparks zeitweise abgeschaltet werden müssen. Die Bundesregierung plant daher, den Netzausbau zu beschleunigen und die Kommunen stärker zu beteiligen.',
    question: 'Was wird als zweites Hindernis für den Ausbau genannt?',
    options: [
      'Die Netze können den zusätzlichen Strom nicht aufnehmen.',
      'Die Sonnenenergie ist zu teuer.',
      'Die Bürger lehnen Windparks grundsätzlich ab.',
    ],
    correctIndex: 0,
  ),
  CefrListeningQuestion(
    level: GermanCefrLevel.b2,
    passage: 'Obwohl die Verhandlungen wochenlang stockten, gelang es den Tarifpartnern in letzter Minute, eine Einigung zu erzielen. Vorgesehen ist eine schrittweise Anhebung der Löhne, die sich an der Inflationsentwicklung orientiert. Die Gewerkschaft sprach von einem tragfähigen Kompromiss, während die Arbeitgeber vor zu großen Belastungen für kleinere Betriebe warnten.',
    question: 'Wie sollen die Löhne angehoben werden?',
    options: [
      'Schrittweise und an der Inflation orientiert.',
      'Einmalig und unabhängig von der Inflation.',
      'Nur für kleinere Betriebe.',
    ],
    correctIndex: 0,
  ),
  // C1
  CefrListeningQuestion(
    level: GermanCefrLevel.c1,
    passage: 'Die Debatte über die Verteilungsgerechtigkeit wird häufig zu eng auf die Einkommensunterschiede geführt. Wer die Vermögensverteilung und die Chancen auf dem Wohnungsmarkt ausblendet, übersieht, dass sich Ungleichheiten über Generationen verfestigen können. Entscheidend ist daher, nicht nur den Zugang zu Bildung zu verbessern, sondern auch die Erbschafts- und Bodenpolitik neu zu justieren.',
    question: 'Was fordert der Text über die Verteilungsdebatte?',
    options: [
      'Sie solle auch Vermögen, Wohnungsmarkt und Generationen berücksichtigen.',
      'Sie solle sich auf die Einkommen konzentrieren.',
      'Sie sei für die Politik ohne Bedeutung.',
    ],
    correctIndex: 0,
  ),
  CefrListeningQuestion(
    level: GermanCefrLevel.c1,
    passage: 'Der Autor vertritt die These, dass der digitale Wandel die Arbeitswelt nicht einfach durch Automatisierung ersetzt, sondern die Anforderungen an die Beschäftigten verschiebt. Wer heute ausschließlich Routineaufgaben erledigt, gerät unter Druck; zugleich entstehen Tätigkeiten, die ein hohes Maß an Urteilsvermögen verlangen. Die Bildungspolitik müsse deshalb stärker auf lebenslanges Lernen setzen, statt einmal erworbene Qualifikationen zu zementieren.',
    question: 'Welche These vertritt der Autor?',
    options: [
      'Automatisierung verändert die Anforderungen, ersetzt Arbeit aber nicht einfach.',
      'Automation wird alle Arbeitsplätze abschaffen.',
      'Bildung ist für den Wandel unbedeutend.',
    ],
    correctIndex: 0,
  ),
  // C2
  CefrListeningQuestion(
    level: GermanCefrLevel.c2,
    passage: 'Die Forderung nach mehr Transparenz klingt zunächst uneingeschränkt plausibel, doch wird häufig übersehen, dass Transparenz keine neutrale Tugend ist, sondern bestimmte Formen der Aufmerksamkeitsökonomie privilegiert. Wer Daten veröffentlicht, ohne deren Entstehungskontext und Interpretationsspielraum mitzuliefern, produziert nicht selten eine trügerische Evidenz, die komplexe Sachverhalte auf leicht konsumierbare Kennzahlen reduziert. Ein aufgeklärter Umgang mit Transparenz verlangt daher, auch die Grenzen ihrer Aussagekraft sichtbar zu machen.',
    question: 'Welche Aussage entspricht der Argumentation?',
    options: [
      'Transparenz kann irreführende Evidenz erzeugen, wenn Kontext fehlt.',
      'Transparenz ist immer eine neutrale Tugend.',
      'Komplexe Sachverhalte sollten auf Kennzahlen reduziert werden.',
    ],
    correctIndex: 0,
  ),
  CefrListeningQuestion(
    level: GermanCefrLevel.c2,
    passage: 'Die These, dass technischer Fortschritt zwangsläufig zu gesellschaftlichem Fortschritt führt, verkennt, dass dieselbe Technologie je nach institutionellem Rahmen ganz unterschiedliche Folgen zeitigen kann. Was in einem Rechtsstaat mit funktionierender Aufsicht die Produktivität steigert, kann andernorts zur Konzentration von Marktmacht und zur Erosion demokratischer Kontrolle beitragen. Technikdeterministische Erklärungen verkürzen deshalb die politische Frage auf eine Frage der Anwendung.',
    question:
        'Was kritisiert der Text an technikdeterministischen Erklärungen?',
    options: [
      'Sie verkürzen die politische Gestaltung auf die bloße Anwendung der Technik.',
      'Sie überschätzen den Einfluss rechtlicher Rahmenbedingungen.',
      'Sie halten technischen Fortschritt für unmöglich.',
    ],
    correctIndex: 0,
  ),
];

/// 单次测评中一道题的显示顺序。
///
/// [questionIndex] 指向 [cefrListeningQuestions] 的原始下标；[optionOrder]
/// 把界面上的每个选项位置映射回题目的原始选项下标。答题记录始终保存
/// 原始题目下标与原始选项下标，避免乱序后计分和重新显示错位。
class CefrListeningQuestionView {
  final int questionIndex;
  final List<int> optionOrder;

  const CefrListeningQuestionView({
    required this.questionIndex,
    required this.optionOrder,
  });

  CefrListeningQuestion get question => cefrListeningQuestions[questionIndex];

  /// 界面第 [displayIndex] 个选项对应的原始选项下标。
  int originalOptionIndex(int displayIndex) => optionOrder[displayIndex];
}

/// 为题序与选项顺序生成一次随机排列。
///
/// 固定题库的答案位置固定时，用户会记住「永远选第一个」而不是听懂内容；
/// 因此每次开始测评都同时打乱题序和每题选项顺序。
List<CefrListeningQuestionView> buildCefrListeningSession({Random? random}) {
  final rng = random ?? Random();
  final order = List<int>.generate(cefrListeningQuestions.length, (i) => i)
    ..shuffle(rng);
  return [
    for (final questionIndex in order)
      CefrListeningQuestionView(
        questionIndex: questionIndex,
        optionOrder: List<int>.generate(
          cefrListeningQuestions[questionIndex].options.length,
          (i) => i,
        )..shuffle(rng),
      ),
  ];
}

class CefrListeningOutcome {
  /// 通过的等级：必须从 A1 开始逐级连续全对；某一级未全对后，
  /// 更高等级的作答不计入结果，不能跳过基础等级只凭最后几题拿到高等级。
  final GermanCefrLevel? passedLevel;
  final int correctCount;
  final int total;
  final Map<GermanCefrLevel, int> correctByLevel;

  const CefrListeningOutcome({
    required this.passedLevel,
    required this.correctCount,
    required this.total,
    required this.correctByLevel,
  });
}

/// 按答案计分：answers 键为原始题目下标，值为原始选项下标。
CefrListeningOutcome scoreCefrListening(Map<int, int> answers) {
  final correctByLevel = <GermanCefrLevel, int>{
    for (final level in GermanCefrLevel.values) level: 0,
  };
  var correctCount = 0;
  for (var i = 0; i < cefrListeningQuestions.length; i++) {
    final q = cefrListeningQuestions[i];
    final selected = answers[i];
    if (selected == q.correctIndex) {
      correctCount++;
      correctByLevel[q.level] = (correctByLevel[q.level] ?? 0) + 1;
    }
  }
  GermanCefrLevel? passed;
  for (final level in GermanCefrLevel.values) {
    final correctAtLevel = correctByLevel[level] ?? 0;
    if (correctAtLevel < 2) break;
    passed = level;
  }
  return CefrListeningOutcome(
    passedLevel: passed,
    correctCount: correctCount,
    total: cefrListeningQuestions.length,
    correctByLevel: correctByLevel,
  );
}
