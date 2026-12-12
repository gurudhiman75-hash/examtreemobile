import 'dart:async';

import 'package:examtree/features/auth/presentation/providers/auth_providers.dart';
import 'package:examtree/features/companion/domain/daily_companion.dart';
import 'package:examtree/features/companion/presentation/providers/daily_companion_providers.dart';
import 'package:examtree/shared/layouts/app_scaffold_v2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Android Back at a tab root returns to Home', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const paths = ['/home', '/learn', '/exams', '/current-affairs', '/results'];
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              AppScaffold(navigationShell: shell),
          branches: [
            for (final path in paths)
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (context, state) => Text('Screen: $path'),
                  ),
                ],
              ),
          ],
        ),
        GoRoute(
          path: '/detail',
          builder: (context, state) => const Scaffold(body: Text('Detail')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
          dailyCompanionSnapshotProvider.overrideWith(
            (ref) async => DailyCompanionSnapshot(
              settings: const StudyCompanionSettings(dailyQuestionGoal: 10),
              items: const [],
              completedToday: 0,
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final currentAffairs = tester.widget<NavigationDestination>(
      find.byWidgetPredicate(
        (widget) => widget is NavigationDestination && widget.label == 'CA',
      ),
    );
    expect(currentAffairs.tooltip, 'Current Affairs');

    for (final path in paths.skip(1)) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.text('Screen: $path'), findsOneWidget);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Screen: /home'), findsOneWidget);
    }

    router.go('/learn');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/detail'));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Screen: /learn'), findsOneWidget);
  });

  group('bottom navigation branch reset policy', () {
    test('Home always resets to its canonical root on re-entry', () {
      expect(
        shouldResetBranchOnSelection(selectedIndex: 0, currentIndex: 1),
        isTrue,
      );
      expect(
        shouldResetBranchOnSelection(selectedIndex: 0, currentIndex: 2),
        isTrue,
      );
      expect(
        shouldResetBranchOnSelection(selectedIndex: 0, currentIndex: 3),
        isTrue,
      );
    });

    test('other inactive tabs preserve their branch stacks', () {
      expect(
        shouldResetBranchOnSelection(selectedIndex: 1, currentIndex: 0),
        isFalse,
      );
      expect(
        shouldResetBranchOnSelection(selectedIndex: 2, currentIndex: 1),
        isFalse,
      );
      expect(
        shouldResetBranchOnSelection(selectedIndex: 3, currentIndex: 2),
        isFalse,
      );
    });

    test('re-tapping the active tab still resets that branch', () {
      for (var index = 0; index < 4; index++) {
        expect(
          shouldResetBranchOnSelection(
            selectedIndex: index,
            currentIndex: index,
          ),
          isTrue,
        );
      }
    });
  });
}
