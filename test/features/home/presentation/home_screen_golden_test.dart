import 'dart:io';
import 'dart:typed_data';

import 'package:examtree/core/models/analytics_model.dart';
import 'package:examtree/core/models/exam_model.dart';
import 'package:examtree/core/models/result_model.dart';
import 'package:examtree/core/theme/app_theme.dart';
import 'package:examtree/features/auth/presentation/providers/auth_providers.dart';
import 'package:examtree/features/companion/domain/daily_companion.dart';
import 'package:examtree/features/companion/presentation/providers/daily_companion_providers.dart';
import 'package:examtree/features/content_planning/domain/mobile_content_plan_item.dart';
import 'package:examtree/features/content_planning/presentation/mobile_content_planning_providers.dart';
import 'package:examtree/features/exams/domain/exam_catalog.dart';
import 'package:examtree/features/exams/presentation/providers/exam_catalog_providers.dart';
import 'package:examtree/features/exams/presentation/providers/exam_providers.dart';
import 'package:examtree/features/home/presentation/home_screen.dart';
import 'package:examtree/features/profile/presentation/providers/analytics_providers.dart';
import 'package:examtree/features/results/presentation/providers/result_providers.dart';
import 'package:examtree/shared/layouts/app_scaffold_v2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var goldenFontsLoaded = false;

  Future<void> loadFont(String family, String path) async {
    final bytes = await File(path).readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }

  Future<void> loadGoldenFonts() async {
    if (goldenFontsLoaded) return;
    await loadFont(
      'Roboto',
      'test/features/home/presentation/goldens/Roboto-Regular.ttf',
    );
    await loadFont(
      'MaterialIcons',
      'test/features/home/presentation/goldens/MaterialIcons-Regular.otf',
    );
    await loadFont(
      'PlusJakartaSans',
      'assets/fonts/PlusJakartaSans_800ExtraBold.ttf',
    );
    goldenFontsLoaded = true;
  }

  const phoneSize = Size(390, 844);
  final fixedNow = DateTime(2026, 7, 30, 9, 30);

  Exam exam({
    required String id,
    required String title,
    String category = 'SSC',
    String status = 'published',
    String difficulty = 'Medium',
    DateTime? updatedAt,
  }) {
    final updated = updatedAt ?? fixedNow;
    return Exam(
      id: id,
      title: title,
      description: '$title description',
      durationInSeconds: 3600,
      totalQuestions: 100,
      totalMarks: 100,
      maxAttempts: 10,
      negativeMarking: 0.25,
      difficulty: difficulty,
      status: status,
      category: category,
      createdAt: updated.subtract(const Duration(days: 2)),
      updatedAt: updated,
    );
  }

  ExamCatalogSnapshot catalogSnapshot(List<Exam> available) {
    const categories = <ExamCatalogCategory>[
      ExamCatalogCategory(
        code: 'Punjab State',
        name: 'Punjab Govt.',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'SSC',
        name: 'SSC',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'Banking',
        name: 'Banking',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'Railway',
        name: 'Railway',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'Teaching',
        name: 'Teaching',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'Defence',
        name: 'Defence',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'State PCS',
        name: 'State PCS',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
      ExamCatalogCategory(
        code: 'Other Exams',
        name: 'Other Exams',
        description: '',
        iconUrl: '',
        colorHex: '',
        testCount: 0,
      ),
    ];

    final series = <ExamSeriesSummary>[
      for (final item in available)
        ExamSeriesSummary(
          id: 'series-' + item.id,
          code: 'series-' + item.id,
          name: item.title,
          description: item.description,
          examCode: item.id,
          examName: item.category + ' · ' + item.difficulty,
          examFamilyCode: item.category,
          examFamilyName: item.category,
          testCount: 1,
          liveTestCount: 1,
          fullLengthTestCount: 1,
          durationSeconds: item.durationInSeconds,
          questionCount: item.totalQuestions,
          attemptCount: 0,
          totalMarks: item.totalMarks,
        ),
    ];

    return ExamCatalogSnapshot(
      categories: categories,
      exams: const <ExamCatalogExam>[],
      series: series,
    );
  }

  Result result({DateTime? completedAt}) {
    return Result(
      id: 'result-1',
      attemptId: 'attempt-1',
      userId: 'student-1',
      examId: 'completed-1',
      score: 76,
      maxScore: 100,
      accuracy: 84,
      correctCount: 76,
      incorrectCount: 14,
      skippedCount: 10,
      calculatedAt: completedAt ?? fixedNow.subtract(const Duration(hours: 4)),
      testName: 'SSC CGL diagnostic mock',
      category: 'SSC',
      percentageScore: 76,
      rawScore: 76,
      totalQuestions: 100,
    );
  }

  Analytics analytics({
    int tests = 12,
    double score = 76,
    double accuracy = 84,
    List<String> weakestTopics = const ['Time and Work'],
  }) {
    return Analytics(
      id: 'analytics-1',
      userId: 'student-1',
      totalTestsAttempted: tests,
      averageScore: score,
      averageAccuracy: accuracy,
      weakestTopics: weakestTopics,
      averageTimePerQuestion: 42,
      updatedAt: fixedNow,
    );
  }

  Future<void> pumpHome(
    WidgetTester tester, {
    required List<Exam> active,
    required List<Exam> available,
    required List<Result> results,
    required Analytics analyticsValue,
    bool showStudyDashboard = false,
  }) async {
    await tester.runAsync(loadGoldenFonts);

    tester.view
      ..physicalSize = phoneSize
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateChangesProvider.overrideWith(
            (ref) => Stream<User?>.value(null),
          ),
          userAnalyticsProvider.overrideWith((ref) async => analyticsValue),
          inProgressExamsProvider.overrideWith((ref) async => active),
          availableExamsProvider.overrideWith((ref) async => available),
          examCatalogProvider.overrideWith(
            (ref) async => catalogSnapshot(available),
          ),
          userResultsProvider.overrideWith((ref) async => results),
          dailyCompanionSnapshotProvider.overrideWith(
            (ref) async => DailyCompanionSnapshot(
              settings: const StudyCompanionSettings(dailyQuestionGoal: 10),
              completedToday: 0,
              items: [
                if (showStudyDashboard)
                  for (var i = 0; i < 5; i++)
                    RevisionItem(
                      id: 'revision-$i',
                      sourceAttemptId: 'attempt-$i',
                      testId: 'test-$i',
                      testName: 'Mock $i',
                      section: 'Quantitative Aptitude',
                      questionText: 'Question $i',
                      options: const ['A', 'B'],
                      selectedIndex: 0,
                      correctIndex: 1,
                      explanation: 'Explanation $i',
                      reasons: const {RevisionReason.incorrect},
                      timeTakenSeconds: 45,
                      dueAt: fixedNow.subtract(const Duration(minutes: 5)),
                      stage: 0,
                      createdAt: fixedNow.subtract(const Duration(days: 1)),
                    ),
              ],
            ),
          ),
          mobileContentPlanProvider('home_learn').overrideWith(
            (ref) async => showStudyDashboard
                ? const [
                    MobileContentPlanItem(
                      id: 'recommendation',
                      slotKey: 'home_learn',
                      entityType: 'test_series',
                      entityId: 'series-1',
                      displayLabel: 'Featured test series',
                      badgeText: '',
                      languageCode: 'en',
                      sortOrder: 0,
                    ),
                  ]
                : const [],
          ),
          mobileContentPlanProvider('home_current_affairs')
              .overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme.copyWith(
            textTheme: AppTheme.lightTheme.textTheme.apply(
              fontFamily: 'Roboto',
            ),
          ),
          home: Scaffold(
            bottomNavigationBar: showStudyDashboard
                ? ExamTreeBottomNavigation(selectedIndex: 0, onSelected: (_) {})
                : null,
            body: MediaQuery(
              data: const MediaQueryData(
                size: phoneSize,
                devicePixelRatio: 1,
                disableAnimations: true,
              ),
              child: HomeScreen(now: () => fixedNow),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('populated Home initial viewport matches its phone baseline', (
    tester,
  ) async {
    await pumpHome(
      tester,
      active: [
        exam(id: 'active-1', title: 'SSC CGL full-length mock'),
        exam(id: 'active-2', title: 'Quant sectional speed test'),
      ],
      available: [
        exam(id: 'available-1', title: 'Reasoning mixed practice'),
        exam(
          id: 'available-2',
          title: 'Railway NTPC mock',
          category: 'Railways',
        ),
        exam(
          id: 'available-3',
          title: 'Banking prelims mock',
          category: 'Banking',
          status: 'paid',
          difficulty: 'Hard',
        ),
      ],
      results: [result()],
      analyticsValue: analytics(),
    );

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/home_populated_initial_390x844.png'),
    );
  });

  testWidgets('populated Home lower viewport matches its phone baseline', (
    tester,
  ) async {
    await pumpHome(
      tester,
      active: [
        exam(id: 'active-1', title: 'SSC CGL full-length mock'),
        exam(id: 'active-2', title: 'Quant sectional speed test'),
      ],
      available: [
        exam(id: 'available-1', title: 'Reasoning mixed practice'),
        exam(
          id: 'available-2',
          title: 'Railway NTPC mock',
          category: 'Railways',
        ),
        exam(
          id: 'available-3',
          title: 'Banking prelims mock',
          category: 'Banking',
          status: 'paid',
          difficulty: 'Hard',
        ),
      ],
      results: [result()],
      analyticsValue: analytics(),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -780));
    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/home_populated_lower_390x844.png'),
    );
  });

  testWidgets(
    'study cards remain below the daily goal with the phone navigation',
    (tester) async {
      await pumpHome(
        tester,
        active: const [],
        available: const [],
        results: [result(completedAt: fixedNow.subtract(const Duration(days: 2)))],
        analyticsValue: analytics(),
        showStudyDashboard: true,
      );

      expect(find.text('Daily goal').hitTestable(), findsOneWidget);
      expect(find.text('Start revision').hitTestable(), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Continue Learning'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Start revision'), findsOneWidget);
      expect(find.text("Today's plan"), findsOneWidget);
      expect(find.text('CA'), findsOneWidget);
      expect(find.byKey(const ValueKey("bottom-tab-0")).hitTestable(), findsOneWidget);
      expect(find.byKey(const ValueKey("bottom-tab-4")).hitTestable(), findsOneWidget);
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/home_study_dashboard_390x844.png'),
      );
    },
  );

  testWidgets('empty Home matches its truthful phone baseline', (tester) async {
    await pumpHome(
      tester,
      active: const [],
      available: const [],
      results: const [],
      analyticsValue: analytics(
        tests: 0,
        score: 0,
        accuracy: 0,
        weakestTopics: const [],
      ),
    );

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/home_empty_390x844.png'),
    );
  });
}
