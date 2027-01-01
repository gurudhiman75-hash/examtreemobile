import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/exam_model.dart';
import '../../features/current_affairs/presentation/current_affairs_screen.dart' show BriefControls;
import '../../core/models/result_model.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/companion/presentation/providers/daily_companion_providers.dart';
import '../../features/exams/presentation/providers/exam_providers.dart';
import '../../features/home/presentation/home_primary_action.dart';
import '../../features/results/presentation/providers/result_providers.dart';
import '../../l10n/l10n.dart';
import '../widgets/study_ui.dart';

bool shouldResetBranchOnSelection({
  required int selectedIndex,
  required int currentIndex,
}) {
  return selectedIndex == 0 || selectedIndex == currentIndex;
}

bool shouldShowDailyAction(
  int currentIndex, {
  bool revisionIsPrimary = false,
}) => false;

bool shouldUseExpandedNavigation(double width) => width >= 840;

String shellDestinationLabel(int index) => switch (index) {
  0 => 'Home',
  1 => 'Learn',
  2 => 'Tests',
  3 => 'Current Affairs',
  4 => 'Results',
  _ => 'ExamTree',
};

String localizedShellDestinationLabel(BuildContext context, int index) {
  final l10n = context.l10n;
  return switch (index) {
    0 => l10n.navHome,
    1 => l10n.navLearn,
    2 => l10n.navTests,
    3 => l10n.navCurrentAffairs,
    4 => l10n.navResults,
    _ => 'ExamTree',
  };
}

bool isRevisionPrimaryOnHome({
  required AsyncValue<List<Exam>> activeAsync,
  required AsyncValue<List<Result>> resultsAsync,
  required int dueCount,
  required DateTime now,
}) {
  if (dueCount <= 0) return false;
  final active = activeAsync.value;
  final results = resultsAsync.value;
  if (active == null || results == null) return false;

  final action = resolveHomePrimaryAction(
    activeTests: active,
    results: results,
    availableTests: const <Exam>[],
    dueRevisionCount: dueCount,
    now: now,
  );
  return action.kind == HomePrimaryActionKind.reviseDue;
}

String dailyActionLabel({
  required int dueCount,
  required int completedToday,
  required int dailyGoal,
}) {
  if (dueCount > 0) return '$dueCount due';
  if (dailyGoal > 0 && completedToday >= dailyGoal) return 'Revision done';
  return 'Daily plan';
}

class AppScaffold extends ConsumerStatefulWidget {
  const AppScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _railExtended = true;

  void _goBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: shouldResetBranchOnSelection(
        selectedIndex: index,
        currentIndex: widget.navigationShell.currentIndex,
      ),
    );
  }

  void _closeDrawerAnd(VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final dailyAsync = ref.watch(dailyCompanionSnapshotProvider);
    final dailySnapshot = dailyAsync.value;
    final now = ref.watch(dailyCompanionClockProvider)();
    final dueCount = dailySnapshot?.dueItems(now).length ?? 0;
    final dailyLabel = dailySnapshot == null
        ? 'Daily plan'
        : dailyActionLabel(
            dueCount: dueCount,
            completedToday: dailySnapshot.completedToday,
            dailyGoal: dailySnapshot.settings.dailyQuestionGoal,
          );

    final currentIndex = widget.navigationShell.currentIndex;
    final onHome = currentIndex == 0;
    var revisionIsPrimary = false;
    if (onHome && dueCount > 0) {
      revisionIsPrimary = isRevisionPrimaryOnHome(
        activeAsync: ref.watch(inProgressExamsProvider),
        resultsAsync: ref.watch(userResultsProvider),
        dueCount: dueCount,
        now: now,
      );
    }

    final showDailyAction = shouldShowDailyAction(
      currentIndex,
      revisionIsPrimary: revisionIsPrimary,
    );
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(authStateChangesProvider).value;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email?.split('@').first ?? 'Student';
    final email = user?.email?.trim() ?? '';
    final phone = user?.phoneNumber?.trim() ?? '';
    final contact = email.isNotEmpty ? email : phone;
    final initial = displayName.isEmpty ? 'S' : displayName[0].toUpperCase();
    final expandedNavigation = shouldUseExpandedNavigation(
      MediaQuery.sizeOf(context).width,
    );

    final body = expandedNavigation
        ? Row(
            children: [
              NavigationRail(
                extended: _railExtended,
                selectedLabelTextStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F2147),
                ),
                unselectedLabelTextStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF526277),
                ),
                selectedIndex: currentIndex,
                onDestinationSelected: _goBranch,
                leading: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: IconButton(
                    key: const Key('shell-collapse-navigation'),
                    tooltip: _railExtended
                        ? 'Collapse navigation'
                        : 'Expand navigation',
                    onPressed: () => setState(() {
                      _railExtended = !_railExtended;
                    }),
                    icon: Icon(
                      _railExtended
                          ? Icons.menu_open_rounded
                          : Icons.menu_rounded,
                    ),
                  ),
                ),
                trailing: Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'My exams',
                        onPressed: () => context.push('/my-exams'),
                        icon: const Icon(Icons.bookmarks_outlined),
                      ),
                      IconButton(
                        tooltip: 'Daily Companion',
                        onPressed: () => context.push('/daily'),
                        icon: const Icon(Icons.auto_awesome_rounded),
                      ),
                      IconButton(
                        tooltip: 'Exam day',
                        onPressed: () => context.push('/exam-day'),
                        icon: const Icon(Icons.event_available_outlined),
                      ),
                      IconButton(
                        tooltip: 'Buy test series',
                        onPressed: () => context.push('/store?section=tests'),
                        icon: const Icon(Icons.shopping_bag_outlined),
                      ),
                      IconButton(
                        tooltip: 'Profile',
                        onPressed: () => context.push('/profile'),
                        icon: const Icon(Icons.person_outline_rounded),
                      ),
                    ],
                  ),
                ),
                destinations: [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: Text(context.l10n.navHome),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book_rounded),
                    label: Text(context.l10n.navLearn),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment_rounded),
                    label: Text(context.l10n.navTests),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.newspaper_outlined),
                    selectedIcon: Icon(Icons.newspaper_rounded),
                    label: Text(context.l10n.navCurrentAffairs),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart_rounded),
                    label: Text(context.l10n.navResults),
                  ),
                ],
              ),
              VerticalDivider(width: 1, color: scheme.outlineVariant),
              Expanded(child: widget.navigationShell),
            ],
          )
        : widget.navigationShell;

    return PopScope<Object?>(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || onHome) return;
        final scaffold = _scaffoldKey.currentState;
        if (scaffold?.isDrawerOpen == true) {
          scaffold!.closeDrawer();
          return;
        }
        _goBranch(0);
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: onHome
            ? null
            : AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: const Color(0xFFFFFFFF),
                foregroundColor: const Color(0xFF0F2147),
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                shape: const Border(
                  bottom: BorderSide(color: Color(0xFFE8EDF3)),
                ),
                leading: expandedNavigation
                    ? null
                    : Builder(
                        builder: (context) => IconButton(
                          key: const Key('shell-open-navigation'),
                          tooltip: 'Open navigation',
                          onPressed: () => Scaffold.of(context).openDrawer(),
                          icon: const Icon(Icons.menu_rounded),
                        ),
                      ),
                title: Text(
                  localizedShellDestinationLabel(context, currentIndex),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF0F2147),
                    fontSize: currentIndex == 3 ? 17 : 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
                actions: [
                  if (currentIndex == 3) const BriefControls() else const StudyLanguage(),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Semantics(
                      button: true,
                      label: 'Open profile',
                      child: InkWell(
                        onTap: () => context.push('/profile'),
                        customBorder: const CircleBorder(),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: studyAmber,
                          foregroundColor: const Color(0xFF0F2147),
                          child: Text(
                            initial,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
        drawer: expandedNavigation
            ? null
            : NavigationDrawer(
                selectedIndex: currentIndex,
                onDestinationSelected: (index) {
                  if (index <= 4) {
                    _closeDrawerAnd(() => _goBranch(index));
                    return;
                  }
                  switch (index) {
                    case 5:
                      _closeDrawerAnd(() => context.push('/profile'));
                    case 6:
                      _closeDrawerAnd(() => context.push('/my-exams'));
                    case 7:
                      _closeDrawerAnd(() => context.push('/daily'));
                    case 8:
                      _closeDrawerAnd(() => context.push('/exam-day'));
                    case 9:
                      _closeDrawerAnd(
                        () => context.push('/store?section=tests'),
                      );
                    case 10:
                      _closeDrawerAnd(
                        () => context.push('/store?section=batches'),
                      );
                  }
                },
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: const Color(0xFFFFF0C2),
                          foregroundColor: const Color(0xFF0F2147),
                          child: Text(
                            initial,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              if (contact.isNotEmpty)
                                Text(
                                  contact,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  NavigationDrawerDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: Text(context.l10n.navHome),
                  ),
                  NavigationDrawerDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book_rounded),
                    label: Text(context.l10n.navLearn),
                  ),
                  NavigationDrawerDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment_rounded),
                    label: Text(context.l10n.navTests),
                  ),
                  NavigationDrawerDestination(
                    icon: Icon(Icons.newspaper_outlined),
                    selectedIcon: Icon(Icons.newspaper_rounded),
                    label: Text(context.l10n.navCurrentAffairs),
                  ),
                  NavigationDrawerDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart_rounded),
                    label: Text(context.l10n.navResults),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(28, 18, 16, 8),
                    child: Text('PREPARATION'),
                  ),
                  NavigationDrawerDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: Text(context.l10n.navProfile),
                  ),
                  const NavigationDrawerDestination(
                    icon: Icon(Icons.bookmarks_outlined),
                    selectedIcon: Icon(Icons.bookmarks_rounded),
                    label: Text('My exams'),
                  ),
                  const NavigationDrawerDestination(
                    icon: Icon(Icons.auto_awesome_outlined),
                    selectedIcon: Icon(Icons.auto_awesome_rounded),
                    label: Text('Daily Companion'),
                  ),
                  const NavigationDrawerDestination(
                    icon: Icon(Icons.event_available_outlined),
                    selectedIcon: Icon(Icons.event_available_rounded),
                    label: Text('Exam day'),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(28, 18, 16, 8),
                    child: Text('STORE'),
                  ),
                  const NavigationDrawerDestination(
                    icon: Icon(Icons.shopping_bag_outlined),
                    selectedIcon: Icon(Icons.shopping_bag_rounded),
                    label: Text('Buy test series'),
                  ),
                  const NavigationDrawerDestination(
                    icon: Icon(Icons.school_outlined),
                    selectedIcon: Icon(Icons.school_rounded),
                    label: Text('Buy batches'),
                  ),
                ],
              ),
        body: body,
        floatingActionButton: showDailyAction
            ? FloatingActionButton.extended(
                onPressed: () => context.push('/daily'),
                tooltip: dueCount > 0
                    ? 'Open Daily Companion with $dueCount revision ${dueCount == 1 ? 'question' : 'questions'} due'
                    : 'Open Daily Companion',
                backgroundColor: const Color(0xFFFFF0C2),
                foregroundColor: const Color(0xFF0F2147),
                icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                label: Text(dailyLabel),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: expandedNavigation
            ? null
            : ExamTreeBottomNavigation(
                selectedIndex: currentIndex,
                onSelected: _goBranch,
              ),
      ),
    );
  }
}

/// Phone navigation keeps the icon row aligned even when a label wraps.
class ExamTreeBottomNavigation extends StatelessWidget {
  const ExamTreeBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2147);
    const slate = Color(0xFF64748B);
    const gold = Color(0xFFFCD34D);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    Widget destination(int index) {
      final selected = index == selectedIndex;
      final name = localizedShellDestinationLabel(context, index);
      void select() => onSelected(index);
      return Expanded(
        child: Semantics(
          key: ValueKey('bottom-tab-$index'),
          label: name,
          button: true,
          selected: selected,
          excludeSemantics: true,
          onTap: select,
          child: Tooltip(
            message: name,
            excludeFromSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: select,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: selected ? 1.0 : 0.0),
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) => Container(
                        width: 44 + 6 * t,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: navy.withValues(alpha: t),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: CustomPaint(
                          key: ValueKey('tab-glyph-$index'),
                          size: const Size.square(23),
                          painter: _TabGlyph(index, Color.lerp(slate, gold, t)!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      index == 3 ? context.l10n.navCurrentAffairsShort : name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected ? navy : slate,
                        fontSize: 11.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        height: 1.22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(color: Color(0x190F2147), blurRadius: 18, offset: Offset(0, 5)),
              BoxShadow(color: Color(0x0A0F2147), blurRadius: 4, offset: Offset(0, 1)),
            ],
          ),
          child: Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(30),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(5, destination),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded outline symbols on a shared 24-unit grid.
class _TabGlyph extends CustomPainter {
  const _TabGlyph(this.index, this.color);
  final int index;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final path = Path();
    switch (index) {
      case 0:
        path
          ..moveTo(3, 10)
          ..lineTo(11, 3)
          ..quadraticBezierTo(12, 2, 13, 3)
          ..lineTo(21, 10)
          ..lineTo(21, 19)
          ..quadraticBezierTo(21, 21, 19, 21)
          ..lineTo(15, 21)
          ..lineTo(15, 15)
          ..quadraticBezierTo(15, 14, 14, 14)
          ..lineTo(10, 14)
          ..quadraticBezierTo(9, 14, 9, 15)
          ..lineTo(9, 21)
          ..lineTo(5, 21)
          ..quadraticBezierTo(3, 21, 3, 19)
          ..close();
      case 1:
        path
          ..moveTo(12, 6)
          ..quadraticBezierTo(8, 3, 2, 4.5)
          ..lineTo(2, 19)
          ..quadraticBezierTo(8, 17.5, 12, 21)
          ..quadraticBezierTo(16, 17.5, 22, 19)
          ..lineTo(22, 4.5)
          ..quadraticBezierTo(16, 3, 12, 6)
          ..lineTo(12, 21);
      case 2:
        path
          ..addRRect(RRect.fromLTRBR(8, 2, 16, 6, const Radius.circular(1.5)))
          ..moveTo(8, 4)
          ..lineTo(6, 4)
          ..quadraticBezierTo(4, 4, 4, 6)
          ..lineTo(4, 20)
          ..quadraticBezierTo(4, 22, 6, 22)
          ..lineTo(18, 22)
          ..quadraticBezierTo(20, 22, 20, 20)
          ..lineTo(20, 6)
          ..quadraticBezierTo(20, 4, 18, 4)
          ..lineTo(16, 4)
          ..moveTo(8.5, 13)
          ..lineTo(11, 15.5)
          ..lineTo(15.5, 11);
      case 3:
        path
          ..moveTo(6, 8)
          ..lineTo(2, 8)
          ..lineTo(2, 18)
          ..quadraticBezierTo(2, 20, 4, 20)
          ..lineTo(20, 20)
          ..quadraticBezierTo(22, 20, 22, 18)
          ..lineTo(22, 4)
          ..lineTo(6, 4)
          ..lineTo(6, 18)
          ..quadraticBezierTo(6, 20, 4, 20)
          ..addRect(const Rect.fromLTWH(9.5, 8, 3, 3))
          ..moveTo(16, 8)..lineTo(19, 8)
          ..moveTo(16, 11)..lineTo(19, 11)
          ..moveTo(9.5, 15.5)..lineTo(19, 15.5);
      case 4:
        path
          ..moveTo(2, 18)
          ..lineTo(9, 11)
          ..lineTo(13, 15)
          ..lineTo(22, 6)
          ..moveTo(16, 6)
          ..lineTo(22, 6)
          ..lineTo(22, 12);
    }
    canvas.drawPath(path, pen);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TabGlyph oldDelegate) =>
      oldDelegate.index != index || oldDelegate.color != color;
}
