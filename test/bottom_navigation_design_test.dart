import 'package:examtree/l10n/l10n.dart';
import 'package:examtree/shared/layouts/app_scaffold_v2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['en', 'hi', 'pa']) {
    testWidgets('phone tab icons align at 200% text size in $language', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 760)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final l10n = lookupAppLocalizations(Locale(language));
      int? selection;

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 760),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              bottomNavigationBar: ExamTreeBottomNavigation(
                selectedIndex: 0,
                onSelected: (index) => selection = index,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bar = find.byType(ExamTreeBottomNavigation);
      Finder glyph(int index) => find.descendant(
        of: bar,
        matching: find.byKey(ValueKey('tab-glyph-$index')),
      );
      final top = tester.getTopLeft(glyph(0)).dy;
      for (var i = 0; i < 5; i++) {
        expect(glyph(i), findsOneWidget);
        expect(tester.widget<CustomPaint>(glyph(i)).painter, isNotNull);
        expect(tester.getTopLeft(glyph(i)).dy, top);
      }
      expect(find.text(l10n.navCurrentAffairsShort), findsOneWidget);
      expect(find.byTooltip(l10n.navCurrentAffairs), findsOneWidget);
      await tester.tap(find.text(l10n.navCurrentAffairsShort));
      expect(selection, 3);
      expect(tester.takeException(), isNull);
    });
  }
}
