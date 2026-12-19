import 'dart:ui' as ui;

import 'package:examtree/core/theme/app_theme.dart';
import 'package:examtree/features/current_affairs/domain/current_affairs_day.dart';
import 'package:examtree/features/current_affairs/presentation/current_affairs_screen.dart';
import 'package:examtree/features/current_affairs/presentation/providers/current_affairs_providers.dart';
import 'package:examtree/features/learn/domain/learning_resource.dart';
import 'package:examtree/features/preferences/domain/question_language.dart';
import 'package:examtree/features/preferences/presentation/providers/question_language_providers.dart';
import 'package:examtree/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 8, 30);

  LearningResourceSummary resource({
    required String id,
    required String code,
    required String title,
    LearningResourceFormat format = LearningResourceFormat.article,
  }) {
    return LearningResourceSummary(
      id: id,
      publicCode: code,
      category: LearningResourceCategory.currentAffairs,
      format: format,
      title: title,
      summary: '',
      languageCode: 'en',
      contentDate: now,
      contentUrl: null,
      hasInlineContent: true,
      publishedAt: now,
      expiresAt: null,
      isGeneral: true,
      exams: const [],
    );
  }

  const stories = [
    DayStory(
      title: 'Scheme announced for farmers',
      summary: 'The government announced a new scheme.',
      points: ['First fact', 'Second fact'],
      more: [DayStoryNote('Background', 'Earlier schemes were smaller.')],
      topics: ['national'],
      topicLabels: {'national': 'National'},
    ),
    DayStory(
      title: 'Final concludes',
      summary: 'A tournament final took place.',
      points: ['Only fact'],
      more: [],
      topics: ['sports'],
      topicLabels: {'sports': 'Sports'},
    ),
  ];

  const questions = [
    QuizQuestion(
      number: 1,
      question: 'Which body runs the scheme?',
      options: ['First', 'Second', 'Third', 'Fourth'],
      answer: 1,
      explanation: 'The second body owns it.',
      from: 'Scheme announced for farmers',
    ),
  ];

  CurrentAffairsFeed feedWithDay() => CurrentAffairsFeed(
    days: [
      MapEntry(
        '2026-12-03',
        CurrentAffairsDay(
          article: resource(
            id: 'day-3',
            code: 'CA-QUICK-20261203',
            title: 'Day brief',
          ),
          quiz: resource(
            id: 'quiz-3',
            code: 'CA-QUICK-20261203-QUIZ',
            title: 'Quiz',
          ),
        ),
      ),
      MapEntry(
        '2026-12-02',
        CurrentAffairsDay(
          article: resource(
            id: 'day-2',
            code: 'CA-QUICK-20261202',
            title: 'Earlier day',
          ),
        ),
      ),
    ],
    earlier: [
      resource(
        id: 'pdf-1',
        code: 'CA-MONTHLY-2026-11',
        title: 'November current affairs PDF',
        format: LearningResourceFormat.pdf,
      ),
    ],
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    required CurrentAffairsFeed feed,
    double textScale = 1,
    List<DayStory>? dayStories,
    List<QuizQuestion>? quizQuestions,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          questionLanguageProvider.overrideWith(
            (ref) => QuestionLanguage.english,
          ),
          currentAffairsFeedProvider('en').overrideWith((ref) => feed),
          currentAffairsStoriesProvider(
            'day-3',
          ).overrideWith((ref) => dayStories ?? stories),
          currentAffairsStoriesProvider('day-2').overrideWith(
            (ref) => const [
              DayStory(
                title: 'Yesterday story',
                summary: 'Yesterday summary.',
                points: [],
                more: [],
                topics: [],
                topicLabels: {},
              ),
            ],
          ),
          currentAffairsQuizProvider(
            'quiz-3',
          ).overrideWith((ref) => quizQuestions ?? questions),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: const Scaffold(body: CurrentAffairsScreen()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('lists compact story cards with one thing to remember', (
    tester,
  ) async {
    await pumpScreen(tester, feed: feedWithDay());

    expect(find.text('Current Affairs'), findsOneWidget);
    expect(find.text('Thursday, 3 Dec 2026'), findsOneWidget);
    expect(find.text('Scheme announced for farmers'), findsOneWidget);
    expect(
      find.text('Remember: First fact', findRichText: true),
      findsOneWidget,
    );
    // The full story is one tap away, not stacked into the feed.
    expect(find.text('Second fact'), findsNothing);
    expect(find.text('Earlier schemes were smaller.'), findsNothing);
    expect(find.text('2 stories'), findsOneWidget);
    // No tab switch and no per-story quiz in the feed.
    expect(find.byKey(const Key('current-affairs-tab-quiz')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the full story and returns to the feed', (tester) async {
    await pumpScreen(tester, feed: feedWithDay());

    await tester.tap(find.text('Scheme announced for farmers'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('current-affairs-story-page')), findsOneWidget);
    expect(find.text('The government announced a new scheme.'), findsOneWidget);
    expect(find.text('REMEMBER THIS'), findsOneWidget);
    expect(find.text('First fact'), findsOneWidget);
    expect(find.text('Second fact'), findsOneWidget);
    expect(find.text('Earlier schemes were smaller.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('current-affairs-story-back')),
      200,
    );
    await tester.tap(find.byKey(const Key('current-affairs-story-back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('current-affairs-story-page')), findsNothing);
    expect(find.text('2 stories'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reading size scales stories and quizzes, not navigation', (
    tester,
  ) async {
    await pumpScreen(tester, feed: feedWithDay());
    const remember = 'Remember: First fact';
    const quizQuestion = 'Which body runs the scheme?';

    double sizeOf(String label, {bool rich = false}) {
      final finder = rich
          ? find.byWidgetPredicate(
              (w) => w is Text && w.textSpan?.toPlainText() == label,
            )
          : find.text(label);
      return tester.widget<Text>(finder).style!.fontSize!;
    }

    Future<void> chooseSize(String option) async {
      await tester.tap(find.byKey(const Key('current-affairs-text-size')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('current-affairs-size-$option')));
      await tester.pumpAndSettle();
    }

    final originalCard = sizeOf(remember, rich: true);
    final originalNav = sizeOf('Latest');

    await chooseSize('large');
    expect(sizeOf(remember, rich: true), closeTo(originalCard * 1.2, .001));
    expect(sizeOf('Latest'), originalNav);

    await tester.tap(find.byKey(const Key('current-affairs-quiz-row')));
    await tester.pumpAndSettle();
    final largeQuestion = sizeOf(quizQuestion);

    await chooseSize('extraLarge');
    expect(sizeOf(quizQuestion), closeTo(largeQuestion * 1.4 / 1.2, .001));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(sizeOf(remember, rich: true), closeTo(originalCard * 1.4, .001));

    await chooseSize('standard');
    expect(sizeOf(remember, rich: true), originalCard);
    expect(tester.takeException(), isNull);
  });

  const photoUrl = 'https://example.org/examtree-test-photo.jpg';
  const photoStory = DayStory(
    title: 'Photo story',
    summary: 'The lead stays visible.',
    points: ['A key point'],
    more: [],
    topics: ['national'],
    topicLabels: {'national': 'National'},
    image: DayStoryImage(photoUrl, 'Photo caption', 'Photo credit'),
    quickFacts: DayStoryFacts('Institution', [DayStoryNote('Founded', '1935')]),
  );

  testWidgets('shows the story image, credit and lead on the story page', (
    tester,
  ) async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(Colors.blue, ui.BlendMode.src);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(12, 8);
    picture.dispose();

    final cache = PaintingBinding.instance.imageCache;
    const provider = NetworkImage(photoUrl);
    cache.putIfAbsent(provider, () {
      return OneFrameImageStreamCompleter(
        Future.value(ImageInfo(image: image)),
      );
    });
    addTearDown(() => cache.evict(provider));

    await pumpScreen(tester, feed: feedWithDay(), dayStories: [photoStory]);
    await tester.tap(find.text('Photo story'));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsWidgets);
    expect(find.text('Photo caption'), findsOneWidget);
    expect(find.text('Photo credit'), findsOneWidget);
    expect(find.text('The lead stays visible.'), findsOneWidget);
    expect(find.text('Institution'), findsOneWidget);
    expect(find.text('Founded: 1935', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the topic tag and lead if a photo fails', (tester) async {
    final cache = PaintingBinding.instance.imageCache;
    const provider = NetworkImage(photoUrl);
    cache.evict(provider);
    await pumpScreen(tester, feed: feedWithDay(), dayStories: [photoStory]);
    await tester.tap(find.text('Photo story'));
    await tester.pumpAndSettle();

    expect(find.text('NATIONAL'), findsOneWidget);
    expect(find.text('The lead stays visible.'), findsOneWidget);
    expect(find.text('Photo caption'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters stories by topic', (tester) async {
    await pumpScreen(tester, feed: feedWithDay());

    expect(find.text('National (1)'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('current-affairs-topics')),
      const Offset(-300, 0),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('current-affairs-topic-sports')));
    await tester.pump();

    expect(find.text('Final concludes'), findsOneWidget);
    expect(find.text('Scheme announced for farmers'), findsNothing);
    expect(find.text('1 story'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('current-affairs-topics')),
      const Offset(300, 0),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('current-affairs-topic-all')));
    await tester.pump();
    expect(find.text('Scheme announced for farmers'), findsOneWidget);
  });

  testWidgets('switches day and lists earlier briefings and PDFs', (
    tester,
  ) async {
    await pumpScreen(tester, feed: feedWithDay());

    expect(find.text('November current affairs PDF'), findsNothing);
    final page = find
        .descendant(
          of: find.byKey(const Key('current-affairs-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('November current affairs PDF'),
      400,
      scrollable: page,
    );
    expect(find.text('Earlier briefings and PDFs'), findsOneWidget);

    tester.state<ScrollableState>(page).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('current-affairs-day-2026-12-02')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Yesterday story'), findsOneWidget);
    expect(find.text('Scheme announced for farmers'), findsNothing);
  });

  testWidgets('quiz reveals the answer and explanation after a pick', (
    tester,
  ) async {
    await pumpScreen(tester, feed: feedWithDay());

    expect(find.text('Today\'s quiz · 1 question'), findsOneWidget);
    await tester.tap(find.byKey(const Key('current-affairs-quiz-row')));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.text('From: Scheme announced for farmers'), findsOneWidget);
    expect(find.text('Which body runs the scheme?'), findsOneWidget);
    expect(find.text('The second body owns it.'), findsNothing);

    await tester.tap(find.byKey(const Key('quiz-1-option-0')));
    await tester.pump();

    expect(find.text('The second body owns it.'), findsOneWidget);
    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Your answer'), findsOneWidget);
    expect(find.text('See results'), findsOneWidget);
  });

  testWidgets('quiz moves one question at a time and reviews at the end', (
    tester,
  ) async {
    const second = QuizQuestion(
      number: 2,
      question: 'Where was the final held?',
      options: ['North', 'South'],
      answer: 0,
      explanation: '',
      from: 'Final concludes',
    );
    await pumpScreen(
      tester,
      feed: feedWithDay(),
      quizQuestions: [...questions, second],
    );

    // The quiz CTA at the end of the feed opens the same page.
    await tester.scrollUntilVisible(
      find.byKey(const Key('current-affairs-quiz-cta')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('current-affairs-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('current-affairs-quiz-cta')));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Where was the final held?'), findsNothing);

    await tester.tap(find.byKey(const Key('quiz-1-option-1')));
    await tester.pump();
    expect(find.text('That\'s right'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz-next')));
    await tester.pump();

    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(find.text('Which body runs the scheme?'), findsNothing);
    await tester.tap(find.byKey(const Key('quiz-skip')));
    await tester.pump();
    expect(find.text('Skipped'), findsOneWidget);
    // The right answer is still revealed for a skipped question.
    expect(find.text('Correct'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz-next')));
    await tester.pump();

    expect(find.byKey(const Key('quiz-results')), findsOneWidget);
    expect(find.text('1 of 2 correct'), findsOneWidget);
    expect(find.text('Answer: Second'), findsOneWidget);
    expect(find.text('Answer: North'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz-retry')));
    await tester.pump();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('That\'s right'), findsNothing);

    // Leaving the quiz returns to the feed.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('current-affairs-quiz-page')), findsNothing);
    expect(find.text('2 stories'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows no quiz row on a day without a quiz', (tester) async {
    await pumpScreen(tester, feed: feedWithDay());
    expect(find.byKey(const Key('current-affairs-quiz-row')), findsOneWidget);

    await tester.tap(find.byKey(const Key('current-affairs-day-2026-12-02')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Yesterday story'), findsOneWidget);
    expect(find.byKey(const Key('current-affairs-quiz-row')), findsNothing);
    expect(find.byKey(const Key('current-affairs-quiz-cta')), findsNothing);
  });

  testWidgets('truthfully renders an empty published feed', (tester) async {
    await pumpScreen(
      tester,
      feed: const CurrentAffairsFeed(days: [], earlier: []),
    );

    expect(find.byKey(const Key('current-affairs-empty')), findsOneWidget);
    expect(find.text('No current affairs are published yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('centers a readable column on a landscape tablet', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(1180, 820), feed: feedWithDay());

    final header = tester.getRect(
      find.byKey(const Key('current-affairs-header')),
    );
    expect(header.width, 720);
    expect(header.center.dx, 590);
    expect(tester.widget<Text>(find.text('Latest')).style?.fontSize, 13);
    expect(tester.takeException(), isNull);
  });

  for (final (locale, tooltip) in const [
    (Locale('hi'), 'अक्षर का आकार'),
    (Locale('pa'), 'ਅੱਖਰਾਂ ਦਾ ਆਕਾਰ'),
  ]) {
    testWidgets('shows the reading control in ${locale.languageCode}', (
      tester,
    ) async {
      await pumpScreen(tester, feed: feedWithDay(), locale: locale);

      expect(find.byTooltip(tooltip), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('long feeds have a scroll thumb and a back-to-top button', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      feed: feedWithDay(),
      dayStories: List.filled(12, stories.first),
    );

    expect(find.byKey(const Key('current-affairs-scrollbar')), findsOneWidget);
    expect(find.byTooltip('Back to top'), findsNothing);

    final page = find.byKey(const Key('current-affairs-scroll'));
    await tester.drag(page, const Offset(0, -620));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Back to top'), findsOneWidget);
    await tester.tap(find.byKey(const Key('current-affairs-back-to-top')));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Back to top'), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('current-affairs-header'))).top,
      inInclusiveRange(0, 48),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('remains usable at 200 percent text scaling', (tester) async {
    await pumpScreen(tester, textScale: 2, feed: feedWithDay());

    expect(find.byKey(const Key('current-affairs-header')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('current-affairs-text-size')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('current-affairs-size-extraLarge')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(
      find.byKey(const Key('current-affairs-scroll')),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
