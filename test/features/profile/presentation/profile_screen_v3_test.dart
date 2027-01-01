import 'package:examtree/features/exam_preferences/domain/exam_preferences.dart';
import 'package:examtree/features/exam_preferences/presentation/providers/exam_preferences_providers.dart';
import 'package:examtree/features/store/presentation/providers/store_providers.dart';
import 'package:examtree/core/theme/app_theme.dart';
import 'package:examtree/features/auth/presentation/providers/auth_providers.dart';
import 'package:examtree/core/models/result_model.dart';
import 'package:examtree/features/profile/presentation/profile_screen.dart';
import 'package:examtree/features/results/presentation/providers/result_providers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpProfile(
    WidgetTester tester, {
    List<Result> results = const [],
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateChangesProvider.overrideWith(
            (ref) => Stream<User?>.value(null),
          ),
          storeProductsProvider.overrideWith((ref) async => const []),
          examPreferenceSnapshotProvider.overrideWith((ref) async =>
              const ExamPreferenceSnapshot(
                catalogue: ExamTargetCatalogue(families: [], exams: [], maxSelectedExams: 12),
                preferences: LearnerExamPreferences(selectedExamIds: [], maxSelectedExams: 12),
              )),
          userResultsProvider.overrideWith((ref) async => results),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: const ProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('profile displays actual test count, average and account controls', (tester) async {
    await pumpProfile(tester, results: [
      Result.fromJson({'id': '1', 'score': 70}),
      Result.fromJson({'id': '2', 'score': 78}),
    ]);
    expect(find.textContaining('74%'), findsOneWidget);
    expect(find.textContaining('2 Tests'), findsOneWidget);
    expect(find.text('Target Exams'), findsOneWidget);
    expect(find.byKey(const Key('profile-app-language')), findsOneWidget);
    expect(find.byKey(const Key('profile-question-language')), findsOneWidget);
    expect(find.byKey(const Key('profile-privacy-account')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no tests means no invented average or streak', (tester) async {
    await pumpProfile(tester);
    expect(find.textContaining('0 Tests'), findsOneWidget);
    expect(find.textContaining('0 Streak'), findsOneWidget);
    expect(find.textContaining('— Avg'), findsOneWidget);
  });

  testWidgets('account controls remain accessible at double text scale', (tester) async {
    await pumpProfile(tester, textScale: 2);
    final privacy = find.byKey(const Key('profile-privacy-account'));
    await tester.ensureVisible(privacy);
    await tester.pumpAndSettle();
    expect(privacy.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
