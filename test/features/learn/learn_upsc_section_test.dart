import 'package:examtree/core/theme/app_theme.dart';
import 'package:examtree/features/learn/data/api_learn_practice_question_repository.dart';
import 'package:examtree/features/learn/data/learn_practice_catalog.dart';
import 'package:examtree/features/learn/domain/learn_practice_models.dart';
import 'package:examtree/features/learn/presentation/learn_modules_section.dart';
import 'package:examtree/features/learn/presentation/providers/learn_practice_providers.dart';
import 'package:examtree/features/preferences/domain/question_language.dart';
import 'package:examtree/features/preferences/presentation/providers/question_language_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _released = LearnRemoteSection(
  id: 'upsc',
  questionCounts: {for (final topic in upscPracticeTopics) topic.id: 66},
);

Future<void> _pump(
  WidgetTester tester, {
  required List<LearnRemoteSection> sections,
  QuestionLanguage language = QuestionLanguage.english,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        questionLanguageProvider.overrideWith((ref) async => language),
        learnPracticeProgressListProvider.overrideWith((ref) async => const []),
        learnReleasedSectionsProvider.overrideWith((ref) async => sections),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SingleChildScrollView(child: LearnModulesSection()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('UPSC tab stays hidden until the server releases it', (tester) async {
    await _pump(tester, sections: const []);
    expect(find.byKey(const Key('learn-subject-upsc')), findsNothing);
    expect(find.byKey(const Key('learn-subject-english')), findsOneWidget);
    expect(find.byKey(const Key('learn-subject-polity')), findsOneWidget);
  });

  testWidgets('UPSC tab lists all eight chapters once released', (tester) async {
    await _pump(tester, sections: [_released]);
    await tester.tap(find.byKey(const Key('learn-subject-upsc')));
    await tester.pumpAndSettle();
    expect(upscPracticeTopics, hasLength(8));
    for (final topic in upscPracticeTopics) {
      expect(find.byKey(Key('learn-topic-${topic.id}')), findsOneWidget);
    }
    expect(find.text('66 questions · sets of 20'), findsNWidgets(8));
  });

  testWidgets('UPSC chapter names follow the question language', (tester) async {
    await _pump(tester, sections: [_released], language: QuestionLanguage.punjabi);
    await tester.tap(find.byKey(const Key('learn-subject-upsc')));
    await tester.pumpAndSettle();
    expect(find.text('ਵਿਸ਼ਵ ਇਤਿਹਾਸ'), findsOneWidget);
    expect(find.text('World History'), findsNothing);
  });

  test('reads the server section list and ignores anything else', () {
    final parsed = ApiLearnPracticeQuestionRepository.parseReleasedSections({
      'sections': [
        {
          'id': 'upsc',
          'topics': [
            {'id': 'UPSC-LRN-POL', 'questionCount': 66},
          ],
        },
      ],
    });
    expect(parsed.single.questionCounts, {'UPSC-LRN-POL': 66});
    expect(ApiLearnPracticeQuestionRepository.parseReleasedSections(null), isEmpty);
    expect(ApiLearnPracticeQuestionRepository.parseReleasedSections({'error': 'x'}), isEmpty);
  });

  test('every UPSC chapter opens as a practice topic with three titles', () {
    for (final topic in upscPracticeTopics) {
      expect(learnPracticeTopicById(topic.id), same(topic));
      expect(topic.titleHi, isNotNull);
      expect(topic.titlePa, isNotNull);
    }
  });
}
