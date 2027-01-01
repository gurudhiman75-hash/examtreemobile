import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/exam_model.dart';
import '../../core/models/result_model.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/companion/presentation/providers/daily_companion_providers.dart';
import '../../features/exams/presentation/providers/exam_providers.dart';
import '../../features/home/presentation/home_primary_action.dart';
import '../../features/results/presentation/providers/result_providers.dart';
import '../../l10n/l10n.dart';
import '../../features/preferences/presentation/app_language_picker.dart';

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
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF0F2147),
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.25,
                  ),
                ),
                actions: [
                  const AppLanguageButton(iconSize: 24),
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
                          backgroundColor: const Color(0xFFEAF2FB),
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

  static const _icons = [
    (Icons.home_outlined, Icons.home_rounded),
    (Icons.menu_book_outlined, Icons.menu_book_rounded),
    (Icons.assignment_outlined, Icons.assignment_rounded),
    (Icons.newspaper_outlined, Icons.newspaper_rounded),
    (Icons.emoji_events_outlined, Icons.emoji_events_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2147);
    const slate = Color(0xFF64748B);
    const amber = Color(0xFFFCD34D);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E9F0))),
      ),
      child: SafeArea(
        top: false,
        child: Material(
          type: MaterialType.transparency,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < _icons.length; index++)
                  Expanded(
                    child: Semantics(
                      label: localizedShellDestinationLabel(context, index),
                      selected: selectedIndex == index,
                      button: true,
                      excludeSemantics: true,
                      onTap: () => onSelected(index),
                      child: Tooltip(
                        message: localizedShellDestinationLabel(context, index),
                        excludeFromSemantics: true,
                        child: InkWell(
                          onTap: () => onSelected(index),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(3, 7, 3, 8),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : const Duration(milliseconds: 150),
                                  width: 44,
                                  height: 31,
                                  decoration: BoxDecoration(
                                    color: selectedIndex == index
                                        ? amber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    selectedIndex == index
                                        ? _icons[index].$2
                                        : _icons[index].$1,
                                    size: 23,
                                    color: selectedIndex == index
                                        ? navy
                                        : slate,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  index == 3
                                      ? context.l10n.navCurrentAffairsShort
                                      : localizedShellDestinationLabel(
                                          context,
                                          index,
                                        ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: selectedIndex == index
                                        ? navy
                                        : slate,
                                    fontSize: 12,
                                    fontWeight: selectedIndex == index
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    height: 1.18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
