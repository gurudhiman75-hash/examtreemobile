import 'package:examtree/core/theme/app_theme.dart';
import 'package:examtree/features/learn/data/learn_subject_catalog.dart';
import 'package:examtree/features/learn/data/local_learn_practice_progress_store.dart';
import 'package:examtree/features/learn/data/polity_learn_catalog.dart';
import 'package:examtree/features/learn/domain/learn_practice_models.dart';
import 'package:examtree/features/learn/presentation/learn_lesson_screen.dart';
import 'package:examtree/features/learn/presentation/learn_subject_screen.dart';
import 'package:examtree/features/learn/presentation/learn_subject_shelf.dart';
import 'package:examtree/features/learn/presentation/providers/learn_practice_providers.dart';
import 'package:examtree/features/preferences/domain/question_language.dart';
import 'package:examtree/features/preferences/presentation/providers/question_language_providers.dart';
import 'package:examtree/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Progress implements LearnPracticeProgressStore {
  _Progress([List<LearnPracticeProgress> items = const []])
    : values = {for (final item in items) item.topicId: item};

  final Map<String, LearnPracticeProgress> values;

  @override
  Future<void> clear(String topicId) async => values.remove(topicId);
  @override
  Future<LearnPracticeProgress?> read(String topicId) async => values[topicId];
  @override
  Future<List<LearnPracticeProgress>> readAll() async => values.values.toList();
  @override
  Future<void> write(LearnPracticeProgress p) async => values[p.topicId] = p;
}

LearnPracticeProgress _saved(String id, LearnPracticeStatus status, int at) =>
    LearnPracticeProgress(
      topicId: id,
      status: status,
      currentQuestion: at,
      totalQuestions: 20,
      correctAnswers: 5,
      updatedAt: DateTime(2026, 12, 30),
    );

void main() {
  Future<_Progress> pump(
    WidgetTester tester, {
    String start = '/learn',
    List<LearnPracticeProgress> saved = const [],
    QuestionLanguage language = QuestionLanguage.english,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _Progress(saved);
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/learn',
          builder: (_, _) => const Scaffold(
            body: SingleChildScrollView(
              child: Column(children: [LearnResumeCard(), LearnSubjectShelf()]),
            ),
          ),
        ),
        GoRoute(
          path: '/learn-subject',
          builder: (_, state) => LearnSubjectScreen(
            subjectId: state.uri.queryParameters['id'] ?? '',
            startWithPractice: state.uri.queryParameters['view'] == 'practice',
          ),
        ),
        GoRoute(
          path: '/learn-lesson',
          builder: (_, state) => LearnLessonScreen(
            lessonId: state.uri.queryParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/learn-practice',
          builder: (_, state) =>
              Scaffold(body: Text('practice ${state.uri.query}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          questionLanguageProvider.overrideWith((ref) async => language),
          learnPracticeProgressStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  test('every Polity lesson appears in exactly one group', () {
    final grouped = [for (final group in polityLessonGroups) ...group.lessonIds]
      ..sort();
    final lessons = [for (final l in polityLearnSubject.lessons) l.id]..sort();
    expect(grouped, lessons);
  });

  testWidgets('only subjects with content open', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('learn-subject-history')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('learn-subject-shelf')), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn-subject-polity')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('learn-notes-practice-switch')),
      findsOneWidget,
    );
  });

  testWidgets('the switch changes what a chapter opens', (tester) async {
    await pump(tester, start: '/learn-subject?id=polity');
    expect(find.text('6 min'), findsWidgets);
    await tester.tap(find.byKey(const Key('learn-switch-practice')));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsWidgets);
    await tester.tap(find.byKey(const Key('learn-chapter-POL-LRN-001')));
    await tester.pumpAndSettle();
    expect(find.text('practice topic=POL-LRN-001'), findsOneWidget);
  });

  testWidgets('notes lead to practice for the same chapter', (tester) async {
    await pump(tester, start: '/learn-subject?id=polity');
    await tester.tap(find.byKey(const Key('learn-chapter-POL-LRN-003')));
    await tester.pumpAndSettle();
    expect(find.textContaining('integration pass'), findsNothing);
    expect(find.textContaining('POL-LRN'), findsNothing);
    await tester.tap(find.byKey(const Key('learn-lesson-practice')));
    await tester.pumpAndSettle();
    expect(find.text('practice topic=POL-LRN-003'), findsOneWidget);
  });

  testWidgets('English has practice only and no switch', (tester) async {
    await pump(tester, start: '/learn-subject?id=english');
    expect(find.byKey(const Key('learn-notes-practice-switch')), findsNothing);
    await tester.tap(find.byKey(const Key('learn-chapter-ENG-VOC-ANT')));
    await tester.pumpAndSettle();
    expect(find.text('practice topic=ENG-VOC-ANT'), findsOneWidget);
  });

  testWidgets('progress shows, and a finished set starts fresh', (
    tester,
  ) async {
    final store = await pump(
      tester,
      start: '/learn-subject?id=polity&view=practice',
      saved: [
        _saved('POL-LRN-001', LearnPracticeStatus.completed, 20),
        _saved('POL-LRN-002', LearnPracticeStatus.inProgress, 12),
      ],
    );
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('12 of 20'), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn-chapter-POL-LRN-001')));
    await tester.pumpAndSettle();
    expect(find.text('practice topic=POL-LRN-001&fresh=1'), findsOneWidget);
    expect(store.values.containsKey('POL-LRN-001'), isFalse);
  });

  testWidgets('unfinished practice can be resumed from Learn', (tester) async {
    await pump(
      tester,
      saved: [_saved('POL-LRN-008', LearnPracticeStatus.inProgress, 12)],
    );
    expect(find.text('Right to Freedom'), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn-resume')));
    await tester.pumpAndSettle();
    expect(find.text('practice topic=POL-LRN-008'), findsOneWidget);
  });

  testWidgets('groups open and close', (tester) async {
    await pump(tester, start: '/learn-subject?id=polity');
    expect(find.byKey(const Key('learn-chapter-POL-LRN-001')), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn-group-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('learn-chapter-POL-LRN-001')), findsNothing);
  });

  testWidgets('back from a subject opened directly returns to Learn', (
    tester,
  ) async {
    await pump(tester, start: '/learn-subject?id=polity');
    await tester.tap(find.byKey(const Key('learn-subject-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('learn-subject-shelf')), findsOneWidget);
  });

  for (final language in QuestionLanguage.values) {
    testWidgets('fits a small phone with large text: ${language.name}', (
      tester,
    ) async {
      final saved = [_saved('POL-LRN-008', LearnPracticeStatus.inProgress, 12)];
      for (final start in [
        '/learn',
        '/learn-subject?id=polity&view=practice',
        '/learn-lesson?id=POL-LRN-008',
      ]) {
        await pump(
          tester,
          start: start,
          saved: saved,
          language: language,
          size: const Size(320, 640),
          textScale: 2,
        );
        expect(tester.takeException(), isNull, reason: start);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
