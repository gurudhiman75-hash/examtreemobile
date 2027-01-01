import 'package:examtree/shared/layouts/app_scaffold_v2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [320.0, 390.0]) {
    testWidgets('Floating tabs at $width respect insets and select all destinations', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var current = 0;
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            padding: const EdgeInsets.only(bottom: 24),
            textScaler: TextScaler.linear(width == 320 ? 2 : 1),
          ),
          child: StatefulBuilder(builder: (context, change) => Scaffold(
            bottomNavigationBar: ExamTreeBottomNavigation(
              selectedIndex: current,
              onSelected: (index) => change(() => current = index),
            ),
          )),
        ),
      ));
      for (final index in [1, 2, 3, 4, 0]) {
        final tab = find.byKey(ValueKey('bottom-tab-$index'));
        final bounds = tester.getRect(tab);
        expect(bounds.width, greaterThanOrEqualTo(48));
        expect(bounds.height, greaterThanOrEqualTo(48));
        expect(bounds.bottom, lessThanOrEqualTo(776));
        await tester.tap(tab);
        await tester.pumpAndSettle();
        expect(current, index);
        expect(tester.widget<Semantics>(tab).properties.selected, isTrue);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
