import 'package:examtree/shared/widgets/study_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (width, scale, stacked) in [
    (390.0, 1.0, false),
    (285.0, 1.0, true),
    (390.0, 2.0, true),
  ]) {
    testWidgets('Study actions at $width and $scale text scale', (tester) async {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: SingleChildScrollView(
              child: SizedBox(
                width: width,
                child: StudyPair(
                  StudyAction('Daily quiz', 'Start quiz', Icons.play_arrow,
                      () => taps++, dark: true),
                  StudyAction('Monthly digest', 'Open PDF', Icons.book,
                      () => taps++, gold: true),
                ),
              ),
            ),
          ),
        ),
      ));
      final first = tester.getRect(find.byType(StudyAction).first);
      final last = tester.getRect(find.byType(StudyAction).last);
      expect(last.top > first.bottom, stacked);
      if (!stacked) expect(last.height, first.height);
      await tester.tap(find.text('Daily quiz'));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Study tabs expose the selected section', (tester) async {
    var current = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: StatefulBuilder(builder: (context, setState) {
        return StudyTabs(const ['Overview', 'Subjects', 'Test history'],
            current, (i) => setState(() => current = i));
      })),
    ));
    await tester.tap(find.text('Subjects'));
    await tester.pumpAndSettle();
    expect(current, 1);
    expect(tester.widget<ChoiceChip>(find.byType(ChoiceChip).at(1)).selected, isTrue);
  });
}
